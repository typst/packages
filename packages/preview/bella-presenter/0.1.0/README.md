# bella-presenter

Put animated GIFs and MP4 videos on your slides. The clips travel inside the PDF, and [bella-presenter](https://github.com/tschinz/bella-presenter) plays them right where you placed them. Every other PDF viewer shows a still picture instead, so the same file works everywhere.

![A slide with a local GIF, a GIF from the web, a local video and a video from the web, all playing](https://raw.githubusercontent.com/tschinz/bella-presenter/v0.7.5/img/screenrec-media.gif)

*Clips: [Caminandes 3: Llamigos](https://studio.blender.org/films/caminandes-3/) ([CC BY 4.0](https://creativecommons.org/licenses/by/4.0/)) and [Big Buck Bunny](https://peach.blender.org) ([CC BY 3.0](https://creativecommons.org/licenses/by/3.0/)), © Blender Foundation, shortened.*

It works with plain pages and with any slide package, such as Touying or Polylux.

## Quick start

```typ no-run
#import "@preview/bella-presenter:0.1.0": media, media-url

#set page(paper: "presentation-16-9")

= My animation

#media(path("clips/demo.gif"), width: 12cm, height: 6.75cm)
```

Compile the deck with Typst 0.15 or later and open the PDF in bella-presenter. The clip starts when its slide comes up.

Always wrap file names in `path("...")`. A package cannot read your files from a plain string, but it can read a `path`, which is resolved relative to the file you write it in.

## The presenter

[bella-presenter](https://bellatola.zahno.dev/en/bella-presenter/) is a free, open source PDF presenter for macOS, Windows and Linux. You see the current slide, the next one, your notes and a timer, while the audience sees only the slide. You can also draw on slides, use a laser pointer or a whiteboard, and show your webcam.

![Presenting a deck: slides change, notes and thumbnails follow, a drawing and the whiteboard appear](https://raw.githubusercontent.com/tschinz/bella-presenter/v0.7.5/img/screenrec-presentation.gif)

Download it from the [latest release](https://github.com/tschinz/bella-presenter/releases/latest). It opens any PDF; this package is only needed for clips.

## Kinds of media

### A local GIF

Other viewers show its first frame.

```typ no-run
#media(path("clips/demo.gif"), width: 12cm, height: 6.75cm)
```

### A local video

Give a video a `poster`, the picture that other viewers show. Without one they show a black box.

```typ no-run
#media(
  path("clips/demo.mp4"),
  width: 12cm,
  height: 6.75cm,
  poster: path("clips/demo-poster.png"),
)
```

Videos play with their sound. Add `muted: true` to silence one, or `autoplay: false` to keep the poster until you press `Space`.

### A GIF or video from the web

`media-url` embeds nothing. bella-presenter loads the clip when its slide is next or current, so you need to be online while presenting.

```typ
#import "@preview/bella-presenter:0.1.0": media-url

#media-url(
  "https://raw.githubusercontent.com/tschinz/bella-presenter/v0.7.5/examples/clips/llamigos-berry.gif",
  width: 8cm,
  height: 6cm,
)
```

The address must point at the file itself over HTTPS. YouTube serves no video file and cannot be used.

### Any content as the poster

```typ
#import "@preview/bella-presenter:0.1.0": media-url

#media-url(
  "https://test-videos.co.uk/vids/bigbuckbunny/mp4/h264/360/Big_Buck_Bunny_360_10s_1MB.mp4",
  width: 12cm,
  height: 6.75cm,
  poster: rect(width: 100%, height: 100%, fill: navy, align(
    center + horizon,
    text(fill: white)[Demo video],
  )),
)
```

## Options

`media(src, ..options)` takes a `path("...")` or bytes, `media-url(url, ..options)` a web address. Both have the same options, except that `name` is for `media` only.

| Option | Default | Meaning |
| --- | --- | --- |
| `width`, `height` | `100%` | Size of the box on the slide |
| `poster` | `none` | What other viewers show: an image as `path("...")` or bytes, or any content. `none` shows the first frame of a local GIF and a black box for everything else |
| `autoplay` | `true` | `false` shows the poster and waits for `Space` |
| `loop` | `true` | `false` stops on the last frame |
| `muted` | `false` | `true` silences the sound of a video |
| `fit` | `"contain"` | `"contain"` shows the whole clip, `"cover"` fills the box and crops the rest |
| `mime` | `auto` | Taken from the file extension; set `"image/gif"` or `"video/mp4"` if there is none |
| `name` | `auto` | File name inside the PDF; needed for bytes, and must differ between files |

## While presenting

- `Space` plays the clips that wait, and pauses all of them once they play. `R` starts them over.
- Clips stop when you leave the slide and start over when you come back.
- In a build (Touying's `#pause`), a clip plays from the step where it appears.

## Good to know

- **Formats:** GIF and H.264 MP4 with AAC sound. WebM is embedded, but bella-presenter does not play it and shows the poster. To convert a recording:

  ```bash
  ffmpeg -i recording.mov -c:v libx264 -crf 23 -pix_fmt yuv420p -c:a aac -movflags +faststart demo.mp4
  ```

- **Handouts:** `typst compile --input media=still deck.typ` keeps the still pictures and embeds no clips, for a small PDF.
- **How it works:** the clips and a list of their positions (`bella-media.json`) are ordinary PDF attachments. Another viewer could play them too.

## License

MIT, see [LICENSE](LICENSE). The film clips in the recordings are © Blender Foundation under the Creative Commons licenses named above; they are not part of the package.
