#!/usr/bin/env python3
"""Converts Typst's PDF artifacts into OCGs (PDF layers) with PyMuPDF.

Two modes, chosen automatically:

* NAMED MODE (ocg_en.typ) — as soon as the PDF contains “ocg-def:n:state:name” links:
    - ocg-layer / ocg-canvas / gap / correction-ocg write a /Subtype/Watermark
      artifact and an “ocg-def:n:state:name” link (n = sequence number,
      state = 1 if visible when the document is opened);
    - the n-th artifact of the document is filed into the OCG “name”; two
      artifacts with the same name share the same OCG;
    - zone links (ocg-toggle, ocg-all, ocg-cycle, ocg-step, ocg-goto) become
      SetOCGState actions; declaration links (ocg-def, ocg-radio) are neutralized.

* LEGACY MODE (without ocg-def) — Typst writes:
    watermark -> /Artifact <</Type/Pagination /Subtype/Watermark>>   (corrections)
    redaction -> /Artifact <</Type/Pagination>>  (no /Subtype)        (gaps)
  with “ocg-toggle:gN” / “ocg-toggle:cN” links.

Zone and declaration links of the named mode:
  ocg-toggle / ocg-all / ocg-cycle / ocg-goto / ocg-step   buttons (see ocg_en.typ)
  ocg-cue:RRGGBB;w=width;d=a,b,…;p=phase;cap=butt|round|square:name   like ocg-toggle, plus a line under the zone
                          (colour, thickness, dashes, caps of the Typst stroke), drawn in the page content, visible only when the OCG is hidden
                          (gapinline, correction-flow); the old form ocg-cue:RRGGBB:name is still accepted
  ocg-cond:n:expr         CONDITIONAL content (ocg-when): block visible if the expression on
                          OCGs is true; becomes an OCMD (/VE visibility expression);
  ocg-steps:id:n:start    declares n numbered steps id-1 … id-n (only one visible at a time);
  ocg-stepnav / ocg-stepgo  “previous/next” and “go to step k” buttons for these steps;
  ocg-def:n:state[flags]:name[^parent]   ^parent: child layer (ocg-layer(…, parent: …)): content visible only if the parent is too;
                          filed under the parent in the Layers panel. p/n: printocg always/never; v/h: viewocg always/never; e/x: exportocg always/never;
  ocg-hover:mode:names    display on HOVER: the link is replaced by a form button
                          (Widget annotation, like the LaTeX package ocg-p) carrying the /AA enter/exit actions.

Breakable links and annotations (independent of the mode, see ocg_en.typ and annot_en.typ):
  ocg-linkdeco:id=…&(url=…|pg=…&x=…&y=…)&sc=…&pr=…&o=…&r=…&st=…&ln=…&ps=…&f=…&fa=…
                          BREAKABLE link (ocg-link-inline): the marker link is replaced by real links (address or
                          internal destination), one per line of text, and the frame (st), background (f, fa), line under
                          the text (ln) and printed frame (ps) are drawn line by line in two OCGs created if needed:
                          sc (shown, never printed) and pr (hidden on screen, always printed); in=… ties the drawing to the
                          layer that contains the link
  annot-note:id=…&msg=…&…  note (Text annotation); annot-hl:id=…&kind=…&…  highlight, underline, strikeout, squiggly
                          (text markup annotation, one quadrilateral per line); annot-attach:id=…&name=…  "file attachment"
                          annotation placed on a button, designating the file already attached by pdf.attach

Option common to both modes:
  --untag                      removes the accessibility tags (tagged PDF) that are no longer needed: a much lighter PDF,
                               but no longer accessible (screen readers, PDF/UA). Compile WITH the tags (Typst's default;
                               no --no-pdf-tags): without them, pdf.artifact does not write its markers.

Named-mode options:
  --scope none|explicit|page   namespaces (see below); “none” by default
  --strip PATTERNS             REMOVES the content of these layers (student version)
  --reveal PATTERNS            makes this content PERMANENTLY visible (answer-key version)
  --print-on / --print-off / --print-auto PATTERNS    printing: always / never / follows the display
  --view-on / --view-off / --view-auto PATTERNS       on-screen display (applied by the viewer when opening)
  --export-on / --export-off / --export-auto PATTERNS export (Acrobat: save as text, as image…)
                               (they override Typst's printocg / viewocg / exportocg; they apply in this order,
                               auto last). For all these options and --strip / --reveal, the word “all”
                               stands for every layer.

Namespaces. In ocg_en.typ, ocg-scope(\"ex1\")[…] appends “@ex1” to the names used
inside. According to --scope:
  none      scopes are ignored: a name designates the same OCG in the whole document;
  explicit  “name@scope” is an OCG distinct from “name” (displayed “scope/name”);
  page      like explicit, and any name WITHOUT an explicit scope receives that of its page
            (“p3/name”): the same code reused on several pages no longer gets mixed up.
            A “name@” (trailing at-sign) stays global.
Within a scope, ocg-zone-all() without names acts only on the OCGs of that scope.

PATTERNS: comma-separated list, wildcards * ? [ab]; a pattern without “/” is
also compared with the bare name (“solution” also matches “ex1/solution”).

/Type/Layout artifacts are internal to Typst: ignored.
"""

from __future__ import annotations

import argparse
import re
import unicodedata
from fnmatch import fnmatchcase
from pathlib import Path
from urllib.parse import unquote

import pymupdf

ARTIFACT_OPEN = re.compile(rb"/Artifact\s*<<(.*?)>>\s*BDC", re.DOTALL)
DEF_URI = re.compile(r"^ocg-def:(\d+):([01])([pnvhex]*):([^^]+?)(?:\^(.+))?$")  # group 5: parent (parent: in ocg-layer)
TOGGLE_URI = re.compile(r"^ocg-toggle:(.+)$")
CUE_URI = re.compile(r"^ocg-cue:([0-9a-fA-F]{6})((?:;[a-z]+=[^;:]*)*):(.+)$")
ALL_URI = re.compile(r"^ocg-all:(on|off|toggle):(.*)$")
RADIO_URI = re.compile(r"^ocg-radio:(?:([^:]*):)?(.+)$")
CYCLE_URI = re.compile(r"^ocg-cycle:([^:]+):(.+)$")
STEP_URI = re.compile(r"^ocg-step:(add|replace):([01]):(?:(next|prev):)?(.*)$")
GOTO_URI = re.compile(r"^ocg-goto:(\d+):(.*)$")
COND_URI = re.compile(r"^ocg-cond:(\d+):(.+)$")
HOVER_URI = re.compile(r"^ocg-hover:(show|hide):(.*)$")
STEPS_URI = re.compile(r"^ocg-steps:([^:]+):(\d+):(\d+)$")
STEPNAV_URI = re.compile(r"^ocg-stepnav:(next|prev):([01]):(.+)$")
STEPGO_URI = re.compile(r"^ocg-stepgo:([^:]+):(\d+)$")
LINKDECO_URI = re.compile(r"^ocg-linkdeco:(.*)$")
ANNOT_URI = re.compile(r"^annot-(note|hl|attach):(.*)$")
# key -> xref of the OCGs created by process_named (the link decorations find their layers there)
OCG_XREFS: dict[str, int] = {}
LEGACY_TOGGLE = re.compile(r"^([gc])(\d+)$")
ALL_LABELS = {"on": "Show all", "off": "Hide all", "toggle": "Show / hide all"}


class Namer:
    """Resolves “name@scope” into an OCG key according to the --scope mode."""

    def __init__(self, mode: str = "none"):
        self.mode = mode

    @staticmethod
    def split(token: str) -> tuple[str, str | None]:
        """(name, scope); scope None = absent, \"\" = explicit “global” (name@)."""
        token = unquote(token)
        if "@" in token:
            name, scope = token.split("@", 1)
            return name, scope
        return token, None

    def page_scope(self, page_no: int) -> str:
        return f"p{page_no + 1}" if self.mode == "page" else ""

    def key(self, token: str, page_no: int) -> str:
        name, scope = self.split(token)
        if self.mode == "none":
            return name
        if scope is None:
            scope = self.page_scope(page_no)
        return f"{scope}/{name}" if scope else name

    def all_targets(self, field: str, page_no: int, keys: list[str]) -> list[str]:
        """Targets of an ocg-zone-all: the listed names, otherwise every OCG of the scope."""
        toks = [t for t in field.split(",") if t]
        named = [t for t in toks if not unquote(t).startswith("@")]
        if named:
            return [self.key(t, page_no) for t in named]
        scope = None
        for t in toks:
            scope = unquote(t)[1:]
        if self.mode == "none":
            scope = ""
        elif scope is None:
            scope = self.page_scope(page_no)
        return list(keys) if scope == "" else [k for k in keys if k.startswith(scope + "/")]


def matches(key: str, patterns: list[str]) -> bool:
    base = key.rsplit("/", 1)[-1]
    return any(p == "all" or fnmatchcase(key, p) or ("/" not in p and fnmatchcase(base, p)) for p in patterns)


def split_patterns(values: list[str] | None) -> list[str]:
    return [p.strip() for v in (values or []) for p in v.split(",") if p.strip()]


def pdf_text(s: str) -> str:
    """PDF string in UTF-16BE (hexadecimal, with BOM): accents come out right everywhere."""
    return "<FEFF" + s.encode("utf-16-be").hex().upper() + ">"

def artifact_kind(dictionary: bytes) -> str | None:
    """'gap', 'correction' or None (artifact to leave as is)."""
    if re.search(rb"/Type\s*/Pagination", dictionary) is None:
        return None
    m = re.search(rb"/Subtype\s*/([A-Za-z0-9_-]+)", dictionary)
    if m is None:
        return "gap"  # redaction: Typst writes no /Subtype
    if m.group(1) == b"Watermark":
        return "correction"
    return None

def register_property(doc: pymupdf.Document, page: pymupdf.Page, name: str, ocg_xref: int) -> None:
    """Declares /Resources/Properties/<name> -> OCG in the page."""
    kind, value = doc.xref_get_key(page.xref, "Resources")
    if kind == "xref":  # /Resources is an indirect object
        target, path = int(value.split()[0]), "Properties"
    elif kind == "dict":  # /Resources is included directly in the page
        target, path = page.xref, "Resources/Properties"
    else:
        raise RuntimeError("Unexpected /Resources entry")

    if doc.xref_get_key(target, path)[0] == "null":
        doc.xref_set_key(target, path, "<< >>")

    pkind, pvalue = doc.xref_get_key(target, path)
    if pkind == "xref":  # /Properties is indirect
        target, path = int(pvalue.split()[0]), name
    else:
        path = f"{path}/{name}"
    doc.xref_set_key(target, path, f"{ocg_xref} 0 R")


def links_of(doc):
    """(page number, link) for every link of the document, in order."""
    for page_no, page in enumerate(doc):
        for link in page.get_links():
            yield page_no, link


