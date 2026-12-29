# Typst performance

Entries of this document describe the performance of certain features in Typst.
Entries should target a specific Typst version, for example "Typst v0.15.1".

# Populated `array` uses less memory than `dictionary` (Typst v0.15.1)

An `array` wraps `ecow::EcoVec` of Rust crate `ecow`. See
file `src/foundations/array.rs` of Rust crate `typst-library`

```rust
pub struct Array(EcoVec<Value>);
```

Whereas `dictionary` wraps `std::sync::Arc` to provide an atomic reference (see
file `src/foundations/array.rs` of Rust crate `typst-library`)

```rust
pub struct Dict(Arc<IndexMap<Str, Value, FxBuildHasher>>);
```

In general, an `array` uses less memory than a `dictionary` with the same data,
because values are stored as a contiguous sequence without any hash-table, or
key strings.

Storing `array` offsets as variables is a good alternative to using
`dictionary.at`, and often equally as readable in Typst code

```typst
#let BOOKS-SHAKESPEARE-OFFSET = 0
#let BOOKS-HOMER-OFFSET = 1
#let BOOKS-AUSTEN-OFFSET = 2
#let books = ("Hamlet", "The Odyssey", "Persuasion")

Homer wrote #books.at(BOOKS-HOMER-OFFSET)
and Shakespeare wrote #books.at(BOOKS-SHAKESPEARE-OFFSET)
```

instead of

```typst
#let books = (
    Shakespeare: "Hamlet",
    Homer: "The Odyssey",
    Austen: "Persuasion",
)

Homer wrote #books.at("Homer")
and Shakespeare wrote #books.Shakespeare
```

# Avoid encoding an `array` as `bytes` (Typst v0.15.1)

The `bytes.slice` function *copies* the selected bytes in
memory. See file `src/foundations/bytes.rs` of Rust crate `typst-library`

```rust
let slice = &self.as_slice()[start..end];
Ok(Bytes::new(slice.to_vec()))
```

Whereas `array.at` does `self.0.get(i).cloned()`, which is a *shallow copy*
because `bytes` wraps `std::sync::Arc` to provide an atomic reference.

```rust
pub struct Bytes(Arc<LazyHash<dyn Bytelike>>);
```

Cloning it increments the reference count and does not copy the underlying byte
buffer.
