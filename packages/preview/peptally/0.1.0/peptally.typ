#let elements = ("C", "H", "N", "O", "S")

// Counts of C, H, N, O and S in each amino acid, minus one water.
#let residues = (
  G: (2, 3, 1, 1, 0),
  A: (3, 5, 1, 1, 0),
  S: (3, 5, 1, 2, 0),
  P: (5, 7, 1, 1, 0),
  V: (5, 9, 1, 1, 0),
  T: (4, 7, 1, 2, 0),
  C: (3, 5, 1, 1, 1),
  L: (6, 11, 1, 1, 0),
  I: (6, 11, 1, 1, 0),
  N: (4, 6, 2, 2, 0),
  D: (4, 5, 1, 3, 0),
  Q: (5, 8, 2, 2, 0),
  K: (6, 12, 2, 1, 0),
  E: (5, 7, 1, 3, 0),
  M: (5, 9, 1, 1, 1),
  H: (6, 7, 3, 1, 0),
  F: (9, 9, 1, 1, 0),
  R: (6, 12, 4, 1, 0),
  Y: (9, 9, 1, 2, 0),
  W: (11, 10, 2, 1, 0),
)

#let water = (0, 2, 0, 1, 0)
#let acetyl-group = (2, 2, 0, 1, 0) // N-terminal COCH3 replaces H
#let amide-group = (0, 1, 1, -1, 0) // C-terminal NH2 replaces OH
#let disulfide-bond = (0, -2, 0, 0, 0) // each bond removes two H

#let average-masses = (12.011, 1.008, 14.007, 15.999, 32.06)
#let monoisotopic-masses = (12, 1.00782503223, 14.00307400443, 15.99491461957, 31.9720711744)
#let proton-mass = 1.007276466621

#let add(a, b) = a.zip(b).map(((x, y)) => x + y)

#let weigh(composition, masses) = elements.zip(masses).map(((element, mass)) => composition.at(element) * mass).sum()

/// Reads a linear peptide from its one-letter sequence. Case and white space
/// are ignored.
///
/// - sequence (str): The one-letter sequence, from the N-terminus.
/// - acetyl (bool): Whether the N-terminus is acetylated.
/// - amide (bool): Whether the C-terminus is an amide.
/// - disulfides (int): The number of disulfide bonds within the peptide.
/// -> dictionary
#let peptide(sequence, acetyl: false, amide: false, disulfides: 0) = {
  // Only a to z change case: "ß" would become "SS", two serines.
  let sequence = sequence.replace(regex("\\s"), "").replace(regex("[a-z]"), m => upper(m.text))
  assert(sequence != "", message: "sequence is empty")
  let atoms = water
  for letter in sequence.clusters() {
    assert(letter in residues, message: "unknown amino acid: " + letter)
    atoms = add(atoms, residues.at(letter))
  }
  assert(
    type(disulfides) == int and disulfides >= 0 and disulfides * 2 <= sequence.matches("C").len(),
    message: "each disulfide bond needs two cysteines",
  )
  atoms = add(atoms, disulfide-bond.map(n => n * disulfides))
  if acetyl { atoms = add(atoms, acetyl-group) }
  if amide { atoms = add(atoms, amide-group) }

  let composition = elements.zip(atoms).to-dict()
  let present = composition.pairs().filter(((_, n)) => n > 0)
  (
    sequence: sequence,
    composition: composition,
    formula: present.map(((element, n)) => element + if n > 1 { sub(str(n)) }).join(),
    formula-text: present.map(((element, n)) => element + if n > 1 { str(n) }).join(),
    average-mass: calc.round(weigh(composition, average-masses), digits: 3),
    monoisotopic-mass: calc.round(weigh(composition, monoisotopic-masses), digits: 5),
  )
}

/// Gives the monoisotopic m/z of the ion that carries `charge` extra protons.
///
/// - peptide (dictionary): A result of `peptide`.
/// - charge (int): The number of extra protons, 1 or more.
/// -> float
#let mz(peptide, charge: 1) = {
  assert(type(charge) == int and charge > 0, message: "charge must be 1 or more")
  calc.round(weigh(peptide.composition, monoisotopic-masses) / charge + proton-mass, digits: 4)
}
