// Zoek naar het woord 'EDIT' in alle bestanden van deze template. Daar moet zeker iets veranderd worden.
// In dit bestand wordt 'EDIT' ook gebruikt om je naar die aan te passen bestanden door te sturen.


// Bekijk zeker preamble.typ, daar moet wat gebeuren. EDIT
#import "preamble.typ": *
#show: ingproject.style

#set document(date: datum) // Specify for bit-for-bit reproducibility


#(ingproject.titlepage)()

#{
  show: ingproject.section.with("preface") // laat dit staan; dit zorgt voor de opmaak

  // Hier wordt het bestand preface.typ ingeladen; ga daar kijken of je iets moet aanpassen! EDIT
  include "parts/preface.typ"
  include "parts/verklarende_woordenlijst_of_symbolen.typ"
}

#{
  show: ingproject.section.with("body") // laat dit staan; dit zorgt voor de opmaak

  // Vanaf hier komen de stukken van het verslag die jullie zelf dienen te schrijven EDIT
  include "parts/inleiding.typ"
  include "parts/hfdst1.typ"
  include "parts/besluit.typ"
}

// Automatically styled by the template
#bibliography(bib-file, style: "apa")

#{
  // De appendix (komt na de bibliografie)
  show: ingproject.section.with("annex") // laat dit staan; dit zorgt voor de opmaak

  // Ook deze typ-bestanden moeten jullie aanvullen. EDIT
  include "parts/bijlageA.typ"
  include "parts/bijlageB.typ"
  include "parts/bijlageC.typ"
}

#todo-outline() // EDIT
Haal dit weg eens jullie projectverslag ter perse gaat!
Dat gebeurt in het bestand _ingenieursproject.typ_.
