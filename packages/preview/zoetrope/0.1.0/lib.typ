// zoetrope: videos, animated images and sounds in Typst documents.
//
// In Typst's own HTML export they are the browser's own `<video>`, `<audio>` and `<img>`. Anywhere
// else (a PDF, or the frame that a slide viewer draws) there is a poster instead, a still that
// zoetrope takes out of the video itself when it is given the file. The poster sits in a box with
// the label `<html-overlay>` and the description of the element that belongs there as its
// metadata, so that a viewer that shows pages as pictures (touying-html, reveal.js) can put the
// element over the poster. Nothing here depends on one of them.

#let wasm = plugin("zoetrope.wasm")

/// The label of the box that holds a poster, whose first child is the metadata
/// `(tag, attrs, asset, children)`: the element to put over the box, as `html.elem` takes it, the file
/// that `attrs.src` names if it is in the page (`asset: (key, mime, base64)`, with `src` the key
/// after `asset:`), and the `track` elements that belong inside it, if there are any (`children`). It is an open convention that a viewer binds to with `bind-overlays` and
/// `get-assets` below, which are all that a package that draws pages as pictures needs of zoetrope.
#let overlay-label = <html-overlay>

/// The description of the element that belongs over a box with the label `overlay-label`, as it was
/// made: `(tag, attrs, asset, children)`, the last two only where there is a file to put into the page
/// or there are captions.
///
/// - box (content): The box that the label is on, as a show rule gets it.
///
/// -> dictionary
#let get-overlay(box) = {
  let parts = if box.body.has("children") { box.body.children } else {
    (box.body,)
  }
  parts.first().value
}

/// Lets a viewer put its own mark on every poster of a document: calls `bind(overlay, box)` for each
/// box with the label `overlay-label`, where `overlay` is `(tag, attrs, children)` (the element to put over the
/// box, with `src` of a file that is in the page as `asset:` and a key; the file itself is left out,
/// `get-assets` has it once for the whole document) and `box` is the poster. What `bind` returns
/// replaces the box, so it holds the box in whatever way the viewer finds it again, for instance as the
/// body of a link whose address describes the element.
///
/// - body (content): What the posters are in, such as the body of a page.
/// - bind (function): `(overlay, box) => content`.
///
/// -> content
#let bind-overlays(body, bind) = {
  show overlay-label: it => {
    let overlay = get-overlay(it)
    let _ = overlay.remove("asset", default: none)
    bind(overlay, it)
  }
  body
}

/// The files that the elements of the document want in the page (those made with `embed: true`),
/// once each however many boxes show them: `(key, mime, base64)`, where the key is what `src` names
/// after `asset:`. Called where the whole document can be queried, such as the shell of a viewer.
///
/// -> array
#let get-assets() = {
  let seen = ()
  let assets = ()
  for item in query(overlay-label) {
    let asset = get-overlay(item).at("asset", default: none)
    if asset == none or asset.key in seen { continue }
    seen.push(asset.key)
    assets.push(asset)
  }
  assets
}

#let kinds = (
  video: (
    mp4: "video/mp4",
    m4v: "video/mp4",
    webm: "video/webm",
    ogv: "video/ogg",
    mov: "video/quicktime",
  ),
  image: (
    gif: "image/gif",
    apng: "image/apng",
    webp: "image/webp",
    avif: "image/avif",
  ),
  audio: (
    mp3: "audio/mpeg",
    m4a: "audio/mp4",
    aac: "audio/aac",
    ogg: "audio/ogg",
    oga: "audio/ogg",
    opus: "audio/ogg",
    wav: "audio/wav",
    flac: "audio/flac",
  ),
)

#let tags = (video: "video", audio: "audio", image: "img")

#let track-kinds = (
  "captions",
  "subtitles",
  "descriptions",
  "chapters",
  "metadata",
)

/// Whether the browser's player is told once per document to leave `autoplay` alone for a reader who asks for less
/// motion. The script is in the page once, however many videos there are.
#let motion-script = state("zoetrope-motion-script", false)

