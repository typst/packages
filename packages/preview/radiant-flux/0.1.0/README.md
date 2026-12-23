# Typst package radiant-flux

[GitHub byteofsoren/typst-radiant-flux](https://github.com/byteofsoren/typst-radiant-flux)

This package contains helper functions for everyday electronics engineering work in Typst: unit formatting, E-series resistor selection, PCB design calculations (IPC clearance, trace resistance/width, via current), unit conversion, and document helpers.

# Usage

At the head of your document write:

```typ
#import "@preview/radiant-flux:0.1.0": *
```

---

## format()

| Argument | Type | Description |
|----------|------|-------------|
| `value` | `int` or `float` | The numeric value to format |
| `kind` | `string` | Unit kind (e.g. `"v"`, `"a"`, `"w"`, `"r"`, `"ohm"`, `"hz"`, `"c"`, etc.) |

### Description for the format() function

Formats a number with the appropriate SI prefix and unit symbol for display in documents.  
Example: `format(1500, "v")` → `1.5kV`.

---

## e-base

Dictionary containing the E-series bases currently supported.

- `e-base.E24` — E24 series bases

---

## round-to-e()

| Argument | Type | Description |
|----------|------|-------------|
| `base` | array | E-series base (e.g. `e-base.E24`) |
| `r` | `float` | Target resistance (must be > 0) |

### Description for the round-to-e() function

Finds the closest standard resistor value from the given E-series.  
Returns a quantity dictionary with `.value` and `.display`.

---

## round()

| Argument | Type | Description |
|----------|------|-------------|
| `x` | `int` or `float` | Number to round |
| `digits` | `int` | Number of decimal places (default: `2`) |

### Description for the round() function

Rounds a number to the specified number of digits using Typst’s `calc.round`.

---

## flux-title()

| Argument | Type | Description |
|----------|------|-------------|
| `title` | content/string | Document title |
| `author` | content/string | Author name |
| `subtitle` | string | Optional subtitle (default: `""`) |
| `title-size` | length | Title font size (default: `2.8em`) |
| `subtitle-size` | length | Subtitle font size (default: `1.8em`) |
| `body` | content | Document body |

### Description for the flux-title() function

Creates a centered title header with title, optional subtitle, author, and today’s date.  
Intended to be used with `#show: flux-title.with(...)`.

---

## column-figure()

| Argument | Type | Description |
|----------|------|-------------|
| `data` | array of dictionaries | Each dict should contain `image` and `caption` |
| `caption` | content | Overall figure caption (default: empty) |

### Description for the column-figure() function

Places multiple images side-by-side in a grid, each with its own sub-caption (a, b, c…).  
Useful when side-by-side figures are needed.

---

## youtube-title()

| Argument | Type | Description |
|----------|------|-------------|
| `title` | content/string | Lecture/video title |
| `channel-name` | string | Channel or author name |
| `url` | string | YouTube URL |
| `url-lable` | string | Link text (default: `"Youtube"`) |
| `title-size` | length | Title size (default: `2.8em`) |
| `subtitle` | string | Optional subtitle |
| `subtitle-size` | length | Subtitle size (default: `1.8em`) |
| `body` | content | Document body |

### Description for the youtube-title() function

Creates a header with channel name, title, optional subtitle, and a QR code linking to the YouTube video.  
Requires the `cades` package for QR codes.

---

## ipc-clearance()

| Argument | Type | Description |
|----------|------|-------------|
| `voltage` | `int` or `float` | Peak voltage (DC or AC peak) in volts |

### Description for the ipc-clearance() function

Returns an IPC-2221B clearance table (plus IPC-9592B power-conversion value) for the given voltage.  
Not a substitute for the official standard.

---

## pcb-trace-resistance()

| Argument | Type | Description |
|----------|------|-------------|
| `length-cm` | `float` | Trace length in cm |
| `width-cm` | `float` | Trace width in cm |
| `height-cm` | `float` | Copper thickness in cm |

### Description for the pcb-trace-resistance() function

Calculates the DC resistance of a copper PCB trace using the formula  
\( R = \rho \cdot L / (W \cdot T) \)  
with \(\rho = 1.724 \times 10^{-6}\,\Omega\cdot\text{cm}\) at 25 °C.

---

## viaaria()

| Argument | Type | Description |
|----------|------|-------------|
| `d` | `float` | Via drill diameter (mm) |
| `t` | `float` | Plating thickness (mm), typically 0.020–0.025 mm |

### Description for the viaaria() function

Calculates the approximate copper cross-sectional area of a plated via  
(\( A \approx \pi \cdot d \cdot t \)).

---

## current-rating-for-via()

| Argument | Type | Description |
|----------|------|-------------|
| `via-type` | `string` | `"exposed"`, `"e"`, or `"buried"` |
| `via-dt` | `float` | Allowed temperature rise (°C) |
| `via-diam-mm` | `float` | Drill diameter in mm |

### Description for the current-rating-for-via() function

Estimates the maximum continuous current a via can carry according to IPC-2221-style formulas.  
Uses different \(k\) constants for exposed vs. buried vias.

---

## pcb-trace-width()

| Argument | Type | Description |
|----------|------|-------------|
| `current` | `float` | Current in amperes |
| `dt` | `float` | Temperature rise (°C) |
| `thickness-oz` | `float` | Copper thickness in oz |
| `length-cm` | `float` | Trace length in cm |
| `ambient-temp` | `float` | Ambient temperature (default: `25`) |
| `trace-type` | `string` | `"external"` or `"internal"` (default: `"external"`) |
| `via-mm` | `float` | Via diameter for reference (default: `0.5`) |
| `signal-in-name` | content | Name for input signal (default: \(V_{\text{in}}\)) |
| `signal-out-name` | content | Name for output signal (default: \(V_{\text{out}}\)) |

### Description for the pcb-trace-width() function

Calculates the minimum recommended trace width (IPC-2221) for a given current and temperature rise, plus the resulting trace resistance.  
Returns a dictionary containing:

- `trace-width` (mm)
- `trace-resistance` (Ω)
- `trace-temp` (°C)
- `text-body` (formatted Typst content with the full calculation)

---

## Unit conversion functions

| Function | Arguments | Description |
|----------|-----------|-------------|
| `mil-to-mm(mil)` | mil | Mils → millimeters |
| `mil2-to-mm2(mil2)` | mil² | Square mils → square millimeters |
| `mm2-to-mil2(mm2)` | mm² | Square millimeters → square mils |
| `mm-to-cm(mm)` | mm | Millimeters → centimeters |
| `um-to-cm(um)` | µm | Micrometers → centimeters |
| `oz-to-um(oz)` | oz | Copper oz → micrometers |
| `oz-to-mm(oz)` | oz | Copper oz → millimeters |
| `oz-to-cm(oz)` | oz | Copper oz → centimeters |

---

## Example

```typ
#import "@preview/radiant-flux:0.1.0": *

#show: flux-title.with("Radiant Flux Test case", "Magnus Sörensen")

= Test
my test page
#let U = 1500 //Volt
#let I = 10   //Ampere
#let P = U * I  //Watt
The total power from the project at #format(U, "V") and #format(I, "A") is #format(P, "W").

#let R1 = 1000
#let R2 = 1200
#let u-ut = U * (R1 / (R1 + R2))

Using the voltage divider from:
$
  V_("out") = V_("in") dot frac("R1", "R2" + "R1") = #U dot #R1/(R2+R1)
$
Thus:
$
  V_("out") = #format(u-ut, "v")
$

= Resistor
#let r-old = 234.126
#let r-new = round-to-e(e-base.E24, r-old)
#assert(r-new.value == 240, message: "Rvalue was not calculated correctly at E24")
Find the resistor in the E24 range that fits the value #format(r-old, "R") programmatically by using the function #r-new.display

= PCB design
#let voltage = 400
#let clerance = ipc-clearance(voltage)
#let trace-width = 40
#let trace-length = 70
#let trace-height-oz = 3
#let trace-height = oz-to-cm(trace-height-oz)
#let trace-resistance = pcb-trace-resistance(mm-to-cm(trace-length), mm-to-cm(trace-width), trace-height)
Using ipc-clearance function for #format(voltage, "v") gives a clearance table like this:
#clerance

Assuming a PCB trace with the following shape:
/ Trace width: #mm-to-cm(trace-width)CM
/ Trace length: #mm-to-cm(trace-length)CM
/ Trace Height: #trace-height-oz Oz in cm  #trace-height CM

Thus under those conditions the trace resistance is #format(trace-resistance, "r")

= Current rating for via
#let via-type = "exposed"
#let temperature-change = 30
#let via-diam-mm = 2
#let via = current-rating-for-via(via-type, temperature-change, via-diam-mm)
Assuming we have a #via-type via and we except an temperature change of #format(temperature-change, "c") and
a via of size #via-diam-mm mm then the via could support up to #round(via) Ampere.


#let test = pcb-trace-width(65, 20, 3, 5)
#test.text-body

Trace with #round(test.trace-with) mm has the resistance of #format(test.trace-resistance, "r") that gives the total temperature of #format(test.trace-temp, "c")


```

---

The package is still expanding. Pull requests and suggestions are welcome.
