# SOS-UGent-ingproject
[![Typst template v1.0.0 badge][typst-template-badge]](#---)
[![License: GPL v3][GPLv3-badge]][GPLv3]
[![Changelog badge][changelog-badge]][CHANGELOG.md]
[![Guix Bit-reproducible badge][guixb-bit-repr]][guix-repr-research]
[![Guix packaged badge][guixb-packaged]](#---)
[![Guix deployed badge][guixb-deployed]](#---)

Ghent University engineering project template for Typst.
Targeting a Dutch curriculum.

Officiële template van het opleidingsonderdeel Ingenieursproject, 1ste bachelor
Industriële Wetenschapen. Volgt de [UGent stijlgids][styleguide]. Een schending
van deze richtlijnen is een fout ([meld dit](#community-en-samenwerking)).


## Features
Dit is één van de SOS-UGent templates. Deze delen allemaal een reeks
functionaliteiten (_features_). Een volledige lijst daarvan kan je vinden
in [de basisbibliotheek][SOS-features].

De belangrijkste zijn:
* Automatische aanpassingen voor Nederlandse tekst - en indien gewenst Engels
  (goed voor bepaalde masterproeven)
* Automatische vormgeving van de voorpagina
* Eenvoudig refereren naar bronnen; dit gaat verder dan wat Typst standaard voorziet
* Verschillende extra _utilities_!

Details zijn te vinden via [de basisbibliotheek][SOS-features], maar voor het
schrijven van het verslag van Ingenieursproject volstaat het lezen en volgen
van de template zelf.


## Aan de slag gaan
### (Optie 1) Vanuit Typst Universe/de app
Vanuit [Typst Universe][universe] of de [Typst web app][typst-app],
klik "Start from template" om online te werken.

Er zijn alternatieven om met een lokale kopie te werken, die uitleg is terug
te vinden bij de [SOS-UGent template voor masterproeven][`sos-ugent-thesis`].

### (Optie 2) Met GNU Guix
Deze optie is voor gevorderden. Het is wel interessant om te weten waarom deze
optie bestaat. Binnen onderzoek is het belangrijk dat resultaten gecontroleerd
en gereproduceerd kunnen worden door derden. Daarom zouden wetenschappelijke
resultaten (inclusief documentatie) best zo reproduceerbaar mogelijk zijn.
En voor deterministische processen (zoals computerprogramma's) liefst zelfs
bit-per-bit. Helaas kunnen veel onderzoekers zelfs hun eigen
(computergebaseerde) resultaten na enkele jaren al niet meer reproduceren,
laat staan dat ze hun oude documenten kunnen hermaken zonder tijdsintensieve
aanpassingen aan de layout. Guix kan in beide situaties helpen.

Wil je de _package manager_ [GNU Guix][guix] later gebruiken, dan kan je meer
informatie vinden via de [SOS-UGent template voor masterproeven][`sos-ugent-thesis`].


## Demo
<table>
  <tr>
    <td><picture>
      <!-- Fallback images? https://stackoverflow.com/a/42717106 -->
      <!-- <source id="imgMPPnl" srcset="examples/compiled/eduma-MPP-nl.png"/> -->
      <img alt="Voorbeeld van de titelpagina van een ingenieursproject."
           src="examples/compiled/thumbnail.png"
           width="450"/>
    </picture></td>
  </tr>
</table>


## Gebruik
Start het verslag vanuit de template.
Links in de marge staat er bovenaan een icoontje dat naar de tab _Files_ leidt.
Daar worden alle mappen en bestanden van het project getoond.

Het bestand _ingenieursproject.typ_ includeert alle onderdelen van het verslag,
gaande van het voorblad (_preface.typ_) tot de bijlagen. De bestanden die daar
opgesomd staan (zoals _hfdst1.typ_), vind je terug in de map _parts_.
Uiteraard moeten die verschillende bestanden inhoudelijk aangepast worden.
Vergelijk wat er nu staat, zet stukken die je later nog als voorbeeld wil
gebruiken eventueel in commentaar (dat kan tussen de tekens `/*` en `*/`),
en pas de inhoud aan.

Zowat alles wat je moet weten over de syntax van Typst (correct aanduiden van
titels, gebruik van figuren, neerschrijven van formules, hoe code geciteerd
wordt, ...) is te vinden in de template zelf.
Je kan meer achtergrondinformatie opzoeken [in de documentatie van Typst][typst-docs].

Voor elk nieuw (genummerd) hoofdstuk van het verslag, wordt er een nieuw
bestand toegevoegd, naar het voorbeeld van het bestand _hfdst1.typ_.
Dit bestand moet dan nog, net als _hfdst1.typ_, geïncludeerd worden in
het bestand _ingenieursproject.typ_.

Wees grondig bij de naleesbeurt: werden alle stukken uit de template vervangen door échte inhoud?


## Community en samenwerking
Deze template is onderdeel van de SOS-UGent suite, die verschillende templates
voor verschillende doeleinden bundelt. De begeleiders van het Ingenieursproject
van de opleiding Industriële Wetenschappen keurden deze template goed voor
gebruik voor het verslag.

Werkt de template niet naar behoren? Is er iets dat beter kan?
Is de documentatie niet helder? Meld de bug of doe een voorstel tot verbetering.
Uw begeleiders − én medestudenten! − appreciëren jullie bijdrage 😉!
Als eerstejaars mag dat nog per mail naar <leen.brouns@ugent.be>.
Bij de andere templates (voor je [masterproef][`sos-ugent-thesis`] bijvoorbeeld)
volg je [de richtlijnen op de _contributing_ pagina][CONTRIBUTING].
Dit kan o.a. het openen van pull requests inhouden.

### Licentie & assets van derden
Deze software wordt publiek gemaakt onder de [GNU GPL v3.0 Licentie][GPLv3].
Enkele meegeleverde bestanden (assets) vallen onder het copyright van hun
respectievelijke eigenaars. Zie [fonts](LICENSES/FONTS.md),
[logos](LICENSES/LOGOS.md) en [assets](LICENSES/ASSETS.md).
De `template` map (uitgezonderd de assets) is beschikbaar onder de [MIT-0
licentie][MIT0], waardoor er geen erkenning nodig is.



[`sos-ugent-thesis`]: https://typst.app/universe/package/sos-ugent-thesis

[SOS-features]: https://codeberg.org/th1j5/typst-sos-ugent-style/src/tag/v1.0.0/sos-ugent-style#features
[MAIN-used-in]: https://codeberg.org/th1j5/typst-sos-ugent-style#used-in
[MAIN-inspiration]: https://codeberg.org/th1j5/typst-sos-ugent-style#inspired-by
[CONTRIBUTING]: https://codeberg.org/th1j5/typst-sos-ugent-style/src/tag/v1.0.0/docs/CONTRIBUTING.md

[guix]: https://guix.gnu.org
[guixb-bit-repr]: https://codeberg.org/th1j5/typst-sos-ugent-style/raw/tag/v1.0.0/shared/template/assets/badges/guix-reproducible.svg
[guixb-packaged]: https://codeberg.org/th1j5/typst-sos-ugent-style/raw/tag/v1.0.0/shared/template/assets/badges/guix-packaged.svg
[guixb-deployed]: https://codeberg.org/th1j5/typst-sos-ugent-style/raw/tag/v1.0.0/shared/template/assets/badges/guix-deployed.svg
[GPLv3-badge]: https://codeberg.org/th1j5/typst-sos-ugent-style/raw/tag/v1.0.0/shared/template/assets/badges/GPLv3.svg
[typst-template-badge]: https://codeberg.org/th1j5/typst-sos-ugent-style/raw/tag/v1.0.0/shared/template/assets/badges/typst-template-v1.0.0.svg
[changelog-badge]: https://codeberg.org/th1j5/typst-sos-ugent-style/raw/tag/v1.0.0/shared/template/assets/badges/changelog.svg
[CHANGELOG.md]: https://codeberg.org/th1j5/typst-sos-ugent-style/src/tag/v1.0.0/shared/CHANGELOG.md
[guix-repr-research]: https://guix.gnu.org/cookbook/en/guix-cookbook.html#Reproducible-Research

[styleguide]: https://styleguide.ugent.be/

[typst-docs]: https://typst.app/docs/
[typst-app]: https://typst.app/signup/
[universe]: https://typst.app/universe

[GPLv3]: https://www.gnu.org/licenses/gpl-3.0.nl.html
[MIT0]: https://opensource.org/license/mit-0
