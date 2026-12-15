// The script of the talk: what is said over each slide, written in the deck after the
// slide and compiled from the same file with `--input script=true`.

#import "core.typ": *

// In the script, a slide is not drawn: it is counted, and its title and its page in
// the slides' PDF are kept for the #say that follows it.
#let record(title) = {
  slide-number.step()
  page-number.step()
  context last-slide.update((title: title, page: page-number.get().first()))
}
#let minutes(t) = [#calc.quo(t, 60):#if calc.rem(t, 60) < 10 [0]#calc.rem(t, 60)]
// The script's small type, for the speaker's eye only.
#let cue(body) = context text(size: 0.84em, fill: scheme().muted, style: "italic", body)
// A title on one line, whatever breaks its author gave it for the slide.
#let unbroken(body) = {
  show linebreak: none
  body
}

// What is said over the slide before it, in `seconds`; `shows` is a line on what that
// slide shows. Nothing on the slides. In the script, a section: the slide's number and
// title, when it begins and ends, the slide small if the deck gave its PDF as
// `preview`, and the words.
#let say(seconds, shows: none, body) = if scripting {
  block(width: 100%, breakable: false, above: 1.7em, below: 1.7em, context {
    let about = last-slide.get()
    assert(about != none, message: "#say comes after the slide it is said over")
    let start = clock.get()
    block(below: 0.7em, {
      text(weight: "bold", {
        slide-label-at(here())
        if about.title != none [ · #unbroken(about.title)]
      })
      h(1fr)
      cue[#minutes(start) to #minutes(start + seconds) · #seconds s]
    })
    let words = {
      if shows != none { block(below: 0.7em, cue(shows)) }
      body
    }
    let preview = config.get().preview
    if preview == none { words } else {
      grid(
        columns: (6.2cm, 1fr),
        column-gutter: 0.65cm,
        box(stroke: 0.5pt + scheme().track, image(preview, page: about.page, width: 100%)),
        words,
      )
    }
  })
  clock.update(t => t + seconds)
}
