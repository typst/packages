// The public API. Implementation modules are deliberately kept separate.
#import "src/core.typ": node, anchor, state, transition, enclosure, diagram, scene, combine, render
#import "src/networks.typ": network, recurrent, recurrent-scene, lstm-cell, lstm-scene
#import "src/components.typ": token-row, vector, matrix-grid
#import "src/computations.typ": embedding-data, attention-data, cbow-data, skip-gram-data, qkv-data
#import "src/nlp.typ": embedding-scene, embedding-lookup, attention-scene, attention
#import "src/word2vec.typ": cbow-scene, cbow, skip-gram-scene, skip-gram
#import "src/projections.typ": qkv-scene, qkv-projection, attention-calculation-scene, attention-calculation
#import "src/text-data.typ": tokenization-data, subword-data, span, span-data, bio-tags, bio-spans, dependency-data
#import "src/text-structure.typ": tokenization-scene, tokenization, subword-scene, subword-tokenization, span-scene, span-annotations, dependency-scene, dependencies
#import "src/gru.typ": gru-data, gru-scene, gru-cell, gru-calculation
#import "src/transformer-data.typ": mask-data, attention-matrix-data, multi-head-data, positional-data, rotary-data, normalization-data, feed-forward-data, residual-data, transformer-block-data, language-model-data
#import "src/transformer-components.typ": attention-mask-scene, attention-mask, attention-matrix-scene, attention-matrix, multi-head-scene, multi-head-attention, multi-head-calculation-scene, multi-head-calculation, positional-encoding-scene, positional-encoding, rotary-encoding-scene, rotary-encoding, normalization-scene, normalization, feed-forward-calculation-scene, feed-forward-calculation, language-model-scene, language-model-head
#import "src/transformers.typ": transformer-block-scene, transformer-block, transformer-scene, transformer, feed-forward-scene, feed-forward, residual-scene, residual-connection, transformer-block-calculation-scene, transformer-block-calculation
#import "src/generation.typ": teacher-forcing-scene, teacher-forcing, autoregressive-scene, autoregressive, kv-cache-scene, kv-cache
#import "src/transformer-components.typ": attention-map-scene, attention-map

// Immutable document preset. Dictionary functions use (draw.network)(...).
#import "src/themes.typ": classic, minimal, theme
#let themed(value) = {
  let selected = theme(base: value)
  (
    diagram: diagram.with(theme: selected),
    render: render.with(theme: selected),
    network: network.with(theme: selected),
    recurrent: recurrent.with(theme: selected),
    lstm-cell: lstm-cell.with(theme: selected),
    embedding-lookup: embedding-lookup.with(theme: selected),
    attention: attention.with(theme: selected),
    cbow: cbow.with(theme: selected),
    skip-gram: skip-gram.with(theme: selected),
    qkv-projection: qkv-projection.with(theme: selected),
    attention-calculation: attention-calculation.with(theme: selected),
    tokenization: tokenization.with(theme: selected),
    subword-tokenization: subword-tokenization.with(theme: selected),
    span-annotations: span-annotations.with(theme: selected),
    dependencies: dependencies.with(theme: selected),
    gru-cell: gru-cell.with(theme: selected),
    gru-calculation: gru-calculation.with(theme: selected),
    attention-mask: attention-mask.with(theme: selected),
    attention-matrix: attention-matrix.with(theme: selected),
    multi-head-attention: multi-head-attention.with(theme: selected),
    multi-head-calculation: multi-head-calculation.with(theme: selected),
    positional-encoding: positional-encoding.with(theme: selected),
    rotary-encoding: rotary-encoding.with(theme: selected),
    normalization: normalization.with(theme: selected),
    feed-forward-calculation: feed-forward-calculation.with(theme: selected),
    language-model-head: language-model-head.with(theme: selected),
    transformer-block: transformer-block.with(theme: selected),
    transformer: transformer.with(theme: selected),
    feed-forward: feed-forward.with(theme: selected),
    residual-connection: residual-connection.with(theme: selected),
    transformer-block-calculation: transformer-block-calculation.with(theme: selected),
    teacher-forcing: teacher-forcing.with(theme: selected),
    autoregressive: autoregressive.with(theme: selected),
    kv-cache: kv-cache.with(theme: selected),
    attention-map: attention-map.with(theme: selected),
  )
}
