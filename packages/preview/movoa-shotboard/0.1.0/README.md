Unlimited AI video generator with sound: on paid plans the tenth take of a shot costs what the first did, and your first clip is free to make right now.

`movoa-shotboard` provides clean, print-ready storyboard cards, production shot sheets, and native audio cue blocks in Typst for teams planning multi-shot scripts, product walkthroughs, and [AI explainer video generator](https://movoa.ai/video/ai-explainer-video-generator) workflows on [Movoa](https://movoa.ai/).

## Features

- `shot-card` renders an individual storyboard frame card with shot number, duration, transition, camera framing, visual direction, and synchronized sound cues.
- `shot-sheet` turns an array of shot dictionaries into a structured multi-shot production table with aspect ratio and shot count summary.
- `audio-cue` formats timecoded dialogue, foley, and ambient music tracks for audio-synchronized video planning.

## Quick Start

Import `movoa-shotboard` from Typst Universe and compose a shot card, cue line, or full shot sheet:

```typ
#import "@preview/movoa-shotboard:0.1.0": shot-card, shot-sheet, audio-cue

#shot-card(
  number: 1,
  title: "Opening Hook",
  duration: "5s",
  camera: "Slow dolly-in, eye-level 35mm",
  visual: "Clean desk workspace with subtle morning window light and an animated workflow diagram on screen.",
  audio: "Warm narrator voiceover introduces the problem over soft studio room tone.",
  transition: "Crossfade",
)

#v(8pt)

#audio-cue(
  timecode: "00:00-00:05",
  track: "Voiceover",
  note: "Clear, steady pacing; light acoustic pulse fades in at 00:02.",
)

#v(12pt)

#shot-sheet(
  project: "Product Walkthrough v1",
  aspect: "16:9",
  shots: (
    (
      title: "Problem Setup",
      duration: "5s",
      camera: "Medium wide",
      visual: "Split comparison showing manual video editing timelines.",
      audio: "Narrator sets context; subtle keyboard typing foley.",
    ),
    (
      title: "Guided Solution",
      duration: "6s",
      camera: "Gentle push-in",
      visual: "Single-prompt clip rendering with synchronized audio waveform.",
      audio: "Upbeat synth swell with clear spoken walkthrough.",
    ),
  ),
)
```

## Exported Functions

### `shot-card`

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `number` | `int` | `1` | Sequence number shown on the shot badge |
| `title` | `content` / `str` | `"Untitled Shot"` | Short title for the scene |
| `duration` | `str` | `"5s"` | Planned clip duration |
| `camera` | `content` / `str` | `"Medium shot, steady push-in"` | Framing and motion direction |
| `visual` | `content` / `str` | `""` | Visual action and subject prompt |
| `audio` | `content` / `str` | `""` | Spoken line, foley, or music cue |
| `transition` | `str` | `"Cut"` | Transition into the next shot |
| `accent` | `color` | `rgb("#1d4ed8")` | Accent color for badges and headings |

### `shot-sheet`

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `project` | `content` / `str` | `"Explainer Video Production Sheet"` | Header title for the production sheet |
| `aspect` | `str` | `"16:9"` | Aspect ratio label |
| `shots` | `array` | `()` | Array of shot dictionaries (`title`, `duration`, `camera`, `visual`, `audio`) |
| `accent` | `color` | `rgb("#1d4ed8")` | Accent color for the sheet header |

### `audio-cue`

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `timecode` | `str` | `"00:00-00:05"` | Start-to-end cue range |
| `track` | `str` | `"Dialogue"` | Track category badge (Dialogue, Foley, SFX, Music) |
| `note` | `content` / `str` | `""` | Timing and mix direction |
| `accent` | `color` | `rgb("#1d4ed8")` | Left border and badge color |

## Companion Resources

- Live explainer workflow: [AI explainer video generator](https://movoa.ai/video/ai-explainer-video-generator)
- Interactive shot-list builder: [Movoa Shot Studio](https://movoa-shot-studio.bd-pages.workers.dev/)
- MCP server and prompt schemas: [movoa-shot-studio-mcp](https://github.com/abirhasan7636/movoa-shot-studio-mcp)

## License

Released under the [MIT License](LICENSE).
