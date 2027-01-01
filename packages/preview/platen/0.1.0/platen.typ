// SPDX-FileCopyrightText: 2026 Zygmunt Krynicki
// SPDX-License-Identifier: Apache-2.0
// Platen — a small terminal emulator and screen renderer in pure Typst.
//
// The platen is the roller of a typewriter or teleprinter, where the
// characters are struck onto the paper.
//
// It draws static demonstrations of terminal behaviour: feed
// a control sequence to a terminal, then draw the screen that results. The
// file imports only input.typ, which sits beside it, and has two halves:
//
//   1. the emulator: a terminal state made of plain dictionaries and arrays,
//      and pure functions that return a new state;
//   2. the renderer: Typst content drawn from a state, black on white, with
//      teaching aids a real terminal cannot show (marks, callouts, arrows,
//      before/after comparisons, step strips).
//
// input.typ adds the other direction: what the terminal sends when a
// person types or uses the mouse, and drawings of keys and the mouse.
//
// It models the ideal terminal described by ECMA-48, the DEC VT manuals and
// xterm's ctlseqs. Where DEC and xterm disagree it follows xterm; each such
// place carries a comment starting with "xterm:".
//
// ===========================================================================
// PUBLIC API
// ===========================================================================
//
// Rows and columns are 1-based everywhere, as in CUP.
//
// --- Emulator --------------------------------------------------------------
//
// terminal(rows: 6, cols: 20, lines: (), cursor: (1, 1), tab-width: 8) -> state
//     A new terminal. `lines` puts text on the screen, one string per row
//     (none skips a row); `cursor` is (row, col).
//       #let t = platen.terminal(rows: 4, cols: 20, lines: ("$ ls", "a.txt"), cursor: (3, 1))
//
// feed(state, ..inputs) -> state
//     Sends input to the terminal. Each input is one of:
//       - a string, taken as raw characters:        "\u{1b}[2JHello\r\n"
//       - an array of tokens in Platen's notation: ("CSI", "12", ";", "40", "H")
//         In an array a control name ("ESC", "CSI", "OSC", "ST", "BEL", "SS3",
//         "DCS", any C0 name, "SP", "DEL") stands for that control; every other
//         string is literal. Arrays may nest and may contain raw strings with
//         escape characters in them. A "{Pn}" placeholder is an error.
//       - literal("SO"): text that looks like a control name but is literal.
//       #let t = platen.feed(t, ("CSI", "2", ";", "5", "H"), "Hello")
//
// literal(text) -> input
//     Marks text as literal inside a token array (see feed).
//
// steps(state, inputs) -> array of states
//     Feeds each input in turn and returns the state after each one.
//       #let (a, b) = platen.steps(t, ("abc", ("CSI", "2", "D")))
//
// tokens(..inputs) -> array of tokens
//     Turns raw input back into Platen's token notation, for display.
//     Text that spells a control name comes back as literal(text), so that
//     feeding the tokens prints it.
//       #platen.tokens("\u{1b}[1;31mhi")   // ("CSI", "1", ";", "31", "m", "hi")
//
// screen-text(state, trim: true) -> array of strings
//     The screen as one string per row; erased cells read as spaces.
// row-text(state, row, trim: true) -> string
// cell(state, row, col) -> (ch:, pen:, link:)
//     One cell. `ch` is none for a cell that is erased or was never written.
//     Use this rather than state.screen directly: in the stored cells a pen
//     of none stands for the default pen.
// pen(..attributes) -> pen
//     The default pen with some attributes changed, for comparing in tests.
//       #assert.eq(platen.cell(t, 1, 1).pen, platen.pen(bold: true, fg: 1))
// diff(before, after) -> array of (row:, cols: (from, to))
//     The runs of cells that differ between two states of the same size.
// links(state) -> array of (row:, cols: (from, to), uri:, id:)
//     The runs of cells that carry an OSC 8 hyperlink, for callouts.
//       callouts: platen.links(t).map(l => platen.callout(l.row, l.cols, l.uri))
//
// --- State -----------------------------------------------------------------
//
//   rows, cols     screen size
//   screen         the active buffer: array of rows, each an array of cells
//                  (ch:, pen:, link:); pen is none for the default pen.
//                  A wide character is its cell followed by a spacer cell
//                  whose ch is the empty string.
//   line-attrs     per row: "single", "double" (DECDWL), "double-top" or
//                  "double-bottom" (DECDHL); other-line-attrs for the
//                  inactive buffer
//   wrapped        per row: true when autowrap continued the line onto the
//                  next (other-wrapped for the inactive buffer)
//   other-screen   the inactive buffer (the alternate one while alt is false)
//   alt            true while the alternate screen is shown
//   cursor         (row:, col:, pending:, visible:, style:, blink:)
//                  pending is the deferred-wrap ("last column") flag;
//                  style is "block", "underline" or "bar" (DECSCUSR)
//   pen            current rendition: (bold:, faint:, italic:, underline: 0–5,
//                  blink: 0–2, inverse:, conceal:, strike:, overline:,
//                  fg:, bg:, ul:). Underline 1 single, 2 double, 3 curly,
//                  4 dotted, 5 dashed. A colour is none (default), an integer
//                  0–255 (palette index) or an (r, g, b) array.
//   link           current OSC 8 hyperlink: none or (uri:, id:)
//   saved          DECSC slot of the active buffer: none or (row:, col:,
//                  pending:, pen:, decom:, charsets:)
//   other-saved    DECSC slot of the inactive buffer
//   margins        (top:, bottom:, left:, right:) scrolling region
//   modes          flags: irm, lnm, decckm, decom, decawm, dectcem, decnkm,
//                  declrmm, and by number "47", "1047", "1049", "2004" and
//                  the other report-only modes in _flag-modes
//   tabs           sorted array of tab stop columns
//   charsets       (g: ("B", "B", "B", "B"), gl: 0, ss: none); "0" is DEC
//                  Special Graphics, "A" United Kingdom, "B" ASCII
//   title, icon    window title and icon name (OSC 0, 1, 2)
//   reply          everything the terminal has answered (DSR, DECRQM)
//   kbd            the kitty keyboard flags of the active buffer: a stack,
//                  the last entry in force, (0,) at first; other-kbd for
//                  the inactive buffer (CSI > u, CSI < u, CSI = u)
//   bell           number of BELs received
//   log            ignored input: array of (seq: tokens, why: string)
//   parser, seq, last-char, written, dca, tab-width
//                  internal: the parser between calls, the sequence being
//                  dispatched, the character REP repeats, the cell a
//                  combining mark would join, the characters read so far
//                  of a VT52 cursor address, the tab interval
//
// --- Renderer --------------------------------------------------------------
//
// render(state, ..options) -> content
//     Draws the screen. Options (all named):
//       size: 8pt            font size of the cells
//       width: auto          instead of size: the outer width of the frame
//       font: "DejaVu Sans Mono", line-height: 1.17 (cell height in em)
//       frame: true          draw the frame;  inset: 2pt  frame to cells
//       rulers: false        true, "rows" or "cols": 1-based numbers
//       show-erased: false   draw a small dot in erased cells
//       show-cursor: auto    auto follows DECTCEM; true also draws a hidden
//                            cursor (dotted); false never draws it
//       show-margins: false  dashed lines at the scrolling margins
//       show-tabs: false     tab stops as triangles under the frame
//       show-title: false    the window title in a strip above the frame
//       show-links: false    dotted underline under OSC 8 hyperlinks
//       show-wrap: false     a hook at the right edge of each line that
//                            autowrap continued onto the next
//       color: false         use SGR colours (default is black and white)
//       faint: "hatch"       how SGR 2 prints: "hatch" (stripes across the
//                            text) and "outline" use only black; "gray"
//       conceal: "hide"      how SGR 8 prints: "hide" or "mark" (dotted box);
//                            either way without its underline, strike or
//                            overline
//       blink: "steady"      how SGR 5 and 6 print: "steady" (as if they did
//                            not blink), "mark" (a dashed box, with short
//                            dashes for rapid blink) or "off" (the phase in
//                            which it is not shown, drawn as concealed text)
//       legend: auto         a key to the boxes that conceal: "mark" and
//                            blink: "mark" draw, outside the frame: "right",
//                            "left", "top" or "bottom"; auto is "right";
//                            none for no key. It lists only the boxes that
//                            are on the screen, and is left out when there
//                            are none. compare and strip draw one legend
//                            for all their screens, beside the last one
//                            (the first one for "left").
//       legend-for: ()       other states whose boxes the legend explains
//                            as well, as compare and strip need
//       wide: "glyph"        wide characters: "glyph" sets them across two
//                            cells; "box" draws the code point in a box,
//                            for when no font has them
//       wide-font: auto      font (or list) for characters outside `font`
//       edges: (0.928, 0.236)  ascent and descent of `font` in em; change
//                            them with the font so that box drawing joins
//       marks: ()            array of mark(…)
//       callouts: ()         array of callout(…)
//       arrows: ()           array of arrow(…)
//       overlays: ()         array of pointer(…): drawings over the screen;
//                            the frame's box grows to hold them
//       hide-rows: ()        rows to elide: numbers or (from, to) pairs
//       hide-cols: ()        columns to elide, likewise
//       label-size: auto     text size of callout and arrow labels
//       #platen.render(t, rulers: true, marks: (platen.mark(2, (1, 5)),))
//
// mark(rows, cols, style: "outline", badge: none) -> mark
//     Highlights cells. `rows` and `cols` are a number, a (from, to) pair or
//     auto for all. Styles: "outline" (thick), "thin", "dotted", "dashed",
//     "hatch", "backhatch", "dots", "badge" (thin outline with a numbered
//     badge; numbers count up unless `badge` gives the text). `badge` adds a
//     badge to any style.
//       platen.mark(2, 5)   platen.mark(3, auto, style: "hatch")   platen.mark((1, 2), (4, 9), badge: "A")
//
// callout(rows, cols, body, side: "right", shift: 0, edge: auto,
//         outline: true, width: auto) -> callout
//     A label outside the frame joined to a cell or range by a leader line.
//     `side` is "left", "right", "top" or "bottom". The leader runs along a
//     cell boundary so that it does not strike through text: `edge` picks
//     which one ("start", "middle" or "end" of the range, across the side's
//     axis). `shift` moves the label along the side, in cells. `width` wraps
//     the label.
//       platen.callout(2, 7, [cursor], side: "top")
//
// arrow(from, to, bend: 0, label: none) -> arrow
//     An arrow from one cell to another, each given as (row, col). `bend`
//     curves it (positive bends to the left of the direction of travel, in
//     fractions of its length).
//       platen.arrow((1, 1), (3, 10), bend: 0.2, label: [CUP])
//
// compare(before, input, after: auto, dir: ltr, changed: "hatch",
//         only-changed: false, cursor-arrow: false, token: auto, seq: auto,
//         gap: 8pt, size: 8pt, fit: none, before-args: (:), after-args: (:),
//         ..render-options) -> content
//     Two screens with the sequence that leads from one to the other between
//     them. `after` defaults to feed(before, input). Cells that changed are
//     marked on the second screen in the `changed` mark style (none for no
//     marking). `only-changed` elides rows that did not change. Across a
//     resize (DECCOLM) nothing is marked or elided. `cursor-arrow`
//     draws an arrow from the old cursor position to the new one (none
//     across a resize). `token` is
//     the hook that draws one token (pass one to match a document); `seq` replaces
//     the whole label. `dir` is ltr (side by side) or ttb (stacked). `fit`
//     is a length, or a ratio of the space available such as 100%: the
//     screens are made smaller, never larger, until the whole fits.
//       #platen.compare(t, ("CSI", "2", "K"), token: my-token, rulers: true)
//
// strip(initial, inputs, columns: auto, show-initial: true, changed: "hatch",
//       numbered: true, captions: auto, token: auto, gap: 8pt, size: 8pt,
//       caption-size: 8pt, fit: none, ..render-options) -> content
//     Several steps in a row: the screen after each input, captioned with the
//     input. `captions` replaces the captions (array of content).
//       #platen.strip(t, ("ab", ("CR",), ("LF",)), size: 6pt)
//
// show-seq(tokens, token: auto) -> content
//     Draws a token array the way compare and strip do. The default token
//     renderer boxes control names, sets parameters in italics and literals
//     in the monospace font. A `token` hook is given each token: a string,
//     or literal(text), which is (raw: text).
//
// --- Input ----------------------------------------------------------------
//
// What the terminal sends to the host for a person's action, following
// xterm's ctlseqs ("PC-Style Function Keys", "Alt and Meta Keys", "Mouse
// Tracking") and, while kitty keyboard flags are set, kitty's keyboard
// protocol. The state is only read: modes decckm, decnkm (also set by
// DECKPAM), lnm; mouse modes 9, 1000, 1002, 1003 and encodings 1005, 1006,
// 1015, 1016 (when several are set, the highest number is used; xterm
// keeps the last one set); 1004; 2004; kbd. Cases the sources leave open
// are refused with an error rather than guessed: Super or Hyper with
// xterm's encoding, keypad digits, highlight tracking (1001).
//
// key(name, mods: (), event: "press", text: auto) -> action
//     A key event. `name` is one character ("a", ";"; a letter is its key,
//     Shift makes it upper-case) or a key name: Enter, Tab, Backspace,
//     Escape (Esc), Space, Up, Down, Left, Right, Home, End, Insert,
//     Delete, PageUp, PageDown, F1–F12, KP_Enter, KP_Add, KP_Subtract,
//     KP_Multiply, KP_Divide, KP_Separator, KP_Equal, and the modifier
//     keys Shift, Ctrl, Alt, Meta, Super, Hyper. `mods` is a name or an
//     array of them: "shift", "alt", "ctrl", "meta", "super", "hyper".
//     `event` is "press", "repeat" or "release". `text` is the character
//     a shifted non-letter key types. Alt and Meta send ESC before the key
//     (xterm with altSendsEscape or metaSendsEscape; its default, setting
//     the eighth bit, is not modelled).
//       platen.key("c", mods: "ctrl")   platen.key("Up", mods: ("shift", "alt"))
// mouse(event, row, col, button: auto, mods: (), from: none, px: none) -> action
//     A mouse event at a cell: "press", "release", "click" (press and
//     release), "drag" (motion with `button` held), "move" (motion with no
//     button), "wheel-up", "wheel-down". `button` is "left" (the default
//     for button events), "middle" or "right". `from` is the cell the
//     pointer came from, drawn as a trail. `px` is the position in pixels
//     that mode 1016 reports.
//       platen.mouse("drag", 5, 6, from: (5, 3))
// focus(gained) -> action        paste(text) -> action
//     The window gains or loses the focus (mode 1004); text is pasted
//     (bracketed by mode 2004).
// encode(state, action) -> token array or none
//     What the terminal sends, in Platen's token notation; none when it
//     sends nothing (a release in xterm's key encoding, motion without
//     1002 or 1003, any mouse event with tracking off, …). Text that
//     spells a control name, such as a pasted "BEL", is literal(text).
//       #assert.eq(platen.encode(t, platen.mouse("press", 5, 3)), ("CSI", "<", "0", ";", "3", ";", "5", "M"))
// reports(state, action) -> array of token arrays
//     The same, one array per report (a click is two); empty for nothing.
// explain(state, action) -> string
//     A short phrase saying which rule applied, or why nothing is sent.
//
// keycap(label, state: "up", size: 8pt, width: auto, caption: auto,
//        finger: auto) -> content
//     A key in isometric projection, its legend at the far left of its
//     top. `state` is "up" (at rest: the sides of the key show in full),
//     "press" (going down: sunk halfway into its well in the deck, a finger
//     on it, an arrow down), "held" (down: sunk as far as it goes),
//     "repeat" (held, with a circular arrow) or "release" (coming up: the
//     finger lifted clear of its shadow, an arrow up). The caption under it
//     names the state unless given (none hides it).
// keystroke(action, size: 8pt, captions: true) -> content
//     A key action as keycaps: each modifier held, "+", the key in the
//     state of the event. The keys stand on one line whatever their height.
// mouse-glyph(button: none, event: none, size: 8pt) -> content
//     A mouse from above. The button is black while down (press, click,
//     drag) and hatched as it comes up (release); arrows above show the
//     motion of the button; the wheel gets ridges and a double arrow.
// pointer(action, badge: true) -> overlay
//     For render's `overlays`: a hand whose finger tip is on the action's
//     cell, a trail from `from` (dashed for a move, solid for a drag, with
//     a ring where it started, filled for a drag), strike lines for a press
//     or click, and beside the hand a mouse-glyph and the modifiers held.
//       #platen.render(t, overlays: (platen.pointer(platen.mouse("press", 2, 3)),))
// input-strip(state, actions, states: auto, columns: auto,
//             show-screen: auto, show-why: true, numbered: true,
//             captions: auto, token: auto, gap: 8pt, size: 8pt,
//             caption-size: 8pt, fit: none, ..render-options) -> content
//     One frame per action, as strip does for output: the keys drawn (for
//     a key action), the screen (by default when any action is a mouse
//     action, with its pointer), a caption, and what the terminal sends,
//     one report to a line, or "sends nothing" and, with show-why, why.
//     `states` gives each action a state of its own, to compare modes.
//     `fit` as for compare.
//       #platen.input-strip(t, (platen.mouse("press", 5, 3), platen.mouse("release", 5, 3)), fit: 100%)
//
// Wide characters: a grapheme cluster takes one cell, or two if it is East
// Asian Wide or Fullwidth or an emoji with emoji presentation (_wide-ranges,
// an approximation of the Unicode tables; a cluster with U+FE0F is wide).
// The second cell is a spacer. Writing one in the last column, overwriting
// or erasing half of one, and ICH/DCH through one follow xterm.
//
// Marks, callouts and arrows must name rows and columns that exist: one
// that does not is an error, not something to clamp.
//
// Also modelled, beyond the basics: VT52 mode; DECSCNM (drawn as a reversed
// screen); DECDWL and DECDHL (drawn stretched; such a line holds half as
// many characters, but its right half is not erased and the cursor is not
// confined to it); SL, SR, DECIC, DECDC, DECBI, DECFI; the rectangular
// area functions DECFRA, DECERA, DECSERA, DECCRA, DECCARA, DECRARA with
// DECSACE; DECSCA with DECSEL and DECSED; CTC and DECST8C; XTPUSHSGR and
// XTPOPSGR (the whole rendition only); xterm's reverse wraparound (mode
// 45); kitty's SGR 221 and 222; DECCOLM (80 or 132 columns, only while
// mode 40 allows it, as in xterm) with DECNCSM.
//
// Not implemented (all are logged in state.log when received): DA1/DA2,
// DECRQSS, DECRQCRA, window operations, the kitty keyboard protocol's
// query (its flags are recorded, for the input side),
// character sets other than ASCII, UK and DEC Special Graphics, the GR
// half of the code (LS1R and friends), the payloads of DCS, APC, PM and
// SOS, and OSC other than 0, 1, 2 and 8. There is no scrollback (ED 3
// does nothing), no resize other than DECCOLM's, and only one page.
// Blinking text does not blink: render's `blink` option says how to print
// it, and `legend` explains the boxes that stand for it.
//
// Names starting with an underscore are internal.

// The input side (keys, mouse, focus, paste) lives in input.typ; its
// public names are part of this module.
#import "input.typ": key, mouse, focus, paste, reports, encode, explain, keycap, keystroke, mouse-glyph, pointer, _describe

// ===========================================================================
// 1. EMULATOR
// ===========================================================================

// ---------------------------------------------------------------------------
// Tables

// C0 control names, SP and DEL, by code.
#let _c0-names = (
  "NUL", "SOH", "STX", "ETX", "EOT", "ENQ", "ACK", "BEL", "BS", "HT", "LF",
  "VT", "FF", "CR", "SO", "SI", "DLE", "DC1", "DC2", "DC3", "DC4", "NAK",
  "SYN", "ETB", "CAN", "EM", "SUB", "ESC", "FS", "GS", "RS", "US",
)
#let _c0-codes = {
  let m = (:)
  for (i, n) in _c0-names.enumerate() { m.insert(n, i) }
  m.insert("SP", 0x20)
  m.insert("DEL", 0x7f)
  m
}

// C1 controls by the final byte of their 7-bit form, ESC Fe.
#let _c1-finals = (
  "IND": "D", "NEL": "E", "HTS": "H", "RI": "M", "SS2": "N", "SS3": "O",
  "DCS": "P", "SOS": "X", "CSI": "[", "ST": "\\", "OSC": "]", "PM": "^",
  "APC": "_",
)
#let _c1-by-final = {
  let m = (:)
  for (k, v) in _c1-finals { m.insert(v, k) }
  m
}