def collect_defs(doc, namer: Namer) -> dict[int, tuple[str, bool]]:
    """{n: (key, visible)} from the “ocg-def:n:state:name” links."""
    defs: dict[int, tuple[str, bool]] = {}
    for page_no, link in links_of(doc):
        m = DEF_URI.match(link.get("uri") or "")
        if m:
            defs[int(m.group(1))] = (namer.key(m.group(4), page_no), m.group(2) == "1")
    return defs


def collect_parents(doc, namer: Namer) -> dict[str, str]:
    """{key: key of the parent} from “ocg-def:n:state:name^parent” (ocg-layer(…, parent: …))."""
    out: dict[str, str] = {}
    for page_no, link in links_of(doc):
        m = DEF_URI.match(link.get("uri") or "")
        if m and m.group(5):
            key, parent = namer.key(m.group(4), page_no), namer.key(m.group(5), page_no)
            if out.setdefault(key, parent) != parent:
                print(f"  ! layer “{key}” declared with two different parents (“{out[key]}” kept)")
    return out


USAGE_FLAGS = {"p": ("print", "always"), "n": ("print", "never"), "v": ("view", "always"),
               "h": ("view", "never"), "e": ("export", "always"), "x": ("export", "never")}
USAGE_KEYS = {"print": ("Print", "PrintState"), "view": ("View", "ViewState"), "export": ("Export", "ExportState")}


def collect_usage(doc, namer: Namer) -> dict[str, dict[str, str]]:
    """Usage states declared in Typst (printocg, viewocg, exportocg):
    {key: {\"print\"|\"view\"|\"export\": \"always\"|\"never\"}}; the first declaration of a name decides."""
    out: dict[str, dict[str, str]] = {}
    for page_no, link in links_of(doc):
        m = DEF_URI.match(link.get("uri") or "")
        if m and m.group(3):
            key = namer.key(m.group(4), page_no)
            for flag in m.group(3):
                cat, mode = USAGE_FLAGS[flag]
                if out.setdefault(key, {}).get(cat, mode) != mode:
                    print(f"  ! {cat}ocg: “{key}” declared with two different values (“{out[key][cat]}” kept)")
                out[key].setdefault(cat, mode)
    return out


def parse_expr(text: str):
    """Expression “and(a,not(b),steps(demo,2,*))” -> tree:
    (\"name\", token) | (\"and\"|\"or\", [nodes]) | (\"not\", node) | (\"steps\", id_token, a, b|None)."""
    toks = re.findall(r"[^(),]+|[(),]", text)
    pos = 0

    def node():
        nonlocal pos
        tok = toks[pos]
        pos += 1
        if pos < len(toks) and toks[pos] == "(" and tok in ("and", "or", "not", "steps"):
            pos += 1
            args = []
            while toks[pos] != ")":
                if toks[pos] == ",":
                    pos += 1
                else:
                    args.append(node() if tok != "steps" else toks[pos])
                    if tok == "steps":
                        pos += 1
            pos += 1
            if tok == "steps":
                return ("steps", args[0], int(args[1]), None if args[2] == "*" else int(args[2]))
            return ("not", args[0]) if tok == "not" else (tok, args)
        return ("name", tok)

    return node()


def collect_conds(doc) -> dict[int, tuple[str, int]]:
    """{n: (expression, page)} from the “ocg-cond:n:expression” links."""
    out: dict[int, tuple[str, int]] = {}
    for page_no, link in links_of(doc):
        m = COND_URI.match(link.get("uri") or "")
        if m:
            out[int(m.group(1))] = (m.group(2), page_no)
    return out


def collect_steps(doc, namer: Namer) -> list[tuple[str, int, int]]:
    """Steps declared by “ocg-steps:id:n:start”: (key of the id, n, initial step)."""
    out: list[tuple[str, int, int]] = []
    for page_no, link in links_of(doc):
        m = STEPS_URI.match(link.get("uri") or "")
        if m:
            out.append((namer.key(m.group(1), page_no), int(m.group(2)), int(m.group(3))))
    return out


def collect_radio(doc, namer: Namer) -> list[tuple[str, list[str]]]:
    """Radio groups declared by “ocg-radio:id:name1,name2,…”: (group key, name keys)."""
    groups: list[tuple[str, list[str]]] = []
    for page_no, link in links_of(doc):
        m = RADIO_URI.match(link.get("uri") or "")
        if m:
            gid = namer.key(m.group(1), page_no) if m.group(1) else ""
            groups.append((gid, [namer.key(x, page_no) for x in m.group(2).split(",") if x]))
    return groups


def collect_cycle(doc, namer: Namer) -> list[tuple[str, str]]:
    """(group key, name key) pairs cited by “ocg-cycle:group:name”, without duplicates."""
    out: list[tuple[str, str]] = []
    for page_no, link in links_of(doc):
        m = CYCLE_URI.match(link.get("uri") or "")
        if m:
            key = (namer.key(m.group(1), page_no), namer.key(m.group(2), page_no))
            if key not in out:
                out.append(key)
    return out


_WS = b" \t\r\n\x0c\x00"
_DELIM = b"()<>[]{}/%"


def _tokens(data, pos: int):
    """Iterates (token, start, end) over the operators/numbers of a PDF content stream, skipping
    strings, names, dictionaries and comments."""
    n = len(data)
    while pos < n:
        c = data[pos]
        if c in _WS:
            pos += 1
        elif c == 0x25:  # % commentaire
            while pos < n and data[pos] not in b"\r\n":
                pos += 1
        elif c == 0x28:  # ( literal string, nested parentheses
            depth, pos = 1, pos + 1
            while pos < n and depth:
                if data[pos] == 0x5C:
                    pos += 1
                elif data[pos] == 0x28:
                    depth += 1
                elif data[pos] == 0x29:
                    depth -= 1
                pos += 1
        elif data[pos:pos + 2] in (b"<<", b">>"):
            pos += 2
        elif c == 0x3C:  # < hexadecimal string
            pos = data.index(b">", pos) + 1
        elif c in b"[]{}>)":
            pos += 1
        elif c == 0x2F:  # /name
            pos += 1
            while pos < n and data[pos] not in _WS and data[pos] not in _DELIM:
                pos += 1
        else:
            start = pos
            while pos < n and data[pos] not in _WS and data[pos] not in _DELIM:
                pos += 1
            yield bytes(data[start:pos]), start, pos


def find_marked_end(data, pos: int):
    """Position (start, end) of the EMC that closes the marked content opened just before `pos`."""
    depth = 1
    for tok, start, end in _tokens(data, pos):
        if tok in (b"BDC", b"BMC"):
            depth += 1
        elif tok == b"EMC":
            depth -= 1
            if depth == 0:
                return start, end
    return None


SENTINEL_TYPE = re.compile(rb"/Type\s*/Page(?![A-Za-z])")


def has_sentinels(doc) -> bool:
    """Does the PDF contain end-of-layer sentinels (empty /Type/Page artifact, written by ocg_en.typ)?"""
    for page in doc:
        for xref in page.get_contents():
            for m in ARTIFACT_OPEN.finditer(doc.xref_stream(xref)):
                if SENTINEL_TYPE.search(m.group(1)):
                    return True
    return False


def replace_markers(doc, resolve, accept):
    """Replaces every accepted artifact with “/OC /OCn BDC”.

    resolve(kind, k) -> xref of the OCG for the k-th accepted artifact, or None (left as
    is), or \"strip\" (block removed) or \"reveal\" (block kept, with no layer condition).
    Returns the number of accepted artifacts and the list of OCG xrefs used.

    With sentinels (empty /Type/Page artifact after each layer), `k` is the LAYER number:
    every marker before the next sentinel (one per page if the layer is split by a page
    break) goes into the same layer, and the number returned is the number of layers. Without a sentinel
    (PDF produced by an old version of ocg_en.typ): one layer = one marker.
    """
    k = 0
    group_mode = accept == {"correction"} and has_sentinels(doc)
    g = 0  # number of the current layer (sentinel mode)
    used: list[int] = []
    for page_no in range(len(doc)):
        page = doc[page_no]
        registered: set[str] = set()
        for xref in page.get_contents():
            data = bytearray(doc.xref_stream(xref))
            pos, changed = 0, False
            while True:
                match = ARTIFACT_OPEN.search(data, pos)
                if match is None:
                    break
                if group_mode and SENTINEL_TYPE.search(match.group(1)):
                    g += 1  # end of the current layer
                    pos = match.end()
                    continue
                kind = artifact_kind(match.group(1))
                if kind is None or kind not in accept:
                    pos = match.end()
                    continue
                res = resolve(kind, g if group_mode else k)
                k += 1
                if res is None:
                    pos = match.end()
                    continue
                if res in ("strip", "reveal"):
                    end = find_marked_end(data, match.end())
                    if end is None:
                        print(f"  ! block no. {k - 1}: end of marked content not found (left as is)")
                        pos = match.end()
                        continue
                    if res == "strip":
                        del data[match.start():end[1]]
                    else:  # first the EMC (further on), then the BDC
                        del data[end[0]:end[1]]
                        del data[match.start():match.end()]
                    pos, changed = match.start(), True
                    continue
                prop = f"OC{res}"
                if prop not in registered:
                    register_property(doc, page, prop, res)
                    registered.add(prop)
                replacement = f"/OC /{prop} BDC".encode("ascii")
                data[match.start():match.end()] = replacement
                pos = match.start() + len(replacement)
                changed = True
                used.append(res)
            if changed:
                doc.update_stream(xref, bytes(data), compress=True)
    return (g if group_mode else k), used


NEUTRALIZED: list[int] = []  # annotations neutralized during processing (removed by --untag)


def hide_annot(doc, link) -> None:
    """Neutralizes a link annotation: no more action, hidden (/F 2) and of zero area
    (some viewers, Foxit and Firefox among them, still receive the clicks of a hidden annotation)."""
    doc.xref_set_key(link["xref"], "A", "null")
    doc.xref_set_key(link["xref"], "F", "2")
    doc.xref_set_key(link["xref"], "Rect", "[0 0 0 0]")
    NEUTRALIZED.append(link["xref"])

_NUMBER = re.compile(rb"^[+-]?(\d+\.?\d*|\.\d+)$")


