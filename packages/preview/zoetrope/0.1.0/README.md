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

A package that turns pages into pictures via html.frame cannot make a `<video>` in them. zoetrope marks each poster with the label `<html-overlay>`, and the metadata in the box says which element belongs over it. A viewer can bind to this with two functions and get access to the elements (e.g. touying-html puts it over the slide).

```typ no-run
#import "@preview/zoetrope:0.1.0": bind-overlays, get-assets

// Every poster gets a link whose address says what element belongs over it.
#bind-overlays(body, (overlay, box) => link("my-viewer:" + json.encode(overlay), box))

// Where the whole document can be queried: the embedded files, once each.
#for asset in get-assets() [#asset.key (#asset.mime): #asset.base64.len() characters of base64]
```

`overlay` is `(tag, attrs, children)`: the element as `html.elem` takes it, with the `track` elements as `children` where there are captions (none otherwise). Where a file is in the page, its `attrs.src` is `"asset:"` and a key, and `get-assets` gives `(key, mime, base64)` for it. A viewer plays the first file of a list, and may leave the captions out. `respect-motion` is in the description too, for the viewer to honour.


## License

zoetrope is MIT licensed ([LICENSE](LICENSE)). The wasm plugin is built from Rust crates that bring their own permissive licenses, among them the MIT/Apache H.264 decoder `rust_h264`. Their notices are in [THIRD-PARTY-LICENSES](THIRD-PARTY-LICENSES).
