# xero-emoji

Insert [Xero Emoji](https://xeroemoji.grok.me) artwork into Typst documents by name, alias, or character.

This package ships a curated set of 173 frequently used emoji as SVG files (default skin tone only). The complete 3,963-emoji set is on the [Xero Emoji site](https://xeroemoji.grok.me). The specimen book is [Xero Emoji Specimen Guide](https://xeroemoji.grok.me/book).

Artwork is by Max Infeld, licensed [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Credit: **Xero Emoji by Max Infeld, CC BY 4.0**.

![A sample of Xero Emoji in a Typst document](demo.png)

## Usage

```typ
#import "@preview/xero-emoji:0.1.0": emoji, lookup, catalog, names, xe

The reaction was #emoji("joy") and then #emoji("thumbs-up").

You can also pass the character itself: #emoji("🚀")
or the kebab-case CLDR name: #emoji("face-with-tears-of-joy").

#emoji("red-heart", width: 2em)
```

`emoji(name, width: 1em, height: auto, baseline: 0.15em)` draws one emoji as an inline image. `xe` is the same function, for when you also need Typst's standard `emoji` symbol module (a star import of this package shadows that module).

`lookup(name)` returns a dictionary with `name`, `cldr`, `emoji`, `file`, `group`, and `aliases`, or `none` if the name is not in this package.

`catalog` is the full list. `names` maps every accepted spelling to the canonical kebab-case name.

```typ
#import "@preview/xero-emoji:0.1.0": lookup

#let item = lookup("joy")
// item.name is "face-with-tears-of-joy"
// item.emoji is "😂"
```

A one-page sample is in [demo.pdf](demo.pdf) (source: [demo.typ](demo.typ)).

## Names

Names are the CLDR short name in kebab-case, for example `face-with-tears-of-joy`. Short aliases such as `joy`, `thumbs-up`, `heart`, and `fire` also work, as do the emoji character and the hex file name (`1f602`).

### Smileys & Emotion (58)

- 😀 `grinning-face` (aliases: `grin`, `grinning`)
- 😆 `grinning-squinting-face`
- 😅 `grinning-face-with-sweat`
- 🤣 `rolling-on-the-floor-laughing` (aliases: `rofl`)
- 😂 `face-with-tears-of-joy` (aliases: `joy`, `lol`)
- 🙂 `slightly-smiling-face`
- 😉 `winking-face` (aliases: `wink`)
- 😊 `smiling-face-with-smiling-eyes` (aliases: `blush`)
- 🥰 `smiling-face-with-hearts`
- 😍 `smiling-face-with-heart-eyes` (aliases: `heart-eyes`, `heart_eyes`)
- 🤩 `star-struck`
- 😘 `face-blowing-a-kiss` (aliases: `kiss`)
- 😜 `winking-face-with-tongue`
- 🤗 `smiling-face-with-open-hands` (aliases: `hug`)
- 🤔 `thinking-face` (aliases: `thinking`, `think`)
- 😏 `smirking-face`
- 🙄 `face-with-rolling-eyes`
- 😌 `relieved-face`
- 😴 `sleeping-face` (aliases: `sleep`, `zzz`)
- 🥳 `partying-face` (aliases: `party-face`, `partying`)
- 😎 `smiling-face-with-sunglasses` (aliases: `cool`, `sunglasses`)
- 🤓 `nerd-face` (aliases: `nerd`)
- 😳 `flushed-face`
- 🥺 `pleading-face`
- 🥹 `face-holding-back-tears`
- 😢 `crying-face` (aliases: `cry`)
- 😭 `loudly-crying-face` (aliases: `sob`)
- 😱 `face-screaming-in-fear` (aliases: `scream`)
- 😩 `weary-face`
- 😤 `face-with-steam-from-nose`
- 😡 `enraged-face` (aliases: `rage`, `angry`)
- 🤬 `face-with-symbols-on-mouth`
- 😈 `smiling-face-with-horns` (aliases: `smiling-imp`)
- 💀 `skull`
- ☠️ `skull-and-crossbones` (aliases: `☠`)
- 💩 `pile-of-poo` (aliases: `poop`, `poo`)
- 🤡 `clown-face`
- 👻 `ghost`
- 👽 `alien`
- 🤖 `robot`
- 😺 `grinning-cat`
- 😹 `cat-with-tears-of-joy`
- 😻 `smiling-cat-with-heart-eyes`
- 🙈 `see-no-evil-monkey` (aliases: `see-no-evil`)
- 🙉 `hear-no-evil-monkey` (aliases: `hear-no-evil`)
- 🙊 `speak-no-evil-monkey` (aliases: `speak-no-evil`)
- 💖 `sparkling-heart`
- 💕 `two-hearts`
- 💔 `broken-heart`
- ❤️ `red-heart` (aliases: `❤`, `heart`, `love`)
- 🧡 `orange-heart`
- 💛 `yellow-heart`
- 💚 `green-heart`
- 💙 `blue-heart`
- 💜 `purple-heart`
- 🖤 `black-heart`
- 🤍 `white-heart`
- 💯 `hundred-points` (aliases: `hundred`)
### People & Body (20)

- 👋 `waving-hand` (aliases: `wave`)
- ✋ `raised-hand`
- 👌 `ok-hand` (aliases: `ok hand`, `ok`)
- ✌️ `victory-hand` (aliases: `✌`, `peace`, `v`, `victory`)
- 🤞 `crossed-fingers` (aliases: `fingers-crossed`)
- 🤙 `call-me-hand`
- 👈 `backhand-index-pointing-left` (aliases: `point-left`)
- 👉 `backhand-index-pointing-right` (aliases: `point-right`)
- 👍 `thumbs-up` (aliases: `thumbsup`, `thumbs_up`, `+1`)
- 👎 `thumbs-down` (aliases: `thumbsdown`)
- 👊 `oncoming-fist`
- 👏 `clapping-hands` (aliases: `clap`)
- 🙌 `raising-hands` (aliases: `raised-hands`)
- 🫶 `heart-hands`
- 🤝 `handshake`
- 🙏 `folded-hands` (aliases: `pray`, `please`)
- 💪 `flexed-biceps` (aliases: `muscle`)
- 👀 `eyes`
- 🤦 `person-facepalming` (aliases: `facepalm`)
- 🤷 `person-shrugging` (aliases: `shrug`)
### Animals & Nature (20)

- 🐵 `monkey-face`
- 🐶 `dog-face` (aliases: `dog`)
- 🦊 `fox`
- 🐱 `cat-face` (aliases: `cat`)
- 🦁 `lion`
- 🦄 `unicorn`
- 🐭 `mouse-face`
- 🐰 `rabbit-face`
- 🐻 `bear`
- 🐨 `koala`
- 🐼 `panda`
- 🐧 `penguin`
- 🐸 `frog`
- 🐬 `dolphin`
- 🦋 `butterfly`
- 🐝 `honeybee`
- 🌸 `cherry-blossom` (aliases: `flower`)
- 🌹 `rose`
- 🍀 `four-leaf-clover` (aliases: `clover`)
- 🍁 `maple-leaf`
### Food & Drink (17)

- 🍇 `grapes`
- 🍉 `watermelon`
- 🍋 `lemon`
- 🍌 `banana`
- 🍎 `red-apple` (aliases: `apple`)
- 🍓 `strawberry`
- 🍔 `hamburger` (aliases: `burger`)
- 🍟 `french-fries` (aliases: `fries`)
- 🍕 `pizza`
- 🌮 `taco`
- 🍣 `sushi`
- 🍩 `doughnut`
- 🍪 `cookie`
- 🎂 `birthday-cake` (aliases: `cake`, `birthday`)
- ☕ `hot-beverage` (aliases: `coffee`)
- 🍷 `wine-glass` (aliases: `wine`)
- 🍺 `beer-mug` (aliases: `beer`)
### Travel & Places (19)

- 🏠 `house`
- 🗽 `statue-of-liberty` (aliases: `statue of liberty`)
- 🚌 `bus`
- 🚑 `ambulance`
- 🚓 `police-car`
- 🚗 `automobile` (aliases: `car`)
- ✈️ `airplane` (aliases: `✈`, `plane`)
- 🚀 `rocket`
- 🛸 `flying-saucer`
- 🌙 `crescent-moon` (aliases: `moon`)
- ☀️ `sun` (aliases: `☀`)
- ⭐ `star`
- 🌟 `glowing-star`
- ☁️ `cloud` (aliases: `☁`)
- 🌈 `rainbow`
- ⚡ `high-voltage` (aliases: `zap`, `lightning`)
- ❄️ `snowflake` (aliases: `❄`, `snow`)
- 🔥 `fire`
- 🌊 `water-wave`
### Activities (16)

- 🎃 `jack-o-lantern`
- 🎄 `christmas-tree` (aliases: `christmas tree`)
- ✨ `sparkles`
- 🎈 `balloon`
- 🎉 `party-popper` (aliases: `tada`, `party`)
- 🎊 `confetti-ball`
- 🎁 `wrapped-gift` (aliases: `gift`)
- 🏆 `trophy`
- ⚽ `soccer-ball` (aliases: `soccer`)
- 🏀 `basketball`
- 🏈 `american-football` (aliases: `football`)
- 🎾 `tennis`
- 🎯 `bullseye`
- 🎮 `video-game` (aliases: `game`)
- 🧸 `teddy-bear`
- 🎨 `artist-palette`
### Objects (12)

- 👑 `crown`
- 💎 `gem-stone` (aliases: `gem`)
- 🎧 `headphone` (aliases: `music`)
- 📱 `mobile-phone` (aliases: `phone`)
- 💻 `laptop`
- 🎬 `clapper-board`
- 📷 `camera`
- 💡 `light-bulb` (aliases: `idea`, `bulb`)
- 📚 `books` (aliases: `book`)
- 💰 `money-bag` (aliases: `money`)
- ✉️ `envelope` (aliases: `✉`, `email`, `mail`)
- 🔑 `key`
### Symbols (6)

- ⚠️ `warning` (aliases: `⚠`)
- ❓ `red-question-mark` (aliases: `question`)
- ❗ `red-exclamation-mark` (aliases: `exclamation`)
- ♻️ `recycling-symbol` (aliases: `♻`, `recycle`)
- ✅ `check-mark-button` (aliases: `check`)
- ❌ `cross-mark` (aliases: `x`, `cross`)
### Flags (5)

- 🇩🇪 `flag-germany` (aliases: `flag: germany`)
- 🇫🇷 `flag-france` (aliases: `flag: france`)
- 🇬🇧 `flag-united-kingdom` (aliases: `flag: united kingdom`, `uk`, `gb`)
- 🇯🇵 `flag-japan` (aliases: `flag: japan`)
- 🇺🇸 `flag-united-states` (aliases: `flag: united states`, `us`, `usa`)

## License and credit

The package, the lookup data, and the SVG artwork are licensed under [CC BY 4.0](LICENSE) (SPDX: `CC-BY-4.0`).

Suggested attribution:

> Xero Emoji by Max Infeld, CC BY 4.0

Please link "Xero Emoji" to https://xeroemoji.grok.me and "CC BY 4.0" to https://creativecommons.org/licenses/by/4.0/. A credit in your document, colophon, or README is enough.

## Links

- Site: https://xeroemoji.grok.me
- Book: [Xero Emoji Specimen Guide](https://xeroemoji.grok.me/book)
- Full set and licensing notes: https://xeroemoji.grok.me