def _scan(data: bytes):
    """Tokens of a PDF content stream: (kind, start, end) with kind “name”, “dict”, “str”,
    “arr”, “num” or “op” (operator)."""
    n, pos = len(data), 0

    def skip_string(p: int) -> int:  # p on “(”; returns the position after “)”
        depth, p = 1, p + 1
        while p < n and depth:
            if data[p] == 0x5C:
                p += 1
            elif data[p] == 0x28:
                depth += 1
            elif data[p] == 0x29:
                depth -= 1
            p += 1
        return p

    while pos < n:
        c = data[pos]
        if c in _WS:
            pos += 1
        elif c == 0x25:  # commentaire
            while pos < n and data[pos] not in b"\r\n":
                pos += 1
        elif c == 0x28:
            start, pos = pos, skip_string(pos)
            yield "str", start, pos
        elif data[pos:pos + 2] == b"<<":
            start, depth, pos = pos, 1, pos + 2
            while pos < n and depth:
                if data[pos:pos + 2] == b"<<":
                    depth, pos = depth + 1, pos + 2
                elif data[pos:pos + 2] == b">>":
                    depth, pos = depth - 1, pos + 2
                elif data[pos] == 0x28:
                    pos = skip_string(pos)
                elif data[pos] == 0x3C:
                    pos = data.index(b">", pos) + 1
                else:
                    pos += 1
            yield "dict", start, pos
        elif c == 0x3C:
            start = pos
            pos = data.index(b">", pos) + 1
            yield "str", start, pos
        elif c in b"[]":
            yield "arr", pos, pos + 1
            pos += 1
        elif c == 0x2F:
            start, pos = pos, pos + 1
            while pos < n and data[pos] not in _WS and data[pos] not in _DELIM:
                pos += 1
            yield "name", start, pos
        elif c in b"{})>":
            pos += 1
        else:
            start = pos
            while pos < n and data[pos] not in _WS and data[pos] not in _DELIM:
                pos += 1
            tok = bytes(data[start:pos])
            yield ("num" if _NUMBER.match(tok) else "op"), start, pos
            if tok == b"ID":  # inline image: skip the binary data up to “EI”
                m = re.compile(rb"\sEI(?=\s|$)").search(data, pos)
                pos = m.end() if m else n


def unwrap_marked_content(data: bytes) -> tuple[bytes, int]:
    """Removes the marked contents (BDC/BMC … EMC) that are not layers (/OC): structure
    tags (MCID), artifacts… while keeping their content. Returns (stream, number of blocks removed).
    If the marks are not balanced, the stream is returned unchanged."""
    stack: list[tuple[bool, int, int]] = []
    cuts: list[tuple[int, int]] = []
    operands: list[tuple[str, int, int]] = []
    removed = 0
    for kind, s, e in _scan(data):
        if kind != "op":
            operands.append((kind, s, e))
            continue
        op = data[s:e]
        if op == b"BDC" and len(operands) >= 2 and operands[-2][0] == "name":
            tag = data[operands[-2][1]:operands[-2][2]]
            stack.append((tag == b"/OC", operands[-2][1], e))
        elif op == b"BMC" and operands and operands[-1][0] == "name":
            stack.append((False, operands[-1][1], e))
        elif op == b"EMC":
            if not stack:
                return data, 0
            keep, begin, begin_end = stack.pop()
            if not keep:
                cuts += [(begin, begin_end), (s, e)]
                removed += 1
        operands = []
    if stack or not cuts:
        return data, 0
    out = bytearray(data)
    for a, b in sorted(cuts, reverse=True):
        out[a:b] = b" "
    return bytes(out), removed


def _annot_refs(doc, page) -> list[int]:
    kind, val = doc.xref_get_key(page.xref, "Annots")
    if kind == "array":
        return [int(x) for x in re.findall(r"(\d+) 0 R", val)]
    if kind == "xref":
        return [int(x) for x in re.findall(r"(\d+) 0 R", doc.xref_object(int(val.split()[0]), compressed=True))]
    return []


def _set_annots(doc, page, refs: list[int]) -> None:
    text = "[" + " ".join(f"{r} 0 R" for r in refs) + "]"
    kind, val = doc.xref_get_key(page.xref, "Annots")
    if kind == "xref":
        doc.update_object(int(val.split()[0]), text)
    else:
        doc.xref_set_key(page.xref, "Annots", text)


def untag_document(doc) -> dict[str, int]:
    """Removes the accessibility tags (tagged PDF) that are no longer needed once the layers are created:
    structure tree, marked contents (MCID, artifacts), structure references of pages and
    annotations, and the annotations neutralized by the processing. The PDF is no longer “accessible”
    (screen readers, PDF/UA), but it is much lighter."""
    stats = {"blocks": 0, "annotations": 0}
    drop = {x for x in NEUTRALIZED
            if doc.xref_get_key(x, "Rect")[1].replace(" ", "") == "[0000]" and doc.xref_get_key(x, "F")[1] == "2"}
    for page in doc:
        for xref in page.get_contents():
            new, n = unwrap_marked_content(doc.xref_stream(xref))
            if n:
                doc.update_stream(xref, new, compress=True)
                stats["blocks"] += n
        for key in ("StructParents", "Tabs"):
            if doc.xref_get_key(page.xref, key)[0] != "null":
                doc.xref_set_key(page.xref, key, "null")
        refs = _annot_refs(doc, page)
        for r in refs:
            if r not in drop and doc.xref_get_key(r, "StructParent")[0] != "null":
                doc.xref_set_key(r, "StructParent", "null")
        keep = [r for r in refs if r not in drop]
        if len(keep) != len(refs):
            stats["annotations"] += len(refs) - len(keep)
            _set_annots(doc, page, keep)
    cat = doc.pdf_catalog()
    for key in ("StructTreeRoot", "MarkInfo"):
        if doc.xref_get_key(cat, key)[0] != "null":
            doc.xref_set_key(cat, key, "null")
    # the XMP metadata of a PDF/UA claim a conformance that is no longer true
    try:
        mk, mv = doc.xref_get_key(cat, "Metadata")
        if mk == "xref" and b"pdfuaid" in doc.xref_stream(int(mv.split()[0])):
            doc.del_xml_metadata()
    except Exception:
        pass
    return stats



def set_toggle(doc, link, ocg_xref: int, label: str, mode: str = "Toggle") -> None:
    action = f"<< /Type /Action /S /SetOCGState /State [/{mode} {ocg_xref} 0 R] >>"
    doc.xref_set_key(link["xref"], "A", action)
    doc.xref_set_key(link["xref"], "Contents", pdf_text(label))

def parse_cue_spec(spec: str) -> dict:
    """“;w=0.8;d=1,3;p=0;cap=butt” -> thickness, dashes, phase, caps (default values = the former look)."""
    kv = dict(item.split("=", 1) for item in spec.split(";") if "=" in item)
    dash = [float(x) for x in kv["d"].split(",") if x] if "d" in kv else [1.0, 3.0]
    return {"w": float(kv.get("w", 0.8)), "dash": dash, "phase": float(kv.get("p", 0)),
            "cap": {"butt": 0, "round": 1, "square": 2}.get(kv.get("cap", "butt"), 0)}


def add_cue(doc, page, links, ocg_xrefs: tuple, hexcolor: str, spec: str = "") -> None:
    """Stroke of an “ocg-cue” layer: ONE line per line of text, under the zones, VISIBLE ONLY when
    the OCG is hidden. It is drawn in the page CONTENT, in conditional content (OCMD
    /AllOff, or /AnyOff with the parents): viewers often ignore the conditional visibility
    of an annotation, never that of page content.
    `links`: the toggle links of this layer on this page. Their zones lying on the same line
    (equations, pieces of text) are merged.
    `ocg_xrefs`: the layer's OCG, preceded by those of its parents (parent:): the stroke is visible as soon as
    the content is not, that is, when one of them is hidden.
    `spec`: stroke style (see parse_cue_spec)."""
    st = parse_cue_spec(spec)
    rgb = tuple(int(hexcolor[i:i + 2], 16) / 255 for i in (0, 2, 4))
    rects = sorted((l["from"] for l in links), key=lambda r: r.y1)
    rows: list[pymupdf.Rect] = []
    for r in rects:
        if rows and (abs(r.y1 - rows[-1].y1) <= 0.5 * r.height or (
                r.y0 < rows[-1].y1 - 0.5 * r.height and r.y1 > rows[-1].y0 + 0.5 * r.height)):
            cur = rows[-1]
            rows[-1] = pymupdf.Rect(min(cur.x0, r.x0), min(cur.y0, r.y0), max(cur.x1, r.x1), max(cur.y1, r.y1))
        else:
            rows.append(pymupdf.Rect(r))
    fmt = lambda x: f"{x:.4f}".rstrip("0").rstrip(".") or "0"
    dashes = f"[{' '.join(fmt(x) for x in st['dash'])}] {fmt(st['phase'])}" if st["dash"] else None
    ocmd = doc.get_new_xref()
    policy = "AllOff" if len(ocg_xrefs) == 1 else "AnyOff"
    doc.update_object(ocmd, f"<< /Type /OCMD /OCGs [{' '.join(f'{x} 0 R' for x in ocg_xrefs)}] /P /{policy} >>")
    shape = page.new_shape()
    for r in rows:
        y = r.y1 - 0.22 * r.height
        shape.draw_line((r.x0, y), (r.x1, y))
        shape.finish(color=rgb, width=st["w"], dashes=dashes, lineCap=st["cap"], closePath=False, oc=ocmd)
    shape.commit(overlay=True)


def append_annot(doc, page, new_xref: int) -> None:
    """Adds an annotation at the end of /Annots (hence ABOVE the previous ones)."""
    kind, val = doc.xref_get_key(page.xref, "Annots")
    if kind == "array":
        doc.xref_set_key(page.xref, "Annots", val.rstrip()[:-1] + f" {new_xref} 0 R]")
    elif kind == "xref":
        axref = int(val.split()[0])
        arr = doc.xref_object(axref, compressed=True).strip()
        doc.update_object(axref, arr[:-1] + f" {new_xref} 0 R]")
    else:
        raise RuntimeError("Unexpected /Annots entry")

def set_state_all(doc, link, mode: str, xrefs: list[int], suffix: str = "") -> None:
    """SetOCGState action on several OCGs: /ON, /OFF or /Toggle."""
    refs = " ".join(f"{x} 0 R" for x in xrefs)
    action = f"<< /Type /Action /S /SetOCGState /State [/{'Toggle' if mode == 'toggle' else mode.upper()} {refs}] >>"
    doc.xref_set_key(link["xref"], "A", action)
    doc.xref_set_key(link["xref"], "Contents", pdf_text(ALL_LABELS[mode] + suffix))

def set_state_cycle(doc, link, show: int, hide: list[int], label: str) -> None:
    """SetOCGState action: show `show`, hide the OCGs of `hide`."""
    state = f"/ON {show} 0 R"
    if hide:
        state += " /OFF " + " ".join(f"{x} 0 R" for x in hide)
    doc.xref_set_key(link["xref"], "A", f"<< /Type /Action /S /SetOCGState /State [{state}] >>")
    doc.xref_set_key(link["xref"], "Contents", pdf_text(label))

def set_goto(doc, link, on: list[int], off: list[int], label: str) -> None:
    """SetOCGState action: show `on`, hide `off`."""
    parts = []
    if on:
        parts.append("/ON " + " ".join(f"{x} 0 R" for x in on))
    if off:
        parts.append("/OFF " + " ".join(f"{x} 0 R" for x in off))
    doc.xref_set_key(link["xref"], "A", f"<< /Type /Action /S /SetOCGState /State [{' '.join(parts)}] >>")
    doc.xref_set_key(link["xref"], "Contents", pdf_text(label))


