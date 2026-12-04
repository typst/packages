![The banner of the package, which says "Alertoni" with each syilable split up and put into separate callout boxes](docs/banner.svg)

# Alertoni

A Typst package that introduces callouts with three different styles and various types. In addition, the package also supports custom styles, types and icon sets.


- Read more on how to use it and other functionality in the [Manual](./docs/manual.pdf).

## Quick Examples

```typst
#import "@preview/alertoni:2.0.0" as at
```

### All Predefined Types

```typst
#at.callout(type: types.info, [])
#at.callout(type: types.warning, [])
#at.callout(type: types.important, [])
#at.callout(type: types.caution, [])
#at.callout(type: types.tip, [])
#at.callout(type: types.correct, [])
#at.callout(type: types.incorrect, [])
#at.callout(type: types.example, [])
```

![a collection of all types with the default style `"minimal"`](docs/images/all-types.png)

### All Predefined Styles

**Note**: you can add your own style. Refer to the manual.

```typst
#at.callout(
    style: at.styles.minimal, [Style `"minimal"`]
)

#at.callout(
    style: at.styles.quarto, [Style `"quarto"`]
)

#at.callout(
    style: at.styles.compact, [Style `"compact"`]
) -- it is also an inline style.
```

![a collection of all callout styles](docs/images/all-styles.png)


Types can also be langnuage specific and is explained in the manual.
