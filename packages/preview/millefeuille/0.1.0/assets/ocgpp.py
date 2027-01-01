#!/usr/bin/env python3
"""Convertit les artefacts PDF de Typst en OCG (calques PDF) avec PyMuPDF.

Deux modes, choisis automatiquement :

* MODE NOMMÉ (ocg.typ) — dès que le PDF contient des liens « ocg-def:n:etat:nom » :
    - ocg-layer / ocg-canvas / gap / correction-ocg écrivent un artefact
      /Subtype/Watermark et un lien « ocg-def:n:etat:nom » (n = numéro d'ordre,
      etat = 1 si visible à l'ouverture) ;
    - le n-ième artefact du document est rangé dans l'OCG « nom » ; deux
      artefacts de même nom partagent la même OCG ;
    - les liens de zones (ocg-toggle, ocg-all, ocg-cycle, ocg-step, ocg-goto) deviennent
      des actions SetOCGState ; les liens de déclaration (ocg-def, ocg-radio) sont neutralisés.

* MODE ANCIEN (sans ocg-def) — Typst écrit :
    watermark -> /Artifact <</Type/Pagination /Subtype/Watermark>>   (corrections)
    redaction -> /Artifact <</Type/Pagination>>  (sans /Subtype)       (gaps)
  avec des liens « ocg-toggle:gN » / « ocg-toggle:cN ».

Liens de zones et de déclarations du mode nommé :
  ocg-toggle / ocg-all / ocg-cycle / ocg-goto / ocg-step   boutons (voir ocg.typ)
  ocg-cue:RRGGBB;w=ép;d=a,b,…;p=phase;cap=butt|round|square:nom   comme ocg-toggle, plus une ligne sous la zone
                          (couleur, épaisseur, tirets, extrémités du trait Typst), dessinée dans le contenu de la page, visible seulement quand l'OCG est masquée
                          (gapinline, correction-flow) ; l'ancienne forme ocg-cue:RRGGBB:nom reste acceptée
  ocg-cond:n:expr         contenu CONDITIONNEL (ocg-when) : bloc visible si l'expression sur des
                          OCG est vraie ; devient un OCMD (expression de visibilité /VE) ;
  ocg-steps:id:n:début    déclare n étapes numérotées id-1 … id-n (une seule visible à la fois) ;
  ocg-stepnav / ocg-stepgo  boutons « précédent/suivant » et « aller à l'étape k » de ces étapes ;
  ocg-def:n:état[drapeaux]:nom[^parent]   ^parent : calque enfant (ocg-layer(…, parent: …)) : contenu visible seulement si le parent l'est aussi ;
                          rangé sous le parent dans le panneau Calques. p/n : printocg always/never ; v/h : viewocg always/never ; e/x : exportocg always/never ;
  ocg-hover:mode:noms     affichage au SURVOL : le lien est remplacé par un bouton de formulaire
                          (annotation Widget, comme le paquet LaTeX ocg-p) portant les actions /AA entrée/sortie.

Liens sécables et annotations (indépendants du mode, voir ocg.typ et annot.typ) :
  ocg-linkdeco:id=…&(url=…|pg=…&x=…&y=…)&sc=…&pr=…&o=…&r=…&st=…&ln=…&ps=…&f=…&fa=…
                          lien SÉCABLE (ocg-link-inline) : le lien marqueur est remplacé par de vrais liens (adresse ou
                          destination interne), un par ligne de texte, et le cadre (st), le fond (f, fa), le trait sous le
                          texte (ln) et le cadre imprimé (ps) sont dessinés ligne par ligne dans deux OCG créées au besoin :
                          sc (affichée, jamais imprimée) et pr (masquée à l'écran, toujours imprimée)
  annot-note:id=…&msg=…&…  note (annotation Text) ; annot-hl:id=…&kind=…&…  surlignage, soulignement, barré, ondulé
                          (annotation de marquage, un quadrilatère par ligne) ; annot-attach:id=…&name=…  annotation
                          « pièce jointe » posée sur un bouton, qui désigne le fichier déjà joint par pdf.attach

Option commune aux deux modes :
  --untag                      retire les balises d'accessibilité (PDF balisé) devenues inutiles : PDF nettement plus léger,
                               mais plus accessible (lecteurs d'écran, PDF/UA). À compiler AVEC les balises (valeur par défaut
                               de Typst ; pas de --no-pdf-tags) : sans elles, pdf.artifact n'écrit pas ses marqueurs.

Options du mode nommé :
  --scope none|explicit|page   espaces de noms (voir ci-dessous) ; « none » par défaut
  --strip MOTIFS               SUPPRIME le contenu de ces calques (version élève)
  --reveal MOTIFS              rend ce contenu DÉFINITIVEMENT visible (version corrigé)
  --print-on / --print-off / --print-auto MOTIFS    impression : toujours / jamais / selon l'affichage
  --view-on / --view-off / --view-auto MOTIFS       affichage à l'écran (appliqué à l'ouverture par le lecteur)
  --export-on / --export-off / --export-auto MOTIFS export (Acrobat : enregistrer en texte, en image…)
                               (remplacent printocg / viewocg / exportocg de Typst ; s'appliquent dans cet ordre,
                               auto en dernier). Pour toutes ces options et --strip / --reveal, le mot « all »
                               désigne tous les calques.

Espaces de noms. Dans ocg.typ, ocg-scope("ex1")[…] ajoute « @ex1 » aux noms utilisés
à l'intérieur. Selon --scope :
  none      les portées sont ignorées : un nom désigne la même OCG dans tout le document ;
  explicit  « nom@portée » est une OCG distincte de « nom » (affichée « portée/nom ») ;
  page      comme explicit, et tout nom SANS portée explicite reçoit celle de sa page
            (« p3/nom ») : le même code réutilisé sur plusieurs pages ne se mélange plus.
            Un « nom@ » (arobase final) reste global.
Dans une portée, ocg-zone-all() sans noms n'agit que sur les OCG de cette portée.

MOTIFS : liste séparée par des virgules, jokers * ? [ab] ; un motif sans « / » est
comparé aussi au nom seul (« solution » vise aussi « ex1/solution »).

Les artefacts /Type/Layout sont internes à Typst : ignorés.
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
DEF_URI = re.compile(r"^ocg-def:(\d+):([01])([pnvhex]*):([^^]+?)(?:\^(.+))?$")  # groupe 5 : parent (parent: dans ocg-layer)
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
# clé -> xref des OCG créées par process_named (les décorations de liens y retrouvent leurs calques)
OCG_XREFS: dict[str, int] = {}
LEGACY_TOGGLE = re.compile(r"^([gc])(\d+)$")
ALL_LABELS = {"on": "Tout afficher", "off": "Tout masquer", "toggle": "Afficher / masquer tout"}


class Namer:
    """Résout « nom@portée » en clé d'OCG selon le mode --scope."""

    def __init__(self, mode: str = "none"):
        self.mode = mode

    @staticmethod
    def split(token: str) -> tuple[str, str | None]:
        """(nom, portée) ; portée None = absente, \"\" = « global » explicite (nom@)."""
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
        """Cibles d'un ocg-zone-all : noms listés, sinon toutes les OCG de la portée."""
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
    """Chaîne PDF en UTF-16BE (hexadécimal, avec BOM) : accents corrects partout."""
    return "<FEFF" + s.encode("utf-16-be").hex().upper() + ">"