def build_step_stack(doc, page, link, mode, loop, direction, keys, ocg_by_key, on_state, warn_once, cyc=False) -> int:
    """Sequential zone: stacks n (+1) annotations in the same place.

    Annotation s = “state s” (s OCGs already displayed), activated by its /OC entry:
      s = 0 (original Typst annotation, the lowest): “all hidden” OCMD;
      replace mode, s >= 1: the OCG of step s-1 is visible (only one active at a time);
      add mode, s >= 1: OCMD with the visibility expression “step s-1 visible AND step s
        hidden” (viewers that handle /VE: only one active); without /VE, fall back to
        “step s-1 visible”, and the topmost active annotation then receives the click.
    The action of annotation s leads to state s+1 (“next” direction) or s-1 (“prev”).
    The target states are written in full (ON for the displayed steps, OFF for the others).
    """
    xs = [ocg_by_key[k] for k in keys]
    n = len(xs)
    st = [on_state[k] for k in keys]
    if (mode == "add" and st != sorted(st, reverse=True)) or (mode == "replace" and sum(st) > 1):
        warn_once(f"  ! ocg-step {keys}: initial states inconsistent with the “{mode}” mode "
                  "(all OCGs should be hidden when opening)")

    def refs(items) -> str:
        return " ".join(f"{x} 0 R" for x in items)

    def goto_state(t: int) -> str:
        if mode == "add":
            on, off = xs[:t], xs[t:]
        else:
            on = [xs[t - 1]] if t >= 1 else []
            off = [x for i, x in enumerate(xs) if i != t - 1]
        parts = ([f"/ON {refs(on)}"] if on else []) + ([f"/OFF {refs(off)}"] if off else [])
        return f"<< /Type /Action /S /SetOCGState /State [{' '.join(parts)}] >>"

    def target(s: int):
        if cyc:  # numbered steps 1..n (ocg-steps): we go back to 1 or n, never to “none”
            if direction == "next":
                return s + 1 if s < n else (1 if loop else None)
            return s - 1 if s > 1 else (n if loop else None)
        if direction == "next":
            return s + 1 if s < n else (0 if loop else None)
        return s - 1 if s > 0 else (n if loop else None)

    def label(s: int) -> str:
        t = target(s)
        if cyc and t is not None:
            return f"{'Next' if direction == 'next' else 'Previous'} step ({t}/{n})"
        if t is None:
            return "Start reached" if direction == "prev" else "Last step reached"
        if direction == "next":
            return "Reset" if t == 0 else f"Next step ({t}/{n}): {keys[t - 1]}"
        return "Go to the last step" if s == 0 else ("Back to the start" if t == 0 else f"Previous step ({t}/{n})")

    def new_ocmd(entry: str) -> int:
        xref = doc.get_new_xref()
        doc.update_object(xref, entry)
        return xref

    def condition(s: int) -> int:
        if s == 0:
            return new_ocmd(f"<< /Type /OCMD /OCGs [{refs(xs)}] /P /AllOff >>")
        if mode == "add" and s < n:
            return new_ocmd(f"<< /Type /OCMD /OCGs [{xs[s - 1]} 0 R] /P /AllOn "
                            f"/VE [/And {xs[s - 1]} 0 R [/Not {xs[s]} 0 R]] >>")
        return xs[s - 1]

    rect = doc.xref_get_key(link["xref"], "Rect")[1]
    for s in range(n + 1):
        t = target(s)
        act = goto_state(t) if t is not None else None
        if s == 0:  # the original Typst annotation
            doc.xref_set_key(link["xref"], "OC", f"{condition(0)} 0 R")
            doc.xref_set_key(link["xref"], "A", act if act else "null")
            doc.xref_set_key(link["xref"], "Contents", pdf_text(label(0)))
            continue
        obj = (f"<< /Type /Annot /Subtype /Link /Rect {rect} /Border [0 0 0] /F 4 /OC {condition(s)} 0 R "
               + (f"/A {act} " if act else "") + f"/Contents {pdf_text(label(s))} >>")
        new = doc.get_new_xref()
        doc.update_object(new, obj)
        append_annot(doc, page, new)
    return 1


def parse_params(text: str) -> dict[str, str]:
    """“key=value&key=value” (percent-encoded values) -> dictionary."""
    out: dict[str, str] = {}
    for item in text.split("&"):
        if "=" in item:
            k, v = item.split("=", 1)
            out[k] = unquote(v)
    return out


def merge_rows(rects: list) -> list:
    """Merges the zones lying on the same line of text (equations, pieces of text)."""
    rows: list[pymupdf.Rect] = []
    for r in sorted(rects, key=lambda r: r.y1):
        if rows and (abs(r.y1 - rows[-1].y1) <= 0.5 * r.height or (
                r.y0 < rows[-1].y1 - 0.5 * r.height and r.y1 > rows[-1].y0 + 0.5 * r.height)):
            cur = rows[-1]
            rows[-1] = pymupdf.Rect(min(cur.x0, r.x0), min(cur.y0, r.y0), max(cur.x1, r.x1), max(cur.y1, r.y1))
        else:
            rows.append(pymupdf.Rect(r))
    return rows


def parse_stroke(spec: str):
    """“RRGGBB;w=…;d=…;p=…;cap=…” (see _cue-spec in ocg_en.typ) -> (colour, style, PDF dashes or None)."""
    hexcolor, _, rest = spec.partition(";")
    st = parse_cue_spec(rest)
    rgb = tuple(int(hexcolor[i:i + 2], 16) / 255 for i in (0, 2, 4))
    fmt = lambda x: f"{x:.4f}".rstrip("0").rstrip(".") or "0"
    dashes = f"[{' '.join(fmt(x) for x in st['dash'])}] {fmt(st['phase'])}" if st["dash"] else None
    return rgb, st, dashes


def decoration_ocg(doc, key: str, on: bool, print_state: str) -> int:
    """OCG of a link decoration: the one that already exists under this name (ocg-link), otherwise an OCG created here, with its
    print state (/Usage/Print and the /AS application dictionary)."""
    if key in OCG_XREFS:
        return OCG_XREFS[key]
    xref = doc.add_ocg(key, on=on, intent="View", usage="Artwork")
    doc.xref_set_key(xref, "Usage/Print", f"<< /PrintState /{print_state} >>")
    cat = doc.pdf_catalog()
    entry = f"<< /Event /Print /OCGs [{xref} 0 R] /Category [/Print] >>"
    kind, val = doc.xref_get_key(cat, "OCProperties/D/AS")
    if kind == "array":
        doc.xref_set_key(cat, "OCProperties/D/AS", val.rstrip()[:-1] + " " + entry + "]")
    else:
        doc.xref_set_key(cat, "OCProperties/D/AS", "[" + entry + "]")
    OCG_XREFS[key] = xref
    return xref


def nest_in_layer(page, shape, inside) -> None:
    """Wraps the drawing of `shape` in a second optional-content tag (the enclosing layer `inside`): it is visible only if
    both layers are. Two nested tags are understood by all readers, unlike the /AllOn policy of a conditional content."""
    if inside is not None and shape.totalcont:
        shape.totalcont = f"/OC /{page._get_optional_content(inside)} BDC\n" + shape.totalcont + "EMC\n"


def process_link_decorations(doc, namer: Namer) -> int:
    """Breakable links (ocg-link-inline): replaces each “ocg-linkdeco” marker link by real links (one per line of
    text) and draws the highlighting line by line in OCGs (see the docstring of the module)."""
    groups: dict = {}  # (page, id) -> (parameters, marker links)
    for page_no, link in marker_links(doc):
        m = LINKDECO_URI.match(link.get("uri") or "")
        if m and link.get("xref"):
            p = parse_params(m.group(1))
            groups.setdefault((page_no, p.get("id", "")), (p, []))[1].append(link)
    done = 0
    for (page_no, _id), (p, links) in groups.items():
        page = doc[page_no]
        rects = [pymupdf.Rect(l["from"]) for l in links]
        for l in links:
            page.delete_link(l)
        for r in rects:
            if "url" in p:
                page.insert_link({"kind": pymupdf.LINK_URI, "from": r, "uri": p["url"]})
            elif "pg" in p:
                page.insert_link({"kind": pymupdf.LINK_GOTO, "from": r, "page": max(int(p["pg"]) - 1, 0),
                                  "to": pymupdf.Point(float(p.get("x", 0)), float(p.get("y", 0)))})
        rows = merge_rows(rects)
        o, rad = float(p.get("o", 1)), float(p.get("r", 0))
        inside = OCG_XREFS.get(namer.key(p["in"], page_no)) if "in" in p else None  # layer that contains the link
        screen = [k for k in ("st", "ln", "f") if k in p]
        if screen:
            xref = decoration_ocg(doc, namer.key(p.get("sc", "links-screen"), page_no), True, "OFF")
            under, over = page.new_shape(), page.new_shape()
            alpha = float(p.get("fa", 1))
            fill = tuple(int(p["f"][i:i + 2], 16) / 255 for i in (0, 2, 4)) if "f" in p else None
            if "st" in p:
                scol, sst, sdash = parse_stroke(p["st"])
            for r in rows:
                box = pymupdf.Rect(r.x0 - o, r.y0 - o, r.x1 + o, r.y1 + o)
                rr = min(0.5, rad / min(box.width, box.height)) if rad > 0 else None
                if "st" in p or fill is not None:
                    sh = over if (fill is not None and alpha < 1) else under
                    sh.draw_rect(box, radius=rr)
                    sh.finish(color=scol if "st" in p else None, fill=fill, width=sst["w"] if "st" in p else 0,
                              dashes=sdash if "st" in p else None, lineCap=sst["cap"] if "st" in p else 0,
                              closePath=True, fill_opacity=alpha, oc=xref)
                if "ln" in p:
                    lcol, lst, ldash = parse_stroke(p["ln"])
                    y = r.y1 - 0.22 * r.height
                    over.draw_line((r.x0, y), (r.x1, y))
                    over.finish(color=lcol, width=lst["w"], dashes=ldash, lineCap=lst["cap"], closePath=False, oc=xref)
            for sh in (under, over):
                nest_in_layer(page, sh, inside)
            under.commit(overlay=False)
            over.commit(overlay=True)
        if "ps" in p:
            xref = decoration_ocg(doc, namer.key(p.get("pr", "links-print"), page_no), False, "ON")
            over = page.new_shape()
            pcol, pst, pdash = parse_stroke(p["ps"])
            for r in rows:
                box = pymupdf.Rect(r.x0 - o, r.y0 - o, r.x1 + o, r.y1 + o)
                rr = min(0.5, rad / min(box.width, box.height)) if rad > 0 else None
                over.draw_rect(box, radius=rr)
                over.finish(color=pcol, width=pst["w"], dashes=pdash, lineCap=pst["cap"], closePath=True, oc=xref)
            nest_in_layer(page, over, inside)
            over.commit(overlay=True)
        done += 1
    return done


