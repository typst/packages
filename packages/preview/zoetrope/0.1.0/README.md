# zoetrope

Videos, sounds and animated images in Typst documents with one simple call that works in Typst's HTML export and in a PDF. It allows adding video and audio to your HTML compiled documents without boilerplate if you also need to export to PDF. It also adds some extras like file embeds and allows outputs that use html.frame of paged content to use the linked/embedded video and audio. 

A "zoetrope" is the 19th-century drum that shows a strip of pictures as one moving picture, which is what a GIF is.

```typ
#import "@preview/zoetrope:0.1.0": audio, video

#video("demo.mp4", alt: "The robot walks")
#video("cat.gif", alt: "A cat on a keyboard")
#audio("intro.mp3", alt: "The opening theme")
```

In Typst's HTML export (`typst compile --features html --format html`) these are the browser's own `<video>`, `<img>` and `<audio>`, with its controls, so the keys and the screen reader work as they do on any page. In a PDF, which cannot hold a video, there is a poster: a still of the video.

The kind comes from the extension: video (mp4, m4v, webm, ogv, mov), image (gif, apng, webp, avif) and audio (mp3, m4a, aac, ogg, oga, opus, wav, flac). Specifying `kind: "video"`, `"image"`, `"audio"` is also possible.

Continue reading or take a look at the examples: [Typst Source](https://github.com/zral0kh/zoetrope/blob/v0.1.0/examples/media.typ), [HTML](https://github.com/zral0kh/zoetrope/blob/v0.1.0/examples/media.html), [PDF](https://github.com/zral0kh/zoetrope/blob/v0.1.0/examples/media.pdf).
The HTML document has embedded content but also media on the side at [`examples/media`](https://github.com/zral0kh/zoetrope/tree/v0.1.0/examples/media).

## How the file is included

By default the address you provide is read when the html loads, which means the html needs access to the content via the path/URL you specified.

```typ no-run
#video("talk/demo.mp4")
#video("https://example.org/cat.gif")
```

Given the file as `data`, `embed: true` puts it into the page as a `data:` address, which bakes the contents into the html as base64.

You can also embed the content into the document by passing it as `data` and setting `embed: true`.

```typ no-run
#let demo = read("demo.mp4", encoding: none)
#video("demo.mp4", data: demo, embed: true)
```

You may also specify multiple files via an array. This gives the browser several to choose from. The extra options passed like `data`, `embed` and the poster should be for the first element.

```typ no-run
#video(("demo.webm", "demo.mp4"))
```

### With bundle export

Typst's bundle export (`typst compile --features html,bundle --format bundle talk.typ out`) can output a folder with the page and extra files named via `asset`. The video can thus be added as a sibling to the html document without you copying it manually. Because `asset` goes outside of the `document` you have to write that yourself:

```typ no-run
#import "@preview/zoetrope:0.1.0": video

#document("index.html", title: "Talk")[
  #video("media/demo.mp4", alt: "The robot walks")
]

#asset("media/demo.mp4", read("media/demo.mp4", encoding: none))
```

This yields `out/index.html` and `out/media/demo.mp4`. An embedded video is 33% larger and once compressed not at all so bundles make sense if you want to keep the media separate or decompressed file size matters.

## The poster

A PDF shows a poster, and so does a viewer that draws pages as pictures (see the end).

- `poster: auto` (the default) is a still of the video, taken out of `data` at second `at`(default `0`). For a GIF, an APNG or a WebP given as `data` it is the first frame. Without `data`, or where the file cannot be read, it is a dark box with a play button.
- `poster: image("frame.png")` is a picture of your own.
- `poster: none` is the dark box.

Stills are taken from MP4 and MOV files with H.264. Another container or codec gives the dark box. `still(data, at: 2, width: 6cm)` gives the same still as an ordinary image, anywhere in a document.

In HTML the browser draws the first frame of a video by itself, so a poster is added to the `<video>` only where `at` is not `0`. To specify a custom poster on HTML videos, use`poster-src: "frame.png"` to name a picture (or a web address) for the browser's player instead. The `poster:` argument with an `image` does not work.

This package carries a wasm plugin: `zoetrope.wasm`, which handles the still generation and embedding, it may add to the compile time.

## Size and style

By default in HTML, the element is a plain `<video>`, `<audio>` or `<img>` with the class `zoetrope`, and it has no style unless `width`, `height`, `aspect` or `fit` are given, so the stylesheet of the page decides how it looks. In a PDF the defaults are:
- `width: 100%` - the whole line by default, 
- `height: auto` - which follows from 
- `aspect: 16/9` 
- `fit: "contain"` - you may also pass or `"cover"` where the video is cropped and scaled to fill the box.

Any other named argument is added as an attribute to the html element. For flags pass `true` or  `false`, and `class` and `style` are added to what zoetrope already sets.

```typ no-run
#video("demo.mp4", width: 12cm, id: "intro", class: "wide", crossorigin: "anonymous")
```

## Playing

| Option | Default | Meaning |
| --- | --- | --- |
| `controls` | `true` | The controls of the player. |
| `loop`, `muted`, `autoplay` | `false` | As in HTML; a GIF has none of them. |
| `playsinline` | `auto` | Plays where it is on a phone. Follows `autoplay`, which an iPhone does not start without it. |
| `preload` | `auto` | `"none"`, `"metadata"` or `"auto"` in which case the browser chooses. |
| `respect-motion` | `true` | `autoplay` gives way to `prefers-reduced-motion`. |
| `alt` | `none` | The label of a player for a screen reader, the `alt` of an image. |

A browser lets a video start by itself only without sound, so `autoplay` goes with `muted`. Where the reader has asked for less motion the video does not start (its controls are there), unless you explicitly set `respect-motion: false`. A GIF cannot be stopped by the page and plays regardless; use a looping, muted video where that matters.

## Captions and subtitles

`captions` become `track` elements. A string is the address of a WebVTT file, a dictionary has `src` and may have `lang`, `label`, `kind` and `default`. You may pass several via an array. Like videos, they are named by default, so the html needs access to the file.

```typ no-run
#video("demo.mp4", captions: (src: "de.vtt", lang: "de", label: "Deutsch", kind: "subtitles", default: true))
```

If the video is embedded you probably want the captions inside the page too. Pass the text of the file as `data` and it is embedded together with the video if `embed: true` is set, `src` is then only its name. Tracks without `data` stay named.

```typ no-run
#video("demo.mp4", data: demo, embed: true, captions: (src: "de.vtt", data: read("de.vtt"), lang: "de", label: "Deutsch"))
```

## For a viewer/package that draws pages as pictures

A package that turns pages into SVG pictures with `html.frame` cannot put a `<video>` into them, because the SVG is built from the paged export. Zoetrope draws a poster there just like in PDF export. To allow real media to appear in the HTML you need 3 things to work together:

1. `bind-overlays` replaces each poster with content you choose. In the example below that is a link whose address holds the element as JSON.
2. `get-assets` returns the embedded files. To include them, write them into the HTML as `<template>` elements.
3. Custom JavaScript in the page. It finds the link anchors the `bind` leaves in the SVG, builds the real `<video>`, `<img>` or `<audio>` from the JSON, places it over the poster, and loads embedded files from their templates. touying-html does this for each of its slides.

```typ no-run
#import "@preview/zoetrope:0.1.0": video, bind-overlays, get-assets

// A simplified example page: two media, one of them embedded in the document.
#let page-body = {
  video("media/intro.mp4", embed: true, data: read("media/intro.mp4", encoding: none), at: 1, alt: "The robot walks")
  video("media/cat.gif", alt: "A cat on a keyboard")
}

// Each poster becomes a link. Its address is the element that belongs over it, as JSON.
// JS you include then decodes the address with decodeURIComponent, thus every "%" in the JSON (the style of each element says `width:100%`) needs to be rewritten as "%25".
#let bind(body) = bind-overlays(body, (overlay, box) => {
  let address = json.encode(overlay).replace("%", "%25")
  link("my-viewer:" + address, box)
})

// The files that the elements name, once each, as templates that the JS reads by key.
#let embedded-files() = for asset in get-assets() {
  html.elem("template", attrs: (data-asset: asset.key, data-mime: asset.mime), asset.base64)
}

// In HTML the pictures of the pages carry the links and the
// body holds the files; in a PDF the posters are only the stills, which is all a PDF can show.
#context if target() == "html" {
  html.elem("body", {
    html.frame(bind(page-body))
    embedded-files()
  })
} else {
  bind(page-body)
}
```

### How the bindings work

1. zoetrope marks each video or image in a paged export as a poster, labelled `<html-overlay>`. The box holds the element's description, `(tag, attrs, asset, children)`, as metadata.
2. `bind-overlays(body, bind)` replaces every poster in `body` with what the callback `bind` returns. The example returns a link whose address is the element as JSON. The name `my-viewer:` is a prefix your JavaScript should look for, so pick your own.
3. `html.frame` keeps the link as an `<a>` element in the SVG picture of the page.
4. The JavaScript you include must then:
   - find each `<a>` whose `href` starts with the prefix, and read the JSON after it;
   - remove the `<a>` and place the element from the JSON (`tag` and `attrs`) at the position and size of the poster;
   - for a `src` of the form `asset:KEY`, find the `<template data-asset="KEY">`, decode its base64 text and give the element a blob URL made from the bytes as its `src`;
   - remove the element again when its page is no longer shown.

The address is percent-escaped because the JavaScript decodes it with `decodeURIComponent`, and every element's style contains `100%`, which would otherwise break the decoding.

For a more detailed example, take a look at touying-html. `src/frontend.typ` binds each slide's body, `src/shell.typ` writes the templates once, and `viewer/src/deck.js` and `viewer/src/overlay.js` do the JavaScript steps.

`respect-motion` is not an HTML attribute, so the JavaScript must not copy it onto the element. You need to read it from the JSON, next to `attrs`. If the element has `autoplay` and `respect-motion` is not `false`, the JavaScript should remove `autoplay` when the reader asks for less motion (`prefers-reduced-motion: reduce`). With `respect-motion: false` the media should start as `autoplay` says.

`children` holds the `<track>` elements of the captions. The JavaScript needs to append them inside the media element before it puts the element into the page.


## License

zoetrope is MIT licensed ([LICENSE](LICENSE)). The wasm plugin is built from Rust crates that bring their own permissive licenses, among them the MIT/Apache H.264 decoder `rust_h264`. Their notices are in [THIRD-PARTY-LICENSES](THIRD-PARTY-LICENSES).
