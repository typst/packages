// IPC-2221B Table 6-1 + IPC-9592B clearance.
// Voltage is DC or AC peak, in volts. Not a substitute for the standard.
#let ipc-clearance(voltage) = {
  let v = float(voltage)
  assert(v >= 0, message: "voltage must be >= 0")

  // (upper bound V, (B1, B2, B3, B4, A5, A6, A7) in mm)
  let bands = (
    (15,  (0.05, 0.1,  0.1,  0.05, 0.13, 0.13, 0.13)),
    (30,  (0.05, 0.1,  0.1,  0.05, 0.13, 0.25, 0.13)),
    (50,  (0.1,  0.6,  0.6,  0.13, 0.13, 0.4,  0.13)),
    (100, (0.1,  0.6,  1.5,  0.13, 0.13, 0.5,  0.13)),
    (150, (0.2,  0.6,  3.2,  0.4,  0.4,  0.8,  0.4)),
    (170, (0.2,  1.25, 3.2,  0.4,  0.4,  0.8,  0.4)),
    (250, (0.2,  1.25, 6.4,  0.4,  0.4,  0.8,  0.4)),
    (300, (0.2,  1.25, 12.5, 0.4,  0.4,  0.8,  0.8)),
    (500, (0.25, 2.5,  12.5, 0.8,  0.8,  1.5,  0.8)),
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
  let ipc9592 = if v < 15 { 0.13 }
    else if v < 30 { 0.25 }
    else if v < 100 { 0.1 + 0.01 * v }
    else { 0.6 + 0.005 * v }

  let fmt(x) = str(calc.round(x, digits: 3))
  let mil(x) = x / 0.0254

  table(
    columns: (1.6fr, auto, auto),
    align: (left, right, right),
    stroke: 0.5pt,
    inset: 6pt,
    table.header(
      [*Category*], [*mm*], [*mil*],
    )[#strong[IPC-2221B at ] #v #strong[V peak]],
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
#let PCBtraceresistance(Length_cm, Width_cm, Height_cm) = {
  return (1.724*calc.pow(10, -6) * Length_cm)/(Width_cm * Height_cm)
}



// Via holes has there own problems in high power PCB's. 
// This function calculates the aria of the via dependent on the plating.
// D is the Diameter of the via
// t is the plating thickness of the via (typically 20um for clas 2 or 25um for clas 3 via)
// So if the pcb uses a 0.5mm via and the standard 20um class 2 via we get the aria:
// A ≈ 0.5 * 0.025 = 0.0125 mm2
#let viaaria(D, t)=calc.pi * D * t

// To calculate what current a via can take use the IPC-2221 standard to 
#let Currentvia(k, dT, A)=k * calc.pow(dT, 0.44) * calc.pow(A, 0.725)


// #{
//   let Icurrent = 65.0
//   let k=0.024
//   let kdisp=0.024
//   let b=0.44
//   let bdisp=b
//   let c=0.725
//   let cdisp=c
//   let Trice=50
//   let Ttot = 25+Trice
//   let Viadiam=0.5
//   let Toz=3
//   let centertemp = round(Icurrent/(k*calc.pow(Trice, b)))
//   let Amils = calc.pow(Icurrent/(k*calc.pow(Trice, b)),1/c)
//   let Wmils = Amils/(Toz * 1.378)
//   let Amm = round(mil2tomm2(Amils))
//   let Wmm = round(miltomm(Wmils))
//   let PowerTraceResistance=round(PCBtraceresistance(5, mmtocm(Wmm), Oztocm(Toz)), digits: 6)

//   [
//   = Trace with calculation.
//   As $V_("BATT")$ and $V_("OUT")$ can deliver large amount of current the trace with of those tracks is of the importance.
//   The required aria for the current on those traces can be calculated with:
//   $
//     A_("mil") = (frac(I, k dot Delta Tau_("Rice")^b))^frac(1,c)
//   $<eq.Amils>
//   Where:
//   / I: is the current.
//   / $Delta Tau_("Rice")$: Is the temperature rice above the ambient temperature of $25 degree C$ in $degree C$.
//   / k, b, c: Are constants resulting from curve fitting to the IPC-2221 curves.
//   IPC-2221 expects the these values for k, b and c dependent on if the gola is external or internal copper layer:
//   / Internal layers: Expects that $k=0.024$, $b=0.44$ and $c=0.725$
//   / External layers: Expects that $k=0.048$, $b=0.44$ and $c=0.725$

//   When we know the aria in mils we want to know the with of the expected trace.

//   $
//     W_("mil") = frac(A_("mil"), t_("Oz") dot 1.378)
//   $<eq.Wmils>

//   Where the variables:
//   / $W_("mil")$: With of the trace in mils.
//   / $A_("mil")$: is the aria in mil.
//   / $t_("Oz")$: is the copper thickness in Oz.

//   In this case we expect that the PCB is using external layers for the $V_("Bat")$ as this is the longest trace on the PCB.

//     By using the following previously mentioned parameters and the boards defining parameters, the following is our setup:
//     / IPC-2221 parameters: $k=#k$, $b=#b$ and $c=#c$
//     / Current draw: $I_("max") = #Icurrent A$
//     / Thermal increase: $Delta Tau_("Rise") = #Trice degree C$ giving a total temperature of $t_("Ambient") + Delta Tau_("Rice") = 25 + #Trice = #Ttot degree C$.

//     Then with the IPC-2221 parameters, current and thermal rice the aria from @eq.Amils becomes:
//     $
//       A_("mil") = (frac(I, k dot Delta Tau_("Rice")^b))^frac(1,c) = (frac(#round(Icurrent)"A" , kdisp"" dot Trice""^bdisp))^frac(1,cdisp"") \ 
//       A_("mil") = #round(Amils) " mil"^2
//     $

//     We also tha the thickness of the PCB trace to $t_("Oz")=#Toz"Oz"$ then with that trace with from @eq.Wmils in mils becomes:
//     $
//       W_("mil") = frac(A_("mil"), t_("Oz") dot 1.378) = frac(#round(Amils)"mil"^2, Toz"Oz" dot 1.378) \
//       W_("mil") = #round(Wmils) " mil"
//     $
//     Metric conversion of the trace width:
//     $
//       W_("mm") = W_("mil") * 0.0254 = #round(Wmils) * 0.0254 = Wmm "mm"
//     $
    

//     // == PCB trace resistance
//     // #format(PowerTraceResistance, "r")

//     == Conclusion for trace width
//     In conclusion for a copper poor on the external layer of $#Toz"Oz"$ and a current of $#Icurrent"A"$ we get a trace width of $#Wmm"mm"$. 
//     The trace resistance becomes #format(PowerTraceResistance, "r").



//     // = Via configuration
//     // Just because the PCB uses dual sided PCB trace for $V_("Bat")$ and $V_("Out")$ does not mean that the PCB gets a free half size trace.
//     // In this case we need to calculate the via size and how many vias the trace need.
//     // The barrel aria for a via is estimated to:
//     // $
//     //   A_("Via") approx pi dot D dot t
//     // $
//     // Where:
//     // / $A_(" via")$: is the barrel aria of the via.
//     // / D: Is the diameter of the via.
//     // / t: Is the plating thickens of the via (typically $20 mu m$ for class 2 or $25 mu m$ for class 3 via)
//     // So  if the PCB uses a $D=Viadiam$mm vias with the standard $20 mu m$ clas 2 vias we get:
//     // $
//     //   A_("Via") approx pi dot Viadiam * 0.025 arrow A_("Via") approx #round(viaaria(Viadiam, 0.025), digits:6) "mm"^2
//     // $


//   ]
//   let IdTA(k, dT, A)=k * calc.pow(dT, 0.44) * calc.pow(A, 0.725)
//   let Ivia=IdTA(k, Trice, mm2tomli2(viaaria(Viadiam, 0.025)))
//   [

//     // Then using the IPC-2221 current rating for a single via we get:

//     // $
//     //   I_("via") = k dot Delta tau^b dot A^c \ 
//     //   I_("via") = #round(Ivia)" A/via"
//     // $
//   ]
//   let toltaVias=Icurrent/Ivia
//   [
//     // So then the number of vias is as follows
//     // $
//     //   N approx frac(I_("max current"), I_("via")) arrow N approx #round(toltaVias) "st"
//     // $
//   ]

// }
