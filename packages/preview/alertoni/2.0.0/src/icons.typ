// I did not create these icons, these were taken from https://tabler.io/icons
// and the variable names are equal to their icon name on Tabler.io!



#let info-circle(color, ..args) = image(bytes(
  `<svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="`.text
    + color.to-hex()
    + `" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" class="icon icon-tabler icons-tabler-outline icon-tabler-info-circle">
	<path stroke="none" d="M0 0h24v24H0z" fill="none" />
	<path d="M3 12a9 9 0 1 0 18 0a9 9 0 0 0 -18 0" />
	<path d="M12 9h.01" />
	<path d="M11 12h1v4h1" />
</svg>`.text,
), ..args)


#let alert-triangle(color, ..args) = image(bytes(
  `<svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="`.text
    + color.to-hex()
    + `" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" class="icon icon-tabler icons-tabler-outline icon-tabler-alert-triangle">
	<path stroke="none" d="M0 0h24v24H0z" fill="none" />
	<path d="M12 9v4" />
	<path d="M10.363 3.591l-8.106 13.534a1.914 1.914 0 0 0 1.636 2.871h16.214a1.914 1.914 0 0 0 1.636 -2.87l-8.106 -13.536a1.914 1.914 0 0 0 -3.274 0" />
	<path d="M12 16h.01" />
</svg>`.text,
), ..args)


#let exclamation-circle(color, ..args) = image(bytes(
  `<svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="`.text
    + color.to-hex()
    + `" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" class="icon icon-tabler icons-tabler-outline icon-tabler-exclamation-circle">
	<path stroke="none" d="M0 0h24v24H0z" fill="none" />
	<path d="M3 12a9 9 0 1 0 18 0a9 9 0 1 0 -18 0" />
	<path d="M12 9v4" />
	<path d="M12 16v.01" />
</svg>`.text,
), ..args)

#let bulb(color, ..args) = image(bytes(
  `<svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="`.text
    + color.to-hex()
    + `" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" class="icon icon-tabler icons-tabler-outline icon-tabler-bulb">
	<path stroke="none" d="M0 0h24v24H0z" fill="none" />
	<path d="M3 12h1m8 -9v1m8 8h1m-15.4 -6.4l.7 .7m12.1 -.7l-.7 .7" />
	<path d="M9 16a5 5 0 1 1 6 0a3.5 3.5 0 0 0 -1 3a2 2 0 0 1 -4 0a3.5 3.5 0 0 0 -1 -3" />
	<path d="M9.7 17l4.6 0" />
</svg>`.text,
), ..args)

#let traffic-cone(color, ..args) = image(bytes(
  `<svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="`.text
    + color.to-hex()
    + `" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" class="icon icon-tabler icons-tabler-outline icon-tabler-traffic-cone">
	<path stroke="none" d="M0 0h24v24H0z" fill="none" />
	<path d="M4 20l16 0" />
	<path d="M9.4 10l5.2 0" />
	<path d="M7.8 15l8.4 0" />
	<path d="M6 20l5 -15h2l5 15" />
</svg>`.text,
), ..args)


#let check(color, ..args) = image(bytes(
  `<svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="`.text
    + color.to-hex()
    + `" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" class="icon icon-tabler icons-tabler-outline icon-tabler-check">
	<path stroke="none" d="M0 0h24v24H0z" fill="none" />
	<path d="M5 12l5 5l10 -10" />
</svg>`.text,
), ..args)

#let x(color, ..args) = image(bytes(
  `<svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="`.text
    + color.to-hex()
    + `" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" class="icon icon-tabler icons-tabler-outline icon-tabler-x">
	<path stroke="none" d="M0 0h24v24H0z" fill="none" />
	<path d="M18 6l-12 12" />
	<path d="M6 6l12 12" />
</svg>`.text,
), ..args)

#let tools(color, ..args) = image(bytes(
  `<svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="`.text
    + color.to-hex()
    + `" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" class="icon icon-tabler icons-tabler-outline icon-tabler-tools">
	<path stroke="none" d="M0 0h24v24H0z" fill="none" />
	<path d="M3 21h4l13 -13a1.5 1.5 0 0 0 -4 -4l-13 13v4" />
	<path d="M14.5 5.5l4 4" />
	<path d="M12 8l-5 -5l-4 4l5 5" />
	<path d="M7 8l-1.5 1.5" />
	<path d="M16 12l5 5l-4 4l-5 -5" />
	<path d="M16 17l-1.5 1.5" />
</svg>`.text,
), ..args)
