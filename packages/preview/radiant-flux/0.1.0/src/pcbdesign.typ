#import "unitconverter.typ": *
#import "./resistors.typ": *
// IPC-2221B Table 6-1 + IPC-9592B clearance.
// Voltage is DC or AC peak, in volts. Not a substitute for the standard.
#let ipc-clearance(voltage) = {
  let v = float(voltage)
  assert(v >= 0, message: "voltage must be >= 0")

  // (upper bound V, (B1, B2, B3, B4, A5, A6, A7) in mm)
  let bands = (
    (15, (0.05, 0.1, 0.1, 0.05, 0.13, 0.13, 0.13)),
    (30, (0.05, 0.1, 0.1, 0.05, 0.13, 0.25, 0.13)),
    (50, (0.1, 0.6, 0.6, 0.13, 0.13, 0.4, 0.13)),
    (100, (0.1, 0.6, 1.5, 0.13, 0.13, 0.5, 0.13)),
    (150, (0.2, 0.6, 3.2, 0.4, 0.4, 0.8, 0.4)),
    (170, (0.2, 1.25, 3.2, 0.4, 0.4, 0.8, 0.4)),
    (250, (0.2, 1.25, 6.4, 0.4, 0.4, 0.8, 0.4)),
    (300, (0.2, 1.25, 12.5, 0.4, 0.4, 0.8, 0.8)),
    (500, (0.25, 2.5, 12.5, 0.8, 0.8, 1.5, 0.8)),
  )
  let slopes = (0.0025, 0.005, 0.025, 0.00305, 0.00305, 0.00305, 0.00305)
  let labels = (
    [B1 internal conductors],
    [B2 external, uncoated, sea level–3050 m],
    [B3 external, uncoated, over 3050 m],
    [B4 external, permanent polymer coating],
    [A5 external conductors, conformal coating],
    [A6 component lead, uncoated, ≤3050 m],
    [A7 component lead, conformal coating],
  )

  let mm = if v > 500 {
    let base = bands.last().at(1)
    base.zip(slopes).map(((b, s)) => b + (v - 500) * s)
  } else {
    bands.find(band => v <= band.at(0)).at(1)
  }

  // IPC-9592B, from the Altium table on that page.
  let ipc9592 = if v < 15 { 0.13 } else if v < 30 { 0.25 } else if v < 100 { 0.1 + 0.01 * v } else { 0.6 + 0.005 * v }

  let fmt(x) = str(calc.round(x, digits: 3))
  let mil(x) = x / 0.0254

  table(
    columns: (1.6fr, auto, auto),
    align: (left, right, right),
    stroke: 0.5pt,
    inset: 6pt,
    table.header([*Category*], [*mm*], [*mil*])[#strong[IPC-2221B at ] #v #strong[V peak]],
    ..labels.zip(mm).map(((name, x)) => (name, fmt(x), fmt(mil(x)))).flatten(),
    table.hline(),
    [*IPC-9592B power conversion*], fmt(ipc9592), fmt(mil(ipc9592)),
  )
}

// PCB trace resistance calculator
// The formula:
//    Resistance = ρ × L / (W × T)
// Where:
// ρ: is the resistivity and at 25°C the p=1.724 × 10⁻⁶ Ω·cm
// L: Length in cm
// W: Trace with cm
// T: Trace height cm
#let pcb-trace-resistance(length-cm, width-cm, height-cm) = {
  return (1.724 * calc.pow(10, -6) * length-cm) / (width-cm * height-cm)
}



// Via holes has there own problems in high power PCB's.
// This function calculates the aria of the via dependent on the plating.
// D is the Diameter of the via
// t is the plating thickness of the via (typically 20um for clas 2 or 25um for clas 3 via)
// So if the pcb uses a 0.5mm via and the standard 20um class 2 via we get the aria:
// A ≈ pi * 0.5 * 0.025 = 0.0125 mm2
#let viaaria(d, t) = calc.pi * d * t

// To calculate what current a via can take use the IPC-2221 standard to
// Arguments:
// via-type: String ether "external" or buried.
// via-dt: Change in temperature
// via-aria-mm: Is the diameter of the drill hole.
//
// via-type affects the k value dependent if the via is buried or exposed.
// k = 0.048 for Through-Hole Vias (surface-exposed)
// k = 0.024 for Buried / Blind Vias (fully embedded)
#let current-rating-for-via(via-type, via-dt, via-diam-mm) = {
  let via-aria-mm = calc.pi * calc.pow(via-diam-mm / 2, 2)
  let via-aria-mil2 = mm2-to-mil2(via-aria-mm)
  let via-is-external = (via-type == "exposed" or via-type == "e")
  let c = 0.725
  let k = 0.024
  if via-is-external {
    k = 0.048
  }
  return k * calc.pow(via-dt, k) * calc.pow(via-aria-mil2, c)
}


