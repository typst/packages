# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.2.2] - 2026-12-11

### Fixed

- The license file is `LICENSE`, as Typst Universe requires.
- `typst.toml` allows the compiler patch lint: `cetz` 0.4.2, through `finite`, needs Typst 0.13.1.
- `conf` uses `std.columns`. The private `_apply-columns` helper is gone.

## [0.2.1] - 2026-12-11

### Fixed

- The README passes the Typst Universe package check. Links point to a tag or to Typst
  Universe. The logo has a full alternative text.
- The README example image is now `assets/preview.png`.
- The release workflow names the repository for `gh`, so it can publish the GitHub Release.

## [0.2.0] - 2026-12-11

### Added

- Configurable page layout, typography, heading numbering, and page numbering in `conf`.
- `pseudocode` as a descriptive alias for the existing `pseudo` helper.
- Release preparation for optional Typst Universe submissions using the `UNIVERSE_*` settings.
- `flake.nix` with a development shell (typst, just, treefmt) and `.envrc` for direnv.
- `treefmt.toml`: one formatter for each file type. `just fmt` and `nix fmt` use it.
- `just check` runs all checks of CI. `just test` also compiles the README examples.
- The `Format` workflow checks the format of all files.

### Changed

- The rainbow "spicky" logo is back as `assets/logo.svg`. The README and the 3:2 template
  thumbnail show it.
- The `Justfile` is now `justfile`. The `ci` recipe is now `check`. `just release` tags a version.
- The workflow files end in `.yaml`. CI runs `just check` in the Nix development shell. The
  workflows run on the `master` branch.
- The README is shorter and uses ASD-STE100 Simplified Technical English.
- Refreshed the README, starter template, example, and manual.
- Replaced grayscale container fills with restrained semantic colors; each container remains customizable.
- Package archives retain the rendered README example, template thumbnail, and PDF manual while omitting local build output.

### Fixed

- Corrected the example's local import path and expanded package smoke checks.
- Prevented package builds from recursively including their own output or targeting the project root.

## [0.1.0] - 2026-07-23

### Added

- Initial release of the `spicky` cheatsheet helpers and template.

[Unreleased]: https://github.com/bfeitknecht/spicky/compare/v0.2.2...HEAD
[0.2.2]: https://github.com/bfeitknecht/spicky/compare/v0.2.1...v0.2.2
[0.2.1]: https://github.com/bfeitknecht/spicky/compare/v0.2.0...v0.2.1
[0.2.0]: https://github.com/bfeitknecht/spicky/compare/v0.1.0...v0.2.0
[0.1.0]: https://github.com/bfeitknecht/spicky/releases/tag/v0.1.0
