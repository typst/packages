# wasla

Link to addresses whose domain name is written in Arabic, Cyrillic, Greek, Chinese or any
other script, so that the link works from every PDF reader.

```typ
#import "@preview/wasla:0.1.0": idn-link

Our site is #idn-link("موقع.مصر"), and our address is #idn-link("info@موقع.مصر").
```

![Three addresses in Arabic, German and Russian, each with the ASCII form its link holds](docs/example.png)

The [source of this picture](docs/example.typ).

A link in a PDF can hold ASCII only. A name such as `موقع.مصر` has to be written there as
`xn--4gbrim.xn--wgbh1c`, which is its Punycode, and the rest of the address as `%XX`. The
package shows the address as people write it and puts the ASCII form in the link. It is
written in Typst alone, without a plugin.

The name is the Arabic word for a link, وصلة.

## Links that are in the document already

```typ
#import "@preview/wasla:0.1.0": idn-target
#show link: idn-target

#link("https://موقع.مصر/من-نحن")[About us]
```

Links in ASCII, telephone numbers and links inside the document are left as they are.

## Functions

### `idn-link`

Writes an address and links to its ASCII form.

- `address`: `str`. A web address or an email address, with or without `https://` or `mailto:`.
- `body`: `auto` or `content`. What to show in place of the address.
- `show-as`: `"typed"` (default), `"ascii"` or `"both"`. For print, `"both"` helps a reader
  whose keyboard cannot write the name.
- `scheme`: `str`, default `"https"`. What to put before a web address that has none.

```typ
#import "@preview/wasla:0.1.0": idn-link

#idn-link("https://bücher.example/über-uns", show-as: "both")
#idn-link("موقع.مصر", body: [our website])
```

### `idn-url`

Gives the whole address in ASCII as a `str`, for a QR code or another package. It takes
`address` and `scheme`.

### `to-ascii` and `to-unicode`

Convert a domain name alone, in either direction.

```typ
#import "@preview/wasla:0.1.0": to-ascii, to-unicode

#to-ascii("президент.рф") \
#to-unicode("xn--d1abbgf6aiiy.xn--p1ai")
```

A name that cannot exist stops the document with an error that says why: an empty part, a
space, a hyphen at the end of a part, or a part longer than 63 letters.

## What it does not check

Every registry decides which letters it sells, so a name that converts may still be one
that nobody can register. The package does not look names up.

## Other packages

[lure](https://typst.app/universe/package/lure) reads and normalizes any web address after
the WHATWG standard, names in other scripts included, with a WebAssembly plugin. This
package is smaller and is about such names: email addresses, one name alone in either
direction, both forms side by side for print, and the rule for links that are there already.

## Tests

The results are compared with the Punycode of Python for 400 names made at random, and the
links are read back from a finished PDF, with Typst 0.14.0, 0.14.2 and 0.15.1. In a clone of
[the repository](https://github.com/arabyhost/typst-wasla), run `bash tests/run.sh`.

The [Punycode converter](https://arabyhost.com/en/tools/punycode-converter/) does the same
for one name in the browser. For LaTeX there is
[idnlink](https://github.com/arabyhost/idnlink).

## Licence

MIT. Copyright 2026 ArabyHost. Written with the help of an AI assistant (Claude).