// DEC Special Graphics: what the bytes 0x5F–0x7E show while the set is
// invoked (VT100 User Guide, table 3-9; xterm ctlseqs "ESC ( 0").
#let _dec-graphics = (
  "_": " ", "`": "◆", "a": "▒", "b": "␉", "c": "␌", "d": "␍", "e": "␊",
  "f": "°", "g": "±", "h": "␤", "i": "␋", "j": "┘", "k": "┐", "l": "┌",
  "m": "└", "n": "┼", "o": "⎺", "p": "⎻", "q": "─", "r": "⎼", "s": "⎽",
  "t": "├", "u": "┤", "v": "┴", "w": "┬", "x": "│", "y": "≤", "z": "≥",
  "{": "π", "|": "≠", "}": "£", "~": "·",
)

// DEC private modes that are only recorded (and reported by DECRQM): they
// change what the terminal sends, not what it shows.
#let _flag-modes = (
  "40", "95", "9", "1000", "1001", "1002", "1003", "1004", "1005", "1006", "1015", "1016",
  "2004", "2026",
)

// Code points that take two cells: East Asian Wide and Fullwidth, and the
// emoji that have emoji presentation by default. This is an approximation of
// Unicode's EastAsianWidth.txt and emoji-data.txt: whole blocks are taken
// where nearly all of a block is wide, and unassigned code points inside the
// ranges count as wide too.
#let _wide-ranges = (
  (0x1100, 0x115f), (0x231a, 0x231b), (0x2329, 0x232a), (0x23e9, 0x23ec),
  (0x23f0, 0x23f0), (0x23f3, 0x23f3), (0x25fd, 0x25fe), (0x2614, 0x2615),
  (0x2648, 0x2653), (0x267f, 0x267f), (0x2693, 0x2693), (0x26a1, 0x26a1),
  (0x26aa, 0x26ab), (0x26bd, 0x26be), (0x26c4, 0x26c5), (0x26ce, 0x26ce),
  (0x26d4, 0x26d4), (0x26ea, 0x26ea), (0x26f2, 0x26f3), (0x26f5, 0x26f5),
  (0x26fa, 0x26fa), (0x26fd, 0x26fd), (0x2705, 0x2705), (0x270a, 0x270b),
  (0x2728, 0x2728), (0x274c, 0x274c), (0x274e, 0x274e), (0x2753, 0x2755),
  (0x2757, 0x2757), (0x2795, 0x2797), (0x27b0, 0x27b0), (0x27bf, 0x27bf),
  (0x2b1b, 0x2b1c), (0x2b50, 0x2b50), (0x2b55, 0x2b55), (0x2e80, 0x303e),
  (0x3041, 0x33ff), (0x3400, 0x4dbf), (0x4e00, 0xa4cf), (0xa960, 0xa97f),
  (0xac00, 0xd7a3), (0xf900, 0xfaff), (0xfe10, 0xfe19), (0xfe30, 0xfe6f),
  (0xff01, 0xff60), (0xffe0, 0xffe6), (0x16fe0, 0x18dff), (0x1b000, 0x1b2ff),
  (0x1f004, 0x1f004), (0x1f0cf, 0x1f0cf), (0x1f18e, 0x1f18e),
  (0x1f191, 0x1f19a), (0x1f200, 0x1f2ff), (0x1f300, 0x1f64f),
  (0x1f680, 0x1f6ff), (0x1f7e0, 0x1f7eb), (0x1f900, 0x1f9ff),
  (0x1fa70, 0x1faff), (0x20000, 0x3fffd),
)

// The number of cells a character takes: 1 or 2. A cluster that contains
// the emoji variation selector U+FE0F is wide whatever its base.
#let _width(ch) = {
  if ch.len() < 3 { return 1 } // below U+0800: nothing is wide
  let c = str.to-unicode(ch.codepoints().first())
  if c >= 0x1100 and _wide-ranges.any(r => c >= r.at(0) and c <= r.at(1)) { 2 }
  else if "\u{fe0f}" in ch { 2 }
  else { 1 }
}

// The second cell of a wide character holds the empty string.
#let _spacer = ""

// SUB shows an error character: U+2426 in xterm, a reversed question mark
// on DEC terminals. The renderer draws it as the latter.
#let _error-char = "␦"

#let _default-pen = (
  bold: false, faint: false, italic: false, underline: 0, blink: 0,
  inverse: false, conceal: false, strike: false, overline: false,
  fg: none, bg: none, ul: none,
  // DECSCA: characters written with it survive the selective erases. It
  // travels with the pen but is not a rendition, and SGR 0 leaves it alone.
  protect: false,
)
// A cell that was never written. A cell's pen is none when it is the
// default pen: Typst hashes the arguments of every function call, and a
// screen of cells that each carry a twelve-field pen makes every call that
// takes the state several times slower.
#let _empty-cell = (ch: none, pen: none, link: none)
#let _default-charsets = (g: ("B", "B", "B", "B"), gl: 0, ss: none)
#let _parser-ground = (
  state: "ground", // ground | esc | csi | dcs | str
  private: "",     // CSI private marker: one of < = > ?
  params: "",      // CSI parameter bytes, unparsed
  inter: "",       // intermediate bytes
  bad: false,      // malformed CSI: consume to the final byte, then ignore
  kind: "",        // string kind: OSC, DCS, SOS, PM or APC
  data: "",        // string payload
  esc: false,      // an ESC was seen inside a string (maybe the start of ST)
)

/// The default pen with some attributes changed.
#let pen(..attrs) = _default-pen + attrs.named()

// ---------------------------------------------------------------------------
// Construction

#let _default-tabs(cols, width) = range(width + 1, cols + 1, step: width)

#let _default-modes = {
  let m = (
    irm: false, lnm: false, decckm: false, decom: false, decawm: true,
    dectcem: true, decnkm: false, declrmm: false, decanm: true,
    decscnm: false, revwrap: false, rect-extent: false, deccolm: false,
    "47": false, "1047": false, "1049": false,
  )
  for k in _flag-modes { m.insert(k, false) }
  m
}

/// A new terminal, optionally with text on the screen.
#let terminal(rows: 6, cols: 20, lines: (), cursor: (1, 1), tab-width: 8) = {
  assert(rows >= 1 and cols >= 1, message: "vt: the screen needs at least one cell")
  let blank = (_empty-cell,) * cols
  let screen = (blank,) * rows
  for (i, l) in lines.enumerate() {
    if l == none or i >= rows { continue }
    let j = 0
    for ch in l.clusters() {
      let w = _width(ch)
      if j + w > cols { break }
      screen.at(i).at(j) = (ch: ch, pen: none, link: none)
      if w == 2 { screen.at(i).at(j + 1) = (ch: _spacer, pen: none, link: none) }
      j += w
    }
  }
  (
    rows: rows,
    cols: cols,
    tab-width: tab-width,
    screen: screen,
    other-screen: (blank,) * rows,
    wrapped: (false,) * rows,
    other-wrapped: (false,) * rows,
    line-attrs: ("single",) * rows,
    other-line-attrs: ("single",) * rows,
    sgr-stack: (),
    alt: false,
    cursor: (
      row: calc.clamp(cursor.at(0), 1, rows),
      col: calc.clamp(cursor.at(1), 1, cols),
      pending: false, visible: true, style: "block", blink: true,
    ),
    pen: _default-pen,
    link: none,
    saved: none,
    other-saved: none,
    margins: (top: 1, bottom: rows, left: 1, right: cols),
    modes: _default-modes,
    tabs: _default-tabs(cols, tab-width),
    charsets: _default-charsets,
    last-char: none,
    written: none,
    dca: none,
    title: "",
    icon: "",
    reply: "",
    bell: 0,
    log: (),
    kbd: (0,),
    other-kbd: (0,),
    parser: _parser-ground,
    seq: (), // tokens of the sequence being dispatched, for the log
  )
}

// ---------------------------------------------------------------------------
// Queries

/// One cell: (ch:, pen:, link:).
#let cell(s, row, col) = {
  let c = s.screen.at(row - 1).at(col - 1)
  if c.pen == none { c.pen = _default-pen }
  c
}

/// One row as a string; erased cells read as spaces.
#let row-text(s, row, trim: true) = {
  let t = s.screen.at(row - 1).map(c => if c.ch == none { " " } else { c.ch }).join("")
  if trim { t.trim(" ", at: end) } else { t }
}

/// The screen as an array of strings.
#let screen-text(s, trim: true) = range(1, s.rows + 1).map(r => row-text(s, r, trim: trim))

/// Runs of cells that differ between two states.
#let diff(a, b) = {
  assert(a.rows == b.rows and a.cols == b.cols, message: "platen.diff: the screens differ in size")
  let out = ()
  for r in range(a.rows) {
    let ra = a.screen.at(r)
    let rb = b.screen.at(r)
    if ra == rb { continue }
    let start = none
    for c in range(a.cols) {
      if ra.at(c) != rb.at(c) {
        if start == none { start = c }
      } else if start != none {
        out.push((row: r + 1, cols: (start + 1, c)))
        start = none
      }
    }
    if start != none { out.push((row: r + 1, cols: (start + 1, a.cols))) }
  }
  out
}

/// Runs of cells that carry an OSC 8 hyperlink.
#let links(s) = {
  let out = ()
  for (r, line) in s.screen.enumerate() {
    let start = none
    let cur = none
    for (c, cell) in (line + (_empty-cell,)).enumerate() {
      if cell.link != cur {
        if cur != none { out.push((row: r + 1, cols: (start + 1, c), uri: cur.uri, id: cur.id)) }
        start = c
        cur = cell.link
      }
    }
  }
  out
}

// ---------------------------------------------------------------------------
// Input conversion

/// Marks text as literal inside a token array.
#let literal(text) = (raw: text)

// Text as a token: literal(text) when it spells a control name, which a
// token array would otherwise read as that control.
#let _lit(t) = if t in _c0-codes or t in _c1-finals { literal(t) } else { t }

// Any accepted input as one string of characters.
#let _to-string(input) = {
  if type(input) == str { return input }
  if type(input) == dictionary { return input.raw }
  assert(type(input) == array, message: "vt: input must be a string or an array of tokens")
  let parts = input.map(t => {
    if type(t) != str { _to-string(t) }
    else if t in _c0-codes { str.from-unicode(_c0-codes.at(t)) }
    else if t in _c1-finals { "\u{1b}" + _c1-finals.at(t) }
    else {
      assert(
        not (t.len() > 2 and t.starts-with("{") and t.ends-with("}")),
        message: "vt: the parameter " + t + " has no value; feed a concrete sequence",
      )
      t
    }
  })
  parts.join("", default: "")
}

// Several inputs as one string. A string given directly is raw text; only
// inside an array are control names recognised.
#let _join-inputs(inputs) = inputs.map(_to-string).join("", default: "")

// The characters of the input: code points, not grapheme clusters. A
// cluster would join a combining mark, a ZWJ or a variation selector to the
// final byte of a control sequence that it follows, and CR to LF. Clusters
// are formed only from text that is about to be printed (see _print-text).
#let _chars(data) = data.codepoints()

#let _code(ch) = str.to-unicode(ch)

/// Raw input as tokens in Platen's notation, for display.
#let tokens(..inputs) = {
  // An 8-bit C1 control is shown as its 7-bit form, ESC Fe.
  let cs = _chars(_join-inputs(inputs.pos())).map(ch => {
    let c = _code(ch)
    if c >= 0x80 and c < 0xa0 { ("\u{1b}", str.from-unicode(c - 0x40)) } else { (ch,) }
  }).flatten()
  let n = cs.len()
  let out = ()
  let lit = ""
  let i = 0
  let is-control(ch) = {
    let c = _code(ch)
    c < 0x20 or c == 0x7f
  }
  while i < n {
    let ch = cs.at(i)
    let c = _code(ch)
    if c >= 0x20 and c != 0x7f { lit += ch; i += 1; continue }
    if lit != "" { out.push(_lit(lit)); lit = "" }
    if c == 0x7f { out.push("DEL"); i += 1; continue }
    if c != 0x1b { out.push(_c0-names.at(c)); i += 1; continue }
    let name = if i + 1 < n { _c1-by-final.at(cs.at(i + 1), default: none) } else { none }
    if name == none {
      // ESC with intermediates and a final byte, one token each.
      out.push("ESC")
      i += 1
      while i < n and _code(cs.at(i)) >= 0x20 and _code(cs.at(i)) < 0x30 {
        out.push(if cs.at(i) == " " { "SP" } else { cs.at(i) })
        i += 1
      }
      if i < n and not is-control(cs.at(i)) { out.push(cs.at(i)); i += 1 }
      continue
    }
    out.push(name)
    i += 2
    if name == "CSI" {
      // Private marker, numbers and separators, intermediates, final.
      let num = ""
      while i < n and _code(cs.at(i)) >= 0x20 and _code(cs.at(i)) < 0x40 {
        let p = cs.at(i)
        if p >= "0" and p <= "9" { num += p }
        else {
          if num != "" { out.push(num); num = "" }
          out.push(if p == " " { "SP" } else { p })
        }
        i += 1
      }
      if num != "" { out.push(num) }
      if i < n and not is-control(cs.at(i)) { out.push(cs.at(i)); i += 1 }
    } else if name in ("OSC", "DCS", "SOS", "PM", "APC") {
      // Payload up to the terminator, split at semicolons.
      let data = ""
      while i < n and not is-control(cs.at(i)) { data += cs.at(i); i += 1 }
      for (k, part) in data.split(";").enumerate() {
        if k > 0 { out.push(";") }
        if part != "" { out.push(_lit(part)) }
      }
    }
  }
  if lit != "" { out.push(_lit(lit)) }
  out
}

// ---------------------------------------------------------------------------
// Screen primitives
//
// These take and return a state. Rows and columns are 1-based and must be
// in range; callers clamp.

// The cell that erasing leaves behind. xterm: erased cells take the current
// background colour ("background colour erase") and no other attribute.
#let _blank(s) = {
  if s.pen.bg == none { _empty-cell }
  else { (ch: none, pen: _default-pen + (bg: s.pen.bg), link: none) }
}

// Repairs a row after an edit that may have cut a wide character in two:
// a first half without its second half, or a second half without its first,
// becomes blank. xterm does the same before it writes, erases, inserts or
// deletes (DamagedCells in util.c).
#let _heal(s, row) = {
  let line = s.screen.at(row - 1)
  let n = line.len()
  let broken = ()
  for i in range(n) {
    let g = line.at(i).ch
    if g == none or g.len() == 1 { continue }
    if g == _spacer {
      let lead = if i == 0 { none } else { line.at(i - 1).ch }
      if lead == none or lead == _spacer or _width(lead) != 2 { broken.push(i) }
    } else if _width(g) == 2 {
      if i + 1 >= n or line.at(i + 1).ch != _spacer { broken.push(i) }
    }
  }
  if broken.len() == 0 { return s }
  let blank = _blank(s)
  for i in broken { line.at(i) = blank }
  s.screen.at(row - 1) = line
  s
}

// Clears columns kl..kr of a row the way xterm repairs the wide characters
// that an edit cuts (ClearInLine in util.c, ClearCells in screen.c): the
// range grows to take in both halves of a wide character at either end,
// and its cells become written spaces, unless the range reaches the last
// column: then they are erased.
#let _clear-cut(s, row, kl, kr) = {
  let line = s.screen.at(row - 1)
  let fill = _blank(s)
  if kr < s.cols { fill = fill + (ch: " ") }
  if kr < s.cols and line.at(kr).ch == _spacer { kr += 1 }
  if kl > 1 and line.at(kl - 1).ch == _spacer { kl -= 1 }
  s.screen.at(row - 1) = line.slice(0, kl - 1) + (fill,) * (kr - kl + 1) + line.slice(kr)
  s
}

// Before xterm writes n cells from column col of a row, or deletes them,
// it clears what the edit would leave of the wide characters it cuts
// (DamagedCells in util.c): the first half before col when col holds a
// second half, and the second half at col + n when that cell holds one.
#let _clear-damaged(s, row, col, n) = {
  let line = s.screen.at(row - 1)
  let kl = if col > 1 and line.at(col - 1).ch == _spacer { col - 1 } else { col + 1 }
  let k = calc.min(col + n, s.cols)
  let kr = if line.at(k - 1).ch == _spacer { k } else { col - 1 }
  if kr < kl { return s }
  _clear-cut(s, row, kl, kr)
}

// Erases columns c1..c2 of a row. Erasing to the end of the line also
// forgets that the line was wrapped.
#let _erase-cells(s, row, c1, c2) = {
  if c1 > c2 { return s }
  let line = s.screen.at(row - 1)
  s.screen.at(row - 1) = line.slice(0, c1 - 1) + (_blank(s),) * (c2 - c1 + 1) + line.slice(c2)
  if c2 == s.cols { s.wrapped.at(row - 1) = false }
  _heal(s, row)
}

// Erases whole rows r1..r2. xterm: they also become single width
// (ClearBufRows in screen.c), which a partly erased row does not.
#let _erase-rows(s, r1, r2) = {
  if r1 > r2 { return s }
  let blank = (_blank(s),) * s.cols
  let k = r2 - r1 + 1
  s.screen = s.screen.slice(0, r1 - 1) + (blank,) * k + s.screen.slice(r2)
  s.wrapped = s.wrapped.slice(0, r1 - 1) + (false,) * k + s.wrapped.slice(r2)
  s.line-attrs = s.line-attrs.slice(0, r1 - 1) + ("single",) * k + s.line-attrs.slice(r2)
  s
}

// Moves the content of a rectangle up by n rows (down when n is negative)
// and blanks the rows that open up. Everything that scrolls goes through
// here: LF at the bottom margin, RI at the top, SU, SD, IL and DL.
#let _scroll-rect(s, top, bottom, left, right, n) = {
  let height = bottom - top + 1
  let k = calc.min(calc.abs(n), height)
  if k == 0 { return s }
  let scr = s.screen
  if left == 1 and right == s.cols {
    // Whole rows: move them, and their wrap flags, without touching the
    // cells.
    let blank = ((_blank(s),) * s.cols,) * k
    let moved = if n > 0 { scr.slice(top - 1 + k, bottom) + blank } else { blank + scr.slice(top - 1, bottom - k) }
    s.screen = scr.slice(0, top - 1) + moved + scr.slice(bottom)
    let w = s.wrapped
    let flags = if n > 0 { w.slice(top - 1 + k, bottom) + (false,) * k } else { (false,) * k + w.slice(top - 1, bottom - k) }
    s.wrapped = w.slice(0, top - 1) + flags + w.slice(bottom)
    let la = s.line-attrs
    let attrs = if n > 0 { la.slice(top - 1 + k, bottom) + ("single",) * k } else { ("single",) * k + la.slice(top - 1, bottom - k) }
    s.line-attrs = la.slice(0, top - 1) + attrs + la.slice(bottom)
  } else {
    let blank = (_blank(s),) * (right - left + 1)
    let out = scr
    for r in range(top, bottom + 1) {
      let src = if n > 0 { r + k } else { r - k }
      let part = if src >= top and src <= bottom { scr.at(src - 1).slice(left - 1, right) } else { blank }
      let line = scr.at(r - 1)
      out.at(r - 1) = line.slice(0, left - 1) + part + line.slice(right)
    }
    s.screen = out
    // A wide character that straddled a margin has lost a half.
    for r in range(top, bottom + 1) { s = _heal(s, r) }
  }
  s
}

// Shifts the columns from `at` to the right margin by n cells, on every
// line between the top and bottom margins: to the left when n is positive
// (the cells at `at` are lost and blanks enter at the right margin), to the
// right when negative. This is SL, SR, DECIC, DECDC, DECBI and DECFI.
// xterm: nothing happens unless the cursor is inside the margins.
#let _scroll-columns(s, at, n) = {
  let m = s.margins
  let c = s.cursor
  if c.row < m.top or c.row > m.bottom or c.col < m.left or c.col > m.right { return s }
  let k = calc.min(calc.abs(n), m.right - at + 1)
  if k == 0 { return s }
  let blank = (_blank(s),) * k
  for r in range(m.top, m.bottom + 1) {
    let line = s.screen.at(r - 1)
    let part = line.slice(at - 1, m.right)
    part = if n > 0 { part.slice(k) + blank } else { blank + part.slice(0, part.len() - k) }
    s.screen.at(r - 1) = line.slice(0, at - 1) + part + line.slice(m.right)
    s = _heal(s, r)
  }
  s
}

// A rectangle given as top, left, bottom, right starting at parameter i,
// for the rectangular area functions. Omitted values are the edges of the
// screen; in origin mode the numbers count from the margins and the
// rectangle cannot leave them. Returns none when it is empty or begins
// outside the screen (xterm then does nothing).
#let _rect(s, ps, i) = {
  let m = if s.modes.decom { s.margins } else { (top: 1, bottom: s.rows, left: 1, right: s.cols) }
  let v(k, default) = {
    let x = ps.at(i + k, default: (none,)).first()
    if x == none or x == 0 { default } else { x }
  }
  let top = v(0, 1) + m.top - 1
  let left = v(1, 1) + m.left - 1
  let bottom = calc.min(v(2, m.bottom - m.top + 1) + m.top - 1, m.bottom)
  let right = calc.min(v(3, m.right - m.left + 1) + m.left - 1, m.right)
  if top > bottom or left > right { return none }
  (top: top, left: left, bottom: bottom, right: right)
}