def decode_pdf_string(raw: str) -> str:
    """Text of a PDF string read by xref_get_key: literal (with possible parentheses and escapes), hexadecimal or
    UTF-16 with BOM."""
    v = raw.strip()
    if v.startswith("<") and v.endswith(">") and not v.startswith("<<"):
        try:
            b = bytes.fromhex("".join(v[1:-1].split()))
        except ValueError:
            return v
    else:
        if v.startswith("(") and v.endswith(")"):
            v = v[1:-1]
        b = re.sub(r"\\([nrtbf()\\]|[0-7]{1,3})",
                   lambda m: {"n": "\n", "r": "\r", "t": "\t", "b": "\b", "f": "\f"}.get(m.group(1)) or
                   (chr(int(m.group(1), 8)) if m.group(1)[0] in "01234567" else m.group(1)), v).encode("latin-1", "replace")
    if b[:2] == b"\xfe\xff":
        return b[2:].decode("utf-16-be", "replace")
    if b[:3] == b"\xef\xbb\xbf":
        return b[3:].decode("utf-8", "replace")
    try:
        return b.decode("utf-8")
    except UnicodeDecodeError:
        return b.decode("latin-1")


def embedded_files(doc) -> dict[str, int]:
    """Attached files of the PDF: name -> xref of the file specification, read in the /Names/EmbeddedFiles tree
    (the one pdf.attach fills; it can be direct, indirect or split into /Kids)."""
    found: dict[str, int] = {}

    def node(text: str, depth: int = 0) -> None:
        if depth > 8:
            return
        m = re.search(r"/Names\s*\[(.*?)\]", text, re.S)
        if m:
            for s, ref in re.findall(r"(\((?:\\.|[^\\)])*\)|<[0-9A-Fa-f\s]*>)\s*(\d+)\s+0\s+R", m.group(1)):
                found.setdefault(decode_pdf_string(s), int(ref))
        m = re.search(r"/Kids\s*\[(.*?)\]", text, re.S)
        if m:
            for ref in re.findall(r"(\d+)\s+0\s+R", m.group(1)):
                node(doc.xref_object(int(ref), compressed=True), depth + 1)

    try:
        names_kind, names_val = doc.xref_get_key(doc.pdf_catalog(), "Names")
        if names_kind == "xref":
            names_val = doc.xref_object(int(names_val.split()[0]), compressed=True)
        m = re.search(r"/EmbeddedFiles\s*(\d+)\s+0\s+R", names_val)
        node(doc.xref_object(int(m.group(1)), compressed=True) if m else names_val)
    except Exception:
        pass
    return found


def filespec_xref(doc, name: str):
    """xref of the file specification (pdf.attach) whose name is `name`. Looks first in the tree of attached files, then
    among all the objects that have an /EF entry (name read in /UF or /F)."""
    norm = lambda s: unicodedata.normalize("NFC", s).replace("\\", "/")
    files = {norm(k): v for k, v in embedded_files(doc).items()}
    want = norm(name)
    if want in files:
        return files[want]
    for cand in (want.rsplit("/", 1)[-1], ):
        hits = [v for k, v in files.items() if k.rsplit("/", 1)[-1] == cand or k.casefold() == want.casefold()]
        if len(hits) == 1:
            return hits[0]
    for x in range(1, doc.xref_length()):
        try:
            if doc.xref_get_key(x, "EF")[0] in ("null", "unknown"):
                continue
            for key in ("UF", "F"):
                kind, val = doc.xref_get_key(x, key)
                if kind == "string" and norm(decode_pdf_string(val)) == want:
                    return x
        except Exception:
            continue
    return None


def embfile_name(doc, name: str):
    """Name, as PyMuPDF knows it, of the attached file designated by `name` (exact name, otherwise the same file name
    without the folder or ignoring case if there is only one)."""
    norm = lambda s: unicodedata.normalize("NFC", s).replace("\\", "/")
    names = list(doc.embfile_names())
    want = norm(name)
    for n in names:
        if norm(n) == want:
            return n
    hits = [n for n in names if norm(n).rsplit("/", 1)[-1] == want.rsplit("/", 1)[-1] or norm(n).casefold() == want.casefold()]
    return hits[0] if len(hits) == 1 else None


def add_attach_copy(doc, page, rect, real: str, label: str) -> int:
    """Fallback when the file specification could not be found: a "file attachment" annotation that contains its own
    copy of the file (read back by PyMuPDF), placed instead of the button, with an empty appearance."""
    return page.add_file_annot(pymupdf.Point(rect.x0, rect.y0), doc.embfile_get(real), real, desc=label).xref


def place_attach_copy(doc, page, xref: int, rect) -> None:
    """Place l'annotation de secours sur le bouton et lui donne une apparence vide. À faire une fois toutes les annotations
    créées : PyMuPDF réécrit sinon l'emplacement de celles qui existent déjà."""
    h = page.rect.height
    ap = doc.get_new_xref()
    doc.update_object(ap, f"<< /Type /XObject /Subtype /Form /BBox [0 0 {rect.width:.3f} {rect.height:.3f}] /Resources << >> >>")
    doc.update_stream(ap, b"q Q", new=True)
    doc.xref_set_key(xref, "Rect", f"[{rect.x0:.3f} {h - rect.y1:.3f} {rect.x1:.3f} {h - rect.y0:.3f}]")
    doc.xref_set_key(xref, "AP", f"<< /N {ap} 0 R >>")


def add_attach_annot(doc, page, rect, fs: int, label: str) -> None:
    """“File attachment” annotation on `rect`, designating the file already attached (/FS); empty appearance: the button is drawn
    by Typst."""
    h = page.rect.height
    w, ht = rect.width, rect.height
    ap = doc.get_new_xref()
    doc.update_object(ap, f"<< /Type /XObject /Subtype /Form /BBox [0 0 {w:.3f} {ht:.3f}] /Resources << >> >>")
    doc.update_stream(ap, b"q Q", new=True)
    annot = doc.get_new_xref()
    doc.update_object(annot, (f"<< /Type /Annot /Subtype /FileAttachment /Rect [{rect.x0:.3f} {h - rect.y1:.3f} {rect.x1:.3f} "
                              f"{h - rect.y0:.3f}] /FS {fs} 0 R /Name /PushPin /F 4 /Border [0 0 0] /Contents {pdf_text(label)} "
                              f"/P {page.xref} 0 R /AP << /N {ap} 0 R >> >>"))
    try:
        append_annot(doc, page, annot)
    except RuntimeError:
        doc.xref_set_key(page.xref, "Annots", f"[{annot} 0 R]")


NOTE_ICONS = ("Note", "Comment", "Help", "Insert", "Key", "NewParagraph", "Paragraph")


def process_annotations(doc) -> dict[str, int]:
    """Annotations of annot_en.typ: replaces the “annot-note”, “annot-hl” and “annot-attach” marker links by
    real PDF annotations (note, text markup, file attachment)."""
    stats = {"note": 0, "hl": 0, "attach": 0}
    found: dict = {}  # (page, kind, id) -> (parameters, marker links)
    for page_no, link in marker_links(doc):
        m = ANNOT_URI.match(link.get("uri") or "")
        if m and link.get("xref"):
            p = parse_params(m.group(2))
            found.setdefault((page_no, m.group(1), p.get("id", "")), (p, []))[1].append(link)
    rgb = lambda h: tuple(int(h[i:i + 2], 16) / 255 for i in (0, 2, 4))
    attach_jobs = []
    for (page_no, kind, _id), (p, links) in found.items():
        page = doc[page_no]
        rects = [pymupdf.Rect(l["from"]) for l in links]
        for l in links:
            page.delete_link(l)
        color = rgb(p["c"]) if "c" in p else (1, 1, 0)
        flags = 4 if p.get("print") == "1" else 0
        if kind == "note":
            r = rects[0]
            x = {"left": 8.0, "right": page.rect.width - 28.0}.get(p.get("side", ""), r.x0)
            icon = p.get("icon", "Note")
            a = page.add_text_annot(pymupdf.Point(x, r.y0), p.get("msg", "") or " ", icon=icon if icon in NOTE_ICONS else "Note")
            a.set_colors(stroke=color)
            a.set_info(content=p.get("msg", ""), title=p.get("title", ""))
            a.set_flags(flags | 24)  # NoZoom + NoRotate: the icon keeps its size
            if p.get("open") == "1":
                a.set_open(True)
            a.update()
            stats["note"] += 1
        elif kind == "hl":
            add = {"highlight": page.add_highlight_annot, "underline": page.add_underline_annot,
                   "strikeout": page.add_strikeout_annot, "squiggly": page.add_squiggly_annot}[p.get("kind", "highlight")]
            a = add(quads=merge_rows(rects))
            a.set_colors(stroke=color)
            a.set_info(content=p.get("msg", ""), title=p.get("title", ""))
            if "op" in p:
                a.set_opacity(float(p["op"]))
            a.set_flags(flags)
            a.update()
            stats["hl"] += 1
        else:
            attach_jobs.append((page_no, p, rects[0]))
    # "file attachment" annotations: written by hand, after the others, so as not to mix the two ways of writing /Annots
    late = []  # annotations de secours à placer une fois toutes les autres créées
    for page_no, p, rect in attach_jobs:
        name = p.get("name", "")
        fs = filespec_xref(doc, name)
        page = doc[page_no]
        if fs is not None:
            add_attach_annot(doc, page, rect, fs, p.get("msg") or name)
        else:
            real = embfile_name(doc, name)
            if real is None:
                print(f"  ! annot-attach: no attached file named “{name}” (pdf.attach or embed: true); known attached files: {list(doc.embfile_names()) or 'none'}")
                continue
            print(f"  ~ annot-attach: “{name}” found under the name “{real}”, but its file specification is unreadable: the button gets a copy of the file")
            late.append((page, add_attach_copy(doc, page, rect, real, p.get("msg") or name), rect))
        stats["attach"] += 1
    for page, xref, rect in late:
        place_attach_copy(doc, page, xref, rect)
    return stats


def marker_links(doc):
    """(page number, link) for the link annotations whose address is an annotation or breakable-link marker, read
    directly in /Annots: get_links() no longer fills in the xrefs as soon as a link has been neutralized (named layers)."""
    for page_no, page in enumerate(doc):
        h = page.rect.height
        for x in _annot_refs(doc, page):
            kind, uri = doc.xref_get_key(x, "A/URI")
            if kind != "string" or not (LINKDECO_URI.match(uri) or ANNOT_URI.match(uri)):
                continue
            nums = [float(t) for t in doc.xref_get_key(x, "Rect")[1].strip("[] ").split()]
            yield page_no, {"xref": x, "uri": uri, "from": pymupdf.Rect(nums[0], h - nums[3], nums[2], h - nums[1])}


