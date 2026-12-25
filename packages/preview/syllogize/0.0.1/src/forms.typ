/// The 24 traditionally named valid categorical syllogisms (15 unconditionally
/// valid under the Boolean standpoint, plus 9 conditionally valid under
/// existential import).
///
/// Each entry maps a lowercase Latin mnemonic name to a `(major, minor, conclusion)`
/// tuple using standard terms `S`, `P`, and `M`, ready to spread directly into
/// `syllogism` or `is-valid`:
///
/// ```example
/// #let res = syllogism(..forms.darapti, existential-import: true)
/// ```
#let forms = (
  // Figure 1 (M-P, S-M |- S-P)
  barbara: ("MAP", "SAM", "SAP"),
  celarent: ("MEP", "SAM", "SEP"),
  darii: ("MAP", "SIM", "SIP"),
  ferio: ("MEP", "SIM", "SOP"),
  barbari: ("MAP", "SAM", "SIP"),
  celaront: ("MEP", "SAM", "SOP"),
  // Figure 2 (P-M, S-M |- S-P)
  cesare: ("PEM", "SAM", "SEP"),
  camestres: ("PAM", "SEM", "SEP"),
  festino: ("PEM", "SIM", "SOP"),
  baroco: ("PAM", "SOM", "SOP"),
  cesaro: ("PEM", "SAM", "SOP"),
  camestros: ("PAM", "SEM", "SOP"),
  // Figure 3 (M-P, M-S |- S-P)
  datisi: ("MAP", "MIS", "SIP"),
  disamis: ("MIP", "MAS", "SIP"),
  ferison: ("MEP", "MIS", "SOP"),
  bocardo: ("MOP", "MAS", "SOP"),
  darapti: ("MAP", "MAS", "SIP"),
  felapton: ("MEP", "MAS", "SOP"),
  // Figure 4 (P-M, M-S |- S-P)
  camenes: ("PAM", "MES", "SEP"),
  dimaris: ("PIM", "MAS", "SIP"),
  fresison: ("PEM", "MIS", "SOP"),
  bramantip: ("PAM", "MAS", "SIP"),
  camenos: ("PAM", "MES", "SOP"),
  fesapo: ("PEM", "MAS", "SOP"),
)