// Applies f to the cells of a rectangle; f takes a cell with its pen in
// full and returns a cell. With stream: true the area is the run of text
// from the top left to the bottom right corner in reading order (DECSACE).
#let _map-rect(s, r, f, stream: false) = {
  for row in range(r.top, r.bottom + 1) {
    let c1 = if stream and row > r.top { 1 } else { r.left }
    let c2 = if stream and row < r.bottom { s.cols } else { r.right }
    let line = s.screen.at(row - 1)
    for c in range(c1, c2 + 1) {
      let cell = line.at(c - 1)
      if cell.pen == none { cell.pen = _default-pen }
      cell = f(cell)
      if cell.pen == _default-pen { cell.pen = none }
      line.at(c - 1) = cell
    }
    s.screen.at(row - 1) = line
    s = _heal(s, row)
  }
  s
}

// Erases the cells of a row range that are not protected (DECSEL, DECSED).
// xterm: selective erase leaves the rendition of the cell alone.
#let _selective-erase(s, row, c1, c2) = {
  if c1 > c2 { return s }
  _map-rect(s, (top: row, bottom: row, left: c1, right: c2), cell => {
    if cell.pen.protect or cell.ch == _spacer { cell } else { cell + (ch: if cell.ch == none { none } else { " " }) }
  })
}

// True when the cursor is inside the scrolling region.
#let _in-region(s) = {
  let m = s.margins
  let c = s.cursor
  c.row >= m.top and c.row <= m.bottom and c.col >= m.left and c.col <= m.right
}

// Inserts n blank cells at the cursor (ICH and insert mode). Cells pushed
// past the right margin are lost. xterm: outside the left and right margins
// nothing happens, not even to the pending wrap.
#let _insert-blanks(s, n) = {
  let m = s.margins
  let c = s.cursor.col
  if c < m.left or c > m.right { return s }
  s.cursor.pending = false
  let k = calc.min(n, m.right - c + 1)
  let r = s.cursor.row
  // xterm (InsertChar): a wide character split at the cursor, and one
  // whose second half would be pushed past the right margin, are cleared
  // before the shift.
  let line = s.screen.at(r - 1)
  if c > 1 and line.at(c - 1).ch == _spacer { s = _clear-cut(s, r, c - 1, c) }
  let p = m.right - k + 1
  if p > c and line.at(p - 1).ch == _spacer { s = _clear-cut(s, r, p - 1, p) }
  let line = s.screen.at(r - 1)
  s.screen.at(r - 1) = (
    line.slice(0, c - 1) + (_blank(s),) * k + line.slice(c - 1, m.right - k) + line.slice(m.right)
  )
  _heal(s, r)
}

// Deletes n cells at the cursor (DCH); blanks enter at the right margin.
#let _delete-chars(s, n) = {
  let m = s.margins
  let c = s.cursor.col
  if c < m.left or c > m.right { return s }
  s.cursor.pending = false
  let k = calc.min(n, m.right - c + 1)
  let r = s.cursor.row
  // xterm (DeleteChar): the wide characters cut at either end of the
  // deleted cells are cleared first.
  s = _clear-damaged(s, r, c, k)
  let line = s.screen.at(r - 1)
  s.screen.at(r - 1) = (
    line.slice(0, c - 1) + line.slice(c - 1 + k, m.right) + (_blank(s),) * k + line.slice(m.right)
  )
  _heal(s, r)
}

// ---------------------------------------------------------------------------
// Cursor primitives

// Absolute move, clamped to the screen. Every explicit cursor movement
// clears the pending wrap.
#let _goto(s, row, col) = {
  s.cursor.row = calc.clamp(row, 1, s.rows)
  s.cursor.col = calc.clamp(col, 1, s.cols)
  s.cursor.pending = false
  s
}

// Addressed move (CUP, HVP, CHA, VPA, …). In origin mode the address is
// relative to the margins and the cursor cannot leave them.
#let _address(s, row, col) = {
  if s.modes.decom {
    let m = s.margins
    if row != none { row = calc.clamp(row + m.top - 1, m.top, m.bottom) }
    if col != none { col = calc.clamp(col + m.left - 1, m.left, m.right) }
  }
  _goto(
    s,
    if row == none { s.cursor.row } else { row },
    if col == none { s.cursor.col } else { col },
  )
}

#let _home(s) = _address(s, 1, 1)

// Relative moves. They stop at a margin when they start inside it and at
// the edge of the screen otherwise.
#let _up(s, n) = {
  let r = s.cursor.row
  let stop = if r >= s.margins.top { s.margins.top } else { 1 }
  _goto(s, calc.max(stop, r - n), s.cursor.col)
}
#let _down(s, n) = {
  let r = s.cursor.row
  let stop = if r <= s.margins.bottom { s.margins.bottom } else { s.rows }
  _goto(s, calc.min(stop, r + n), s.cursor.col)
}
#let _forward(s, n) = {
  let c = s.cursor.col
  let stop = if c <= s.margins.right { s.margins.right } else { s.cols }
  _goto(s, s.cursor.row, calc.min(stop, c + n))
}
#let _back(s, n) = {
  let c = s.cursor.col
  let stop = if c >= s.margins.left { s.margins.left } else { 1 }
  _goto(s, s.cursor.row, calc.max(stop, c - n))
}

// BS. With reverse wraparound (xterm mode 45) and autowrap both set, a
// backspace at the left margin goes to the right margin of the line above,
// if that line was continued by autowrap. xterm: a backspace with a wrap
// pending only cancels the wrap in this mode.
#let _backspace(s) = {
  if not (s.modes.revwrap and s.modes.decawm) { return _back(s, 1) }
  if s.cursor.pending { s.cursor.pending = false; return s }
  let (r, c) = (s.cursor.row, s.cursor.col)
  if c == s.margins.left and r > s.margins.top and s.wrapped.at(r - 2) {
    return _goto(s, r - 1, s.margins.right)
  }
  _back(s, 1)
}

// CR: to the left margin when the cursor is between the margins, otherwise
// to column 1. xterm: this is its default (marginOptions 7), and it differs
// from the VT420, which also returns to the left margin from right of the
// right margin. In origin mode the cursor cannot be outside the margins.
#let _carriage-return(s) = {
  let m = s.margins
  let c = s.cursor.col
  _goto(s, s.cursor.row, if s.modes.decom or (c >= m.left and c <= m.right) { m.left } else { 1 })
}

// IND: down one row; at the bottom margin the region scrolls up instead.
// xterm: when left and right margins are set and the cursor is outside them
// on the bottom margin row, nothing happens.
#let _index(s) = {
  let m = s.margins
  let c = s.cursor
  s.cursor.pending = false
  if c.row == m.bottom {
    if c.col >= m.left and c.col <= m.right { s = _scroll-rect(s, m.top, m.bottom, m.left, m.right, 1) }
  } else if c.row < s.rows {
    s.cursor.row = c.row + 1
  }
  s
}

// RI: up one row; at the top margin the region scrolls down instead.
#let _reverse-index(s) = {
  let m = s.margins
  let c = s.cursor
  s.cursor.pending = false
  if c.row == m.top {
    if c.col >= m.left and c.col <= m.right { s = _scroll-rect(s, m.top, m.bottom, m.left, m.right, -1) }
  } else if c.row > 1 {
    s.cursor.row = c.row - 1
  }
  s
}

// LF, VT and FF: index, plus a carriage return in new-line mode (LNM).
#let _line-feed(s) = {
  s = _index(s)
  if s.modes.lnm { s = _carriage-return(s) }
  s
}

// HT and CHT: forward to the n-th next tab stop, or to the right margin
// (the last column when the cursor is beyond the margin). xterm: tabulation
// never touches the pending wrap. (xterm also moves a cursor that is right
// of the right margin back to the margin; that quirk is not imitated.)
#let _tab-forward(s, n) = {
  let c = s.cursor.col
  let limit = if c <= s.margins.right { s.margins.right } else { s.cols }
  let col = c
  for _ in range(n) {
    let next = s.tabs.find(t => t > col)
    col = if next == none or next > limit { limit } else { next }
    if col == limit { break }
  }
  s.cursor.col = col
  s
}

// CBT: back to the n-th previous tab stop, or to column 1. xterm: the left
// margin stops it only in origin mode, and the pending wrap is kept.
#let _tab-back(s, n) = {
  let limit = if s.modes.decom { s.margins.left } else { 1 }
  let col = s.cursor.col
  for _ in range(n) {
    let prev = s.tabs.rev().find(t => t < col)
    col = if prev == none or prev < limit { limit } else { prev }
    if col == limit { break }
  }
  s.cursor.col = col
  s
}

// ---------------------------------------------------------------------------
// Graphic characters

// Autowrap: marks the line as continued, indexes, and only then moves to
// the left margin, so that a cursor outside the left and right margins on
// the bottom row does not scroll the region (xterm, WrapLine).
#let _wrap(s) = {
  s.wrapped.at(s.cursor.row - 1) = true
  s = _index(s)
  s.cursor.col = s.margins.left
  s
}

// Writes a run of characters at the cursor.
//
// The pending-wrap rule: writing in the last column leaves the cursor on
// that column and sets cursor.pending. The wrap happens only when the next
// graphic character arrives, so a line that exactly fills the screen does
// not produce an empty line after it. xterm: the flag is set whether or not
// autowrap (DECAWM) is on; the mode is consulted when the next character
// arrives, which then either wraps or overwrites the last column.
//
// A wide character takes two cells: the character, then a spacer. If only
// one column is left it wraps early and leaves that column as it was; with
// autowrap off it is dropped (xterm, dotext).
//
// This is the one loop that runs for every character of text, so it calls
// no function that takes the state unless the line wraps, insert mode is on
// or half of a wide character is overwritten.
#let _print-run(s, chars) = {
  let pen = if s.pen == _default-pen { none } else { s.pen }
  let link = s.link
  let m = s.margins
  for ch in chars {
    // Character set: the single shift (SS2, SS3) applies to one character.
    let cs = s.charsets
    let charset = cs.g.at(if cs.ss != none { cs.ss } else { cs.gl })
    if cs.ss != none { s.charsets.ss = none }
    let out = ch
    if charset == "0" { out = _dec-graphics.at(ch, default: ch) }
    else if charset == "A" and ch == "#" { out = "£" }
    let w = if out.len() == 1 { 1 } else { _width(out) }

    if s.cursor.pending {
      s.cursor.pending = false
      if s.modes.decawm { s = _wrap(s) }
    }
    let c = s.cursor.col
    let limit = if c <= m.right { m.right } else { s.cols }
    // xterm: a double-width line holds half as many characters.
    if s.line-attrs.at(s.cursor.row - 1) != "single" { limit = calc.min(limit, calc.max(1, calc.quo(s.cols, 2))) }
    if w == 2 and c + 1 > limit {
      // No room for both halves.
      if not s.modes.decawm or c <= m.left { continue }
      s = _wrap(s)
      c = s.cursor.col
      limit = m.right
      if c + 1 > limit { continue }
    }
    let r = s.cursor.row
    if s.modes.irm { s = _insert-blanks(s, w) }
    // Does this overwrite half of a wide character?
    let cut = s.screen.at(r - 1).at(c - 1).ch == _spacer or (c + w <= s.cols and s.screen.at(r - 1).at(c + w - 1).ch == _spacer)
    if cut { s = _clear-damaged(s, r, c, w) }
    s.screen.at(r - 1).at(c - 1) = (ch: out, pen: pen, link: link)
    if w == 2 { s.screen.at(r - 1).at(c) = (ch: _spacer, pen: pen, link: link) }
    s.written = (r, c)
    if c + w > limit {
      s.cursor.col = limit
      s.cursor.pending = true
    } else {
      s.cursor.col = c + w
    }
  }
  s.last-char = chars.last()
  s
}

// Prints a run of text given as one string. The text is cut into grapheme
// clusters, one per cell. A run that begins with combining characters has
// no base for them in the run itself. xterm (charproc.c, dotext) then adds
// them to the character written last, if nothing has moved the cursor
// since (even if a wrap is pending); otherwise to the character in the
// cell under the cursor; and with no character there it nearly always
// drops them, which is what tmux and kitty do too.
//
// What counts as combining is decided by Unicode's cluster rules: whatever
// joins a preceding letter. xterm goes by width zero, so a spacing mark
// that xterm gives a cell of its own is joined here. A variation selector
// that arrives apart from its base does not change the width of the cell.
#let _print-text(s, text) = {
  let chars = text.clusters()
  let first = chars.first()
  if first.len() > 1 and str.to-unicode(first.codepoints().first()) >= 0x300 and ("a" + first).clusters().len() == 1 {
    let at = s.written
    if at == none {
      let (r, c) = (s.cursor.row, s.cursor.col)
      if c > 1 and s.screen.at(r - 1).at(c - 1).ch == _spacer { c -= 1 }
      if s.screen.at(r - 1).at(c - 1).ch != none { at = (r, c) }
    }
    if at != none {
      let (r, c) = at
      let cell = s.screen.at(r - 1).at(c - 1)
      if cell.ch != none and cell.ch != _spacer { s.screen.at(r - 1).at(c - 1).ch = cell.ch + first }
    }
    chars = chars.slice(1)
    if chars.len() == 0 { return s }
  }
  _print-run(s, chars)
}

// ---------------------------------------------------------------------------
// Saved cursor, buffers, resets

// DECSC saves the position, the rendition, the character sets, origin mode
// and the pending wrap. xterm: the autowrap mode (DECAWM) is not saved. The
// VT510 manual lists a "wrap flag (autowrap or no autowrap)"; xterm reads
// that as the last-column flag (cursor.c, CursorSave2).
#let _save-cursor(s) = {
  s.saved = (
    row: s.cursor.row, col: s.cursor.col, pending: s.cursor.pending,
    pen: s.pen, decom: s.modes.decom, charsets: s.charsets,
  )
  s
}

// DECRC. With nothing saved the cursor goes home with default rendition,
// character sets and origin mode (VT510, DECRC). xterm: if the restored
// origin mode is set, the position is brought inside the current margins.
#let _restore-cursor(s) = {
  let v = s.saved
  if v == none {
    v = (row: 1, col: 1, pending: false, pen: _default-pen, decom: false, charsets: _default-charsets)
  }
  let (row, col) = (calc.min(v.row, s.rows), calc.min(v.col, s.cols))
  if v.decom {
    let m = s.margins
    row = calc.clamp(row, m.top, m.bottom)
    col = calc.clamp(col, m.left, m.right)
  }
  s.cursor.row = row
  s.cursor.col = col
  s.cursor.pending = v.pending
  s.pen = v.pen
  s.modes.decom = v.decom
  s.charsets = v.charsets
  s
}

// Switches between the primary and the alternate buffer. Each buffer has
// its own DECSC slot and line attributes (xterm); the cursor and the pen
// are shared.
#let _switch-buffer(s, alt) = {
  if s.alt == alt { return s }
  let (a, b) = (s.screen, s.other-screen)
  s.screen = b
  s.other-screen = a
  let (a, b) = (s.saved, s.other-saved)
  s.saved = b
  s.other-saved = a
  let (a, b) = (s.wrapped, s.other-wrapped)
  s.wrapped = b
  s.other-wrapped = a
  let (a, b) = (s.line-attrs, s.other-line-attrs)
  s.line-attrs = b
  s.other-line-attrs = a
  let (a, b) = (s.kbd, s.other-kbd)
  s.kbd = b
  s.other-kbd = a
  s.alt = alt
  // xterm reports all three alternate-screen modes from the buffer in use.
  for k in ("47", "1047", "1049") { s.modes.at(k) = alt }
  s
}

#let _reset-margins(s) = {
  s.margins = (top: 1, bottom: s.rows, left: 1, right: s.cols)
  s
}

// Changes the width of both buffers: rows are cut or padded with erased
// cells, and a wide character cut in two at the new edge is erased. The
// tab stops past the old width are the default ones (xterm keeps a stop
// every 8 columns there, unless TBC 3 cleared them all, which this does
// not track).
#let _set-cols(s, cols) = {
  if cols == s.cols { return s }
  let fit(line) = {
    if line.len() < cols { return line + (_empty-cell,) * (cols - line.len()) }
    let line = line.slice(0, cols)
    let g = line.last().ch
    if g != none and g != _spacer and g.len() > 1 and _width(g) == 2 { line.at(cols - 1) = _empty-cell }
    line
  }
  s.screen = s.screen.map(fit)
  s.other-screen = s.other-screen.map(fit)
  s.tabs = s.tabs.filter(t => t <= cols) + _default-tabs(cols, s.tab-width).filter(t => t > s.cols)
  s.cols = cols
  s.cursor.col = calc.min(s.cursor.col, cols)
  s
}

// RIS: back to the power-on state. xterm: the window title and icon name
// survive. The reply buffer and the log are records of the session, so they
// survive too. xterm: mode 40 survives, and a terminal in 132-column mode
// returns to 80 columns.
#let _hard-reset(s) = {
  let cols = if s.modes.deccolm and s.modes.at("40") { 80 } else { s.cols }
  let n = terminal(rows: s.rows, cols: cols, tab-width: s.tab-width)
  n.modes.at("40") = s.modes.at("40")
  n.title = s.title
  n.icon = s.icon
  n.reply = s.reply
  n.bell = s.bell
  n.log = s.log
  n
}

// DECSTR: resets modes and rendition but leaves the screen, the cursor
// position and the tab stops alone (VT510, DECSTR, table 5-9).
// xterm: autowrap returns to its start-up value, which is on; DEC says off.
// xterm: the cursor style returns to its default as well.
#let _soft-reset(s) = {
  s.cursor.visible = true
  s.cursor.style = "block"
  s.cursor.blink = true
  s.modes.dectcem = true
  s.modes.irm = false
  s.modes.decom = false
  s.modes.decawm = true
  s.modes.decckm = false
  s.modes.decnkm = false
  s.modes.declrmm = false
  s = _reset-margins(s)
  s.pen = _default-pen
  s.charsets = _default-charsets
  s.saved = none
  s
}

// ---------------------------------------------------------------------------
// Log and replies

// Records the sequence being dispatched as ignored.
#let _ignored(s, why) = {
  s.log.push((seq: s.seq, why: why))
  s
}

#let _reply(s, text) = {
  s.reply += text
  s
}

// ---------------------------------------------------------------------------
// CSI parameters
//
// "1;4:3;38:2::10:20:30" parses to ((1,), (4, 3), (38, 2, none, 10, 20, 30)):
// one array per parameter, holding its colon-separated subparameters. An
// omitted value is none.
//
// xterm: each digit makes the value ten times larger plus the digit,
// capped at 65535 (charproc.c, CASE_ESC_DIGIT; MAX_I_PARAM), so leading
// zeros count for nothing and 000001 is 1.

#let _parse-params(text) = {
  if text == "" { return () }
  text.split(";").map(p => p.split(":").map(v => {
    if v == "" { return none }
    let v = v.trim("0", at: start)
    if v == "" { 0 } else if v.len() > 5 { 65535 } else { calc.min(int(v), 65535) }
  }))
}

// Numeric parameter i (Pn): omitted or 0 means the default.
#let _pn(ps, i, default: 1) = {
  let v = ps.at(i, default: (none,)).first()
  if v == none or v == 0 { default } else { v }
}

// Selective parameter i (Ps): omitted means the default, 0 is a value.
#let _ps(ps, i, default: 0) = {
  let v = ps.at(i, default: (none,)).first()
  if v == none { default } else { v }
}

// ---------------------------------------------------------------------------
// SGR

// Reads the colour that follows 38, 48 or 58 at parameter i. Returns
// (colour, extra) where extra counts the further parameters consumed and
// colour is false when the specification is not understood.
//
// All the spellings that xterm takes are accepted:
//   38:5:n   38:2::r:g:b   38:2:r:g:b    (ITU T.416, colon subparameters)
//   38;5;n   38;2;r;g;b                  (the common semicolon form)
//   38;5:n   38;2:r:g:b                  (a mixture)
// An omitted value is an error, except the colour-space field of
// 38:2::r:g:b. xterm: in the semicolon form, values missing because the
// sequence ends early count as 0, so 38;5 is colour 0 and 38;2;9 is the
// colour 9,0,0, while an empty parameter (38;5;) is still an error. After
// an unknown kind in the semicolon form, reading resumes with the
// parameter after the kind.
#let _sgr-colour(ps, i) = {
  let ok(v) = v != none and v >= 0 and v <= 255
  // The fields after 38, however they were separated.
  let p = ps.at(i)
  let extra = 0
  let fields = p.slice(1)
  let colons = fields.len() > 0
  if not colons and i + 1 < ps.len() and ps.at(i + 1).len() > 1 {
    fields = ps.at(i + 1)
    extra = 1
    colons = true
  }
  if colons {
    let kind = fields.first()
    if kind == 5 and fields.len() >= 2 {
      let n = fields.at(1)
      return (if ok(n) { n } else { false }, extra)
    }
    if kind == 2 and fields.len() >= 4 {
      let rgb = if fields.len() >= 5 { fields.slice(2, 5) } else { fields.slice(1, 4) }
      return (if rgb.all(ok) { rgb } else { false }, extra)
    }
    return (false, extra)
  }
  let rest = ps.slice(i + 1).map(q => q.first())
  let kind = rest.at(0, default: none)
  if kind == 5 {
    let n = rest.at(1, default: 0)
    return (if ok(n) { n } else { false }, calc.min(rest.len(), 2))
  }
  if kind == 2 {
    let rgb = range(1, 4).map(k => rest.at(k, default: 0))
    return (if rgb.all(ok) { rgb } else { false }, calc.min(rest.len(), 4))
  }
  (false, calc.min(rest.len(), 1))
}