// Given the parameters it trace-with function calculates the trace width.
// The parameters:
//  Current: in Ampere.
//  trace-type: Is the signal on a Internal or external layer?
//  dT: The expected temperature rice.
//  Via diameter in mm.
//  signal-in-name: Give the in voltage and out voltage its own name.
//  signal-out-name: Give the in voltage and out voltage its own name.
// The output is an text body containing the necessary calculations.
// Return:
//  #{
//    trace-with: mm,
//    trace-resistance: ohm
//    trace-temp: degree C,
//  }
#let pcb-trace-width(
  current,
  dt,
  thickness-oz,
  length-cm,
  ambient-temp: 25,
  trace-type: "external",
  via-mm: 0.5,
  signal-in-name: $V_("in")$,
  signal-out-name: $V_("out")$,
) = {
  let external-layer = (trace-type == "external")
  let k = if external-layer { 0.048 } else { 0.024 }
  let b = 0.44
  let c = 0.725
  let kdisp = k
  let bdisp = b
  let cdisp = c
  let trice = dt
  let toz = thickness-oz
  let absolute-temperature = ambient-temp + trice

  let trace-aria-mils = calc.pow(current / (k * calc.pow(trice, b)), 1 / c)
  let trace-width-mils = trace-aria-mils / (toz * 1.378)
  let trace-width-mm = mil-to-mm(trace-width-mils)
  let power-trace-resistance = round(
    pcb-trace-resistance(length-cm, mm-to-cm(trace-width-mm), oz-to-cm(toz)),
    digits: 6,
  )

  let text-body = [
    = Trace with calculation.
    As #signal-in-name and #signal-out-name can deliver large amount of current the trace with of those tracks is of the importance.
    The required aria for the current on those traces can be calculated with:
    $
      A_("mil") = (frac(I, k dot Delta Tau_("Rice")^b))^frac(1, c)
    $<eq.trace-aria-mils>
    Where:
    / I: is the current.
    / $Delta Tau_("Rice")$: Is the temperature rice above the ambient temperature of $25 degree C$ in $degree C$.
    / k, b, c: Are constants resulting from curve fitting to the IPC-2221 curves.
    IPC-2221 expects the these values for k, b and c dependent on if the goal is external or internal copper layer:
    / Internal layers: Expects that $k=0.024$, $b=0.44$ and $c=0.725$
    / External layers: Expects that $k=0.048$, $b=0.44$ and $c=0.725$


      When we know the aria in mils we want to know the with of the expected trace.

    $
      W_("mil") = frac(A_("mil"), t_("Oz") dot 1.378)
    $<eq.trace-width-mils>

    Where the variables:
    / $W_("mil")$: With of the trace in mils.
    / $A_("mil")$: is the aria in mil.
    / $t_("Oz")$: is the copper thickness in Oz.

    In this case we expect that the PCB is using
    #if external-layer { [external ] } else { [internal ] }
    layers for the #signal-in-name as this is the longest trace on the PCB.

    By using the following previously mentioned parameters and the boards defining parameters, the following is our setup:
    / IPC-2221 parameters: $k=#kdisp$, $b=#bdisp$ and $c=#cdisp$
    / Current draw: $I_("max") = #current A$
    / Thermal increase: $Delta Tau_("Rise") = #trice degree C$ giving a total temperature as follow:
    $
      t_("Ambient") + Delta Tau_("Rice") = #ambient-temp + #trice = #absolute-temperature degree C
    $<eq.total-thermal>

    Then with the IPC-2221 parameters, current and thermal rice the aria from @eq.trace-aria-mils becomes:
    $
      A_("mil") = (frac(I, k dot Delta Tau_("Rice")^b))^frac(1, c) = (frac(
          #round(current)"A",
          kdisp"" dot trice""^bdisp
        ))^frac(1, cdisp"") \
      A_("mil") = #round(trace-aria-mils)
    $<eq.Thermalrise>

    We also the thickness of the PCB trace to $t_("Oz")=#toz"Oz"$ then with that trace with from @eq.trace-width-mils in mils becomes:
    $
      W_("mil") = frac(A_("mil"), t_("Oz") dot 1.378) = frac(#round(trace-aria-mils)"mil"^2, toz"Oz" dot 1.378) \
      W_("mil") = #round(trace-width-mils) " mil"
    $
    Metric conversion of the trace width:
    $
      W_("mm") = W_("mil") * 0.0254 = #round(trace-width-mils) * 0.0254 = #round(trace-width-mm) "mm"
    $

    == PCB trace resistance
    With a $#toz"Oz"$ board with the length $#length-cm"cm"$ and a with of #round(mm-to-cm(trace-width-mm))cm we get the trace resistance as follow:
    #let length-cm-ro = round(length-cm)
    #let width-cm = round(mm-to-cm(trace-width-mm))
    #let toz-cm = round(oz-to-cm(toz), digits: 6)
    $
      R=1.724 dot 10^(-6) dot frac("L", "W" dot "H") \
      R=1.724 dot 10^(-6)
      dot frac(#length-cm-ro" cm", #width-cm" cm" dot #toz-cm" cm") \
      = #format(power-trace-resistance, "r")
    $

    == Conclusion for trace width
    In conclusion with the given parameters:
    / Current: #format(current, "I")
    / Length of the PCB: #round(length-cm)cm
    / Copper thickness: #round(toz)Oz
    That gives:
    / With of the copper trace: #round(trace-width-mm)mm
    / Trace resistance: #format(power-trace-resistance, "r")
  ]
  return (
    trace-with: trace-width-mm,
    trace-resistance: power-trace-resistance,
    trace-temp: absolute-temperature,
    text-body: text-body,
  )
} // End of FUNCTION
