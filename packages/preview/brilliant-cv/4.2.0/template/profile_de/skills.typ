// Imports
#import "@preview/brilliant-cv:4.2.0": (
  cv-section, cv-skill, cv-skill-tag, cv-skill-with-level, h-bar,
)


#cv-section("Fähigkeiten")

#cv-skill(
  type: [Sprachen],
  info: [Deutsch (Muttersprache) #h-bar() Englisch (Fließend) #h-bar() Französisch (Konversation)],
)

#cv-skill-with-level(
  type: [Programmierung],
  level: 5,
  info: [Python #h-bar() SQL #h-bar() R],
)

#cv-skill(
  type: [Technologie Stack],
  info: [Tableau #h-bar() Snowflake #h-bar() AWS #h-bar() Docker #h-bar() Git],
)

#cv-skill(
  type: [Zertifizierungen],
  info: [
    #cv-skill-tag([AWS Zertifiziert])
    #cv-skill-tag([Angewandte Datenwissenschaft])
    #cv-skill-tag([SQL-Grundlagen])
  ],
)

#cv-skill(
  type: [Persönliche Interessen],
  info: [Schwimmen #h-bar() Kochen #h-bar() Lesen #h-bar() Fotografie],
)
