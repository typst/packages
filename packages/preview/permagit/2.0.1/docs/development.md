# Development

This document describes the development environment.

# Integration tests

Run all tests with [tinymist] (since tinymist v0.13.10)

```bash
make test
```

> [!NOTE]
> All tests should import directly from the `entrypoint` path, as specified by
> the manifest `typst.toml` of this package.

Run a particular test

```bash
tinymist test --root=. tests/read.typ
```

[tinymist]: https://github.com/Myriad-Dreamin/tinymist

# Version upgrade and downgrade

Update version while keeping Typst package and Rust plugin versions aligned

```bash
make version VERSION=1.2.3
```

Create a tag with Git when ready for release.

# Publishing to Typst Universe

```bash
./scripts/package $PERSONAL/typst-packages/packages/preview
```
