# Why this folder?

It comes with `plantuml.wasm`, a WebAssembly build of PlantUML (the diagram tool,
https://plantuml.com) that this project uses.

That one file bundles PlantUML with 59 other components it needs (libraries,
fonts, data sets), under 28 different licenses. Each
component keeps its own license, and most of these licenses require their text to
travel with the binary: hence the many files here. They apply to `plantuml.wasm`
only, not to the rest of this project.

- `LICENSE.md`: what the binary contains, who wrote it, under which license, and
  where its source code is;
- the `.txt` files: the license texts.

## Credits

- This software is based in part on the work of the FreeType Team.
- This software is based in part on the work of the Independent JPEG Group.
- The emoji are Twemoji graphics by Twitter, Inc and other contributors, under CC BY 4.0.
