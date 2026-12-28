# Peptally

Works out the formula, average mass, monoisotopic mass and m/z of a linear peptide from its one-letter sequence, so the numbers in your document always match the sequence.

```typ
#import "@preview/peptally:0.1.0": mz, peptide

#let oxytocin = peptide("CYIQNCPLG", amide: true, disulfides: 1)

Oxytocin, #oxytocin.formula, has an average mass of
#oxytocin.average-mass g/mol and gives [M+2H]#super[2+] at
_m/z_ #mz(oxytocin, charge: 2).
```

This prints: Oxytocin, C<sub>43</sub>H<sub>66</sub>N<sub>12</sub>O<sub>12</sub>S<sub>2</sub>, has an average mass of 1007.193 g/mol and gives [M+2H]<sup>2+</sup> at _m/z_ 504.2255.

A table that works itself out:

```typ
#import "@preview/peptally:0.1.0": mz, peptide

#table(
  columns: 4,
  [Sequence], [Formula], [Monoisotopic mass (Da)], [[M+H]#super[+]],
  ..for sequence in ("YGGFM", "DRVYIHPF", "RPPGFSPFR") {
    let p = peptide(sequence)
    (raw(p.sequence), p.formula, [#p.monoisotopic-mass], [#mz(p)])
  },
)
```

## `peptide`

Takes the sequence, in which case and white space are ignored, and these options:

| Option | Default | Meaning |
| --- | --- | --- |
| `acetyl` | `false` | the N-terminus is acetylated |
| `amide` | `false` | the C-terminus is an amide |
| `disulfides` | `0` | number of disulfide bonds within the peptide |

Returns a dictionary:

| Key | Value |
| --- | --- |
| `sequence` | the sequence in capitals, without spaces |
| `composition` | atoms of each element, such as `(C: 43, H: 66, N: 12, O: 12, S: 2)` |
| `formula` | the molecular formula with subscripts, ready to print |
| `formula-text` | the same formula as a plain string |
| `average-mass` | mass in g/mol, the value printed as molecular weight |
| `monoisotopic-mass` | mass in Da of the molecule made only of the most common isotopes |

## `mz`

Takes a result of `peptide` and a `charge`, which defaults to 1. Returns the monoisotopic m/z of the ion that carries that many extra protons.

## Limits

- Only the 20 standard amino acids. Anything else is an error.
- The only changes to the chain are an acetylated N-terminus, a C-terminal amide and disulfide bonds within the peptide.
- The mass is for the peptide itself. Salts such as acetate or trifluoroacetate, and any water, are not included.

The tests compare ten peptides with the formulas and masses listed by PubChem.

Made with AI assistance by the team behind [Peptide Assistant](https://peptideassistant.com). The same library is available for [other languages](https://peptideassistant.com/go/peptidemass). MIT license.