// SGR. Extensions that xterm does not have, taken from kitty, VTE and
// others because they are in common use: the underline styles 4:0 to 4:5,
// overline (53, 55) and the underline colour (58, 59).
#let _sgr(s, ps) = {
  if ps.len() == 0 { ps = ((0,),) }
  let pen = s.pen
  let i = 0
  while i < ps.len() {
    let p = ps.at(i)
    let n = if p.first() == none { 0 } else { p.first() }
    i += 1
    if p.len() > 1 and n not in (4, 38, 48, 58) {
      s = _ignored(s, "SGR " + str(n) + " takes no subparameters")
      continue
    }
    if n == 0 { pen = _default-pen + (protect: pen.protect) }
    else if n == 1 { pen.bold = true }
    else if n == 2 { pen.faint = true }
    else if n == 3 { pen.italic = true }
    else if n == 4 {
      // 4:0 none, 4:1 single, 4:2 double, 4:3 curly, 4:4 dotted, 4:5 dashed.
      let style = if p.len() > 1 and p.at(1) != none { p.at(1) } else { 1 }
      if style <= 5 { pen.underline = style }
      else { s = _ignored(s, "SGR 4:" + str(style) + " is not an underline style") }
    }
    else if n == 5 { pen.blink = 1 }
    else if n == 6 { pen.blink = 2 }
    else if n == 7 { pen.inverse = true }
    else if n == 8 { pen.conceal = true }
    else if n == 9 { pen.strike = true }
    else if n == 21 { pen.underline = 2 } // ECMA-48 and xterm: doubly underlined
    else if n == 22 { pen.bold = false; pen.faint = false }
    // kitty: 221 and 222 turn off bold and faint separately.
    else if n == 221 { pen.bold = false }
    else if n == 222 { pen.faint = false }
    else if n == 23 { pen.italic = false }
    else if n == 24 { pen.underline = 0 }
    else if n == 25 { pen.blink = 0 }
    else if n == 27 { pen.inverse = false }
    else if n == 28 { pen.conceal = false }
    else if n == 29 { pen.strike = false }
    else if n >= 30 and n <= 37 { pen.fg = n - 30 }
    else if n == 39 { pen.fg = none }
    else if n >= 40 and n <= 47 { pen.bg = n - 40 }
    else if n == 49 { pen.bg = none }
    else if n == 53 { pen.overline = true }
    else if n == 55 { pen.overline = false }
    else if n == 59 { pen.ul = none }
    else if n >= 90 and n <= 97 { pen.fg = n - 90 + 8 }
    else if n >= 100 and n <= 107 { pen.bg = n - 100 + 8 }
    else if n in (38, 48, 58) {
      let (colour, extra) = _sgr-colour(ps, i - 1)
      i += extra
      if colour == false { s = _ignored(s, "SGR " + str(n) + ": colour not understood") }
      else if n == 38 { pen.fg = colour }
      else if n == 48 { pen.bg = colour }
      else { pen.ul = colour }
    }
    else { s = _ignored(s, "SGR " + str(n) + " is not implemented") }
  }
  s.pen = pen
  s
}

// ---------------------------------------------------------------------------
// Modes

// ANSI modes (SM, RM).
#let _set-ansi-mode(s, n, on) = {
  if n == none { return s } // an empty parameter selects nothing
  if n == 4 { s.modes.irm = on }
  else if n == 20 { s.modes.lnm = on }
  else { s = _ignored(s, "ANSI mode " + str(n) + " is not implemented") }
  s
}

// DEC private modes (DECSET, DECRST).
#let _set-dec-mode(s, n, on) = {
  if n == none { return s } // an empty parameter selects nothing
  if n == 1 { s.modes.decckm = on }
  else if n == 2 {
    // DECANM. Reset enters VT52 mode; only ESC < leaves it. Leaving
    // resets the character sets, as on the VT100.
    s.modes.decanm = on
    s.charsets = _default-charsets
  }
  else if n == 3 {
    // DECCOLM. xterm honours it only while mode 40 allows 80/132 columns,
    // which is off by default. It then clears the screen, even when the
    // width does not change, unless DECNCSM (mode 95) is set; changes the
    // width; makes every line single width; resets the margins, but not
    // DECLRMM (the VT510 resets DECLRMM too); and homes the cursor.
    // xterm honours DECNCSM only at the VT510 level (its default is the
    // VT420); here it always works, as on the VT510.
    if not s.modes.at("40") { return _ignored(s, "DECCOLM is ignored unless mode 40 is set (xterm)") }
    if not s.modes.at("95") { s = _erase-rows(s, 1, s.rows) }
    s = _set-cols(s, if on { 132 } else { 80 })
    s.modes.deccolm = on
    s.line-attrs = ("single",) * s.rows
    s = _reset-margins(s)
    s = _home(s)
  }
  else if n == 5 { s.modes.decscnm = on } // DECSCNM: drawn by the renderer
  else if n == 45 { s.modes.revwrap = on } // xterm reverse wraparound
  else if n == 6 {
    // DECOM: the cursor homes on every change.
    s.modes.decom = on
    s = _home(s)
  }
  else if n == 7 { s.modes.decawm = on } // xterm: the pending wrap is kept
  else if n == 25 {
    s.modes.dectcem = on
    s.cursor.visible = on
  }
  else if n == 66 { s.modes.decnkm = on }
  else if n == 69 {
    // DECLRMM. Resetting it also resets the left and right margins.
    s.modes.declrmm = on
    if not on {
      s.margins.left = 1
      s.margins.right = s.cols
    }
  }
  else if n == 47 {
    // Alternate buffer, nothing saved or cleared.
    s = _switch-buffer(s, on)
  }
  else if n == 1047 {
    // xterm: leaving the alternate buffer clears it first.
    if not on and s.alt { s = _erase-rows(s, 1, s.rows) }
    s = _switch-buffer(s, on)
  }
  else if n == 1048 {
    s = if on { _save-cursor(s) } else { _restore-cursor(s) }
  }
  else if n == 1049 {
    // xterm: on the way in, save the cursor, switch and clear; on the way
    // out, switch back and restore the cursor. Leaving does not clear the
    // alternate buffer (1047 does).
    if on {
      if not s.alt { s = _save-cursor(s) }
      s = _switch-buffer(s, true)
      s = _erase-rows(s, 1, s.rows)
      s.cursor.pending = false
    } else {
      s = _switch-buffer(s, false)
      s = _restore-cursor(s)
    }
  }
  else if n in (9, 1000, 1001, 1002, 1003) {
    // xterm keeps one tracking mode (send_mouse_pos): setting one replaces
    // the others, and resetting any of them turns tracking off
    // (really_set_mousemode in charproc.c).
    for k in ("9", "1000", "1001", "1002", "1003") { s.modes.at(k) = false }
    if on { s.modes.at(str(n)) = true }
  }
  else if n in (1005, 1006, 1015, 1016) {
    // xterm: the coordinate encodings exclude each other too
    // (extend_coords), but a reset clears only the matching one.
    if on { for k in ("1005", "1006", "1015", "1016") { s.modes.at(k) = false } }
    s.modes.at(str(n)) = on
  }
  else if str(n) in _flag-modes { s.modes.at(str(n)) = on }
  else { s = _ignored(s, "DEC mode " + str(n) + " is not implemented") }
  s
}

// The DECRQM value of a mode: 1 set, 2 reset, 0 not recognised.
#let _dec-mode-value(s, n) = {
  if n == 1048 { return if s.saved == none { 2 } else { 1 } }
  // xterm reports DECCOLM only while mode 40 allows it.
  if n == 3 and not s.modes.at("40") { return 0 }
  let names = ("1": "decckm", "2": "decanm", "3": "deccolm", "5": "decscnm", "45": "revwrap", "6": "decom", "7": "decawm", "25": "dectcem", "66": "decnkm", "69": "declrmm")
  let key = names.at(str(n), default: str(n))
  let v = s.modes.at(key, default: none)
  if v == none { 0 } else if v { 1 } else { 2 }
}
#let _ansi-mode-value(s, n) = {
  if n == 4 { if s.modes.irm { 1 } else { 2 } }
  else if n == 20 { if s.modes.lnm { 1 } else { 2 } }
  else { 0 }
}

// ---------------------------------------------------------------------------
// CSI dispatch
//
// One handler per control function, keyed by private marker, intermediate
// bytes and final byte: "H" is CUP, "?h" is DECSET, " q" is DECSCUSR. A
// handler takes the state and the parsed parameters and returns the state.
// To add a function, write a handler and add it to the table.

#let _csi-handlers = (
  // --- cursor movement
  "A": (s, ps) => _up(s, _pn(ps, 0)), // CUU
  "B": (s, ps) => _down(s, _pn(ps, 0)), // CUD
  "C": (s, ps) => _forward(s, _pn(ps, 0)), // CUF
  "D": (s, ps) => _back(s, _pn(ps, 0)), // CUB
  "E": (s, ps) => _carriage-return(_down(s, _pn(ps, 0))), // CNL
  "F": (s, ps) => _carriage-return(_up(s, _pn(ps, 0))), // CPL
  "G": (s, ps) => _address(s, none, _pn(ps, 0)), // CHA
  "`": (s, ps) => _address(s, none, _pn(ps, 0)), // HPA
  "H": (s, ps) => _address(s, _pn(ps, 0), _pn(ps, 1)), // CUP
  "f": (s, ps) => _address(s, _pn(ps, 0), _pn(ps, 1)), // HVP
  "d": (s, ps) => _address(s, _pn(ps, 0), none), // VPA
  // HPR and VPR are relative forms of HPA and VPA: unlike CUF and CUD they
  // do not stop at the margins, except in origin mode (xterm, VT510).
  "a": (s, ps) => { // HPR
    let limit = if s.modes.decom { s.margins.right } else { s.cols }
    _goto(s, s.cursor.row, calc.min(s.cursor.col + _pn(ps, 0), limit))
  },
  "e": (s, ps) => { // VPR
    let limit = if s.modes.decom { s.margins.bottom } else { s.rows }
    _goto(s, calc.min(s.cursor.row + _pn(ps, 0), limit), s.cursor.col)
  },
  "I": (s, ps) => _tab-forward(s, _pn(ps, 0)), // CHT
  "Z": (s, ps) => _tab-back(s, _pn(ps, 0)), // CBT

  // --- erasing. xterm: every erase and edit function clears the pending
  // wrap.
  "J": (s, ps) => { // ED
    let mode = _ps(ps, 0)
    let (r, c) = (s.cursor.row, s.cursor.col)
    if mode == 0 {
      s = _erase-cells(s, r, c, s.cols)
      s = _erase-rows(s, r + 1, s.rows)
    } else if mode == 1 {
      s = _erase-rows(s, 1, r - 1)
      s = _erase-cells(s, r, 1, c)
    } else if mode == 2 {
      s = _erase-rows(s, 1, s.rows)
    } else if mode == 3 {
      // xterm: erase the scrollback. This terminal keeps none.
      return s
    } else {
      return _ignored(s, "ED " + str(mode) + " is not defined")
    }
    s.cursor.pending = false
    s
  },
  "K": (s, ps) => { // EL
    let mode = _ps(ps, 0)
    let (r, c) = (s.cursor.row, s.cursor.col)
    if mode == 0 { s = _erase-cells(s, r, c, s.cols) }
    else if mode == 1 { s = _erase-cells(s, r, 1, c) }
    else if mode == 2 { s = _erase-cells(s, r, 1, s.cols) }
    else { return _ignored(s, "EL " + str(mode) + " is not defined") }
    s.cursor.pending = false
    s
  },
  "X": (s, ps) => { // ECH: ignores the margins, stops at the end of the line
    let c = s.cursor.col
    s = _erase-cells(s, s.cursor.row, c, calc.min(s.cols, c + _pn(ps, 0) - 1))
    s.cursor.pending = false
    s
  },

  // --- inserting and deleting
  "@": (s, ps) => _insert-blanks(s, _pn(ps, 0)), // ICH
  "P": (s, ps) => _delete-chars(s, _pn(ps, 0)), // DCH
  "L": (s, ps) => { // IL: only inside the scrolling region
    if not _in-region(s) { return s }
    let m = s.margins
    s = _scroll-rect(s, s.cursor.row, m.bottom, m.left, m.right, -_pn(ps, 0))
    _goto(s, s.cursor.row, m.left) // DEC and xterm: to the left margin
  },
  "M": (s, ps) => { // DL
    if not _in-region(s) { return s }
    let m = s.margins
    s = _scroll-rect(s, s.cursor.row, m.bottom, m.left, m.right, _pn(ps, 0))
    _goto(s, s.cursor.row, m.left)
  },

  // --- scrolling
  "S": (s, ps) => { // SU
    let m = s.margins
    _scroll-rect(s, m.top, m.bottom, m.left, m.right, _pn(ps, 0))
  },
  "T": (s, ps) => { // SD
    // xterm: with more than one parameter, or a parameter of 0, this is
    // mouse highlight tracking.
    if ps.len() > 1 or ps.at(0, default: (none,)).first() == 0 {
      return _ignored(s, "highlight mouse tracking is not implemented")
    }
    let m = s.margins
    _scroll-rect(s, m.top, m.bottom, m.left, m.right, -_pn(ps, 0))
  },
  "^": (s, ps) => { // SD as misprinted in ECMA-48 (1991); xterm accepts it
    let m = s.margins
    _scroll-rect(s, m.top, m.bottom, m.left, m.right, -_pn(ps, 0))
  },

  // --- margins
  "r": (s, ps) => { // DECSTBM
    let top = _pn(ps, 0)
    let bottom = calc.min(_pn(ps, 1, default: s.rows), s.rows)
    if top >= bottom { return _ignored(s, "DECSTBM needs top < bottom") }
    s.margins.top = top
    s.margins.bottom = bottom
    _home(s)
  },
  "s": (s, ps) => {
    // xterm: DECSLRM while DECLRMM is set, otherwise SCOSC (save cursor).
    if not s.modes.declrmm {
      if ps.len() > 0 { return _ignored(s, "DECSLRM needs DECLRMM (mode 69)") }
      return _save-cursor(s)
    }
    let left = _pn(ps, 0)
    let right = calc.min(_pn(ps, 1, default: s.cols), s.cols)
    if left >= right { return _ignored(s, "DECSLRM needs left < right") }
    s.margins.left = left
    s.margins.right = right
    _home(s)
  },
  "u": (s, ps) => { // SCORC. xterm: only without parameters.
    if ps.len() > 0 { return _ignored(s, "SCORC takes no parameters") }
    _restore-cursor(s)
  },
  // The kitty keyboard protocol's flags (kitty-kbd, "Progressive
  // enhancement"): a stack per buffer, whose last entry is in force. They
  // change only what the keyboard sends (see input.typ); xterm does not
  // know them. The query, CSI ? u, is not answered, as in xterm.
  ">u": (s, ps) => { s.kbd.push(_ps(ps, 0)); s }, // push
  "<u": (s, ps) => { // pop; popping the last entry resets the flags
    let n = _pn(ps, 0)
    s.kbd = if n >= s.kbd.len() { (0,) } else { s.kbd.slice(0, s.kbd.len() - n) }
    s
  },
  "=u": (s, ps) => { // set: 1 all, 2 set bits, 3 reset bits
    let f = _ps(ps, 0)
    let mode = _ps(ps, 1, default: 1)
    let old = s.kbd.last()
    s.kbd.at(-1) = if mode == 1 { f } else if mode == 2 { old.bit-or(f) } else if mode == 3 { old.bit-and(f.bit-not()) } else { old }
    s
  },

  // --- tab stops
  "g": (s, ps) => { // TBC
    let mode = _ps(ps, 0)
    if mode == 0 { s.tabs = s.tabs.filter(t => t != s.cursor.col) }
    else if mode == 3 { s.tabs = () }
    else { s = _ignored(s, "TBC " + str(mode) + " is not implemented") }
    s
  },

  // --- rendition, modes
  "m": _sgr,
  "h": (s, ps) => { // SM
    for p in ps { s = _set-ansi-mode(s, p.first(), true) }
    s
  },
  "l": (s, ps) => { // RM
    for p in ps { s = _set-ansi-mode(s, p.first(), false) }
    s
  },
  "?h": (s, ps) => { // DECSET
    for p in ps { s = _set-dec-mode(s, p.first(), true) }
    s
  },
  "?l": (s, ps) => { // DECRST
    for p in ps { s = _set-dec-mode(s, p.first(), false) }
    s
  },

  // --- the rest
  "b": (s, ps) => {
    // REP: repeat the graphic character that came immediately before.
    // xterm: any control function in between makes REP do nothing.
    if s.last-char == none { return s }
    // More than a screenful only goes round again: keep what is left over
    // after whole lines. That holds only when a line takes s.cols of the
    // character: one cell wide, with no left and right margins narrower
    // than the screen. Otherwise every repetition is printed, as xterm
    // does.
    let n = _pn(ps, 0)
    let full = s.rows * s.cols
    let whole-lines = _width(s.last-char) == 1 and (not s.modes.declrmm or (s.margins.left == 1 and s.margins.right == s.cols))
    if whole-lines and n > full { n = full + calc.rem(n - full, s.cols) }
    _print-run(s, (s.last-char,) * n)
  },
  "!p": (s, ps) => _soft-reset(s), // DECSTR
  " q": (s, ps) => { // DECSCUSR
    let n = _ps(ps, 0)
    if n > 6 { return _ignored(s, "DECSCUSR " + str(n) + " is not defined") }
    s.cursor.style = ("block", "block", "block", "underline", "underline", "bar", "bar").at(n)
    s.cursor.blink = n in (0, 1, 3, 5)
    s
  },
  "n": (s, ps) => { // DSR
    let n = _ps(ps, 0)
    if n == 5 { return _reply(s, "\u{1b}[0n") }
    if n == 6 {
      // CPR. In origin mode the report is relative to the margins.
      let (r, c) = (s.cursor.row, s.cursor.col)
      if s.modes.decom {
        r -= s.margins.top - 1
        c -= s.margins.left - 1
      }
      return _reply(s, "\u{1b}[" + str(r) + ";" + str(c) + "R")
    }
    _ignored(s, "DSR " + str(n) + " is not implemented")
  },
  "?$p": (s, ps) => { // DECRQM for DEC modes, answered with DECRPM
    let n = _ps(ps, 0)
    _reply(s, "\u{1b}[?" + str(n) + ";" + str(_dec-mode-value(s, n)) + "$y")
  },
  // --- columns (VT420, xterm)
  " @": (s, ps) => _scroll-columns(s, s.margins.left, _pn(ps, 0)), // SL
  " A": (s, ps) => _scroll-columns(s, s.margins.left, -_pn(ps, 0)), // SR
  "'}": (s, ps) => _scroll-columns(s, s.cursor.col, -_pn(ps, 0)), // DECIC
  "'~": (s, ps) => _scroll-columns(s, s.cursor.col, _pn(ps, 0)), // DECDC

  // --- tab stops again
  "W": (s, ps) => { // CTC (ECMA-48; xterm ignores it)
    let mode = _ps(ps, 0)
    let c = s.cursor.col
    if mode == 0 { if c not in s.tabs { s.tabs = (s.tabs + (c,)).sorted() } }
    else if mode == 2 { s.tabs = s.tabs.filter(t => t != c) }
    else if mode == 5 { s.tabs = () }
    else { s = _ignored(s, "CTC " + str(mode) + " is not implemented") }
    s
  },
  "?W": (s, ps) => { // DECST8C
    if _ps(ps, 0) != 5 { return _ignored(s, "only CSI ? 5 W is defined") }
    s.tabs = _default-tabs(s.cols, 8)
    s
  },

  // --- protection and selective erase (VT220)
  "\"q": (s, ps) => { // DECSCA
    let mode = _ps(ps, 0)
    if mode not in (0, 1, 2) { return _ignored(s, "DECSCA " + str(mode) + " is not defined") }
    s.pen.protect = mode == 1
    s
  },
  "?K": (s, ps) => { // DECSEL
    let mode = _ps(ps, 0)
    let (r, c) = (s.cursor.row, s.cursor.col)
    if mode == 0 { _selective-erase(s, r, c, s.cols) }
    else if mode == 1 { _selective-erase(s, r, 1, c) }
    else if mode == 2 { _selective-erase(s, r, 1, s.cols) }
    else { _ignored(s, "DECSEL " + str(mode) + " is not defined") }
  },
  "?J": (s, ps) => { // DECSED
    let mode = _ps(ps, 0)
    let (r, c) = (s.cursor.row, s.cursor.col)
    if mode not in (0, 1, 2) { return _ignored(s, "DECSED " + str(mode) + " is not defined") }
    if mode == 0 { s = _selective-erase(s, r, c, s.cols) }
    if mode == 1 { s = _selective-erase(s, r, 1, c) }
    let rows = if mode == 0 { range(r + 1, s.rows + 1) } else if mode == 1 { range(1, r) } else { range(1, s.rows + 1) }
    for row in rows { s = _selective-erase(s, row, 1, s.cols) }
    s
  },

  // --- rectangular areas (VT420). xterm: the functions do nothing when
  // the rectangle is empty; none of them moves the cursor.
  "$x": (s, ps) => { // DECFRA: fill with a character in the current rendition
    let code = _ps(ps, 0)
    let r = _rect(s, ps, 1)
    if r == none or not ((code >= 32 and code <= 126) or (code >= 160 and code <= 255)) {
      return _ignored(s, "DECFRA: no such character or rectangle")
    }
    let ch = str.from-unicode(code)
    // The character goes through the character set in use, as typed text.
    let cs = s.charsets
    if cs.g.at(cs.gl) == "0" { ch = _dec-graphics.at(ch, default: ch) }
    let pen = s.pen
    let link = s.link
    _map-rect(s, r, cell => (ch: ch, pen: pen, link: link))
  },
  "$z": (s, ps) => { // DECERA: spaces, with no rendition
    let r = _rect(s, ps, 0)
    if r == none { return _ignored(s, "DECERA: empty rectangle") }
    let blank = _blank(s) + (ch: " ")
    _map-rect(s, r, cell => blank)
  },
  "${": (s, ps) => { // DECSERA: spaces where not protected; rendition stays
    let r = _rect(s, ps, 0)
    if r == none { return _ignored(s, "DECSERA: empty rectangle") }
    _map-rect(s, r, cell => if cell.pen.protect or cell.ch == _spacer { cell } else { cell + (ch: " ") })
  },
  "$v": (s, ps) => { // DECCRA: copy; the page numbers are ignored
    let r = _rect(s, ps, 0)
    if r == none { return _ignored(s, "DECCRA: empty rectangle") }
    // xterm: in origin mode the destination counts from the margins and
    // is clipped to them, as the source is (ScrnCopyRectangle). A
    // destination beyond the last row or column (or the bottom or right
    // margin) is pulled back to it rather than copying nothing.
    let m = if s.modes.decom { s.margins } else { (top: 1, bottom: s.rows, left: 1, right: s.cols) }
    let top = _pn(ps, 5) + m.top - 1
    // xterm: in origin mode an omitted destination row counts the top
    // margin twice: with margins 2-4 the copy lands on row 3, not 2
    // (recorded with XTerm(407), deccra-origin-default-row). Only the
    // omitted row was recorded; an explicit 1 is taken as written.
    if s.modes.decom and ps.at(5, default: (none,)).first() == none { top += m.top - 1 }
    let top = calc.min(top, m.bottom)
    let left = calc.min(_pn(ps, 6) + m.left - 1, m.right)
    let src = s.screen
    for dr in range(r.bottom - r.top + 1) {
      let row = top + dr
      if row > m.bottom { break }
      let n = calc.min(r.right - r.left + 1, m.right - left + 1)
      if n <= 0 { break }
      let line = s.screen.at(row - 1)
      s.screen.at(row - 1) = line.slice(0, left - 1) + src.at(r.top + dr - 1).slice(r.left - 1, r.left - 1 + n) + line.slice(left - 1 + n)
      s = _heal(s, row)
    }
    s
  },
  "*x": (s, ps) => { // DECSACE
    let mode = _ps(ps, 0)
    if mode not in (0, 1, 2) { return _ignored(s, "DECSACE " + str(mode) + " is not defined") }
    s.modes.rect-extent = mode == 2
    s
  },
  "$r": (s, ps) => { // DECCARA: set or clear bold, underline, blink, inverse
    let r = _rect(s, ps, 0)
    if r == none { return _ignored(s, "DECCARA: empty rectangle") }
    let codes = ps.slice(calc.min(4, ps.len())).map(p => if p.first() == none { 0 } else { p.first() })
    if codes.len() == 0 { codes = (0,) }
    _map-rect(s, r, stream: not s.modes.rect-extent, cell => {
      let p = cell.pen
      for n in codes {
        if n == 0 { p.bold = false; p.underline = 0; p.blink = 0; p.inverse = false }
        else if n == 1 { p.bold = true } else if n == 22 { p.bold = false }
        else if n == 4 { p.underline = 1 } else if n == 24 { p.underline = 0 }
        else if n == 5 { p.blink = 1 } else if n == 25 { p.blink = 0 }
        else if n == 7 { p.inverse = true } else if n == 27 { p.inverse = false }
      }
      cell + (pen: p)
    })
  },
  "$t": (s, ps) => { // DECRARA: toggle bold, underline, blink, inverse
    let r = _rect(s, ps, 0)
    if r == none { return _ignored(s, "DECRARA: empty rectangle") }
    let codes = ps.slice(calc.min(4, ps.len())).map(p => if p.first() == none { 0 } else { p.first() })
    if codes.len() == 0 { codes = (0,) }
    if 0 in codes { codes = (1, 4, 5, 7) }
    _map-rect(s, r, stream: not s.modes.rect-extent, cell => {
      let p = cell.pen
      for n in codes {
        if n == 1 { p.bold = not p.bold }
        else if n == 4 { p.underline = if p.underline == 0 { 1 } else { 0 } }
        else if n == 5 { p.blink = if p.blink == 0 { 1 } else { 0 } }
        else if n == 7 { p.inverse = not p.inverse }
      }
      cell + (pen: p)
    })
  },

  // --- xterm: a stack of renditions
  "#{": (s, ps) => { s.sgr-stack.push(s.pen); s }, // XTPUSHSGR (all attributes)
  "#p": (s, ps) => { s.sgr-stack.push(s.pen); s },
  "#}": (s, ps) => { // XTPOPSGR
    if s.sgr-stack.len() > 0 { s.pen = s.sgr-stack.pop() + (protect: s.pen.protect) }
    s
  },
  "#q": (s, ps) => {
    if s.sgr-stack.len() > 0 { s.pen = s.sgr-stack.pop() + (protect: s.pen.protect) }
    s
  },

  "$p": (s, ps) => { // DECRQM for ANSI modes
    let n = _ps(ps, 0)
    _reply(s, "\u{1b}[" + str(n) + ";" + str(_ansi-mode-value(s, n)) + "$y")
  },
)

