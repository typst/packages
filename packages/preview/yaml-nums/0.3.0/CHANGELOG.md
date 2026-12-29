# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## 0.3.0 — 2026-12-29

### Changed

- **Renamed the package from `cmpd-nums` to `yaml-nums`.** The name
  expresses the YAML file as single source of truth for the numbering of
  compounds and other lists (like, for example, general procedures).
  Imports become `@preview/yaml-nums:<version>`; the in-text show rule
  is renamed accordingly (`setup-cmpd-nums` → `setup-yaml-nums`).
- Repository moved to https://github.com/amlab-icmol/yaml-nums
  (GitLab: https://gitlab.com/amlab-icmol2/typst/yaml-nums).

## 0.2.1 — 2026-12-29

### Changed

- `repository` now points to the public GitHub repository
  (https://github.com/amlab-icmol/cmpd-nums).
- Compiler floor raised to 0.15.0, matching the documented
  `path()`-based figure workflow.

### Documentation

- Repository README: feature bullet list, reshikist-compatibility note,
  and a link to the package README under `typst-universe/`.
- Package README code examples import `@preview/cmpd-nums:0.2.1`.
- Demo assets (`compound_numbers.yaml`, `figure.svg`) ship at the package
  root so the README examples compile in the package-check environment.
- Non-self-contained README fragments are tagged `no-run`; the
  `image-replace-dict-base.with()` recipe is self-contained.
- Intentional kebab-case deviations (PascalCase YAML schema keys,
  underscore-prefixed private helpers) allowed via
  `[tool.package-check.lints]`.

## 0.2.0 — 2026-12-17

First public release on Typst Universe.

### Added

- `compound-init`: minimal one-call setup — load the YAML label file and
  receive `(c, cmpd, image-replace-dict, setup-cmpd-nums)`: the text
  symbol, the plain flattened compound dictionary (reshikist-ready — pass
  it to reshikist as its `cmpd-dict`), a figure-replacement function
  pre-configured with that dictionary, and the show rule. Optional
  `main-key`, `separator`, and `image-settings` (forwarded to `image()`
  via `..args`).
- Independent dictionary builders, each constructed directly from the YAML
  compound dictionary:
  - `bold-dict` — every label wrapped in `strong()`.
  - `flattened-dict` — sub-labels inherit the family's main number
    (`"1a,b"` plain strings).
  - `flattened-bold-dict` — bold analogue of `flattened-dict`.
  - `compound-symbol` — the `(map, symbol)` pair for in-text labels.
- `create-compound-dictionaries` kept as a backwards-compatible aggregate,
  now defined by calling the builders (no duplicated logic).
- `image-replace-dict-base` accepts `path()` objects (call-site relative)
  and strings (root relative) for the figure file, matching reshikist's
  `##key##` / `##key.sub##` placeholder syntax and `cmpd-dict` / `main-key`
  / `separator` parameter names, so the same dictionary feeds both packages.
- `symbolx-rule` is re-exported, so it can be imported together with the
  builders and applied as `#show: symbolx-rule(map)`.

### Changed

- Public API renamed to kebab-case and aligned with reshikist conventions
  (`create-compound-dictionaries`, `image-replace-dict-base`, `cmpd-dict`).
- `image-replace-dict-base` takes every option as a named argument, so its
  configuration can be bound once up front with `.with()` (the reshikist
  pattern); an assertion enforces that `cmpd-dict` is supplied.
- `create-compound-dictionaries` accepts `main-key` (default `"main"`)
  and forwards it to every builder.
- Upgraded the `symbolx` dependency to 1.1.0; empty dictionaries no longer
  crash symbol construction.

### Fixed

- `image-replace-dict-base` no longer carries a broken default-dictionary
  branch (field access on a function); `cmpd-dict` is now required.
- A top-level `main` key crashed with an unbound variable; such
  dictionaries now build successfully (the main label becomes the symbol
  base).
- The "Main key can't have dictionary value" validation now runs before
  bolding, so it fires with its dedicated message instead of an opaque
  `strong()` failure.

### Documentation

- Documented the document-side wrapper pattern
  (`#let fig = f => image-replace-dict(path(f))`) for using plain
  document-relative strings with `image-replace-dict-base`, since Typst
  resolves strings relative to the file where the reading function is
  defined (the package), not the caller.