/// The extension of an address or a path, in lower case (the part after a query is ignored).
#let get-extension(src) = lower(
  src.split("?").first().split("#").first().split(".").last(),
)

/// What kind of media an address is, from its extension.
///
/// - src (str): A web address or a path.
///
/// -> str
#let get-kind(src) = {
  let extension = get-extension(src)
  for (kind, extensions) in kinds {
    if extension in extensions { return kind }
  }
  panic(
    "zoetrope cannot tell what "
      + repr(src)
      + " is; name the kind: `kind: \"video\"`, `\"image\"` or `\"audio\"`.",
  )
}

/// The bytes as the address of a file that is in the page.
#let get-data-address(mime, data) = (
  "data:" + mime + ";base64," + str(wasm.base64(data))
)

/// The PNG of the frame of a video, or `none` where the plugin cannot read the file (it takes MP4 and MOV
/// with H.264 and nothing else, and a file it cannot read must not stop the document).
#let get-still(data, at) = {
  let png = wasm.poster(data, bytes(str(calc.round(at * 1000))))
  if png.len() == 0 { none } else { png }
}

/// The tracks of captions as the attributes of their `track` elements.
///
/// - captions (none, str, dictionary, array): One track or several. A string is the address of a WebVTT file of
///   captions; a dictionary has `src`, and may have `lang`, `label`, `kind`, `default` and `data` (the text of the file).
/// - embed (bool): Whether the tracks that have `data` are put into the page as a `data:` address in place of `src`.
///
/// -> array
#let get-tracks(captions, embed: false) = {
  let list = if type(captions) == array { captions } else { (captions,) }
  list
    .filter(item => item != none)
    .map(item => {
      let track = if type(item) == str { (src: item) } else { item }
      let kind = track.at("kind", default: "captions")
      assert(
        kind in track-kinds,
        message: "the kind of a track is one of "
          + track-kinds.join(", ")
          + ".",
      )
      assert(
        kind != "subtitles" or "lang" in track,
        message: "subtitles name their language: `lang: \"de\"`.",
      )
      let source = if embed and "data" in track {
        get-data-address("text/vtt", bytes(track.data))
      } else { track.src }
      let attrs = (kind: kind, src: source)
      if "lang" in track { attrs.insert("srclang", track.lang) }
      if "label" in track { attrs.insert("label", track.label) }
      if track.at("default", default: false) { attrs.insert("default", "") }
      attrs
    })
}

/// A still of a video, as an image: the frame that is shown `at` seconds into it, or the last
/// if it is shorter. Only MP4 (and MOV) with H.264 is understood, which is decoded in a plugin of
/// zoetrope, so a large frame takes a moment.
///
/// - data (bytes): The file, as `read("demo.mp4", encoding: none)`.
/// - at (int, float): The time in seconds. Default is `0`.
/// - ..args (arguments): Those of `image`, as `width`.
///
/// -> content
#let still(data, at: 0, ..args) = {
  let png = get-still(data, at)
  assert(
    png != none,
    message: "zoetrope can take a still only from an MP4 or MOV with H.264; give a poster for this file.",
  )
  image(png, ..args)
}

/// A bar with a play button, for a sound.
#let blank-sound(width, height) = box(
  width: width,
  height: height,
  fill: luma(24),
  radius: height / 2,
  {
    align(left + horizon, pad(left: height * 0.4, polygon(
      fill: white.transparentize(30%),
      (0pt, 0pt),
      (0pt, height * 0.4),
      (height * 0.35, height * 0.2),
    )))
  },
)

/// The picture of a play button on a dark rectangle, which stands in where nothing else is known.
#let blank-poster(width, height) = box(
  width: width,
  height: height,
  fill: luma(24),
  {
    align(center + horizon, polygon(
      fill: white.transparentize(30%),
      (0pt, 0pt),
      (0pt, 2.4em),
      (2.1em, 1.2em),
    ))
  },
)