def artifact_kind(dictionary: bytes) -> str | None:
    """'gap', 'correction' ou None (artefact à laisser tel quel)."""
    if re.search(rb"/Type\s*/Pagination", dictionary) is None:
        return None
    m = re.search(rb"/Subtype\s*/([A-Za-z0-9_-]+)", dictionary)
    if m is None:
        return "gap"  # redaction : Typst n'écrit pas de /Subtype
    if m.group(1) == b"Watermark":
        return "correction"
    return None

def register_property(doc: pymupdf.Document, page: pymupdf.Page, name: str, ocg_xref: int) -> None:
    """Déclare /Resources/Properties/<name> -> OCG dans la page."""
    kind, value = doc.xref_get_key(page.xref, "Resources")
    if kind == "xref":  # /Resources est un objet indirect
        target, path = int(value.split()[0]), "Properties"
    elif kind == "dict":  # /Resources est inclus directement dans la page
        target, path = page.xref, "Resources/Properties"
    else:
        raise RuntimeError("Entrée /Resources inattendue")

    if doc.xref_get_key(target, path)[0] == "null":
        doc.xref_set_key(target, path, "<< >>")

    pkind, pvalue = doc.xref_get_key(target, path)
    if pkind == "xref":  # /Properties indirect
        target, path = int(pvalue.split()[0]), name
    else:
        path = f"{path}/{name}"
    doc.xref_set_key(target, path, f"{ocg_xref} 0 R")


def links_of(doc):
    """(numéro de page, lien) pour tous les liens du document, dans l'ordre."""
    for page_no, page in enumerate(doc):
        for link in page.get_links():
            yield page_no, link


def collect_defs(doc, namer: Namer) -> dict[int, tuple[str, bool]]:
    """{n: (clé, visible)} d'après les liens « ocg-def:n:etat:nom »."""
    defs: dict[int, tuple[str, bool]] = {}
    for page_no, link in links_of(doc):
        m = DEF_URI.match(link.get("uri") or "")
        if m:
            defs[int(m.group(1))] = (namer.key(m.group(4), page_no), m.group(2) == "1")
    return defs


def collect_parents(doc, namer: Namer) -> dict[str, str]:
    """{clé: clé du parent} d'après « ocg-def:n:etat:nom^parent » (ocg-layer(…, parent: …))."""
    out: dict[str, str] = {}
    for page_no, link in links_of(doc):
        m = DEF_URI.match(link.get("uri") or "")
        if m and m.group(5):
            key, parent = namer.key(m.group(4), page_no), namer.key(m.group(5), page_no)
            if out.setdefault(key, parent) != parent:
                print(f"  ! calque « {key} » déclaré avec deux parents différents (« {out[key]} » gardé)")
    return out


USAGE_FLAGS = {"p": ("print", "always"), "n": ("print", "never"), "v": ("view", "always"),
               "h": ("view", "never"), "e": ("export", "always"), "x": ("export", "never")}
USAGE_KEYS = {"print": ("Print", "PrintState"), "view": ("View", "ViewState"), "export": ("Export", "ExportState")}


def collect_usage(doc, namer: Namer) -> dict[str, dict[str, str]]:
    """États d'usage déclarés dans Typst (printocg, viewocg, exportocg) :
    {clé: {"print"|"view"|"export": "always"|"never"}} ; la première déclaration d'un nom décide."""
    out: dict[str, dict[str, str]] = {}
    for page_no, link in links_of(doc):
        m = DEF_URI.match(link.get("uri") or "")
        if m and m.group(3):
            key = namer.key(m.group(4), page_no)
            for flag in m.group(3):
                cat, mode = USAGE_FLAGS[flag]
                if out.setdefault(key, {}).get(cat, mode) != mode:
                    print(f"  ! {cat}ocg : « {key} » déclaré avec deux valeurs différentes (« {out[key][cat]} » gardé)")
                out[key].setdefault(cat, mode)
    return out


def parse_expr(text: str):
    """Expression « and(a,not(b),steps(demo,2,*)) » -> arbre :
    ("name", jeton) | ("and"|"or", [nœuds]) | ("not", nœud) | ("steps", jeton_id, a, b|None)."""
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
    """{n: (expression, page)} d'après les liens « ocg-cond:n:expression »."""
    out: dict[int, tuple[str, int]] = {}
    for page_no, link in links_of(doc):
        m = COND_URI.match(link.get("uri") or "")
        if m:
            out[int(m.group(1))] = (m.group(2), page_no)
    return out


def collect_steps(doc, namer: Namer) -> list[tuple[str, int, int]]:
    """Étapes déclarées par « ocg-steps:id:n:début » : (clé de l'id, n, étape initiale)."""
    out: list[tuple[str, int, int]] = []
    for page_no, link in links_of(doc):
        m = STEPS_URI.match(link.get("uri") or "")
        if m:
            out.append((namer.key(m.group(1), page_no), int(m.group(2)), int(m.group(3))))
    return out


def collect_radio(doc, namer: Namer) -> list[tuple[str, list[str]]]:
    """Groupes radio déclarés par « ocg-radio:id:nom1,nom2,… » : (clé du groupe, clés des noms)."""
    groups: list[tuple[str, list[str]]] = []
    for page_no, link in links_of(doc):
        m = RADIO_URI.match(link.get("uri") or "")
        if m:
            gid = namer.key(m.group(1), page_no) if m.group(1) else ""
            groups.append((gid, [namer.key(x, page_no) for x in m.group(2).split(",") if x]))
    return groups


def collect_cycle(doc, namer: Namer) -> list[tuple[str, str]]:
    """Couples (clé du groupe, clé du nom) cités par « ocg-cycle:groupe:nom », sans doublon."""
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
    """Itère (jeton, début, fin) des opérateurs/nombres d'un flux de contenu PDF, en sautant
    chaînes, noms, dictionnaires et commentaires."""
    n = len(data)
    while pos < n:
        c = data[pos]
        if c in _WS:
            pos += 1
        elif c == 0x25:  # % commentaire
            while pos < n and data[pos] not in b"\r\n":
                pos += 1
        elif c == 0x28:  # ( chaîne littérale, parenthèses imbriquées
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
        elif c == 0x3C:  # < chaîne hexadécimale
            pos = data.index(b">", pos) + 1
        elif c in b"[]{}>)":
            pos += 1
        elif c == 0x2F:  # /nom
            pos += 1
            while pos < n and data[pos] not in _WS and data[pos] not in _DELIM:
                pos += 1
        else:
            start = pos
            while pos < n and data[pos] not in _WS and data[pos] not in _DELIM:
                pos += 1
            yield bytes(data[start:pos]), start, pos


