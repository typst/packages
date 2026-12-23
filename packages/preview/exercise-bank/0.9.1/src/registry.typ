// Both display paths must register the same scoring and solution fields.
#let make-record(
  id: none, number: none, exercise: none, solution: none, correction: none,
  title: none, worked: false, points: none, qr: none, qr-sol: none, qr-corr: none,
  sol-in-corr: false, show-corr: false, topic: none, level: none, difficulty: none,
  authors: (), optional: false, corr-given: false, extra-metadata: (:),
) = {
  // Build metadata dictionary
  let metadata = (
    topic: topic,
    level: level,
    difficulty: difficulty,
    authors: authors,
    optional: optional,
    corr-given: corr-given,
  )
  // Add extra metadata
  for (key, value) in extra-metadata {
    metadata.insert(key, value)
  }

  (
    id: id,
    number: number,
    metadata: metadata,
    exercise: exercise,
    solution: solution,
    correction: correction,
    points: points,
    qr: qr,
    qr-sol: qr-sol,
    qr-corr: qr-corr,
    solInCorr: sol-in-corr,
    showCorr: show-corr,
    title: title,
    worked: worked,
  )
}
