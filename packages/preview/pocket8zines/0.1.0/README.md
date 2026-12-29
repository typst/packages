# pocket8zines

![pocket 8 zines banner](banner/banner.svg)

_Create tiny 8‑page zines from a single sheet of paper._

Inspired by [this blog post](https://krthr.co/paper-folds-and-whats-new-in-fanzines-app/)
and consecutively discovering [Pocketmod](https://pocketmod.com/),
I got inspired to build this package that does the layout for you.

---

- **Utilizes normal Typst pagination**
  _Text can flow from one page to another._
- **Allows combined pages**
  _Your cover art, table, or centerfold can run uninterrupted without complicated workarounds._
- **Renders different layouts**
  _Portrait and landscape is just as easy as right–to–left._

---

You can use this package in three ways:

- Use `template` to create your zine similarly to any other Typst document. [_Learn more &rarr;_](#using-template)
- Use `preview` to lay out zines from prepared PDF documents. [_Learn more &rarr;_](#using-preview)
- Use `zine` to create zines by passing zine pages directly. [_Learn more &rarr;_](#using-zine)

Get started with:

```sh
typst init @preview/pocket8zines:0.1.0
```

Or begin with this example `template` usage:

<!-- TEST: readme-examples/introduction -->
```typ
#import "@preview/pocket8zines:0.1.0": template

#set page(margin: 10mm, flipped: true) // Set up combined page.

#show: template(
  // pdf: path("main.pdf"),
)

#set page(margin: 5mm) // Set up individual pages.

// Write your document content here as you normally would.
```

1. Continue writing your document content as you normally would.
2. Compile to `main.pdf`.
   _If you're on the Typst app, you'll have to upload the PDF to the project files every time._
3. Uncomment `pdf: path("main.pdf")`.
4. Compile again to `main.pdf`.
5. Your laid out zine is on the first page of the PDF.

You can keep making edits. Just remember to compile to PDF twice after any edits.
[_Building zines &rarr;_](#building-zines)

Print the first page of the compiled PDF and fold it like so:

![Fold paper in half, short side towards short side. Fold it once again in the same direction. Now fold the whole thing in the other direction. Unfold. You should have the original paper with creases revealing eight panels of equal size. Push the short sides of the paper towards one another to form a peak from the middle four panels. Flatten the sides of the peak together perpendicular to the side panels to form an upside down letter T silhouette. Cut along the crease running through the middle of the peak. Prefer to cut slightly further into the side panels, rather than stopping short. You should now have upside down T with two independent peaks. Pull these peaks apart along their ridge and fold the side panels together at the long center crease to form a tall plus shape (when viewed from the top). Fold the arms of the plus together around its center to form the booklet.](guide/guide.svg)

**TIP:** Glue together to prevent the zine from unfolding and to make the pages feel more sturdy.

## Table of contents

- Usage
  - [Using `template`](#using-template)
  - [Using `preview`](#using-preview)
  - [Using `zine`](#using-zine)
  - [Configuring zines](#configuring-zines)
  - [Building zines](#building-zines)
- [Package development](#package-development)

## Usage

### Using `template`

Using `template` allows you to create zines as you normally would any other Typst document.

_See [`examples/template.typ`](examples/template.typ)._

Invoking `#show: template()` in a document creates a page where the zine will be laid out
and sets up the following pages to have the correct size of one zine panel.
Compile that document to a PDF file, pass its path to `#show: template(pdf: path("the-file.pdf"))`
and compile again to get a PDF with the laid out zine.
[_Configuring zines &rarr;_](#configuring-zines)

<!-- TEST: readme-examples/template1 -->
```typ
#import "@preview/pocket8zines:0.1.0": template

#set page(margin: 10mm, flipped: true) // Set up combined page.

#show: template(
  // pdf: "main.pdf", // Uncomment this line after building the PDF.
)

#set page() // Set up individual pages.

// Write your document content here as you normally would.
```

You can create single‑page covers or centerfolds by setting up custom page size.
You can use `panel-size()` for that.

<!-- TEST: readme-examples/template2 -->
```typ
#import "@preview/pocket8zines:0.1.0": panel-size

#context page(width: panel-size().width * 2)[
  CENTERFOLD
]
```

### Using `preview`

Use `preview` to lay out existing PDF documents as zines.

Pass path to your PDF file in `preview(pdf: path("the-file.pdf"))`
or specify how to treat the document by passing a dictionary.
[_Configuring zines &rarr;_](#configuring-zines)

<!-- TEST: readme-examples/preview1 -->
```typ no-run
#import "@preview/pocket8zines:0.1.0": preview

#set page(margin: 10mm, flipped: true)

#preview(
  pdf: (
    path: path("document.pdf"),
    start: 1,
    fit: "contain",
  ),
)
```

### Using `zine`

Using `zine` lets you pass content positionally to create your zine.

_See [`examples/zine.typ`](examples/zine.typ)._

By default content will be wrapped in panel‑sized boxes.
If you specify `freeform: true`, you can pass arbitrarily sized content,
that will be laid out one next to another according to `direction` until the panels are filled.
[_Configuring zines &rarr;_](#configuring-zines)

<!-- TEST: readme-examples/zine1 -->
```typ
#import "@preview/pocket8zines:0.1.0": zine

#set page(margin: 10mm, flipped: true)

#zine(
  [FRONT],
  [1],
  [2],
)
```

### Configuring zines

#### `pdf`

Components that take `pdf` as an argument lay out your PDF file as a zine.
Files must be passed with a `path` constructor like `path("path-to-file.pdf")`.
The file must exist or build will fail.
By default path is `none` which will render layout hints.

You can also pass a `dictionary` with keys:

- `path` The path to your PDF file as described above.
- `fit` How to fit the pages to panels (`"contain"`, `"cover"`, `"stretch"`).
  The default `none` uses inherent page sizes.
- `start` The 1‑indexed PDF page to lay out first.
  The default `auto` will set this to either 2 or 3 if `strokes-back` is `true`.
- `pages` The number of pages to lay out.
  The default `auto` will try to get the number of pages in the PDF file
  and attempt to fill the zine panels.

#### `direction`

By default pages are laid out left to right and spine is on the left side.
Pass `ltr`, `rtl`, `ttb`, or `btt` to control the layout direction.
Horizontal axis directions are for portrait zines, vertical axis for landscape ones.
The start side of the direction is where the spine will be when looking at the front cover.

_See [`examples/landscape.typ`](examples/landscape.typ)._

#### `flip`

The folded page edge is by default on the top side for portrait zines
and on the right side for landscape ones.
This can be changed by passing `true`.

#### `start-at`

Offset where the layout starts.
Default `0` starts the layout from the front cover page.
If you want a continuous cover art (back + front),
you can pass `start-at: -1` to start the layout on the back cover page.

#### `stroke`

Pass `stroke` type value to set all strokes or pass a `dictionary` with any of:

- `trim` The stroke around the zine just inside the page margins.
- `fold` The three short fold lines.
- `centerline` The one long fold line.
- `cut` The part of centerline that you need to cut while folding.
- `rest` The default for any strokes that you didn't specify.

_See [`examples/strokes.typ`](examples/strokes.typ)._

#### `strokes-back`

Pass `true` to place strokes on a separate page for two‑sided printing
to hide them on the back side.

### Building zines

Typical `template` usage expects that you compile your document to PDF
and feed the result back to the function.
This recursive nature of things means the document you actually want with the laid out zine
is always lagging one compilation behind the content itself.
After making any changes you need to build the document twice.
Once to render the content pages and again to lay out the zine from the PDF pages.

The PDF file must exist or the build will fail,
but the file can be completely empty (does not need to be a valid PDF for the build to succeed).
It is possible to build a zine from scratch without any interventions with:

```sh
touch main.pdf
typst compile main.typ main.pdf
typst compile main.typ main.pdf
```

## Package development

[Authoring Typst packages](https://github.com/typst/packages/tree/main)

### Tools

- [Nix](https://nixos.org/) development Flake `flake.nix` (run `nix develop` to activate)
- [just](https://github.com/casey/just) as a command runner (run `just` to see what's available)
- [Oxipng](https://github.com/oxipng/oxipng) for optimizing template thumbnail file size
- [Typst package check](https://github.com/typst/package-check) for typical package issues checking
- [Tytanic](https://github.com/typst-community/tytanic) for package tests
- [typstyle](https://github.com/typstyle-rs/typstyle) for formatting
- [Tinymist](https://github.com/Myriad-Dreamin/tinymist) as language server for development
  and for doc comment conventions
- [CSpell](https://github.com/streetsidesoftware/cspell) for spellchecking
- [tomlq](https://github.com/cryptaliagy/tomlq) to read information from `typst.toml` in commands