def find_marked_end(data, pos: int):
    """Position (début, fin) de l'EMC qui ferme le contenu marqué ouvert juste avant `pos`."""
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
    """Le PDF contient-il des sentinelles de fin de calque (artefact vide /Type/Page, écrit par ocg.typ) ?"""
    for page in doc:
        for xref in page.get_contents():
            for m in ARTIFACT_OPEN.finditer(doc.xref_stream(xref)):
                if SENTINEL_TYPE.search(m.group(1)):
                    return True
    return False


def replace_markers(doc, resolve, accept):
    """Remplace chaque artefact accepté par « /OC /OCn BDC ».

    resolve(kind, k) -> xref de l'OCG pour le k-ième artefact accepté, ou None (laissé tel
    quel), ou "strip" (bloc supprimé) ou "reveal" (bloc conservé, sans condition de calque).
    Retourne le nombre d'artefacts acceptés et la liste des xref d'OCG utilisés.

    Avec des sentinelles (artefact vide /Type/Page après chaque calque), `k` est le numéro du CALQUE :
    tous les marqueurs avant la sentinelle suivante (un par page si le calque est coupé par un saut de
    page) vont dans le même calque, et le nombre retourné est celui des calques. Sans sentinelle
    (PDF produit par une ancienne version d'ocg.typ) : un calque = un marqueur.
    """
    k = 0
    group_mode = accept == {"correction"} and has_sentinels(doc)
    g = 0  # numéro du calque courant (mode sentinelle)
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
                    g += 1  # fin du calque courant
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
                        print(f"  ! bloc n°{k - 1} : fin de contenu marqué introuvable (laissé tel quel)")
                        pos = match.end()
                        continue
                    if res == "strip":
                        del data[match.start():end[1]]
                    else:  # d'abord l'EMC (plus loin), puis le BDC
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


NEUTRALIZED: list[int] = []  # annotations neutralisées pendant le traitement (retirées par --untag)


def hide_annot(doc, link) -> None:
    """Neutralise une annotation de lien : plus d'action, masquée (/F 2) et de surface nulle
    (certains lecteurs, dont Foxit et Firefox, reçoivent encore les clics d'une annotation masquée)."""
    doc.xref_set_key(link["xref"], "A", "null")
    doc.xref_set_key(link["xref"], "F", "2")
    doc.xref_set_key(link["xref"], "Rect", "[0 0 0 0]")
    NEUTRALIZED.append(link["xref"])

_NUMBER = re.compile(rb"^[+-]?(\d+\.?\d*|\.\d+)$")


def _scan(data: bytes):
    """Jetons d'un flux de contenu PDF : (genre, début, fin) avec genre « name », « dict », « str »,
    « arr », « num » ou « op » (opérateur)."""
    n, pos = len(data), 0

    def skip_string(p: int) -> int:  # p sur « ( » ; renvoie la position après « ) »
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
            if tok == b"ID":  # image en ligne : on saute les données binaires jusqu'à « EI »
                m = re.compile(rb"\sEI(?=\s|$)").search(data, pos)
                pos = m.end() if m else n


def unwrap_marked_content(data: bytes) -> tuple[bytes, int]:
    """Retire les contenus marqués (BDC/BMC … EMC) qui ne sont pas des calques (/OC) : balises de
    structure (MCID), artefacts… en gardant leur contenu. Retourne (flux, nombre de blocs retirés).
    Si les marques ne sont pas équilibrées, le flux est rendu inchangé."""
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
    """Retire les balises d'accessibilité (PDF balisé) devenues inutiles une fois les calques créés :
    arbre de structure, contenus marqués (MCID, artefacts), références de structure des pages et des
    annotations, et les annotations neutralisées par le traitement. Le PDF n'est plus « accessible »
    (lecteurs d'écran, PDF/UA), mais il est beaucoup plus léger."""
    stats = {"blocs": 0, "annotations": 0}
    drop = {x for x in NEUTRALIZED
            if doc.xref_get_key(x, "Rect")[1].replace(" ", "") == "[0000]" and doc.xref_get_key(x, "F")[1] == "2"}
    for page in doc:
        for xref in page.get_contents():
            new, n = unwrap_marked_content(doc.xref_stream(xref))
            if n:
                doc.update_stream(xref, new, compress=True)
                stats["blocs"] += n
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
    # les métadonnées XMP d'un PDF/UA affirment une conformité qui n'est plus vraie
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
    """« ;w=0.8;d=1,3;p=0;cap=butt » -> épaisseur, tirets, phase, extrémités (valeurs par défaut = ancien aspect)."""
    kv = dict(item.split("=", 1) for item in spec.split(";") if "=" in item)
    dash = [float(x) for x in kv["d"].split(",") if x] if "d" in kv else [1.0, 3.0]
    return {"w": float(kv.get("w", 0.8)), "dash": dash, "phase": float(kv.get("p", 0)),
            "cap": {"butt": 0, "round": 1, "square": 2}.get(kv.get("cap", "butt"), 0)}


def add_cue(doc, page, links, ocg_xrefs: tuple, hexcolor: str, spec: str = "") -> None:
    """Trait d'un calque « ocg-cue » : UNE ligne par ligne de texte, sous les zones, VISIBLE SEULEMENT quand
    l'OCG est masquée. Il est dessiné dans le CONTENU de la page, dans un contenu conditionnel (OCMD
    /AllOff, ou /AnyOff avec les parents) : les lecteurs ignorent souvent la visibilité conditionnelle
    d'une annotation, jamais celle d'un contenu de page.
    `links` : les liens de bascule de ce calque sur cette page. Leurs zones situées sur une même ligne
    (équations, morceaux de texte) sont fusionnées.
    `ocg_xrefs` : l'OCG du calque, précédée de celles de ses parents (parent:) : le trait est visible dès
    que le contenu ne l'est pas, c'est-à-dire quand l'une d'elles est masquée.
    `spec` : style du trait (voir parse_cue_spec)."""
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
    """Ajoute une annotation à la fin de /Annots (donc AU-DESSUS des précédentes)."""
    kind, val = doc.xref_get_key(page.xref, "Annots")
    if kind == "array":
        doc.xref_set_key(page.xref, "Annots", val.rstrip()[:-1] + f" {new_xref} 0 R]")
    elif kind == "xref":
        axref = int(val.split()[0])
        arr = doc.xref_object(axref, compressed=True).strip()
        doc.update_object(axref, arr[:-1] + f" {new_xref} 0 R]")
    else:
        raise RuntimeError("Entrée /Annots inattendue")

