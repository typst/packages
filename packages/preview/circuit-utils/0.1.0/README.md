# circuit-utils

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
| `#circuit-document(title, author, ...)` | Used to make the title header. |
| `#columnfigure(data, caption: [])` | Showing images side by side |
|  |  side can be an hassle in typst |
| | Data is a list of images |
| `#ipc-clerance(voltage)` |  Shows an IPC-2221B table for that particular voltage |
| `#viaaria(D, t)` | This function calculates the aria of the via  |
|  | dependent on the plating D is diameter, t is the plating  |
|  | usually 20um for class 2 via.  |
| `#PCBtraceresistance(Length_cm, Width_cm, Height_cm)` | Caclulates   |
|  | the expected  resistance for a copper |
|  |  foil pcb trace. |
| `#Currentvia(k, dT, A)` | Max current a via can take  |
| `#miltomm(mil)` | Mils to mm. |
| `#mil2tomm2(mil2)` | Mils square to milimeter square.  |
| `#mm2tomil2(mm2)` | Milimeter square to mils square  |
| `#mmtocm(mm)` |  |
| `#umtocm(um)` |  |
| `#Oztoum(Oz)` |  |
| `Oztomm(Oz)` |  |
| `Oztocm(OZ)` |  |
| `#youtube(` |  |
| `title,` |  |
| `channel_name,` |  |
| `url,` |  |
| `url_lable,` |  |
| `subtitle,` |  |
| `subtitle_size: 1.8em)` |  Shows a you tube headder with qr code. |
| ` ` |  |
| ` ` |  |

## Example

```typ
#import "@local/circuit-utils:0.1.0": *

#show: circuit-docment.with("Test", "Magnus Sörensen")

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

// example usage here
