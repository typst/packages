# plantuml.wasm, build `package`: licenses

What this binary contains and how to share it, generated from THIRD-PARTY.md and the
binary itself. A careful, good-faith best effort, but it may contain mistakes: it is not
legal advice. Have it reviewed before you publish the binary.

## Can I share it?

**Yes** (RESULT: REDISTRIBUTABLE). Using it yourself needs nothing. To give it to others
(publish it, ship it in a package or an app, serve it to browsers):

1. **Ship this `licenses/` folder** with `plantuml.wasm`, unchanged. A link is not enough:
   most of these licenses require their text to travel with the binary.
2. **Keep the source public**: the "Source code" section below points to it.
   Required by: openjdk, openpdf, jlatexmath, ditaa, smetana, graphviz, kpathsea, graphite2, teckit, theme-sunlust, stdlib-adaml.
3. **Credits**: the README.md of this folder gives the ones its parts require in
   the documentation of the binary, so shipping the folder gives them:
   - This software is based in part on the work of the FreeType Team
   - This software is based in part on the work of the Independent JPEG Group
   - The emoji are Twemoji graphics by Twitter, Inc and other contributors, under CC BY 4.0

## Other conditions

| part              | condition                                                                                                                                               |
| ----------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------- |
| plantuml          | used under its Apache-2.0 terms (PlantUML is multi-licensed; its GPL-only files are the separate parts plantuml-qr, plantuml-sudoku and javavp8decoder) |
| dejavu            | do not sell the fonts on their own                                                                                                                      |
| adobe-afm         | keep Adobe's notice with the AFM files (Adobe-Core14-AFM.txt, in licenses/)                                                                             |
| archimate-sprites | "ArchiMate is a registered trademark of The Open Group" where the sprites appear                                                                        |

## Source code

https://github.com/TrOllOchamO/unofficial_plantuml_wasm commit eadfec0565ce4bc544ab4857661e74391f363fbc

Its build fetches every third-party source from the pinned upstream locations of its
THIRD-PARTY.md, checked by hash.

## What is inside (60 parts)