def set_state_all(doc, link, mode: str, xrefs: list[int], suffix: str = "") -> None:
    """Action SetOCGState sur plusieurs OCG : /ON, /OFF ou /Toggle."""
    refs = " ".join(f"{x} 0 R" for x in xrefs)
    action = f"<< /Type /Action /S /SetOCGState /State [/{'Toggle' if mode == 'toggle' else mode.upper()} {refs}] >>"
    doc.xref_set_key(link["xref"], "A", action)
    doc.xref_set_key(link["xref"], "Contents", pdf_text(ALL_LABELS[mode] + suffix))

def set_state_cycle(doc, link, show: int, hide: list[int], label: str) -> None:
    """Action SetOCGState : afficher `show`, masquer les OCG de `hide`."""
    state = f"/ON {show} 0 R"
    if hide:
        state += " /OFF " + " ".join(f"{x} 0 R" for x in hide)
    doc.xref_set_key(link["xref"], "A", f"<< /Type /Action /S /SetOCGState /State [{state}] >>")
    doc.xref_set_key(link["xref"], "Contents", pdf_text(label))

def set_goto(doc, link, on: list[int], off: list[int], label: str) -> None:
    """Action SetOCGState : afficher `on`, masquer `off`."""
    parts = []
    if on:
        parts.append("/ON " + " ".join(f"{x} 0 R" for x in on))
    if off:
        parts.append("/OFF " + " ".join(f"{x} 0 R" for x in off))
    doc.xref_set_key(link["xref"], "A", f"<< /Type /Action /S /SetOCGState /State [{' '.join(parts)}] >>")
    doc.xref_set_key(link["xref"], "Contents", pdf_text(label))


def build_step_stack(doc, page, link, mode, loop, direction, keys, ocg_by_key, on_state, warn_once, cyc=False) -> int:
    """Zone séquentielle : empile n (+1) annotations au même endroit.

    Annotation s = « état s » (s OCG déjà affichées), activée par son entrée /OC :
      s = 0 (annotation Typst d'origine, la plus basse) : OCMD « toutes masquées » ;
      mode replace, s >= 1 : l'OCG de l'étape s-1 est visible (une seule active à la fois) ;
      mode add, s >= 1 : OCMD avec expression de visibilité « étape s-1 visible ET étape s
        masquée » (lecteurs qui gèrent /VE : une seule active) ; à défaut de /VE, repli sur
        « étape s-1 visible », et c'est alors la plus haute annotation active qui reçoit le clic.
    L'action de l'annotation s mène à l'état s+1 (direction « next ») ou s-1 (« prev »).
    Les états d'arrivée sont écrits en entier (ON des étapes affichées, OFF des autres).
    """
    xs = [ocg_by_key[k] for k in keys]
    n = len(xs)
    st = [on_state[k] for k in keys]
    if (mode == "add" and st != sorted(st, reverse=True)) or (mode == "replace" and sum(st) > 1):
        warn_once(f"  ! ocg-step {keys} : états initiaux incohérents avec le mode « {mode} » "
                  "(toutes les OCG devraient être masquées à l'ouverture)")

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
        if cyc:  # étapes 1..n numérotées (ocg-steps) : on revient à 1 ou n, jamais à « aucune »
            if direction == "next":
                return s + 1 if s < n else (1 if loop else None)
            return s - 1 if s > 1 else (n if loop else None)
        if direction == "next":
            return s + 1 if s < n else (0 if loop else None)
        return s - 1 if s > 0 else (n if loop else None)

    def label(s: int) -> str:
        t = target(s)
        if cyc and t is not None:
            return f"Étape {'suivante' if direction == 'next' else 'précédente'} ({t}/{n})"
        if t is None:
            return "Début atteint" if direction == "prev" else "Dernière étape atteinte"
        if direction == "next":
            return "Réinitialiser" if t == 0 else f"Étape suivante ({t}/{n}) : {keys[t - 1]}"
        return "Aller à la dernière étape" if s == 0 else ("Revenir au début" if t == 0 else f"Étape précédente ({t}/{n})")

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
        if s == 0:  # l'annotation Typst d'origine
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
    """« clé=valeur&clé=valeur » (valeurs encodées en pourcentage) -> dictionnaire."""
    out: dict[str, str] = {}
    for item in text.split("&"):
        if "=" in item:
            k, v = item.split("=", 1)
            out[k] = unquote(v)
    return out


def merge_rows(rects: list) -> list:
    """Fusionne les zones situées sur une même ligne de texte (équations, morceaux de texte)."""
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
    """« RRGGBB;w=…;d=…;p=…;cap=… » (voir _cue-spec dans ocg.typ) -> (couleur, style, tirets PDF ou None)."""
    hexcolor, _, rest = spec.partition(";")
    st = parse_cue_spec(rest)
    rgb = tuple(int(hexcolor[i:i + 2], 16) / 255 for i in (0, 2, 4))
    fmt = lambda x: f"{x:.4f}".rstrip("0").rstrip(".") or "0"
    dashes = f"[{' '.join(fmt(x) for x in st['dash'])}] {fmt(st['phase'])}" if st["dash"] else None
    return rgb, st, dashes


def decoration_ocg(doc, key: str, on: bool, print_state: str) -> int:
    """OCG d'une décoration de lien : celle qui existe déjà sous ce nom (ocg-link), sinon une OCG créée ici, avec son état
    d'impression (/Usage/Print et dictionnaire d'application /AS)."""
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
    """Enveloppe le dessin de `shape` dans une seconde balise de contenu optionnel (le calque englobant `inside`) : il n'est
    visible que si les deux calques le sont. Deux balises imbriquées sont comprises par tous les lecteurs, contrairement à
    la politique /AllOn d'un contenu conditionnel."""
    if inside is not None and shape.totalcont:
        shape.totalcont = f"/OC /{page._get_optional_content(inside)} BDC\n" + shape.totalcont + "EMC\n"


