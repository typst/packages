# Stacked

Package for stacks of cubes (simple or more complex) and dices (dice-face from eric1102 on Discord, with his permission, 3d and throws). Inspired by the LaTeX packages tikz3d-fr and ProfCollege and using cetz:0.5.2 (and suiji). A few colormaps (most from lilaq) are also defined. Two functions help-en and help-fr may be used to get help about a function or a parameter (ex: #help-fr("throws") or #help-en("pile(side)")). The manuals and the help functions are made with help from tidy.

The update adds many functions for representing solids (polyhedra, cones, cylinders, spheres and the globe), their cross-sections by a plane (defined either by three points or by the four coefficients of its Cartesian equation), and their nets. 

[![MIT License](https://img.shields.io/badge/license-MIT-blue)](LICENSE.txt)
[![User Manual](https://img.shields.io/badge/manual-.pdf-teal)][french manual]
[![User Manual](https://img.shields.io/badge/manual-.pdf-purple)][english manual]

## Installing

Install stacked by cloning it or importing like this:

```typ
#import "@preview/stacked:0.2.1": cube

#canvas(z:(-.5,-.5),{
  import draw:*
  cube((),c:(teal,blue,gray),border-stroke: white)
})
```

<div align="center">
  <img alt="exemple simple de cube" src="Exemples/cube.svg" style="max-width: 100%; padding: 10px 10px; box-shadow: 1pt 1pt 10pt 0pt #AAAAAA; border-radius: 4pt; box-sizing: border-box; background: white">
</div>

## Stacks of cubes

The functions pile and building work differently.

+ For pile, the arguments (or array) `54321, 3112, 2112, 11111` corresponds to a grid like definition by heights (back to front in each "number" or string or array then left to right) : 

  <div align="center">
    <img alt="explication de la construction" src="Exemples/grid-def.png" style="max-width: 100%; padding: 10px 10px; box-shadow: 1pt 1pt 10pt 0pt #AAAAAA; border-radius: 4pt; box-sizing: border-box; background: white">
  </div>
  
  which gives :
  
  ```typ
  #import "@preview/stacked:0.2.1": pile
  #pile((54321, 3112, 2112, 11111,purple),border-stroke: true,side: true,light:(15%,0%,40%))#h(1fr)
  #pile(54321, 3112, 2112, 11111,z-spread: 0,iso:true,below-separation: 5)#h(1fr)
  ```
  
  <div align="center">
    <img alt="exemple pile" src="Exemples/pile.svg" style="max-width: 100%; padding: 10px 10px; box-shadow: 1pt 1pt 10pt 0pt #AAAAAA; border-radius: 4pt; box-sizing: border-box; background: white">
  </div>

+ For building, the arguments (or array) `(31670104,23312300,20111200),(11100000,2100000),30200000` corresponds correspond to a definition by "colors" in a color-list (1 for the first color, 2 for the second ... up to "g" for the sixteenth color and 0 to not draw a cube). The first array of integers or strings corresponds to the left-most slice (row by row bottom to top) ... So

  ```typ
  #import "@preview/stacked:0.2.1": building
  
  #building((31670104,23312300,20111200),(11100000,2100000),30200000,color-list: (aqua.mix(blue),red, green,yellow,blue,eastern, purple),border-stroke: true,)
  ```
  
  <div align="center">
    <img alt="exemple building" src="Exemples/building.svg" style="max-width: 100%; padding: 10px 10px; box-shadow: 1pt 1pt 10pt 0pt #AAAAAA; border-radius: 4pt; box-sizing: border-box; background: white">
  </div>

## Getting the views

+ With pile, you can have the front, right and above views at once (or a selection):

  ```typ
  #import "@preview/stacked:0.2.1": pile

  #h(1fr)
  #pile(54321,3212,3212,11111,none,grids:true,solution: true,back-separation: 4,left-separation: 4,plan: true,iso:1,)
  #h(1fr)
  
  #pile(54321,3212,3212,11111,eastern.mix(teal),border-stroke: true,iso:false, shadow: false,disposition: "",grids: true,solution: true,plan: true)
  ```
  
  <div align="center">
    <img alt="exemples des vues avec pile" src="Exemples/pile-views.svg" style="max-width: 100%; padding: 10px 10px; box-shadow: 1pt 1pt 10pt 0pt #AAAAAA; border-radius: 4pt; box-sizing: border-box; background: white">
  </div>

+ With building, you can have all 6 views but it's "necessary" to call the functions made for it:

   ```typ
  #import "@preview/stacked:0.2.1": building, above-view, below-view, right-view, left-view, front-view, back-view

  // An example with visibles holes and a construct and its 6 views:
  #let construct-param = (color-list: (aqua.mix(blue),red, green,yellow,blue,eastern, purple),border-stroke: true,)
  #let construct = ((31670104,23312300,20111200),(11100000,2100000),30200000,)
  
  #building((("21111","xooox","10001","10001","11111"),
    ("30001",0,0,0,"10001"),
    ("40001",0,0,0,"1000g"),
    ("50001",0,0,0,"1000f"),
    ("61111","70001",80001,"90001","abcde")),)#h(1fr)
  #building(..construct,..construct-param,box-args: (baseline:-30%,))#h(1fr)
  #above-view(..construct,..construct-param)#h(1fr)
  #below-view(..construct,..construct-param)
  
  #right-view(..construct,..construct-param)#h(1fr)
  #left-view(..construct,..construct-param)#h(1fr)
  #front-view(..construct,..construct-param)#h(1fr)
  #back-view(..construct,..construct-param)#h(1fr)
  ```
  
  <div align="center">
    <img alt="exemples des vues avec building" src="Exemples/building-views.svg" style="max-width: 100%; padding: 10px 10px; box-shadow: 1pt 1pt 10pt 0pt #AAAAAA; border-radius: 4pt; box-sizing: border-box; background: white">
  </div>

## Random modes with pile

Random by default gives a (3 x 4 x 5) stack, but width, depth and height can be set and there are 4 random modes (n°2 by Claude and 3 calling suiji are recommended) :

```typ
#import "@preview/stacked:0.2.1": pile
#pile(random-mode: 4, plan: true,)
#pile(random: true, width: 4, depth: 3, height: 6, seed: 2,side: true,random-mode: 2,plan: true,) //2
// 2. Mode aléatoire avec Plan de niveau
// #pile(random: true, plan: true, seed: 22,hauteur: 5,random-mode: 1)
// 2. Mode aléatoire avec Plan de niveau
#pile(aleatoire: true, plan: true, seed: 5,hauteur: 5,random-mode: 2,)
// 2. Mode aléatoire avec Plan de niveau
#pile(aleatoire: true, plan: true, seed: 3,random-mode: 3,hauteur: 5)
```
  
<div align="center">
  <img alt="exemples de constructions aléatoires" src="Exemples/pile-random.svg" style="max-width: 100%; padding: 10px 10px; box-shadow: 1pt 1pt 10pt 0pt #AAAAAA; border-radius: 4pt; box-sizing: border-box; background: white">
</div>

## Dices

```typ
#import "@preview/stacked:0.2.1": dice

A simple die (front=1, top=2) and a red one with white dots viewed from the left:

#h(1fr) #dice(front: 1, top: 2,theta: 75,phi: 105, s: 1.5) 
#h(1fr)
// Un dé rouge tourné, avec une vue inversée (gauche)
#dice(front: 6, top: 5, color: red, s: 1.5, vue: "G", dot-color: white)#h(1fr) 
```

<div align="center">
  <img alt="exemples de dés simples" src="Exemples/dices.svg" style="max-width: 100%; padding: 10px 10px; box-shadow: 1pt 1pt 10pt 0pt #AAAAAA; border-radius: 4pt; box-sizing: border-box; background: white">
</div>

```typ
#import "@preview/stacked:0.2.1": throws

// Lancer classique (aligné horizontalement) de 5 dés aléatoires :
Classic throw of 5 random dices :
#throws(5, seed: 42,colors:luma(25%),dot-color: white)

// Lancer mode Yams (accolés) avec liste de couleurs :
Yams mode throw of 4 dices with a list of colors :
#throws(
  4, 
  yams: true,
  yams-h: -.2,
  colors: (red, blue, green, yellow),
  seed: 987,
  s: 1.2,
  vue: "G"
)

// Lancer avec faces explicitement définies (pour du contrôle précis) et vue de gauche :
Throw with chosen faces et view from the left:
#throws(
  3,
  list: ((1, 2), (6, 5), (4, 1)),
  espace-h: -1mm,
  colors: orange,
  vue: "G"
)

// Lancer style Yams (alignement en diagonale 3D partagée) avec couleurs mélangées
Yams mode throw of 5 dices with a list of colors :
#throws(
  5, 
  yams: true, 
  colors: (rgb("ef476f"), rgb("ffd166"), rgb("06d6a0"), rgb("118ab2"), rgb("073b4c")), 
  seed: 999, 
  s: 1.2,
)
```

<div align="center">
  <img alt="exemples de lancers de dés" src="Exemples/throws.svg" style="max-width: 100%; padding: 10px 10px; box-shadow: 1pt 1pt 10pt 0pt #AAAAAA; border-radius: 4pt; box-sizing: border-box; background: white">
</div>

```typ
#import "@preview/stacked:0.2.1": dice-face

#for n in range(1, 7) { dice-face(n) + h(2pt) } #h(1fr)
#for n in range(1, 7) { dice-face(n, fill: black) + h(2pt) } #h(1fr)
#for n in range(1, 7) { dice-face(n, fill: yellow) + h(2pt) } #h(1fr)
#for n in range(1, 7) { dice-face(n, spot-fill: red) + h(2pt) }

#set text(fill: blue)
The die #dice-face(1) shows the number 1.#h(1fr) 
$#dice-face(3) + #dice-face(2) = #dice-face(5)$ #h(1fr)
```

<div align="center">
  <img alt="exemples de dés en 2d" src="Exemples/dice-face.svg" style="max-width: 100%; padding: 10px 10px; box-shadow: 1pt 1pt 10pt 0pt #AAAAAA; border-radius: 4pt; box-sizing: border-box; background: white">
</div>

## Sections of solids

```typ
#import "@preview/stacked:0.2.1": polysection, cylsection, doubleconesection, spheresection, regpolyhedron, regprism, regpyramid

#grid(columns: 5, gutter: 8mm, align: center+horizon,
polysection(0.3, 1, 0.2, 0, vertices: regpolyhedron("dodécaèdre", side: 1.5)),
polysection(vertices: (regprism(5)+regpyramid(5, center: (0,1,0))).dedup(), 1,2,1,-2,length: 1.5cm),
cylsection((0,0.5,0.5),(1,0.3,-0.2),(-0.6,1.4,0.1), plane-names: ("A","B","C"), height: 2.5),
doubleconesection(1,0,0,-0.4, show-radius: true, show-centers: true, show-apex: true, point-labels: (s: $S$, c1: move($O'$,dx:-1em))),
spheresection(0,1,0,-0.5, center: (0,1,0), show-radius: true, show-centers: true, point-labels: (o: $O$, sc: $I$), radius: 2, radius-label: $2$,)
)
```

<div align="center">
  <img alt="sections examples" src="Exemples/sections.svg" style="max-width: 100%; padding: 10px 10px; box-shadow: 1pt 1pt 10pt 0pt #AAAAAA; border-radius: 4pt; box-sizing: border-box; background: white">
</div>

## Globe

```typ
#import "@preview/stacked:0.2.1": globe, globe-view

#grid(columns: 3, gutter: 8mm, align: center+horizon,
globe(..globe-view(lon: 30, lat: 25), radius: 2.6, show-axis: true, show-tropics: true, graticule: 30, points: ("Paris", "Le Caire", "Dakar"), point-labels: (n: $N$)),
globe(..globe-view(lon: 60, lat: 20), radius: 2.6, show-axis: true,
      points: (("city": "Tokyo", angles: true),), point-labels: (o: $O$, g: $G$), show-centers: true),
globe(..globe-view(lon: -30, lat: 15), radius: 2.6, 0,1,0,-1.7, graticule: 30,
      points: (("city": "New York", angles:true), "Rio de Janeiro"), lat-label: $40.7$, lon-label: $-74$)
)
```

<div align="center">
  <img alt="globe examples" src="Exemples/globe.svg" style="max-width: 100%; padding: 10px 10px; box-shadow: 1pt 1pt 10pt 0pt #AAAAAA; border-radius: 4pt; box-sizing: border-box; background: white">
</div>

## Nets and unfolding

```typ
#import "@preview/stacked:0.2.1": *

#cylunfold(steps: (0, 0.4, 1), labels: ($t:0$, $t:0.4$, $t:1$), gap: 1.5, cote-labels: auto, cotes: true)

#polyunfold(vertices: ((-1,-1,-0.6),(1,-1,-0.6),(0,-1,1.1),(-1,1,-0.6),(1,1,-0.6),(0,1,1.1)), steps: (0, .12, 0.5, 1), length: .8cm,root: 1, gap: 2)

#grid(columns: 3, gutter: 16mm, align: horizon,
  polyunfold(vertices: regpolyhedron("icosaèdre", radius: 2), t: 0, length: 0.45cm),
  polyunfold(vertices: regpolyhedron("icosaèdre", radius: 2), view: "top", length: 0.45cm),
)

#stack(dir: ltr, spacing: 20mm,
  polyunfold(steps: (0, 0.5, 1), labels: ($t:0$, $t:0.5$, $t:1$), palette: (red.lighten(60%), green.lighten(60%), blue.lighten(60%), yellow.lighten(60%), orange.lighten(60%), purple.lighten(60%)), length: 0.5cm, gap: 2),
  polyunfold(view: "top", labels: ([view:"top"],), palette: (red.lighten(60%), green.lighten(60%), blue.lighten(60%), yellow.lighten(60%), orange.lighten(60%), purple.lighten(60%)), length: 0.5cm)
)

#grid(columns: 4, column-gutter: 1mm, align: horizon,
  cylunfold(radius: 1.5, height: 2.5, t: 0, cotes: true, cote-labels: (r: auto, h: $H$), length: 0.5cm),
  cylunfold(radius: 1.5, height: 2.5, view: "top", cotes: true, cote-labels: auto, cote-unit: "cm", length: 0.5cm, ),
  coneunfold(radius: 3, height: 4, t:0, cotes: true, cote-labels: auto, cote-unit: "cm", length: 0.5cm,),
  coneunfold(radius: 3, height: 4, view: "top", cotes: true, cote-labels: auto, cote-unit: "cm", length: 0.5cm,),
)
```

<div align="center">
  <img alt="Nets unfolding examples" src="Exemples/nets.svg" style="max-width: 100%; padding: 10px 10px; box-shadow: 1pt 1pt 10pt 0pt #AAAAAA; border-radius: 4pt; box-sizing: border-box; background: white">
</div>

More on these functions in the [french manual](Exemples/stacked-fr.pdf) or the [english manual](Exemples/stacked-en.pdf).

## Contributing

Any contributions are welcome! Just fork the repository and make a pull request.

## Changelog

**0.2.1** :
- add the ability to use the functions for representing solids in a canvas (and not 'standalone') with `as-items: true` ;
- a few parameters are added to use this package with `millefeuille` (a package for Optional Content Groups i.e. pdf layers)

**0.2.0** : adds many functions for representing solids (polyhedra, cones, cylinders, spheres and the globe), their cross-sections by a plane (defined either by three points or by the four coefficients of its Cartesian equation), and their nets (and showing the unfolding).

**0.1.0** : 
- stacks of cubes (with views) ;
- dices (3D and 2D).

[french manual]: Exemples/stacked-fr.pdf
[english manual]: Exemples/stacked-en.pdf