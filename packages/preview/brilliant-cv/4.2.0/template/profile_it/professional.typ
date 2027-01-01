// Imports
#import "@preview/brilliant-cv:4.2.0": (
  cv-entry, cv-entry-continued, cv-entry-start, cv-section,
)


#cv-section("Esperienze di lavoro")

#cv-entry-start(
  society: [XYZ Corporation],
  logo: image("../assets/logos/xyz_corp.png", alt: "Logo XYZ Corporation"),
  location: [Milano, Italia],
)

#cv-entry-continued(
  title: [Direttore di Data Science],
  date: [2020 - Presente],
  description: list(
    [Guido un team di data scientist e analisti per sviluppare e implementare strategie basate sui dati, sviluppo modelli predittivi e algoritmi per supportare il processo decisionale in tutta l'organizzazione],
    [Collaboro con la dirigenza esecutiva per identificare opportunità di business e guidare la crescita, implemento le migliori pratiche per la governance dei dati, la qualità e la sicurezza],
  ),
  tags: ("Dataiku", "Snowflake", "SparkSQL"),
)

#cv-entry(
  title: [Data Analyst],
  society: [ABC Company],
  logo: image("../assets/logos/abc_company.png", alt: "Logo ABC Company"),
  date: [2017 - 2020],
  location: [New York, NY],
  description: list(
    [Analizzo dataset di grandi dimensioni con SQL e Python, collaboro con i team per avere informazioni utili a livello di business],
    [Creo visualizzazioni di dati e dashboard con Tableau, sviluppo e gestisco pipeline di dati con AWS],
  ),
)

#cv-entry(
  title: [Tirocinio in Data Analysis],
  society: [PQR Corporation],
  logo: image("../assets/logos/pqr_corp.png", alt: "Logo PQR Corporation"),
  date: [Summer 2017],
  location: [Chicago, IL],
  description: list(
    [Ho collaborato alla pulizia, all'elaborazione e all'analisi dei dati utilizzando Python ed Excel, ho partecipato alle riunioni del team e ho contribuito alla pianificazione e all'esecuzione del progetto],
  ),
)