def process_link_decorations(doc, namer: Namer) -> int:
    """Liens sécables (ocg-link-inline) : remplace chaque lien marqueur « ocg-linkdeco » par de vrais liens (un par
    ligne de texte) et dessine la mise en valeur ligne par ligne dans des OCG (voir le docstring du module)."""
    groups: dict = {}  # (page, id) -> (paramètres, liens marqueurs)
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
        inside = OCG_XREFS.get(namer.key(p["in"], page_no)) if "in" in p else None  # calque qui contient le lien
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
    """Texte d'une chaîne PDF lue par xref_get_key : littérale (avec parenthèses éventuelles et échappements), hexadécimale
    ou en UTF-16 avec BOM."""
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
    """Fichiers joints du PDF : nom -> xref de la spécification de fichier, lus dans l'arbre /Names/EmbeddedFiles
    (c'est lui que pdf.attach remplit ; il peut être direct, indirect ou réparti en /Kids)."""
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
    """xref de la spécification de fichier (pdf.attach) dont le nom est `name`. Cherche d'abord dans l'arbre des fichiers
    joints, puis parmi tous les objets qui ont une entrée /EF (nom lu dans /UF ou /F)."""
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
    """Nom, tel que PyMuPDF le connaît, du fichier joint désigné par `name` (nom exact, sinon même nom de fichier sans le
    dossier ou à la casse près s'il n'y en a qu'un)."""
    norm = lambda s: unicodedata.normalize("NFC", s).replace("\\", "/")
    names = list(doc.embfile_names())
    want = norm(name)
    for n in names:
        if norm(n) == want:
            return n
    hits = [n for n in names if norm(n).rsplit("/", 1)[-1] == want.rsplit("/", 1)[-1] or norm(n).casefold() == want.casefold()]
    return hits[0] if len(hits) == 1 else None


def add_attach_copy(doc, page, rect, real: str, label: str) -> int:
    """Secours quand la spécification de fichier n'a pas pu être retrouvée : annotation « pièce jointe » qui contient sa propre
    copie du fichier (relue par PyMuPDF), posée à la place du bouton, avec une apparence vide."""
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
    """Annotation « pièce jointe » sur `rect`, qui désigne le fichier déjà joint (/FS) ; apparence vide : le bouton est dessiné
    par Typst."""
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
    """Annotations de annot.typ : remplace les liens marqueurs « annot-note », « annot-hl » et « annot-attach » par de
    vraies annotations PDF (note, marquage de texte, pièce jointe)."""
    stats = {"note": 0, "hl": 0, "attach": 0}
    found: dict = {}  # (page, genre, id) -> (paramètres, liens marqueurs)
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
            a.set_flags(flags | 24)  # NoZoom + NoRotate : l'icône garde sa taille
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
    # annotations « pièce jointe » : écrites à la main, après les autres, pour ne pas mêler les deux façons d'écrire /Annots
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
                print(f"  ! annot-attach : aucun fichier joint nommé « {name} » (pdf.attach ou embed: true) ; fichiers joints connus : {list(doc.embfile_names()) or 'aucun'}")
                continue
            print(f"  ~ annot-attach : « {name} » retrouvé sous le nom « {real} », mais sa spécification de fichier est illisible : le bouton reçoit une copie du fichier")
            late.append((page, add_attach_copy(doc, page, rect, real, p.get("msg") or name), rect))
        stats["attach"] += 1
    for page, xref, rect in late:
        place_attach_copy(doc, page, xref, rect)
    return stats


def marker_links(doc):
    """(numéro de page, lien) pour les annotations de lien dont l'adresse est un marqueur d'annotation ou de lien sécable, lus
    directement dans /Annots : get_links() ne renseigne plus les xref dès qu'un lien a été neutralisé (calques nommés)."""
    for page_no, page in enumerate(doc):
        h = page.rect.height
        for x in _annot_refs(doc, page):
            kind, uri = doc.xref_get_key(x, "A/URI")
            if kind != "string" or not (LINKDECO_URI.match(uri) or ANNOT_URI.match(uri)):
                continue
            nums = [float(t) for t in doc.xref_get_key(x, "Rect")[1].strip("[] ").split()]
            yield page_no, {"xref": x, "uri": uri, "from": pymupdf.Rect(nums[0], h - nums[3], nums[2], h - nums[1])}


def has_marks(doc) -> bool:
    """Vrai si le PDF contient un lien marqueur d'annotation ou de lien sécable."""
    return any(LINKDECO_URI.match(u) or ANNOT_URI.match(u) for u in ((link.get("uri") or "") for _p, link in links_of(doc)))


def only_marks(doc) -> bool:
    """Vrai si le PDF ne contient que des liens marqueurs d'annotations ou de liens sécables (aucun marqueur de calque)."""
    uris = [(link.get("uri") or "") for _p, link in links_of(doc)]
    marks = [u for u in uris if LINKDECO_URI.match(u) or ANNOT_URI.match(u)]
    return bool(marks) and not any(u.startswith("ocg-") and not LINKDECO_URI.match(u) for u in uris)


