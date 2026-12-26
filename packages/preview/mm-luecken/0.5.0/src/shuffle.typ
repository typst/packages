// Mischen mit festem Startwert: Fisher-Yates-Verfahren, Zufallszahlen nach
// Park und Miller (Modul 2^31 - 1, Faktor 48271).

/// Mischt eine Liste. Gleicher Startwert, gleiche Reihenfolge.
///
/// - items (array): Liste
/// - seed (int): Startwert, ab 0
/// -> array
#let shuffle(items, seed) = {
  let modulus = 2147483647
  let state = calc.rem(seed * 7919 + 23362, modulus)
  let result = items
  for index in range(items.len() - 1, 0, step: -1) {
    // Mehrere Schritte je Ziehung, damit benachbarte Startwerte auseinanderlaufen
    for _ in range(3) { state = calc.rem(state * 48271, modulus) }
    let other = calc.rem(calc.quo(state, 8), index + 1)
    let moved = result.at(index)
    result.at(index) = result.at(other)
    result.at(other) = moved
  }
  result
}