| part                | license                                            | copyright                                                                                                                                                                                                                                                        |
| ------------------- | -------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| plantuml            | Apache-2.0                                         | (C) Copyright 2009-2024, Arnaud Roques                                                                                                                                                                                                                           |
| zxing               | Apache-2.0                                         | Copyright 2007-2008 ZXing authors                                                                                                                                                                                                                                |
| teavm               | Apache-2.0                                         | Alexey Andreev and TeaVM contributors                                                                                                                                                                                                                            |
| jdk-locale-data     | Unicode-3.0, GPL-2.0-with-classpath-exception      | Copyright 1991-2025 Unicode, Inc.; Copyright (c) Oracle and/or its affiliates                                                                                                                                                                                    |
| thai-dictionary     | MIT                                                | Copyright (C) 1982 The Royal Institute, Thai Royal Government; Copyright (C) 1998 National Electronics and Computer Technology Center, National Science and Technology Development Agency, Ministry of Science Technology and Environment, Thai Royal Government |
| fdlibm              | fdlibm                                             | Copyright (C) 1993 by Sun Microsystems, Inc. All rights reserved.                                                                                                                                                                                                |
| openjdk             | GPL-2.0-with-classpath-exception                   | Copyright (c) Oracle and/or its affiliates; Copyright (c) 2024, Alibaba Group Holding Limited                                                                                                                                                                    |
| w3c-dom             | W3C                                                | Copyright (c) 2000-2004 World Wide Web Consortium (MIT, ERCIM, Keio, Beihang)                                                                                                                                                                                    |
| sfntly              | Apache-2.0                                         | Copyright Google Inc. and contributors                                                                                                                                                                                                                           |
| re2j                | BSD-3-Clause                                       | Copyright (c) 2009 The Go Authors; Copyright Google Inc.                                                                                                                                                                                                         |
| pngj                | Apache-2.0                                         | Copyright (c) Hernan J. Gonzalez                                                                                                                                                                                                                                 |
| jzlib               | BSD-3-Clause                                       | Copyright (c) 2000-2011 ymnk, JCraft, Inc.                                                                                                                                                                                                                       |
| unicode-ucd         | Unicode-3.0                                        | Copyright 1991-2022 Unicode, Inc.                                                                                                                                                                                                                                |
| openpdf             | MPL-2.0                                            | OpenPDF contributors (LibrePDF); originally iText 4, Bruno Lowagie and Paulo Soares                                                                                                                                                                              |
| jlatexmath          | GPL-2.0-with-linking-exception                     | (c) 2004-2007 Universite de Savoie; (c) 2009-2011 DENIZET Calixte, and contributors                                                                                                                                                                              |
| ditaa               | LGPL-3.0                                           | Copyright (C) 2004-2011 Efstathios Sideris                                                                                                                                                                                                                       |
| smetana             | EPL-1.0                                            | (C) Copyright 2009-2022, Arnaud Roques; Copyright (c) 2011 AT&T Intellectual Property                                                                                                                                                                            |
| graphviz            | EPL-1.0                                            | Copyright (c) 2011 AT&T Intellectual Property and the Graphviz contributors                                                                                                                                                                                      |
| expat               | MIT                                                | Copyright (c) 1998-2000 Thai Open Source Software Center Ltd and Clark Cooper; Copyright (c) 2001-2024 Expat maintainers                                                                                                                                         |
| freetype            | FTL                                                | Copyright (C) 1996-2026 David Turner, Robert Wilhelm, and Werner Lemberg (The FreeType Project, https://freetype.org)                                                                                                                                            |
| zlib                | Zlib, GPL-2.0-with-classpath-exception             | Copyright (C) 1995-2026 Jean-loup Gailly and Mark Adler                                                                                                                                                                                                          |
| brotli              | MIT                                                | Copyright (c) 2009-2016 by the Brotli Authors                                                                                                                                                                                                                    |
| emscripten-runtime  | MIT, NCSA, Apache-2.0-WITH-LLVM-exception, CC0-1.0 | Emscripten authors (MIT / NCSA); musl: Copyright (c) 2005-2020 Rich Felker, et al.; LLVM Project contributors (compiler-rt, libc++, libc++abi); dlmalloc: Doug Lea (public domain)                                                                               |
| harfbuzz            | MIT                                                | Copyright (c) 2010-2023 Google, Inc., Behdad Esfahbod, and others                                                                                                                                                                                                |
| libjpeg             | IJG, GPL-2.0-with-classpath-exception              | Copyright (C) 1991-1998 Thomas G. Lane and the Independent JPEG Group                                                                                                                                                                                            |
| xetex               | MIT                                                | Copyright (c) 1994-2008 SIL International; Copyright (c) 2009 Jonathan Kew; Han The Thanh, Khaled Hosny, Jiang Jiang                                                                                                                                             |
| tex                 | Knuth                                              | D. E. Knuth (TeX); web2c contributors                                                                                                                                                                                                                            |
| kpathsea            | LGPL-2.1                                           | Copyright 1993-2024 Karl Berry, Olaf Weber and contributors                                                                                                                                                                                                      |
| graphite2           | LGPL-2.1                                           | Copyright 2010 SIL International                                                                                                                                                                                                                                 |
| teckit              | LGPL-2.1                                           | Copyright (c) 2002-2016 SIL International, Jonathan Kew                                                                                                                                                                                                          |
| icu                 | Unicode-3.0                                        | Copyright (c) 2016-2024 Unicode, Inc. and others; portions Copyright IBM Corporation and others                                                                                                                                                                  |
| libpng              | Libpng                                             | Copyright (c) 1995-2024 The PNG Reference Library Authors                                                                                                                                                                                                        |
| dejavu              | Bitstream-Vera                                     | Copyright (c) 2003 Bitstream, Inc.; Copyright (c) 2006 Tavmjong Bah; DejaVu changes are in the public domain                                                                                                                                                     |
| noto-emoji          | OFL-1.1                                            | Copyright 2013 Google LLC                                                                                                                                                                                                                                        |
| jlatexmath-fonts    | Knuth, OFL-1.1                                     | D. E. Knuth (Computer Modern); Copyright (c) 1997, 2009 American Mathematical Society; dsrom authors                                                                                                                                                             |
| adobe-afm           | Adobe-AFM                                          | Copyright (c) 1985-1997 Adobe Systems Incorporated. All Rights Reserved.                                                                                                                                                                                         |
| latin-modern        | GFL                                                | Copyright 2003-2009 B. Jackowski and J. M. Nowacki (GUST e-foundry)                                                                                                                                                                                              |
| latex-format        | LPPL-1.3c                                          | Copyright 1993-2025 The LaTeX Project and others                                                                                                                                                                                                                 |
| cm-tfm              | Knuth                                              | D. E. Knuth                                                                                                                                                                                                                                                      |
| emoji-twemoji       | CC-BY-4.0                                          | Copyright 2019 Twitter, Inc and other contributors                                                                                                                                                                                                               |
| openiconic          | MIT                                                | Copyright (c) 2014 Waybury                                                                                                                                                                                                                                       |
| themes-mit          | MIT                                                | Brett Schwarz (puml-themes); Drakemor (reddress-*); KingPlus-lang (spacelab-white)                                                                                                                                                                               |
| themes-apache       | Apache-2.0                                         | future-architect (github.com/future-architect)                                                                                                                                                                                                                   |
| theme-sunlust       | GPL-3.0                                            | Artem V. Ageev                                                                                                                                                                                                                                                   |
| archimate-sprites   | MIT                                                | Copyright (c) 2019 Ebby Peter (Archimate-PlantUML)                                                                                                                                                                                                               |
| stdlib-adaml        | GPL-3.0                                            | Francesc Rocher                                                                                                                                                                                                                                                  |
| stdlib-archimate    | MIT                                                | Copyright (c) 2019 Ebby Peter                                                                                                                                                                                                                                    |
| stdlib-aws          | MIT                                                | Copyright (c) 2015 Chris Passarello                                                                                                                                                                                                                              |
| stdlib-azure        | MIT                                                | Copyright (c) 2018-2022 Ricardo Niepel and contributors                                                                                                                                                                                                          |
| stdlib-bootstrap    | MIT                                                | Copyright (c) 2019-2024 The Bootstrap Authors                                                                                                                                                                                                                    |
| stdlib-c4           | MIT                                                | (c) 2018-2026 Ricardo Niepel, kirchsth and contributors                                                                                                                                                                                                          |
| stdlib-cloudinsight | MIT                                                | Copyright (c) 2017 rabelenda                                                                                                                                                                                                                                     |
| stdlib-domainstory  | MIT                                                | Copyright (c) 2021 Johannes Thorn                                                                                                                                                                                                                                |
| stdlib-eip          | MIT                                                | Copyright (c) 2018 Andreas Heil                                                                                                                                                                                                                                  |
| stdlib-k8s          | MIT                                                | Copyright (c) 2020 Diego Casati                                                                                                                                                                                                                                  |
| stdlib-kubernetes   | Apache-2.0                                         | plantuml-stdlib contributors                                                                                                                                                                                                                                     |
| stdlib-logos        | MIT                                                | Copyright (c) 2020 rabelenda                                                                                                                                                                                                                                     |
| stdlib-material     | Pictogrammers                                      | Pictogrammers (Templarian/MaterialDesign)                                                                                                                                                                                                                        |
| stdlib-office       | MIT                                                | Copyright (c) 2018 Roman (Roemer)                                                                                                                                                                                                                                |
| stdlib-tupadr3      | MIT                                                | Copyright (c) 2017 tupadr3                                                                                                                                                                                                                                       |

## The licenses online

| license                          | link                                                    |
| -------------------------------- | ------------------------------------------------------- |
| Adobe-AFM                        | https://spdx.org/licenses/APAFML.html                   |
| Apache-2.0                       | https://spdx.org/licenses/Apache-2.0.html               |
| Apache-2.0-WITH-LLVM-exception   | https://spdx.org/licenses/LLVM-exception.html           |
| BSD-3-Clause                     | https://spdx.org/licenses/BSD-3-Clause.html             |
| Bitstream-Vera                   | https://spdx.org/licenses/Bitstream-Vera.html           |
| CC-BY-4.0                        | https://spdx.org/licenses/CC-BY-4.0.html                |
| CC0-1.0                          | https://spdx.org/licenses/CC0-1.0.html                  |
| EPL-1.0                          | https://spdx.org/licenses/EPL-1.0.html                  |
| FTL                              | https://spdx.org/licenses/FTL.html                      |
| GFL                              | https://www.gust.org.pl/projects/e-foundry/licenses     |
| GPL-2.0-with-classpath-exception | https://openjdk.org/legal/gplv2+ce.html                 |
| GPL-2.0-with-linking-exception   | https://www.gnu.org/licenses/old-licenses/gpl-2.0.html  |
| GPL-3.0                          | https://www.gnu.org/licenses/gpl-3.0.html               |
| IJG                              | https://spdx.org/licenses/IJG.html                      |
| Knuth                            | https://spdx.org/licenses/Knuth-CTAN.html               |
| LGPL-2.1                         | https://www.gnu.org/licenses/old-licenses/lgpl-2.1.html |
| LGPL-3.0                         | https://www.gnu.org/licenses/lgpl-3.0.html              |
| LPPL-1.3c                        | https://spdx.org/licenses/LPPL-1.3c.html                |
| Libpng                           | https://spdx.org/licenses/Libpng.html                   |
| MIT                              | https://spdx.org/licenses/MIT.html                      |
| MPL-2.0                          | https://spdx.org/licenses/MPL-2.0.html                  |
| NCSA                             | https://spdx.org/licenses/NCSA.html                     |
| OFL-1.1                          | https://spdx.org/licenses/OFL-1.1.html                  |
| Pictogrammers                    | https://pictogrammers.com/docs/general/license/         |
| Unicode-3.0                      | https://spdx.org/licenses/Unicode-3.0.html              |
| W3C                              | https://spdx.org/licenses/W3C.html                      |
| Zlib                             | https://spdx.org/licenses/Zlib.html                     |
| fdlibm                           | https://www.netlib.org/fdlibm/                          |
