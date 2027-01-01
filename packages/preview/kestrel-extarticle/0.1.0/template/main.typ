#import "@preview/kestrel-extarticle:0.1.0": extarticle, maketitle, abstract

#set document(title: "Sizing a Rainwater Tank", author: "Field Methods Group")
#show: extarticle.with(paper: "a4", fontsize: 11pt)

#maketitle(
  title: [Sizing a Rainwater Tank],
  author: [Field Methods Group],
  date: [Worked example],
)

#abstract[
  A roof with a projected area of 80 m² can collect about 1,280 litres
  during a 20 mm storm if four fifths of the rainfall reach the tank.
  An empty 1,000-litre tank would spill 280 litres under these assumptions.
]

= Catchment model

Rainfall depth tells us how much water lands on each square metre of roof.
One millimetre of rain over one square metre yields one litre. For a roof
of area $A$, a storm of depth $d$ and a collection efficiency $eta$, the
volume reaching the inlet is

$ V = A d eta. $ <volume>

We hold $eta$ at 0.80 to isolate the effect of storm depth. The three
scenarios in @storms use illustrative inputs.

#figure(
  table(
    columns: (1fr, 1fr, 1fr), align: right,
    stroke: none, inset: 6pt,
    table.hline(),
    table.header([*Rainfall*], [*Inflow*], [*Overflow*]),
    table.hline(stroke: 0.5pt),
    [10 mm], [640 L], [0 L],
    [20 mm], [1,280 L], [280 L],
    [30 mm], [1,920 L], [920 L],
    table.hline(),
  ),
  caption: [Water balance for an empty 1,000-litre tank.],
) <storms>

= Capacity decision

For the 20 mm storm, a tank with 1,280 litres of free space would capture
the full inflow. If the tank already contains 200 litres, the minimum
total capacity rises to 1,480 litres.

== Limits of the estimate

This calculation assumes no water is drawn during the storm. Before choosing
a tank, measure the starting water level and compare the predicted inflow
with the change in stored volume over several storms.