def has_marks(doc) -> bool:
    """True if the PDF contains an annotation or breakable-link marker link."""
    return any(LINKDECO_URI.match(u) or ANNOT_URI.match(u) for u in ((link.get("uri") or "") for _p, link in links_of(doc)))


def only_marks(doc) -> bool:
    """True if the PDF contains only annotation or breakable-link marker links (no layer marker)."""
    uris = [(link.get("uri") or "") for _p, link in links_of(doc)]
    marks = [u for u in uris if LINKDECO_URI.match(u) or ANNOT_URI.match(u)]
    return bool(marks) and not any(u.startswith("ocg-") and not LINKDECO_URI.match(u) for u in uris)


def process_named(doc, initially_on: bool, namer: Namer, strip_pats: list[str], reveal_pats: list[str],
                  force: bool = False, usage_opts: dict | None = None):
    """Named mode: one OCG per key (name, possibly prefixed by its scope)."""
    defs = collect_defs(doc, namer)
    radio = collect_radio(doc, namer)
    cycles = collect_cycle(doc, namer)
    conds = collect_conds(doc)
    steps = collect_steps(doc, namer)

    warned: set[str] = set()

    def warn_once(msg: str) -> None:  # a link spanning two lines gives two annotations
        if msg not in warned:
            warned.add(msg)
            print(msg)

    # initial state of each key (the first definition decides)
    on_state: dict[str, bool] = {}
    for n in sorted(defs):
        key, on = defs[n]
        on_state.setdefault(key, initially_on or on)

    # numbered steps (ocg-steps): n control OCGs “id-1” … “id-n”, with no content of their own
    steps_decl: dict[str, list[str]] = {}
    for idkey, n_steps, start in steps:
        if idkey in steps_decl:
            warn_once(f"  ! ocg-steps “{idkey}” declared twice (the first one is kept)")
            continue
        steps_decl[idkey] = [f"{idkey}-{i}" for i in range(1, n_steps + 1)]
        for i, key in enumerate(steps_decl[idkey], 1):
            on_state.setdefault(key, initially_on or i == start)

    # removed layers: “strip” (content deleted) or “reveal” (content always visible)
    fate: dict[str, str] = {}
    for key in on_state:
        if matches(key, strip_pats):
            fate[key] = "strip"
        elif matches(key, reveal_pats):
            fate[key] = "reveal"
    for pats, what in ((strip_pats, "--strip"), (reveal_pats, "--reveal")):
        for p in pats:
            if not any(matches(k, [p]) for k in on_state):
                print(f"  ! {what} “{p}”: no layer matches")
    kept = {k: v for k, v in on_state.items() if k not in fate}

    # “child” layers (ocg-layer(…, parent: …)): the content is visible only if the parent is too
    parent_of: dict[str, str] = {}
    for key, par in collect_parents(doc, namer).items():
        if key not in on_state:
            continue
        if par == key:
            warn_once(f"  ! layer “{key}”: it cannot be its own parent (ignored)")
        elif par not in on_state:
            warn_once(f"  ! layer “{key}”: parent “{par}” unknown (ignored)")
        else:
            parent_of[key] = par
    for key in list(parent_of):  # cycles: we cut at the layer where they are detected
        seen, cur = [key], key
        while cur in parent_of:
            cur = parent_of[cur]
            if cur in seen:
                warn_once(f"  ! parents in a loop ({' > '.join(seen + [cur])}): the parent of “{key}” is ignored")
                parent_of.pop(key, None)
                break
            seen.append(cur)

    def ancestors(key: str) -> list[str]:
        chain, cur = [], key
        while cur in parent_of:
            cur = parent_of[cur]
            chain.append(cur)
        return chain[::-1]

    # a group is created / completed by every ocg-cycle(group, name, …) that cites it
    raw: list[list] = [[gid, list(names)] for gid, names in radio]
    raw += [[idkey, list(keys)] for idkey, keys in steps_decl.items()]  # only one step visible at a time
    index: dict[str, int] = {}
    for i, (gid, _names) in enumerate(raw):
        if gid and gid not in index:
            index[gid] = i
    added: dict[str, list[str]] = {}
    for gid, name in cycles:
        if gid not in index:
            raw.append([gid, []])
            index[gid] = len(raw) - 1
        if name not in raw[index[gid]][1]:
            raw[index[gid]][1].append(name)
            added.setdefault(gid, []).append(name)

    # radio groups: at most one member visible when opening
    radio_groups: list[list[str]] = []
    group_by_id: dict[str, list[str]] = {}
    seen: set[str] = set()
    for gid, grp in raw:
        members = []
        for x in grp:
            label = f" « {gid} »" if gid else ""
            if x in fate:
                continue
            if x not in kept:
                print(f"  ! radio group{label}: no OCG named “{x}”")
            elif x in seen:
                print(f"  ! radio group{label}: “{x}” already belongs to another group (ignored here)")
            else:
                members.append(x)
                seen.add(x)
        lit = [x for x in members if kept[x]]
        if len(lit) > 1:
            print(f"  ! radio group {members}: {len(lit)} OCGs visible when opening, "
                  f"only “{lit[0]}” is kept")
            for x in lit[1:]:
                kept[x] = False
        if members:
            radio_groups.append(members)
            extra = [x for x in added.get(gid, []) if x in members]
            if extra:
                print(f"  group “{gid}”: {members} (added by ocg-cycle: {extra})")
            if gid:
                if gid in group_by_id:
                    print(f"  ! ocg-radio: the group identifier “{gid}” is used twice (the first one is kept)")
                else:
                    group_by_id[gid] = members

    ocg_by_key: dict[str, int] = {}
    for key, on in kept.items():
        ocg_by_key[key] = doc.add_ocg(key, on=on, intent="View", usage="Artwork")
    if any(par in ocg_by_key for key, par in parent_of.items() if key in ocg_by_key):
        # Layers panel: a child is filed under its parent ([A [B C]] = B and C under A)
        children: dict[str, list[str]] = {}
        for key in ocg_by_key:
            if parent_of.get(key) in ocg_by_key:
                children.setdefault(parent_of[key], []).append(key)

        def order_of(key: str) -> str:
            sub_nodes = " ".join(order_of(c) for c in children.get(key, []))
            return f"{ocg_by_key[key]} 0 R" + (f" [{sub_nodes}]" if sub_nodes else "")

        roots = [k for k in ocg_by_key if parent_of.get(k) not in ocg_by_key]
        doc.xref_set_key(doc.pdf_catalog(), "OCProperties/D/Order", "[" + " ".join(order_of(k) for k in roots) + "]")
    # usage states (print, view, export): Usage/<Print|View|Export> of each OCG concerned
    # + application dictionaries /AS (one per event)
    declared = collect_usage(doc, namer)
    usage: dict[str, dict[str, str]] = {cat: {} for cat in USAGE_KEYS}
    for key, cats in declared.items():
        if key in ocg_by_key:
            for cat, mode in cats.items():
                usage[cat][key] = mode
    for cat in USAGE_KEYS:
        opts = (usage_opts or {}).get(cat, {})
        for pats, what, mode in ((opts.get("on", []), f"--{cat}-on", "always"), (opts.get("off", []), f"--{cat}-off", "never"),
                                 (opts.get("auto", []), f"--{cat}-auto", None)):
            for pat in pats:
                hit = [k for k in ocg_by_key if matches(k, [pat])]
                if not hit:
                    print(f"  ! {what} “{pat}”: no layer matches")
                for k in hit:
                    if mode is None:
                        usage[cat].pop(k, None)
                    else:
                        usage[cat][k] = mode
    as_entries = []
    for cat, (dict_key, state_key) in USAGE_KEYS.items():
        for key, mode in usage[cat].items():
            doc.xref_set_key(ocg_by_key[key], f"Usage/{dict_key}", f"<< /{state_key} /{'ON' if mode == 'always' else 'OFF'} >>")
        if usage[cat]:
            refs_u = " ".join(f"{ocg_by_key[k]} 0 R" for k in usage[cat])
            as_entries.append(f"<< /Event /{dict_key} /OCGs [{refs_u}] /Category [/{dict_key}] >>")
    if as_entries:
        doc.xref_set_key(doc.pdf_catalog(), "OCProperties/D/AS", "[" + " ".join(as_entries) + "]")
    print_modes = usage["print"]
    radio_names = {x for grp in radio_groups for x in grp}
    if radio_groups:
        arr = "[" + " ".join("[" + " ".join(f"{ocg_by_key[x]} 0 R" for x in g) + "]" for g in radio_groups) + "]"
        doc.xref_set_key(doc.pdf_catalog(), "OCProperties/D/RBGroups", arr)

    # ---- conditional content (ocg-when): expression on OCGs -> OCMD
    def combine(op, parts):
        const = lambda v: ("const", v)
        if op == "and":
            parts = [p for p in parts if p != const(True)]
            if any(p == const(False) for p in parts):
                return const(False)
            if not parts:
                return const(True)
        else:
            parts = [p for p in parts if p != const(False)]
            if any(p == const(True) for p in parts):
                return const(True)
            if not parts:
                return const(False)
        return parts[0] if len(parts) == 1 else (op, parts)

    def of_key(key, who="ocg-when"):
        if key in ocg_by_key:
            return ("ocg", ocg_by_key[key])
        if fate.get(key) == "reveal":
            return ("const", True)
        if fate.get(key) == "strip":
            return ("const", False)
        warn_once(f"  ! {who}: no OCG named “{key}” (condition considered false)")
        return ("const", False)

    def lower(node, page_no):
        kind = node[0]
        if kind == "name":
            return of_key(namer.key(node[1], page_no))
        if kind == "steps":
            idkey = namer.key(node[1], page_no)
            keys = steps_decl.get(idkey)
            if keys is None:
                warn_once(f"  ! steps “{idkey}” not declared (ocg-steps): condition considered false")
                return ("const", False)
            a, b = max(node[2], 1), (len(keys) if node[3] is None else min(node[3], len(keys)))
            return combine("or", [of_key(keys[i - 1]) for i in range(a, b + 1)])
        if kind == "not":
            sub = lower(node[1], page_no)
            return ("const", not sub[1]) if sub[0] == "const" else ("not", sub)
        return combine(kind, [lower(c, page_no) for c in node[1]])

    def ocgs_in(node) -> list[int]:
        if node[0] == "ocg":
            return [node[1]]
        return [x for c in ([node[1]] if node[0] == "not" else node[1]) for x in ocgs_in(c)]

    def ve(node) -> str:
        if node[0] == "ocg":
            return f"{node[1]} 0 R"
        if node[0] == "not":
            return f"[/Not {ve(node[1])}]"
        return f"[/{'And' if node[0] == 'and' else 'Or'} " + " ".join(ve(c) for c in node[1]) + "]"

    def exact_policy(node):
        """(policy, OCG) if the expression is written exactly with an OCMD policy
        (AllOn, AnyOn, AllOff): no need for /VE, better handled by viewers."""
        def leaves(children):
            return [c[1] for c in children] if all(c[0] == "ocg" for c in children) else None
        if node[0] in ("and", "or"):
            xs = leaves(node[1])
            if xs:
                return ("AllOn" if node[0] == "and" else "AnyOn"), xs
        if node[0] == "not":
            child = node[1]
            if child[0] == "ocg":
                return "AllOff", [child[1]]
            if child[0] == "or":  # “not (a or b)” = all hidden
                xs = leaves(child[1])
                if xs:
                    return "AllOff", xs
            # “not (a and b)” (AnyOff) goes through /VE: MuPDF (Sumatra) handles this policy poorly
        return None

    def fallback_policy(node) -> str:  # for viewers that ignore /VE (approximation)
        if node[0] == "not" and node[1][0] == "ocg":
            return "AllOff"
        if node[0] == "and" and all(c[0] == "ocg" for c in node[1]):
            return "AllOn"
        return "AnyOn"

    ocmd_cache: dict[str, int] = {}

    def cond_target(k):
        expr, page_no = conds[k]
        return node_target(lower(parse_expr(expr), page_no))

    def node_target(node):
        if node == ("const", True):
            return "reveal"
        if node == ("const", False):
            return "strip"
        if node[0] == "ocg":
            return node[1]
        sig = repr(node)
        if sig not in ocmd_cache:
            exact = exact_policy(node)
            xref = doc.get_new_xref()
            if exact:  # policy only, without /VE
                pol, xs = exact
                doc.update_object(xref, f"<< /Type /OCMD /OCGs [{' '.join(f'{x} 0 R' for x in dict.fromkeys(xs))}] /P /{pol} >>")
            else:  # mixed expression: /VE, with an approximation for viewers that ignore it
                xs = list(dict.fromkeys(ocgs_in(node)))
                doc.update_object(xref, f"<< /Type /OCMD /OCGs [{' '.join(f'{x} 0 R' for x in xs)}] "
                                        f"/P /{fallback_policy(node)} /VE {ve(node)} >>")
            ocmd_cache[sig] = xref
        return ocmd_cache[sig]

    def resolve(_kind, k):
        if k in conds:
            return cond_target(k)
        if k not in defs:
            print(f"  ! artifact no. {k} without a matching ocg-def / ocg-cond link (left as is)")
            return None
        key = defs[k][0]
        if key in fate:
            return fate[key]
        chain = ancestors(key)
        if not chain:
            return ocg_by_key[key]
        # child layer: visible only if all its ancestors are (OCMD /AllOn, or “reveal” / “strip”)
        return node_target(combine("and", [of_key(a, "parent") for a in chain] + [("ocg", ocg_by_key[key])]))

    total, _used = replace_markers(doc, resolve, accept={"correction"})
    if total == 0 and (defs or conds):
        raise SystemExit("Error: no /Watermark marker in the PDF although the document declares layers. "
                         "The PDF was probably compiled WITHOUT accessibility tags (Typst's --no-pdf-tags option): "
                         "pdf.artifact writes its markers only in a tagged PDF. Recompile with the tags (the "
                         "default), then add --untag here to remove them.")
    if total != len(defs) + len(conds):
        msg = (f"{total} /Watermark artifact(s) for {len(defs) + len(conds)} declared layer(s) or conditional content(s) (ocg-def / ocg-cond links): "
               "the “n-th artifact = n-th layer” association is broken and the names would be shifted.\n"
               "Possible causes: a layer nested in another one (or a PDF produced with an old "
               "version of ocg_en.typ that accepted it), a layer split by a page break, another "
               "pdf.artifact(kind: \"watermark\") in the document.")
        if not force:
            raise SystemExit("Error: " + msg + "\nFix the document, or use --force to produce the PDF anyway "
                             "(at your own risk).")
        print("  ! " + msg + "\n  --force: the PDF is produced anyway.")

    def lookup(key: str, who: str):
        """xref of the OCG, or None (removed on purpose: silent; unknown: warning)."""
        if key in ocg_by_key:
            return ocg_by_key[key]
        if key not in fate:
            warn_once(f"  ! {who}: no OCG named “{key}”")
        return None

    toggles = 0
    hover_n = 0
    cue_groups: dict = {}  # (page, layer, colour, style, xref) -> ocg-cue toggle links
    for page_no, link in links_of(doc):
        uri = link.get("uri") or ""
        page = doc[page_no]
        if not link.get("xref"):
            continue
        if DEF_URI.match(uri) or RADIO_URI.match(uri) or COND_URI.match(uri) or STEPS_URI.match(uri):
            hide_annot(doc, link)
            continue

        mn = STEPNAV_URI.match(uri)
        if mn:
            idkey = namer.key(mn.group(3), page_no)
            controls = steps_decl.get(idkey)
            if controls is None:
                warn_once(f"  ! ocg-steps-zone: steps “{idkey}” not declared (ocg-steps)")
                hide_annot(doc, link)
                continue
            keys = [x for x in controls if x in ocg_by_key]
            if keys:
                toggles += build_step_stack(doc, page, link, "replace", mn.group(2) == "1", mn.group(1),
                                            keys, ocg_by_key, kept, warn_once, cyc=True)
            else:
                hide_annot(doc, link)
            continue

        mo = STEPGO_URI.match(uri)
        if mo:
            idkey, k_go = namer.key(mo.group(1), page_no), int(mo.group(2))
            controls = steps_decl.get(idkey)
            if controls is None or not 1 <= k_go <= len(controls):
                warn_once(f"  ! ocg-steps-goto: step {k_go} not found in “{idkey}”")
                hide_annot(doc, link)
            elif controls[k_go - 1] not in ocg_by_key:
                hide_annot(doc, link)
            else:
                set_state_cycle(doc, link, ocg_by_key[controls[k_go - 1]],
                                [ocg_by_key[x] for i, x in enumerate(controls) if i != k_go - 1 and x in ocg_by_key],
                                f"Go to step {k_go}/{len(controls)}")
                toggles += 1
            continue

        mh = HOVER_URI.match(uri)
        if mh:
            xs = [x for x in (lookup(namer.key(t, page_no), "ocg-hover") for t in mh.group(2).split(",") if t)
                  if x is not None]
            if not xs:
                hide_annot(doc, link)
                continue
            refs = " ".join(f"{x} 0 R" for x in xs)
            on_mode, off_mode = ("ON", "OFF") if mh.group(1) == "show" else ("OFF", "ON")
            act = lambda m: f"<< /Type /Action /S /SetOCGState /State [/{m} {refs}] >>"
            # Acrobat and Foxit run enter/exit actions only on a form field:
            # we add a transparent “pushbutton” (Widget, /Ff 65536), and we neutralize the
            # original link (it stays in the tagged structure, but with no area or action).
            rect = doc.xref_get_key(link["xref"], "Rect")[1]
            hide_annot(doc, link)
            hover_n += 1
            label = ("Hover: show " if mh.group(1) == "show" else "Hover: hide ") + mh.group(2)
            obj = (f"<< /Type /Annot /Subtype /Widget /Rect {rect} /F 4 /FT /Btn /Ff 65536 /T (ocg-hover-{hover_n}) /H /N "
                   f"/AA << /E {act(on_mode)} /X {act(off_mode)} >> /Contents {pdf_text(label)} >>")
            new = doc.get_new_xref()
            doc.update_object(new, obj)
            append_annot(doc, page, new)
            toggles += 1
            continue

        ms = STEP_URI.match(uri)
        if ms:
            keys: list[str] = []
            for t in ms.group(4).split(","):
                if t:
                    k = namer.key(t, page_no)
                    if lookup(k, "ocg-step") is not None and k not in keys:
                        keys.append(k)
            if keys:
                toggles += build_step_stack(doc, page, link, ms.group(1), ms.group(2) == "1",
                                            ms.group(3) or "next", keys, ocg_by_key, kept, warn_once)
            else:
                hide_annot(doc, link)
            continue

        mg = GOTO_URI.match(uri)
        if mg:
            k_upto = int(mg.group(1))
            toks = [namer.key(t, page_no) for t in mg.group(2).split(",") if t]
            on = [lookup(k, "ocg-goto") for k in toks[:k_upto]]
            off = [lookup(k, "ocg-goto") for k in toks[k_upto:]]
            on, off = [x for x in on if x is not None], [x for x in off if x is not None]
            if on or off:
                set_goto(doc, link, on, off, f"Go to step {k_upto}/{len(toks)}")
                toggles += 1
            else:
                hide_annot(doc, link)
            continue

        mc = CYCLE_URI.match(uri)
        if mc:
            gid, name = namer.key(mc.group(1), page_no), namer.key(mc.group(2), page_no)
            members = group_by_id.get(gid)
            if name in fate:
                hide_annot(doc, link)
            elif members is None:
                warn_once(f"  ! ocg-cycle: no ocg-radio(group: \"{gid}\") group")
            elif name not in members:
                warn_once(f"  ! ocg-cycle: “{name}” does not belong to the group “{gid}” {members}")
            else:
                set_state_cycle(doc, link, ocg_by_key[name],
                                [ocg_by_key[x] for x in members if x != name], f"Show: {name}")
                toggles += 1
            continue

        ma = ALL_URI.match(uri)
        if ma:
            wanted = namer.all_targets(ma.group(2), page_no, list(ocg_by_key))
            targets = [x for x in (lookup(k, "ocg-zone-all") for k in wanted) if x is not None]
            if ma.group(1) != "off":
                for grp in radio_groups:
                    n_in = [x for x in grp if ocg_by_key[x] in targets]
                    if len(n_in) > 1:
                        print(f"  ! ocg-zone-all “{ma.group(1)}” targets several members of the same "
                              f"radio group {n_in}: the result depends on the viewer")
            if targets:
                set_state_all(doc, link, ma.group(1), targets,
                              f" ({', '.join(wanted)})" if ma.group(2) and not ma.group(2).startswith("@") else "")
                toggles += 1
            else:
                hide_annot(doc, link)
            continue

        m = TOGGLE_URI.match(uri)
        mq = None if m else CUE_URI.match(uri)  # ocg-cue:RRGGBB:name = ocg-toggle + dotted line when hidden
        if m or mq:
            key = namer.key(mq.group(3) if mq else m.group(1), page_no)
            xref = lookup(key, "ocg-zone")
            if xref is None:
                hide_annot(doc, link)
            elif key in radio_names:  # radio button: we select, we do not toggle
                others = [ocg_by_key[x] for g in radio_groups if key in g for x in g if x != key]
                set_state_cycle(doc, link, xref, others, f"Show: {key}")
                toggles += 1
            else:
                set_toggle(doc, link, xref, f"Show / hide: {key}")
                if mq:
                    chain_x = tuple(ocg_by_key[a] for a in ancestors(key) if a in ocg_by_key) + (xref,)
                    cue_groups.setdefault((page_no, key, mq.group(1), mq.group(2), chain_x), []).append(link)
                toggles += 1

    for (page_no, _key, hexcolor, spec, chain_x), group in cue_groups.items():
        add_cue(doc, doc[page_no], group, chain_x, hexcolor, spec)

    info = f"Named mode: {len(ocg_by_key)} OCG ({', '.join(ocg_by_key)}), {total} block(s) filed"
    if radio_groups:
        info += f", {len(radio_groups)} radio group(s)"
    for cat, label in (("print", "printing"), ("view", "display"), ("export", "export")):
        if usage[cat]:
            info += f", {label} forced for {len(usage[cat])} layer(s)"
    print(info)
    for what, label in (("strip", "removed"), ("reveal", "made visible")):
        gone = [k for k, v in fate.items() if v == what]
        if gone:
            print(f"  layer(s) {label}: {', '.join(gone)}")
    OCG_XREFS.update(ocg_by_key)
    return toggles


