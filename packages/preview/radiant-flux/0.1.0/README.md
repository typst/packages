# Typst package radiant-flux

[GitHub byteofsoren/typst-radiant-flux.](https://github.com/byteofsoren/typst-radiant-flux)
**Updated README.md** for the `radiant-flux` Typst package (based on the actual source files in the repo).

Function names and signatures now match the code. Documentation follows the requested section + argument table + description format (with spelling/clarity fixes). The example at the bottom is also updated to use the real function names.

```markdown
# Typst package radiant-flux

[GitHub byteofsoren/typst-radiant-flux](https://github.com/byteofsoren/typst-radiant-flux)

This package contains helper functions for everyday electronics engineering work in Typst: unit formatting, E-series resistor selection, PCB design calculations (IPC clearance, trace resistance/width, via current), unit conversion, and document helpers.

# Usage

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

#show: flux-title.with("Test", "Magnus Sörensen")

= Test
my test page
#let U = 1500 // Volt
#let I = 10   // Ampere
#let P = U * I
The total power at #format(U, "v") and #format(I, "a") is #format(P, "w").

#let R1 = 1000
#let R2 = 1200
#let Uout = U * (R1 / (R1 + R2))

Using the voltage divider:
$
  V_("out") = V_("in") \cdot \frac{R_1}{R_1 + R_2} = #U \cdot \frac{#R1}{#R1 + #R2}
$
Thus:
$
  V_("out") = #round(Uout)
$

= Resistor selection
#let Rold = 234.126
#let Rnew = round-to-e(e-base.E24, Rold)
Closest E24 value to #format(Rold, "r") is #Rnew.display

= PCB design
#let voltage = 400
#let clearance = ipc-clearance(voltage)
#clearance

#let trace-resistance = pcb-trace-resistance(
  mm-to-cm(70),
  mm-to-cm(40),
  oz-to-cm(3),
)
Trace resistance: #format(trace-resistance, "r")

#let result = pcb-trace-width(65, 20, 3, 5)
#result.text-body
Trace width ≈ #round(result.trace-width) mm  
Resistance ≈ #format(result.trace-resistance, "r")
```

---

The package is still expanding. Pull requests and suggestions are welcome.

```

You can copy this directly into your `README.md`. Let me know if you want any function’s description expanded or the example further refined.