#let _csi-dispatch(s, private, params, inter, final) = {
  // The sequence as tokens, in case it ends up in the log.
  let seq = ("CSI",)
  if private != "" { seq.push(private) }
  seq += params.matches(regex("[0-9]+|[;:]")).map(m => m.text)
  seq += inter.clusters().map(i => if i == " " { "SP" } else { i })
  seq.push(final)
  s.seq = seq
  let handler = _csi-handlers.at(private + inter + final, default: none)
  if handler == none { return _ignored(s, "unknown control sequence") }
  handler(s, _parse-params(params))
}

// ---------------------------------------------------------------------------
// ESC dispatch

// Designates a character set: ESC ( ) * + select G0–G3.
#let _designate(s, slot, final) = {
  if final not in ("B", "0", "A") {
    // Recorded as ASCII so that text stays readable.
    s = _ignored(s, "character set " + final + " is not implemented; using ASCII")
    final = "B"
  }
  s.charsets.g.at(slot) = final
  s
}

#let _esc-handlers = (
  "7": _save-cursor, // DECSC
  "8": _restore-cursor, // DECRC
  "D": _index, // IND
  // NEL. xterm: index first, then return, so that from outside the left and
  // right margins the region does not scroll.
  "E": s => _carriage-return(_index(s)),
  "M": _reverse-index, // RI
  "H": s => { // HTS
    let c = s.cursor.col
    if c not in s.tabs { s.tabs = (s.tabs + (c,)).sorted() }
    s
  },
  "c": _hard-reset, // RIS
  "=": s => { s.modes.decnkm = true; s }, // DECKPAM
  ">": s => { s.modes.decnkm = false; s }, // DECKPNM
  "N": s => { s.charsets.ss = 2; s }, // SS2
  "O": s => { s.charsets.ss = 3; s }, // SS3
  "n": s => { s.charsets.gl = 2; s }, // LS2
  "o": s => { s.charsets.gl = 3; s }, // LS3
  "\\": s => s, // ST with no string open
  // DECBI and DECFI (VT420): a cursor movement that, at the margin, shifts
  // the columns between the margins instead.
  "6": s => {
    let m = s.margins
    if s.cursor.col == m.left { _scroll-columns(s, m.left, -1) } else { _back(s, 1) }
  },
  "9": s => {
    let m = s.margins
    if s.cursor.col == m.right { _scroll-columns(s, m.left, 1) } else { _forward(s, 1) }
  },
  // Line attributes: only recorded here; the renderer draws them. xterm:
  // a double-width line holds half as many characters (see _print-run).
  "#3": s => { s.line-attrs.at(s.cursor.row - 1) = "double-top"; s }, // DECDHL
  "#4": s => { s.line-attrs.at(s.cursor.row - 1) = "double-bottom"; s },
  "#5": s => { s.line-attrs.at(s.cursor.row - 1) = "single"; s }, // DECSWL
  "#6": s => { s.line-attrs.at(s.cursor.row - 1) = "double"; s }, // DECDWL
  "#8": s => {
    // DECALN. xterm and VT510: also resets the margins and homes. xterm:
    // origin mode and the rendition are reset as well.
    s.screen = (((ch: "E", pen: none, link: none),) * s.cols,) * s.rows
    s.wrapped = (false,) * s.rows
    s.line-attrs = ("single",) * s.rows
    s = _reset-margins(s)
    s.modes.decom = false
    s.pen = _default-pen
    _goto(s, 1, 1)
  },
)

// VT52 mode (DECANM reset): the two-character sequences of the VT52, as a
// VT100 takes them. The cursor movements stop at the margins and never
// scroll, except Reverse Line Feed. ESC Y is followed by two characters,
// line and column, each the number plus 31 counting from 1; feed reads
// them (see _vt52-address). Not modelled: ESC Z (identify), the keypad's
// VT52 codes and the copier sequences. The parser is the ANSI one, so
// ESC [ still begins a control sequence, which a VT52 would not know.
#let _vt52-handlers = (
  "A": s => _up(s, 1),
  "B": s => _down(s, 1),
  "C": s => _forward(s, 1),
  "D": s => _back(s, 1),
  "H": s => _goto(s, 1, 1),
  "I": _reverse-index,
  "J": s => {
    s = _erase-cells(s, s.cursor.row, s.cursor.col, s.cols)
    s = _erase-rows(s, s.cursor.row + 1, s.rows)
    s.cursor.pending = false
    s
  },
  "K": s => {
    s = _erase-cells(s, s.cursor.row, s.cursor.col, s.cols)
    s.cursor.pending = false
    s
  },
  "Y": s => { s.dca = (); s },
  "F": s => { s.charsets.g.at(0) = "0"; s }, // graphics mode
  "G": s => { s.charsets.g.at(0) = "B"; s },
  "=": s => { s.modes.decnkm = true; s },
  ">": s => { s.modes.decnkm = false; s },
  "<": s => { s.modes.decanm = true; s.charsets = _default-charsets; s },
)

// The end of ESC Y: line and column as character codes. A line that is
// out of range leaves the cursor on its line; a column that is out of
// range goes to the last column (DECscope manual; the VT100 does the same).
#let _vt52-address(s, codes) = {
  let (row, col) = codes.map(c => c - 31)
  if row > s.rows { row = s.cursor.row }
  _goto(s, row, calc.min(col, s.cols))
}

#let _esc-dispatch(s, inter, final) = {
  s.seq = ("ESC",) + inter.clusters().map(i => if i == " " { "SP" } else { i }) + (final,)
  if not s.modes.decanm {
    let handler = _vt52-handlers.at(inter + final, default: none)
    if handler == none { return _ignored(s, "unknown VT52 escape sequence") }
    return handler(s)
  }
  let slot = ("(", ")", "*", "+").position(c => c == inter)
  if slot != none { return _designate(s, slot, final) }
  let handler = _esc-handlers.at(inter + final, default: none)
  if handler == none { return _ignored(s, "unknown escape sequence") }
  handler(s)
}

// ---------------------------------------------------------------------------
// Strings: OSC, DCS, SOS, PM, APC

#let _osc-dispatch(s, data) = {
  let cut = data.position(";")
  let (code, rest) = if cut == none { (data, "") } else { (data.slice(0, cut), data.slice(cut + 1)) }
  if code == "0" { s.title = rest; s.icon = rest }
  else if code == "1" { s.icon = rest }
  else if code == "2" { s.title = rest }
  else if code == "8" {
    // OSC 8 ; params ; URI — params are key=value pairs separated by
    // colons; only id is defined. An empty URI ends the hyperlink.
    let cut = rest.position(";")
    if cut == none { return _ignored(s, "OSC 8 needs parameters and a URI") }
    let uri = rest.slice(cut + 1)
    let id = none
    for kv in rest.slice(0, cut).split(":") {
      if kv.starts-with("id=") { id = kv.slice(3) }
    }
    s.link = if uri == "" { none } else { (uri: uri, id: id) }
  }
  else { s = _ignored(s, "OSC " + code + " is not implemented") }
  s
}

// A complete string arrived (ST, or BEL for OSC).
#let _string-dispatch(s, kind, data) = {
  s.seq = (kind,) + if data == "" { () } else { (data,) } + ("ST",)
  if kind == "OSC" { return _osc-dispatch(s, data) }
  _ignored(s, kind + " strings are not interpreted")
}

// ---------------------------------------------------------------------------
// C0 controls

#let _execute(s, c) = {
  if c == 0x08 { _backspace(s) } // BS
  else if c == 0x09 { _tab-forward(s, 1) } // HT
  else if c >= 0x0a and c <= 0x0c { _line-feed(s) } // LF, VT, FF
  else if c == 0x0d { _carriage-return(s) } // CR
  else if c == 0x0e { s.charsets.gl = 1; s } // SO: G1 into GL
  else if c == 0x0f { s.charsets.gl = 0; s } // SI: G0 into GL
  else if c == 0x07 { s.bell += 1; s } // BEL
  else { s } // NUL, ENQ, DC1, DC3 and the rest have no effect here
}

// ---------------------------------------------------------------------------
// Parser
//
// The structure follows the DEC-compatible parser described by Paul
// Williams (vt100.net/emu/dec_ansi_parser), with its many states folded
// into five and the collected bytes kept as strings:
//
//   ground  graphic characters print, C0 controls execute
//   esc     after ESC: intermediates, then a final byte
//   csi     after CSI: private marker, parameters, intermediates, final
//   dcs     the same header for a device control string, then its data
//   str     inside OSC, DCS data, SOS, PM or APC, up to the terminator
//
// C0 controls execute in the middle of an escape or control sequence
// without disturbing it. CAN and SUB abort a sequence, and SUB also prints
// an error character, wherever it arrives. ESC starts a new one.
// Strings end at ST. xterm: BEL also ends an OSC string, and only OSC. An
// ESC inside a string that is not part of ST abandons the string, as do CAN
// and SUB.
//
// The parser is a function of its own small state and one character. It
// never sees the terminal: it returns the new parser state and a list of
// actions for feed to carry out:
//
//   ("print", ch)                         a graphic character
//   ("execute", code)                     a C0 control
//   ("esc", intermediates, final)         an escape sequence
//   ("csi", private, params, inter, final)  a control sequence
//   ("string", kind, data)                a complete OSC, DCS, SOS, PM or APC
//   ("ignore", tokens, why)               input to be logged as ignored
#let _parse(p, ch, c) = {
  // The 8-bit C1 controls, as code points U+0080–U+009F, are ESC Fe.
  if c >= 0x80 and c < 0xa0 {
    let (p, first) = _parse(p, "\u{1b}", 0x1b)
    let (p, second) = _parse(p, str.from-unicode(c - 0x40), c - 0x40)
    return (p, first + second)
  }

  if p.state == "ground" {
    if c == 0x1b { p.state = "esc"; return (p, ()) }
    if c == 0x7f { return (p, ()) } // DEL is ignored
    if c == 0x1a { return (p, (("print", _error-char),)) } // SUB
    if c < 0x20 { return (p, (("execute", c),)) }
    return (p, (("print", ch),))
  }

  if p.state == "str" {
    if p.esc {
      if ch == "\\" { return (_parser-ground, (("string", p.kind, p.data),)) }
      // ESC that does not begin ST: the string is abandoned and the ESC
      // starts a sequence of its own.
      let (q, actions) = _parse(_parser-ground + (state: "esc"), ch, c)
      return (q, (("ignore", (p.kind, p.data), "string abandoned: ESC without ST"),) + actions)
    }
    if c == 0x1b { p.esc = true; return (p, ()) }
    if c == 0x18 or c == 0x1a {
      let actions = (("ignore", (p.kind, p.data), "string cancelled"),)
      if c == 0x1a { actions.push(("print", _error-char)) }
      return (_parser-ground, actions)
    }
    if c == 0x07 {
      // xterm: BEL ends an OSC string; in any other string it rings.
      if p.kind == "OSC" { return (_parser-ground, (("string", p.kind, p.data),)) }
      return (p, (("execute", c),))
    }
    if c < 0x20 and p.kind == "OSC" { return (p, ()) } // other C0 in OSC: ignored
    if c != 0x7f { p.data += ch }
    return (p, ())
  }

  // Inside an escape sequence, a control sequence or a DCS header.
  if c == 0x1b { return (_parser-ground + (state: "esc"), ()) }
  if c == 0x18 { return (_parser-ground, ()) }
  if c == 0x1a { return (_parser-ground, (("print", _error-char),)) }
  if c < 0x20 { return (p, (("execute", c),)) }
  if c == 0x7f { return (p, ()) }
  // xterm: a character outside ASCII ends the sequence and is dropped.
  if c > 0x7e { return (_parser-ground, ()) }

  if p.state == "esc" {
    if c < 0x30 { p.inter += ch; return (p, ()) }
    if p.inter == "" {
      if ch == "[" { p.state = "csi"; return (p, ()) }
      if ch == "P" { p.state = "dcs"; return (p, ()) }
      let kind = ("]": "OSC", "X": "SOS", "^": "PM", "_": "APC").at(ch, default: none)
      if kind != none {
        p.state = "str"
        p.kind = kind
        return (p, ())
      }
    }
    return (_parser-ground, (("esc", p.inter, ch),))
  }

  // csi or dcs
  if c >= 0x30 and c <= 0x3f {
    if p.inter != "" { p.bad = true } // parameter after intermediate
    else if c >= 0x3c {
      // < = > ? are private markers, valid only as the first byte.
      if p.params == "" and p.private == "" { p.private = ch } else { p.bad = true }
    }
    else { p.params += ch }
    return (p, ())
  }
  if c < 0x30 { p.inter += ch; return (p, ()) }
  if p.state == "dcs" {
    // The final byte ends the header; the data runs to ST.
    p.state = "str"
    p.kind = "DCS"
    p.data = p.private + p.params + p.inter + ch
    return (p, ())
  }
  if p.bad {
    let seq = ("CSI", p.private + p.params + p.inter, ch).filter(t => t != "")
    return (_parser-ground, (("ignore", seq, "malformed control sequence"),))
  }
  (_parser-ground, (("csi", p.private, p.params, p.inter, ch),))
}

// Carries out one parser action on the terminal.
#let _apply(s, action) = {
  let kind = action.first()
  if kind == "execute" { _execute(s, action.at(1)) }
  else if kind == "csi" { _csi-dispatch(s, ..action.slice(1)) }
  else if kind == "esc" { _esc-dispatch(s, ..action.slice(1)) }
  else if kind == "string" { _string-dispatch(s, ..action.slice(1)) }
  else if kind == "print" { _print-run(s, (action.at(1),)) }
  else {
    s.seq = action.at(1)
    _ignored(s, action.at(2))
  }
}