def process_legacy(doc, initially_on: bool, only: str | None):
    """Legacy mode: gap (redaction) and correction (watermark), numbered."""
    gaps: list[int] = []
    corrs: list[int] = []

    def resolve(kind, _k):
        if only is not None and kind != only:
            return None
        if kind == "gap":
            gaps.append(doc.add_ocg(f"Gap {len(gaps) + 1}", on=initially_on, intent="View", usage="Artwork"))
            return gaps[-1]
        corrs.append(doc.add_ocg(f"Correction {len(corrs) + 1}", on=initially_on, intent="View", usage="Artwork"))
        return corrs[-1]

    replace_markers(doc, resolve, accept={"gap", "correction"})

    toggles = 0
    for page in doc:
        for link in page.get_links():
            uri = link.get("uri") or ""
            ma = ALL_URI.match(uri)
            if ma and link.get("xref") and (gaps or corrs):
                set_state_all(doc, link, ma.group(1), gaps + corrs)
                toggles += 1
                continue
            m = TOGGLE_URI.match(uri)
            if not m or not link.get("xref"):
                continue
            lm = LEGACY_TOGGLE.match(m.group(1))
            if not lm:
                continue
            targets = corrs if lm.group(1) == "c" else gaps
            idx = int(lm.group(2))
            if idx >= len(targets):
                print(f"  ! link {link['uri']} without a matching OCG ({len(targets)} available)")
                continue
            set_toggle(doc, link, targets[idx], "Show / hide the answer")
            toggles += 1
    print(f"Legacy mode: {len(gaps)} gap, {len(corrs)} correction")
    if not gaps and not corrs:
        print("  ! No layer marker found: this PDF has already been post-processed, or it was compiled without accessibility tags "
              "(--no-pdf-tags) although pdf.artifact needs them. (Options such as --untag still apply.)")
    return toggles

