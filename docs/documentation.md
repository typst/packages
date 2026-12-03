# Writing package documentation

Packages must contain a `README.md` file documenting (at least briefly) what the
package does and all definitions intended for usage by downstream users. Also
consider running [`typos`][typos] through your package before release.

## Examples

Examples in the README should show how to use the package through a `@preview`
import. Any fenced markdown code block with the language `typst`, `typ`,
`typc`, `typm`, or no language tag at all, will be compiled and checked:
````md
```typ
#import "@preview/my-package:1.0.0"

#my-package.my-function()
```
````

In cases where the example doesn't compile, or can't even be parsed as valid
Typst, the code blocks can be annotated with a `no-run` or `ignore` attribute,
which will instruct the [package-check][typstd-package-check] to ignore errors.

If `no-run` is specified, syntax errors will still be reported, but the code
won't be compiled:
````md
```typm no-run
unknown-function()
```
````

If `ignore` is specified, the block will still receive syntax highlighting, but
all errors will be ignored:
````md
```typc ignore
show: template.with(
  title: ...
)
```
````

## Linking resources

More complete documentation (usually written in Markdown, or in a PDF generated
from a Typst file) can be linked from this README. In general there are two
options for linking these resources:

If resources are present in this repository, you should link them locally. For
example like this: `[manual.pdf](docs/manual.pdf)`. Most of these files should
be excluded in your [manifest], see [what to exclude].

If the resources are stored elsewhere, you can link to their URL as usual. When
linking to files from another git repository, you should link to a specific tag
or revision, instead of the default branch. This will ensure that the linked
resources always match the correct version of the package. So prefer linking to
the first URL instead of the second one:
1. `https://github.com/micheledusi/Deckz/blob/v0.3.0/docs/manual-deckz.pdf`
2. `https://github.com/micheledusi/Deckz/blob/main/docs/manual-deckz.pdf`

If your package has a dedicated documentation website, it can be linked in the
README, but also via the `homepage` field of your [manifest].

## Alternative descriptions for images

Images linked in your readme should have an alternative description to make
them accessible to everyone. Here is an example of an image with an alternative
description that uses the markdown syntax:

```md
![Heron in flight with feet and wings spread](heron.jpg)
```

And this is the same image using embedded HTML:

```html
<img alt="Heron in flight with feet and wings spread" src="heron.jpg">
```

## Differences from standard Markdown

Typst Universe processes your package README before displaying it,
in ways that differ from standard Markdown and from what GitHub or other
Git forges do. Here is what you need to know to make sure your README
will be displayed as expected.

The most visible processing that is done is to remove top-level headings: a web
page should only have a single `<h1>` tag for accessibility and SEO reasons, and
Typst Universe already shows the name of the package in such a heading.

Also note that some Markdown extensions that are present on GitHub, like
[alert blocks], [emoji shortcodes], or [task lists] are not available on
Typst Universe.

## Theme-responsive images

You can include images that will work with both light and dark theme in your README
using the following snippet:

```html
<picture>
  <source media="(prefers-color-scheme: dark)" srcset="example-dark.png">
  <img alt="Example output" src="example-light.png">
</picture>
```

[typos]: https://github.com/crate-ci/typos
[manifest]: manifest.md
[what to exclude]: tips.md#what-to-commit-what-to-exclude
[alert blocks]: https://docs.github.com/en/get-started/writing-on-github/getting-started-with-writing-and-formatting-on-github/basic-writing-and-formatting-syntax#alerts
[emoji shortcodes]: https://docs.github.com/en/get-started/writing-on-github/getting-started-with-writing-and-formatting-on-github/basic-writing-and-formatting-syntax#using-emojis
[task lists]: https://docs.github.com/en/get-started/writing-on-github/getting-started-with-writing-and-formatting-on-github/basic-writing-and-formatting-syntax#task-lists
[typst-package-check]: https://github.com/typst/package-check
