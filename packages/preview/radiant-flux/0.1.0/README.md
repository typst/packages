# Typst package radiant-flux

[GitHub byteofsoren/typst-radiant-flux.](https://github.com/byteofsoren/typst-radiant-flux)

This package contains several helper functions that I use every day as an electronics engineer.
Helpers for electronics design, PCB work, resistors, unit conversion, and related calculations in Typst.

## Usage

These are some of the functions available in the package right now but its expanding as I go.

| Function | Usage|
|---|---|
| `#format(value, kind)` | Formats the value to displayable value. |
| `#E(base, R)` | Finds the closest Ebase resistor in a particualar resistor |
| `#Ebase` | Contains the bases for the `#E(base, R)` function. |
| `#round(x, digits: 2)` | Rounds down to closest digit. |
| `#flux-title(title, author, ...)` | Used to make the title header. |
| `#columnfigure(data, caption: [])` | Showing images side by side |
|  |  side can be an hassle in typst |
| | Data is a list of images |
| `#ipc-clerance(voltage)` |  Shows an IPC-2221B table for that particular voltage |
| `#viaaria(D, t)` | This function calculates the aria of the via  |
|  | dependent on the plating D is diameter, t is the plating  |
|  | usually 20um for class 2 via.  |
|  | the expected  resistance for a copper |
|  |  foil pcb trace. |
| `#PCBtraceresistance(Length_cm, Width_cm, Height_cm)` | Caclulates  |
| `#PCBtrace-with(current, dT, thikness-oz, lingth-cm)` | This function caclulates the needed trace with |
| ` ambient-temp: 25, ` | by the given parameters like current, change in temperature, thickness of the |
| ` trace-type: 'external', ` |  copper and if the copper is external or internal. |
| ` via-mm: 0.5, ` |  |
| `signal-in-name: $V_("in")$,` |  |
| `signal-out-name: $V_("out")$),` |  |
| `#Currentvia(k, dT, A)` | Max current a via can take  |
| `#miltomm(mil)` | Mils to mm. |
| `#mil2tomm2(mil2)` | Mils square to milimeter square.  |
| `#mm2tomil2(mm2)` | Milimeter square to mils square  |
| `#mmtocm(mm)` |  |
| `#umtocm(um)` |  |
| `#Oztoum(Oz)` |  |
| `Oztomm(Oz)` |  |
| `Oztocm(OZ)` |  |
| `#youtube-title(` |  |
| `title,` |  |
| `channel_name,` |  |
| `url,` |  |
| `url_lable,` |  |
| `subtitle,` |  |
| `subtitle_size: 1.8em)` |  Shows a you tube headder with qr code. |
| ` ` |  |

## Example

```typ
#import "@preview/radiant-flux:0.1.0": *

#show: flux-title.with("Test", "Magnus Sörensen")

= Test
my test page
#let U = 1500 //Volt
#let I = 10   //Ampere
#let P = U * I  //Watt
The total power from the project at #format(U, "V") and #format(I, "A") is #format(P, "W").

#let R1 = 1000
#let R2 = 1200
#let Uut = U * (R1 / (R1 + R2))

Using the voltage divider from:
$
  V_("out") = V_("in") dot frac("R1", "R2" + "R1") = #U dot #R1/(R2+R1)
$
Thus:
$
  V_("out") = #round(Uut)
$

= Resistor
#let Rold = 234.126
#let Rnew = E(Ebase.E24, Rold)
#assert(Rnew.value == 240, message: "Rvalue was not calculated correctly at E24")
Find the resistor in the E24 range that fits the value #format(Rold, "R") programmatically by using the function #Rnew.display

= PCB design
#let voltage = 400
#let clerance = ipc-clearance(voltage)
#let trace_width = 40
#let trace_length = 70
#let trace_height_oz = 3
#let trace_height = Oztocm(trace_height_oz)
#let trace_resistance = PCBtraceresistance(mmtocm(trace_length), mmtocm(trace_width), trace_height)
Using ipc-clearance function for #format(voltage, "v") gives a clearance table like this:
#clerance

Assuming a PCB trace with the following shape:
/ Trace width: #mmtocm(trace_width)CM
/ Trace length: #mmtocm(trace_length)CM
/ Trace Height: #trace_height_oz Oz in cm  #trace_height CM

Thus under those conditions the trace resistance is #format(trace_resistance, "r")

Calculate the min trace with and the trace resistance for a trace that has 65A, 20C, 3oz and 5 cm long copper trace.
#let test = PCBtrace-width(65, 20, 3, 5)
#test.text-body
Trace with #round(test.trace-with) mm has the resistance of #format(test.trace-resistance, "r") that gives the total temperature of #format(test.trace-temp, "c")


// example usage here