def describe_oc(doc, xref: int, ocgs) -> str:
    """Readable text for the /OC entry of an annotation (OCG or OCMD)."""
    if xref in ocgs:
        return f"« {ocgs[xref]['name']} » visible"
    obj = doc.xref_object(xref, compressed=True)
    nm = lambda t: ocgs[int(t)]["name"]
    ve = re.search(r"/VE(\[.*\])", obj)
    if ve:
        txt = re.sub(r"(\d+) 0 R", lambda m: nm(m.group(1)), ve.group(1))
        return "expression " + txt.replace("[", "(").replace("]", ")").replace("/", "")
    pol = re.search(r"/P/(\w+)", obj)
    members = [nm(t) for t in re.findall(r"(\d+) 0 R", re.search(r"/OCGs\[(.*?)\]", obj).group(1))]
    return f"{pol.group(1) if pol else 'AnyOn'} {members}"

def report(path: Path) -> None:
    """Displays the OCGs, their initial state, the contents that use them and the links."""
    doc = pymupdf.open(path)
    ocgs = doc.get_ocgs()
    print(f"{path}: {len(ocgs)} OCG")
    for xref, info in ocgs.items():
        obj = doc.xref_object(xref, compressed=True)
        flat = obj.replace(" ", "")
        pr = ""
        for cat, (label, st) in (("Print", ("printing", "PrintState")), ("View", ("display", "ViewState")),
                                 ("Export", ("export", "ExportState"))):
            um = re.search(rf"/{cat}<<[^>]*?/{st}/(ON|OFF)", flat)
            if um:
                pr += f"  [{label}: {'always' if um.group(1) == 'ON' else 'never'}]"
        print(f"  xref {xref:>4}  {info['name']:<18} {'visible' if info['on'] else 'hidden'}{pr}")
    order = doc.xref_get_key(doc.pdf_catalog(), "OCProperties/D/Order")[1]
    print("  /Order:", order)
    rb = doc.xref_get_key(doc.pdf_catalog(), "OCProperties/D/RBGroups")[1]
    if rb not in ("[]", "null"):
        names = {x: v["name"] for x, v in ocgs.items()}
        print("  /RBGroups:", " ".join("[" + ", ".join(names[int(x)] for x in grp.split(" 0 R") if x.strip()) + "]"
              for grp in re.findall(r"\[([^\[\]]*)\]", rb[1:-1])))
    left = 0
    for page_no, page in enumerate(doc):
        data = b"".join(doc.xref_stream(x) for x in page.get_contents())
        used = re.findall(rb"/OC\s*/(OC\d+)\s*BDC", data)
        print(f"  page {page_no + 1}: {len(used)} /OC block(s) in the content")
        for xref in re.findall(r"(\d+) 0 R", doc.xref_get_key(page.xref, "Annots")[1]):
            obj = doc.xref_object(int(xref), compressed=True)
            oc = re.search(r"/OC (\d+) 0 R", obj)
            if "SetOCGState" in obj or oc:
                parts: list[str] = []
                if "SetOCGState" in obj:
                    states = re.findall(r"/State\[(.*?)\]", obj)
                    for i, st in enumerate(states):
                        if "/AA" in obj:
                            parts.append(("hover: enter " if i == 0 else "exit ") + "→")
                        for mode, refs in re.findall(r"/(\w+)((?: \d+ 0 R)+)", st):
                            parts.append(f"{mode} {[ocgs[int(t)]['name'] for t in re.findall(r'(\d+) 0 R', refs)]}")
                else:
                    parts.append("(inert)")
                cond = f"  [active if {describe_oc(doc, int(oc.group(1)), ocgs)}]" if oc else ""
                print("    link ->", "  ".join(parts) + cond)
        left += len(re.findall(rb"/Artifact\s*<<[^>]*Pagination[^>]*>>", data))
    if left:
        print(f"  ! {left} unconverted /Pagination artifact(s) remain in the content")

def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("input", type=Path)
    ap.add_argument("output", type=Path, nargs="?")
    ap.add_argument("--on", action="store_true", help="all OCGs visible when opening")
    ap.add_argument("--scope", choices=["none", "explicit", "page"], default="none",
                    help="namespaces (default: none = global names)")
    ap.add_argument("--strip", action="append", metavar="PATTERNS",
                    help="removes the content of these layers (student version)")
    ap.add_argument("--reveal", action="append", metavar="PATTERNS",
                    help="makes the content of these layers permanently visible (answer-key version)")
    for cat, what in (("print", "printed"), ("view", "displayed when the document is opened"), ("export", "exported")):
        ap.add_argument(f"--{cat}-on", action="append", metavar="PATTERNS", help=f"these layers are always {what}")
        ap.add_argument(f"--{cat}-off", action="append", metavar="PATTERNS", help=f"these layers are never {what}")
        ap.add_argument(f"--{cat}-auto", action="append", metavar="PATTERNS",
                        help=f"cancels the forced {cat} state of these layers (including the one declared in Typst)")
    ap.add_argument("--force", action="store_true",
                    help="continue despite a mismatch between declared layers and artifacts (not recommended)")
    ap.add_argument("--untag", action="store_true",
                    help="removes the accessibility tags that are no longer needed (lighter PDF, but not accessible)")
    ap.add_argument("--layers-panel", action="store_true",
                    help="opens the Layers panel when the PDF is opened (/PageMode /UseOC)")
    ap.add_argument("--only", choices=["gap", "correction"], help="legacy mode, diagnostics: convert only this type")
    ap.add_argument("--no-actions", action="store_true", help="(obsolete) ignored")
    ap.add_argument("--garbage", type=int, default=3, choices=range(0, 5), help="PyMuPDF garbage level (default 3)")
    ap.add_argument("--report", action="store_true", help="describe the OCGs of a PDF (without modifying it)")
    args = ap.parse_args()

    if not args.input.exists():
        raise SystemExit(f"PDF not found: {args.input}")
    if args.report:
        return report(args.input)
    if args.output is None:
        raise SystemExit("Specify the output PDF (or use --report).")
    strip_pats, reveal_pats = split_patterns(args.strip), split_patterns(args.reveal)

    OCG_XREFS.clear()
    NEUTRALIZED.clear()  # (the graphical interface calls main() several times in the same process)
    doc = pymupdf.open(args.input)
    try:
        namer = Namer(args.scope)
        if any(DEF_URI.match(u) or COND_URI.match(u) or STEPS_URI.match(u)
               for u in ((link.get("uri") or "") for _p, link in links_of(doc))):
            usage_opts = {cat: {k: split_patterns(getattr(args, f"{cat}_{k}")) for k in ("on", "off", "auto")}
                          for cat in USAGE_KEYS}
            toggles = process_named(doc, args.on, namer, strip_pats, reveal_pats, args.force, usage_opts)
        elif only_marks(doc):
            toggles = 0  # annotations and breakable links only: no layer to create
        else:
            if strip_pats or reveal_pats or args.scope != "none" or any(getattr(args, f"{c}_{k}") for c in USAGE_KEYS for k in ("on", "off", "auto")):
                print("  ! --strip, --reveal, --scope and --print/view/export-* only concern the named mode (ocg_en.typ): ignored")
            toggles = process_legacy(doc, args.on, args.only)
        n_deco = process_link_decorations(doc, namer)
        if n_deco:
            print(f"Breakable links   : {n_deco} link(s) redrawn line by line")
        n_annot = process_annotations(doc)
        if any(n_annot.values()):
            print(f"Annotations       : {n_annot['note']} note(s), {n_annot['hl']} markup(s), {n_annot['attach']} attachment(s)")
        if args.untag:
            st = untag_document(doc)
            print(f"Tags removed      : {st['blocks']} marked content(s), accessibility structure, "
                  f"{st['annotations']} annotation(s) neutralized")
        if args.layers_panel:
            doc.xref_set_key(doc.pdf_catalog(), "PageMode", "/UseOC")
        doc.save(args.output, garbage=args.garbage, deflate=True)
        print(f"Clickable links   : {toggles}")
        print(f"Output            : {args.output}")
    finally:
        doc.close()


if __name__ == "__main__":
    main()
