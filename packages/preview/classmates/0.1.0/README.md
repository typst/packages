# classmates

Friendly comic-style portraits of people for worksheets, slides and handouts:
children, adults and seniors, ten facial expressions, twelve hairstyles, six
skin tones, six tops and fourteen extras, in four styles. Everything is drawn
with [CeTZ](https://typst.app/universe/package/cetz), so there are no image
rights to clear.

The [manual (PDF)](https://github.com/lkoehl/classmates/releases/download/v0.1.0/classmates-manual.pdf)
shows every option with pictures.

![Twelve portraits, one for each hairstyle](https://raw.githubusercontent.com/lkoehl/classmates/v0.1.0/docs/assets/hairstyles.png)

```typ
#import "@preview/classmates:0.1.0": *

#classmate(hair: "long", extras: "glasses")
#classmate(age: "adult", hair: "bob", top: "blazer", expression: "thinking")
#classmate(hair: "curls", skin: 4, style: "storybook")
```

## Functions

| Function | Returns |
| --- | --- |
| `classmate(height: 2cm, ..)` | the portrait as a picture of its own |
| `cetz-classmate(position, scale: 1, ..)` | the same portrait as CeTZ elements, for a drawing of your own |

Both take the same description of a person:

| Parameter | Values |
| --- | --- |
| `age` | `"child"` (default), `"adult"`, `"senior"` |
| `expression` | `"happy"` (default), `"smile"`, `"laughing"`, `"wink"`, `"neutral"`, `"surprised"`, `"thinking"`, `"sad"`, `"skeptical"`, `"angry"` |
| `hair` | `"short"` (default), `"side-part"`, `"buzz"`, `"spiky"`, `"curls"`, `"afro"`, `"long"`, `"bob"`, `"braids"`, `"ponytail"`, `"bun"`, `"bald"` |
| `hair-color` | `"brown"` (default), `"dark-brown"`, `"light-brown"`, `"black"`, `"blond"`, `"dark-blond"`, `"red"`, `"auburn"`, `"grey"`, `"white"` or a colour |
| `skin` | `0` (very light) to `5` (very dark), default `1`, or a colour |
| `eyes` | `auto` (default, suits the hair colour), `"brown"`, `"blue"`, `"green"`, `"grey"`, `"hazel"` or a colour |
| `shirt` | colour of the top (with `"blazer"`: of the jacket) |
| `top` | `"t-shirt"` (default), `"stripes"`, `"sweater"`, `"hoodie"`, `"shirt"`, `"blazer"` |
| `extras` | `none` or one or more of `"glasses"`, `"sunglasses"`, `"cap"`, `"headscarf"`, `"headband"`, `"bow"`, `"headphones"`, `"earrings"`, `"freckles"`, `"beard"`, `"mustache"`, `"stubble"`, `"scarf"`, `"tie"` |
| `style` | `"comic"` (default), `"storybook"`, `"watercolor"`, `"greyscale"` |

The values are also exported as constants: `hairstyles`, `extra-names`,
`tops`, `expressions`, `ages`, `styles`, `hair-colors`, `eye-colors`,
`skin-tones`.

![Ten portraits showing the ten facial expressions](https://raw.githubusercontent.com/lkoehl/classmates/v0.1.0/docs/assets/expressions.png)

![Six people with different ages, extras, clothes and skin tones](https://raw.githubusercontent.com/lkoehl/classmates/v0.1.0/docs/assets/extras.png)

## Styles

| Style | Look |
| --- | --- |
| `"comic"` | bold navy outline, full colours |
| `"storybook"` | outline in a darker shade of each colour, soft gradients |
| `"watercolor"` | light centre, darker edge, delicate outline |
| `"greyscale"` | shades of grey like a pencil drawing, for black-and-white copies |

![One person in all four styles](https://raw.githubusercontent.com/lkoehl/classmates/v0.1.0/docs/assets/styles.png)

## A fixed cast

Define the people of a series once and spread them with `..`; the expression
is added per picture:

```typ
#import "@preview/classmates:0.1.0": classmate

#let cast = (
  emil: (hair: "short", top: "hoodie"),
  aylin: (hair: "long", hair-color: "black", skin: 2, extras: "headband"),
)

#classmate(..cast.aylin, expression: "surprised")
```

## In your own drawings

```typ
#import "@preview/cetz:0.5.3": canvas, draw
#import "@preview/classmates:0.1.0": cetz-classmate

#canvas(length: 0.5cm, {
  draw.rect((-3, -2.2), (9, 2), fill: luma(245), stroke: 0.4pt + luma(180), radius: 0.3)
  cetz-classmate((0, 0.3), hair: "long", extras: "glasses")
  cetz-classmate((6, 0.3), hair: "spiky", hair-color: "blond", style: "storybook")
})
```

![Two portraits inside a CeTZ drawing](https://raw.githubusercontent.com/lkoehl/classmates/v0.1.0/docs/assets/scene.png)

## Error messages

Every argument is checked, and a typo gets a suggestion:

```
classmates.classmate: `hair: "lnog"` is not a valid value – did you mean `"long"`? allowed: …
```

## Licence

MIT, see [LICENSE](LICENSE). All drawings are part of the package and
covered by the same licence.
