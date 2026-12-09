# CHANGELOG

## 0.2.8

- Add support for the `center` environment ([#224](https://github.com/mitex-rs/mitex/pull/224), @sijow).
- Fix script parsing state handling ([#226](https://github.com/mitex-rs/mitex/pull/226), @benmandrew).
- Fix rendering of `\lVert` and `\rVert` as scalable double vertical delimiters ([#227](https://github.com/mitex-rs/mitex/pull/227), @Don-Yin).
- Use the supplied command specification during both parsing and conversion ([#235](https://github.com/mitex-rs/mitex/pull/235), @outsu; additional regression coverage from [#231](https://github.com/mitex-rs/mitex/pull/231), @tvanderstad).
- Refresh the prebuilt command specification and test it in CI ([#230](https://github.com/mitex-rs/mitex/pull/230), @tvanderstad).

Thanks to all contributors.

## 0.2.7

feat: support color-related optional arguments for commands
feat: support missing commands
feat: implement \smash command

Thanks to [Shichien](https://github.com/Shichien).



## 0.2.6

- Fix: fix "kai is deprecated" warning for Typst v0.14.0 (https://github.com/mitex-rs/mitex/pull/201)


## 0.2.5

- Fix: assign correct class for lvert and rvert (https://github.com/mitex-rs/mitex/pull/172)
- Fix: convert `bf` to `bold(upright(..))` (https://github.com/mitex-rs/mitex/pull/183)
- Fix: remove xarrow and use stretch in typst v0.12.0 (https://github.com/mitex-rs/mitex/pull/184)
- Fix: fix some symbols `\not`, `\gtreqqless` and `\gtrapprox` (https://github.com/mitex-rs/mitex/pull/185)


## 0.2.4

- Fix `\boxed` command.
- Support basic figure and tabular environments.
- Add escape symbols for plus, minus and percent.
- Fix `\left` and `\right`: size of lr use em.


## 0.2.3

- Support nesting math equation like `\text{$x$}`.
- Fix broken `\left` and `\right` commands. #143
- Correct the symbol mapping for `\varphi`, `phi`, `\epsilon` and `\varepsilon`.


## 0.2.2

### Text Mode

- Add `\(\)` and `\[\]` support.
- Add `\footnote` and `\cite`.

### Fixes

- Remove duplicate keys for error when a dict has duplicate keys in Typst 0.11.
- Fix bracket/paren group parsing.
- Remove extra spacing for ceiling symbols.


## 0.2.1

- Remove unnecessary zws.


## 0.2.0

- Add more symbols for equations.
- Basic macro support.
- Basic text mode support.


## 0.1.0

- LaTeX support for Typst, powered by Rust and WASM. We can now render LaTeX equations in real-time in Typst.