// length Mils to mm converter.
#let miltomm(mil) = mil * 0.0254


// aria mil^2 to mm^2 converter.
#let mil2tomm2(mil2) =  mil2 * 0.00064516

#let mm2tomli2(mm2)=mm2*1550.0031

// Milimeter to Centimeter converter.
#let mmtocm(mm) = mm / 10

// Micrometer to Centimeter converter.
#let umtocm(um) = um * 0.0001

// Oz to um, mm and cm trace thickness
#let Oztoum(Oz) = Oz * 34.8

#let Oztomm(Oz) = (Oztoum(Oz))/1000


#let Oztocm(Oz) = (Oztoum(Oz))/10000