def process_named(doc, initially_on: bool, namer: Namer, strip_pats: list[str], reveal_pats: list[str],
                  force: bool = False, usage_opts: dict | None = None):
    """Mode nommé : une OCG par clé (nom, éventuellement préfixé par sa portée)."""
    defs = collect_defs(doc, namer)
    radio = collect_radio(doc, namer)
    cycles = collect_cycle(doc, namer)
    conds = collect_conds(doc)
    steps = collect_steps(doc, namer)

    warned: set[str] = set()

    def warn_once(msg: str) -> None:  # un lien qui passe sur deux lignes donne deux annotations
        if msg not in warned:
            warned.add(msg)
            print(msg)

    # état initial de chaque clé (la première définition décide)
    on_state: dict[str, bool] = {}
    for n in sorted(defs):
        key, on = defs[n]
        on_state.setdefault(key, initially_on or on)

    # étapes numérotées (ocg-steps) : n OCG de contrôle « id-1 » … « id-n », sans contenu propre
    steps_decl: dict[str, list[str]] = {}
    for idkey, n_steps, start in steps:
        if idkey in steps_decl:
            warn_once(f"  ! ocg-steps « {idkey} » déclaré deux fois (le premier est gardé)")
            continue
        steps_decl[idkey] = [f"{idkey}-{i}" for i in range(1, n_steps + 1)]
        for i, key in enumerate(steps_decl[idkey], 1):
            on_state.setdefault(key, initially_on or i == start)

    # calques retirés : « strip » (contenu supprimé) ou « reveal » (contenu toujours visible)
    fate: dict[str, str] = {}
    for key in on_state:
        if matches(key, strip_pats):
            fate[key] = "strip"
        elif matches(key, reveal_pats):
            fate[key] = "reveal"
    for pats, what in ((strip_pats, "--strip"), (reveal_pats, "--reveal")):
        for p in pats:
            if not any(matches(k, [p]) for k in on_state):
                print(f"  ! {what} « {p} » : aucun calque ne correspond")
    kept = {k: v for k, v in on_state.items() if k not in fate}

    # calques « enfants » (ocg-layer(…, parent: …)) : le contenu n'est visible que si le parent l'est aussi
    parent_of: dict[str, str] = {}
    for key, par in collect_parents(doc, namer).items():
        if key not in on_state:
            continue
        if par == key:
            warn_once(f"  ! calque « {key} » : il ne peut pas être son propre parent (ignoré)")
        elif par not in on_state:
            warn_once(f"  ! calque « {key} » : parent « {par} » inconnu (ignoré)")
        else:
            parent_of[key] = par
    for key in list(parent_of):  # cycles : on coupe au calque où on les détecte
        seen, cur = [key], key
        while cur in parent_of:
            cur = parent_of[cur]
            if cur in seen:
                warn_once(f"  ! parents en boucle ({' > '.join(seen + [cur])}) : le parent de « {key} » est ignoré")
                parent_of.pop(key, None)
                break
            seen.append(cur)

    def ancestors(key: str) -> list[str]:
        chain, cur = [], key
        while cur in parent_of:
            cur = parent_of[cur]
            chain.append(cur)
        return chain[::-1]

    # un groupe est créé / complété par chaque ocg-cycle(groupe, nom, …) qui le cite
    raw: list[list] = [[gid, list(names)] for gid, names in radio]
    raw += [[idkey, list(keys)] for idkey, keys in steps_decl.items()]  # une seule étape visible à la fois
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

    # groupes radio : au plus un membre visible à l'ouverture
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
                print(f"  ! groupe radio{label} : aucune OCG nommée « {x} »")
            elif x in seen:
                print(f"  ! groupe radio{label} : « {x} » appartient déjà à un autre groupe (ignoré ici)")
            else:
                members.append(x)
                seen.add(x)
        lit = [x for x in members if kept[x]]
        if len(lit) > 1:
            print(f"  ! groupe radio {members} : {len(lit)} OCG visibles à l'ouverture, "
                  f"seule « {lit[0]} » est gardée")
            for x in lit[1:]:
                kept[x] = False
        if members:
            radio_groups.append(members)
            extra = [x for x in added.get(gid, []) if x in members]
            if extra:
                print(f"  groupe « {gid} » : {members} (ajouté(s) par ocg-cycle : {extra})")
            if gid:
                if gid in group_by_id:
                    print(f"  ! ocg-radio : l'identifiant de groupe « {gid} » est utilisé deux fois (le premier est gardé)")
                else:
                    group_by_id[gid] = members

    ocg_by_key: dict[str, int] = {}
    for key, on in kept.items():
        ocg_by_key[key] = doc.add_ocg(key, on=on, intent="View", usage="Artwork")
    if any(par in ocg_by_key for key, par in parent_of.items() if key in ocg_by_key):
        # panneau Calques : un enfant est rangé sous son parent ([A [B C]] = B et C sous A)
        children: dict[str, list[str]] = {}
        for key in ocg_by_key:
            if parent_of.get(key) in ocg_by_key:
                children.setdefault(parent_of[key], []).append(key)

        def order_of(key: str) -> str:
            sub_nodes = " ".join(order_of(c) for c in children.get(key, []))
            return f"{ocg_by_key[key]} 0 R" + (f" [{sub_nodes}]" if sub_nodes else "")

        roots = [k for k in ocg_by_key if parent_of.get(k) not in ocg_by_key]
        doc.xref_set_key(doc.pdf_catalog(), "OCProperties/D/Order", "[" + " ".join(order_of(k) for k in roots) + "]")
    # états d'usage (impression, affichage, export) : Usage/<Print|View|Export> de chaque OCG concernée
    # + dictionnaires d'application /AS (un par événement)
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
                    print(f"  ! {what} « {pat} » : aucun calque ne correspond")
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

    # ---- contenu conditionnel (ocg-when) : expression sur des OCG -> OCMD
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
        warn_once(f"  ! {who} : aucune OCG nommée « {key} » (condition considérée comme fausse)")
        return ("const", False)

    def lower(node, page_no):
        kind = node[0]
        if kind == "name":
            return of_key(namer.key(node[1], page_no))
        if kind == "steps":
            idkey = namer.key(node[1], page_no)
            keys = steps_decl.get(idkey)
            if keys is None:
                warn_once(f"  ! étapes « {idkey} » non déclarées (ocg-steps) : condition considérée comme fausse")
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
        """(politique, OCG) si l'expression s'écrit exactement avec une politique d'OCMD
        (AllOn, AnyOn, AllOff) : pas besoin de /VE, mieux géré par les lecteurs."""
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
            if child[0] == "or":  # « non (a ou b) » = toutes masquées
                xs = leaves(child[1])
                if xs:
                    return "AllOff", xs
            # « non (a et b) » (AnyOff) passe par /VE : MuPDF (Sumatra) gère mal cette politique
        return None

    def fallback_policy(node) -> str:  # pour les lecteurs qui ignorent /VE (approximation)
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
            if exact:  # politique seule, sans /VE
                pol, xs = exact
                doc.update_object(xref, f"<< /Type /OCMD /OCGs [{' '.join(f'{x} 0 R' for x in dict.fromkeys(xs))}] /P /{pol} >>")
            else:  # expression mixte : /VE, avec une approximation pour les lecteurs qui l'ignorent
                xs = list(dict.fromkeys(ocgs_in(node)))
                doc.update_object(xref, f"<< /Type /OCMD /OCGs [{' '.join(f'{x} 0 R' for x in xs)}] "
                                        f"/P /{fallback_policy(node)} /VE {ve(node)} >>")
            ocmd_cache[sig] = xref
        return ocmd_cache[sig]

    def resolve(_kind, k):
        if k in conds:
            return cond_target(k)
        if k not in defs:
            print(f"  ! artefact n°{k} sans lien ocg-def / ocg-cond correspondant (laissé tel quel)")
            return None
        key = defs[k][0]
        if key in fate:
            return fate[key]
        chain = ancestors(key)
        if not chain:
            return ocg_by_key[key]
        # calque enfant : visible seulement si tous ses ancêtres le sont (OCMD /AllOn, ou « reveal » / « strip »)
        return node_target(combine("and", [of_key(a, "parent") for a in chain] + [("ocg", ocg_by_key[key])]))

    total, _used = replace_markers(doc, resolve, accept={"correction"})
    if total == 0 and (defs or conds):
        raise SystemExit("Erreur : aucun marqueur /Watermark dans le PDF alors que le document déclare des calques. "
                         "Le PDF a probablement été compilé SANS balises d'accessibilité (option --no-pdf-tags de Typst) : "
                         "pdf.artifact n'écrit ses marqueurs que dans un PDF balisé. Recompilez avec les balises (valeur par "
                         "défaut), puis ajoutez --untag ici pour les retirer.")
    if total != len(defs) + len(conds):
        msg = (f"{total} artefact(s) /Watermark pour {len(defs) + len(conds)} calque(s) ou contenu(s) conditionnel(s) déclaré(s) (liens ocg-def / ocg-cond) : "
               "l'association « n-ième artefact = n-ième calque » est faussée et les noms seraient décalés.\n"
               "Causes possibles : un calque imbriqué dans un autre (ou un PDF produit avec une ancienne "
               "version d'ocg.typ qui l'acceptait), un calque coupé par un saut de page, un autre "
               "pdf.artifact(kind: \"watermark\") dans le document.")
        if not force:
            raise SystemExit("Erreur : " + msg + "\nCorrigez le document, ou utilisez --force pour produire quand même "
                             "le PDF (à vos risques).")
        print("  ! " + msg + "\n  --force : le PDF est produit quand même.")

    def lookup(key: str, who: str):
        """xref de l'OCG, ou None (retirée volontairement : silence ; inconnue : avertissement)."""
        if key in ocg_by_key:
            return ocg_by_key[key]
        if key not in fate:
            warn_once(f"  ! {who} : aucune OCG nommée « {key} »")
        return None

    toggles = 0
    hover_n = 0
    cue_groups: dict = {}  # (page, calque, couleur, style, xref) -> liens de bascule ocg-cue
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
                warn_once(f"  ! ocg-steps-zone : étapes « {idkey} » non déclarées (ocg-steps)")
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
                warn_once(f"  ! ocg-steps-goto : étape {k_go} introuvable dans « {idkey} »")
                hide_annot(doc, link)
            elif controls[k_go - 1] not in ocg_by_key:
                hide_annot(doc, link)
            else:
                set_state_cycle(doc, link, ocg_by_key[controls[k_go - 1]],
                                [ocg_by_key[x] for i, x in enumerate(controls) if i != k_go - 1 and x in ocg_by_key],
                                f"Aller à l'étape {k_go}/{len(controls)}")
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
            # Acrobat et Foxit n'exécutent les actions d'entrée/sortie que sur un champ de formulaire :
            # on ajoute un bouton « pushbutton » transparent (Widget, /Ff 65536), et on neutralise le
            # lien d'origine (il reste dans la structure balisée, mais sans surface ni action).
            rect = doc.xref_get_key(link["xref"], "Rect")[1]
            hide_annot(doc, link)
            hover_n += 1
            label = ("Survol : afficher " if mh.group(1) == "show" else "Survol : masquer ") + mh.group(2)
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
                set_goto(doc, link, on, off, f"Aller à l'étape {k_upto}/{len(toks)}")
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
                warn_once(f"  ! ocg-cycle : aucun groupe ocg-radio(group: \"{gid}\")")
            elif name not in members:
                warn_once(f"  ! ocg-cycle : « {name} » n'appartient pas au groupe « {gid} » {members}")
            else:
                set_state_cycle(doc, link, ocg_by_key[name],
                                [ocg_by_key[x] for x in members if x != name], f"Afficher : {name}")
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
                        print(f"  ! ocg-zone-all « {ma.group(1)} » vise plusieurs membres d'un même groupe "
                              f"radio {n_in} : le résultat dépend du lecteur")
            if targets:
                set_state_all(doc, link, ma.group(1), targets,
                              f" : {', '.join(wanted)}" if ma.group(2) and not ma.group(2).startswith("@") else "")
                toggles += 1
            else:
                hide_annot(doc, link)
            continue

        m = TOGGLE_URI.match(uri)
        mq = None if m else CUE_URI.match(uri)  # ocg-cue:RRGGBB:nom = ocg-toggle + pointillés si masquée
        if m or mq:
            key = namer.key(mq.group(3) if mq else m.group(1), page_no)
            xref = lookup(key, "ocg-zone")
            if xref is None:
                hide_annot(doc, link)
            elif key in radio_names:  # bouton radio : on sélectionne, on ne bascule pas
                others = [ocg_by_key[x] for g in radio_groups if key in g for x in g if x != key]
                set_state_cycle(doc, link, xref, others, f"Afficher : {key}")
                toggles += 1
            else:
                set_toggle(doc, link, xref, f"Afficher / masquer : {key}")
                if mq:
                    chain_x = tuple(ocg_by_key[a] for a in ancestors(key) if a in ocg_by_key) + (xref,)
                    cue_groups.setdefault((page_no, key, mq.group(1), mq.group(2), chain_x), []).append(link)
                toggles += 1

    for (page_no, _key, hexcolor, spec, chain_x), group in cue_groups.items():
        add_cue(doc, doc[page_no], group, chain_x, hexcolor, spec)

    info = f"Mode nommé : {len(ocg_by_key)} OCG ({', '.join(ocg_by_key)}), {total} bloc(s) rangé(s)"
    if radio_groups:
        info += f", {len(radio_groups)} groupe(s) radio"
    for cat, label in (("print", "impression"), ("view", "affichage"), ("export", "export")):
        if usage[cat]:
            info += f", {label} forcé(e) pour {len(usage[cat])} calque(s)"
    print(info)
    for what, label in (("strip", "supprimé(s)"), ("reveal", "rendu(s) visible(s)")):
        gone = [k for k, v in fate.items() if v == what]
        if gone:
            print(f"  calque(s) {label} : {', '.join(gone)}")
    OCG_XREFS.update(ocg_by_key)
    return toggles


