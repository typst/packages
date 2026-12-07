# veida-frames

Unlimited free AI image generator. Sign in with Google to make pictures and edit your own photos on Veida AI Image v1 with no limit and no card.

`veida-frames` provides reusable layout components for rendering AI image prompt cards, proportioned aspect-ratio frames (`1:1`, `4:5`, `3:4`, `9:16`, `3:2`, `4:3`, `16:9`, `21:9`), and multi-column creative brief shot sheets in documents built for photography and [Veida AI](https://veida.ai/) workflows.

## Usage

```typst
#import "@preview/veida-frames:0.1.0": prompt-card, aspect-frame, shot-sheet

#shot-sheet(
  columns: 2,
  prompt-card(
    "Editorial Daylight Portrait",
    "Natural window-light studio portrait preserving the uploaded subject's exact face and hairstyle, warm plaster backdrop, tailored navy linen overshirt.",
    model: "Veida AI Image v1",
    ratio: "4:5",
    lighting: "Soft overcast window key from camera-left",
    lens: "85mm f/2.0",
    notes: "Keep natural skin texture and subtle 35mm grain.",
  ),
  aspect-frame(
    ratio: "4:5",
    title: "Portrait Crop Guide",
    caption: "Head-and-shoulders framing reference for social avatars.",
  ),
)
```

## Exported Functions

- `ratio-dimensions(ratio)` — maps standard aspect ratio labels (`"1:1"`, `"4:5"`, `"3:4"`, `"9:16"`, `"3:2"`, `"4:3"`, `"16:9"`, `"21:9"`) to `(w, h)` dictionaries.
- `aspect-frame(ratio, width, title, caption, accent, fill, body)` — renders a clean proportioned aspect-ratio preview card.
- `prompt-card(title, prompt, model, ratio, lighting, lens, notes, accent)` — renders a structured AI image prompt card with model/ratio badges and optics metadata.
- `shot-sheet(columns, gutter, ..items)` — arranges frames or prompt cards in an evenly balanced multi-column grid.

Visit [Veida AI](https://veida.ai/) for unlimited browser image generation and photo editing on Veida AI Image v1, or inspect the public Streamable HTTP MCP server at `https://veida.ai/api/mcp`.