/// A video, an animated image or a sound.
///
/// In Typst's HTML export it is the browser's own `<video>`, `<audio>` or `<img>`, with its
/// controls, so the keys and the screen reader work as they do for any page. Anywhere else it is
/// the poster. A local file is named by the page, so it has to be found next to it when that is
/// opened, unless `embed` puts it into the page. A web address is left to the browser.
///
/// The element carries the class `zoetrope` and no style of its own unless `width`, `height`, `aspect` or
/// `fit` are given, so the stylesheet of the page decides how it looks. Any other named argument is an
/// attribute of the element (`id: "intro"`, `class: "wide"`, `crossorigin: "anonymous"`; `true` is the bare
/// attribute, `false` leaves it out).
///
/// - src (str, array): A web address, or the path of a file, relative to the page that is shown. An array
///   of them gives the browser several files to choose from (`("demo.webm", "demo.mp4")`); `data`, `embed`
///   and the poster are for the first, and a viewer that draws pages plays the first only.
/// - data (none, bytes): The file itself, as `read("demo.mp4", encoding: none)`. It is what a
///   poster is taken from, and what `embed` puts into the page. Default is `none`.
/// - embed (bool): Whether the file is put into the page, as a `data:` address, which makes the
///   page a third larger than the file (more with a viewer that keeps the pages apart) and needs
///   `data`. Default is `false`.
/// - poster (auto, none, content): What a PDF, and a viewer that shows pages, show: an `image`
///   that you made (its path is relative to your file, so `image("frame.png")` is yours to give),
///   `none` for a dark box with a play button, or `auto`, which takes a still of the video out of
///   `data` where there is one that can be read (the first frame of a GIF, an APNG or a WebP too), and is the dark box
///   where there is not. Default is `auto`.
/// - poster-src (none, str): The poster for the browser's own player, as an address: a web address or the path of
///   a picture next to the page (it is named, not read). Without it a video with an automatic poster
///   shows that one, but only where `at` is not `0`: the browser draws the first frame by itself. Default is `none`.
/// - at (int, float): The second of the video that the automatic poster is taken at. Default is `0`.
/// - width (auto, length, ratio): The width. Default is `auto`: the whole line in a PDF, and for a browser
///   whatever its page says.
/// - height (auto, length): The height. Default is `auto`, which is the width by `aspect`.
/// - aspect (auto, int, float): Width over height, for a height that is `auto`. Default is `auto`: `16 / 9` in a PDF,
///   and for a browser whatever its page says.
/// - fit (auto, str): `"contain"` or `"cover"`, how it fills the box. Default is `auto`: `"contain"` in a PDF, and for
///   a browser whatever its page says.
/// - kind (auto, str): `"video"`, `"image"` or `"audio"`. Default is `auto`, from the extension.
/// - loop (bool): Whether it starts again at the end. Default is `false`.
/// - muted (bool): Whether the sound is off. Default is `false`; a GIF has none.
/// - autoplay (bool): Whether it starts when it is shown (a browser lets it with no sound only,
///   or after a key press). Default is `false`.
/// - playsinline (auto, bool): Whether a video plays where it is on a phone and not in a screen of its own; an
///   autoplaying video does not start on an iPhone without it. Default is `auto`, which is the value of `autoplay`.
/// - preload (auto, str): `"none"`, `"metadata"` or `"auto"`, how much the browser loads before it is played.
///   Default is `auto`, which leaves the choice to the browser.
/// - respect-motion (bool): Whether `autoplay` gives way to the wish of the reader for less motion (`prefers-reduced-motion`): then the
///   video does not start by itself (its controls are still there) and a viewer that has a switch for the motion does the same. An animated
///   image (a GIF) cannot be stopped by the page, so it plays regardless: use a video where this matters. Default is `true`.
/// - controls (bool): Whether the player shows its controls. Default is `true`.
/// - captions (none, str, dictionary, array): Captions or subtitles of a video or a sound, as `track` elements: the
///   address of a WebVTT file, or `(src: "de.vtt", lang: "de", label: "Deutsch", kind: "subtitles", default: true)`,
///   or an array of them. The file is named, not read, unless the dictionary has its text as `data`
///   (`data: read("de.vtt")`) and `embed` is `true`: then it is put into the page, and `src` is only its name. A PDF
///   has no use for them, and a viewer that draws pages may leave them out. Default is `()`.
/// - alt (none, str): What it shows or says, for those who cannot see it: the label of the player
///   for a screen reader, the `alt` of an image. Default is `none`.
///
/// -> content
#let video(
  src,
  data: none,
  embed: false,
  poster: auto,
  poster-src: none,
  at: 0,
  width: auto,
  height: auto,
  aspect: auto,
  fit: auto,
  kind: auto,
  loop: false,
  muted: false,
  autoplay: false,
  playsinline: auto,
  preload: auto,
  respect-motion: true,
  controls: true,
  captions: (),
  alt: none,
  ..html-attrs,
) = {
  assert(
    html-attrs.pos().len() == 0,
    message: "give the options of a video by name.",
  )
  let sources = if type(src) == array { src } else { (src,) }
  assert(sources.len() > 0, message: "a video needs a file or an address.")
  let main = sources.first()
  let kind = if kind == auto { get-kind(main) } else { kind }
  let tracks = get-tracks(captions, embed: embed)
  assert(kind in kinds, message: "kind is \"video\", \"image\" or \"audio\".")
  assert(
    kind != "image" or (sources.len() == 1 and tracks.len() == 0),
    message: "an image has one file and no captions.",
  )
  assert(
    fit in (auto, "contain", "cover"),
    message: "fit is \"contain\" or \"cover\".",
  )
  assert(
    width == auto or type(width) in (length, ratio),
    message: "width is a length, a ratio or auto.",
  )
  assert(
    height == auto or type(height) == length,
    message: "height is a length or auto.",
  )
  assert(
    preload in (auto, "none", "metadata", "auto"),
    message: "preload is \"none\", \"metadata\" or \"auto\".",
  )
  assert(not embed or data != none, message: "embed needs the file as `data`.")
  let mime = kinds
    .at(kind)
    .at(get-extension(main), default: "application/octet-stream")
  // What is made of the file belongs to the page that shows it, so nothing is made for a PDF.
  let readable = (
    data != none
      and kind == "video"
      and get-extension(main) in ("mp4", "m4v", "mov")
  )
  let still-of(args) = {
    if poster != auto { return poster }
    // Typst draws the first frame of these itself.
    if (
      kind == "image"
        and data != none
        and get-extension(main) in ("gif", "apng", "webp")
    ) { return image(data, ..args) }
    let png = if readable { get-still(data, at) }
    if png != none { image(png, ..args) }
  }

  let flags = (
    controls: controls and kind != "image",
    loop: loop and kind != "image",
    muted: muted and kind != "image",
    autoplay: autoplay and kind != "image",
    playsinline: kind == "video"
      and if playsinline == auto { autoplay } else { playsinline },
  )
  // What the caller adds by name; the class and the style are the page's to combine with what is made here.
  let passed = html-attrs
    .named()
    .pairs()
    .filter(((_, value)) => value not in (false, none))
    .map(((name, value)) => (name, if value == true { "" } else { str(value) }))
    .to-dict()
  let user-class = passed.remove("class", default: none)
  let user-style = passed.remove("style", default: none)
  let attributes(source) = {
    let attrs = (:)
    if source != none { attrs.insert("src", source) }
    attrs += flags
      .pairs()
      .filter(((_, on)) => on)
      .map(((name, _)) => (name, ""))
      .to-dict()
    if alt != none {
      attrs.insert(if kind == "image" { "alt" } else { "aria-label" }, alt)
    }
    if kind == "image" and alt == none { attrs.insert("alt", "") }
    if kind == "video" and poster-src != none {
      attrs.insert("poster", poster-src)
    }
    if kind != "image" and preload != auto { attrs.insert("preload", preload) }
    attrs + passed
  }

  context if target() == "html" {
    let attrs = attributes(if sources.len() > 1 { none } else if embed {
      get-data-address(mime, data)
    } else { main })
    attrs.insert(
      "class",
      ("zoetrope", user-class).filter(name => name != none).join(" "),
    )
    let rules = ()
    if width != auto { rules += ("width:" + repr(width), "max-width:100%") }
    if height != auto { rules.push("height:" + repr(height)) }
    if aspect != auto { rules.push("aspect-ratio:" + str(aspect)) }
    if fit != auto { rules.push("object-fit:" + fit) }
    if user-style != none { rules.push(user-style) }
    if rules.len() > 0 { attrs.insert("style", rules.join(";")) }
    // The browser draws the first frame by itself; a still is worth a picture in the page only for another second.
    if poster == auto and readable and poster-src == none and at > 0 {
      let png = get-still(data, at)
      if png != none {
        attrs.insert("poster", "data:image/png;base64," + str(wasm.base64(png)))
      }
    }
    let alternatives = if sources.len() > 1 {
      sources
        .enumerate()
        .map(((index, source)) => {
          let type = kinds.at(kind).at(get-extension(source), default: none)
          let address = if index == 0 and embed {
            get-data-address(mime, data)
          } else { source }
          html.elem(
            "source",
            attrs: (src: address) + if type != none { (type: type) },
          )
        })
    } else { () }
    let body = (
      alternatives + tracks.map(track => html.elem("track", attrs: track))
    ).join()
    // A video that starts by itself does not where the reader asks for less motion: the script takes `autoplay` off every
    // video that says that it gives way (`data-zoetrope-motion`) and pauses it.
    let gives-way = autoplay and respect-motion and kind != "image"
    if gives-way { attrs.insert("data-zoetrope-motion", "") }
    html.elem(tags.at(kind), attrs: attrs, body)
    if gives-way {
      context if not motion-script.get() {
        html.elem(
          "script",
          "document.addEventListener('DOMContentLoaded', function () { if (matchMedia('(prefers-reduced-motion: reduce)').matches) { for (var m of document.querySelectorAll('[data-zoetrope-motion]')) { m.removeAttribute('autoplay'); m.pause(); } } });",
        )
        motion-script.update(true)
      }
    }
  } else {
    let place(size) = {
      let w = if width == auto { size.width } else if type(width) == ratio {
        size.width * width
      } else { width }
      let h = if height != auto { height } else if kind == "audio" {
        2.4em
      } else { w / if aspect == auto { 16 / 9 } else { aspect } }
      let picture = still-of((
        width: w,
        height: h,
        fit: if fit == auto { "contain" } else { fit },
      ))
      // For a viewer that shows pages as pictures: the element that belongs here, and the file if
      // it is in the page (once for the viewer, whatever the number of pages that show it).
      let key = (
        main + "#" + if embed { str(wasm.fingerprint(data)) } else { "" }
      )
      let overlay = (
        tag: tags.at(kind),
        attrs: attributes(if embed { "asset:" + key } else { main })
          + (
            style: "width:100%;height:100%;object-fit:"
              + if fit == auto { "contain" } else { fit }
              + ";display:block",
          ),
        // The viewer starts what plays by itself only where it may, unless this says otherwise.
        "respect-motion": respect-motion,
      )
      // A viewer that draws pages may leave the captions out, so what it is given is the name of the file, not its text.
      let named = get-tracks(captions)
      if named.len() > 0 {
        overlay.insert("children", named.map(track => (
          tag: "track",
          attrs: track,
        )))
      }
      if embed {
        overlay.insert("asset", (
          key: key,
          mime: mime,
          base64: str(wasm.base64(data)),
        ))
      }
      [#box(width: w, height: h, clip: true, {
          metadata(overlay)
          if picture != none { picture } else if kind == "audio" {
            blank-sound(w, h)
          } else { blank-poster(w, h) }
        })#overlay-label]
    }
    if width == auto or type(width) == ratio {
      layout(size => place(size))
    } else { place((width: width)) }
  }
}

/// A sound: the same as `video`, with a bar for the placeholder.
///
/// -> content
#let audio(src, ..args) = video(src, kind: "audio", ..args)
