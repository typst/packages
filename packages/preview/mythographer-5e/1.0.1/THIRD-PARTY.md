# Third-party notices

## 5etools

Parts of the monster renderer (`lib/components/monster/`) are ported from, or
follow closely, the source code of [5etools](https://github.com/5etools-mirror-3/5etools-src)
and [5etools-utils](https://github.com/TheGiddyLimit/5etools-utils): the 5etools
JSON schema, the `_copy` / `_versions` / `_mod` resolution (`data/copy.typ`),
summon scaling (`data/summon-scale.typ`), short names and generated texts
(`data/shortname.typ`, legendary actions, attack tags), and the dragon
spellcasting variant, including its community-created example spell list
(`data/dragon-casting.typ`).

```
MIT License

Copyright (c) 2017 TheGiddyLimit and contributors

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

No 5etools *data* (monsters, books) is distributed with this template: users
provide their own JSON files.

## System Reference Document

The generated statblock texts (for example the default legendary actions text)
follow the wording of the System Reference Document.

This work includes material taken from the System Reference Document 5.1
("SRD 5.1") and the System Reference Document 5.2 ("SRD 5.2") by Wizards of the
Coast LLC, available at https://dnd.wizards.com/resources/systems-reference-document.
The SRD 5.1 and SRD 5.2 are licensed under the Creative Commons Attribution 4.0
International License, available at https://creativecommons.org/licenses/by/4.0/legalcode.

## Non-SRD content

Content that is not in the SRD (for example the Monster Manual and Fizban's
Treasury of Dragons texts of the dragon spellcasting variant) is **not**
distributed. Users who own the books can provide it in their own file, see
`docs/non-srd.example.json`.

This template is unofficial Fan Content, not approved/endorsed by Wizards of the
Coast. Dungeons & Dragons and D&D are trademarks of Wizards of the Coast LLC.