/// Sends input to the terminal and returns the new state.
#let feed(s, ..inputs) = {
  // The parser state lives in a local variable while the input is read,
  // and text is gathered into runs, so that the state of the terminal is
  // passed to a function once per run of text and once per control
  // function rather than once per character.
  let p = s.parser
  let run = ""
  // The characters of a VT52 cursor address read so far, or none.
  let dca = s.dca
  for ch in _chars(_join-inputs(inputs.pos())) {
    let c = _code(ch)
    if dca != none and c >= 0x20 and p.state == "ground" {
      dca.push(c)
      if dca.len() == 2 {
        s = _vt52-address(s, dca)
        s.written = none
        dca = none
      }
      continue
    }
    if p.state == "ground" and c >= 0x20 and c != 0x7f and (c < 0x80 or c >= 0xa0) {
      run += ch
      continue
    }
    if run != "" {
      s = _print-text(s, run)
      run = ""
    }
    let (q, actions) = _parse(p, ch, c)
    p = q
    for a in actions {
      let col = s.cursor.col
      s = _apply(s, a)
      let kind = a.first()
      if kind == "print" { continue }
      // REP repeats only a character that came immediately before it.
      s.last-char = none
      // A combining mark joins the character written last unless the
      // cursor was moved or the screen edited since. xterm forgets that
      // character in the functions that also cancel a pending wrap; here
      // that is everything but BEL, SO, SI, a line feed that keeps the
      // column, SGR and the string sequences.
      let keeps = (
        kind == "string"
          or (kind == "execute" and (a.at(1) in (0x07, 0x0e, 0x0f) or (a.at(1) in (0x0a, 0x0b, 0x0c) and s.cursor.col == col)))
          or (kind == "csi" and a.at(1) == "" and a.at(3) == "" and a.at(4) == "m")
      )
      if not keeps { s.written = none }
      if s.dca != none { dca = s.dca; s.dca = none }
    }
  }
  if run != "" { s = _print-text(s, run) }
  s.dca = dca
  s.parser = p
  s.seq = ()
  s
}

/// The states after each of several inputs.
#let steps(s, inputs) = {
  let out = ()
  for i in inputs {
    s = feed(s, i)
    out.push(s)
  }
  out
}

// ===========================================================================
// 2. RENDERER
// ===========================================================================
//
// A screen is drawn on a canvas of absolutely placed pieces rather than as
// a grid of boxes: one piece of text per run of cells with the same style,
// one line per run of underlined cells, and so on. An ordinary screen then
// costs a few dozen pieces, not one per cell.

#let _mono = "DejaVu Sans Mono"
#let _rule-thick = 0.8pt
#let _rule-thin = 0.3pt

// ---------------------------------------------------------------------------
// Sequence tokens

#let _is-control(t) = t in _c0-codes or t in _c1-finals
#let _is-param(t) = t.len() > 2 and t.starts-with("{") and t.ends-with("}")

// The default token renderer: control names in a box, parameters in
// italics, literal characters in the monospace font, also those given as
// literal(text).
#let _default-token(t) = {
  if type(t) == dictionary {
    std.text(font: _mono, size: 0.92em, t.raw)
  } else if _is-control(t) {
    box(
      stroke: 0.5pt + black,
      inset: (x: 1.6pt, y: 0pt),
      outset: (y: 1.8pt),
      radius: 1pt,
      std.text(font: _mono, size: 0.72em, weight: "bold", t),
    )
  } else if _is-param(t) {
    emph(t.slice(1, -1))
  } else {
    std.text(font: _mono, size: 0.92em, t)
  }
}

/// A token array as a row of tokens.
#let show-seq(toks, token: auto) = {
  let draw = if token == auto { _default-token } else { token }
  toks.map(draw).join(h(0.32em))
}

// Tokens to display for any input. A token array is shown as written; raw
// strings are tokenised.
#let _display-tokens(input) = {
  if type(input) == array and input.all(t => "\u{1b}" not in (if type(t) == dictionary { t.raw } else if type(t) == str { t } else { "\u{1b}" })) { input }
  else { tokens(input) }
}

// ---------------------------------------------------------------------------
// Annotations

/// Highlights a cell or a range of cells.
#let mark(rows, cols, style: "outline", badge: none) = (
  rows: rows, cols: cols, style: style, badge: badge,
)

/// A label outside the frame, joined to cells by a leader line.
#let callout(rows, cols, body, side: "right", shift: 0, edge: auto, outline: true, width: auto) = (
  rows: rows, cols: cols, body: body, side: side, shift: shift, edge: edge,
  outline: outline, width: width,
)

/// An arrow from one cell to another.
#let arrow(from, to, bend: 0, label: none) = (from: from, to: to, bend: bend, label: label)

// ---------------------------------------------------------------------------
// Colours

// xterm's default 16 colours; 16–231 are a 6×6×6 cube, 232–255 a grey ramp.
#let _ansi16 = (
  "000000", "cd0000", "00cd00", "cdcd00", "0000ee", "cd00cd", "00cdcd", "e5e5e5",
  "7f7f7f", "ff0000", "00ff00", "ffff00", "5c5cff", "ff00ff", "00ffff", "ffffff",
).map(c => rgb(c))

#let _colour(c, default) = {
  if c == none { default }
  else if type(c) == array { rgb(c.at(0), c.at(1), c.at(2)) }
  else if c < 16 { _ansi16.at(c) }
  else if c < 232 {
    let n = c - 16
    let level(v) = if v == 0 { 0 } else { 55 + 40 * v }
    rgb(level(calc.quo(n, 36)), level(calc.rem(calc.quo(n, 6), 6)), level(calc.rem(n, 6)))
  }
  else { let v = 8 + 10 * (c - 232); rgb(v, v, v) }
}

// ---------------------------------------------------------------------------
// Geometry helpers

// A number, a (from, to) pair or auto as a (from, to) pair within 1..n.
// A row or column that does not exist is an authoring mistake.
#let _span(v, n, what) = {
  if v == auto { return (1, n) }
  let (a, b) = if type(v) == array { (v.at(0), v.at(1)) } else { (v, v) }
  assert(a >= 1 and a <= b and b <= n, message: "vt: " + what + " " + repr(v) + " is not within 1 to " + str(n))
  (a, b)
}

// A list of numbers and (from, to) pairs as a flat list of numbers.
#let _expand(list) = {
  if type(list) != array { list = (list,) }
  list.map(v => if type(v) == array { range(v.at(0), v.at(1) + 1) } else { (v,) }).flatten()
}

// Lays out n rows or columns of size `unit`, replacing each run of hidden
// ones by one gap. Returns for every index (start, end, visible); a hidden
// index collapses to the middle of its gap.
#let _axis(n, hidden, unit, gap) = {
  let spans = ()
  let gaps = ()
  let pos = 0pt
  let i = 1
  while i <= n {
    if i in hidden {
      let j = i
      while j <= n and j in hidden { j += 1 }
      for _ in range(i, j) { spans.push((pos + gap / 2, pos + gap / 2, false)) }
      gaps.push((pos, pos + gap))
      pos += gap
      i = j
    } else {
      spans.push((pos, pos + unit, true))
      pos += unit
      i += 1
    }
  }
  (spans: spans, gaps: gaps, total: pos)
}

// Maximal runs of consecutive cells c1..c2 of a row for which key(cell) is
// the same and not none: array of (from, to, key).
#let _runs(row, c1, c2, key) = {
  let out = ()
  let start = 0
  let cur = none
  for c in range(c1, c2 + 1) {
    let k = key(row.at(c - 1))
    if k != cur {
      if cur != none { out.push((start, c - 1, cur)) }
      start = c
      cur = k
    }
  }
  if cur != none { out.push((start, c2, cur)) }
  out
}

// The characters DejaVu Sans Mono 2.37 has, U+0080 to U+2FFF without the
// right-to-left and Lao blocks (from fc-query). Characters in this list can
// be set as part of a run of text. Anything else is placed alone, centred in
// its cell, so that a fallback font cannot push the rest of the line out of
// its columns.
#let _dejavu-ranges = (
  (0xa0, 0x1c3), (0x1cd, 0x1e3), (0x1e6, 0x1f0), (0x1f4, 0x1f6),
  (0x1f8, 0x1f9), (0x1fc, 0x221), (0x224, 0x241), (0x243, 0x245),
  (0x24c, 0x24d), (0x250, 0x2b9), (0x2bb, 0x2c1), (0x2c6, 0x2c9),
  (0x2cc, 0x2d3), (0x2d6, 0x2de), (0x2e0, 0x2e9), (0x2ee, 0x2ee),
  (0x2f3, 0x2f3), (0x300, 0x33f), (0x343, 0x343), (0x358, 0x358),
  (0x361, 0x361), (0x374, 0x377), (0x37a, 0x37f), (0x384, 0x38a),
  (0x38c, 0x38c), (0x38e, 0x3a1), (0x3a3, 0x3ce), (0x3d0, 0x3e1),
  (0x3f0, 0x45f), (0x462, 0x463), (0x472, 0x473), (0x490, 0x49b),
  (0x4a2, 0x4a5), (0x4aa, 0x4b3), (0x4ba, 0x4bb), (0x4c0, 0x4c4),
  (0x4c7, 0x4c8), (0x4cb, 0x4cc), (0x4cf, 0x4f9), (0x510, 0x511),
  (0x51a, 0x51d), (0x531, 0x556), (0x559, 0x55f), (0x561, 0x587),
  (0x589, 0x58a), (0x10d0, 0x10fc), (0x1d02, 0x1d02), (0x1d08, 0x1d09),
  (0x1d14, 0x1d14), (0x1d16, 0x1d17), (0x1d1d, 0x1d1f), (0x1d2c, 0x1d2e),
  (0x1d30, 0x1d3c), (0x1d3e, 0x1d5b), (0x1d62, 0x1d65), (0x1d77, 0x1d78),
  (0x1d7b, 0x1d7b), (0x1d85, 0x1d85), (0x1d9b, 0x1db7), (0x1db9, 0x1dbf),
  (0x1e00, 0x1e13), (0x1e18, 0x1e2d), (0x1e30, 0x1e4d), (0x1e54, 0x1e63),
  (0x1e68, 0x1e79), (0x1e7c, 0x1e99), (0x1e9b, 0x1e9b), (0x1e9f, 0x1ea1),
  (0x1eac, 0x1ead), (0x1eb0, 0x1eb1), (0x1eb6, 0x1eb9), (0x1ebc, 0x1ebd),
  (0x1ec6, 0x1ec7), (0x1eca, 0x1ecd), (0x1ed8, 0x1edd), (0x1ee0, 0x1ee5),
  (0x1ee8, 0x1eeb), (0x1eee, 0x1ef5), (0x1ef8, 0x1ef9), (0x1f00, 0x1f15),
  (0x1f18, 0x1f1d), (0x1f20, 0x1f45), (0x1f48, 0x1f4d), (0x1f50, 0x1f57),
  (0x1f59, 0x1f59), (0x1f5b, 0x1f5b), (0x1f5d, 0x1f5d), (0x1f5f, 0x1f7d),
  (0x1f80, 0x1fb4), (0x1fb6, 0x1fc4), (0x1fc6, 0x1fd3), (0x1fd6, 0x1fdb),
  (0x1fdd, 0x1fef), (0x1ff2, 0x1ff4), (0x1ff6, 0x1ffe), (0x2000, 0x200a),
  (0x2010, 0x2023), (0x2026, 0x2026), (0x202f, 0x2037), (0x2039, 0x203a),
  (0x203c, 0x203f), (0x2045, 0x2049), (0x204b, 0x204b), (0x205f, 0x205f),
  (0x2070, 0x2071), (0x2074, 0x208e), (0x2090, 0x209c), (0x20a0, 0x20b5),
  (0x20b8, 0x20ba), (0x20bd, 0x20bd), (0x2102, 0x2102), (0x2105, 0x2105),
  (0x210d, 0x210f), (0x2115, 0x2117), (0x2119, 0x211a), (0x211d, 0x211d),
  (0x2122, 0x2122), (0x2124, 0x2124), (0x2126, 0x2126), (0x212a, 0x212b),
  (0x212e, 0x212e), (0x2148, 0x2148), (0x2150, 0x2151), (0x2153, 0x215f),
  (0x2189, 0x2189), (0x2190, 0x2213), (0x2215, 0x2215), (0x2217, 0x2220),
  (0x2223, 0x2223), (0x2227, 0x222d), (0x2234, 0x223d), (0x2241, 0x2269),
  (0x226d, 0x228b), (0x228d, 0x22a5), (0x22b2, 0x22b5), (0x22b8, 0x22b8),
  (0x22c2, 0x22c6), (0x22cd, 0x22d1), (0x22da, 0x22e9), (0x22ef, 0x22ef),
  (0x2300, 0x2306), (0x2308, 0x2315), (0x2318, 0x2319), (0x231c, 0x2321),
  (0x2325, 0x2328), (0x232b, 0x232b), (0x2335, 0x237a), (0x237d, 0x237d),
  (0x2380, 0x2383), (0x2388, 0x238b), (0x2395, 0x2395), (0x239b, 0x23ae),
  (0x23ce, 0x23cf), (0x2423, 0x2423), (0x2500, 0x262f), (0x2638, 0x268b),
  (0x2690, 0x269c), (0x26a0, 0x26a1), (0x26b0, 0x26b1), (0x2701, 0x2704),
  (0x2706, 0x2709), (0x270c, 0x2727), (0x2729, 0x274b), (0x274d, 0x274d),
  (0x274f, 0x2752), (0x2756, 0x2756), (0x2758, 0x275e), (0x2761, 0x2775),
  (0x2794, 0x2794), (0x2798, 0x27af), (0x27b1, 0x27be), (0x27c2, 0x27c2),
  (0x27c5, 0x27c6), (0x27dc, 0x27dc), (0x27e0, 0x27e0), (0x27e6, 0x27eb),
  (0x27f5, 0x27f7), (0x2987, 0x2988), (0x2997, 0x2998), (0x29eb, 0x29eb),
  (0x29fa, 0x29fb), (0x2a00, 0x2a00), (0x2a2f, 0x2a2f), (0x2a6a, 0x2a6b),
  (0x2b05, 0x2b0d), (0x2b12, 0x2b1a), (0x2c64, 0x2c64), (0x2c6d, 0x2c70),
  (0x2c75, 0x2c77), (0x2c79, 0x2c7a), (0x2c7c, 0x2c7f), (0x2e18, 0x2e18),
  (0x2e1f, 0x2e1f), (0x2e22, 0x2e25), (0x2e2e, 0x2e2e),
)
// A character the font has but that takes two cells (U+25FE, U+2614, …) is
// placed alone too, across its two cells, so that wide: "box" applies.
#let _in-font(ch, dejavu) = {
  if ch.len() == 1 { return true }
  if not dejavu or ch.codepoints().len() != 1 or _width(ch) != 1 { return false }
  let c = str.to-unicode(ch)
  _dejavu-ranges.any(r => c >= r.at(0) and c <= r.at(1))
}

// Characters that are drawn rather than set, because no font at hand has
// them: the scan lines and control pictures of DEC Special Graphics, and
// the SUB error character. A number is the height of a scan line in the
// cell (0 top, 1 bottom); a pair of letters is a control picture.
#let _drawn-glyphs = (
  "⎺": 0.08, "⎻": 0.29, "⎼": 0.71, "⎽": 0.92,
  "␉": "HT", "␌": "FF", "␍": "CR", "␊": "LF", "␤": "NL", "␋": "VT",
  "␦": "error",
)

// Diagonal hatching and stippling for marks and faint text.
// They are anchored to the canvas, not to the shape they fill, so that the
// pattern runs on unbroken from one marked row to the next.
#let _hatch(step: 2.5pt, stroke: 0.25pt, back: false) = tiling(size: (step, step), relative: "parent", {
  let (a, b) = if back { ((-1pt, -1pt), (step + 1pt, step + 1pt)) } else { ((-1pt, step + 1pt), (step + 1pt, -1pt)) }
  place(line(start: a, end: b, stroke: stroke))
})
// The boxes around concealed and blinking cells, by what they stand for;
// the cells and the legend draw the same ones. The dashes grow with the
// font size `fs`, so that a small cell still has several.
#let _box-strokes(fs) = (
  conceal: (thickness: 0.5pt, dash: "dotted"),
  blink: (thickness: 0.5pt, dash: (fs * 0.32, fs * 0.2)),
  rapid: (thickness: 0.5pt, dash: (fs * 0.13, fs * 0.13)),
)
#let _stipple(step: 2pt) = tiling(size: (step, step), relative: "parent", place(dx: step / 2, dy: step / 2, circle(radius: 0.33pt, fill: black)))

// ---------------------------------------------------------------------------
// The screen

// Whether a cell's underline, strike-through and overline are drawn: not
// for an erased cell, nor for a concealed one. xterm draws those lines in
// the text colour, which concealment and the off phase of blinking make
// the background colour (util.c, updatedXtermGC). The cell's pen is in
// full.
#let _decorated(c) = c.ch != none and not c.pen.conceal

