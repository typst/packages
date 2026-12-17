#import "../imports.typ": *
#import "../template.typ": raw-block

= Installation

#set raw(lang: none)

== Via Typst Universe

1. Insert the Typst Universe import statement

#raw-block(```typst
#import "@preview/alertoni:<package-version>" as at
```)

== Via Local Namespace

1. Download the latest release from the Codeberg repository:\ https://codeberg.org/joelvonrotz/typst-alertoni/releases

2. Unzip it into your typst `local` namespace folder.\
  - Check out https://github.com/typst/packages#local-packages for the specifics.
  - The `typst.toml` should be in `.../packages/local/alertoni/<package-version>/`!

1. In your Typst document, insert the import statement:

#raw-block(```typst
#import "@local/alertoni:<package-version>" as at
```)

== Via Filesystem


1. Download the latest release from the Codeberg repository:\ https://codeberg.org/joelvonrotz/typst-alertoni/releases

2. Unzip it somewhere in your project and load it
#raw-block(```typst
#import "./path/to/alertoni/exports.typ" as at
```)