def process_legacy(doc, initially_on: bool, only: str | None):
    """Mode ancien : gap (redaction) et correction (watermark), numérotés."""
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
                print(f"  ! lien {link['uri']} sans OCG correspondante ({len(targets)} disponible(s))")
                continue
            set_toggle(doc, link, targets[idx], "Afficher / masquer la réponse")
            toggles += 1
    print(f"Mode ancien : {len(gaps)} gap, {len(corrs)} correction")
    if not gaps and not corrs:
        print("  ! Aucun marqueur de calque trouvé : ce PDF a déjà été post-traité, ou il a été compilé sans balises "
              "d'accessibilité (--no-pdf-tags) alors que pdf.artifact en a besoin. (Les options comme --untag s'appliquent quand même.)")
    return toggles

def describe_oc(doc, xref: int, ocgs) -> str:
    """Texte lisible pour l'entrée /OC d'une annotation (OCG ou OCMD)."""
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
    """Affiche les OCG, leur état initial, les contenus qui les utilisent et les liens."""
    doc = pymupdf.open(path)
    ocgs = doc.get_ocgs()
    print(f"{path} : {len(ocgs)} OCG")
    for xref, info in ocgs.items():
        obj = doc.xref_object(xref, compressed=True)
        flat = obj.replace(" ", "")
        pr = ""
        for cat, (label, st) in (("Print", ("impression", "PrintState")), ("View", ("affichage", "ViewState")),
                                 ("Export", ("export", "ExportState"))):
            um = re.search(rf"/{cat}<<[^>]*?/{st}/(ON|OFF)", flat)
            if um:
                pr += f"  [{label} : {'toujours' if um.group(1) == 'ON' else 'jamais'}]"
        print(f"  xref {xref:>4}  {info['name']:<18} {'visible' if info['on'] else 'masquée'}{pr}")
    order = doc.xref_get_key(doc.pdf_catalog(), "OCProperties/D/Order")[1]
    print("  /Order :", order)
    rb = doc.xref_get_key(doc.pdf_catalog(), "OCProperties/D/RBGroups")[1]
    if rb not in ("[]", "null"):
        names = {x: v["name"] for x, v in ocgs.items()}
        print("  /RBGroups :", " ".join("[" + ", ".join(names[int(x)] for x in grp.split(" 0 R") if x.strip()) + "]"
              for grp in re.findall(r"\[([^\[\]]*)\]", rb[1:-1])))
    left = 0
    for page_no, page in enumerate(doc):
        data = b"".join(doc.xref_stream(x) for x in page.get_contents())
        used = re.findall(rb"/OC\s*/(OC\d+)\s*BDC", data)
        print(f"  page {page_no + 1} : {len(used)} bloc(s) /OC dans le contenu")
        for xref in re.findall(r"(\d+) 0 R", doc.xref_get_key(page.xref, "Annots")[1]):
            obj = doc.xref_object(int(xref), compressed=True)
            oc = re.search(r"/OC (\d+) 0 R", obj)
            if "SetOCGState" in obj or oc:
                parts: list[str] = []
                if "SetOCGState" in obj:
                    states = re.findall(r"/State\[(.*?)\]", obj)
                    for i, st in enumerate(states):
                        if "/AA" in obj:
                            parts.append(("survol : entrée " if i == 0 else "sortie ") + "→")
                        for mode, refs in re.findall(r"/(\w+)((?: \d+ 0 R)+)", st):
                            parts.append(f"{mode} {[ocgs[int(t)]['name'] for t in re.findall(r'(\d+) 0 R', refs)]}")
                else:
                    parts.append("(inerte)")
                cond = f"  [actif si {describe_oc(doc, int(oc.group(1)), ocgs)}]" if oc else ""
                print("    lien ->", "  ".join(parts) + cond)
        left += len(re.findall(rb"/Artifact\s*<<[^>]*Pagination[^>]*>>", data))
    if left:
        print(f"  ! {left} artefact(s) /Pagination non convertis restent dans le contenu")