/// Draws the screen of a terminal state.
#let render(
  s,
  size: 8pt,
  width: auto,
  font: _mono,
  line-height: 1.17,
  frame: true,
  inset: 2pt,
  rulers: false,
  show-erased: false,
  show-cursor: auto,
  show-margins: false,
  show-tabs: false,
  show-title: false,
  show-links: false,
  show-wrap: false,
  color: false,
  faint: "hatch",
  conceal: "hide",
  blink: "steady",
  legend: auto,
  legend-for: (),
  wide: "glyph",
  wide-font: auto,
  edges: (0.928, 0.236),
  marks: (),
  callouts: (),
  arrows: (),
  overlays: (),
  hide-rows: (),
  hide-cols: (),
  label-size: auto,
) = context {
  let rows = s.rows
  let cols = s.cols
  let hidden-rows = _expand(hide-rows)
  let hidden-cols = _expand(hide-cols)

  // --- cell size. The advance of the font is measured, so any monospace
  // font works. A column gap is 1.6 cells wide, a row gap 0.7 rows high.
  let advance = measure(std.text(font: font, size: 10pt, "M" * 10)).width / 100pt
  let col-gap = 1.6
  let row-gap = 0.7
  let fs = if width == auto { size.to-absolute() } else {
    let units = _axis(cols, hidden-cols, 1pt, col-gap * 1pt).total / 1pt
    (width.to-absolute() - 2 * inset) / (units * advance)
  }
  let cw = fs * advance
  let ch = fs * line-height
  let xa = _axis(cols, hidden-cols, cw, col-gap * cw)
  let ya = _axis(rows, hidden-rows, ch, row-gap * ch)
  let W = xa.total
  let H = ya.total
  let X(c) = xa.spans.at(c - 1)
  let Y(r) = ya.spans.at(r - 1)
  // Maximal runs of visible columns.
  let segments = _runs(range(1, cols + 1), 1, cols, c => if c in hidden-cols { none } else { true })

  // Text is set with fixed edges, so that every run has its baseline at
  // the same height in its row whatever glyphs it holds. The edges are
  // those of DejaVu Sans Mono's box-drawing characters; with the default
  // line height the lines of adjacent rows join.
  let ascent = edges.at(0) * fs
  let descent = edges.at(1) * fs
  let dejavu = font == _mono
  let other-fonts = if wide-font == auto { font } else { wide-font }
  let pad = (ch - ascent - descent) / 2 // row top to top edge of the text
  let base = pad + ascent // row top to baseline
  let lsize = if label-size == auto { calc.max(fs * 0.9, 6pt) } else { label-size }

  // The rectangle of a range of cells: (x0, y0, x1, y1) or none if hidden.
  let rect-of(rs, cs) = {
    let (r1, r2) = _span(rs, rows, "row")
    let (c1, c2) = _span(cs, cols, "column")
    let (x0, y0, x1, y1) = (X(c1).at(0), Y(r1).at(0), X(c2).at(1), Y(r2).at(1))
    if x1 <= x0 or y1 <= y0 { none } else { (x0, y0, x1, y1) }
  }

  let box-strokes = _box-strokes(fs)

  // --- space around the frame: rulers, title, tab stops, callout labels.
  let ruler-size = fs * 0.62
  let row-ruler = rulers == true or rulers == "rows"
  let col-ruler = rulers == true or rulers == "cols"
  let row-ruler-w = if row-ruler { str(rows).len() * ruler-size * advance + 2.5pt } else { 0pt }
  let col-ruler-h = if col-ruler { ruler-size * 0.75 + 3.5pt } else { 0pt }
  let title-h = if show-title { fs * 1.7 } else { 0pt }
  let tabs-h = if show-tabs { 4.5pt } else { 0pt }
  let wrap-w = if show-wrap { 6.5pt } else { 0pt }
  let gap = 9pt // frame to callout label
  let pl = row-ruler-w
  let pr = wrap-w
  let pt = col-ruler-h + title-h
  let pb = tabs-h

  // Callouts: work out the leader and measure the label.
  let leaders = ()
  for co in callouts {
    let r = rect-of(co.rows, co.cols)
    if r == none { continue }
    let (x0, y0, x1, y1) = r
    let body = {
      set std.text(size: lsize)
      set par(justify: false, leading: 0.45em)
      if co.width == auto { co.body } else { box(width: co.width, co.body) }
    }
    let m = measure(body)
    let pick(a, b, default) = {
      let e = if co.edge == auto { default } else { co.edge }
      if e == "start" { a } else if e == "end" { b } else { (a + b) / 2 }
    }
    let side = co.side
    let l = (side: side, body: body, w: m.width, h: m.height)
    if side == "right" or side == "left" {
      let y = pick(y0, y1, "end")
      let ly = y + co.shift * ch
      let fx = if side == "right" { W + inset + wrap-w } else { -inset - row-ruler-w }
      let lx = if side == "right" { fx + gap } else { fx - gap }
      l.points = ((if side == "right" { x1 } else { x0 }, y), (fx, y), (lx, ly))
      l.at-x = if side == "right" { lx + 2pt } else { lx - 2pt - m.width }
      l.at-y = ly - m.height / 2
      if side == "right" { pr = calc.max(pr, wrap-w + gap + 2pt + m.width) } else { pl = calc.max(pl, row-ruler-w + gap + 2pt + m.width) }
      pt = calc.max(pt, -(ly - m.height / 2) - inset)
      pb = calc.max(pb, ly + m.height / 2 - H - inset)
    } else {
      let x = pick(x0, x1, "start")
      let lx = x + co.shift * cw
      let fy = if side == "top" { -inset - col-ruler-h - title-h } else { H + inset + tabs-h }
      let ly = if side == "top" { fy - gap } else { fy + gap }
      l.points = ((x, if side == "top" { y0 } else { y1 }), (x, fy), (lx, ly))
      l.at-x = lx - m.width / 2
      l.at-y = if side == "top" { ly - 2pt - m.height } else { ly + 2pt }
      if side == "top" { pt = calc.max(pt, col-ruler-h + title-h + gap + 2pt + m.height) } else { pb = calc.max(pb, tabs-h + gap + 2pt + m.height) }
      pl = calc.max(pl, -(lx - m.width / 2) - inset)
      pr = calc.max(pr, lx + m.width / 2 - W - inset)
    }
    leaders.push(l)
  }

  // Overlays, such as the mouse pointer of input.typ: each one draws
  // pieces at places in the cell area; the canvas grows to hold them.
  let geom = (
    cell: (r, c) => {
      let q = rect-of(r, c)
      assert(q != none, message: "platen: an overlay is on a hidden cell")
      q
    },
    cw: cw, ch: ch, fs: fs,
  )
  let pieces = overlays.map(o => (o.draw)(geom)).join(default: ())
  for p in pieces {
    pl = calc.max(pl, -p.x - inset)
    pr = calc.max(pr, p.x + p.w - W - inset)
    pt = calc.max(pt, -p.y - inset)
    pb = calc.max(pb, p.y + p.h - H - inset)
  }

  // The legend: the boxes drawn around concealed and blinking cells, each
  // with what it stands for. It goes outside everything else on its side.
  assert(legend in (auto, none, "right", "left", "top", "bottom"), message: "platen: legend is auto, none, \"right\", \"left\", \"top\" or \"bottom\"")
  let key = none
  if legend != none {
    // Whether a cell that is drawn has a pen for which `test` holds.
    // Of the other states the legend is for, any cell counts.
    let has(x, test) = x.ch != none and x.pen != none and test(x.pen)
    let seen(test) = range(1, rows + 1).any(r => Y(r).at(2) and range(1, cols + 1).any(c => {
      X(c).at(2) and has(s.screen.at(r - 1).at(c - 1), test)
    })) or legend-for.any(o => o.screen.any(row => row.any(x => has(x, test))))
    let entries = ()
    // In the off phase blinking cells are drawn as concealed ones.
    if conceal == "mark" and seen(p => p.conceal or (blink == "off" and p.blink > 0)) { entries.push((box-strokes.conceal, [concealed])) }
    if blink == "mark" and seen(p => p.blink == 1) { entries.push((box-strokes.blink, [blinks])) }
    if blink == "mark" and seen(p => p.blink == 2) { entries.push((box-strokes.rapid, [blinks rapidly])) }
    if entries.len() > 0 {
      let side = if legend == auto { "right" } else { legend }
      let upright = side in ("right", "left")
      let entry((stroke, label)) = (
        rect(width: cw * 3, height: ch, stroke: stroke),
        std.text(size: lsize, label),
      )
      let table(..cells) = grid(columns: 2, column-gutter: 3pt, row-gutter: 2.5pt, align: left + horizon, ..cells)
      let body = if upright { table(..entries.map(entry).flatten()) } else {
        stack(dir: ltr, spacing: 9pt, ..entries.map(e => table(..entry(e))))
      }
      let m = measure(body)
      let away = 6pt // from the frame, or from what is already beside it
      // The legend starts at the corner of the frame.
      key = (body: body, w: m.width, h: m.height, x: -inset, y: -inset)
      if side == "right" { key.x = W + inset + pr + away; pr += away + m.width }
      else if side == "left" { key.x = -inset - pl - away - m.width; pl += away + m.width }
      else if side == "bottom" { key.y = H + inset + pb + away; pb += away + m.height }
      else { key.y = -inset - pt - away - m.height; pt += away + m.height }
      if upright { pb = calc.max(pb, m.height - H - 2 * inset) } else { pr = calc.max(pr, m.width - W - 2 * inset) }
    }
  }

  // Origin of the cell area on the canvas.
  let ox = pl + inset
  let oy = pt + inset
  let items = ()
  let put(x, y, body) = place(top + left, dx: ox + x, dy: oy + y, body)
  // Shapes given in cell-area coordinates.
  let pos(p) = (ox + p.at(0), oy + p.at(1))
  let seg(a, b, stroke) = place(top + left, line(start: pos(a), end: pos(b), stroke: stroke))
  let poly(fill, ..pts) = place(top + left, polygon(fill: fill, ..pts.pos().map(pos)))

  // --- text styles
  let ink(p) = {
    // Foreground and background of a cell as drawn, after inverse.
    let fg = if color { _colour(p.fg, black) } else { black }
    let bg = if color { _colour(p.bg, white) } else { white }
    if p.inverse {
      // With faint: "gray", faint dims the foreground colour and inverse
      // then paints the cell with it.
      if p.faint and faint == "gray" { fg = std.color.mix((fg, 45%), (bg, 55%)) }
      (fg, bg) = (bg, fg)
    }
    // DECSCNM reverses the whole screen: every cell swaps once more.
    if s.modes.decscnm { (bg, fg) } else { (fg, bg) }
  }
  let glyphs(body, p, fill: auto, fonts: font) = {
    let f = if fill == auto { ink(p).at(0) } else { fill }
    let stroke = none
    if p.faint and fill == auto {
      // Faint has no black-and-white equivalent, so there is a choice.
      // "hatch" sets the text as usual and veils it afterwards (see veil).
      if faint == "outline" { stroke = 0.22pt + f; f = ink(p).at(1) }
      else if faint == "gray" and not p.inverse { f = std.color.mix((f, 45%), (ink(p).at(1), 55%)) }
    }
    std.text(
      font: fonts, size: fs, fill: f, stroke: stroke,
      weight: if p.bold { "bold" } else { "regular" },
      style: if p.italic { "italic" } else { "normal" },
      top-edge: ascent, bottom-edge: -descent,
      tracking: 0pt, ligatures: false, hyphenate: false,
      body,
    )
  }
  // Faint as hatching: stripes in the background colour laid over the
  // text. (A tiling used as the fill of the text itself would do, but it
  // makes Typst's PNG export panic at many resolutions.)
  let veil(x0, x1, y0, p) = {
    if not (p.faint and faint == "hatch") { return none }
    let paint = ink(p).at(1)
    put(x0, y0, rect(width: x1 - x0, height: ch, fill: tiling(size: (1.3pt, 1.3pt), relative: "parent", place(
      line(start: (-1pt, 2.3pt), end: (2.3pt, -1pt), stroke: 0.55pt + paint),
    ))))
  }
  // The character of one cell, or of the two cells of a wide character,
  // centred. Characters no font has are drawn.
  let draw-cell(x, y0, g, p, span, fill: auto) = {
    let f = if fill == auto { ink(p).at(0) } else { fill }
    let kind = _drawn-glyphs.at(g, default: none)
    if kind == none {
      if span == 2 and wide == "box" {
        // A stand-in for a wide character when no font has it: its code
        // point in a box two cells wide.
        let code = upper(str(str.to-unicode(g.codepoints().first()), base: 16))
        return put(x + 0.6pt, y0 + 0.6pt, rect(
          width: cw * 2 - 1.2pt, height: ch - 1.2pt, stroke: 0.4pt + f, inset: 0pt,
          align(center + horizon, std.text(font: font, size: fs * 0.4, fill: f, top-edge: "cap-height", bottom-edge: "baseline", code)),
        ))
      }
      return put(x, y0 + pad, box(width: cw * span, align(center, glyphs(g, p, fill: fill, fonts: other-fonts))))
    }
    if type(kind) == float {
      // A scan line, as thick as the font's box-drawing lines.
      let t = fs * (if p.bold { 0.15 } else { 0.075 })
      return seg((x, y0 + ch * kind), (x + cw, y0 + ch * kind), t + f)
    }
    if kind == "error" {
      // The DEC error character: a reversed question mark.
      return put(x, y0 + pad, box(width: cw, align(center, scale(x: -100%, glyphs("?", p, fill: fill)))))
    }
    // A control picture: two small letters set diagonally.
    let letter(l) = std.text(
      font: font, size: fs * 0.56, fill: f, weight: if p.bold { "bold" } else { "regular" },
      top-edge: "cap-height", bottom-edge: "baseline", l,
    )
    put(x, y0, box(width: cw, height: ch, {
      place(top + left, dx: -fs * 0.02, dy: ch * 0.12, letter(kind.at(0)))
      place(bottom + right, dx: fs * 0.02, dy: -ch * 0.14, letter(kind.at(1)))
    }))
  }

  let erased-dot = tiling(size: (cw, ch), relative: "self", place(
    dx: cw / 2 - 0.3pt, dy: ch / 2 - 0.3pt, circle(radius: 0.3pt, fill: if s.modes.decscnm { white } else { black }),
  ))
  let under = () // below the text: backgrounds, hatching
  if s.modes.decscnm {
    // The reversed screen is dark to the frame, also between the cells.
    under.push(put(-inset, -inset, rect(width: W + 2 * inset, height: H + 2 * inset, fill: black)))
  }
  // A double-width line (DECDWL, DECDHL) is drawn like any other and then
  // stretched: twice as wide, so that only its left half is seen, and for
  // a double-height line twice as high, of which the row shows the upper
  // or the lower half.
  let stretch(pieces, y0, attr) = {
    let pieces = pieces.filter(i => i != none)
    if pieces.len() == 0 { return none }
    let tall = attr != "double"
    place(top + left, dx: ox, dy: oy + y0, box(width: W, height: ch, clip: true, place(
      top + left, dy: if attr == "double-bottom" { -ch } else { 0pt },
      scale(x: 200%, y: if tall { 200% } else { 100% }, origin: top + left, reflow: false, box(
        width: W, height: ch,
        place(top + left, dx: -ox, dy: -oy - y0, box(width: 0pt, height: 0pt, pieces.join())),
      )),
    )))
  }
  let texts = ()
  let over = () // above the text: lines, outlines, the cursor

  // --- cells, row by row
  for r in range(1, rows + 1) {
    let (y0, y1, visible) = Y(r)
    if not visible { continue }
    let row = s.screen.at(r - 1)
    let attr = s.line-attrs.at(r - 1)
    let (n-under, n-texts, n-over) = (under.len(), texts.len(), over.len())
    let plain = row.all(c => c.pen == none) and not s.modes.decscnm
    // Give every cell its pen in full; a plain row has nothing to give.
    if not plain { row = row.map(c => if c.pen == none { c + (pen: _default-pen) } else { c }) }
    // xterm draws the off phase of blinking text in the background colour,
    // as it does concealed text (util.c, updatedXtermGC).
    if blink == "off" and not plain { row = row.map(c => if c.pen.blink > 0 { c + (pen: c.pen + (conceal: true)) } else { c }) }
    for (c1, c2, _) in segments {
      // Text: runs of cells with the same pen.
      let run = ""
      let run-start = 0
      let run-pen = none
      for c in range(c1, c2 + 2) {
        let cell = if c <= c2 { row.at(c - 1) } else { _empty-cell }
        let g = cell.ch
        let p = if cell.pen == none { _default-pen } else { cell.pen }
        let drawn = g != none and g != " " and g != _spacer and not p.conceal
        let joins = drawn and _in-font(g, dejavu)
        if run != "" and (not joins or p != run-pen) {
          let x0 = X(run-start).at(0)
          texts.push(put(x0, y0 + pad, glyphs(run, run-pen)))
          texts.push(veil(x0, X(c - 1).at(1), y0, run-pen))
          run = ""
        }
        if joins {
          if run == "" { run-start = c; run-pen = p }
          run += g
        } else if drawn {
          // A wide character is followed by its spacer cell.
          let span = if c < c2 and row.at(c).ch == _spacer { 2 } else { 1 }
          let x0 = X(c).at(0)
          texts.push(draw-cell(x0, y0, g, p, span))
          texts.push(veil(x0, x0 + cw * span, y0, p))
        }
      }
      if show-erased {
        // A small dot in every erased cell: one tile per cell. With the
        // text, so that a background (SGR 41 then ED) does not hide it.
        for (a, b, _) in _runs(row, c1, c2, c => if c.ch == none { true } else { none }) {
          texts.push(put(X(a).at(0), y0, rect(width: X(b).at(1) - X(a).at(0), height: ch, fill: erased-dot)))
        }
      }
      if show-links {
        for (a, b, _) in _runs(row, c1, c2, c => if c.link == none { none } else { true }) {
          over.push(seg((X(a).at(0), y0 + base + fs * 0.2), (X(b).at(1), y0 + base + fs * 0.2), (thickness: 0.5pt, dash: "dotted")))
        }
      }
      if plain { continue }
      // Backgrounds: inverse cells, and coloured ones in colour mode.
      for (a, b, fill) in _runs(row, c1, c2, c => {
        let bg = ink(c.pen).at(1)
        if bg == (if s.modes.decscnm { black } else { white }) { none } else { bg }
      }) {
        under.push(put(X(a).at(0), y0, rect(width: X(b).at(1) - X(a).at(0), height: ch, fill: fill)))
      }
      // Concealed cells, when they are to be pointed out.
      if conceal == "mark" {
        for (a, b, _) in _runs(row, c1, c2, c => if c.pen.conceal and c.ch != none { true } else { none }) {
          over.push(put(X(a).at(0), y0, rect(
            width: X(b).at(1) - X(a).at(0), height: ch, stroke: box-strokes.conceal,
          )))
        }
      }
      // Blinking cells, when they are to be pointed out.
      if blink == "mark" {
        for (a, b, speed) in _runs(row, c1, c2, c => if c.pen.blink > 0 and c.ch != none { c.pen.blink } else { none }) {
          over.push(put(X(a).at(0), y0, rect(
            width: X(b).at(1) - X(a).at(0), height: ch,
            stroke: if speed == 2 { box-strokes.rapid } else { box-strokes.blink },
          )))
        }
      }
      // Underlines, in the underline colour when there is one.
      for (a, b, key) in _runs(row, c1, c2, c => {
        let p = c.pen
        if p.underline == 0 or not _decorated(c) { none }
        else { (p.underline, if color and p.ul != none { _colour(p.ul, black) } else { ink(p).at(0) }) }
      }) {
        let (kind, paint) = key
        let (xa0, xb1) = (X(a).at(0), X(b).at(1))
        let y = y0 + base + fs * 0.13
        let t = calc.max(fs * 0.06, 0.4pt)
        if kind == 1 { over.push(seg((xa0, y), (xb1, y), t + paint)) }
        else if kind == 2 {
          over.push(seg((xa0, y - t * 0.7), (xb1, y - t * 0.7), t * 0.75 + paint))
          over.push(seg((xa0, y + t * 1.1), (xb1, y + t * 1.1), t * 0.75 + paint))
        }
        else if kind == 3 {
          // Curly: one wave per cell.
          let amp = fs * 0.11
          let parts = (curve.move((0pt, amp / 2)),)
          for i in range(b - a + 1) {
            let x = i * cw
            parts.push(curve.quad((x + cw / 4, -amp / 2), (x + cw / 2, amp / 2)))
            parts.push(curve.quad((x + cw * 3 / 4, amp * 1.5), (x + cw, amp / 2)))
          }
          over.push(put(xa0, y - amp / 2 + t, curve(stroke: t * 0.9 + paint, ..parts)))
        }
        else if kind == 4 { over.push(seg((xa0, y), (xb1, y), (thickness: t * 1.3, paint: paint, dash: (array: (0pt, cw / 3), phase: -cw / 6), cap: "round"))) }
        else { over.push(seg((xa0, y), (xb1, y), (thickness: t, paint: paint, dash: (array: (cw * 0.6, cw * 0.4), phase: -cw * 0.2)))) }
      }
      for (a, b, paint) in _runs(row, c1, c2, c => if c.pen.strike and _decorated(c) { ink(c.pen).at(0) } else { none }) {
        let y = y0 + base - fs * 0.26
        over.push(seg((X(a).at(0), y), (X(b).at(1), y), calc.max(fs * 0.06, 0.4pt) + paint))
      }
      for (a, b, paint) in _runs(row, c1, c2, c => if c.pen.overline and _decorated(c) { ink(c.pen).at(0) } else { none }) {
        let y = y0 + base - fs * 0.79
        over.push(seg((X(a).at(0), y), (X(b).at(1), y), calc.max(fs * 0.06, 0.4pt) + paint))
      }
    }
    if attr != "single" {
      under = under.slice(0, n-under) + (stretch(under.slice(n-under), y0, attr),)
      texts = texts.slice(0, n-texts) + (stretch(texts.slice(n-texts), y0, attr),)
      over = over.slice(0, n-over) + (stretch(over.slice(n-over), y0, attr),)
    }
  }

  // --- elided rows and columns
  for (a, b) in ya.gaps {
    for i in (-1, 0, 1) {
      over.push(put(W / 2 - 0.55pt, (a + b) / 2 + i * ch * 0.21 - 0.55pt, circle(radius: 0.55pt, fill: black)))
    }
  }
  for (a, b) in xa.gaps {
    for r in range(1, rows + 1) {
      let (y0, y1, visible) = Y(r)
      if visible { texts.push(put(a, y0 + pad, box(width: b - a, align(center, glyphs("…", _default-pen))))) }
    }
  }

  // --- scrolling margins: dashed lines where they are not the screen edge
  if show-margins {
    let m = s.margins
    let dash = (thickness: 0.5pt, dash: (2pt, 1.5pt))
    if m.top > 1 and Y(m.top).at(2) { over.push(seg((-inset, Y(m.top).at(0)), (W + inset, Y(m.top).at(0)), dash)) }
    if m.bottom < rows and Y(m.bottom).at(2) { over.push(seg((-inset, Y(m.bottom).at(1)), (W + inset, Y(m.bottom).at(1)), dash)) }
    if m.left > 1 and X(m.left).at(2) { over.push(seg((X(m.left).at(0), -inset), (X(m.left).at(0), H + inset), dash)) }
    if m.right < cols and X(m.right).at(2) { over.push(seg((X(m.right).at(1), -inset), (X(m.right).at(1), H + inset), dash)) }
  }

  // --- marks
  let all-marks = marks + callouts.filter(c => c.outline).map(c => mark(c.rows, c.cols, style: "thin"))
  let badge-count = 0
  for m in all-marks {
    let r = rect-of(m.rows, m.cols)
    if r == none { continue }
    let (x0, y0, x1, y1) = r
    let (w, h) = (x1 - x0, y1 - y0)
    let style = m.style
    let badge = m.badge
    if style == "badge" and badge == none {
      badge-count += 1
      badge = str(badge-count)
    }
    if style == "hatch" { under.push(put(x0, y0, rect(width: w, height: h, fill: _hatch()))) }
    else if style == "backhatch" { under.push(put(x0, y0, rect(width: w, height: h, fill: _hatch(back: true)))) }
    else if style == "dots" { under.push(put(x0, y0, rect(width: w, height: h, fill: _stipple()))) }
    else {
      let (stroke, grow) = if style == "outline" { (1.1pt + black, 0.55pt) }
        else if style == "dotted" { ((thickness: 0.9pt, dash: (array: (0pt, 2pt)), cap: "round"), 0.45pt) }
        else if style == "dashed" { ((thickness: 0.7pt, dash: (2.4pt, 1.6pt)), 0.35pt) }
        else { (0.5pt + black, 0.25pt) }
      // The outline grows outwards so that it does not touch the glyphs.
      over.push(put(x0 - grow, y0 - grow, rect(width: w + 2 * grow, height: h + 2 * grow, stroke: stroke)))
    }
    if badge != none {
      let d = calc.max(fs * 0.95, 6.2pt)
      over.push(put(x0 - d * 0.62, y0 - d * 0.62, box(
        width: d, height: d, radius: d / 2, fill: black,
        align(center + horizon, std.text(
          font: font, size: d * 0.7, weight: "bold", fill: white, top-edge: "cap-height", bottom-edge: "baseline",
          badge,
        )),
      )))
    }
  }

  // --- soft-wrapped lines: a hook from the end of the line to the next
  if show-wrap {
    let x = W + inset + 1.2pt
    for r in range(1, rows) {
      if not s.wrapped.at(r - 1) or not Y(r).at(2) { continue }
      let ym = (Y(r).at(0) + Y(r).at(1)) / 2
      let yn = if Y(r + 1).at(2) { (Y(r + 1).at(0) + Y(r + 1).at(1)) / 2 } else { Y(r).at(1) }
      over.push(seg((x, ym), (x + 4pt, ym), 0.5pt))
      over.push(seg((x + 4pt, ym - 0.25pt), (x + 4pt, yn + 0.25pt), 0.5pt))
      over.push(seg((x + 4pt, yn), (x + 1.5pt, yn), 0.5pt))
      over.push(poly(black, (x, yn), (x + 2.4pt, yn - 1.5pt), (x + 2.4pt, yn + 1.5pt)))
    }
  }

  // --- cursor
  let cur = s.cursor
  let shown = if show-cursor == auto { cur.visible } else { show-cursor }
  // On a wide character the cursor covers both cells.
  let ccol = cur.col
  if ccol > 1 and s.screen.at(cur.row - 1).at(ccol - 1).ch == _spacer { ccol -= 1 }
  let cspan = if ccol < cols and s.screen.at(cur.row - 1).at(ccol).ch == _spacer { 2 } else { 1 }
  let (cx0, _, cvx) = X(ccol)
  let (_, cx1, cvx2) = X(ccol + cspan - 1)
  let (cy0, cy1, cvy) = Y(cur.row)
  // On a double-width line everything is twice as far along.
  if s.line-attrs.at(cur.row - 1) != "single" { (cx0, cx1) = (cx0 * 2, cx1 * 2) }
  let cursor-ink = ink(_default-pen).at(0)
  if shown and cvx and cvx2 and cvy {
    let at-cursor = cell(s, cur.row, ccol)
    let w = cx1 - cx0
    if not cur.visible {
      // Hidden (DECTCEM reset) but asked for: a dotted outline.
      over.push(put(cx0, cy0, rect(width: w, height: ch, stroke: (thickness: 0.7pt, dash: (array: (0pt, 1.6pt)), cap: "round"))))
    } else if cur.style == "block" {
      // A block cursor inverts its cell; on an inverse cell it is white.
      let (fg, bg) = ink(at-cursor.pen)
      over.push(put(cx0, cy0, rect(width: w, height: ch, fill: fg, stroke: if at-cursor.pen.inverse { 0.5pt + bg } else { none })))
      if at-cursor.ch != none and at-cursor.ch != " " and not at-cursor.pen.conceal {
        // On a double-size line the character is stretched as its row is.
        let attr = s.line-attrs.at(cur.row - 1)
        let gx = if attr == "single" { cx0 } else { X(ccol).at(0) }
        let g = if _in-font(at-cursor.ch, dejavu) { put(gx, cy0 + pad, glyphs(at-cursor.ch, at-cursor.pen, fill: bg)) }
          else { draw-cell(gx, cy0, at-cursor.ch, at-cursor.pen, cspan, fill: bg) }
        over.push(if attr == "single" { g } else { stretch((g,), cy0, attr) })
      }
    } else if cur.style == "underline" {
      let t = calc.max(ch * 0.14, 1.1pt)
      over.push(put(cx0, cy1 - t, rect(width: w, height: t, fill: cursor-ink)))
    } else {
      let t = calc.max(cw * 0.2, 0.9pt)
      over.push(put(cx0 - t / 2, cy0, rect(width: t, height: ch, fill: cursor-ink)))
    }
    if cur.pending and s.modes.decawm {
      // Pending wrap: a wedge on the right of the cell, pointing to where
      // the cursor would be if there were a column there. Without autowrap
      // the flag has no visible effect and is not drawn.
      over.push(poly(black, (cx1, cy0 + ch * 0.18), (cx1 + cw * 0.55, cy0 + ch / 2), (cx1, cy0 + ch * 0.82)))
    }
  }

  // --- frame, title
  if frame {
    over.push(put(-inset, -inset, rect(width: W + 2 * inset, height: H + 2 * inset, stroke: _rule-thick)))
  }
  if show-title {
    over.push(put(-inset, -inset - title-h, rect(
      width: W + 2 * inset, height: title-h, stroke: _rule-thick, inset: (x: 3pt, y: 0pt),
      align(center + horizon, std.text(size: fs * 0.95, if s.title == "" { sym.dash.em } else { s.title })),
    )))
  }

  // --- rulers
  let small(body) = std.text(font: font, size: ruler-size, top-edge: "cap-height", bottom-edge: "baseline", body)
  if row-ruler {
    for r in range(1, rows + 1) {
      let (y0, y1, visible) = Y(r)
      if not visible { continue }
      over.push(put(-inset - row-ruler-w, y0 + (ch - ruler-size * 0.73) / 2, box(width: row-ruler-w - 2.5pt, align(right, small(str(r))))))
    }
  }
  if col-ruler {
    let top = -inset - title-h
    for c in range(1, cols + 1) {
      let (x0, x1, visible) = X(c)
      if not visible { continue }
      let xm = (x0 + x1) / 2
      if c == 1 or calc.rem(c, 5) == 0 {
        over.push(seg((xm, top - 0.4pt), (xm, top - 2pt), _rule-thin * 1.5))
        over.push(put(xm - cw * 2, top - col-ruler-h, box(width: cw * 4, align(center, small(str(c))))))
      } else {
        over.push(seg((xm, top - 0.4pt), (xm, top - 1.1pt), _rule-thin))
      }
    }
  }
  if show-tabs {
    let y = H + inset + 0.9pt
    for t in s.tabs {
      if t > cols { continue }
      let (x0, x1, visible) = X(t)
      if not visible { continue }
      // The triangle points at the left edge of the column, where the
      // character written after the tab begins.
      over.push(poly(black, (x0, y), (x0 + 1.7pt, y + 3.2pt), (x0 - 1.7pt, y + 3.2pt)))
    }
  }

  // --- arrows between cells
  for a in arrows {
    let _ = _span(a.from.at(0), rows, "row") + _span(a.to.at(0), rows, "row")
    let _ = _span(a.from.at(1), cols, "column") + _span(a.to.at(1), cols, "column")
    let (ax0, ax1, av) = X(calc.clamp(a.from.at(1), 1, cols))
    let (ay0, ay1, _) = Y(calc.clamp(a.from.at(0), 1, rows))
    let (bx0, bx1, bv) = X(calc.clamp(a.to.at(1), 1, cols))
    let (by0, by1, _) = Y(calc.clamp(a.to.at(0), 1, rows))
    let (p, q) = (((ax0 + ax1) / 2, (ay0 + ay1) / 2), ((bx0 + bx1) / 2, (by0 + by1) / 2))
    let (dx, dy) = ((q.at(0) - p.at(0)) / 1pt, (q.at(1) - p.at(1)) / 1pt)
    let len = calc.sqrt(dx * dx + dy * dy)
    if len < 0.01 { continue }
    // Control point of the curve: off the midpoint, to the left of travel.
    let (nx, ny) = (dy / len, -dx / len)
    let ctrl = (
      (p.at(0) + q.at(0)) / 2 + nx * a.bend * len * 1pt,
      (p.at(1) + q.at(1)) / 2 + ny * a.bend * len * 1pt,
    )
    // Pull both ends back out of the middle of their cells.
    let toward(a, b, d) = {
      let (vx, vy) = ((b.at(0) - a.at(0)) / 1pt, (b.at(1) - a.at(1)) / 1pt)
      let l = calc.max(calc.sqrt(vx * vx + vy * vy), 0.01)
      (a.at(0) + vx / l * d, a.at(1) + vy / l * d)
    }
    let trim = calc.min(cw * 0.7, len * 0.2pt)
    let p1 = toward(p, ctrl, trim)
    let q1 = toward(q, ctrl, trim)
    // Arrowhead along the tangent at the end.
    let head = calc.max(fs * 0.55, 3.6pt)
    let back = toward(q1, ctrl, head)
    let (tx, ty) = ((q1.at(0) - back.at(0)) / head, (q1.at(1) - back.at(1)) / head)
    let wing(sign) = (back.at(0) - ty * head * 0.38 * sign, back.at(1) + tx * head * 0.38 * sign)
    let shaft = toward(q1, ctrl, head * 0.8)
    let path(stroke) = place(top + left, curve(
      stroke: stroke, curve.move(pos(p1)), curve.quad(pos(ctrl), pos(shaft)),
    ))
    // A white halo keeps the arrow readable where it crosses text.
    over.push(path((thickness: 2.2pt, paint: white, cap: "round")))
    over.push(place(top + left, polygon(fill: black, stroke: (thickness: 0.8pt, paint: white, join: "round"), pos(q1), pos(wing(1)), pos(wing(-1)))))
    over.push(path((thickness: 0.7pt, paint: black)))
    over.push(place(top + left, polygon(fill: black, pos(q1), pos(wing(1)), pos(wing(-1)))))
    over.push(put(p1.at(0) - 1pt, p1.at(1) - 1pt, circle(radius: 1pt, fill: black, stroke: 0.4pt + white)))
    if a.label != none {
      // The label sits on the curve's outer side at its middle.
      let body = box(fill: white, inset: (x: 1.5pt, y: 1pt), std.text(size: lsize, a.label))
      let m = measure(body)
      let side = if a.bend < 0 { -1 } else { 1 }
      // Far enough from the curve that the label's box clears it.
      let off = a.bend * len * 0.5pt + side * (calc.abs(nx) * m.width / 2 + calc.abs(ny) * m.height / 2 + 1.5pt)
      let mid = ((p.at(0) + q.at(0)) / 2 + nx * off, (p.at(1) + q.at(1)) / 2 + ny * off)
      over.push(put(mid.at(0) - m.width / 2, mid.at(1) - m.height / 2, body))
    }
  }

  // --- callouts: leader lines and labels
  for l in leaders {
    let (a, b, c) = l.points
    over.push(seg(a, b, _rule-thin * 1.5))
    over.push(seg(b, c, _rule-thin * 1.5))
    over.push(put(l.at-x, l.at-y, box(width: l.w, height: l.h, l.body)))
  }

  // --- legend
  if key != none { over.push(put(key.x, key.y, box(width: key.w, height: key.h, key.body))) }

  // --- overlays, last, over everything else
  for p in pieces { over.push(put(p.x, p.y, box(width: p.w, height: p.h, p.body))) }

  box(
    width: pl + pr + W + 2 * inset,
    height: pt + pb + H + 2 * inset,
    {
      set par(justify: false)
      (under + texts + over).filter(i => i != none).join()
    },
  )
}

