# Open-science icons for Typst

SVG icons for open-science articles

## Usage

```typst
#import "@preview/scienceicons:0.2.0": open-access-icon

This article is Open Access #open-access-icon(color: orange, height: 1.1em, baseline: 20%)
```

![The sentence "This article is Open Access" followed by an orange open access icon](https://github.com/continuous-foundation/scienceicons/blob/0df607fdb8a6fdd0fadc40722d2f191dd73ce51f/typst/docs/example.png?raw=true)

## Arguments

The arguments for each icon are:

- `color`: A typst color, `red`, `red.darken(20%)`, `color(#FF0000)`, etc. Default is `black`.
- `height`: The height of the icon, by default this is slightly larger than the text height at `1.1em`
- `baseline`: Change the baseline of the box surrounding the icon, moving the icon up and down. Default is `13.5%`.

Additionally the raw SVG text for each icon can be found by replacing `Icon` with `Svg`.

## List of Icons

- arxiv-icon
- binder-icon
- bluesky-icon
- cc-by-icon
- cc-nc-icon
- cc-nd-icon
- cc-sa-icon
- cc-zero-icon
- cc-icon
- curvenote-icon
- discord-icon
- discourse-icon
- email-icon
- github-icon
- jupyter-book-icon
- jupyter-text-icon
- jupyter-icon
- linkedin-icon
- mastodon-icon
- myst-icon
- open-access-icon
- orcid-icon
- oshw-icon
- osi-icon
- ror-icon
- semble-icon
- slack-icon
- twitter-icon
- website-icon
- x-icon
- youtube-icon

## See All Icons

You can browse and see all icons here:

https://github.com/continuous-foundation/scienceicons/tree/0df607fdb8a6fdd0fadc40722d2f191dd73ce51f/typst/docs/scienceicons.pdf

![A table of every icon in the package with its function name](https://github.com/continuous-foundation/scienceicons/blob/0df607fdb8a6fdd0fadc40722d2f191dd73ce51f/typst/docs/icons.png?raw=true)

## Contributing

To add or request an icon to be added to this package see: \
https://github.com/continuous-foundation/scienceicons