def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("input", type=Path)
    ap.add_argument("output", type=Path, nargs="?")
    ap.add_argument("--on", action="store_true", help="toutes les OCG visibles à l'ouverture")
    ap.add_argument("--scope", choices=["none", "explicit", "page"], default="none",
                    help="espaces de noms (défaut : none = noms globaux)")
    ap.add_argument("--strip", action="append", metavar="MOTIFS",
                    help="supprime le contenu de ces calques (version élève)")
    ap.add_argument("--reveal", action="append", metavar="MOTIFS",
                    help="rend le contenu de ces calques définitivement visible (version corrigé)")
    for cat, what in (("print", "imprimés"), ("view", "affichés à l'ouverture du document"), ("export", "exportés")):
        ap.add_argument(f"--{cat}-on", action="append", metavar="MOTIFS", help=f"ces calques sont toujours {what}")
        ap.add_argument(f"--{cat}-off", action="append", metavar="MOTIFS", help=f"ces calques ne sont jamais {what}")
        ap.add_argument(f"--{cat}-auto", action="append", metavar="MOTIFS",
                        help=f"annule l'état forcé de {cat} de ces calques (y compris celui déclaré dans Typst)")
    ap.add_argument("--force", action="store_true",
                    help="continue malgré un décalage entre calques déclarés et artefacts (déconseillé)")
    ap.add_argument("--untag", action="store_true",
                    help="retire les balises d'accessibilité devenues inutiles (PDF plus léger, mais non accessible)")
    ap.add_argument("--layers-panel", action="store_true",
                    help="ouvre le panneau Calques à l'ouverture du PDF (/PageMode /UseOC)")
    ap.add_argument("--only", choices=["gap", "correction"], help="mode ancien, diagnostic : ne convertir que ce type")
    ap.add_argument("--no-actions", action="store_true", help="(obsolète) ignoré")
    ap.add_argument("--garbage", type=int, default=3, choices=range(0, 5), help="niveau garbage de PyMuPDF (défaut 3)")
    ap.add_argument("--report", action="store_true", help="décrire les OCG d'un PDF (sans le modifier)")
    args = ap.parse_args()

    if not args.input.exists():
        raise SystemExit(f"PDF introuvable : {args.input}")
    if args.report:
        return report(args.input)
    if args.output is None:
        raise SystemExit("Indique le PDF de sortie (ou utilise --report).")
    strip_pats, reveal_pats = split_patterns(args.strip), split_patterns(args.reveal)

    OCG_XREFS.clear()
    NEUTRALIZED.clear()  # (l'interface graphique appelle main() plusieurs fois dans le même processus)
    doc = pymupdf.open(args.input)
    try:
        namer = Namer(args.scope)
        if any(DEF_URI.match(u) or COND_URI.match(u) or STEPS_URI.match(u)
               for u in ((link.get("uri") or "") for _p, link in links_of(doc))):
            usage_opts = {cat: {k: split_patterns(getattr(args, f"{cat}_{k}")) for k in ("on", "off", "auto")}
                          for cat in USAGE_KEYS}
            toggles = process_named(doc, args.on, namer, strip_pats, reveal_pats, args.force, usage_opts)
        elif only_marks(doc):
            toggles = 0  # annotations et liens sécables seulement : pas de calque à créer
        else:
            if strip_pats or reveal_pats or args.scope != "none" or any(getattr(args, f"{c}_{k}") for c in USAGE_KEYS for k in ("on", "off", "auto")):
                print("  ! --strip, --reveal, --scope et --print/view/export-* ne concernent que le mode nommé (ocg.typ) : ignorés")
            toggles = process_legacy(doc, args.on, args.only)
        n_deco = process_link_decorations(doc, namer)
        if n_deco:
            print(f"Liens sécables    : {n_deco} lien(s) redessiné(s) ligne par ligne")
        n_annot = process_annotations(doc)
        if any(n_annot.values()):
            print(f"Annotations       : {n_annot['note']} note(s), {n_annot['hl']} marquage(s), {n_annot['attach']} pièce(s) jointe(s)")
        if args.untag:
            st = untag_document(doc)
            print(f"Balises retirées  : {st['blocs']} contenu(s) marqué(s), structure d'accessibilité, "
                  f"{st['annotations']} annotation(s) neutralisée(s)")
        if args.layers_panel:
            doc.xref_set_key(doc.pdf_catalog(), "PageMode", "/UseOC")
        doc.save(args.output, garbage=args.garbage, deflate=True)
        print(f"Liens cliquables  : {toggles}")
        print(f"Sortie            : {args.output}")
    finally:
        doc.close()


if __name__ == "__main__":
    main()