// ---------------------------------------------------------------------------
// Compositions

// One legend for a row of screens: every frame is (state, render options,
// …). The frame at the end the legend is on explains the boxes of all of
// them; the others get no legend, unless their options ask for one.
#let _share-legend(frames, own) = {
  let n = frames.len()
  for (i, f) in frames.enumerate() {
    let opts = f.at(1)
    let lone = own.at(i, default: false)
    let carrier = if opts.at("legend", default: auto) == "left" { 0 } else { n - 1 }
    if not lone and i == carrier { opts.legend-for = frames.map(g => g.at(0)) }
    else if not lone { opts.legend = none }
    frames.at(i).at(1) = opts
  }
  frames
}

// Whether two states have screens of the same size. DECCOLM changes the
// width; across such a change there is nothing to compare cell by cell.
#let _same-size(a, b) = a.rows == b.rows and a.cols == b.cols

// Marks for the cells that differ between two states; none across a
// resize.
#let _changed-marks(a, b, style) = {
  if style == none or not _same-size(a, b) { return () }
  diff(a, b).map(d => mark(d.row, d.cols, style: style))
}

// Rows to hide so that only the changed rows and the cursor rows remain;
// none across a resize.
#let _unchanged-rows(a, b) = {
  if not _same-size(a, b) { return () }
  let keep = diff(a, b).map(d => d.row) + (a.cursor.row, b.cursor.row)
  range(1, a.rows + 1).filter(r => r not in keep)
}

// A horizontal or vertical arrow of the given length.
#let _flow-arrow(length, dir) = {
  let h = 4pt
  if dir == ltr {
    box(width: length, height: h, {
      place(top + left, line(start: (0pt, h / 2), end: (length - 3pt, h / 2), stroke: 0.7pt))
      place(top + left, polygon(fill: black, (length, h / 2), (length - 4.5pt, 0pt), (length - 4.5pt, h)))
    })
  } else {
    box(width: h, height: length, {
      place(top + left, line(start: (h / 2, 0pt), end: (h / 2, length - 3pt), stroke: 0.7pt))
      place(top + left, polygon(fill: black, (h / 2, length), (0pt, length - 4.5pt), (h, length - 4.5pt)))
    })
  }
}

// Builds a composition so that it fits a width. `build` takes a font size
// and returns the composition; `fit` is none, a length, or a ratio of the
// space available. The width of a composition is a fixed part (frames,
// gaps, the label) plus a part proportional to the font size, so two
// measurements give the size that fits. Screens are only ever made smaller.
#let _fit(build, size, fit) = {
  if fit == none { return build(size) }
  layout(avail => {
    let target = if type(fit) == ratio { avail.width * fit } else { fit.to-absolute() }
    let s1 = size.to-absolute()
    let w1 = measure(build(s1)).width
    if w1 <= target { return build(s1) }
    let w2 = measure(build(s1 / 2)).width
    let slope = (w1 - w2) / (s1 / 2)
    // When the width does not depend on the size (captions wider than
    // their screens), a smaller font would not help.
    if slope <= 0 { return build(s1) }
    let fixed = w1 - slope * s1
    let s3 = calc.max((target - fixed) / slope * 0.998, 2pt)
    // A composition with a part that is clamped (input-strip's text is at
    // least so wide) is not quite linear: one more secant step.
    let w3 = measure(build(s3)).width
    if calc.abs(w3 - target * 0.998) < 0.5pt or w3 == w1 { return build(s3) }
    let s4 = s3 + (target - w3) / ((w1 - w3) / (s1 - s3)) * 0.998
    build(calc.max(calc.min(s4, s1), 2pt))
  })
}

/// Two screens and the sequence that leads from one to the other.
#let compare(
  before,
  input,
  after: auto,
  dir: ltr,
  changed: "hatch",
  only-changed: false,
  cursor-arrow: false,
  token: auto,
  seq: auto,
  gap: 8pt,
  size: 8pt,
  fit: none,
  before-args: (:),
  after-args: (:),
  ..args,
) = {
  let after = if after == auto { feed(before, input) } else { after }
  let common = args.named()
  // A width per screen would defeat fitting the whole.
  if fit != none and "width" in common { let _ = common.remove("width") }
  if only-changed {
    common.hide-rows = _expand(common.at("hide-rows", default: ())) + _unchanged-rows(before, after)
  }
  let a-args = common + before-args
  let b-args = common + after-args
  b-args.marks = _changed-marks(before, after, changed) + b-args.at("marks", default: ())
  // Across a resize the old position may not be on the new screen.
  if cursor-arrow and _same-size(before, after) and (before.cursor.row, before.cursor.col) != (after.cursor.row, after.cursor.col) {
    b-args.arrows = b-args.at("arrows", default: ()) + (arrow(
      (before.cursor.row, before.cursor.col), (after.cursor.row, after.cursor.col),
    ),)
  }
  let shared = _share-legend(((before, a-args), (after, b-args)), ("legend" in before-args, "legend" in after-args))
  let (a-args, b-args) = shared.map(f => f.at(1))
  let label = if seq != auto { seq } else { show-seq(_display-tokens(input), token: token) }
  let label = { set std.text(size: 8.5pt); label }
  let build(sz) = {
    let a = render(before, size: sz, ..a-args)
    let b = render(after, size: sz, ..b-args)
    if dir == ltr {
      let between = context {
        let w = calc.max(measure(label).width, 16pt)
        stack(dir: ttb, spacing: 4pt, box(width: w, align(center, label)), _flow-arrow(w, ltr))
      }
      grid(columns: 3, column-gutter: gap, align: center + horizon, a, between, b)
    } else {
      grid(
        columns: 1, row-gutter: gap, align: left,
        a,
        grid(columns: 2, column-gutter: 5pt, align: horizon, h(8pt) + _flow-arrow(14pt, ttb), label),
        b,
      )
    }
  }
  _fit(build, size, fit)
}

/// Several steps in a row, each captioned with its input.
#let strip(
  initial,
  inputs,
  columns: auto,
  show-initial: true,
  changed: "hatch",
  numbered: true,
  captions: auto,
  token: auto,
  gap: 8pt,
  size: 8pt,
  caption-size: 8pt,
  fit: none,
  ..args,
) = {
  let states = steps(initial, inputs)
  let common = args.named()
  if fit != none and "width" in common { let _ = common.remove("width") }
  let caption(body) = { set std.text(size: caption-size); set par(justify: false); body }
  // Each frame is (state, render options, caption).
  let frames = ()
  if show-initial { frames.push((initial, common, caption(if numbered { emph[start] }))) }
  let prev = initial
  for (i, st) in states.enumerate() {
    let named = common
    named.marks = _changed-marks(prev, st, changed) + named.at("marks", default: ())
    let cap = if captions != auto { captions.at(i) } else { show-seq(_display-tokens(inputs.at(i)), token: token) }
    if numbered { cap = [#strong[#(i + 1)]#h(0.5em)#cap] }
    frames.push((st, named, caption(cap)))
    prev = st
  }
  let frames = _share-legend(frames, ())
  let n = if columns == auto { frames.len() } else { columns }
  let build(sz) = {
    // Each band of the strip is a row of screens over a row of captions,
    // with a small gap between the two and a larger one between bands.
    let cells = ()
    let bands = frames.chunks(n)
    for band in bands {
      cells += band.map(f => render(f.at(0), size: sz, ..f.at(1)))
      cells += (none,) * (n - band.len())
      cells += band.map(f => f.at(2))
      cells += (none,) * (n - band.len())
    }
    grid(
      columns: n, column-gutter: gap, row-gutter: (3pt, gap + 4pt) * bands.len(), align: left + top,
      ..cells,
    )
  }
  _fit(build, size, fit)
}

/// Input actions and what the terminal sends for each: the action drawn
/// (keys as keycaps, the mouse as a pointer over the screen), the screen,
/// and the bytes sent.
#let input-strip(
  state,
  actions,
  states: auto,
  columns: auto,
  show-screen: auto,
  show-why: true,
  numbered: true,
  captions: auto,
  token: auto,
  gap: 8pt,
  size: 8pt,
  caption-size: 8pt,
  fit: none,
  ..args,
) = {
  let actions = if type(actions) == dictionary { (actions,) } else { actions }
  let states = if states == auto { (state,) * actions.len() } else { states }
  assert(states.len() == actions.len(), message: "platen: input-strip needs one state per action")
  let common = args.named()
  if fit != none and "width" in common { let _ = common.remove("width") }
  // By default the screen is drawn when the mouse is in the picture.
  let screens = if show-screen == auto { actions.any(a => a.kind == "mouse") } else { show-screen }
  let small(body) = { set std.text(size: caption-size); set par(justify: false, leading: 0.75em); body }
  // Each frame is (action, state, caption, reports, why).
  let frames = ()
  for (i, a) in actions.enumerate() {
    let st = states.at(i)
    let cap = if captions != auto { captions.at(i) } else { _describe(a) }
    if numbered { cap = [#strong[#(i + 1)]#h(0.5em)#cap] }
    frames.push((a, st, cap, reports(st, a), explain(st, a)))
  }
  let n = if columns == auto { frames.len() } else { columns }
  let build(sz) = {
    let visuals = frames.map(((a, st, cap, rs, why)) => {
      let parts = ()
      if a.kind == "key" { parts.push(keystroke(a, size: sz)) }
      if screens {
        let named = common
        if a.kind == "mouse" { named.overlays = named.at("overlays", default: ()) + (pointer(a),) }
        parts.push(render(st, size: sz, ..named))
      }
      stack(dir: ttb, spacing: 5pt, ..parts)
    })
    context {
    // Wide keys are taller: the drawings stand on one line.
    let high = calc.max(..visuals.map(v => measure(v).height))
    let cells = frames.zip(visuals).map((((a, st, cap, rs, why), visual)) => {
      let visual = box(height: high, align(bottom, visual))
      {
        let w = calc.max(measure(visual).width, 24mm)
        let sent = if rs.len() == 0 {
          [#emph[sends nothing]#if show-why [ \ #box(width: w, std.text(size: 0.9em, why))]]
        } else {
          rs.enumerate().map(((j, r)) => [#emph(if j == 0 [sends] else [then]) #box(show-seq(r, token: token))]).join([ \ ])
        }
        stack(dir: ttb, spacing: 5pt, visual, small(cap), small(sent))
      }
    })
    grid(columns: n, column-gutter: gap, row-gutter: gap + 4pt, align: left + top, ..cells)
    }
  }
  _fit(build, size, fit)
}
