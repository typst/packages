#import "/preamble.typ": *
#show: subfile.with(show_: ingproject.section.with("body"))

= Titel van hoofdstuk 1

Elk hoofdstuk start met een inleidende paragraaf.
De titel van het hoofdstuk wordt dus nooit onmiddellijk gevolgd door een ondertitel.

== Ondertitel

Elk onderdeel van een hoofdstuk krijgt een passende titel. En uiteraard ook een aantal alinea's met tekst.

=== Nog kleinere ondertitel

Probeer voor het verslag van het Ingenieursproject niet dieper te nesten dan dit.
Toch écht nodig? Denk na of je het hoofdstuk kan opsplitsen in twee of meer hoofdstukken.

==== Minititel

Deze hoofding is wat te klein; gebruik dit spaarzaam.


== To do's aangeven in de tekst

Je kan een #todo-change[opmerking of _comment_][schrap hier één van beide woorden]
toevoegen aan de tekst; die verschijnt dan in de kantlijn.
Of misschien wil je enkel #todo-unsure(pos: "inline")[een deel van de zin]
in een kleur zetten, om aan te geven dat dit nog nagekeken moet worden.

#todo-add(pos: "block")[
Als een hele alinea nog afwerking vraagt, dan kan je deze in zijn geheel aanduiden als _to do_.
]

== Figuren toevoegen en aankondigen

Figuren worden altijd op voorhand in de tekst aangekondigd, anders weet de lezer
niet wat daar te vinden is (zie @vragendGezicht).

#figure(
	image("/assets/figures/emoji.png",width:20%),
	caption:[wat er gebeurt als de lezer geen info krijgt],
)<vragendGezicht>


== Formules

Om in doorlopende tekst formules zoals $F_"res" = m a$ en
$a(t) = "dv"(t) / "dt"$ te bespreken, worden deze tussen dollartekens geschreven.
Moeten de formules op een aparte regel komen, dan kan dat door een spatie tussen
de dollartekens en de formule toe te voegen, zoals hier:
$ v:=vec(x_1,x_2,x_3) $


== Code(fragmenten) toevoegen

Een codefragment inline toevoegen kan tussen _backticks_: de Typst-tekst \`act()\`
levert in pdf de tekst `act()`. Het is zichtbaar voor het geoefende oog: de naam van deze methode staat nu in een ander lettertype. Geheel volgens de geplogenheden van teksten over informatica.

Een groter stuk code komt in een aparte alinea, en dat kan met behulp van drie _backticks_ vooraan en drie achteraan. De Typst-tekst
#raw("
```
int a = 7;
double c = 7.7;
```
")
levert in pdf dan deze output:

```
int a = 7;
double c = 7.7;
```

Om de code ook in kleur te krijgen, met _syntax highlighting_ zoals in een editeeromgeving
(bijvoorbeeld Greenfoot of Visual Studio Code) zijn er sowieso drie backticks nodig,
gevolgd door de programmeertaal. Voor inline code kan dit bijvoorbeeld met de Typst-tekst
\`\`\`java int a = 7;\`\`\` en in de pdf komt er dan ```java int a = 7;```.

== Langere code als figuur toevoegen

Als de tekst geïllustreerd wordt met een groot stuk code, wordt dit best verpakt in een _listing_ met onderschrift.
In @pythonCode staat Python-code ter illustratie van de tekst.

#let functionZijde-python = code-block[
```python
import math

def lange_zijde(a: int, b: int) -> int:
    som_van_kwadraten = a * a + b * b
    return math.sqrt(som_van_kwadraten)
```
]
#figure(
  functionZijde-python,
  caption: [De functie die de lange zijde van een rechthoekige driehoek berekent.]
)<pythonCode>



== Bronvermeldingen

Als er verwezen wordt naar bronnen, dan gebeurt dat in de APA-stijl @APAstijl.
De informatie over de bronnen zelf moet aangevuld worden in het bestand _references.bib_. Dit is een bestand in
een specifiek formaat, _bibtex-formaat_, gebruikt door Typst en LateX (de voorganger van Typst).
Je vindt er een paar voorbeelden, onder andere voor een boek @AIdestruction.

Er zijn online voldoende apps te vinden die, gegeven de url van een website of het ISBN-nummer van een boek,
de bijhorende informatie opzoeken en in bibtex-formaat gieten -- bijvoorbeeld
#cite(<BibGeneratorBook>, form: "prose") en #cite(<BibGeneratorWebsite>, form: "prose").
Controleer je referenties wel en pas indien nodig de bibtex-referentie aan.
