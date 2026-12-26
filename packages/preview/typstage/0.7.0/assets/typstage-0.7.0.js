
(function () {
  // ── Check surface, part one: the error list ────────────────────────────────
  //
  // This stands before everything else on purpose. A collector that is hung on
  // after `load` misses exactly the errors thrown while the deck is being put
  // together, and those are the ones worth catching. `console.error` and
  // `console.warn` are wrapped too, because the runtime reports several real
  // faults that way and none of them throws.
  //
  // The list is bounded. A deck that throws inside an animation frame would
  // otherwise fill the tab with strings nobody reads.
  var FEHLER = [];
  var VERWORFEN = 0;
  function merke(art, was) {
    // Bounded, but it says so. Silently dropping everything after the
    // two-hundredth entry means a run reports the wrong errors: a flood of
    // warnings would push out the one throw that mattered, and the list would
    // look complete.
    if (FEHLER.length < 200) { FEHLER.push(art + ": " + String(was)); return; }
    VERWORFEN += 1;
    FEHLER[199] = "…and " + VERWORFEN + " more, not recorded";
  }
  // The list is reachable from here on, and not only through `typstage.pruef`
  // at the very end. A deck that dies while being built never gets that far,
  // and then this is the only place that still says why.
  window.typstageFehler = FEHLER;
  addEventListener("error", function (e) {
    merke("error", e.message
      || (e.target && (e.target.src || e.target.href || e.target.currentSrc))
      || e);
  }, true);
  addEventListener("unhandledrejection", function (e) {
    merke("promise", e.reason && e.reason.message ? e.reason.message : e.reason);
  });
  ["error", "warn"].forEach(function (k) {
    var echt = console[k];
    console[k] = function () {
      // The real call first, and the note second and guarded. Turning the
      // arguments into text can throw -- a Symbol, an object whose `toString`
      // throws, a Proxy that refuses the read -- and this wrapper sits in the
      // runtime that ships. Measured before this: `console.error(Symbol("x"))`
      // threw where it used to print, and the output never arrived. A checking
      // aid must not be able to take down the talk it is watching.
      echt.apply(console, arguments);
      try { merke(k, [].join.call(arguments, " ")); } catch (x) {
        try { merke(k, "(an argument could not be turned into text)"); }
        catch (y) {}
      }
    };
  });

  var NS = "http://www.w3.org/2000/svg";
  var B = document.getElementById("ts-stage");
  var FLY = document.getElementById("ts-fly");
  var OVERVIEW = document.getElementById("ts-overview");
  var HINT = document.getElementById("ts-hint");
  var SLIDES = [].slice.call(document.querySelectorAll(".ts-slide"));
  var CFG = JSON.parse(document.getElementById("ts-cfg").textContent);
  // Was die Sprecheransicht zeigen soll. Was nicht dasteht, ist an: ein Deck,
  // das nichts sagt, bekommt die ganze Ansicht. Der Vergleich ist ueberall
  // `=== false` und nicht `!`, damit eine fehlende Angabe nicht als Nein zaehlt.
  var SPV = CFG.speakerView || {};
  // Die eine Kurve, die dieses Paket faehrt -- als vier Zahlen, nicht als
  // Zeichenkette. Die Zeichenkette geht an die Web Animations API, die Zahlen
  // an `kurve()`: eine Szene laeuft nicht als Animation, sondern als Folge
  // fertiger Bilder, und wer das Bild waehlt, muss die Kurve selbst rechnen
  // koennen. Zwei Schreibweisen derselben Kurve waeren zwei Stellen, an denen
  // sie auseinanderlaufen kann.
  var EASE_P = [0.4, 0, 0.2, 1];
  var EASE = "cubic-bezier(" + EASE_P.join(",") + ")";

  // Der y-Wert der Kurve zur Zeit `u`, beide von 0 bis 1. Halbierungsverfahren
  // statt Newton: ein Bildindex ist ganzzahlig, da traegt die letzte
  // Nachkommastelle nichts, und ein Verfahren ohne Ableitung kann nicht
  // davonlaufen.
  function kurve(u) {
    if (!(u > 0)) return 0;
    if (u >= 1) return 1;
    var x1 = EASE_P[0], y1 = EASE_P[1], x2 = EASE_P[2], y2 = EASE_P[3];
    function b(t, p1, p2) {
      var m = 1 - t;
      return 3 * m * m * t * p1 + 3 * m * t * t * p2 + t * t * t;
    }
    var lo = 0, hi = 1, t = u;
    for (var i = 0; i < 24; i++) {
      if (b(t, x1, x2) < u) lo = t; else hi = t;
      t = (lo + hi) / 2;
    }
    return b(t, y1, y2);
  }
  var SPRECHERBOX = document.getElementById("ts-speaker");
  var INK = document.getElementById("ts-ink"), MARK = document.getElementById("ts-marker");

  // ── Links that point outside ──────────────────────────────────────────────
  //
  // A link on a slide leads away from the deck. Opening it in the same tab
  // would take the talk with it, and there is no way back that a speaker wants
  // to look for in front of a room.
  //
  // The anchors come out of `html.frame` and sit inside the SVG, where they
  // carry `href` as well as `xlink:href`. Both are read, because which of the
  // two Typst writes is not ours to decide.
  document.querySelectorAll("a").forEach(function (a) {
    var href = a.getAttribute("href") || a.getAttribute("xlink:href") || "";
    if (!/^https?:/i.test(href)) return;
    a.setAttribute("target", "_blank");
    a.setAttribute("rel", "noopener");
  });
  // Und sie nehmen den Zeiger, obwohl ihre Ebene ihn durchlaesst: In allem, was
  // ein Schritt aufdeckt, und im Titelband einer Leinwand blaetterte ein Klick
  // auf einen Link sonst weiter. Nicht am Pult, dort zeichnet man auf der Folie.
  // Und nur auf der Buehne: Eine Kachel der Uebersicht traegt dieselben
  // Elemente als Abschrift, und dort gilt der Klick dem Sprung zur Folie.
  // Hier und nicht im Stilblatt, das in jedem Deck steht: siehe `adSprecher`.
  document.head.appendChild(document.createElement("style")).textContent =
    'html:not([data-ts-rolle="speaker"]) #ts-stage :is(.ts-el[data-on],.ts-kopf) a'
    + "{pointer-events:auto}";

  // Internal Typst links point at generated DOM ids. Resolve them to the
  // containing slide so links such as "Back to contents" work in the talk.
  document.querySelectorAll("a").forEach(function (a) {
    var href = a.getAttribute("href") || a.getAttribute("xlink:href") || "";
    if (!/^#/.test(href) || /^#slide-\d+(-\d+)?$/.test(href)) return;
    var target = document.getElementById(href.slice(1));
    var slide = target && target.closest(".ts-slide");
    if (!slide) return;
    a.addEventListener("click", function (e) {
      var index = SLIDES.indexOf(slide);
      if (index < 0) return;
      e.preventDefault();
      for (var i = 0; i < STEPS.length; i++) {
        if (STEPS[i].slide === index) { goto(i, true); return; }
      }
    });
  });

  // ── The role, once and for good ───────────────────────────────────────────
  //
  // The same file carries two views: the talk and, with `#speaker` in the
  // address, the speaker view. Which one is meant sits in the hash, and that
  // is exactly the trap, because the hash otherwise belongs to the running
  // step: `goto` keeps writing it forward. The first `goto` would overwrite
  // `#speaker`, and the view would flip back mid-load. So the role is read
  // here once and never fetched from the hash again; in the speaker window
  // the hash is not touched at all anymore.
  var ROLLE = (location.hash.slice(1).split(/[&=]/)[0] || "").toLowerCase()
              === "speaker" ? "speaker" : "stage";
  if (ROLLE === "speaker") document.documentElement.dataset.tsRolle = "speaker";

  // ── Notiz und Musterloesung gehoeren dem Pult ─────────────────────────────
  //
  // Beide liegen als `<template>` neben der Sprite-Ebene ihrer Folie. Gezeichnet
  // wird ein `<template>` nie, aber es liegt im Dokument, und was im Dokument
  // liegt, wandert: in einen Klon, in ein Standbild, in den Druck. Also nimmt es
  // jedes Fenster heraus, bevor irgendetwas anderes die Folien liest. Die Buehne
  // wirft es weg; das Pult behaelt es hier und nur hier.
  //
  // `template` gehoert mit in die Auswahl: `.ts-note` heisst auch das Sprite
  // einer Fussnote, und das soll der Saal sehen.
  var PULT_ROH = SLIDES.map(function () { return { notiz: null, loesung: [] }; });
  (function () {
    document.querySelectorAll("template.ts-note,template.ts-solution").forEach(function (t) {
      var i = SLIDES.indexOf(t.closest(".ts-slide"));
      if (ROLLE === "speaker" && i >= 0) {
        if (t.classList.contains("ts-note")) PULT_ROH[i].notiz = t.content;
        else PULT_ROH[i].loesung.push({ ziel: t.dataset.for || "slide", inhalt: t.content });
      }
      t.remove();
    });
    // Der Klartext derselben Notiz (`data-note`) nuetzt der Buehne auch nichts.
    if (ROLLE !== "speaker") document.querySelectorAll(".ts-ov[data-note]").forEach(function (o) {
      o.removeAttribute("data-note");
    });
  })();

  // `#druck`: das Deck in einer eigenen, unsichtbaren Ansicht der App, die es nur
  // zu Papier bringt. Sie hat keinen Partner, liest und schreibt keine Ablage und
  // bekommt ihr Dokument mit `typstage.app.nimm("druck", ...)`.
  var NUR_DRUCK = /^#druck\b/.test(location.hash);
  if (NUR_DRUCK) document.documentElement.dataset.tsDruck = "1";
  var TITEL = document.title;   // der Druck stellt ihn fuer den Dateinamen um

  // ── Der Speicher des Pults ────────────────────────────────────────────────
  //
  // Was die Lehrkraft am Pult einstellt -- welche Module sie sehen will, die
  // Aufteilung, hell/dunkel, die Notizgroesse --, gilt fuer
  // *sie* und nicht fuer ein Deck. Es steht deshalb in `localStorage` unter
  // einem einzigen, globalen Schluessel. Auf `file://` teilen Safari und die
  // Typstage-App diesen Speicher ueber alle lokalen Dateien und Ordner
  // (gemessen: Ursprung "file://", in der App auch ueber einen Neustart);
  // Firefox gibt jeder Datei ihren eigenen, dort gilt die Wahl je Datei.
  //
  // Hier oben und nicht beim Aufbau der Ansicht: `lichtHorchen` laeuft drei
  // Zeilen weiter unten und braucht das gespeicherte Bild schon. Weiter
  // unten deklariert waeren die `var`s zu diesem Zeitpunkt noch `undefined`.
  //
  // Die Zieldauer dagegen gehoert dem Deck: 45 Minuten fuer die eine Stunde
  // sind keine Vorgabe fuer die naechste. Ihr Schluessel ist der Pfad der
  // Datei -- nicht `DECK`, das auch Folien- und Schrittzahl traegt und sich
  // mit jeder eingefuegten Folie aendern wuerde. `DECK` bleibt, was es ist:
  // der Schluessel des Fensterpaars.
  var PULT_SCHLUESSEL = "typstage:pult:v1";
  var ZIEL_SCHLUESSEL = "typstage:ziel:" + location.pathname;
  // Ein Speicher, der nicht schreibt -- privates Fenster, Sperre durch eine
  // Richtlinie, voller Speicher --, darf das Pult nicht umwerfen. Dann haelt
  // ein Objekt im Arbeitsspeicher die Werte bis zum Schliessen, und das Blatt
  // sagt es dazu. Geprueft wird einmal und mit einem echten Schreibversuch:
  // Safari wirft in alten privaten Fenstern erst beim `setItem`, nicht beim
  // Zugriff auf `localStorage`. Die Buehne braucht den Speicher nicht und
  // prueft gar nicht erst.
  var SPEICHER_ERSATZ = Object.create(null);
  var SPEICHER_FEST = ROLLE === "speaker" && (function () {
    try {
      localStorage.setItem("typstage:probe", "1");
      localStorage.removeItem("typstage:probe");
      return true;
    } catch (x) { return false; }
  })();
  function speicherHol(k) {
    if (SPEICHER_FEST) { try { return localStorage.getItem(k); } catch (x) {} }
    return k in SPEICHER_ERSATZ ? SPEICHER_ERSATZ[k] : null;
  }
  // `null` loescht. Gibt zurueck, ob es wirklich im Speicher steht. Wirft
  // der Speicher mitten im Lauf (voll), geht alles Weitere in den Ersatz.
  function speicherLeg(k, v) {
    if (SPEICHER_FEST) {
      try {
        if (v == null) localStorage.removeItem(k); else localStorage.setItem(k, v);
        return true;
      } catch (x) { SPEICHER_FEST = false; }
    }
    if (v == null) delete SPEICHER_ERSATZ[k]; else SPEICHER_ERSATZ[k] = v;
    return false;
  }
  // Der gespeicherte Pultstand als Objekt. Kaputtes JSON, ein Array oder
  // eine Zahl unter dem Schluessel sind dasselbe wie nichts: die Vorgaben.
  function pultLesen() {
    var roh = speicherHol(PULT_SCHLUESSEL);
    if (!roh) return {};
    try {
      var o = JSON.parse(roh);
      return (o && typeof o === "object" && !Array.isArray(o)) ? o : {};
    } catch (x) { return {}; }
  }
  // Lesen, aendern, schreiben -- und alles, was diese Fassung nicht kennt,
  // bleibt stehen. Ein Pult von morgen mit einem Feld mehr soll von einem
  // Pult von heute nicht beschnitten werden, wenn beide auf denselben
  // Speicher sehen (Safari und App teilen ihn ueber alle Decks). `undefined`
  // als Wert nimmt ein Feld heraus.
  function pultSchreiben(felder) {
    var o = pultLesen();
    o.v = 1;
    for (var k in felder) {
      if (felder[k] === undefined) delete o[k]; else o[k] = felder[k];
    }
    return speicherLeg(PULT_SCHLUESSEL, JSON.stringify(o));
  }
  // `#speaker&reset` an der Adresse: der Notausgang, wenn eine Auswahl das
  // Pult unbrauchbar gemacht hat und niemand mehr "Mehr" findet.
  // Geloescht wird der Pultstand, nicht die Zieldauern -- die gehoeren den
  // Decks und haben mit einer verbauten Ansicht nichts zu tun. Das `&reset`
  // geht danach aus der Adresse, sonst setzte jedes F5 wieder zurueck.
  // (`ROLLE` liest nur das erste Wort, `#speaker&reset` ist also schon die
  // Sprecherrolle.)
  if (ROLLE === "speaker") {
    var hashTeile = location.hash.slice(1).split("&");
    if (hashTeile.indexOf("reset") > 0) {
      speicherLeg(PULT_SCHLUESSEL, null);
      var hashRest = hashTeile.filter(function (t) { return t !== "reset"; });
      try {
        history.replaceState(null, "", location.pathname + location.search
                                       + "#" + hashRest.join("&"));
      } catch (x) {}
    }
  }

  // Und gleich mit der Rolle das Erscheinungsbild. Hier und nicht erst beim
  // Aufbau der Ansicht: die Farben der Sprecherbox haengen samt und sonders
  // an `data-ts-licht`, und fehlte es fuer die Dauer eines Bildes, staende
  // die Ansicht einen Wimpernschlag lang farblos da. Siehe `lichtHorchen`,
  // wo begruendet steht, woran die Wahl sich richtet.
  if (ROLLE === "speaker") lichtHorchen();

  // ── Defusing duplicate SVG ids ────────────────────────────────────────────
  //
  // Typst derives the ids in an SVG from the content. The same clipped box
  // twice on one slide, once in the background and once as a sprite, or
  // simply twice, therefore produces the same `<clipPath id>` twice. In HTML
  // an id has to be unique, so `url(#...)` binds to the first occurrence: the
  // second box gets clipped against foreign dimensions and mostly disappears
  // entirely. The same hits the glyphs' `<symbol id>`.
  //
  // Only what is really duplicated gets renamed, and references are only
  // rewired within the same SVG, which is where they belong.
  (function () {
    var gesehen = Object.create(null), lauf = 0;
    document.querySelectorAll("svg").forEach(function (svg) {
      var karte = null;
      svg.querySelectorAll("[id]").forEach(function (el) {
        var alt = el.id;
        if (!gesehen[alt]) { gesehen[alt] = 1; return; }
        var neu = alt + "-ts" + (++lauf);
        el.id = neu;
        gesehen[neu] = 1;
        (karte || (karte = Object.create(null)))[alt] = neu;
      });
      if (!karte) return;
      // Umgeschrieben wird nur ein Wert, der GENAU `#name` oder `url(#name)`
      // ist. Also den Namen herausschneiden und nachschlagen, statt jeden
      // Wert mit jedem Eintrag der Karte zu vergleichen: Auf dem Rundgang
      // waren das 852 711 Stringvergleiche -- Typst leitet die ids der
      // Glyphensymbole aus dem Inhalt ab, fast jede Folie doppelt die der
      // vorigen, und die groesste Karte hatte 117 Eintraege. Gemessen war
      // dieser Lauf praktisch der ganze Start der Laufzeit, rund 95 ms.
      svg.querySelectorAll("*").forEach(function (u) {
        for (var i = 0; i < u.attributes.length; i++) {
          var a = u.attributes[i], v = a.value;
          if (v.indexOf("#") < 0) continue;
          var name = null, url = false;
          if (v.charAt(0) === "#") name = v.slice(1);
          else if (v.slice(0, 5) === "url(#" && v.charAt(v.length - 1) === ")") {
            name = v.slice(5, -1);
            url = true;
          }
          if (name === null || !(name in karte)) continue;
          a.value = url ? "url(#" + karte[name] + ")" : "#" + karte[name];
        }
      });
    });
  })();

  // Per-slide settings live on the overlay: it sits inside a `context` and
  // therefore sees marks that were only set while laying out the body.
  function attr(f, name) {
    var o = f.querySelector(".ts-ov");
    return o ? o.dataset[name] : null;
  }

  // ── Die Fahrten je Folie ──────────────────────────────────────────────────
  // Gelesen, bevor die Schritte gezaehlt werden: eine Fahrt bringt einen
  // Schritt mit, auf dem die Folie wieder ganz dasteht.
  var KAMERAS = SLIDES.map(function (f) {
    var s = f.querySelector("script.ts-camera");
    return s ? JSON.parse(s.textContent) : [];
  });

  // ── Step list ─────────────────────────────────────────────────────────────
  // A slide's step count comes from the selectors: those of its elements
  // and those of the bridge jobs.
  var STEPS = [];
  SLIDES.forEach(function (f, i) {
    var n = 1;
    function schau(at) {
      String(at || "").replace(/\d+/g, function (z) { n = Math.max(n, +z); });
    }
    f.querySelectorAll(".ts-el").forEach(function (el) {
      schau(el.dataset.at);
      // Eine Szene ist der eine Fall, in dem der Selektor nicht alles sagt.
      // Sie steht von ihrem ersten Halt an durchgehend da -- ihr Selektor ist
      // also offen und nennt nur, ab wann --, aber sie *verbraucht* einen
      // Schritt je weiterem Halt. Ohne diese Zeile waere eine Folie, auf der
      // nichts als eine Szene steht, einen Schritt lang, und die Szene kaeme
      // nie ueber ihren ersten Halt hinaus.
      if (el.dataset.stops) schau(+el.dataset.from + +el.dataset.stops - 1);
      // Eine Luecke, die sich auf einem Schritt von selbst aufdeckt.
      if (el.dataset.gapAuf) schau(el.dataset.gapAuf);
    });
    var s = f.querySelector("script.ts-bridge");
    if (s) JSON.parse(s.textContent).forEach(function (j) { schau(j.at); });
    // Und die Kamerafahrten. Ein geschlossener Bereich braucht einen Schritt
    // *hinter* sich: den Rueckweg. Ohne ihn faehrt eine Kamera als letzte
    // Handlung der Folie hinein und kaeme nie wieder heraus -- die Folie waere
    // auf ihrem letzten Schritt zu Ende, und wer das schreibt, hat vier Zeilen
    // hoeher `at: "3"` geschrieben und nicht `at: 3`.
    KAMERAS[i].forEach(function (j) {
      schau(j.at);
      var e = endeBei(j.at);
      if (isFinite(e)) n = Math.max(n, e + 1);
    });
    f.dataset.steps = n;
    for (var k = 1; k <= n; k++) STEPS.push({ slide: i, step: k });
  });

  // ── Which deck this is ────────────────────────────────────────────────────
  //
  // Under `file://`, Chrome has *all* local files share the same origin:
  // `location.origin` is literally "file://". Anything hung off the origin
  // therefore belongs not to this deck but to every file on the disk. Two
  // places need an id that means the deck and not the origin: the memory
  // across reloads, and the handshake between the windows.
  //
  // The path tells the files apart, the count behind it tells apart two
  // states of the same file.
  var DECK = location.pathname + "|" + SLIDES.length + "." + STEPS.length;

  // ── Selektoren: "2-", "1-2", "2,4", "3" ───────────────────────────────────
  // Die Bereiche eines Selektors, einmal zerlegt und dann gemerkt.
  //
  // Die Selektoren stehen fest im Dokument, aber gefragt wird nach ihnen
  // ueber `zustand` bei jedem Tastendruck, je Element und oft mehrmals: Eine
  // Leinwandfolie mit zwoelf Schritten und dreissig Sprites kam in
  // `folgeFahrt` auf bis zu 720 Auswertungen, und jede zerlegte ihre
  // Zeichenkette neu und legte dabei frische Arrays an. Jetzt geschieht das
  // einmal je verschiedenem Selektor; es sind in einem Deck ein paar Dutzend.
  //
  // Ein Bereich ist `[von, bis]`, eine einzelne Zahl `[n, n]`, ein offenes
  // Ende `Infinity`. Was keine Zahl ist, wird zu `NaN` und trifft nie --
  // genau wie vorher, als `+t === s` es nie traf.
  //
  // Der Speicher legt sich beim ersten Gebrauch an und nicht in einer Zeile
  // `var BEREICHE = {}` hier: Die Funktion ist gehoben, die Zuweisung nicht,
  // und `endeBei` wird schon beim Aufbau der Schrittliste gerufen, weiter
  // oben, fuer jede Kamerafahrt. So stand es in der ersten Fassung, und ein
  // Deck mit Kamera -- der Rundgang -- startete gar nicht mehr.
  var BEREICHE;
  function bereiche(at) {
    if (!BEREICHE) BEREICHE = Object.create(null);
    var key = String(at || "1-");
    var r = BEREICHE[key];
    if (r) return r;
    r = [];
    var parts = key.split(",");
    for (var i = 0; i < parts.length; i++) {
      var t = parts[i].trim();
      if (!t) continue;
      var k = t.indexOf("-");
      if (k < 0) { r.push([+t, +t]); continue; }
      r.push([t.slice(0, k) === "" ? 1 : +t.slice(0, k),
              t.slice(k + 1) === "" ? Infinity : +t.slice(k + 1)]);
    }
    BEREICHE[key] = r;
    return r;
  }

  function activeAt(at, s) {
    var r = bereiche(at);
    for (var i = 0; i < r.length; i++) {
      if (s >= r[i][0] && s <= r[i][1]) return true;
    }
    return false;
  }

  // The last step a selector still covers, or Infinity if it runs to the end
  // of the slide. Only a selector with a last step has an "after" for an
  // element to rest in.
  function endeBei(at) {
    var r = bereiche(at), e = 0;
    for (var i = 0; i < r.length; i++) {
      if (r[i][1] === Infinity) return Infinity;
      e = Math.max(e, r[i][1]);
    }
    return e;
  }

  // ── Geometry ──────────────────────────────────────────────────────────────
  // Marks live in the background SVG. getCTM() maps them into viewBox
  // coordinates; the result is stored as ratios so any window size fits.
  // Collect every mark currently drawn in the slide: background as well as
  // sprites that already found their place.
  function marken(slide, bezug) {
    var karte = {};
    slide.querySelectorAll("path").forEach(function (p) {
      var f = (p.getAttribute("fill") || "").toLowerCase();
      if (f.length !== 9 || f.slice(0, 3) !== "#fe" || f.slice(7) !== "00") return;
      // A mark inside a sprite that has not been placed yet measures
      // nonsense. Only once the parent sits does its content count.
      var wirt = p.closest(".ts-el");
      if (wirt && !wirt.style.width) return;
      var r = p.getBoundingClientRect();
      if (!r.width && !r.height) return;
      karte[parseInt(f.slice(3, 7), 16)] = {
        x: (r.left - bezug.left) / bezug.width,
        y: (r.top - bezug.top) / bezug.height,
        w: r.width / bezug.width, h: r.height / bezug.height,
        // Who the wirt (host) is is already settled here: a marker inside a
        // sprite belongs to a nested element. The step change needs this to
        // inherit fade-in values from the parent.
        wirt: wirt ? wirt.dataset.n : null
      };
    });
    return karte;
  }

  // Messen, waehrend ein Folienwechsel laeuft. Eine Verschiebung laesst die
  // Verhaeltnisse in Ruhe, eine Drehung nicht: Mitten in `flip` oder `cube`
  // standen die Marken perspektivisch verzerrt da, und die Elemente blieben
  // danach auf 69 bis 94 Prozent stehen statt auf 3,8. Fuer die Dauer der
  // Messung steht die Folie deshalb gerade; `!important` schlaegt die laufende
  // Animation, ohne sie anzuhalten, und gemalt wird dazwischen nichts.
  function gerade(f, messen) {
    var dreht = f.getAnimations && f.getAnimations().length, ruht = [];
    // Ebenso ein Element, das gerade hereinkommt: Was darin eine eigene Marke
    // hat, etwa eine Luecke, bliebe sonst um den Weg der Einblendung versetzt.
    if (f.getAnimations) f.querySelectorAll(".ts-el").forEach(function (el) {
      if (el.getAnimations().some(function (a) {
        return a.effect.getKeyframes && a.effect.getKeyframes().some(function (k) { return k.transform; });
      })) ruht.push([el, el.style.transform]);
    });
    if (dreht) f.style.setProperty("transform", "none", "important");
    ruht.forEach(function (r) { r[0].style.setProperty("transform", r[1] || "none", "important"); });
    try { return messen(); }
    finally {
      if (dreht) f.style.removeProperty("transform");
      ruht.forEach(function (r) { r[0].style.removeProperty("transform"); if (r[1]) r[0].style.transform = r[1]; });
    }
  }

  function setzen(el, r) {
    el.style.left = (r.x * 100) + "%";
    el.style.top = (r.y * 100) + "%";
    el.style.width = (r.w * 100) + "%";
    el.style.height = (r.h * 100) + "%";
  }

  // What a nested element does not specify itself, it inherits from its wirt
  // (host), but only if both appear in the same step (same `at`). Reason:
  // sprites hang as siblings in the overlay, not nested inside one another. A
  // `translateY` on the parent therefore does not carry the child along; they
  // only stay in lockstep if they run the same motion with the same values.
  // If one diverged, say `delay: 120` on a staggered list against 0 on the
  // morph inside it, the child arrived before its own container.
  function erbt(el, feld) {
    if (el.dataset[feld] !== undefined) return el.dataset[feld];
    if (!el.dataset.parent) return undefined;
    var folie = el.closest(".ts-slide");
    if (!folie) return undefined;
    var wirt = folie.querySelector('.ts-el[data-n="' + el.dataset.parent + '"]');
    if (!wirt || wirt.dataset.at !== el.dataset.at) return undefined;
    return wirt.dataset[feld];
  }

  // ── Keys out of an embedded frame ─────────────────────────────────────────
  //
  // A frame that has been clicked holds the focus, and from then on every key
  // lands inside it. The window around it hears nothing, so the talk stops
  // paging: reported from a real desk, and in the speaker view it is worse,
  // because `m` is in there too and one cannot even switch back to the pen.
  //
  // Measured on a GeoGebra applet before deciding what to do about it. Focus
  // sits on its `canvas`, it sees all seventeen keys tried, it calls
  // `preventDefault` on none of them, and it changes nothing in the
  // construction. In this configuration, without toolbar and without an
  // algebra input, the applet has no use for the keyboard at all. So the keys
  // belong to the talk, and they are handed back to it.
  //
  // Three conditions, so this stays true for a document that does want keys:
  // it must not have taken the key already (`defaultPrevented`), the key must
  // be one the talk actually uses, and whatever was typed into must not be a
  // text field, or typing an `n` into a form would open a second window.
  //
  // Nur Tasten, auf die auch jemand hoert. Hier standen einmal `s` und `p`
  // mit; gegriffen hat sie niemand, weder im Buehnenfenster noch drueben --
  // durchsucht wurde die ganze Laufzeit, es gibt zu beiden keinen Zweig. Und
  // was hier steht, wird dem eingebetteten Dokument mit `preventDefault`
  // weggenommen: zwei Tasten, die es verlor, ohne dass sie etwas bewirkten.
  var TASTEN_DECK = {
    ArrowRight: 1, ArrowLeft: 1, ArrowUp: 1, ArrowDown: 1,
    PageDown: 1, PageUp: 1, " ": 1, Home: 1, End: 1, Escape: 1,
    o: 1, f: 1, n: 1, "?": 1,
    b: 1, B: 1, ".": 1, e: 1, t: 1, r: 1, m: 1, M: 1, c: 1, z: 1, x: 1,
    j: 1, k: 1, K: 1, l: 1, L: 1, h: 1,
    "+": 1, "=": 1, "-": 1, "_": 1
  };
  // Und die, die nicht in jedem Deck jemand hoert: die Ziffern (cue-Punkte
  // oder Klassenuhr), die Klangtasten des Decks und am Pult `⇧t`, `d`, `,`.
  // Gefragt wird im Augenblick des Drucks -- ob eine Ziffer etwas tut, haengt
  // an der Folie, und was niemand hoert, bleibt beim eingebetteten Dokument.
  function tasteGehoertUns(e) {
    if (e.metaKey || e.ctrlKey || e.altKey) return false;
    if (TASTEN_DECK[e.key]) return true;
    if (ROLLE === "speaker" && /^[Td,]$/.test(e.key)) return true;
    if (/^[0-9]$/.test(e.key)) {
      return (UHR_TASTEN && SPV.clock !== false)
        || !!(STEPS[current] && adHier().length);
    }
    return !!klangTabelle()[e.key];
  }
  function tastenBruecke(frame) {
    // A foreign origin cannot be reached, and it will not become reachable.
    if (frame.tsTastenFremd) return;
    var d = null;
    try { d = frame.contentDocument; } catch (x) { frame.tsTastenFremd = 1; return; }
    // The document is remembered, not a yes or no. A `srcdoc` frame starts on
    // a throwaway `about:blank` and replaces it a moment later, and whoever
    // ticks himself off after the first attempt has hung his listener on the
    // document that was thrown away. Measured: in the talk window the timing
    // happened to work out, in the speaker view it did not, and there the
    // arrow key stayed dead.
    if (!frame.tsTastenLoad) {
      frame.tsTastenLoad = 1;
      frame.addEventListener("load", function () { tastenBruecke(frame); });
    }
    if (!d || frame.tsTastenDoc === d) return;
    frame.tsTastenDoc = d;
    d.addEventListener("keydown", function (e) {
      if (e.defaultPrevented) return;
      if (!tasteGehoertUns(e)) return;
      if (tippt(e)) return;
      // Dispatched at our own document, so both receivers see it exactly as
      // they see a key of their own. No loop: this one is not in the frame.
      document.dispatchEvent(new KeyboardEvent("keydown", {
        key: e.key, code: e.code, bubbles: true, cancelable: true,
        // Sonst stempelte eine gehaltene Ziffer die Uhr je Anschlag neu.
        repeat: e.repeat,
        ctrlKey: e.ctrlKey, altKey: e.altKey,
        shiftKey: e.shiftKey, metaKey: e.metaKey
      }));
      e.preventDefault();
    });
  }

  // ── Eine Marke ohne Ausdehnung ────────────────────────────────────────────
  //
  // Das Sprite bekommt seine Huelle aus dem Rechteck der Marke. Misst dieses
  // Rechteck in einer Richtung null, so bekommt das SVG darin ein
  // Ansichtsfenster der Breite oder Hoehe null -- und ein solches skaliert
  // seinen Inhalt unter `xMidYMid meet` mit dem Faktor null. Das Element steht
  // dann vollstaendig in der Seite, mit Pfad, Farbe und Strichbreite, und ist
  // trotzdem nicht da: gemessen an einer senkrechten Trennlinie, ueber die
  // ganze Hoehe kein einziger vom Grund abweichender Bildpunkt. Auf Papier
  // stand sie.
  //
  // Das ist der eine Ausgang, den es nicht geben darf: ein Deck verliert ein
  // Element, und nichts sagt es. Zur Uebersetzungszeit ist die Frage nicht zu
  // stellen -- ob ein Inhalt Flaeche hat, weiss Typst im Dokument nicht; es
  // ist derselbe blinde Fleck, wegen dessen dieses Paket ueberhaupt mit
  // Rechtecken in Signalfarbe arbeitet. Erst hier liegt das Rechteck da und
  // laesst sich messen.
  //
  // Einmal je Element und ueber `console.warn`, wie `federKlage`: so landet
  // die Klage in derselben Liste, die `typstage.pruef.fehler()` ausreicht.
  function folieVon(el) {
    var f = el.closest(".ts-slide");
    return f ? SLIDES.indexOf(f) + 1 : 0;
  }
  function masslosKlage(el, wo) {
    if (el.dataset.masslos) return;
    el.dataset.masslos = "1";
    console.warn("typstage: the tracked element " + (el.dataset.n || "?")
      + " on slide " + folieVon(el) + " has a marker with no " + wo + ". Its "
      + "sprite is given a viewport of that extent, and a viewport of zero "
      + "scales everything inside it to nothing: the element is in the page, "
      + "with its path and its colour, and cannot be seen. On paper it "
      + "stands. Put it in a box with a size, or give the element a width.");
  }

  // Der zweite Ausgang derselben Art: eine Marke, die gar nicht gefunden wird.
  // Das Sprite bekommt dann nie einen Ort, bleibt bei `opacity: 0` liegen und
  // fehlt ebenso still. Vier Runden hat `stelle` dafuer; was danach noch offen
  // ist, findet auch in einer fuenften nichts.
  function ohneMarkeKlage(el) {
    if (el.dataset.markenlos) return;
    el.dataset.markenlos = "1";
    console.warn("typstage: the tracked element " + (el.dataset.n || "?")
      + " on slide " + folieVon(el) + " finds no marker to sit on. It is "
      + "never placed and stays invisible. Either its marker has no extent at "
      + "all, or it is nested deeper than four tracked elements, which is as "
      + "far as the placing goes.");
  }

  // In rounds: a nested element has no mark in the background, the outer
  // element's hide() swallows it, but it has one in the outer element's
  // sprite. That one has to be placed first.
  // ── Leinwand und Ausschnitt ───────────────────────────────────────────────
  //
  // Zwei Rechtecke: Der AUSSCHNITT ist die Bühne, das, was der Saal sieht, und
  // er schneidet ab. Die LEINWAND ist, worauf die Folie gesetzt ist; sie ist
  // mindestens so groß und wächst mit dem Inhalt nach rechts und nach unten.
  // Ihre linke obere Ecke ist die des Ausschnitts.
  //
  // Gesagt wird sie nirgends: Typst schreibt die Maße der Leinwand als
  // `viewBox` in das SVG der Folie, und CFG kennt die Folie. Das Verhältnis
  // der beiden ist alles, was es braucht.
  function leinwandVon(f) {
    var svg = f.querySelector(".ts-bg svg");
    if (!svg) return null;
    var vb = (svg.getAttribute("viewBox") || "").split(/[\s,]+/);
    if (vb.length !== 4) return null;
    var w = +vb[2], h = +vb[3];
    if (!(w > 0) || !(h > 0)) return null;
    // Eine halbe Punktbreite Unterschied ist Rundung, keine Leinwand.
    if (w <= CFG.width + 0.5 && h <= CFG.height + 0.5) return null;
    return { w: w, h: h };
  }

  // Die Ebenen einer Folie auf ihre Leinwand stellen. Ohne Leinwand bleiben
  // sie, wie das Stilblatt sie setzt: über der ganzen Bühne.
  function leinwandStellen(f) {
    var lw = leinwandVon(f);
    [f.querySelector(".ts-bg"), f.querySelector(".ts-ov")].forEach(function (el) {
      if (!el) return;
      if (!lw) {
        el.style.width = ""; el.style.height = "";
        return;
      }
      el.style.width = (lw.w / CFG.width * 100) + "%";
      el.style.height = (lw.h / CFG.height * 100) + "%";
    });
  }

  function stelle(i) { gerade(SLIDES[i], function () { stelleGerade(i); }); }
  function stelleGerade(i) {
    var svg = SLIDES[i].querySelector(".ts-bg svg");
    if (!svg) return;
    leinwandStellen(SLIDES[i]);
    var bezug = svg.getBoundingClientRect();
    if (!bezug.width) return;
    var offen = [].slice.call(SLIDES[i].querySelectorAll(".ts-el"));
    for (var runde = 0; runde < 4 && offen.length; runde++) {
      var karte = marken(SLIDES[i], bezug);
      var rest = [];
      // Bildschirmpunkte je Folienpunkt, an der BUEHNE gelesen und nicht am
      // SVG der Folie: das faehrt mit der Kamera, und mit seiner Breite kam
      // deren Vergroesserung ein zweites Mal in jeden Rahmen -- 6006 Punkte
      // breit in einem Kasten von 1655.
      var lw0 = leinwandVon(SLIDES[i]);
      var skala = B.getBoundingClientRect().width / CFG.width;
      offen.forEach(function (el) {
        var r = karte[+el.dataset.n];
        if (!r) { rest.push(el); return; }
        setzen(el, r);
        if (el.classList.contains("ts-textbox")) {
          tbBreite(el, r.w * (lw0 ? lw0.w : CFG.width));
        }
        // Gestellt ist es jetzt -- aber wenn das Rechteck in einer Richtung
        // nichts misst, ist "gestellt" nur ein Wort.
        if (!r.w || !r.h) {
          masslosKlage(el, !r.w ? (!r.h ? "width and no height"
                                        : "width") : "height");
        }
        if (r.wirt) el.dataset.parent = r.wirt; else delete el.dataset.parent;
        // Corner radius in points, scaled along with the stage.
        if (el.dataset.radius && +el.dataset.radius > 0) {
          el.style.borderRadius = (+el.dataset.radius * skala) + "px";
          el.style.overflow = "hidden";
        }
        // An iframe measures in real CSS pixels and knows nothing of the
        // stage: in a large window its content would stay small inside a big
        // box. So it is given the size in slide units and then zoomed, that
        // way it always sees the same area.
        //
        // Scaled with `transform: scale()`, not `zoom`. `zoom` was the first
        // choice, for a reason that has since been measured false twice.
        //
        // It is wrong in WebKit: `zoom` on an iframe scales the element box
        // *and*, once more, the painting of the document inside it, so the
        // content lands at skala * skala instead of skala. Measured in
        // Safari 26.4 with 0.3: the guest filled 30 % of its frame instead
        // of all of it, and the speaker view -- where the stage sits in a
        // small tile and the scale is far below one -- showed every embedded
        // document far too small. Chromium paints it once, as expected.
        //
        // And the blur that spoke for `zoom` is gone: a frame at 1.71, the
        // scale of an ordinary full-screen stage, comes out as sharp under
        // `transform` as under `zoom`. Engines re-rasterise a frame under a
        // static transform.
        //
        // The price is the layout box: it now stands in slide points, not in
        // screen pixels, so it overhangs its host wherever the stage scales
        // down. The host clips it.
        var frame = el.querySelector("iframe");
        if (frame) {
          tastenBruecke(frame);
          // Verhaeltnisse zur Leinwand, wo die Folie eine hat.
          var w = r.w * (lw0 ? lw0.w : CFG.width);
          var h = r.h * (lw0 ? lw0.h : CFG.height);
          var neu = w + "px|" + h + "px|" + skala;
          if (frame.dataset.mass !== neu) {
            frame.dataset.mass = neu;
            // `zoom: false` means: span the frame in real screen pixels and
            // let the content reflow itself. That is the point of opting
            // out. Otherwise an embedded document would always show the same
            // crop, just rasterised larger.
            // A video provider needs its real viewport to choose a stream size.
            // Scaling a small iframe also magnifies its mobile controls.
            var ohneZoom = el.dataset.zoom === "0" || !!frame.dataset.tsYoutube;
            frame.style.width = (ohneZoom ? w * skala : w) + "px";
            frame.style.height = (ohneZoom ? h * skala : h) + "px";
            frame.style.zoom = "";
            frame.style.transformOrigin = ohneZoom ? "" : "0 0";
            frame.style.transform = ohneZoom ? "" : "scale(" + skala + ")";
            // The scale noted separately: converting a pointer into the frame
            // needs it as a number, and out of `style.transform` it would
            // have to be parsed back.
            if (ohneZoom) delete frame.dataset.skala;
            else frame.dataset.skala = skala;
            el.style.overflow = "hidden";
            // An embedded app that draws has to be told, because its own
            // window need not have changed at all: where only the zoom moves,
            // the inner viewport keeps its size and no `resize` fires in
            // there. The message says "your box is new", and what to do about
            // it is the embedded document's business, not ours.
            // Both measurements, because they say different things. `w` and
            // `h` are the box in points of the slide and therefore the same
            // number in every window; `px` is the same box in screen points
            // and a different number in every window. Whoever wants to draw
            // sharply needs the second, whoever wants every window to show
            // the same thing needs the first.
            try {
              frame.contentWindow.postMessage({ typstage: 1, mass: 1,
                w: w, h: h, px: skala }, "*");
            } catch (e) {}
            // The older, direct way, for a companion package that predates
            // the message.
            try { frame.contentWindow.ggbApplet.recalculateEnvironments(); }
            catch (e) {}
          }
        }
      });
      if (rest.length === offen.length) break;
      offen = rest;
    }
    // Was nach allen Runden keine Marke gefunden hat, bekommt keine mehr.
    offen.forEach(ohneMarkeKlage);
  }

  function vermessen(i) {
    var svg = SLIDES[i].querySelector(".ts-bg svg");
    return svg ? gerade(SLIDES[i], function () {
      return marken(SLIDES[i], svg.getBoundingClientRect());
    }) : {};
  }

  // ── Die Kamera ────────────────────────────────────────────────────────────
  //
  // Typst gibt zur Uebersetzungszeit keine Geometrie heraus -- `here()
  // .position()` liefert in der HTML-Ausgabe ueberall (0, 0), und genau das
  // ist der Grund, warum dieses Paket mit Rechtecken in Signalfarbe arbeitet.
  // Hier unten liegt die Sache umgekehrt: die Rechtecke *muessen* bekannt
  // sein, sonst faende kein Sprite seinen Platz. Eine Kamera haengt sich
  // daran. Sie zielt auf ein `pin`, schlaegt dessen Rechteck nach und rechnet
  // sich aus, wohin sie zu fahren hat.
  //
  // Gefahren werden zwei Ebenen der Folie: der Hintergrund und die
  // Sprite-Ebene darueber. Beide sind derselbe Kasten (`inset:0`), beide
  // bekommen dieselbe Zeichenkette, also bleiben sie deckungsgleich.
  //
  // Was *nicht* mitfaehrt, faellt aus dem Aufbau, den die Seite ohnehin hat:
  // die Folienzier, die Tinte und die Flugebene liegen als eigene Ebenen ueber
  // der Buehne und gehoeren nicht zur Folie. Fussleiste, Fortschritt und
  // laufender Kopf stehen also weiter, wo sie stehen, waehrend die Folie unter
  // ihnen groesser wird; was aus dem Bild faehrt, schneidet `#ts-stage` mit
  // seinem `overflow:hidden` ab. Der Titel dagegen faehrt mit -- er steht im
  // Rumpf der Folie und gehoert ihr.
  //
  // `stelle()` bleibt unberuehrt. Es misst jede Marke im Verhaeltnis zum
  // Kasten des Hintergrund-SVG, und eine gleichmaessige Streckung mit
  // Verschiebung laesst Verhaeltnisse in Ruhe: Zaehler und Nenner bekommen
  // denselben Faktor. Aus demselben Grund steht die Verschiebung in Prozent
  // der eigenen Kastenbreite und nie in Pixeln -- sie ueberlebt jede
  // Fenstergroesse ohne Nachrechnen, und dieselbe Zeichenkette taugt fuer das
  // Standbild der Sprechervorschau, das ein Zehntel so gross ist.

  // Das Rechteck eines Pins, in Verhaeltnissen zum Kasten der Folie. `null`,
  // wenn keiner dieses Namens gezeichnet ist.
  function kameraKasten(slide, nr) {
    return gerade(slide, function () { return kameraKastenGerade(slide, nr); });
  }
  function kameraKastenGerade(slide, nr) {
    var svg = slide.querySelector(".ts-bg svg");
    if (!svg) return null;
    var bezug = svg.getBoundingClientRect();
    if (!bezug.width || !bezug.height) return null;
    var l = null, o = null, r = null, u = null;
    slide.querySelectorAll("path").forEach(function (p) {
      var f = (p.getAttribute("fill") || "").toLowerCase();
      // `#fd` statt `#fe`: das ist der Unterschied zwischen einem Pin und der
      // Messflaeche eines verfolgten Elements.
      if (f.length !== 9 || f.slice(0, 3) !== "#fd" || f.slice(7) !== "00") return;
      if (parseInt(f.slice(3, 7), 16) !== nr) return;
      // Wie bei `marken`: eine Marke in einem Sprite, das noch keinen Platz
      // gefunden hat, misst Unsinn.
      var wirt = p.closest(".ts-el");
      if (wirt && !wirt.style.width) return;
      var k = p.getBoundingClientRect();
      if (!k.width && !k.height) return;
      // Zwei Pins desselben Namens auf einer Folie: die Huelle um beide. Fuer
      // einen Morph ist das der Fall, in dem sich eine Glyphe sichtbar teilt;
      // hier ist es die Antwort auf "zeig mir diese beiden".
      l = l === null ? k.left : Math.min(l, k.left);
      o = o === null ? k.top : Math.min(o, k.top);
      r = r === null ? k.right : Math.max(r, k.right);
      u = u === null ? k.bottom : Math.max(u, k.bottom);
    });
    if (l === null) return null;
    return { x: (l - bezug.left) / bezug.width, y: (o - bezug.top) / bezug.height,
             w: (r - l) / bezug.width, h: (u - o) / bezug.height };
  }

  // Einmal je Name geklagt und nicht je Schritt: wer auf einer Folie hin und
  // her blaettert, bekaeme dieselbe Zeile sonst zwanzigmal.
  var KAMERA_KLAGE = {};

  // Die Verschiebung, die das Detail mitsamt seinem Rand ins Bild rueckt --
  // oder die leere Zeichenkette, also die ganze Folie.
  function kameraFahrt(slide, k) {
    var r = kameraKasten(slide, k.pin);
    if (!r) {
      if (!KAMERA_KLAGE[k.name]) {
        KAMERA_KLAGE[k.name] = 1;
        console.warn("typstage: camera(" + k.name + ") finds no pin of that "
          + "name drawn on this slide. The slide stays whole.");
      }
      return "";
    }
    var mx = (+k.margin || 0) / CFG.width, my = (+k.margin || 0) / CFG.height;
    var x = r.x - mx, y = r.y - my, w = r.w + 2 * mx, h = r.h + 2 * my;
    if (!(w > 0) || !(h > 0)) return "";
    // Die kleinere der beiden Streckungen: nur so ist das ganze Detail zu
    // sehen und nicht seine Mitte.
    var s = Math.min(1 / w, 1 / h);
    // Ein Detail, das schon so gross ist wie die Folie, gibt nichts zu fahren.
    if (!(s > 1.0001)) return "";
    var cx = x + w / 2, cy = y + h / 2;
    return "translate(" + ((0.5 - cx * s) * 100).toFixed(4) + "%,"
         + ((0.5 - cy * s) * 100).toFixed(4) + "%) scale(" + s.toFixed(5) + ")";
  }

  // ── Der Ausschnitt folgt dem, was aufgedeckt wird ────────────────────────
  //
  // Eine Folie mit Leinwand zeigt dem Saal ihren Ausschnitt, und was ein
  // Schritt darunter oder daneben aufdeckt, läge sonst ungesehen im Dunkeln.
  // Gefahren wird deshalb so weit, wie es nötig ist, und keinen Punkt weiter:
  // Was schon zu sehen ist, bewegt sich nicht.
  //
  // Gerechnet wird in Prozent der Ebene, und das ist kein Umweg: Die Sprites
  // tragen ihre Lage ohnehin so (`setzen`), und die Ebene trägt die Fahrt als
  // `translate` in denselben Prozenten. Ein `getBoundingClientRect` wäre die
  // Lage NACH der laufenden Fahrt und rechnete sich selbst mit.
  function neuAufSchritt(f, schritt) {
    var neu = [];
    f.querySelectorAll(".ts-el").forEach(function (el) {
      if (!el.style.height) return;                 // noch nicht gestellt
      if (!(zustand(el, schritt) > 0)) return;
      if (schritt > 0 && zustand(el, schritt - 1) > 0) return;
      var x = parseFloat(el.style.left), y = parseFloat(el.style.top);
      var w = parseFloat(el.style.width), h = parseFloat(el.style.height);
      if ([x, y, w, h].some(function (z) { return !isFinite(z); })) return;
      neu.push({ x: x, y: y, w: w, h: h });
    });
    return neu;
  }

  // Der Ausschnitt eines Schritts -- und zwar als Rechnung ueber den Schritt
  // allein, nicht ueber den Weg dorthin.
  //
  // Das ist der Unterschied, an dem die erste Fassung scheiterte: Sie fuhr
  // vom zuletzt erreichten Stand aus weiter und nur so weit, wie noetig --
  // vorwaerts richtig, rueckwaerts gar nicht. Wer zurueckblaetterte, blieb
  // unten stehen, obwohl der Schritt laengst wieder oben stand, und ein
  // Sprung mitten auf die Folie hing davon ab, wo der Vortrag vorher war.
  // Jetzt steht der Ausschnitt fuer jeden Schritt fest: dasselbe Bild,
  // gleich ob vorwaerts, rueckwaerts oder hergesprungen.
  //
  // Gerechnet wird von der linken oberen Ecke aus: die kleinste Fahrt, die
  // das Neue dieses Schritts zeigt. Vorwaerts ist das dieselbe Zahl wie
  // vorher -- eine Rechnung, die nach unten weiterlaeuft, schiebt sich so
  // Schritt um Schritt herunter --, und rueckwaerts faehrt sie denselben Weg
  // zurueck.
  //
  // Bringt ein Schritt nichts Neues (eine Pause, eine Kette, die nur dimmt),
  // gilt der letzte, der etwas brachte: Der Ausschnitt soll nicht
  // heimspringen, nur weil ein Schritt still ist.
  function folgeFahrt(f, schritt) {
    var lw = leinwandVon(f);
    if (!lw) return "";
    var neu = [], s = schritt;
    while (s >= 1 && !neu.length) { neu = neuAufSchritt(f, s); s--; }
    if (!neu.length) return "";
    // Der Ausschnitt in Prozent der Leinwand.
    var sichtB = CFG.width / lw.w * 100, sichtH = CFG.height / lw.h * 100;
    // Das Rechteck um alles, was dieser Schritt bringt.
    var l = Math.min.apply(null, neu.map(function (r) { return r.x; }));
    var o = Math.min.apply(null, neu.map(function (r) { return r.y; }));
    var re = Math.max.apply(null, neu.map(function (r) { return r.x + r.w; }));
    var u = Math.max.apply(null, neu.map(function (r) { return r.y + r.h; }));
    // Ein Rand, damit das Neue nicht an der Kante klebt: ein Zwanzigstel des
    // Ausschnitts, aber nie mehr, als noch Platz ist.
    var randX = Math.min(sichtB / 20, Math.max(0, (sichtB - (re - l)) / 2));
    var randY = Math.min(sichtH / 20, Math.max(0, (sichtH - (u - o)) / 2));
    // Deckt die Kopfschicht auch den Fuss zu (`foot-cover`), zaehlt als unterer
    // Rand mindestens dieser Streifen: Sonst fuehre das Neue genau darunter.
    // Aber nie so weit, dass es dafuer oben unter dem Kopf verschwindet, es sei
    // denn, sein Anfang ist ohnehin nicht mehr zu sehen.
    var kopf = f.querySelector(".ts-kopf"), fuss = 0, oben = 0;
    // Nur in den Streifen der Fusszeile gewachsen (`data-knapp`): Zugedeckt
    // wird er erst, wenn etwas Aufgedecktes hineinragt. Ohne das schwenkt die
    // Folie nie, und ihre letzte Zeile laege fuer immer unter dem Papier.
    if (kopf && kopf.dataset.knapp === "") {
      var kante = sichtH * (1 - kopf.dataset.fuss) + 0.5;
      if ([].some.call(f.querySelectorAll(".ts-el"), function (el) {
        return parseFloat(el.style.top) + parseFloat(el.style.height) > kante;
      })) kopf.dataset.knapp = "deckt";
    }
    if (kopf && kopf.dataset.fuss && kopf.dataset.knapp !== "") {
      fuss = kopf.dataset.fuss * sichtH; oben = kopf.dataset.kopf * sichtH;
    }
    var frei = sichtH - oben - (u - o);
    var randU = Math.max(randY, frei < 0 ? fuss : Math.min(fuss, frei));
    // Die kleinste Fahrt von der Ecke aus, die das Rechteck zeigt.
    var x = 0, y = 0;
    if (l - randX < x) x = l - randX;
    else if (re + randX > x + sichtB) x = re + randX - sichtB;
    if (o - randY < y) y = o - randY;
    else if (u + randU > y + sichtH) y = u + randU - sichtH;
    // Nicht über die Leinwand hinaus.
    x = Math.max(0, Math.min(x, 100 - sichtB));
    y = Math.max(0, Math.min(y, 100 - sichtH));
    return (x || y)
      ? "translate(" + (-x).toFixed(4) + "%," + (-y).toFixed(4) + "%)" : "";
  }

  // Welche Fahrt auf einem Schritt gilt. Die letzte, die ihn deckt: zwei
  // Fahrten koennen sich ueberlappen, und dann gewinnt die spaetere im
  // Quelltext -- eine Regel, die man lesen kann, statt zweier Kameras, die
  // sich stumm streiten.
  function kameraStand(i, schritt) {
    var liste = KAMERAS[i] || [], treffer = null;
    for (var k = 0; k < liste.length; k++) {
      if (activeAt(liste[k].at, schritt)) treffer = liste[k];
    }
    return treffer;
  }

  // Eine Ebene an ihren Platz. `sofort` heisst stellen statt fahren: beim
  // Betreten einer Folie und bei einem Sprung gibt es keinen Weg, den jemand
  // gesehen haette. Dasselbe gilt unter "Bewegung reduzieren" -- was dort
  // wegfaellt, ist genau der Weg, und der Ausschnitt selbst ist kein Weg,
  // sondern der Inhalt.
  //
  // Der Ausgangswert wird *gerechnet* abgelesen und nicht aus dem Stil
  // genommen: wer mitten in einer Fahrt weiterblaettert, soll von dort
  // weiterfahren und nicht an den Anfang zurueckspringen. Deshalb erst
  // `getComputedStyle`, dann abbrechen, dann neu setzen.
  function kameraZiehen(el, bis, d, takt, sofort) {
    if ((el.style.transform || "") === bis && !el.tsKam) return;
    var von = getComputedStyle(el).transform;
    if (el.tsKam) { try { el.tsKam.cancel(); } catch (e) {} el.tsKam = null; }
    el.style.transform = bis;
    if (sofort) return;
    // Nichts zu sehen, also nichts zu zeigen. Beide Seiten kommen aus
    // `getComputedStyle` und sind darum gleich geschrieben.
    if (von === getComputedStyle(el).transform) return;
    var a = el.animate([{ transform: von }, { transform: bis || "none" }],
                       { duration: d, easing: takt });
    el.tsKam = a;
    a.onfinish = function () { el.tsKam = null; try { a.cancel(); } catch (e) {} };
  }

  // Wohin die Folie auf einem Schritt faehrt und wie lange.
  function kameraPlan(i, schritt) {
    var f = SLIDES[i], k = kameraStand(i, schritt);
    // Der Rueckweg gehoert der Fahrt, aus der er herausfuehrt. Sonst faehre
    // eine Kamera mit `duration: 1400` gemaechlich hinein und schnellte in der
    // Hauszeit wieder heraus.
    var w = k || f.tsKamZuletzt;
    return { k: k, bis: k ? kameraFahrt(f, k) : folgeFahrt(f, schritt),
             d: (w && +w.duration) || 700, takt: (w && w.easing) || EASE };
  }

  // `rest` ist die Zeit, die ein umgekehrter Flug noch braucht (`goto`): dann
  // kommt die Fahrt mit ihm an und nicht nach ihm.
  function kameraStellen(i, schritt, sofort, rest) {
    var f = SLIDES[i];
    if (!f) return;
    var p = kameraPlan(i, schritt);
    if (p.k) f.tsKamZuletzt = p.k;
    var still = sofort || wenigerBewegung();
    [f.querySelector(".ts-bg"), f.querySelector(".ts-ov")].forEach(function (el) {
      if (el) kameraZiehen(el, p.bis, rest || p.d, p.takt, still);
    });
  }

  // Die Fahrt, die ein Schritt auf derselben Folie gleich beginnt, oder null,
  // wenn sich nichts bewegt. Ein Flug muss sie kennen, bevor sie beginnt: Er
  // landet, wo sein Ziel NACH ihr steht.
  function fahrtVoraus(i, schritt) {
    var ov = SLIDES[i].querySelector(".ts-ov");
    if (!ov) return null;
    var p = kameraPlan(i, schritt);
    if (!ov.tsKam) {
      // Gerechnet verglichen wie in `kameraZiehen`: der Browser schreibt den
      // Stil anders zurueck, als er gesetzt wurde, und ein Vergleich der
      // Zeichenketten hielte jede stehende Kamera fuer eine fahrende.
      var steht = ov.style.transform, von = getComputedStyle(ov).transform;
      ov.style.transform = p.bis;
      var bis = getComputedStyle(ov).transform;
      ov.style.transform = steht;
      if (von === bis) return null;
    }
    return { ebene: ov, bis: p.bis, d: p.d };
  }
  // Messen, als waere die Fahrt schon zu Ende. Wie `gerade`: `!important`
  // schlaegt auch eine laufende Fahrt.
  function amZiel(fahrt, messen) {
    if (!fahrt) return messen();
    var st = fahrt.ebene.style, vorher = st.transform;
    st.setProperty("transform", fahrt.bis || "none", "important");
    try { return messen(); }
    finally { st.removeProperty("transform"); st.transform = vorher; }
  }

  // ── Less motion ───────────────────────────────────────────────────────────
  //
  // `prefers-reduced-motion: reduce` is set by the person at the machine, in
  // the operating system, and the browser hands it on. It asks for less
  // motion, not for less deck: what this runtime drops is travel, and only
  // travel. Opacity stays everywhere, because a fade says "this is new"
  // without carrying anything across the screen, and that saying is the
  // whole job of an entrance.
  //
  // Read afresh at every use rather than latched at load. Someone who turns
  // the setting on during a talk gets the next step under the new rule, and
  // a flipbook already running stops within a frame; turning it off again
  // lets everything back in the same way. That costs a media-query lookup
  // per step, which is nothing, and saves a listener plus the state behind
  // it.
  var WENIGER = window.matchMedia
    ? window.matchMedia("(prefers-reduced-motion: reduce)") : null;
  function wenigerBewegung() { return !!(WENIGER && WENIGER.matches); }

  // ── Effects ───────────────────────────────────────────────────────────────
  var EFFECT = {
    "fade":       [{ opacity: 0 }, { opacity: 1 }],
    "fade-up":    [{ opacity: 0, transform: "translateY(14px)" },  { opacity: 1, transform: "none" }],
    "fade-down":  [{ opacity: 0, transform: "translateY(-14px)" }, { opacity: 1, transform: "none" }],
    "fade-left":  [{ opacity: 0, transform: "translateX(22px)" },  { opacity: 1, transform: "none" }],
    "fade-right": [{ opacity: 0, transform: "translateX(-22px)" }, { opacity: 1, transform: "none" }],
    "scale":      [{ opacity: 0, transform: "scale(.86)" },        { opacity: 1, transform: "none" }],
    "scale-down": [{ opacity: 0, transform: "scale(1.14)" },       { opacity: 1, transform: "none" }],
    "blur":       [{ opacity: 0, filter: "blur(7px)" },            { opacity: 1, filter: "blur(0px)" }],
    "rise":       [{ opacity: 0, transform: "translateY(26px) scale(.96)" }, { opacity: 1, transform: "none" }],
    "none":       [{ opacity: 1 }, { opacity: 1 }],
    // Kein Abgang, sondern ein Warten. `aufbau` legt eine Zeichnung in
    // Stufen uebereinander, eine je Schritt, und laesst immer nur eine
    // sehen. Ginge die abtretende Stufe auf dem gewohnten Weg, blendeten
    // zwei fast gleiche Bilder gegeneinander, und die Tinte, die beide
    // teilen, saenke waehrenddessen auf zwei Drittel -- das ganze Bild
    // blinkt. Also bleibt sie stehen, bis die neue da ist, und geht danach
    // ohne Bewegung: `fadeOut` faehrt von 1 nach 1 und setzt am Ende 0.
    //
    // Als Eintritt ist es dasselbe wie "none", und das ist kein Zufall: wer
    // wartet, statt zu gehen, kommt auch, ohne zu kommen. Rueckwaerts wird
    // genau das gebraucht: dort kommt die Stufe herein, die vorwaerts
    // gewartet hat, und sie kommt am besten, ohne zu kommen -- siehe `goto`.
    "hold":       [{ opacity: 1 }, { opacity: 1 }],
    // Sich selbst zeichnen. Was hier steht, ist nur die Haelfte davon: die
    // Blende, unter der die Feder laeuft. Fuer Text und gefuellte Formen ist
    // sie das Ganze -- die haben keine Kontur, die sich abfahren liesse --,
    // und unter "Bewegung reduzieren" bleibt sie fuer alle uebrig. Die andere
    // Haelfte macht `feder()` in `fadeIn` und `fadeOut`.
    "draw":       [{ opacity: 0 }, { opacity: 1 }]
  };

  // ── Ein Pfad, der sich selbst zeichnet ────────────────────────────────────
  //
  // `enter: "draw"`, manims `Create`. Ein gestrichener Pfad traegt seine
  // Laenge in sich: `stroke-dasharray` teilt ihn in einen Strich von genau
  // dieser Laenge und eine Luecke ebenso lang, und `stroke-dashoffset`
  // schiebt den Strich hinein. Bei vollem Versatz ist nichts da, bei null
  // alles -- dazwischen faehrt eine Feder den Pfad ab.
  //
  // Fuer Text geht das nicht, und zwar grundsaetzlich: Typst setzt Glyphen
  // als gefuellte Umrisse ohne Kontur, `stroke-width` ist dort 0, und einen
  // gefuellten Umriss kann man nicht entlangfahren. Text bleibt darum bei der
  // Blende, und `draw` ist beides zugleich: die Striche zeichnen sich, alles
  // uebrige blendet auf, wie es das ohne `draw` auch taete.
  //
  // Genau daraus folgt, was unter "Bewegung reduzieren" geschieht -- naemlich
  // nichts Besonderes. Die Regel des Pakets lautet: Deckkraft bleibt, Weg
  // faellt weg. Das Zeichnen *ist* der Weg; nimmt man ihn heraus, bleibt die
  // Blende stehen, die ohnehin darunter lag. `feder()` haelt dann still, und
  // das Element blendet auf wie jedes andere.
  //
  // Alle Pfade fahren *zugleich* los, und daran gibt es nichts zu drehen. Die
  // Reihenfolge im SVG ist die Malreihenfolge von Typst und keine, die das
  // Deck gewaehlt haette -- sie waere dieselbe Anmassung, die `pairs()` beim
  // Zuordnen nach Nachbarschaft ablehnt. Wer eine Reihenfolge will, sagt sie:
  // `stagger(enter: "draw", stride: 1, achse, kurve, tangente)` gibt jedem
  // Stueck seinen Schritt. Nacheinander machte ausserdem `duration` zu einer
  // Zahl, die niemand mehr lesen kann: sieben Striche zu 900ms sind 6,3
  // Sekunden.

  // Wie viele Pfade der Vortrag abgefahren hat, seit er geladen wurde.
  // Gezaehlt, wo sie entstehen, und nicht spaeter am DOM abgelesen: dieselbe
  // Lehre wie bei `FLUG`. Ein laufender Zaehler kann nicht zum falschen
  // Zeitpunkt gefragt werden.
  var FEDER = 0;

  // Steht der Knoten in einer Werkstatt statt auf der Folie? Was in `defs`,
  // `symbol`, `clipPath`, `mask` oder `pattern` liegt, wird nicht gezeichnet,
  // sondern anderswo benutzt -- ein Glyphenumriss etwa, den ein `use` an
  // dreissig Stellen holt. Wer daran drehte, drehte an allen dreissig.
  //
  // Von Hand die Kette hinauf und nicht mit `closest`: ein Typwaehler trifft
  // im SVG-Namensraum nur bei genauer Gross- und Kleinschreibung, und
  // `clipPath` gegen `clippath` ist ein Fehler, den niemand sieht.
  function inWerkstatt(n, el) {
    for (var p = n.parentNode; p && p !== el; p = p.parentNode) {
      var t = p.tagName;
      if (t === "defs" || t === "symbol" || t === "clipPath"
          || t === "mask" || t === "pattern") return true;
    }
    return false;
  }

  // Die Pfade eines Elements, die sich abfahren lassen, mit ihrer Laenge.
  function abfahrbar(el) {
    var aus = [];
    el.querySelectorAll("path").forEach(function (n) {
      if (strichBreite(n) <= 0) return;      // gefuellter Umriss, keine Kontur
      if (inWerkstatt(n, el)) return;
      // Ein Pfad, der schon gestrichelt ist, traegt sein Muster in demselben
      // Attribut. Es zu ueberschreiben hiesse, die Strichelung fuer die Dauer
      // der Zeichnung zu tilgen -- eine gestrichelte Hilfslinie waere
      // waehrend ihres Auftritts durchgezogen. Also blendet sie lieber.
      var muster = n.getAttribute("stroke-dasharray");
      if (!muster) {
        try { muster = getComputedStyle(n).strokeDasharray; } catch (e) { muster = ""; }
      }
      if (muster && muster !== "none") return;
      var laenge = 0;
      try { laenge = n.getTotalLength(); } catch (e) { laenge = 0; }
      if (!(laenge > 0)) return;
      aus.push({ node: n, laenge: laenge });
    });
    return aus;
  }

  // Was `feder` an den Pfaden hinterlassen hat, wieder wegnehmen.
  //
  // Die Feder sitzt eine Ebene unter dem Element, `getAnimations()` fragt aber
  // nur das Element selbst. Ohne dies bliebe ein unterbrochener Strich auf
  // halber Strecke stehen -- bei einem Sprung auf einen Schritt etwa, der den
  // Auftritt gar nicht spielt.
  function federWeg(el) {
    if (!el.dataset.feder) return;
    delete el.dataset.feder;
    el.querySelectorAll("[data-ts-feder]").forEach(function (n) {
      n.getAnimations().forEach(function (a) { try { a.cancel(); } catch (e) {} });
      n.style.strokeDasharray = "";
      n.style.strokeDashoffset = "";
      n.removeAttribute("data-ts-feder");
    });
  }

  // Wo die Feder in diesem Augenblick steht: je Pfad der Strichversatz, den
  // der Browser gerade zeichnet.
  //
  // Gelesen wird VOR `clearAnims`, genau wie `standJetzt` beim Element --
  // danach steht dort der Ruhewert. Ohne diesen Blick sprang eine Zeichnung,
  // die mitten im Zug umgekehrt wurde, erst ans Ende und fuhr von dort
  // zurueck: `clearAnims` nimmt der laufenden Animation den Lauf, und der
  // Pfad steht dann vollstaendig da.
  function federStand(el) {
    if (!el.dataset.feder) return null;
    var aus = [];
    el.querySelectorAll("[data-ts-feder]").forEach(function (n) {
      var o = parseFloat(getComputedStyle(n).strokeDashoffset);
      aus.push({ node: n, offset: isFinite(o) ? o : null });
    });
    return aus.length ? aus : null;
  }

  // Ein Element ohne einen einzigen abfahrbaren Pfad. Es blendet dann -- aber
  // nicht stillschweigend: wer `draw` schreibt, will eine Zeichnung sehen und
  // nicht eine Blende, die zufaellig gleich aussieht.
  //
  // Zur Uebersetzungszeit ist diese Meldung nicht zu haben. Typst gibt das SVG
  // erst beim Export heraus, und im Dokument gibt es keine Frage, die "hat
  // dieser Inhalt eine Kontur" beantwortete -- es ist derselbe blinde Fleck,
  // wegen dessen das Paket ueberhaupt mit Signalfarb-Rechtecken arbeitet.
  // Erst hier steht der Pfad da und laesst sich zaehlen.
  //
  // Einmal je Element und nicht einmal je Schritt: wer sechsmal durch das Deck
  // blaettert, braucht die Klage nicht sechsmal. Sie geht ueber `console.warn`
  // und landet damit in derselben Liste, die der Prueflauf ausliest.
  function federKlage(el) {
    if (el.dataset.federKlage) return;
    el.dataset.federKlage = "1";
    var f = el.closest(".ts-slide");
    var nr = f ? SLIDES.indexOf(f) + 1 : 0;
    console.warn("typstage: enter: \"draw\" on slide " + nr + " (element "
      + (el.dataset.n || "?") + ") finds no stroked path to trace. What is "
      + "drawn is an outline, and text has none: Typst sets glyphs as filled "
      + "shapes. The element fades in instead. draw is for a drawing, the "
      + "fade is for text.");
  }

  // Die Feder ansetzen. `zurueck` heisst, sie faehrt den Pfad wieder heraus --
  // der Rueckweg des Auftritts, den `goto` beim Zurueckblaettern spielt.
  function feder(el, dur, delay, zurueck, kurve, stand) {
    var pfade = abfahrbar(el);
    if (!pfade.length) { federKlage(el); return; }
    // Unter "Bewegung reduzieren" bleibt es bei der Blende, die ohnehin
    // daneben laeuft. Geklagt wird trotzdem: die Meldung gilt dem Deck und
    // nicht dieser Maschine, und wer die Einstellung anhat, soll dieselbe
    // Auskunft bekommen wie alle anderen.
    if (wenigerBewegung()) return;
    FEDER += pfade.length;
    el.dataset.feder = "1";
    pfade.forEach(function (p) {
      // Ein Zipfel Zugabe: `getTotalLength` misst die Geometrie, ein runder
      // Abschluss steht darueber hinaus. Ohne ihn bliebe am fertigen Strich
      // ein Haerchen offen.
      var d = p.laenge + 1;
      // Wo dieser Pfad steht, wenn er schon unterwegs war. Der neue Zug
      // beginnt dort und bekommt die Zeit, die der Rest des Weges wert ist --
      // dieselbe Rechnung wie `restDauer` bei der Blende, nur in Pixeln
      // Strichlaenge statt in Deckkraft.
      var ist = null;
      if (stand) {
        for (var si = 0; si < stand.length; si++) {
          if (stand[si].node === p.node) { ist = stand[si].offset; break; }
        }
      }
      var ziel = zurueck ? d : 0;
      var von = ist == null ? (zurueck ? 0 : d) : ist;
      var lauf = ist == null ? dur
        : Math.max(dur * 0.25, dur * Math.min(1, Math.abs(ziel - von) / d));
      p.node.setAttribute("data-ts-feder", "1");
      p.node.style.strokeDasharray = d + " " + d;
      p.node.style.strokeDashoffset = von;
      var a = p.node.animate(
        [{ strokeDashoffset: von }, { strokeDashoffset: ziel }],
        // Ein Pfad, der schon zeichnet, wartet nicht noch einmal: die
        // Verzoegerung gehoert dem ersten Zug.
        { duration: lauf, delay: ist == null ? delay : 0, easing: kurve,
          fill: "both" });
      // Am Ende steht der Pfad wieder da, wie Typst ihn geschrieben hat.
      // Sichtbar waere der Unterschied nicht -- ein Strich ueber die ganze
      // Laenge sieht aus wie kein Strichmuster --, aber die Vorschau der
      // Sprecheransicht klont diesen Knoten, und was sie klont, soll das
      // Original sein.
      a.onfinish = function () {
        p.node.style.strokeDasharray = "";
        p.node.style.strokeDashoffset = "";
        p.node.removeAttribute("data-ts-feder");
        try { a.cancel(); } catch (e) {}
      };
    });
  }

  // An animation with `fill: both` pins its end value even long after it is
  // done. Whoever sets the state anew has to clear it first, otherwise it
  // wins against the value that was set.
  function clearAnims(el) {
    el.getAnimations().forEach(function (a) { try { a.cancel(); } catch (e) {} });
    federWeg(el);
  }

  // ── Unterbrechen ──────────────────────────────────────────────────────────
  //
  // Wer mitten in einer Einblendung weiterblättert, soll nicht sehen, wie das
  // Bild an den Anfang zurückspringt und von dort neu läuft. `clearAnims`
  // nimmt einer laufenden Animation den Lauf, und das Element steht danach
  // auf seinem Ruhewert -- der neue Lauf begann bisher dort, wo der alte
  // begonnen hatte, und nicht dort, wo das Auge das Element zuletzt gesehen
  // hat. Drei kleine Helfer ändern das: `standJetzt` liest, wo es steht,
  // `abJetzt` setzt den neuen Lauf dort an, `restDauer` gibt ihm die Zeit,
  // die der Rest des Weges noch wert ist.

  // Wo ein Element in diesem Augenblick wirklich steht -- oder `null`, wenn
  // gerade nichts läuft und der Ruhewert ohnehin gilt. `getComputedStyle`
  // löst auch mitten in einer Animation auf, was der Browser zeichnet.
  function standJetzt(el) {
    var laeuft = el.getAnimations().some(function (a) {
      return a.playState === "running" || a.playState === "paused";
    });
    if (!laeuft) return null;
    var s = getComputedStyle(el);
    var stand = { opacity: s.opacity };
    if (s.transform && s.transform !== "none") stand.transform = s.transform;
    if (s.filter && s.filter !== "none") stand.filter = s.filter;
    return stand;
  }

  // Der Anfang des neuen Laufs: die Werte des Effekts, überschrieben von dem,
  // was gerade zu sehen ist. Überschrieben und nicht ersetzt, damit ein
  // Effekt, der etwas setzt, das gerade nicht in Bewegung ist, es behält.
  function abJetzt(anfang, stand) {
    if (!stand) return anfang;
    var neu = {}, k;
    for (k in anfang) neu[k] = anfang[k];
    for (k in stand) neu[k] = stand[k];
    return neu;
  }

  // Und wie lange der Rest noch dauert. Wer bei vier Fünfteln unterbricht, hat
  // nur noch ein Fünftel des Weges vor sich; die volle Dauer noch einmal wäre
  // ein Nachschleppen, und beim Umkehren sähe es aus, als hinge das Bild. Ein
  // Viertel bleibt als Untergrenze: darunter ist keine Bewegung mehr zu sehen,
  // sondern ein Ruck.
  function restDauer(dur, stand, anfang, ziel) {
    if (!stand || anfang.opacity == null || ziel.opacity == null) return dur;
    var weg = Math.abs(+ziel.opacity - +anfang.opacity);
    if (!weg) return dur;
    var rest = Math.abs(+ziel.opacity - parseFloat(stand.opacity));
    return Math.max(dur * 0.25, dur * Math.min(1, rest / weg));
  }

  // Die Kurve, auf der ein Element sich bewegt.
  //
  // Aufgeloest ist sie schon: `easing:` laesst den Namen in Typst zu einer
  // fertigen `cubic-bezier` werden, damit die Tabelle nur an einer Stelle
  // steht und ein Name, den es nicht gibt, gar nicht erst hier ankommt. Steht
  // nichts da, gilt die Hauskurve, und das ist der Fall in jedem Deck, das
  // `easing:` nie hinschreibt.
  //
  // Gilt fuer alles, was das Element selbst tut -- Auftritt, Abgang, Dimmen.
  // Nicht fuer den Folienwechsel und nicht fuer den Flug eines Morphs: der
  // eine gehoert der Folie und nicht dem Element, der andere hat zwei Enden.
  function takt(el) { return (el && erbt(el, "easing")) || EASE; }

  // The effect, with its travel taken out when less motion is asked for.
  // Every entry of the table above names an opacity in both of its two
  // states, so stripping it down to that leaves a plain fade and never an
  // empty pair. What goes with the rest is `blur`'s blur: it does not move,
  // but it is decoration on top of the fade, and the fade already carries
  // everything the effect has to say.
  function effekt(name) {
    var f = EFFECT[name] || EFFECT["fade"];
    if (!wenigerBewegung()) return f;
    return [{ opacity: f[0].opacity }, { opacity: f[1].opacity }];
  }

  function fadeIn(el, name, dur, delay) {
    var stand = standJetzt(el);
    var fstand = federStand(el);
    clearAnims(el);
    // "none" means no effect. Animating from 1 to 1 would not merely be
    // pointless: played backwards it would keep the element visible.
    //
    // "hold" laeuft hier mit, und zwar aus demselben Grund, aus dem es als
    // Abgang ein Warten ist: wer wartet, statt zu gehen, kommt auch, ohne zu
    // kommen. `goto` ruft es beim Zurueckblaettern fuer die Stufe, die
    // hereinkommt -- sie liegt vollstaendig unter der, die noch abtritt, und
    // waere waehrend ihres ganzen Auftritts ohnehin verdeckt.
    if (name === "none" || name === "hold") { el.style.opacity = "1"; return; }
    // Die Feder faehrt unter der Blende. Beides zugleich und beide gleich
    // lang: die Striche zeichnen sich, alles ohne Kontur blendet auf.
    if (name === "draw") feder(el, dur, delay, false, takt(el), fstand);
    var f = effekt(name);
    // Was gerade zu sehen ist, BEVOR `clearAnims` es wegnimmt -- oben in
    // dieser Funktion steht der Abbruch, hier der Blick darauf ist zu spät.
    // Deshalb hat `fadeIn` ihn schon gelesen und reicht ihn als `stand`
    // herein.
    el.style.opacity = "";
    var a = el.animate([abJetzt(f[0], stand), f[1]],
      { duration: restDauer(dur, stand, f[0], f[1]),
        // Ein Element, das schon in Bewegung ist, wartet nicht noch einmal:
        // die Verzögerung gehört dem ersten Auftritt.
        delay: stand ? 0 : delay, easing: takt(el), fill: "both" });
    a.onfinish = function () { el.style.opacity = "1"; a.cancel(); };
  }

  // How far down a dimmed element goes. Not a taste, a measurement. Dimming
  // composites the ink towards the ground, so the ground decides what it
  // costs, and the value is the smallest hundredth at which body text still
  // meets the 4.5 to 1 the package's contrast contract asks of it, on
  // all five bundled palettes, upright and inverted, on the paper and on a
  // card surface. The tightest of the twenty is `parchment` on its own paper:
  // 4.57 at 0.65 and 4.44 at 0.64. The most forgiving is `mono` inverted at
  // 8.60, because opacity costs far less on a dark ground than on a light
  // one. Between full and dimmed there remain 1.94 to 3.23 to 1, so the step
  // is plainly visible everywhere. The arithmetic is `contrast()` in
  // `src/palettes.typ`.
  //
  // It holds for text in the ink colour, which is what a point is set in.
  // Dimming something already quiet, a `muted` footer or an accent-coloured
  // word, drops under the contract; the manual says so.
  var DIM = 0.65;

  function fadeOut(el, name, dur, von) {
    var stand = standJetzt(el);
    var fstand = federStand(el);
    clearAnims(el);
    if (name === "none") { el.style.opacity = "0"; return; }
    // Ein Warten dauert so lange wie der Eintritt, den es abwartet. `goto`
    // gibt einem Abgang drei Viertel der Dauer und dem, was hereinkommt, die
    // ganze; die abtretende Stufe ginge sonst, wenn die neue erst bei drei
    // Vierteln steht, und das Bild saenke fuer den Rest des Wegs doch noch
    // ab. Als *Abgang* wird "hold" rueckwaerts nie gefragt: dort spielt
    // `goto` den Eintritt rueckwaerts, und der heisst anders. Gefragt wird es
    // rueckwaerts als Eintritt, fuer die Stufe, die hereinkommt -- siehe
    // `fadeIn`.
    if (name === "hold") dur = dur / 0.75;
    // Rueckwaerts faehrt die Feder heraus. Das ist der Rueckweg des Auftritts
    // -- `goto` ruft beim Zurueckblaettern `fadeOut` mit dem *enter*-Namen --
    // und ebenso ein `exit: "draw"`, wenn ein Element seinen Bereich verlaesst.
    if (name === "draw") feder(el, dur, 0, true, takt(el), fstand);
    var f = effekt(name);
    var ab = f[1];
    // Leaving out of the dimmed state starts where the element stands. Taken
    // from the effect's full end value it would flash back to full strength
    // for one frame before it goes.
    if (von != null && von !== 1) {
      ab = {};
      for (var k in f[1]) ab[k] = f[1][k];
      ab.opacity = von;
    }
    var a = el.animate([abJetzt(ab, stand), f[0]],
      { duration: restDauer(dur, stand, ab, f[0]), easing: takt(el),
        fill: "both" });
    a.onfinish = function () { el.style.opacity = "0"; try { a.cancel(); } catch (e) {} };
  }

  // Between two resting opacities, with no effect and no travel. Dimming is
  // not an entrance and not a departure: the point does not move, it only
  // steps back or comes forward again.
  function fadeTo(el, von, bis, dur) {
    var stand = standJetzt(el);
    clearAnims(el);
    var a = el.animate([abJetzt({ opacity: von }, stand), { opacity: bis }],
      { duration: restDauer(dur, stand, { opacity: von }, { opacity: bis }),
        easing: takt(el), fill: "both" });
    a.onfinish = function () {
      el.style.opacity = String(bis); try { a.cancel(); } catch (e) {}
    };
  }

  // The three states a sprite rests in, on the element as well as in the
  // markup: 0 not drawn, 1 drawn muted, 2 drawn. `data-on` keeps meaning
  // "is on the slide", so whatever asks that question -- a morph looking for
  // its source, the pointer looking for a frame -- finds a dimmed element
  // too, because it is on the slide.
  function ruhe(el, z) {
    if (z === 0) {
      delete el.dataset.on; delete el.dataset.dim; el.style.opacity = "0";
    } else if (z === 1) {
      el.dataset.on = "1"; el.dataset.dim = "1";
      el.style.opacity = String(DIM);
    } else {
      el.dataset.on = "1"; delete el.dataset.dim; el.style.opacity = "1";
    }
  }

  // Which of the three a sprite is in on a given step.
  function eigenerZustand(el, schritt) {
    if (activeAt(el.dataset.at, schritt)) return 2;
    // The cheap question first. Almost every selector runs to the end of the
    // slide, and then there is nothing to look up.
    if (schritt > endeBei(el.dataset.at) && erbt(el, "after") === "dimmed") return 1;
    return 0;
  }

  function wirtVon(el) {
    if (!el.dataset.parent) return null;
    var folie = el.closest(".ts-slide");
    return folie
      ? folie.querySelector('.ts-el[data-n="' + el.dataset.parent + '"]') : null;
  }

  // Nothing is more visible than what it sits inside.
  //
  // A tracked element inside another keeps its own range -- `morph`, `video`,
  // `embed` and `flipbook` all default to `at: "1-"` -- and the sprites are
  // siblings in the DOM, so the host cannot hide it by covering it. Measured
  // on a `morph` inside an `anim(at: "2-")`: on step 1 the formula stood there
  // at full strength while its own bullet was still invisible.
  //
  // The host is known: `stelle` writes `data-parent` whenever a marker was
  // found inside another element's sprite. So the state is simply capped by
  // the host's, up the whole chain. An inner element may still be *less*
  // visible than its host -- that is what its own range is for.
  function zustand(el, schritt, tiefe) {
    var z = eigenerZustand(el, schritt);
    if (z === 0 || (tiefe || 0) > 8) return z;
    var wirt = wirtVon(el);
    if (!wirt) return z;
    return Math.min(z, zustand(wirt, schritt, (tiefe || 0) + 1));
  }

  // ── Magic move ────────────────────────────────────────────────────────────
  // Typst bakes the font size into the outline: the same glyph has different
  // path data at 20pt and at 34pt, and therefore different symbol ids. For
  // pairing, the outline is normalised to its largest coordinate: what
  // remains is the shape, and the size drops out.
  var sigCache = {};
  function signatur(id) {
    if (sigCache[id] != null) return sigCache[id];
    var sym = document.getElementById(id.replace(/^#/, ""));
    var d = "";
    if (sym) sym.querySelectorAll("path").forEach(function (p) {
      d += (p.getAttribute("d") || "") + "|";
    });
    var max = 0;
    (d.match(/-?\d+(\.\d+)?/g) || []).forEach(function (z) {
      max = Math.max(max, Math.abs(+z));
    });
    var sig = max ? d.replace(/-?\d+(\.\d+)?/g, function (z) {
      return Math.round(+z / max * 1000) / 1000;
    }) : d;
    sigCache[id] = sig;
    return sig;
  }

  // Pins sit as transparent rectangles behind their content, the same
  // construction as the element marks, only with #fd instead of #fe. The
  // number inside is computed from the name, so equal names give the same
  // number.
  function pinFelder(el) {
    var felder = [];
    el.querySelectorAll("path").forEach(function (p) {
      var f = (p.getAttribute("fill") || "").toLowerCase();
      if (f.length !== 9 || f.slice(0, 3) !== "#fd" || f.slice(7) !== "00") return;
      var r = p.getBoundingClientRect();
      if (!r.width && !r.height) return;
      felder.push({ id: parseInt(f.slice(3, 7), 16), r: r });
    });
    return felder;
  }

  // A glyph's box in screen coordinates.
  //
  // Not `getBoundingClientRect()`, even though that would be the obvious
  // route: on a `<use>`, Firefox returns for it not the glyph's box but the
  // whole SVG's. Measured on an equation with 23 characters, Chrome gave
  // 25x23, 16x24, 34x34, and Firefox gave 476x43 for *every* character. Since
  // the ghost gets its size from this box, every letter there was stretched
  // to the width of the formula. That is exactly what was reported as "all
  // the letters smeared sideways".
  //
  // `getBBox()`, by contrast, agrees between both engines (16x14, 10x15,
  // 21x21), and `getScreenCTM()` converts it into screen dimensions. All four
  // corners, because a matrix can also rotate and shear. In Chrome this comes
  // out to the same pixel value as before.
  function glyphKasten(u) {
    var b, m;
    try { b = u.getBBox(); m = u.getScreenCTM(); } catch (e) { return null; }
    if (!m || !b || (!b.width && !b.height)) return null;
    var xs = [], ys = [];
    for (var i = 0; i < 4; i++) {
      var x = b.x + (i & 1 ? b.width : 0), y = b.y + (i & 2 ? b.height : 0);
      xs.push(m.a * x + m.c * y + m.e);
      ys.push(m.b * x + m.d * y + m.f);
    }
    var l = Math.min.apply(null, xs), r = Math.max.apply(null, xs);
    var o = Math.min.apply(null, ys), un = Math.max.apply(null, ys);
    return { left: l, top: o, right: r, bottom: un, width: r - l, height: un - o };
  }

  // Der Name eines `pin` am Baum abgelesen statt am Rechteck.
  //
  // Typst setzt den Kasten eines `pin` als eine Gruppe, in der zuerst der
  // Markierungspfad steht und danach die Glyphen seines Inhalts. Die
  // Zugehoerigkeit steht damit im Dokument selbst; die naechste Gruppe
  // aufwaerts, die einen Marker traegt, ist der Pin, und verschachtelte Pins
  // ordnen sich von selbst, weil die innere Gruppe zuerst kommt.
  //
  // Gemessen, warum das noetig ist: Der Marker ist der *Rahmen* des Kastens,
  // und der ist bei Mathematik kleiner als das, was gezeichnet wird. Bei
  // `#pin(<s>, $sum_(i=1)^n$)` ist er 21.9 Punkte hoch, die Summe mit ihren
  // Grenzen reicht ueber 49 -- von fuenf Zeichen lagen zwei darin. Die drei
  // uebrigen galten als ungepinnt, suchten sich ihren Partner ueber die Form
  // und flogen einzeln davon: Issue #18, "the limits can visibly separate
  // from the sigma". Auf Papier ist der Rahmen genauso klein, der Fehler war
  // also keiner des Browsers.
  function pinAusBaum(u, wurzel) {
    var n = u.parentNode;
    while (n && n !== wurzel && n.nodeType === 1) {
      var k = n.children;
      for (var i = 0; i < k.length; i++) {
        if (!k[i].tagName || k[i].tagName.toLowerCase() !== "path") continue;
        var f = (k[i].getAttribute("fill") || "").toLowerCase();
        if (f.length === 9 && f.slice(0, 3) === "#fd" && f.slice(7) === "00") {
          return parseInt(f.slice(3, 7), 16);
        }
      }
      n = n.parentNode;
    }
    return null;
  }

  function glyphs(el) {
    var out = [], felder = pinFelder(el);
    el.querySelectorAll("use").forEach(function (u) {
      var r = glyphKasten(u);
      if (!r || r.width <= 0 || r.height <= 0) return;
      var id = u.getAttribute("xlink:href") || u.getAttribute("href") || "";
      // Zuerst am Baum. Findet sich dort keine Gruppe mit Marker -- etwa
      // weil eine kuenftige Fassung von Typst anders schachtelt --, gilt
      // weiter die Geometrie: die Glyphe gehoert dem Feld, in dem ihre Mitte
      // liegt, und bei verschachtelten Feldern dem kleinsten davon.
      var pin = pinAusBaum(u, el);
      if (pin === null) {
        var mx = r.left + r.width / 2, my = r.top + r.height / 2;
        var klein = Infinity;
        for (var i = 0; i < felder.length; i++) {
          var q = felder[i].r;
          if (mx < q.left || mx > q.right || my < q.top || my > q.bottom) continue;
          var a = q.width * q.height;
          if (a < klein) { klein = a; pin = felder[i].id; }
        }
      }
      out.push({ id: id, sig: signatur(id), r: r, node: u, pin: pin });
    });
    return out;
  }

  // First in reading order by shape, then whatever is left goes to its
  // nearest counterpart, otherwise a glyph would be dropped merely because
  // it changed places.
  // `nurPins` laesst die Formsuche aus: dann reisen allein die benannten
  // Stuecke, und alles andere blendet an seinem Platz aus und am neuen ein.
  // Das ist der Weg fuer eine Formel ueber der Glyphengrenze unten -- sie
  // fliegt nicht Zeichen fuer Zeichen, aber was einen Namen traegt, reist.
  function pairs(a, b, nurPins) {
    var frei = b.slice(), zug = [];
    // Pins first: equal names find each other before the shape is
    // consulted. A pin without a counterpart then falls back to the shape
    // match.
    var fest = [];
    a.forEach(function (g) {
      if (g.pin === null || g.pin === undefined) return;
      // Innerhalb eines Namens zaehlt die Form zuerst und die Reihenfolge
      // danach. Ein `pin` um mehrere Zeichen -- `sum_(i=1)^n` -- hat auf
      // beiden Seiten dieselben Zeichen; ohne die Formsuche traefe das
      // Summenzeichen auf die erste freie Glyphe der Gruppe, und das ist
      // je nach Reihenfolge im Dokument die untere Grenze.
      var t = -1;
      for (var i = 0; i < frei.length; i++) {
        if (frei[i].pin !== g.pin) continue;
        if (frei[i].sig === g.sig) { t = i; break; }
        if (t < 0) t = i;
      }
      if (t >= 0) {
        fest.push([g, frei[t]]);
        frei.splice(t, 1);
      }
    });
    function gepinnt(g) {
      for (var i = 0; i < fest.length; i++) if (fest[i][0] === g) return fest[i][1];
      return null;
    }
    a.forEach(function (g) {
      var p = gepinnt(g);
      if (p) { zug.push([g, p]); return; }
      if (nurPins) { zug.push([g, null]); return; }
      var t = -1;
      for (var i = 0; i < frei.length; i++) if (frei[i].sig === g.sig) { t = i; break; }
      if (t < 0) { zug.push([g, null]); return; }
      zug.push([g, frei[t]]);
      frei.splice(t, 1);
    });
    // No fallback to the nearest free character. Whoever finds no matching
    // shape fades out at its own place, and the new one fades in at its own.
    // A colon that stretches into a letter is not a flight but a smear, and
    // which character happens to sit closest spatially says nothing about
    // whether the two have anything to do with each other.
    //
    // Anyone who wants to relate two characters whose shape differs gives
    // them the same name with `pin`. That is explicit and traceable;
    // proximity is not.

    // A pin is allowed to land on the target twice: then the character
    // visibly splits into two. That is exactly what the power rule needs;
    // the exponent appears up front as a factor and at the same time stays
    // up top. So the search also covers sources that have already been
    // assigned.
    for (var i = frei.length - 1; i >= 0; i--) {
      var z = frei[i];
      if (z.pin === null || z.pin === undefined) continue;
      for (var k = 0; k < fest.length; k++) {
        if (fest[k][0].pin === z.pin) {
          zug.push([fest[k][0], z]);
          frei.splice(i, 1);
          break;
        }
      }
    }
    // `rest` are target glyphs without a source, those have to fade in.
    return { zug: zug, rest: frei };
  }

  // Lift a glyph out as its own SVG. Both the clip and the clone matrix must
  // be expressed in the source SVG's user coordinate system; getCTM() maps to
  // the viewport instead and would apply the viewBox factor a second time.
  function inBenutzer(node, svg) {
    return svg.getScreenCTM().inverse().multiply(node.getScreenCTM());
  }

  // The stroke width, provided the node strokes at all. Glyph outlines only
  // have a fill and yield 0, which is how they can be told apart.
  function strichBreite(node) {
    var st = node.getAttribute("stroke");
    if (!st || st === "none") return 0;
    return parseFloat(node.getAttribute("stroke-width")
                      || getComputedStyle(node).strokeWidth) || 0;
  }

  function kastenInBenutzer(node, svg, m) {
    var b = node.getBBox(), p = svg.createSVGPoint(), xs = [], ys = [];
    // `getBBox` measures the geometry without the stroke. A horizontal
    // radical bar is thus zero tall, and its ghost double would stay
    // invisible.
    var sw = strichBreite(node);
    if (sw > 0) {
      b = { x: b.x - sw / 2, y: b.y - sw / 2,
            width: b.width + sw, height: b.height + sw };
    }
    [[b.x, b.y], [b.x + b.width, b.y],
     [b.x, b.y + b.height], [b.x + b.width, b.y + b.height]].forEach(function (c) {
      p.x = c[0]; p.y = c[1];
      var q = p.matrixTransform(m);
      xs.push(q.x); ys.push(q.y);
    });
    var x0 = Math.min.apply(null, xs), x1 = Math.max.apply(null, xs);
    var y0 = Math.min.apply(null, ys), y1 = Math.max.apply(null, ys);
    return { x: x0, y: y0, w: x1 - x0, h: y1 - y0 };
  }

  // What is drawn and not set: radical arcs, fraction bars, equals bars,
  // frames. `glyphs()` only collects `<use>`, so not these parts, and
  // because `[data-hold]` hides the whole element, they used to vanish
  // during the flight and appear abruptly only at the end.
  function striche(el) {
    var out = [];
    el.querySelectorAll("path").forEach(function (n) {
      var sw = strichBreite(n);
      if (sw <= 0) return;              // glyph outline, not a drawn stroke
      // Measured the way the glyphs are, not with `getBoundingClientRect`.
      // Firefox counts the stroke into that box, and more generously than by
      // half its width: on the same fraction bar it reports 18.9 by 5.2 where
      // the geometry is 13.7 by 0, and Chrome reports 13.7 by 0 as well.
      // Because half a stroke width is added on each side right afterwards,
      // the ghost came out twice as tall, and `preserveAspectRatio="none"`
      // stretched the line onto it. Reported from the forum as fraction bars
      // that briefly thicken during a flight, though not in Chrome.
      var r = glyphKasten(n);
      if (!r || (r.width <= 0 && r.height <= 0)) return;
      // Widen on screen too by half the stroke width, otherwise the ghost
      // double's box would be zero in one direction.
      var c = n.getScreenCTM();
      var px = sw * (c ? Math.hypot(c.a, c.c) : 1) / 2;
      var py = sw * (c ? Math.hypot(c.b, c.d) : 1) / 2;
      out.push({ node: n, r: { left: r.left - px, top: r.top - py,
                               width: r.width + 2 * px, height: r.height + 2 * py } });
    });
    return out;
  }

  // Eine Kopie bekommt eigene Bezeichner.
  //
  // Ein Sprite traegt einen Beschnitt: `<g clip-path="url(#c…-ts40)">`, und die
  // Form dazu steht in seinem eigenen `<defs>`. Eine Kopie bringt beides
  // wortgleich mit -- und `url(#…)` loest auf das *erste* Vorkommen im
  // Dokument auf, also auf das Original. Dessen Beschnitt steht im
  // Koordinatensystem des Originals, und im Geist schnitt er alles weg.
  //
  // Gemessen am Bildflug des Greyscale-Decks: der Geist stand an der richtigen
  // Stelle, in der richtigen Groesse, mit Deckkraft 1 und einem `<image>` mit
  // gueltigem Kasten -- und malte nichts. Ein Bildvergleich mit und ohne
  // Flugebene war zeichengleich. Nahm man den Beschnitt heraus, erschien das
  // Bild. Betroffen ist jeder `match: "block"`, denn nur dort wird das ganze
  // Sprite geklont; die Glyphenkopien bauen sich ein eigenes SVG.
  var geistNr = 0;
  function eigeneIds(wurzel) {
    var karte = {};
    wurzel.querySelectorAll("[id]").forEach(function (e) {
      var alt = e.id;
      var neu = alt + "-tsg" + (++geistNr);
      karte[alt] = neu;
      e.id = neu;
    });
    var namen = Object.keys(karte);
    if (!namen.length) return;
    var felder = ["clip-path", "mask", "filter", "fill", "stroke",
                  "marker-start", "marker-mid", "marker-end"];
    wurzel.querySelectorAll("*").forEach(function (e) {
      felder.forEach(function (f) {
        var v = e.getAttribute(f);
        if (!v || v.indexOf("url(#") < 0) return;
        namen.forEach(function (alt) {
          v = v.split("url(#" + alt + ")").join("url(#" + karte[alt] + ")");
        });
        e.setAttribute(f, v);
      });
      // `use` zeigt ohne `url()` auf seine Vorlage.
      ["href", "xlink:href"].forEach(function (f) {
        var v = e.getAttribute(f);
        if (!v || v.charAt(0) !== "#") return;
        var ziel = karte[v.slice(1)];
        if (ziel) e.setAttribute(f, "#" + ziel);
      });
    });
  }

  function glyphGeist(g, stage, box) {
    var k = box || g.r;
    var w = g.node.ownerSVGElement;
    var m = inBenutzer(g.node, w);
    var vb = kastenInBenutzer(g.node, w, m);
    var d = document.createElement("div");
    d.className = "ts-ghost";
    var s = document.createElementNS(NS, "svg");
    s.setAttribute("preserveAspectRatio", "none");
    s.setAttribute("viewBox", vb.x + " " + vb.y + " " + vb.w + " " + vb.h);
    var box = document.createElementNS(NS, "g");
    box.setAttribute("transform",
      "matrix(" + m.a + "," + m.b + "," + m.c + "," + m.d + "," + m.e + "," + m.f + ")");
    var klon = g.node.cloneNode(true);
    klon.removeAttribute("transform");
    box.appendChild(klon);
    s.appendChild(box);
    d.appendChild(s);
    d.style.left = (k.left - stage.left) + "px";
    d.style.top = (k.top - stage.top) + "px";
    d.style.width = k.width + "px";
    d.style.height = k.height + "px";
    return d;
  }

  var CHROME = [].slice.call(document.querySelectorAll("#ts-chrome > .ts-chrome"));

  // ── Die Fortschrittsleiste ───────────────────────────────────────────────
  //
  // Sie liegt nicht mehr im Chrome-Bild der Folie, sondern ist ein Element für
  // das ganze Deck. Der Grund steht im CSS: zwei fertige Bilder können nur
  // überblenden, ein Element kann wachsen -- und wachsen ist, was eine
  // Fortschrittsleiste sagen soll.
  //
  // Der Anteil steht am Chrome der Folie (`data-anteil`) -- auch auf Titel-
  // und Abschnittsfolien, wo er den Stand *bis dorthin* trägt. Ohne fehlt
  // beim Zurückgehen der Weg: die Leiste zeigte dann noch den Stand der Folie,
  // die man gerade verlassen hat.
  var FORTSCHRITT = document.getElementById("ts-fortschritt");
  var FORTSCHRITT_STAND = 0;
  function fortschrittStellen(i, sofort) {
    if (!FORTSCHRITT) return;
    var c = CHROME[i];
    if (!c) return;
    // Eine Folie ohne Chrome ist eine Titel- oder Abschnittsfolie oder eine
    // mit `bleed()`. Dort zeichnet das Theme nichts an den Rand, und die
    // Leiste hat dort ebenso wenig zu suchen -- gemeldet aus einem echten
    // Deck: sie stand plötzlich unter einer Abschnittsfolie, wo nie eine war.
    // Sie geht also mit dem Chrome mit; ihr *Stand* wird trotzdem nachgeführt,
    // damit sie beim Wiederauftauchen richtig steht.
    var traegt = c.children.length > 0;
    FORTSCHRITT.style.opacity = traegt ? "1" : "0";
    var a = c.dataset.anteil;
    if (a == null || a === "") return;
    var anteil = Math.max(0, Math.min(1, parseFloat(a)));
    if (anteil === FORTSCHRITT_STAND) return;
    FORTSCHRITT_STAND = anteil;
    // Unsichtbar wird nicht gefahren: was niemand sieht, braucht keine Zeit,
    // und die Fahrt gehörte sonst der Folie danach.
    if (sofort || !traegt) {
      // Ein Sprung ist keine Fahrt. Wer über die Übersicht oder die Adresse
      // springt, soll den Stand sehen und nicht eine Leiste, die hinterherläuft.
      var alt = FORTSCHRITT.style.transition;
      FORTSCHRITT.style.transition = "none";
      FORTSCHRITT.style.transform = "scaleX(" + anteil + ")";
      // Erzwungenes Neuberechnen, sonst fasst der Browser beide Schreibvorgänge
      // zusammen und die Fahrt findet doch statt.
      void FORTSCHRITT.offsetWidth;
      FORTSCHRITT.style.transition = alt;
    } else {
      FORTSCHRITT.style.transform = "scaleX(" + anteil + ")";
    }
  }

  var flyTimers = [];
  // Elemente, die im Ruhezustand ueber dem Ziel eines Fluges stehen. Der Geist
  // liegt auf `#ts-fly`, sie liegen in der Folie -- zwei getrennte
  // Stapelkontexte, zwischen die kein z-index passt. Fuer die Dauer des Fluges
  // ziehen sie deshalb mit auf die Flugebene, hinter die Geister, und danach
  // an ihren Platz zurueck. `.ts-ov` und `#ts-fly` sind beide `inset:0` auf der
  // Buehne, die Koordinaten stimmen also weiter, und eine Web-Animation
  // ueberlebt das Umhaengen. Faehrt eine Kamera oder ist die Folie eine
  // Leinwand, stimmen sie nicht: dann bekommen sie ihre Ebene mit
  // (`hochHuelle`).
  var HOCH = [];          // was gerade oben haengt, mit dem Weg zurueck
  var HOCH_LAUF = 0;      // welcher Flug es hochgezogen hat
  var NACHZUEGLER = [];   // was der letzte Flug zum Hochziehen vorgemerkt hat
  var NACHZUEGLER_DAUER = 0;

  function nachzueglerZurueck() {
    for (var i = HOCH.length - 1; i >= 0; i--) {
      var h = HOCH[i];
      if (h.next && h.next.parentNode === h.parent) h.parent.insertBefore(h.el, h.next);
      else h.parent.appendChild(h.el);
      if (h.huelle) h.huelle.remove();
    }
    HOCH = [];
  }

  // Dieselbe Ebene noch einmal, auf der Flugebene: Mass der Leinwand,
  // Ausschnitt der Kamera und eine Fahrt, die gerade laeuft. Ohne sie sprang
  // ein Nachbar im Zoom fuer die Dauer des Flugs auf ein Drittel seiner Groesse.
  function hochHuelle(ov) {
    var st = ov.style;
    if (!st.transform && !st.width && !ov.tsKam) return FLY;
    var h = document.createElement("div");
    h.style.cssText = "position:absolute;left:0;top:0;pointer-events:none;"
      + "transform-origin:0 0";
    h.style.width = st.width || "100%";
    h.style.height = st.height || "100%";
    h.style.transform = st.transform;
    if (ov.tsKam) {
      try {
        var a = h.animate(ov.tsKam.effect.getKeyframes(), ov.tsKam.effect.getTiming());
        a.currentTime = ov.tsKam.currentTime;
      } catch (e) {}
    }
    return FLY.appendChild(h);
  }

  // Erst *nach* den Sprites von `goto` gerufen: die Schleife dort sucht ihre
  // Elemente unter `SLIDES[i]`, und was schon oben haengt, faende sie nicht
  // mehr -- der Nachzuegler bliebe den ganzen Flug lang auf seinem alten Stand.
  function nachzueglerHoch() {
    if (!NACHZUEGLER.length) return;
    // Ort und Mass bleiben von selbst richtig: `setzen()` schreibt beides in
    // Prozent, und `#ts-fly` und `.ts-ov` sind dieselbe Flaeche. Ein Fenster,
    // das sich mitten im Flug aendert, traegt den Hochgezogenen also mit --
    // `stelle()` muss ihn dafuer nicht suchen. Einzig die Rundung stuende
    // still, denn die rechnet in Punkten; sie gibt es nur an `video()`, und
    // ein Video als Nachbar eines `morph` ist bis jetzt nirgends geprueft.
    //
    // Die Bewegungen der Geister -- vor dem Anhaengen gelesen, damit die
    // Nachzuegler nicht mit ihren eigenen darin stehen.
    var fluege = FLY.getAnimations ? FLY.getAnimations({ subtree: true }) : [];
    var ebene = null, huelle = null;
    NACHZUEGLER.forEach(function (el) {
      if (!el.parentNode) return;
      if (el.parentNode !== ebene) huelle = hochHuelle(ebene = el.parentNode);
      HOCH.push({ el: el, parent: ebene, next: el.nextSibling,
                  huelle: huelle === FLY ? null : huelle });
      huelle.appendChild(el);
    });
    NACHZUEGLER = [];

    // Zurueck, sobald der Flug wirklich zu Ende ist, und nicht erst, wenn ein
    // Zeitgeber es fuer wahrscheinlich haelt: `finished` faellt als Microtask
    // an, noch in dem Bild, in dem die letzte Bewegung steht. Ein Zeitgeber
    // mit derselben Frist kann danach kommen -- gemessen im Decklauf, der
    // nach jedem Schritt wartet, bis nichts mehr laeuft, und dann eine Folie
    // vorfand, unter der ein Sprite fehlte (`sichtbar` 3/0·1/0 statt 3/0·2/0).
    // Der Zeitgeber bleibt als Rueckfall stehen: wo gar nichts animiert wurde,
    // faellt auch kein `finished` an.
    var lauf = ++HOCH_LAUF;
    if (fluege.length) {
      Promise.all(fluege.map(function (a) {
        return a.finished.catch(function () {});
      })).then(function () {
        if (lauf === HOCH_LAUF) nachzueglerZurueck();
      });
    }
    flyTimers.push(setTimeout(function () {
      if (lauf === HOCH_LAUF) nachzueglerZurueck();
    }, NACHZUEGLER_DAUER));
  }
  // How many ghosts a talk has produced since it was loaded. Counted where
  // they are made, not read off `#ts-fly` afterwards: the layer is emptied
  // again by a timer, so whoever counts it later counts whatever the machine
  // happened to have cleaned up by then. A running total cannot be asked at
  // the wrong moment.
  var FLUG = 0;
  // Die Flüge, die gerade in der Luft sind. Gebraucht zum Umkehren: Wer
  // zurückblättert, während ein `morph` noch fliegt, meint den Weg zurück,
  // und dafür muss die Laufzeit den laufenden Flug noch in der Hand haben --
  // seine Geister, seine Animationen und die beiden Elemente, zwischen denen
  // er steht.
  // Wer ein Element verbirgt, zaehlt mit, und wer es freigibt, zaehlt zurueck.
  //
  // Ein Element kann zugleich an zwei Fluegen haengen: an dem, der gerade
  // ausklingt, und an dem, der schon begonnen hat. Solange jeder von ihnen
  // sein eigenes `delete` machte, gewann der frueher fertige -- gemessen auf
  // dem Rundgang (Folie 15 auf 16, schnell vor und zurueck): Das Aufraeumen
  // der Umkehr nahm dem neuen Flug seinen Vorhang weg, und die Formel stand
  // sichtbar unter ihren eigenen Geistern. Mit dem Zaehler faellt der Vorhang
  // erst, wenn der letzte ihn losgelassen hat.
  function halten(el) {
    if (!el) return;
    el.tsHalt = (el.tsHalt || 0) + 1;
    el.dataset.hold = "1";
  }
  function freigeben(el) {
    if (!el) return;
    el.tsHalt = Math.max(0, (el.tsHalt || 0) - 1);
    if (!el.tsHalt) delete el.dataset.hold;
  }

  var LAUFENDE_FLUEGE = [];
  var UMKEHR_REST = 0;    // was der eben umgekehrte Flug noch vor sich hat, ms
  var FLUG_NR = 0;
  // Und was der letzte Flug je `morph` entschieden hat. Nur fuer `pruef`:
  // die Wahl zwischen Block und Zeichen fuer Zeichen faellt mitten im Flug
  // und ist hinterher an nichts mehr abzulesen.
  var LETZTER_FLUG = [];

  // Einen laufenden Folienwechsel beenden.
  //
  // `hart` (die Vorgabe) nimmt ihm den Lauf und setzt beide Folien auf ihre
  // Ruhelage: so muss ein Sprung anfangen, der ohne Bewegung irgendwohin
  // setzt. Sanft (`false`) räumt nur ab, was ohnehin fertig ist, und lässt
  // einen Wechsel, der noch läuft, in Ruhe -- der Flug, der gleich beginnt,
  // und der Wechsel, der ihm folgt, entscheiden dann darüber: umkehren oder
  // dort ansetzen, wo das Bild steht. Vorher brach der Flug jeden laufenden
  // Wechsel ab, und genau daran sprang das Bild beim Zurückblättern.
  function finishTransitionNow(hart) {
    SLIDES.forEach(function (f) {
      // Beide Seiten fragen, nicht nur die, die GEHT: genau die, die
      // hereinkommt, sprang, solange hier nur der Abgang zählte.
      var laeuft = f.getAnimations().some(function (a) {
        return a.playState === "running";
      });
      if (hart === false && laeuft) return;
      f.mo_wechsel = null;
      f.getAnimations().forEach(function (a) { try { a.cancel(); } catch (e) {} });
      delete f.dataset.off;
      resetStyle(f);
    });
    if (hart !== false) { LAUFENDER_WECHSEL = null; B.style.perspective = ""; }
  }

  // Die zwei Wege in einen Flug. Beide sammeln nur ein, was fliegen soll, und
  // reichen es an `fly` weiter -- was dort geschieht, ist in beiden Faellen
  // dasselbe.

  // Von Folie zu Folie: Quelle ist, was gerade steht, Ziel jedes `morph` der
  // Zielfolie, das auf dem Schritt steht, auf dem man dort ankommt -- vorwärts
  // der erste, rückwärts der letzte. Ein Ziel ohne Partner fällt in `fly` von
  // selbst heraus.
  //
  // Nur was dort steht, und nicht jedes. Eine benannte Kette über den
  // Folienrand -- `stagger(morph: "k")` auf zwei Folien -- trägt auf der
  // Zielfolie Stücke, die erst später kommen, und jedes davon bekam einen
  // eigenen Flug: nachgestellt an `[$u$][$u v$]` gefolgt von
  // `[$u v$][$u v w$]`, wo beim Folienwechsel neben der ersten Zeile auch
  // „u v w" als Geist an ihren Platz flog, dort 260 ms nach dem Tastendruck
  // noch mit Deckkraft 1 stand und mit dem Flug wieder verschwand -- das
  // zweite Stück, einen Tastendruck zu früh verraten. Rückwärts in ein
  // `alternatives(morph: "k")` flog der Geist ebenso in die erste Fassung, die
  // dort nicht mehr steht. Dasselbe `zustand`, das `flugSchritt` fragt.
  function flugFolie(vonFolie, nachFolie, fallback, nachSchritt) {
    var quellen = {};
    SLIDES[vonFolie].querySelectorAll(".ts-morph").forEach(function (e) {
      if (e.dataset.on === "1") quellen[e.dataset.name] = e;
    });
    var ziele = [].filter.call(SLIDES[nachFolie].querySelectorAll(".ts-morph"),
      function (e) { return zustand(e, nachSchritt) > 0; });
    return fly(quellen, ziele, SLIDES[nachFolie], fallback);
  }

  // Innerhalb einer Folie, von Schritt zu Schritt. Hier steht die Zielfolie
  // schon da, `dataset.on` sagt also nur, was *jetzt* sichtbar ist -- gefragt
  // ist, was auf dem naechsten Schritt sichtbar sein wird. Dafuer gibt es
  // `zustand`, dieselbe Auskunft, die `stelle` selbst benutzt.
  //
  // Ohne das hier morphte ein Deck nur ueber Folienraender hinweg. Zwei
  // Fassungen derselben Formel auf zwei Schritten einer Folie -- der
  // haeufigste Fall ueberhaupt, und genau das, wofuer `alternatives` da ist --
  // wechselten hart. Nachgemessen: null Geister auf `#ts-fly` beim
  // Schrittwechsel, sechs beim Folienwechsel.
  function flugSchritt(folie, vonSchritt, nachSchritt, fallback) {
    var f = SLIDES[folie];
    var quellen = {}, ziele = [], bleiber = [];
    f.querySelectorAll(".ts-morph").forEach(function (e) {
      if (zustand(e, vonSchritt) > 0) {
        quellen[e.dataset.name] = e;
        // Eine Quelle, die auf dem *erreichten* Schritt ebenfalls steht, geht
        // nirgendwohin -- sie bleibt liegen, und aus ihr wächst das neue
        // Stück heraus. Das ist die Form, die `stagger(morph: true)` baut:
        // jede Zeile bleibt, die nächste fliegt aus ihr hervor. Wer sie
        // trotzdem für die Dauer des Fluges versteckt, lässt sie vor den Augen
        // des Saales verschwinden und plötzlich wieder erscheinen.
        if (zustand(e, nachSchritt) > 0) bleiber.push(e);
      }
    });
    // Ziel ist, was *neu* dazukommt, und nicht alles, was nachher dasteht.
    // Sonst bekommt in einer Kette, in der jede Zeile stehen bleibt, auch die
    // erste Zeile einen Flug zugeteilt -- gemeldet aus einem echten Deck: beim
    // zweiten Schritt morphte die zweite Zeile zugleich nach oben in die erste
    // und nach unten in die dritte. Beim Folienwechsel fällt der Unterschied
    // nicht auf, weil dort nichts von der Quellfolie stehen bleibt.
    //
    // Rückwärts kommt in einer Kette, in der alles stehen bleibt, nichts Neues
    // dazu -- ein Ziel fuer den Rueckweg ergibt sich hier also nicht. Es wird
    // weiter unten eigens bestimmt: die Zeile, aus der das verschwindende
    // Stueck hervorgegangen ist. `alternatives` braucht das nicht, dort kommt
    // die vorige Fassung ohnehin wieder neu dazu.
    f.querySelectorAll(".ts-morph").forEach(function (e) {
      if (zustand(e, nachSchritt) > 0 && !(zustand(e, vonSchritt) > 0)) {
        ziele.push(e);
      }
    });
    // Rueckwaerts verschwindet ein Stueck, das gerade erst hereingeflogen
    // kam, und ein neuer Flug entsteht dafuer nicht: In einer Kette bleibt
    // jede Zeile stehen, also hat der Rueckweg kein neues Ziel. Ohne das hier
    // blendete die Zeile aus, waehrend ihre eigenen Geister noch flogen --
    // gemessen auf dem Rundgang (Folie 19, schnell vor und zurueck): die
    // Zeile stand bei 0,30 Deckkraft da, 53 Geister derselben Zeile in der
    // Luft. Jetzt faehrt der Flug zurueck, aus dem sie hervorgegangen ist,
    // und sie bleibt verborgen, bis er gelandet ist.
    var zurueck = [];
    LAUFENDE_FLUEGE.slice().forEach(function (lauf) {
      if (lauf.fertig || !f.contains(lauf.dst)) return;
      if (!(zustand(lauf.dst, vonSchritt) > 0)) return;
      if (zustand(lauf.dst, nachSchritt) > 0) return;
      if (!(zustand(lauf.src, nachSchritt) > 0)) return;
      var weg = lauf.dst;
      if (flugUmkehren(lauf)) zurueck.push(weg);
    });
    // Und wenn kein Flug mehr laeuft, der zurueckfahren koennte: Rueckwaerts
    // fliegt das Stueck einer Kette in die Zeile zurueck, aus der es
    // hervorgegangen ist, statt nach unten auszublenden. Vorwaerts waechst
    // Zeile 3 aus Zeile 2 heraus; rueckwaerts muss sie wieder in Zeile 2
    // hinein, sonst ist der Rueckweg nicht der Hinweg rueckwaerts, sondern
    // etwas anderes -- gemeldet am Rundgang (Folie 19): "die Gleichungen
    // werden nach unten ausgeblendet, statt zurueckzufliegen".
    //
    // Die Quelle ist das Stueck, das geht (`quellen` haelt je Name das letzte
    // auf dem verlassenen Schritt), das Ziel die letzte Zeile desselben
    // Namens, die stehen bleibt. Sie bleibt dabei sichtbar -- sie steht ja da
    // --, und `fly` haelt ein Ziel, das ein `bleiber` ist, deshalb nicht
    // verborgen; der Geist landet deckungsgleich auf ihr.
    if (nachSchritt < vonSchritt) {
      var neu = {};
      ziele.forEach(function (z) { neu[z.dataset.name] = true; });
      Object.keys(quellen).forEach(function (name) {
        var weg = quellen[name];
        if (neu[name]) return;                        // kommt ohnehin eins
        if (zustand(weg, nachSchritt) > 0) return;    // bleibt stehen
        if (zurueck.indexOf(weg) >= 0) return;        // faehrt schon zurueck
        var heim = null;
        bleiber.forEach(function (b) {
          if (b.dataset.name === name && b !== weg) heim = b;
        });
        if (heim) ziele.push(heim);
      });
    }
    return fly(quellen, ziele, f, fallback, bleiber, nachSchritt,
               fahrtVoraus(folie, nachSchritt));
  }

  // Einen laufenden Flug umkehren, statt ihn abzubrechen.
  //
  // Zweimal gebraucht, und das ist der Grund, warum es hier steht und nicht
  // mitten im Zweig: Wer mitten im Flug zurueckblaettert, meint den Weg
  // zurueck. Ueber Folienraender hinweg entsteht dabei ein neuer Flug mit
  // vertauschten Enden (`fly` unten); in einer Kette auf einer Folie entsteht
  // gar keiner -- was hereinkam, geht einfach wieder --, und dann ist dieser
  // Flug hier das Einzige, was den Weg zurueck noch spielen kann
  // (`flugSchritt`).
  //
  // `playbackRate` auf -1: was an Zeit schon verstrichen ist, ist zugleich
  // die Zeit, die der Rueckweg noch braucht.
  function flugUmkehren(lauf) {
    if (lauf.fertig) return false;
    // Ein umgekehrter Flug bleibt ein LAUFENDER Flug, nur mit vertauschten
    // Enden. So kann ihn der naechste Tastendruck wieder umkehren oder
    // uebernehmen. Frueher galt er ab hier als fertig und fiel aus der Liste;
    // blaetterte jemand vor, zurueck und wieder vor, fand das letzte Vor ihn
    // nicht mehr, startete einen neuen Flug vom Ruheplatz aus, und der
    // umgekehrte flog daneben zu Ende -- gemessen an `alternatives` beim
    // schnellen Blaettern meist 36 Geister zugleich statt der 21 eines Flugs.
    clearTimeout(lauf.ende);
    var rest = 0;
    lauf.anims.forEach(function (a) {
      try {
        a.playbackRate = -(a.playbackRate || 1);
        var t = +a.currentTime || 0;
        var bis = a.effect.getComputedTiming().endTime;
        // Was in der neuen Richtung noch vor ihm liegt.
        rest = Math.max(rest, a.playbackRate < 0 ? t : bis - t);
      } catch (e) {}
    });
    // In dieser Runde ist er erledigt: Abbruch und Uebernahme in `fly`
    // lassen ihn aus. Ohne das Zeichen brach dieselbe Runde, die ihn gerade
    // umgekehrt hatte, ihn gleich darauf wieder ab.
    lauf.geradeUmgekehrt = true;
    var q = lauf.src; lauf.src = lauf.dst; lauf.dst = q;
    var qb = lauf.srcBleibt; lauf.srcBleibt = lauf.dstBleibt; lauf.dstBleibt = qb;
    // Verborgen wird das neue Ziel -- ausser es bleibt ohnehin stehen: Beim
    // Rueckflug einer Kette ist das die Zeile darueber, und die steht die
    // ganze Zeit da. Frueher wurde sie hier trotzdem verborgen und stand
    // waehrend des Rueckwegs nicht da.
    if (!lauf.dstBleibt && lauf.gehalten.indexOf(lauf.dst) < 0) {
      halten(lauf.dst);
      lauf.gehalten.push(lauf.dst);
    }
    // Das Ende: wenn der Weg in der neuen Richtung durch ist. Geister und
    // Vorhang gehen dann im selben Augenblick (`flugAbschliessen`).
    lauf.ende = setTimeout(function () { flugAbschliessen(lauf); },
                           Math.max(60, rest) + 40);
    UMKEHR_REST = Math.max(UMKEHR_REST, 60, rest);
    return true;
  }

  // Ein Flug ist gelandet: Vorhang auf, Geister fort, Animationen beendet --
  // in einem Zug, damit nichts fuer ein Bild doppelt oder gar nicht dasteht.
  // Die Animationen NACH dem Entfernen: Mit `fill: "forwards"` standen sie
  // sonst in `document.getAnimations()`, das `pruef.ruhig()` und
  // `finishTransitionNow` bei jedem Aufruf durchgehen; davor gerufen,
  // spraenge ein Geist fuer ein Bild an seine Ruhelage zurueck.
  function flugAbschliessen(lauf) {
    if (lauf.abgeschlossen) return;
    lauf.abgeschlossen = true;
    lauf.fertig = true;
    clearTimeout(lauf.ende);
    LAUFENDE_FLUEGE = LAUFENDE_FLUEGE.filter(function (l) { return l !== lauf; });
    lauf.gehalten.forEach(freigeben);
    lauf.gehalten = [];
    lauf.geister.forEach(function (g) { g.remove(); });
    lauf.anims.forEach(function (a) { try { a.cancel(); } catch (e) {} });
  }

  // `bleiber` sind Quellen, die auch nach dem Flug noch stehen. Beim
  // Folienwechsel gibt es die nicht -- die Quellfolie geht ja fort --, deshalb
  // ist die Liste dort leer.
  // `nach` ist der Schritt, auf den es innerhalb einer Folie geht (nur von
  // `flugSchritt`): Der Abbruch unten muss wissen, ob ein Element dorthin
  // gehoert oder geht, und gesetzt wird dieser Zustand erst NACH dem Flug.
  // `fahrt` ist, was die Kamera auf demselben Schritt vorhat (`fahrtVoraus`).
  function fly(quellen, ziele, umfeld, fallback, bleiber, nach, fahrt) {
    bleiber = bleiber || [];
    // Magic move is travel and nothing but travel: the point of it is that
    // the eye follows a shape from where it stood to where it now stands.
    // Asked for less motion there is nothing left of it worth keeping, so
    // the slide change falls back to the ordinary transition. `false` says
    // "no morph happened", the same answer a slide pair without a matching
    // name gives, and it is the same route a jump already takes.
    NACHZUEGLER = [];
    NACHZUEGLER_DAUER = 0;
    LETZTER_FLUG = [];
    if (wenigerBewegung()) return false;
    flyTimers.forEach(function (t) { clearTimeout(t); });
    flyTimers = [];
    finishTransitionNow(false);

    // ── Einen laufenden Flug umkehren, statt ihn abzubrechen ────────────────
    //
    // Wer mitten im Flug zurückblättert, meint den Weg zurück und nicht einen
    // zweiten Flug von vorn. Bisher wurden die Geister weggeräumt, die
    // Elemente wieder sichtbar gesetzt und ein neuer Flug begonnen -- das Bild
    // sprang dabei an die Ruhelage und lief von dort. Ist der neue Flug die
    // Umkehrung des laufenden (dieselben zwei Elemente, Quelle und Ziel
    // vertauscht), läuft jetzt derselbe Flug rückwärts weiter: `playbackRate`
    // auf -1, und was an Zeit schon verstrichen ist, ist zugleich die Zeit,
    // die der Rückweg noch braucht.
    var umgekehrt = {};
    if (LAUFENDE_FLUEGE.length) {
      ziele.forEach(function (dst) {
        var src = quellen[dst.dataset.name];
        if (!src) return;
        LAUFENDE_FLUEGE.forEach(function (lauf) {
          if (lauf.fertig) return;
          // Schon umgekehrt, eben erst in `flugSchritt`: Dann zeigen seine
          // (getauschten) Enden bereits in die Richtung dieses Paars, und er
          // IST der Flug, den dieser Schritt braucht. Ohne diese Zeile
          // entstand daneben ein zweiter -- gemessen an `alternatives`, vor
          // und gleich wieder zurueck: 37 Geister zweier Fluege statt 21.
          if (lauf.geradeUmgekehrt && lauf.src === src && lauf.dst === dst) {
            umgekehrt[dst.dataset.name] = true;
            return;
          }
          if (lauf.src !== dst || lauf.dst !== src) return;
          if (flugUmkehren(lauf)) umgekehrt[dst.dataset.name] = true;
          // BEIDE bleiben verborgen, solange der Geist fliegt -- er ist das
          // Bild, und daneben darf dasselbe nicht ein zweites Mal stehen.
          // Hier stand einmal `delete lauf.dst.dataset.hold`, in der Meinung,
          // die Rollen taeuschten mit der Richtung; gemessen auf dem Rundgang
          // (Folie 15 auf 16, schnell vor und zurueck) stand das Ziel damit
          // 370 ms lang sichtbar da, waehrend 28 Geister derselben Formel
          // zurueckflogen: die Formel war doppelt zu sehen.
        });
      });
    }
    // ── Uebernehmen statt einfrieren ──────────────────────────────────────
    //
    // Wer sehr schnell blaettert, startet einen Flug, waehrend der vorige
    // noch in der Luft ist. Bisher wurde der vorige dann abgebrochen: seine
    // Geister froren mitten auf der Bahn ein und blendeten dort aus, und der
    // neue Flug begann am Ruheplatz der Elemente. Bei Tasten im Abstand von
    // 40 bis 80 ms standen so zwei, drei Fassungen einer Formel uebereinander
    // -- gefilmt auf dem Rundgang (Folie 19): `(a+b)^2`, `(a+b)(a+b)` und
    // `a·a+a·b+…` zugleich, und links Bruchstuecke eingefrorener Zeilen.
    //
    // Fliegt das Ziel eines laufenden Flugs jetzt selbst weiter, beginnt der
    // neue Flug dort, wo dessen ankommende Kopien gerade SIND: Die Lage jeder
    // Kopie wird hier gelesen, je Glyphe (am Geist steht, welche Glyphe er
    // traegt: `tsQuelle`), und `fly` setzt die neuen Geister darauf an. Eine
    // durchgehende Bewegung statt eines Neustarts.
    //
    // Dann zwei Faelle. Geht das Ziel dabei fort (`alternatives`: die mittlere
    // Fassung wird zur naechsten), ist der alte Flug erledigt, und seine
    // Geister gehen sofort -- die neuen stehen genau auf ihnen. Bleibt das
    // Ziel stehen (eine Kette: aus der Zeile waechst die naechste), fliegt
    // der alte zu Ende und landet; die neuen Kopien loesen sich von seinen
    // ankommenden, statt vom Ruheplatz einer Zeile, die noch gar nicht da ist.
    var quellListe = Object.keys(quellen).map(function (n) { return quellen[n]; });
    var uebernahme = new Map();
    LAUFENDE_FLUEGE.forEach(function (lauf) {
      // Je Flug neu bestimmt: Ein Lauf, der beim letzten Mal weiterflog, kann
      // diesmal genau der sein, der abbricht.
      lauf.weiter = false;
      lauf.uebernommen = false;
      if (lauf.fertig || lauf.geradeUmgekehrt) return;
      if (quellListe.indexOf(lauf.dst) < 0) return;
      var weiter = bleiber.indexOf(lauf.dst) >= 0;
      lauf.geister.forEach(function (g) {
        if (g.tsQuelle) {
          uebernahme.set(g.tsQuelle, { r: g.getBoundingClientRect(), weiter: weiter });
        }
      });
      if (weiter) lauf.weiter = true;
      else lauf.uebernommen = true;
    });

    // Alles andere, was nicht umgekehrt weiterlaeuft und nicht weiterfliegt,
    // geht. Nicht schlagartig, und nicht eingefroren: Es blendet aus, waehrend
    // es weiterfliegt.
    LAUFENDE_FLUEGE.forEach(function (lauf) {
      if (lauf.geradeUmgekehrt) { lauf.geradeUmgekehrt = false; return; }
      if (lauf.fertig || lauf.weiter) return;
      lauf.fertig = true;
      clearTimeout(lauf.ende);
      // Frei wird sofort, was auf den neuen Schritt gehoert. Was GEHT, bleibt
      // verborgen, bis die Geister ausgeblendet sind: Sie sind noch das Bild,
      // und darunter laeuft ohnehin das eigene Ausblenden des Elements.
      // Frueher gab der Abbruch alles auf einmal frei -- gemessen auf dem
      // Rundgang (Folie 19, zweimal schnell zurueck): die Zeile, die gerade in
      // ihre Vorgaengerin zurueckflog, stand bei 14 % Deckkraft sichtbar neben
      // ihren eigenen ausblendenden Geistern.
      var spaeter = [];
      var geht = function (el) {
        return nach != null && umfeld.contains(el) && !(zustand(el, nach) > 0);
      };
      lauf.gehalten.forEach(function (el) {
        if (geht(el)) spaeter.push(el); else freigeben(el);
      });
      // Und die Enden, die dieser Flug gar nicht verborgen hatte, weil sie
      // stehen blieben -- das Ziel eines Rueckflugs in einer Kette --, die aber
      // jetzt ebenfalls gehen: Die Geister, die gerade auf sie zuliefen, sind
      // dasselbe Bild. Blaettert jemand bis auf den leeren Anfangsschritt
      // zurueck, verschwindet die erste Zeile genau in dem Augenblick, in dem
      // eine andere in sie zurueckfliegt, und beide blendeten sonst
      // nebeneinander aus.
      [lauf.src, lauf.dst].forEach(function (el) {
        if (lauf.gehalten.indexOf(el) >= 0 || spaeter.indexOf(el) >= 0) return;
        if (!geht(el)) return;
        halten(el);
        spaeter.push(el);
      });
      lauf.gehalten = [];
      // Nach den Geistern und nicht mit ihnen: Die blenden in 180 ms aus und
      // gehen bei 200 ms; bei gleicher Frist entschied die Reihenfolge, in
      // der die Zeitgeber angelegt wurden, und dieser hier kam zuerst.
      //
      // Beim Freigeben steht, was dann noch immer gehen soll, gleich an
      // seinem Ende: Das Verschwinden haben die Geister schon gezeigt, und
      // das eigene Ausblenden des Elements dauert laenger als ihres. Liefe es
      // weiter, stuende die Zeile noch ein paar Prozent sichtbar da, waehrend
      // schon der naechste Flug seine Geister zeigt. Was inzwischen wieder
      // dazugehoert (`data-on`, gesetzt nach dem Flug), bleibt unberuehrt.
      if (spaeter.length) {
        setTimeout(function () {
          spaeter.forEach(function (el) {
            if (el.dataset.on !== "1" && !(el.tsHalt > 1)) {
              clearAnims(el);
              el.style.opacity = "0";
            }
            freigeben(el);
          });
        }, 220);
      }
      if (lauf.uebernommen) {
        lauf.geister.forEach(function (g) { g.remove(); });
        lauf.anims.forEach(function (a) { try { a.cancel(); } catch (e) {} });
        return;
      }
      lauf.geister.forEach(function (g) {
        try {
          g.animate([{ opacity: 1 }, { opacity: 0 }],
                    { duration: 180, easing: "ease-out", fill: "forwards" });
        } catch (e) {}
        // Am Geist und nicht in `flyTimers`, aus demselben Grund: Kam der
        // naechste Flug innerhalb dieser 200 ms, loeschte dessen
        // `flyTimers.forEach(clearTimeout)` genau dieses `remove` -- und der
        // Lauf war da schon aus `LAUFENDE_FLUEGE` gefiltert, niemand kannte
        // die Geister mehr. Sie blieben bis zum Neuladen liegen, unsichtbar
        // bei `opacity: 0`, bis zu 240 Knoten je Fall.
        g.tsWeg = setTimeout(function () { g.remove(); }, 200);
      });
    });
    LAUFENDE_FLUEGE = LAUFENDE_FLUEGE.filter(function (l) { return !l.fertig; });

    // Liegengebliebene Vorhaenge: was kein laufender Flug mehr haelt (Zaehler
    // auf null), gibt es frei. Was einer haelt, bleibt -- sonst risse dieser
    // Zug dem Flug, der gerade beginnt, sein Bild auf.
    document.querySelectorAll(".ts-el[data-hold]").forEach(function (e) {
      if (!e.tsHalt && !umgekehrt[e.dataset.name]) delete e.dataset.hold;
    });
    var stage = B.getBoundingClientRect();
    var any = false;

    ziele.forEach(function (dst) {
      var src = quellen[dst.dataset.name];
      // Umgekehrt weiterlaufende Flüge brauchen keinen zweiten Flug.
      if (umgekehrt[dst.dataset.name]) { any = true; return; }
      // Dasselbe Element auf beiden Seiten heisst: es steht auf beiden
      // Schritten und geht nirgendwohin. Beim Folienwechsel kann das nicht
      // vorkommen, innerhalb einer Folie sehr wohl -- ein `morph` mit
      // `at: "1-"` waere sonst seine eigene Quelle und sein eigenes Ziel.
      if (!src || src === dst) return;
      any = true;
      var d = +dst.dataset.fly || +src.dataset.fly || fallback;
      // Faehrt die Kamera dabei, landet der Flug nicht vor ihr: Was er
      // aufdeckt, stuende sonst noch nicht an seinem Platz.
      if (fahrt) d = Math.max(d, fahrt.d);
      var qr = src.getBoundingClientRect();
      var ziel = amZiel(fahrt, function () {
        return { r: dst.getBoundingClientRect(), g: glyphs(dst), s: striche(dst) };
      });
      var zr = ziel.r;
      // From both sides, like the flight duration a line above already:
      // going backward, source and target swap roles, and reading `match`
      // only on the target would then find the default there. In
      // theme-editorial the long line carries `match: "glyph"`; going
      // backward it is the source, and the flight turned into a block push.
      //
      // `"auto"` counts here as "not chosen" and not as an answer. The value
      // sits as the default on *every* morph, so a mere `||` would never get
      // through to the source. An explicit choice on either side applies to
      // the flight between them, in both directions.
      var wie = dst.dataset.match;
      if (!wie || wie === "auto") wie = src.dataset.match || "auto";
      var qg = glyphs(src), zg = ziel.g;
      // Die Glyphengrenze: Darueber legt `"auto"` die Formel als Block um.
      // Eine lange Formel Zeichen fuer Zeichen umzulegen ist nicht mehr eine
      // Bewegung, sondern ein Schwarm, und jedes Zeichen kostet zwei Geister.
      // Gemessen in Chrome auf 1600x900 mit `match: "glyph"`: 24 Zeichen 48
      // Geister und kein ausgefallenes Bild, 51 Zeichen 102 Geister ebenso,
      // 121 Zeichen 242 Geister und ein Bildabstand von 33 ms, 261 Zeichen
      // 522 Geister und 117 ms Stocken. Die Vorgabe steht deshalb bei 120 --
      // vorher 48, was auch eine Formel umlegte, die noch flüssig fliegt --
      // und `presentation(morph: (glyph-limit: …))` stellt sie um.
      //
      // Was ein Deck aber ausdruecklich benannt hat, reist auf jeden Fall.
      // Aus Issue #17: eine Formel mit 50 und 49 Zeichen lag einen Namen
      // ueber der Grenze, und die gepinnten Stuecke sprangen ohne Flug an
      // ihren neuen Platz -- dieselbe Formel ohne eine ihrer vier Zutaten
      // (29 bis 42 Zeichen) flog richtig. Ein `pin` ist die ausdrueckliche
      // Ansage "dieses Stueck gehoert zu jenem"; eine Zahl, die das
      // stillschweigend aushebelt, ist keine gute Vorgabe. Ueber der Grenze
      // reisen deshalb die benannten Stuecke, und der Rest wechselt an Ort
      // und Stelle (`nurPins`) -- ohne Schwarm und ohne die Kosten.
      var grenze = Math.max(1, +((CFG.morph || {}).glyphLimit) || 120);
      var klein = qg.length <= grenze && zg.length <= grenze;
      var benannt = qg.some(function (g) { return g.pin !== null && g.pin !== undefined; }) &&
        zg.some(function (g) { return g.pin !== null && g.pin !== undefined; });
      var perGlyph = wie !== "block" && qg.length > 0 && zg.length > 0 &&
        (wie === "glyph" || klein || benannt);
      var nurPins = perGlyph && !klein && wie !== "glyph";
      var bericht = {
        name: dst.dataset.name || null, match: wie,
        glyphen: [qg.length, zg.length], grenze: grenze, benannt: benannt,
        jeGlyphe: perGlyph, nurPins: !!nurPins, gepaart: 0, gruppen: []
      };
      LETZTER_FLUG.push(bericht);

      // Die Quelle wird für die Dauer des Fluges verborgen -- der Geist
      // übernimmt ihre Stelle. Eine Quelle, die stehen bleibt, nicht: dort
      // liegt der Geist im ersten Bild genau auf ihr, und was sich löst, ist
      // die Kopie.
      var gehalten = [];
      if (bleiber.indexOf(src) < 0) { halten(src); gehalten.push(src); }
      // Ebenso ein Ziel, das stehen bleibt: der Rueckflug einer Kette landet
      // auf einer Zeile, die die ganze Zeit dasteht (`flugSchritt`).
      if (bleiber.indexOf(dst) < 0) { halten(dst); gehalten.push(dst); }

      // Die Bahn ist das Rechteck, das der Geist ueberstreicht: von der Quelle
      // zum Ziel. Vorgemerkt wird nur, was in Quellreihenfolge *nach* dem
      // `morph` steht -- also im Ruhezustand ohnehin darueber liegt -- und was
      // diese Bahn beruehrt. Alles andere hat der Flug nie verdeckt.
      var bahn = {
        left: Math.min(qr.left, zr.left), top: Math.min(qr.top, zr.top),
        right: Math.max(qr.right, zr.right), bottom: Math.max(qr.bottom, zr.bottom)
      };
      var danach = false;
      umfeld.querySelectorAll(".ts-el").forEach(function (el) {
        if (el === dst) { danach = true; return; }
        if (!danach || el.dataset.hold === "1") return;
        if (NACHZUEGLER.indexOf(el) >= 0) return;
        var r = el.getBoundingClientRect();
        if (r.right <= bahn.left || r.left >= bahn.right ||
            r.bottom <= bahn.top || r.top >= bahn.bottom) return;
        NACHZUEGLER.push(el);
      });
      if (d > NACHZUEGLER_DAUER) NACHZUEGLER_DAUER = d;

      var ghosts = [];
      var ueber = 0.42;
      var window = { duration: d * ueber, delay: d * (0.5 - ueber / 2),
                      easing: "linear", fill: "both" };

      // Gebaut wird in einen Fragment-Knoten und erst am Ende in einem Zug
      // angehaengt.
      //
      // Jeder Geist misst beim Bau die Glyphe, die er kopiert
      // (`getScreenCTM`, `getBBox`), und jedes `appendChild` an `#ts-fly`
      // machte das Layout schmutzig: lesen, schreiben, lesen, schreiben --
      // bei 120 Glyphen 240 erzwungene Layouts in einem Tastendruck, jedes
      // ueber ein Dokument, in dem schon alle vorigen Geister hingen. Das ist
      // der ueberlineare Anstieg, der hinter der Glyphengrenze steht
      // (33 ms bei 121 Zeichen, 117 ms bei 261). Ein Fragment ist nicht im
      // Dokument; was darin waechst, macht nichts schmutzig.
      //
      // Die Animationen laufen trotzdem ab dem Aufruf: Sie haengen an der
      // Zeitleiste des Dokuments, nicht am Knoten, und das Anhaengen folgt in
      // derselben Aufgabe, bevor ein einziges Bild gemalt wird.
      var bau = document.createDocumentFragment();
      // Die Nummer des Flugs an jedem seiner Geister. Von aussen ist sonst
      // nicht zu sagen, ob zwei Geister zu einem Flug gehoeren oder zu zwei,
      // die sich gerade ueberlagern -- und genau das fragt eine Probe, die
      // wissen will, ob sich beim schnellen Blaettern Fassungen stapeln.
      var flugNr = ++FLUG_NR;
      var attach = function (node) {
        node.dataset.flug = flugNr;
        bau.appendChild(node); ghosts.push(node); FLUG++;
      };
      // Jede Animation eines Geists geht durch diese Hand und wird dabei
      // vorgemerkt. Vorher wurde sie hinterher wieder erfragt, je Geist ein
      // `getAnimations()` und ein `concat` -- 240 Anfragen und eine
      // quadratisch wachsende Kopie fuer eine Liste, die beim Aufruf ohnehin
      // anfaellt.
      var anims = [];
      var bewege = function (node, bild, zeit) {
        var a = node.animate(bild, zeit);
        anims.push(a);
        return a;
      };

      if (perGlyph) {
        var p = pairs(qg, zg, nurPins);
        // Die benannten Gruppen, fuer `pruef.flug()`: welcher Name wie viele
        // Zeichen traegt. Die Zahl ist der Beweis, dass ein `pin` um mehrere
        // Zeichen wirklich alle fasst -- vor der Behebung zu Issue #18 waren
        // es bei `$sum_(i=1)^n$` zwei von fuenf.
        var gruppen = {};
        var dazu = function (k, r) {
          if (!k) return { left: r.left, top: r.top, right: r.right, bottom: r.bottom };
          return { left: Math.min(k.left, r.left), top: Math.min(k.top, r.top),
                   right: Math.max(k.right, r.right), bottom: Math.max(k.bottom, r.bottom) };
        };
        p.zug.forEach(function (paar) {
          var g = paar[0], z = paar[1];
          if (!z || g.pin === null || g.pin === undefined || z.pin !== g.pin) return;
          var gr = gruppen[g.pin] || (gruppen[g.pin] = { n: 0, q: null, z: null });
          gr.n++;
          gr.q = dazu(gr.q, g.r);
          gr.z = dazu(gr.z, z.r);
        });
        bericht.gepaart = p.zug.filter(function (x) { return !!x[1]; }).length;
        bericht.gruppen = Object.keys(gruppen).map(function (k) {
          return { pin: +k, glyphen: gruppen[k].n };
        });
        p.zug.forEach(function (paar) {
          var g = paar[0], z = paar[1];
          // Wo diese Glyphe gerade steht: auf einer ankommenden Kopie des
          // Flugs, der uebernommen wird, sonst an ihrem Platz.
          var u = uebernahme.get(g.node);
          var gr = u ? u.r : g.r;
          // Landet der alte Flug weiter, zeigen SEINE ankommenden Kopien diese
          // Glyphe schon an genau dieser Stelle. Eine abtretende Kopie dazu
          // waere dieselbe Glyphe ein zweites Mal -- gemessen links auf Folie
          // 19 lagen so drei Schichten einer Zeile uebereinander, und sie
          // sah fett aus. Also keine.
          var doppelt = !!(u && u.weiter);
          if (!z) {
            if (doppelt) return;
            var allein = glyphGeist(g, stage, u ? u.r : undefined);
            attach(allein);
            bewege(allein, [{ opacity: 1 }, { opacity: 0 }],
              { duration: d * 0.55, easing: "ease-out", fill: "both" });
            return;
          }

          // Jedes Zeichen geht seinen eigenen Weg, auch innerhalb einer
          // benannten Gruppe.
          //
          // Ein gemeinsamer Weg fuer die ganze Gruppe -- aus ihrem Rechteck
          // hier in ihr Rechteck dort -- war gebaut und ist wieder
          // ausgebaut: Er stimmt nur, solange die Gruppe innen gleich
          // angeordnet bleibt, und dann ist er ohnehin derselbe Weg wie der
          // einzelne (gemessen: 0.004 px Unterschied). Aendert sich die
          // Anordnung, wird er falsch. Gemessen an `$sum_(i=1)^n$` gegen
          // `$sum_(i=1)^(n + m + k)$`: das Rechteck der Gruppe wird 1.71-mal
          // so breit, und mit ihm kaeme jedes Zeichen -- auch das
          // Summenzeichen, das seine Groesse behaelt -- um 71 Prozent
          // vergroessert an und spraenge bei der Landung zurueck.
          //
          // Zusammen reist die Gruppe deshalb nicht ueber einen gemeinsamen
          // Weg, sondern weil die Zuordnung stimmt: Sigma zu Sigma, Grenze zu
          // Grenze. Das war der Fehler in Issue #18, und er steckte in der
          // Zugehoerigkeit (siehe `pinAusBaum`), nicht im Weg.
          var zx = z.r.left - gr.left, zy = z.r.top - gr.top;
          // `both` und nicht `forwards`: Ein Flug kann umgekehrt werden und
          // laeuft dann rueckwaerts bis zur Zeit null -- dort gilt `forwards`
          // nicht mehr, und ein Geist sprang an seine Ruhelage, das heisst die
          // ankommende Kopie an das Ziel: gemessen 1279 px in einem Bild.
          var timing = { duration: d, easing: EASE, fill: "both" };

          // Beide Kopien stehen in einem Kasten von der GROESSEREN der beiden
          // Groessen und werden darin auf ihr jeweiliges Mass zusammen-
          // gezogen.
          //
          // Das ist die Schaerfe. Ein Browser rastert eine Kopie einmal, in
          // der Groesse, die ihr Kasten hat, und schiebt danach nur noch
          // diese Textur; vektoriell neu gezeichnet wird erst, wenn die
          // Animation steht. Eine Textur, die verkleinert wird, ist scharf --
          // eine, die vergroessert wird, ist es nie. Beide in ihrer eigenen
          // Groesse gebaut, wurde deshalb je nach Richtung eine von beiden
          // unterwegs hochgezogen: beim Wachsen die ankommende (bei 1.4em auf
          // 2.6em knapp das Doppelte), beim Schrumpfen die abtretende. Im
          // gemeinsamen groesseren Kasten wird keine von beiden je ueber ihre
          // eigene Aufloesung hinaus gezogen.
          //
          // Der Kasten steht jeweils an der eigenen Ecke, und der Massstab
          // holt die Verzerrung wieder heraus, die `preserveAspectRatio:
          // none` in ihn hineinsetzt: Am Ende steht jede Kopie genau auf dem
          // Rechteck, das ihr Element gleich darauf einnimmt.
          var bw = Math.max(gr.width, z.r.width);
          var bh = Math.max(gr.height, z.r.height);
          var qs = "scale(" + (gr.width / bw) + "," + (gr.height / bh) + ")";
          var zs = "scale(" + (z.r.width / bw) + "," + (z.r.height / bh) + ")";
          var kasten = function (r) {
            return { left: r.left, top: r.top, width: bw, height: bh };
          };
          // Der Weg der abtretenden Kopie: von ihrer Ecke zur Ecke des Ziels.
          var path = [
            { transform: "translate(0,0) " + qs },
            { transform: "translate(" + zx + "px," + zy + "px) " + zs }
          ];
          // Und der der ankommenden, in ihrem eigenen Kasten: vom Platz der
          // Quelle auf den eigenen.
          var herauf = [
            { transform: "translate(" + (-zx) + "px," + (-zy) + "px) " + qs },
            { transform: "translate(0,0) " + zs }
          ];
          var ank = glyphGeist(z, stage, kasten(z.r));
          ank.tsQuelle = z.node;
          attach(ank);
          bewege(ank, herauf, timing);

          var ghost = null;
          if (!doppelt) {
            ghost = glyphGeist(g, stage, kasten(gr));
            attach(ghost);
          }
          // Der Name am Geist. Von aussen sind Geister sonst namenlos, und
          // ob eine Gruppe wirklich als ein Stueck reist, laesst sich nur an
          // ihren Wegen ablesen: dieselbe Gruppe, derselbe Weg.
          if (g.pin !== null && g.pin !== undefined) {
            ank.dataset.pin = g.pin;
            if (ghost) ghost.dataset.pin = g.pin;
            // Welcher von beiden der ankommende ist. Die zwei Kopien gehen
            // seit dem gemeinsamen groesseren Kasten entgegengesetzte Wege --
            // die abtretende hinaus, die ankommende von klein herauf --, und
            // eine Probe, die "dieselbe Gruppe, derselbe Weg" misst, muss die
            // beiden Richtungen auseinanderhalten koennen.
            ank.dataset.ziel = "1";
          }
          if (ghost) {
            bewege(ghost, path, timing);
            bewege(ghost, [{ opacity: 1 }, { opacity: 0 }], window);
          }
        });
        p.rest.forEach(function (z) {
          var a = glyphGeist(z, stage);
          a.tsQuelle = z.node;
          a.style.opacity = "0";
          attach(a);
          bewege(a, [{ opacity: 0 }, { opacity: 1 }],
            { duration: d * 0.5, delay: d * 0.5, easing: "ease-out", fill: "both" });
        });
        // Strokes take the same path as a character without a partner: the
        // old one fades out, the new one fades in. They are not paired, a
        // radical arc and an equals bar have nothing to do with each other.
        striche(src).forEach(function (n) {
          var a = glyphGeist(n, stage);
          attach(a);
          bewege(a, [{ opacity: 1 }, { opacity: 0 }],
            { duration: d * 0.55, easing: "ease-out", fill: "both" });
        });
        ziel.s.forEach(function (n) {
          var a = glyphGeist(n, stage);
          a.style.opacity = "0";
          attach(a);
          bewege(a, [{ opacity: 0 }, { opacity: 1 }],
            { duration: d * 0.5, delay: d * 0.5, easing: "ease-out", fill: "both" });
        });
      } else {
        var takt2 = { duration: d, easing: EASE, fill: "both" };
        // Each copy sits in *its own* box and is moved from there.
        //
        // Previously both sat in the source's box. For the source that is
        // correct, for the target it is not. The rule `.ts-ghost svg` forces
        // the SVG to the full width and height of the copy, so the target
        // was fitted into a foreign aspect ratio; and because an SVG keeps
        // its own ratio while doing so, air remained on two edges. The
        // anisotropic scaling afterward did not undo that. At the end of the
        // flight the drawing therefore stood in different proportions than
        // the real element that took its place a tenth of a second later.
        //
        // Measured in the editorial deck, frame by frame: from 760ms to
        // 840ms nothing moved anymore, the flight had settled. At 920ms then
        // 824 pixels jumped, 302 going backward. That is exactly the jerk
        // you see.
        //
        // Now the target sits in its own box from the start and begins
        // squeezed down onto the source's. It ends at scale(1,1) and is
        // thus pixel for pixel what stands there afterward: both directions
        // 0 instead of 824 and 302.
        var kopie = function (was, kasten) {
          var k = was.cloneNode(true);
          eigeneIds(k);
          k.className = "ts-ghost";
          k.removeAttribute("data-n");
          k.removeAttribute("data-at");
          k.removeAttribute("data-hold");
          k.style.left = (kasten.left - stage.left) + "px";
          k.style.top = (kasten.top - stage.top) + "px";
          k.style.width = kasten.width + "px";
          k.style.height = kasten.height + "px";
          return k;
        };
        // The ghosts' transform origin sits at top left (see CSS), so the
        // path is simply composed of translation and scaling.
        var hin = function (von, nach) {
          return "translate(" + (nach.left - von.left) + "px," +
                 (nach.top - von.top) + "px) scale(" +
                 (nach.width / von.width) + "," + (nach.height / von.height) + ")";
        };
        // Auch hier: auf der uebernommenen Lage ansetzen, wenn es eine gibt.
        var ub = uebernahme.get(src);
        if (ub) qr = ub.r;
        var ank2 = kopie(dst, zr);
        ank2.tsQuelle = dst;
        ank2.style.opacity = "1";
        attach(ank2);
        bewege(ank2, [{ transform: hin(zr, qr) },
                      { transform: "translate(0,0) scale(1,1)" }], takt2);

        // Wie im Glyphenzweig: Landet der alte Flug weiter, zeigt er die
        // Quelle an dieser Stelle schon.
        if (!(ub && ub.weiter)) {
          var ghost = kopie(src, qr);
          ghost.style.opacity = "1";
          attach(ghost);
          bewege(ghost, [{ transform: "translate(0,0) scale(1,1)" },
                         { transform: hin(qr, zr) }], takt2);
          bewege(ghost, [{ opacity: 1 }, { opacity: 0 }], window);
        }
      }

      FLY.appendChild(bau);

      // Vorgemerkt, solange er fliegt.
      var lauf = { src: src, dst: dst, geister: ghosts, anims: anims,
                   gehalten: gehalten, fertig: false,
                   // Welche Enden stehen bleiben -- `flugUmkehren` tauscht
                   // sie mit und verbirgt ein Ende, das bleibt, nie.
                   srcBleibt: bleiber.indexOf(src) >= 0,
                   dstBleibt: bleiber.indexOf(dst) >= 0 };
      LAUFENDE_FLUEGE.push(lauf);

      // Am Lauf und nicht in `flyTimers`: Ein Flug, der weiterlandet, waehrend
      // der naechste schon startet (oben, `weiter`), braucht sein Ende noch --
      // und `flyTimers` loescht jeder neue Flug als Erstes.
      lauf.ende = setTimeout(function () { flugAbschliessen(lauf); }, d);
    });
    return any;
  }

  // ── Ein Video, das punktgenau endet ───────────────────────────────────────
  //
  // Vor der Stunde laeuft ein Musikvideo, und es soll in dem Augenblick enden,
  // in dem die Stunde beginnt. Gerechnet wird deshalb nicht, wann es anfaengt,
  // sondern wie weit es schon gelaufen sein muesste: `currentTime = dauer -
  // rest`. Ist es kuerzer als die Wartezeit, steht es auf seinem ersten Bild,
  // bis sein Augenblick kommt.
  //
  // DIE WANDUHR. Sie kommt in dieser Laufzeit jetzt an zwei Stellen vor -- hier
  // und in der Frist von `sichtMerken`, die ein Neuladen ueberbrueckt. Beide
  // gehen durch `jetzt()`, damit ein Prueflauf sie festnageln kann; ohne das
  // waere jede Messung daran tagesabhaengig. Buehnenzeit ist davon unberuehrt:
  // die Uhr an der Wand zaehlt weiter in `current`.
  var WANDUHR = null;
  function jetzt() { return WANDUHR == null ? Date.now() : WANDUHR; }

  // Sekunden bis zum naechsten Eintreten dieser Uhrzeit, oder null.
  function fristSek(wann) {
    var m = /^\s*([0-9]{1,2}):([0-5][0-9])\s*$/.exec(String(wann == null ? "" : wann));
    if (!m || +m[1] > 23) return null;
    var n = jetzt();
    var ziel = new Date(n);
    // Ueber `setHours` und nicht ueber Mitternacht plus Sekunden: an den
    // beiden Umstellungstagen waere der zweite Weg genau eine Stunde falsch.
    ziel.setHours(+m[1], +m[2], 0, 0);
    var rest = (ziel.getTime() - n) / 1000;
    return rest < 0 ? rest + 86400 : rest;
  }

  // Eine Stunde. Weiter weg ist kein Plan mehr, sondern ein Rechner, der ueber
  // Nacht stehengeblieben ist -- oder eine Minute zu spaet geoeffnet, wo
  // "naechstes Eintreten" dreiundzwanzig Stunden hiesse. Dieselbe Art Grenze
  // wie `UHR_DECKEL`.
  var FRIST_DECKEL = 3600;
  var FRISTEN = [];

  function fristStellen(w) {
    var v = w.querySelector("video");
    if (!v || w.tsMediaManual) return;
    // Im schwarzen Saal laeuft nichts an, auch nicht, wenn gerade jetzt der
    // Wecker kommt: zurueck auf "nicht gestellt", und `beat` stellt es neu,
    // sobald es hell ist.
    if (saalDunkel()) {
      FRISTEN.forEach(function (f) { if (f.el === w) f.gestellt = 0; });
      return;
    }
    var wann = w.dataset.endsAt;
    if (wann === "auto") wann = (CFG.room || {}).bell;
    var rest = fristSek(wann), clip = medienBereich(v);
    if (rest == null || rest > FRIST_DECKEL) {
      // Kein Plan: das Video spielt von vorn, bei jedem Stellen -- beim
      // Eintritt wie nach dem Verdunkeln, so wie mit Plan jedes Stellen neu
      // rechnet. Sonst liefe es um 08:16 da weiter, wo ein verworfener Plan
      // es um 08:14 hingestellt hatte, und um 09:01 da, wo die Folie um 09:00
      // verlassen wurde.
      try { v.currentTime = clip.start; } catch (x) {}
      var p0 = v.play(); if (p0 && p0.catch) p0.catch(function () {});
      return;
    }
    // Die Dauer steht erst mit den Metadaten fest, und ein `currentTime`
    // davor verpufft. Gerechnet wird BEIM EINTREFFEN und nicht einmal beim
    // Laden: die Frist wandert, waehrend man wartet.
    if (v.readyState < 1 || !isFinite(v.duration) || !v.duration) {
      v.addEventListener("loadedmetadata", function () { fristStellen(w); },
                         { once: true });
      return;
    }
    if (rest >= clip.end - clip.start) {
      // Noch zu frueh: auf dem ersten Bild stehen und rechtzeitig wecken.
      try { v.currentTime = clip.start; } catch (x) {}
      v.pause();
      fristWecker(w, (rest - (clip.end - clip.start)) * 1000);
      return;
    }
    try { v.currentTime = Math.max(clip.start, clip.end - rest); } catch (x) {}
    var p = v.play(); if (p && p.catch) p.catch(function () {});
  }

  function fristWecker(w, ms) {
    for (var i = 0; i < FRISTEN.length; i++) {
      if (FRISTEN[i].el !== w) continue;
      clearTimeout(FRISTEN[i].wecker);
      FRISTEN[i].wecker = setTimeout(function () { fristStellen(w); },
                                     Math.max(200, ms));
      return;
    }
  }

  // YouTube uses its external IFrame API, loaded once and only on demand.
  // The iframe remains the media node, keeping IDs stable across both windows.
  var YOUTUBE = [].slice.call(document.querySelectorAll("iframe[data-ts-youtube]"));
  var YOUTUBE_API = null;
  function youtubeAPI() {
    if (window.YT && window.YT.Player) return Promise.resolve(window.YT);
    if (YOUTUBE_API) return YOUTUBE_API;
    YOUTUBE_API = new Promise(function (resolve, reject) {
      var old = window.onYouTubeIframeAPIReady;
      var timer = setTimeout(function () { reject(new Error("timeout")); }, 15000);
      window.onYouTubeIframeAPIReady = function () {
        clearTimeout(timer);
        resolve(window.YT);
        if (typeof old === "function") old();
      };
      var script = document.createElement("script");
      script.src = "https://www.youtube.com/iframe_api";
      script.onerror = function () { clearTimeout(timer); reject(new Error("network")); };
      document.head.appendChild(script);
    });
    return YOUTUBE_API;
  }
  function youtubeVisible(f) {
    var st = STEPS[current], w = f.closest(".ts-el");
    return !!(st && SLIDES[st.slide].contains(f) && (!w || w.dataset.on === "1"));
  }
  // Schwarz heisst auch still: solange es gilt, startet nichts von selbst.
  // Das Attribut traegt nur das Buehnenfenster, am Pult ist es nie dunkel.
  function saalDunkel() { return !!document.documentElement.dataset.tsSchwarz; }
  function youtubeCanPlay(f) {
    return youtubeVisible(f) && (ROLLE === "speaker" || !saalDunkel());
  }
  YOUTUBE.forEach(function (f) {
    var y = f.tsYouTube = { ready: false, started: false, error: "", notice: "",
      player: null, wanted: false, time: null, muted: ROLLE === "speaker" };
    Object.defineProperties(f, {
      paused: { get: function () {
        if (!y.ready) return !y.wanted;
        var state = y.player.getPlayerState();
        return state !== 1 && state !== 3;
      } },
      duration: { get: function () { return y.ready ? y.player.getDuration() || 0 : 0; } },
      currentTime: { get: function () {
        var actual = y.ready ? y.player.getCurrentTime() || 0 : 0;
        // YouTube reports its old position until the asynchronous seek settles.
        if (y.seek) {
          if (Math.abs(actual - y.seek.time) < 1 || Date.now() - y.seek.at > 5000) y.seek = null;
          else return y.seek.time;
        }
        return y.time !== null ? y.time : actual;
      }, set: function (t) {
        if (!isFinite(t)) return;
        t = Math.max(0, f.duration > 0 ? Math.min(f.duration, t) : t);
        if (y.ready) {
          y.seek = { time: t, at: Date.now() };
          y.player.seekTo(t, true);
        } else y.time = t;
      } },
      muted: { get: function () { return y.muted; }, set: function (m) {
        y.muted = !!m;
        if (y.ready) { if (m) y.player.mute(); else y.player.unMute(); }
      } }
    });
    f.play = function () {
      if (!youtubeCanPlay(f) || y.error) return;
      y.wanted = true; y.notice = "";
      if (y.ready) y.player.playVideo();
    };
    f.pause = function () { y.wanted = false; if (y.ready) y.player.pauseVideo(); };
  });
  function youtubeTick() {
    YOUTUBE.forEach(function (f) {
      var y = f.tsYouTube;
      if (!youtubeVisible(f)) {
        if (y.wanted || (y.ready && !f.paused)) f.pause();
        return;
      }
      // Der eine Start von selbst wartet, bis es hell ist.
      if (y.autostart && youtubeCanPlay(f)) { y.autostart = false; f.play(); }
      if (y.started) return;
      y.started = true;
      var url = new URL(f.dataset.tsYoutube);
      if (ROLLE !== "speaker" && url.searchParams.get("autoplay") === "1") {
        if (youtubeCanPlay(f)) y.wanted = true; else y.autostart = true;
      }
      if (!url.searchParams.has("controls")) url.searchParams.set("controls", "0");
      if (!url.searchParams.has("rel")) url.searchParams.set("rel", "0");
      url.searchParams.set("playsinline", "1");
      url.searchParams.set("enablejsapi", "1");
      url.searchParams.set("autoplay", "0");
      url.searchParams.set("loop", "0");
      // The runtime owns the end boundary. A provider URL end would otherwise
      // stop early when an explicit Typst end overrides it.
      url.searchParams.delete("end");
      url.searchParams.set("start", String(medienBereich(f).start));
      if (/^https?:$/.test(location.protocol)) url.searchParams.set("origin", location.origin);
      else url.searchParams.delete("origin");
      if (ROLLE === "speaker") { url.searchParams.set("mute", "1"); url.searchParams.set("controls", "0"); }
      youtubeAPI().then(function (YT) {
        f.src = url.href;
        var timeout = setTimeout(function () {
          if (!y.ready) y.error = wort("youtubeLoad", "YouTube could not load (network / embedding permissions).");
        }, 15000);
        y.player = new YT.Player(f, { events: {
          onReady: function (event) {
            clearTimeout(timeout); y.player = event.target; y.ready = true; y.error = "";
            if (y.muted) y.player.mute();
            if (y.time !== null) { var t = y.time; y.time = null; f.currentTime = t; }
            if (y.wanted && youtubeCanPlay(f)) f.play(); else f.pause();
            f.dispatchEvent(new Event("loadedmetadata"));
          },
          onStateChange: function (event) {
            if (!y.ready) return;
            if (event.data === 1 && !youtubeCanPlay(f)) { f.pause(); return; }
            if (event.data === 1) y.notice = "";
            y.wanted = event.data === 1 || event.data === 3;
            if (event.data === 0) f.dispatchEvent(new Event("ended"));
            f.dispatchEvent(new Event(event.data === 1 ? "play" : "pause"));
          },
          onError: function (event) {
            clearTimeout(timeout); y.wanted = false;
            y.error = "YouTube " + event.data + ": " + (event.data === 153
              ? wort("youtubeOrigin", "Open the deck over HTTP(S); YouTube requires a Referer.")
              : wort("youtubeUnavailable", "Video unavailable or embedding not allowed."));
          },
          onAutoplayBlocked: function () {
            y.wanted = false;
            y.notice = wort("youtubeBlocked", "Click Play on the stage to allow playback.");
          }
        } });
      }).catch(function () { y.error = wort("youtubeLoad", "YouTube could not load (network / embedding permissions)."); });
    });
  }

  // ── Media ─────────────────────────────────────────────────────────────────
  // The stage owns playback; the presenter sends commands and displays its state.
  var MEDIEN_FERN = null, MEDIEN_ZEILE = null, MEDIEN_KEY = "";
  var MEDIEN = SLIDES.reduce(function (all, slide) {
    return all.concat([].slice.call(slide.querySelectorAll("video,audio,iframe[data-ts-youtube]")));
  }, []).concat([].slice.call(document.querySelectorAll("audio.ts-sound")));
  function medienAlle() { return MEDIEN; }
  // Was `schwarzMedien` angehalten hat und beim Hellschalten weiterlaeuft.
  var gehaltene = [];
  // Clip bounds stay in source seconds, so stage and presenter share one timeline.
  function medienBereich(v) {
    var w = v.closest(".ts-el"), d = w ? w.dataset : {};
    var url = v.tsYouTube ? new URL(v.dataset.tsYoutube) : null;
    var start = +(d.start != null ? d.start : url && url.searchParams.get("start")) || 0;
    var end = d.end != null ? +d.end : url && url.searchParams.has("end") ? +url.searchParams.get("end") : Infinity;
    var duration = isFinite(v.duration) && v.duration > 0 ? v.duration : Infinity;
    var loop = d.loop != null ? d.loop === "1" : !!(url && url.searchParams.get("loop") === "1");
    return { start: Math.min(Math.max(0, start), duration),
      end: Math.min(end, duration), loop: loop,
      active: start > 0 || isFinite(end) || !!(v.tsYouTube && loop) };
  }
  function medienClip(v, ended) {
    if (v.tsYouTube ? !v.tsYouTube.ready : v.readyState < 1) return;
    var c = medienBereich(v);
    if (!c.active) return;
    if (c.end <= c.start) { v.pause(); return; }
    if (!v.tsClipReady) {
      v.tsClipReady = true;
      if (v.currentTime < c.start) v.currentTime = c.start;
    }
    // Do not issue another seek while the provider is still acknowledging one.
    if (v.seeking || (v.tsYouTube && v.tsYouTube.seek)) return;
    if (v.currentTime < c.start - 0.01) { v.currentTime = c.start; return; }
    if (v.currentTime >= c.end || ended) {
      if (c.loop && (ended || !v.paused) && youtubeCanPlay(v)) {
        v.currentTime = c.start;
        var p = v.play(); if (p && p.catch) p.catch(function () {});
      } else {
        v.pause();
        if (isFinite(c.end) && Math.abs(v.currentTime - c.end) > 0.01) v.currentTime = c.end;
      }
    }
  }
  MEDIEN.forEach(function (v) {
    v.addEventListener("loadedmetadata", function () { medienClip(v); });
    v.addEventListener("durationchange", function () { medienClip(v); });
    v.addEventListener("timeupdate", function () { medienClip(v); });
    v.addEventListener("seeked", function () { medienClip(v); });
    v.addEventListener("ended", function () { medienClip(v, true); });
    v.addEventListener("play", function () {
      var c = medienBereich(v);
      if (c.active && c.end > c.start && (v.currentTime >= c.end || v.currentTime < c.start)) v.currentTime = c.start;
    });
  });
  setInterval(function () { MEDIEN.forEach(function (v) { medienClip(v); }); }, 50);
  // ── Eingebettete Rahmen als Medium ────────────────────────────────────────
  //
  // Ein Rahmen mit `bridge:` meldet sich mit seinem Stand an, bei jeder
  // Aenderung neu: `{typstage: 1, medium: {titel, laeuft, stelle, ende,
  // schritt}}`; `medium: null` meldet ihn ab. Er bekommt `{typstage: 1,
  // medium: "play" | "pause" | "zurueck" | "vor"}` oder `medium: "stelle"`
  // mit `wert`. Vor und zurueck gehen als Befehl hinaus und nicht als Ziel:
  // Ein Druck ist ein Schritt, auch wenn der angezeigte Stand schon alt ist.
  //
  // Filme fuehrt der Saal. Ein Rahmen, der sich selbst spiegelt, wird am PULT
  // gefuehrt und bringt den Saal nach; bekaeme ihn der Saal, liefen die beiden
  // auseinander. Die Pulte melden darum, was ihre Rahmen tun (`rahmenstand`),
  // und der Saal haelt fest, wer welchen fuehrt (`FUEHRT`). Jeder Befehl, auch
  // der eines Knopfs am Pult, geht ueber den Saal zu genau diesem Fenster. In
  // der App erreicht eine Nachricht des Saals jedes Pult, darum traegt sie die
  // Kennung des einen, das sie ausfuehrt (`fuer`).
  //
  // Es fuehrt das Pult, an dem zuletzt etwas geschah. Ein neu geoeffnetes
  // uebernimmt nicht von selbst: Sein Rahmen steht noch am Anfang, und was im
  // Saal oder von einem anderen Pult aus laeuft, liesse sich dann nicht mehr
  // anhalten, auch nicht mit Schwarz.
  //
  // Und es laeuft hoechstens ein Exemplar: Wechselt die Fuehrung, haelt das
  // alte an, ohne dass diese Pause selbst als Handgriff zaehlt (`still`).
  var RAHMEN = [].slice.call(document.querySelectorAll(".ts-bridged iframe"));
  var PULTE = Object.create(null), FUEHRT = Object.create(null);
  var RAHMEN_GEMELDET = "[]", ERWARTET = Object.create(null);
  // Was Schwarz angehalten hat: `{id, pult}`, `pult` heisst, ein Pult fuehrte
  // es. Laedt der Saal im Dunkeln neu, lebt nur das weiter; darum merkt es sich
  // der Speicher, und nach dem Laden (`pult: 2`) gilt es nur, wenn eines da ist.
  var rahmenGehalten = [];
  function rahmenMerken(l) {
    rahmenGehalten = l;
    try { sessionStorage.setItem("ts-rahmen:" + DECK, JSON.stringify(l)); } catch (x) {}
  }
  // Laedt der Rahmen eine andere Seite, gilt die Anmeldung der alten nicht mehr.
  function rahmenDoc(f) { try { return f.contentDocument; } catch (x) { return null; } }
  RAHMEN.forEach(function (f) {
    f.addEventListener("load", function () {
      if (f.tsMedium && f.tsMediumDoc !== rahmenDoc(f)) rahmenMelden(f, null);
    });
  });
  function rahmenVon(id) {
    var t = /^r(\d+)$/.exec(id);
    return t ? RAHMEN[+t[1]] : null;
  }
  function rahmenMelden(f, m) {
    function text(t, n) { return typeof t === "string" ? t.trim().slice(0, n) : ""; }
    function zahl(z) { return typeof z === "number" && isFinite(z) && z >= 0 ? z : null; }
    var alt = f.tsMedium;
    f.tsMediumDoc = rahmenDoc(f);
    if (m && typeof m === "object") {
      f.tsMedium = { titel: text(m.titel, 80), laeuft: !!m.laeuft, stelle: zahl(m.stelle) || 0,
                     ende: zahl(m.ende), schritt: text(m.schritt, 24) };
      f.closest(".ts-el").dataset.medium = "1";
    } else {
      f.tsMedium = null;
      delete f.closest(".ts-el").dataset.medium;
    }
    var id = "r" + RAHMEN.indexOf(f), neu = f.tsMedium;
    var tat = !!(alt && neu && (alt.laeuft !== neu.laeuft || alt.stelle !== neu.stelle));
    // Still angehalten: Erst was danach geschieht, ist wieder ein Handgriff.
    if (f.tsStill && tat) { if (alt.laeuft) tat = false; else f.tsStill = 0; }
    if (ROLLE === "speaker") { rahmenSagen(tat ? id : null); medienZeigen(); return; }
    // Bewegt er sich hier, ohne dass ein Pult ihn fuehrt, fuehrt ihn der Saal.
    if ((tat || (neu && neu.laeuft)) && youtubeVisible(f) && !rahmenPult(id)) FUEHRT[id] = "saal";
    medienSagen();
  }
  function rahmenRuf(f, was, wert) {
    var m = { typstage: 1, medium: was };
    if (wert != null) m.wert = wert;
    if (f.contentWindow) f.contentWindow.postMessage(m, "*");
  }
  function rahmenStand() {
    return RAHMEN.map(function (f, i) {
      var m = f.tsMedium;
      if (!m || !youtubeVisible(f)) return null;
      return { id: "r" + i, rahmen: 1, spiegel: f.closest(".ts-el").dataset.spiegel === "1",
        time: m.stelle, start: 0, duration: m.ende || 0, paused: !m.laeuft, schritt: m.schritt,
        status: "", failed: false, warnt: false,
        title: m.titel || f.title || f.closest(".ts-bridged").dataset.bridge };
    }).filter(Boolean);
  }
  // Vom Pult an den Saal: sofort bei einer Aenderung, sonst im Takt von
  // `medienstand`, damit auch ein neu geladener Saal es erfaehrt. `tat` nennt
  // den Rahmen, an dem gerade etwas geschah. Ohne Rahmen reist nichts.
  function rahmenSagen(tat) {
    var l = rahmenStand().filter(function (m) { return m.spiegel; }), t = JSON.stringify(l);
    if (!l.length && t === RAHMEN_GEMELDET) return;
    sende("rahmenstand", { items: l, tat: tat || "", neu: t !== RAHMEN_GEMELDET ? 1 : 0 });
    RAHMEN_GEMELDET = t;
  }
  // Ein Fenster sagt selbst, dass es zu ist. Die Leitung der App weiss das
  // nicht; dort gilt ein Pult, das fuenf Sekunden schweigt, als fort.
  function pultFenster() {
    var p = partner();
    try { return !!p && typeof p.closed === "boolean"; } catch (x) { return false; }
  }
  function rahmenEingang(d) {
    if (!Array.isArray(d.items) || !d.wer) return;
    // Hinter einem Fenster steht genau ein Pult; ein neu geladenes heisst neu.
    if (pultFenster()) for (var w in PULTE) if (w !== d.wer) delete PULTE[w];
    PULTE[d.wer] = { t: Date.now(), items: d.items };
    // Zeigt es einen nicht mehr, den es fuehrte, geht der an den Saal zurueck.
    for (var id in FUEHRT) {
      if (FUEHRT[id] === d.wer && !d.items.some(function (m) { return m.id === id; })) {
        var g = rahmenVon(id).tsMedium;
        if (g && g.laeuft) FUEHRT[id] = "saal"; else delete FUEHRT[id];
      }
    }
    d.items.forEach(function (m) {
      var f = rahmenVon(m.id), alt = rahmenPult(m.id);
      if (!f) return;
      if (m.id === d.tat) {
        if (alt && alt.wer !== d.wer && !alt.stand.paused) rahmenStill(m.id, alt.wer);
        FUEHRT[m.id] = d.wer;
      } else if (!alt && FUEHRT[m.id] !== "saal"
                 && (!m.paused || !(f.tsMedium && f.tsMedium.laeuft))) FUEHRT[m.id] = d.wer;
      else if (!m.paused && FUEHRT[m.id] !== d.wer) rahmenStill(m.id, d.wer);
    });
    if (d.neu) medienSagen();
  }
  // Das Pult, das diesen Rahmen fuehrt, mit dessen Stand; sonst fuehrt der Saal.
  function rahmenPult(id) {
    var wer = FUEHRT[id], p = wer && PULTE[wer];
    if (!p || !partner() || !(pultFenster() || Date.now() - p.t < 5000)) return null;
    var m = p.items.filter(function (x) { return x.id === id; })[0];
    return m ? { wer: wer, stand: m } : null;
  }
  function rahmenStill(id, wer) { sende("medien", { id: id, action: "pause", fuer: wer, still: 1 }); }
  function medienSagen() { sende("medienstand", { items: medienHier() }); }
  function rahmenAnwenden(d) {
    var f = rahmenVon(d.id), m = f && f.tsMedium;
    if (!m) return;
    var was = d.action === "toggle" ? (m.laeuft ? "pause" : "play") : d.action;
    if (was === "seek") {
      if (typeof d.time === "number" && isFinite(d.time)) {
        rahmenRuf(f, "stelle", Math.max(0, Math.min(m.ende == null ? Infinity : m.ende, Math.round(d.time))));
      }
    } else if (/^(play|pause|vor|zurueck)$/.test(was)) rahmenRuf(f, was);
  }
  // Verdeckt oder verlassen: was laeuft, haelt an, in jedem Fenster fuer sich.
  function rahmenAnhalten(i, auchSichtbare) {
    RAHMEN.forEach(function (f) {
      if (f.tsMedium && f.tsMedium.laeuft && SLIDES[i].contains(f)
          && (auchSichtbare || f.closest(".ts-el").dataset.on !== "1")) rahmenRuf(f, "pause");
    });
    if (!auchSichtbare) return;
    RAHMEN.forEach(function (f, k) { if (SLIDES[i].contains(f)) delete FUEHRT["r" + k]; });
    if (rahmenGehalten.length) rahmenMerken(rahmenGehalten.filter(function (g) { return !SLIDES[i].contains(rahmenVon(g.id)); }));
  }
  function medienStand() {
    var sec = STEPS[current] && SLIDES[STEPS[current].slide];
    return medienAlle().map(function (v, id) {
      var w = v.closest(".ts-el");
      var auf = sec && sec.contains(v) && (!w || w.dataset.on === "1");
      // Ein Klang einer Taste steht in dieser Liste, sobald er einmal lief --
      // auch angehalten: Die Sprecheransicht zeigt ihm eine Zeitleiste, an
      // der man ihn fortsetzen oder verschieben kann. Was `k` mit ihm tut,
      // entscheidet `medienTaste`, nicht diese Liste.
      if (!auf && !(v.matches("audio.ts-sound") && (v.currentTime > 0 || !v.paused))) return null;
      var clip = medienBereich(v), empty = clip.end <= clip.start;
      return { id: id, klang: v.matches("audio.ts-sound"),
        time: v.currentTime || clip.start, start: clip.start,
        duration: isFinite(clip.end) ? clip.end : 0, paused: v.paused,
        status: empty ? "Empty media clip: start is at or beyond the end." : v.tsYouTube ? v.tsYouTube.error || v.tsYouTube.notice || (!v.tsYouTube.ready ? wort("youtubeLoading", "Loading YouTube…") : "") : "",
        failed: empty || !!(v.tsYouTube && v.tsYouTube.error),
        warnt: empty || !!(v.tsYouTube && (v.tsYouTube.error || v.tsYouTube.notice)),
        title: v.getAttribute("aria-label") || v.dataset.key || (v.tsYouTube ? "YouTube" : pw(v.tagName === "AUDIO" ? "sound" : "film")) };
    }).filter(Boolean).concat(rahmenStand());
  }
  function medienAnwenden(d) {
    if (rahmenVon(d.id)) { rahmenAnwenden(d); return; }
    var v = medienAlle()[d.id];
    if (!v) return;
    var timed = v.closest(".ts-video[data-ends-at]");
    if (timed) {
      timed.tsMediaManual = true;
      FRISTEN.forEach(function (f) { if (f.el === timed) clearTimeout(f.wecker); });
    }
    var action = d.action === "toggle" ? (v.paused ? "play" : "pause") : d.action;
    // Wer im Dunkeln selbst anhaelt, will es danach nicht wieder laufen sehen.
    if (action === "pause") gehaltene = gehaltene.filter(function (g) { return g !== v; });
    if (action === "seek" && isFinite(d.time) && isFinite(v.duration)) {
      try { var c = medienBereich(v); v.currentTime = Math.max(c.start, Math.min(c.end, d.time)); } catch (x) {}
    } else if (action === "pause") v.pause();
    else if (action === "play") {
      var c = medienBereich(v);
      if (c.end <= c.start) return;
      if (v.currentTime >= c.end || v.currentTime < c.start) v.currentTime = c.start;
      var p = v.play(); if (p && p.catch) p.catch(function () {});
    }
  }
  // Was nur dieses Pult zeigt, weil der Saal eingefroren woanders steht.
  function nurHier(id) {
    return ROLLE === "speaker" && !!EIS && !!rahmenVon(id) && !!partner() && MEDIEN_FERN !== null
      && !MEDIEN_FERN.some(function (m) { return m.id === id; });
  }
  function medienBefehl(d) {
    if (ROLLE === "speaker" && partner() && !nurHier(d.id)) { sende("medien", d); return; }
    if (ROLLE === "speaker" || !rahmenVon(d.id)) { medienAnwenden(d); return; }
    var m = medienHier().filter(function (x) { return x.id === d.id; })[0], p = rahmenPult(d.id);
    if (!m) return;
    var was = d.action === "toggle" ? (m.paused ? "play" : "pause") : d.action;
    // Wer im Dunkeln selbst anhaelt, will es danach nicht wieder laufen sehen.
    if (was === "pause" && rahmenGehalten.length) rahmenMerken(rahmenGehalten.filter(function (g) { return g.id !== d.id; }));
    if (was === "play" || was === "pause") ERWARTET[d.id] = { paused: was === "pause", t: Date.now() };
    if (p) sende("medien", { id: d.id, action: was, time: d.time, fuer: p.wer });
    else medienAnwenden({ id: d.id, action: was, time: d.time });
  }
  // Im Saal: sein Stand, und fuer einen am Pult gefuehrten Rahmen dessen Stand.
  // Am Pult: was der Saal meldet, dazu was nur hier zu sehen ist.
  function medienHier() {
    var l = medienStand();
    if (ROLLE === "speaker") {
      return partner() && MEDIEN_FERN !== null
        ? MEDIEN_FERN.concat(l.filter(function (m) { return nurHier(m.id); })) : l;
    }
    l = l.filter(function (m) { return !m.rahmen; });
    var eigene = rahmenStand();
    RAHMEN.forEach(function (f, i) {
      var id = "r" + i, p = youtubeVisible(f) && rahmenPult(id);
      var m = p ? p.stand : eigene.filter(function (x) { return x.id === id; })[0];
      if (!m) return;
      // Die Antwort des Rahmens braucht einen Weg hin und zurueck. Bis dahin
      // gilt, was ihm gesagt wurde, sonst hiesse schnelles `k` `k` zweimal Start.
      var e = ERWARTET[id];
      if (e && Date.now() - e.t < 600 && e.paused !== m.paused) m = Object.assign({}, m, { paused: e.paused });
      l.push(m);
    });
    return l;
  }
  function medienTaste(k) {
    var items = medienHier();
    if (ROLLE === "speaker" && partner()) {
      items = items.filter(function (m) { return nurHier(m.id); });
      // Decide against live playback in the stage, not a delayed status packet.
      if (!items.length) { sende("medientaste", { key: k }); return true; }
    }
    if (!items.length) return false;
    // Ob `k` anhaelt oder abspielt, entscheiden die Medien der FOLIE, und
    // einen Klang einer Taste haelt `k` hoechstens an, startet ihn aber nie.
    // Vorher galt fuer beide dieselbe Entscheidung -- gemessen auf dem
    // Rundgang (Folie 38): erst `a`, dann startete jedes `k`, das abspielte,
    // die Aufnahme der Folie UND das Horn der Taste, und jedes weitere `k`
    // wieder beide. Und wer `a` drueckt und dann `k`, will die Aufnahme
    // starten; das noch klingende Horn hiess bisher "es laeuft etwas", und
    // `k` hielt stattdessen an. Bei `j`/`l` bleibt ein Klang, wo er ist.
    var folie = items.filter(function (m) { return !m.klang; });
    var pause = folie.some(function (m) { return !m.paused; });
    items.forEach(function (m) {
      if (m.klang) {
        if (k === "k") medienBefehl({ id: m.id, action: "pause" });
        return;
      }
      medienBefehl(k === "k" ? { id: m.id, action: pause ? "pause" : "play" }
        : m.rahmen ? { id: m.id, action: k === "j" ? "zurueck" : "vor" }
        : { id: m.id, action: "seek", time: m.time + (k === "j" ? -10 : 10) });
    });
    return true;
  }
  // Alle Regler stehen im Blatt "Medien", solange es offen ist (`MEDIEN_ZEILE`).
  // Die Bildzeile traegt die drei Griffe, die man im Stehen braucht.
  function medienZeigen() {
    leisteMalen();
    if (!MEDIEN_ZEILE) return;
    var items = medienHier(), key = items.map(function (m) { return m.id; }).join(",");
    if (!items.length) { blattZu(); return; }
    if (key !== MEDIEN_KEY) {
      MEDIEN_KEY = key; MEDIEN_ZEILE.textContent = "";
      items.forEach(function (m) {
        var row = bau("div", "ts-sp-medium", MEDIEN_ZEILE);
        row.dataset.mediaId = m.id;
        bau("span", "", row).textContent = m.title;
        var button = knopfBauen(row, "spiel", "", function () {
          MEDIUM = m.id;
          var state = medienHier().find(function (x) { return x.id === m.id; });
          if (state) medienBefehl({ id: m.id, action: "toggle" });
        }, "ts-sp-taste");
        button.dataset.oft = "1";
        var slider = bau("input", "", row);
        slider.type = "range"; slider.min = "0"; slider.step = "0.1";
        slider.setAttribute("aria-label", m.title);
        var output = bau("output", "", row), seekTimer = 0;
        function preview() {
          var t = +slider.value, duration = +slider.max, start = +slider.min;
          slider.style.setProperty("--media-progress", (duration > start ? (t - start) / (duration - start) * 100 : 0) + "%");
          output.textContent = medienZahl({ rahmen: m.rahmen, duration: duration }, t);
        }
        function commit() {
          clearTimeout(seekTimer);
          slider.tsDragging = false;
          var pointer = slider.tsPointerId; slider.tsPointerId = null;
          if (pointer != null && slider.hasPointerCapture(pointer)) slider.releasePointerCapture(pointer);
          var pending = slider.tsSeek;
          if (!pending || pending.sentAt !== null || !slider.isConnected) return;
          pending.sentAt = Date.now();
          medienBefehl({ id: m.id, action: "seek", time: pending.time });
        }
        function pointerGeometry() {
          var r = slider.getBoundingClientRect();
          // The native thumb is 10 CSS px wide; its centre travels inside the track.
          var half = 5 * (slider.clientWidth ? r.width / slider.clientWidth : 1);
          return { left: r.left + half, width: Math.max(1, r.width - 2 * half),
            half: half, rtl: getComputedStyle(slider).direction === "rtl" };
        }
        function pointerValue(e) {
          var g = pointerGeometry(), min = +slider.min, max = +slider.max;
          var ratio = (e.clientX - (slider.tsGrab || 0) - g.left) / g.width;
          if (g.rtl) ratio = 1 - ratio;
          slider.value = String(min + Math.max(0, Math.min(1, ratio)) * (max - min));
          slider.tsSeek = { time: +slider.value, sentAt: null };
          preview();
        }
        slider.addEventListener("pointerdown", function (e) {
          if (e.button !== 0 || slider.disabled || slider.tsDragging) return;
          // Explicit capture steals Chromium's native thumb drag. Own the whole
          // gesture instead: pointer positions preview, release sends one seek.
          e.preventDefault(); slider.focus({ preventScroll: true });
          clearTimeout(seekTimer); slider.tsDragging = true; slider.tsPointerId = e.pointerId;
          var g = pointerGeometry(), ratio = (+slider.value - +slider.min) / (+slider.max - +slider.min);
          var centre = g.left + (g.rtl ? 1 - ratio : ratio) * g.width;
          slider.tsGrab = Math.abs(e.clientX - centre) <= g.half + 3 ? e.clientX - centre : 0;
          slider.setPointerCapture(e.pointerId);
          pointerValue(e);
        });
        slider.addEventListener("pointermove", function (e) {
          if (slider.tsPointerId === e.pointerId) { e.preventDefault(); pointerValue(e); }
        });
        slider.addEventListener("input", function () {
          slider.tsSeek = { time: +slider.value, sentAt: null };
          preview(); clearTimeout(seekTimer);
          // Pointer scrubbing previews locally and seeks once on release.
          // Keyboard/assistive input also works without pointer events.
          if (!slider.tsDragging) seekTimer = setTimeout(commit, 150);
        });
        slider.addEventListener("change", commit);
        slider.addEventListener("pointerup", function (e) {
          if (slider.tsPointerId !== e.pointerId) return;
          pointerValue(e); commit();
        });
        slider.addEventListener("blur", commit);
        slider.addEventListener("pointercancel", function () {
          clearTimeout(seekTimer); slider.tsDragging = false; slider.tsPointerId = null; slider.tsSeek = null;
          medienZeigen();
        });
      });
    }
    items.forEach(function (m) {
      var row = MEDIEN_ZEILE.querySelector('[data-media-id="' + m.id + '"]');
      if (!row) return;
      var button = row.querySelector("button"), slider = row.querySelector("input");
      if (row.firstChild.textContent !== m.title) {
        row.firstChild.textContent = m.title; slider.setAttribute("aria-label", m.title);
      }
      row.dataset.status = m.status ? "1" : "0";
      button.disabled = !!m.failed;
      if (button.dataset.zeichen !== String(m.paused)) {
        button.dataset.zeichen = String(m.paused);
        button.replaceChild(wzBild(null, m.paused ? "spiel" : "pause"), button.firstChild);
      }
      button.setAttribute("aria-label", pw(m.paused ? "play" : "pause"));
      var pending = slider.tsSeek;
      if (pending && pending.sentAt !== null && !slider.tsDragging
          && (Math.abs(m.time - pending.time) < 1 || Date.now() - pending.sentAt > 5000)) {
        slider.tsSeek = null; pending = null;
      }
      var shownTime = pending ? pending.time : m.time;
      slider.style.setProperty("--media-progress", (m.duration > (m.start || 0) ? Math.min(100, Math.max(0, (shownTime - (m.start || 0)) / (m.duration - (m.start || 0)) * 100)) : 0) + "%");
      // Ein Rahmen zaehlt Schritte. Kennt er sein Ende nicht, hat er keine Leiste.
      slider.step = m.rahmen ? "1" : "0.1";
      slider.hidden = !!m.rahmen && !m.duration;
      slider.min = String(m.start || 0); slider.max = String(m.duration); slider.disabled = !(m.duration > (m.start || 0));
      if (!slider.tsDragging) slider.value = String(shownTime);
      row.querySelector("output").textContent = m.status || medienZahl(m, shownTime);
    });
  }
  function medienZahl(m, t) {
    if (!m.rahmen) return zeitText(t) + " / " + zeitText(m.duration);
    return Math.round(t) + (m.duration ? " / " + Math.round(m.duration) : "");
  }
  function zeitText(t) { return Math.floor(t / 60) + ":" + ("0" + Math.floor(t % 60)).slice(-2); }
  function audioTick() {
    document.querySelectorAll(".ts-audio audio").forEach(function (a) {
      var visible = youtubeVisible(a);
      if (!visible || ROLLE === "speaker") a.pause();
      else if (!a.tsVisible && a.parentNode.dataset.autoplay === "1"
               && !saalDunkel()) {
        var p = a.play(); if (p && p.catch) p.catch(function () {});
      }
      // Im Dunkeln aufgedeckt gilt als noch nicht gesehen: sonst waere der
      // Start verpasst, und nach dem Hellschalten bliebe es stumm.
      a.tsVisible = visible && (a.tsVisible || !saalDunkel());
    });
  }
  setInterval(function () {
    audioTick();
    youtubeTick();
    if (ROLLE !== "speaker") medienSagen();
    else { rahmenSagen(); medienZeigen(); }
  }, 300);

  var ticking = [];
  // Gerufen wird das bei JEDEM Schritt, von selbst starten soll ein Video aber
  // nur einmal: wenn es zu sehen kommt. `tsLief` haelt das fest. Ohne den
  // Merker lief ein beendetes oder mit `k` angehaltenes Video beim naechsten
  // Punkt der Folie wieder an, und eines mit spaeterem `at` lief schon
  // verdeckt ab.
  function mediaOn(i) {
    rahmenAnhalten(i);
    SLIDES[i].querySelectorAll(".ts-video").forEach(function (w) {
      var v = w.querySelector("video");
      if (!v) return;
      if (w.dataset.on !== "1") {
        w.tsLief = 0;
        if (!v.paused) v.pause();
        // Ein Fristvideo wird beim naechsten Aufdecken neu gestellt.
        FRISTEN.forEach(function (f) {
          if (f.el !== w) return;
          clearTimeout(f.wecker);
          f.gestellt = 0;
          delete w.tsMediaManual;
        });
      }
      if (w.dataset.autoplay === "0") return;
      // Ein Video mit Frist wird nicht blind gestartet, sondern gestellt --
      // und erst, wenn es auch zu sehen ist. Dieselbe Bauart wie beim
      // Daumenkino, das seine Uhr ebenfalls erst beim Aufdecken startet:
      // `mediaOn` laeuft beim Folieneintritt, und ein `video(at: "3-")` ist
      // da noch verdeckt. Jeder Wiedereintritt rechnet neu -- `mediaOff`
      // spult nicht zurueck, und die Frist ist inzwischen naeher.
      if (w.dataset.endsAt) {
        for (var q = 0; q < FRISTEN.length; q++) if (FRISTEN[q].el === w) return;
        FRISTEN.push({ el: w, gestellt: 0, wecker: 0 });
        return;
      }
      if (w.dataset.on !== "1" || w.tsLief || saalDunkel()) return;
      w.tsLief = 1;
      if (v.paused) {
        var p = v.play();
        // Ton ohne vorherigen Handgriff lehnt der Browser ab, etwa gleich nach
        // dem Laden. Dann lief das Video nicht, und der naechste Tastendruck
        // versucht es noch einmal.
        if (p && p.catch) p.catch(function (e) {
          if (e && e.name === "NotAllowedError") w.tsLief = 0;
        });
      }
    });
    // Aufgenommen, aber noch nicht gestartet: `t0` bleibt leer, bis das
    // Daumenkino wirklich zu sehen ist. Wer es hier stempelte, ließe die Uhr
    // beim *Folieneintritt* loslaufen, und ein `flipbook(at: "3-")` wäre
    // abgelaufen, bevor es aufgedeckt wird -- gemessen: Bild 23 von 24 im
    // Augenblick des Aufdeckens.
    SLIDES[i].querySelectorAll(".ts-flipbook").forEach(function (fb) {
      for (var k = 0; k < ticking.length; k++) if (ticking[k].el === fb) return;
      ticking.push({ el: fb, t0: null, letztes: -1 });
    });
  }
  function mediaOff(i) {
    rahmenAnhalten(i, true);
    SLIDES[i].querySelectorAll("video,audio,iframe[data-ts-youtube]").forEach(function (v) { v.pause(); });
    SLIDES[i].querySelectorAll(".ts-video").forEach(function (w) { w.tsLief = 0; });
    // Und was das Schwarz angehalten hat, gehoert zu dieser Folie: beim
    // Hellschalten liefe es sonst ungesehen weiter, mit Ton.
    gehaltene = gehaltene.filter(function (v) { return !SLIDES[i].contains(v); });
    FRISTEN = FRISTEN.filter(function (f) {
      if (!SLIDES[i].contains(f.el)) return true;
      if (f.wecker) clearTimeout(f.wecker);
      delete f.el.tsMediaManual;
      return false;
    });
    ticking = ticking.filter(function (t) { return !SLIDES[i].contains(t.el); });
    // Ein Zug, den niemand mehr sieht, laeuft nicht weiter. Wo die Szene beim
    // Abbruch stehenbleibt, ist gleich: der Rueckweg auf diese Folie ist ein
    // Folienwechsel und stellt sie ohnehin.
    SLIDES[i].querySelectorAll(".ts-scene").forEach(szeneAus);
  }

  // ── Szene ─────────────────────────────────────────────────────────────────
  //
  // Dieselben Bilder wie beim Daumenkino, derselbe Stapel im Markup -- nur
  // schaltet hier nicht die Uhr weiter, sondern der Tastendruck. Das Deck hat
  // Typst eine Reihe von Bildern setzen lassen, in der Halt k auf Bild
  // k * (tween + 1) liegt; ein Schritt zieht den Bildzeiger von einem Halt zum
  // naechsten und faehrt dabei dieselbe Kurve wie ein `anim` daneben.
  //
  // Warum der Takt eine echte Web-Animation ist und an `document.body` haengt,
  // steht bei `szeneZiehen`.
  var ZUEGE = [];

  // Welcher Halt auf einem Schritt gilt, und welches Bild dazu gehoert.
  function szeneHalt(el, schritt) {
    var halte = +el.dataset.stops || 1, ab = +el.dataset.from || 1;
    return Math.max(0, Math.min(halte - 1, schritt - ab));
  }
  function szeneRahmen(el, schritt) {
    return szeneHalt(el, schritt) * ((+el.dataset.tween || 0) + 1);
  }

  function szeneBild(el, i) {
    var k = el.querySelectorAll(".ts-frame");
    if (!k.length) return;
    i = Math.max(0, Math.min(k.length - 1, i));
    if (el.tsBild === i) return;
    el.tsBild = i;
    for (var j = 0; j < k.length; j++) {
      if (j === i) k[j].dataset.on = "1"; else delete k[j].dataset.on;
    }
  }

  function szeneAus(el) {
    if (!el.tsZug) return;
    try { el.tsZug.cancel(); } catch (e) {}
    el.tsZug = null;
  }

  // Die Szene an den Halt ziehen, der auf diesem Schritt gilt.
  //
  // `sofort` heisst stellen statt ziehen: beim Betreten einer Folie und bei
  // einem Sprung in den Vortrag hinein gibt es keinen Weg, den jemand gesehen
  // haette, und die Szene hat am Ziel zu stehen. Dasselbe gilt unter
  // "Bewegung reduzieren" -- was dort wegfaellt, ist genau der Weg, und die
  // Halte selbst sind kein Weg, sondern der Inhalt.
  function szeneZiehen(el, schritt, sofort) {
    var bis = szeneRahmen(el, schritt);
    var von = el.tsBild == null ? bis : el.tsBild;
    szeneAus(el);
    if (sofort || wenigerBewegung() || von === bis) { szeneBild(el, bis); return; }
    var d = +el.dataset.pull || CFG.duration;
    // Der Takt ist eine gewoehnliche Web-Animation ohne eine einzige
    // Eigenschaft darin, und sie haengt am Rumpf des Dokuments. Beides mit
    // Grund. Am Sprite selbst risse `clearAnims` sie beim naechsten Auftritt
    // mit weg. Und ein eigener Zeitgeber -- ein Zaehler in `beat` etwa -- waere
    // fuer `pruef.ruhig()` unsichtbar: ein Prueflauf maesse dann mitten im Zug
    // und haette zwei Laeufe, die sich nie einig sind. So wartet er auf den
    // Zug wie auf jede andere Bewegung, und `--tempo` greift ohne Zutun.
    var a = document.body.animate([{ offset: 0 }, { offset: 1 }],
                                  { duration: d, easing: "linear" });
    el.tsZug = a;
    ZUEGE.push({ el: el, a: a, von: von, bis: bis,
                 d: a.effect.getTiming().duration || d });
  }

  // Die laufenden Zuege, ein Bild weiter. Steht im Takt des Daumenkinos, weil
  // beide dasselbe tun: aus einer Zeit ein Bild machen.
  function szenenTakt() {
    for (var z = ZUEGE.length - 1; z >= 0; z--) {
      var g = ZUEGE[z];
      if (g.el.tsZug !== g.a) { ZUEGE.splice(z, 1); continue; }
      var lz = g.a.currentTime;
      var u = (lz == null || !(g.d > 0)) ? 1 : Math.min(1, lz / g.d);
      szeneBild(g.el, Math.round(g.von + (g.bis - g.von) * kurve(u)));
      if (u >= 1) { g.el.tsZug = null; ZUEGE.splice(z, 1); }
    }
  }

  // Vor dem ersten `goto`: jede Szene steht auf ihrem ersten Halt. Ohne das
  // traegt keines ihrer Bilder `data-on`, und eine Szene auf einer nie
  // betretenen Folie waere in der Sprechervorschau ein leerer Kasten.
  document.querySelectorAll(".ts-scene").forEach(function (el) { szeneBild(el, 0); });
  // `null` is the wall clock, a number is a pinned time in milliseconds. A
  // flipbook otherwise shows whatever frame the machine happened to reach, and
  // two runs of the same deck never agree on it.
  // ── Die Vollbilduhr ───────────────────────────────────────────────────────
  //
  // Eine Uhr, die die Klasse sieht: schwarz von Rand zu Rand, `mm:ss`. Sie legt
  // sich nicht ueber die Folie, sie tritt an ihre Stelle -- der Zwilling von
  // `b schwarz`, nur mit etwas darauf.
  //
  // KEINE WEB-ANIMATION. Die billige Bauart waere ein `element.animate()` ueber
  // die ganze Dauer, nichts je Bild. Gemessen und verworfen: `pruef.ruhig()`
  // wartet auf jede laufende Animation, und ein Band ueber 300 s liess jeden
  // `ruhig(4000)` in die Frist laufen, 4143 ms statt 19. Der Decklauf ruft ihn
  // auf jedem Schritt. Umgekehrt zu `scene`, deren Takt eine Web-Animation
  // *ist*, damit `ruhig()` darauf warten kann -- und der Unterschied ist der
  // Sache nach da: eine Szene ist ein begrenzter Uebergang, auf den der Lauf
  // warten muss, eine Uhr ein Dauerzustand, auf den er nie warten darf.
  //
  // ZWEI ZEITBASEN. Buehnenzeit ist `current` aus `beat`, dieselbe, die
  // `pruef.uhr()` festnagelt; alles Gezeichnete rechnet darin, und nur deshalb
  // ist die Uhr im Prueflauf beobachtbar. Die Sprecheruhr im Kopf liest
  // `Date.now() - UHR_START` und ist es deshalb nicht. Die Wanduhr kommt hier
  // an einer einzigen Stelle vor: die Frist in `sichtMerken`, weil Buehnenzeit
  // kein Neuladen ueberlebt. Dort beruehren sie sich und sonst nirgends.
  var UHR = null;
  var UHR_LAUF = 0;          // laufende Nummer, damit ein wiederholtes
                             // `sicht` die Uhr nicht neu stempelt
  var UHR_DECKEL = 1800;     // 30 Minuten. `+2:47:13` sagt niemandem etwas.

  // Die Signalfarbe des Decks, das einzige Stueck Palette, das die Laufzeit
  // kennt. Ueber die fuenf mitgelieferten Paletten misst sie gegen Schwarz
  // zwischen 3,66 (mono) und 6,16 (light), ueberall ueber den 3,0 des Vertrags.
  if (CFG.accent) {
    document.documentElement.style.setProperty("--ts-clock-over", CFG.accent);
  }

  // Die Farbe der cue-Ziffer. Sie hing eine Zeit lang am Akzent des Decks --
  // gut gemeint, aber die Ziffer ist keine Zier: sie ist eine Marke, die man
  // im Vorbeisehen lesen koennen muss, und ein Deck darf sie nicht schlechter
  // machen. Deshalb feste Farben, und zwar die deutlichsten, die es gibt:
  // weiss auf fast schwarz, 18,08. Dazu ein weisser Ring, damit der schwarze
  // Kern auch auf einer dunklen Folie eine Kante hat -- 18,88 gegen ein
  // typisches Folienschwarz. So liest sie sich auf jedem Grund.
  var AD_FLAECHE = "#14161c", AD_SATZ = "#ffffff";

  var UHR_KNOTEN = document.getElementById("ts-clock");
  var UHR_WIRT = UHR_KNOTEN && UHR_KNOTEN.parentNode;
  var UHR_WORT = UHR_KNOTEN && UHR_KNOTEN.querySelector(".ts-clock-word");
  var UHR_ZAHL = UHR_KNOTEN && UHR_KNOTEN.querySelector(".ts-clock-num");

  function uhrZwei(z) { return (z < 10 ? "0" : "") + z; }

  // `mm:ss`, und die Vorzeichenspalte ist von Anfang an freigehalten: ein
  // Leerzeichen ist in einer Monospace so breit wie das `+`, also springen die
  // Ziffern beim Umschlag nicht seitwaerts. Erstes von drei Signalen der
  // Ueberzeit -- die anderen sind das Wort und die Farbe, und ein viertes gibt
  // es nicht: kein Blinken, kein Ton.
  function uhrText(sek, drueber, spalte) {
    var s = Math.max(0, sek);
    // Zweistellig, auch unter zehn Minuten. Sonst wechselt die Zeichenzahl
    // beim Sprung von 10:00 auf 9:59, und ein Kasten, der sich nach seinem
    // Inhalt richtet, zuckt in dem Augenblick -- in der angehefteten Uhr war
    // genau das zu sehen: die Ziffern standen nicht mittig in ihrem Rahmen.
    // Die Vollbilduhr haelt eine Spalte fuer das Vorzeichen frei: dort sind
    // die Ziffern riesig, und ein Sprung um eine Zeichenbreite faellt aus der
    // letzten Reihe auf. Die angeheftete Uhr haelt sie *nicht* frei -- ihr
    // Kasten misst sich an seinem Inhalt, und eine leere Spalte darin ist
    // nichts als eine Kante Luft auf einer Seite.
    // Die Spalte steht auf *beiden* Seiten. Nur links reserviert schiebt sie
    // die Ziffern nach rechts aus der Mitte -- die Zeile ist mittig gesetzt,
    // und das Vorzeichen zaehlt beim Zentrieren mit. Mit einer gleich breiten
    // Spalte rechts stehen die Ziffern in der Mitte der Buehne, im Lauf wie in
    // der Ueberzeit, und sie ruecken beim Umschlag um kein Haar.
    if (spalte === false) {
      return (drueber ? "+" : "") + uhrZwei(Math.floor(s / 60)) + ":"
             + uhrZwei(s % 60);
    }
    return (drueber ? "+" : " ") + uhrZwei(Math.floor(s / 60)) + ":"
           + uhrZwei(s % 60) + " ";
  }

  // Wie grob die Uhr gelesen wird. Ein Sekundentakt ist im Raum unruhig: die
  // Zahl springt, waehrend die Klasse arbeitet, und zieht dabei jedes Mal den
  // Blick von der Aufgabe weg. `room: (clock: (step: 5))` laesst sie nur alle
  // fuenf Sekunden springen. Vorgabe ist 1, also sieht jedes Deck, das nichts
  // sagt, aus wie zuvor.
  //
  // Die letzte Stufe zaehlt trotzdem einzeln herunter. Ein Raster bis zur Null
  // hinunter zeigte volle fuenf Sekunden lang 00:00, waehrend noch Zeit
  // uebrig ist -- die Klasse hoerte auf zu arbeiten, bevor sie muss. Also Ruhe
  // in der Mitte und Genauigkeit am Schluss: ... 00:15, 00:10, 00:05, 00:04,
  // 00:03, 00:02, 00:01, 00:00.
  //
  // In der Ueberzeit gilt die Ausnahme nicht: dort ist die Zahl ohnehin nur
  // noch ein Mass dafuer, wie weit man drueber ist, und sie soll ruhig sein.
  var UHR_SCHRITT = Math.max(1, Math.round(+(CFG.room || {}).clockStep || 1));
  var UHR_TASTEN = (CFG.room || {}).clockKeys !== false;
  function uhrRaster(sek, drueber) {
    if (UHR_SCHRITT <= 1) return sek;
    if (drueber) return Math.floor(sek / UHR_SCHRITT) * UHR_SCHRITT;
    if (sek < UHR_SCHRITT) return Math.ceil(sek);
    return Math.ceil(sek / UHR_SCHRITT) * UHR_SCHRITT;
  }

  // Both windows use the same display calculation. Coarse countdowns round
  // the remaining time UP, keeping 5:00 until a full five seconds elapsed.
  // Preserve fractions until after quantization: flooring 295.001 first
  // would show 4:55 just before the five-second boundary. Overtime counts
  // completed intervals; the final countdown interval counts whole seconds.
  function uhrZeig(rest, dauer) {
    var drueber = rest < 0;
    var sek = drueber ? Math.min(-rest, Math.min(dauer, UHR_DECKEL)) : rest;
    // Keep the established one-second display when no coarse step is set.
    if (UHR_SCHRITT <= 1) sek = drueber ? Math.ceil(sek) : Math.floor(sek);
    var gerastert = uhrRaster(Math.max(0, sek), drueber);
    return drueber ? gerastert : Math.min(dauer, gerastert);
  }

  // Ein Bild der Uhr, in Buehnenzeit. Steht unmittelbar hinter der Zeile, die
  // die Pruefuhr einsetzt, und liest nichts als `current`.
  function uhrTakt(current) {
    if (!UHR) return;
    // Der Stempel steht in derselben Zeit, in der abgelesen wird -- derselbe
    // Griff wie beim Daumenkino. `vor` ist, was vor ihm schon verstrichen war:
    // frisch 0, nach einem Neuladen die Strecke aus der Wanduhr-Frist.
    if (UHR.t0 === null) UHR.t0 = current;
    var rest = UHR.dauer - (UHR.vor + (current - UHR.t0) / 1000);
    // Only a live crossing rings. Restoring an already expired timer is silent.
    if (!UHR.geklingelt && UHR.rest !== null && UHR.rest > 0 && rest <= 0) {
      UHR.geklingelt = true;
      var signal = document.getElementById("ts-clock-sound");
      if (signal && ROLLE !== "speaker") {
        try {
          signal.currentTime = 0;
          var ton = signal.play();
          if (ton && ton.catch) ton.catch(function () {
            merke("Ton", "Timer sound blocked or unavailable: " + signal.getAttribute("src"));
          });
        } catch (e) { merke("Ton", "Timer sound unavailable."); }
      }
    }
    UHR.rest = rest;
    var drueber = rest < 0;
    // Gedeckelt bei der Dauer, hoechstens eine halbe Stunde. Danach steht sie
    // still: eine Zahl, die weiterwaechst, sagt nach einer Weile nichts mehr.
    var txt = uhrText(uhrZeig(rest, UHR.dauer), drueber,
                      UHR_KNOTEN && UHR_KNOTEN.dataset.art !== "fest");
    // Der Umschlag in die Ueberzeit haengt an einer eigenen Flanke und nicht
    // mehr am Text. Dass er bisher nie durchfiel, war Zufall: `uhrText` setzt
    // das `+` in eine sonst leere Spalte, also aenderte sich der Text im selben
    // Augenblick ohnehin. Ein grobes Raster ebnet das ein -- die Wand bliebe in
    // der Ueberzeit gruen. Vor der Textschranke, denn Farbe und Wort sind das
    // Ereignis und nicht die Ziffer.
    if (UHR.drueber !== drueber) {
      UHR.drueber = drueber;
      // Das Wort war vorher nicht da; sein Erscheinen ist das Ereignis.
      if (UHR_WORT) UHR_WORT.textContent = drueber ? wort("over", "over") : "";
      if (drueber) document.documentElement.dataset.tsClockOver = "1";
      else delete document.documentElement.dataset.tsClockOver;
    }
    if (txt === UHR.letztes) return;
    UHR.letztes = txt;
    if (UHR_ZAHL) UHR_ZAHL.textContent = txt;
  }

  // Wechselt die Uhr die Art -- Wanduhr gegen festgenagelt --, ist der alte
  // Stempel in der neuen Zeit eine beliebige Zahl, genau wie beim Daumenkino.
  // Was verstrichen war, rettet sich nach `vor`.
  function uhrZeitwechsel() {
    if (!UHR) return;
    UHR.vor = UHR.dauer - (UHR.rest == null ? UHR.dauer : UHR.rest);
    UHR.t0 = null;
    UHR.letztes = null;
  }

  // Die Uhr stellen. `sek` ist die ganze Dauer, `vor` das davon schon
  // Gelaufene -- nur beim Wiederherstellen von null verschieden. In der
  // Sprecheransicht tut das nichts: dort liegt die Sprecherbox darueber, und
  // eine zweite grosse Uhr dahinter waere ein zweiter Ort, der stimmen muss.
  // `eigen` heisst: dieses Fenster fuehrt die Uhr selbst, es gibt kein Pult,
  // das sie ihm schickt. Daran haengen drei Stellen -- die Wache raeumt sie
  // nicht ab, `sichtLoesen` laesst sie stehen, und `0` beendet nur sie.
  function uhrStellen(sek, lauf, vor, eigen) {
    if (ROLLE === "speaker") return;
    uhrTonAus();
    var d = Math.max(1, Math.round(+sek || 0));
    uhrOrt("voll");
    UHR = { dauer: d, vor: Math.max(0, +vor || 0), t0: null, rest: null,
            lauf: lauf == null ? ++UHR_LAUF : lauf, letztes: null,
            geklingelt: (+vor || 0) >= d, drueber: null, eigen: eigen ? 1 : 0 };
    document.documentElement.dataset.tsClock = "1";
    sichtMerken();
  }
  // Wo die angeheftete Uhr steht und wie gross sie ist. Bruchteile der
  // Buehne, keine Pixel: die Buehne ist in beiden Fenstern verschieden gross,
  // und die Uhr soll in beiden an derselben Stelle der Folie stehen.
  function uhrOrt(art, x, y, s) {
    if (!UHR_KNOTEN) return;
    UHR_KNOTEN.tsOrt = { art: art, x: x, y: y, s: s };
    var fest = art === "fest";
    UHR_KNOTEN.dataset.art = fest ? "fest" : "voll";
    if (!fest) {
      if (UHR_WIRT && UHR_KNOTEN.parentNode !== UHR_WIRT) UHR_WIRT.appendChild(UHR_KNOTEN);
      UHR_KNOTEN.style.left = UHR_KNOTEN.style.top = UHR_KNOTEN.style.width = "";
      if (UHR_ZAHL) UHR_ZAHL.style.fontSize = "";
      if (UHR_WORT) UHR_WORT.style.fontSize = "";
      return;
    }
    var b = B ? B.getBoundingClientRect() : null;
    if (!b || !b.width) return;
    // Anchor inside the stage: background windows may defer resize events,
    // while CSS has already moved the stage. Percentages follow immediately.
    if (UHR_KNOTEN.parentNode !== B) B.appendChild(UHR_KNOTEN);
    B.style.containerType = "inline-size";
    UHR_KNOTEN.style.left = ((+x || 0) * 100) + "%";
    UHR_KNOTEN.style.top = ((+y || 0) * 100) + "%";
    // Keine Breite von hier. Die Ziffern stehen in einer Schrift mit festen
    // Zeichenbreiten -- der Kasten weiss selbst, wie breit er sein muss, und
    // jede Zahl, die man ihm vorgibt, kann nur falsch sein. Vorgegeben war
    // ein Viertel der Buehne, und das war zu viel: die Ziffern standen mit
    // Luft daneben, statt in ihrem Rahmen zu sitzen.
    // Und die Ziffern messen sich an der *Buehne*, nicht am Fenster. Mit
    // `vh`/`vw` war die Uhr im Sprecherfenster viel zu gross fuer ihre kleine
    // Buehne: der Kasten folgte der Folie, die Schrift dem Fenster, und
    // dieselbe Uhr sah in beiden Fenstern verschieden aus.
    // Der Faktor greift an der Schrift und nicht an einer Breite: der Kasten
    // richtet sich nach seinen Ziffern, und die Ziffern nach der Buehne. So
    // bleibt die Uhr in beiden Fenstern gleich gross, gleich wie gross das
    // Fenster ist.
    var f = +s > 0 ? +s : 1;
    if (UHR_ZAHL) UHR_ZAHL.style.fontSize = (5.2 * f) + "cqw";
    if (UHR_WORT) UHR_WORT.style.fontSize = (1.4 * f) + "cqw";
  }

  function uhrTonAus() {
    var a = document.getElementById("ts-clock-sound");
    if (a) { a.pause(); try { a.currentTime = 0; } catch (e) {} }
  }
  function uhrAus() {
    uhrTonAus();
    if (!UHR) return;
    UHR = null;
    delete document.documentElement.dataset.tsClock;
    delete document.documentElement.dataset.tsClockOver;
    if (UHR_ZAHL) UHR_ZAHL.textContent = "";
    if (UHR_WORT) UHR_WORT.textContent = "";
    if (UHR_KNOTEN) { uhrOrt("voll"); delete UHR_KNOTEN.dataset.art; }
    sichtMerken();
  }
  // Die Dauer nachziehen, waehrend sie laeuft: es waechst die Dauer, nicht der
  // Stempel. Absolut und nicht als Zuwachs, damit eine Nachricht, die zweimal
  // ankommt, nichts anrichtet -- die Sprecheransicht rechnet, die Buehne
  // zeichnet.
  function uhrDauer(sek) {
    if (!UHR) return;
    var neu = Math.max(1, Math.round(+sek || 0));
    var rest = UHR.rest == null ? null : UHR.rest + neu - UHR.dauer;
    UHR.dauer = neu;
    // Nach dem Verlaengern liegt der Ablauf wieder voraus, und er soll wieder
    // klingeln. Nur dann: wer unter null kuerzt, laesst `uhrTakt` die Flanke
    // sehen wie bisher.
    if (rest == null ? neu > UHR.vor : rest > 0) {
      UHR.geklingelt = false;
      if (rest != null) UHR.rest = rest;
    }
    UHR.letztes = null;
    sichtMerken();
  }
  // Was die Uhr zeigt. Fuer die Lagezeile drueben und fuer die Pruefflaeche.
  function uhrStand() {
    if (!UHR) return null;
    var rest = UHR.rest == null ? UHR.dauer - UHR.vor : UHR.rest;
    return { mode: (UHR_KNOTEN && UHR_KNOTEN.dataset.art === "fest")
                     ? "pinned" : "full",
             duration: UHR.dauer, lauf: UHR.lauf,
             remaining: Math.round(rest * 1000) / 1000,
             over: rest < 0,
             text: (UHR.letztes
                     || uhrText(uhrZeig(Math.max(0, rest), UHR.dauer), false)).trim() };
  }

  // ── Die Ziffern stellen die Klassenuhr ────────────────────────────────────
  //
  // `3` sind drei Minuten, `0` beendet sie. Fuer die Frage am Stundenanfang
  // und fuer das Gespraech zu zweit: die Hand liegt ohnehin auf der Tastatur,
  // und eine Zahl ist kuerzer als `t`, Feld, Zahl, Enter.
  //
  // Ausdruecklich die ANGEHEFTETE Uhr und nicht das Vollbild. Die Frage muss
  // stehen bleiben, waehrend die Zeit laeuft, und Blaettern beendet die
  // angeheftete nicht -- das Vollbild deckt den Saal zu und gehoert der Pause,
  // nicht der Aufgabe. `t` und `⇧t` bleiben, was sie sind.
  //
  // Zwei Rollen, zwei Wege. Am Pult rechnet sie nur und schickt, so wie `t`:
  // gezaehlt wird drueben. Ohne zweites Fenster -- ein Rechner am Beamer, der
  // Regelfall im Klassenzimmer -- fuehrt die Buehne sie selbst. Steht spaeter
  // doch eine Sprecheransicht auf, uebernimmt sie die Uhr ueber `uhrArt` in
  // der Begruessung und im Abgleich, mit derselben Laufnummer; von da an ist
  // sie nicht mehr eigen und der gewoehnliche Weg gilt.
  function uhrZiffer(n) {
    if (!UHR_TASTEN || SPV.clock === false) return false;
    if (ROLLE === "speaker") {
      if (n === 0) return uhrSaalAus();
      uhrStarten(n, "fest");
      return true;
    }
    // Steht ein Pult daneben, fuehrt es die Uhr, und hier wird nur gewuenscht.
    // Zwei Fenster, die dieselbe Pause zaehlen, gehen frueher oder spaeter
    // auseinander -- und ohne diese Zeile haette die `0` hier gar keine
    // Wirkung mehr, sobald das Pult die Uhr einmal uebernommen hat: sie
    // beendet ausdruecklich nur eine eigene.
    if (sende("uhrziffer", { min: n })) return true;
    // `0` beendet nur eine Uhr, die dieses Fenster fuehrt. Eine vom Pult
    // gefuehrte hier abzuraeumen brachte sie beim naechsten Schlag zurueck --
    // und zwar mit `vor: 0`, also mitten in der Gruppenarbeit an ihren Anfang.
    if (n === 0) {
      if (!UHR || !UHR.eigen) return false;
      uhrAus();
      return true;
    }
    uhrStellen(n * 60, null, 0, 1);
    uhrOrt("fest", SAAL_X, SAAL_Y, SAAL_S);
    sichtMerken();   // jetzt erst steht fest, dass sie angeheftet ist und wo
    return true;
  }

  // ── Ein Klang auf einer Taste ─────────────────────────────────────────────
  //
  // Das Deck sagt, welche Taste welchen Klang spielt -- `room: (sounds: (a:
  // "airhorn.mp3"))` --, die Laufzeit bringt keinen mit. Ein mitgeliefertes
  // Geraeusch waere die Aufnahme eines anderen, und die gehoert nicht in ein
  // Paket, das unter MIT steht.
  //
  // Gehoert wird im SAAL und nur dort. Am Pult sitzt der Vortragende vor dem
  // Geraet, im Raum steht die Anlage; zweimal zu hoeren ist der Ton nie.
  // Getragen wird das von der Rollenschranke in `klangSpielen` und nicht vom
  // Stummschalten beim Aufbau: jenes laeuft ein einziges Mal und ist eine
  // Momentaufnahme.
  var KLANG = null, KLANG_ZULETZT = "", KLANG_MAL = 0;
  function klangTabelle() {
    if (KLANG) return KLANG;
    KLANG = {};
    var knoten = document.querySelectorAll("audio.ts-sound");
    for (var i = 0; i < knoten.length; i++) {
      (function (a) {
        var k = a.dataset.key;
        if (!k) return;
        KLANG[k] = a;
        // Eine fehlende Datei meldet sich sonst genau dann, wenn sie gebraucht
        // wird, und zwar lautlos: bei einem Bild sieht man ein Standbild, bei
        // einem Ton gar nichts.
        a.addEventListener("error", function () {
          merke("Ton", "Datei nicht ladbar: " + a.getAttribute("src"));
        }, { once: true });
      })(knoten[i]);
    }
    return KLANG;
  }
  function klangSpielen(k) {
    var tab = klangTabelle();
    if (!k || !tab[k]) return false;
    // Am Pult nur schicken, und ueber eine eigene Nachrichtenart. Der
    // Zustandskanal `sicht` faehrt jede Sekunde und die Begruessung wiederholt
    // ihn -- ein "spiel jetzt" darin gongte bei jedem Wiederanmelden, jedem
    // Neuladen und jedem Fensterwechsel, in einer stillen Klasse dreimal
    // hintereinander.
    if (ROLLE === "speaker") { sende("klang", { klang: k }); return true; }
    var a = tab[k];
    KLANG_ZULETZT = k; KLANG_MAL++;
    try { a.currentTime = 0; } catch (x) {}
    // Der Tastendruck ist selbst die Geste, auf die der Browser wartet -- das
    // ist der Unterschied zu einem Video, das ohne eine solche anlaufen soll.
    var lauf = a.play();
    if (lauf && lauf.catch) lauf.catch(function () {});
    return true;
  }

  var PRUEFUHR = null;
  function beat(current) {
    if (PRUEFUHR !== null) current = PRUEFUHR;
    uhrTakt(current);
    for (var k = 0; k < ticking.length; k++) {
      var t = ticking[k];
      var n = +t.el.dataset.frames, fps = +t.el.dataset.fps || 30;
      if (!n) continue;
      // Wann die Uhr eines Daumenkinos zu laufen beginnt: wenn es zu sehen
      // ist, nicht wenn seine Folie kommt. Ein `flipbook(at: "3-")` liegt auf
      // den ersten beiden Schritten still und faengt beim Aufdecken bei null
      // an; wird es wieder zugedeckt, faengt es beim naechsten Mal von vorn
      // an, denn wer zurueckblaettert, will es noch einmal sehen.
      //
      // Verborgen steht Bild 0 da, und das ist zweifach das richtige: es ist
      // das Bild, das Typst in den Kasten gesetzt hat, bevor irgendeine Uhr
      // lief, und es ist das Bild, das auf Papier steht.
      var sichtbar = t.el.dataset.on === "1";
      if (!sichtbar) t.t0 = null;
      else if (t.t0 === null) t.t0 = current;
      var i;
      if (t.t0 === null) {
        i = 0;
      } else if (wenigerBewegung()) {
        // Frozen on one frame. A looping flipbook is the loudest thing this
        // package can put on a slide: it runs from the moment the slide
        // comes up until the moment it goes, and it pulls the eye the whole
        // while, including while someone is talking beside it.
        //
        // Which frame it freezes on is not a matter of taste. A flipbook
        // that does not loop plays once and comes to rest on its last frame,
        // and that resting frame is its finished state; it stays the
        // finished state, only the way there falls away. One that loops or
        // ping-pongs has no rest to come to, and there frame 0 is the right
        // answer twice over: it is the frame Typst put in the box before any
        // clock started, and it is the frame the handout shows on paper.
        //
        // `pingpong` beats `loop` here, exactly as it does below.
        i = (t.el.dataset.pingpong !== "1" && t.el.dataset.loop === "0")
          ? n - 1 : 0;
      } else {
        // Der Startstempel geht immer ein, auch bei festgenagelter Uhr. Er
        // kuerzte sich sonst heraus -- und genau die Groesse, um die es geht,
        // faellt beim Messen weg: mit `t0 = 0` zeigte ein Daumenkino unter der
        // Pruefuhr auf jedem Schritt dasselbe Bild, das aufgedeckte wie das
        // verborgene, und der Prueflauf konnte den Fall nicht sehen. Ein
        // Stempel, der in derselben Zeit genommen wird, in der auch abgelesen
        // wird, macht die Rechnung wieder beobachtbar: aufgedeckt steht Bild
        // 0 da, und wer die Pruefuhr weiterstellt, sieht das Kino laufen.
        i = Math.floor((current - t.t0) / 1000 * fps);
        if (t.el.dataset.pingpong === "1") {
          var p = n > 1 ? 2 * n - 2 : 1;
          var m = i % p;
          i = m < n ? m : p - m;
        } else if (t.el.dataset.loop === "0") { i = Math.min(i, n - 1); }
        else { i = i % n; }
      }
      if (i === t.letztes) continue;
      t.letztes = i;
      var kinder = t.el.children;
      for (var j = 0; j < kinder.length; j++) {
        if (j === i) kinder[j].dataset.on = "1"; else delete kinder[j].dataset.on;
      }
    }
    // Fristvideos: gestellt wird beim Aufdecken, nicht beim Folieneintritt.
    for (var fi = 0; fi < FRISTEN.length; fi++) {
      var fw = FRISTEN[fi];
      if (fw.gestellt || fw.el.dataset.on !== "1") continue;
      fw.gestellt = 1;
      fristStellen(fw.el);
    }
    szenenTakt();
    requestAnimationFrame(beat);
  }
  requestAnimationFrame(beat);

  // ── Bridge ────────────────────────────────────────────────────────────────
  var JOBS = SLIDES.map(function (f) {
    var s = f.querySelector("script.ts-bridge");
    return s ? JSON.parse(s.textContent) : [];
  });

  // Two applets on one slide sharing a name would both receive every job. That
  // happens when the second one is left unnamed and falls back to the default.
  SLIDES.forEach(function (f, i) {
    var seen = {};
    f.querySelectorAll(".ts-bridged").forEach(function (node) {
      var n = node.dataset.bridge;
      if (!n) return;
      if (seen[n]) {
        console.warn("typstage: slide " + (i + 1) + " has two bridged elements"
          + ' named "' + n + '". Both get every job, so give one its own name.');
      }
      seen[n] = 1;
    });
  });

  // `vor` ist der Schritt, von dem es auf derselben Folie kommt. Ein Sprung
  // vorwaerts holt nach, was dazwischen lag -- das Applet bekam sonst nur den
  // Auftrag des letzten Schritts und zeigte einen Stand, den es beim Blaettern
  // nie gibt. Ohne `reset`, weil auch das Blaettern keinen schickt.
  //
  // `vorab` zaehlt die Auftraege der uebersprungenen Schritte. Sie sind schon
  // vorbei, wenn der letzte beginnt: Das Bootskript setzt ihre Bewegungen
  // gleich ans Ziel, sonst liefe ein Tween von Schritt 2 noch und schriebe
  // ueber, was Schritt 3 in derselben Nachricht setzt.
  function drive(i, step, neu, vor) {
    SLIDES[i].querySelectorAll(".ts-bridged").forEach(function (node) {
      var frame = node.querySelector("iframe");
      if (!frame || !frame.contentWindow || frame.dataset.live !== "1") return;
      var name = node.dataset.bridge;
      var jobs = [], vorab = 0;
      if (neu) {
        for (var k = 1; k <= step; k++) {
          JOBS[i].forEach(function (j) {
            if (j.t === name && activeAt(j.at, k)) jobs.push(j);
          });
        }
      } else {
        for (var n = Math.min(step, (vor || step - 1) + 1); n <= step; n++) {
          if (n === step) vorab = jobs.length;
          JOBS[i].forEach(function (j) {
            if (j.t === name && activeAt(j.at, n)) jobs.push(j);
          });
        }
      }
      if (!jobs.length && !neu) return;
      var key = i + "|" + step + "|" + (neu ? 1 : 0);
      if (frame.dataset.sync === key) return;
      frame.dataset.sync = key;
      frame.contentWindow.postMessage({ typstage: 1, reset: neu, jobs: jobs, vorab: vorab }, "*");
    });
  }

  function stopBridges(i) {
    SLIDES[i].querySelectorAll(".ts-bridged iframe").forEach(function (r) {
      r.dataset.sync = "";
      if (r.contentWindow) r.contentWindow.postMessage({ typstage: 1, stop: 1 }, "*");
    });
  }

  addEventListener("message", function (e) {
    var d = e.data;
    if (!d || d.typstage !== 1) return;
    if (d.failed) {
      console.warn("typstage: GeoGebra refused: " + d.failed.join(", "));
      return;
    }
    // An embedded document that can mirror itself reports what became of
    // it after a hand touched it. The speaker view passes that on to the
    // talk, which puts it into its own copy. That is the second way to
    // operate an embed from the view, and the better one wherever it is
    // available: the speaker works on a live applet in front of them
    // instead of aiming at one across the room.
    if (d.spiegel != null && d.stand) {
      if (ROLLE !== "speaker") return;
      // Nur vom Rahmen, der so heisst: Eine fremde Seite auf derselben Folie
      // stellte sonst das Applet eines anderen im Saal um.
      document.querySelectorAll(".ts-bridged iframe").forEach(function (r) {
        if (r.contentWindow === e.source
            && r.closest(".ts-bridged").dataset.bridge === d.spiegel
            // Hier verlassen heisst angehalten; ein eingefrorener Saal zeigt ihn
            // noch und laeuft weiter, wie bei einem Film.
            && !(r.tsMedium && (r.tsStill || !youtubeVisible(r)))) {
          strom("spiegel", { b: d.spiegel, s: d.stand });
        }
      });
      return;
    }
    if (d.ready == null && d.medium === undefined) return;
    var lebt = null;
    document.querySelectorAll(".ts-bridged iframe").forEach(function (r) {
      if (r.contentWindow === e.source) lebt = r;
    });
    if (!lebt) return;
    if (d.medium !== undefined) rahmenMelden(lebt, d.medium);
    if (d.ready == null) return;
    lebt.dataset.live = "1";
    var wirt = lebt.closest(".ts-el");
    wirt.dataset.bereit = "1";
    // The document says of itself whether it mirrors. Only then does the
    // style sheet hand it the pointer in the speaker view; everything else
    // is served by the route across.
    if (d.spiegel) wirt.dataset.spiegel = "1";
    var st = STEPS[current];
    if (st) drive(st.slide, st.step, true);
  });

  // ── The channel between the windows ───────────────────────────────────────
  //
  // A talk and its speaker view are two windows on the same file.
  // `window.open` sets `window.opener` in the opened window, and
  // `postMessage` carries over this handle in both directions, even from a
  // `file://` page, where `localStorage` is no good: since 68, Firefox gives
  // every local file its own origin, and then neither sees the other's
  // storage.
  //
  // Every message carries `typstage: 1` plus its own `kanal` field. The
  // `typstage` alone is not enough: the bridge to the embedded documents
  // already runs over it (`{typstage: 1, ready: 1}` and their jobs). The two
  // receivers therefore sort each other out by `kanal`: the bridge bails out
  // on `d.ready == null`, this one here on a missing `kanal`.
  //
  // Without a partner, everything here does nothing. A deck that never opens
  // a second window behaves line for line as before.
  var PARTNER = null;   // the other window, once it has checked in
  var KIND = null;      // the handle from window.open, only for finding it again
  var HOERER = Object.create(null);
  var stumm = 0;        // >0 while we are following a remote control

  // Sechs Zeichen, a-z und 0-9: die Kennung dieses Fensters und die einer
  // Epoche. Jeder Strich traegt die seines Fensters, darum kollidieren zwei
  // Pulte nie, auch nicht nach einem Neuladen.
  function zufall() {
    var z = "", n = new Uint8Array(6);
    try { crypto.getRandomValues(n); } catch (x) {
      for (var i = 0; i < 6; i++) n[i] = Math.random() * 256;
    }
    for (var k = 0; k < 6; k++) z += (n[k] % 36).toString(36);
    return z;
  }
  var FENSTER = zufall();
  // Was Inhalt ist und darum zu genau einer Klasse gehoert (siehe `torAuf`).
  var INHALT = { tinte: 1, textbox: 1, eintrag: 1, angebot: 1, sammelwunsch: 1 };
  // Hat dieses Pult den Stand der Buehne schon uebernommen?
  var SYNC = 0;

  // A closed window remains lying around as a handle, but it is no longer
  // any good.
  function partner() {
    if (PARTNER) { try { if (PARTNER.closed) PARTNER = null; } catch (x) {} }
    return PARTNER;
  }

  function sende(art, daten) {
    var p = partner();
    if (!p) return false;
    var m = { typstage: 1, kanal: art, deck: DECK, wer: FENSTER };
    if (daten) for (var k in daten) m[k] = daten[k];
    if (INHALT[art]) {
      // Ein Pult, das den Stand der Buehne noch nicht kennt, weiss auch nicht,
      // zu welcher Klasse sein Strich gehoert. Es malt ihn bei sich, und was es
      // so gesammelt hat, geht mit dem ersten `stand` als `angebot` hinueber.
      if (ROLLE === "speaker" && !SYNC) return true;
      m.k = ST.k; m.nr = KL.nr;
    }
    // Under `file://` the origin is "null"; an exact target origin would
    // drop the message. Filtering happens on content instead.
    try { p.postMessage(m, "*"); } catch (x) { return false; }
    return true;
  }

  // For anything added later: a new message kind needs no change to the
  // receiver below, only a `horch("meinding", fn)`.
  function horch(art, fn) { (HOERER[art] || (HOERER[art] = [])).push(fn); }

  // ── Der Stundenzaehler, bei der Buehne hinterlegt ─────────────────────────
  //
  // Das Pult ist ein eigenes Fenster, und sein `sessionStorage` ist eine
  // Kopie von dem der Buehne -- beim Oeffnen gezogen, danach getrennt.
  // Was das Pult dort hineinschreibt, stirbt mit ihm: wer es schliesst und
  // mit `n` neu oeffnet, stand ohne seine Stunde da. In der App gibt es
  // nicht einmal die Kopie.
  //
  // Also hinterlegt das Pult `UHR_START` bei jeder Aenderung bei der Buehne
  // (`stunde`), und die Buehne gibt ihn in jeder Antwort auf `hallo` zurueck.
  // Ein frisches Pult ohne eigene Stunde uebernimmt ihn (`stundeAbgleich`).
  // Die Buehne haelt ihn ausserdem in ihrem eigenen `sessionStorage`, damit
  // auch ein Neuladen des Vortragsfensters ihn nicht verliert. Sie liest ihn
  // nur und zeigt ihn nirgends.
  var STUNDE_BUEHNE = 0;
  if (ROLLE !== "speaker") {
    try { STUNDE_BUEHNE = +sessionStorage.getItem("ts-stunde:" + DECK) || 0; } catch (x) {}
    horch("stunde", function (d) {
      var t = +d.start;
      STUNDE_BUEHNE = t > 0 ? t : 0;
      try { sessionStorage.setItem("ts-stunde:" + DECK, String(STUNDE_BUEHNE)); } catch (x) {}
    });
  }

  // ── A stream instead of individual messages ───────────────────────────────
  //
  // Some things do not arrive every few seconds but at the pace of the
  // mouse: a stroke someone draws in the speaker view is a sequence of
  // points. One message per point would be wasteful, since each one costs
  // the other side its own pass through the receiver, and with the mouse
  // held down that is hundreds.
  //
  // `strom` therefore collects and sends one bundle per frame:
  // `{kanal: art, punkte: [...]}`. The receiver on the other side gets the
  // same kind as with `sende`, just with `punkte` instead of a single value.
  // Collecting only happens when someone is actually listening; and whoever
  // collects in a hidden window gets no frame, hence the cap that sends off
  // a full bundle even without a frame if it has to.
  var STROM = null, stromTakt = 0, STROM_MAX = 128;
  function strom(art, punkt) {
    if (!partner()) return false;
    if (!STROM) STROM = Object.create(null);
    var b = STROM[art] || (STROM[art] = []);
    b.push(punkt);
    if (b.length >= STROM_MAX) { stromAus(); return true; }
    if (!stromTakt) {
      stromTakt = window.requestAnimationFrame
        ? requestAnimationFrame(stromAus) : setTimeout(stromAus, 16);
    }
    return true;
  }
  // A frame still pending while the cap has already emptied finds nothing
  // left and turns right back around. Cancelling it is not worth it.
  function stromAus() {
    stromTakt = 0;
    var s = STROM;
    STROM = null;
    if (!s) return;
    for (var art in s) sende(art, { punkte: s[art] });
  }

  // A step that comes from the other side must not be reported back:
  // otherwise the two windows would send each other the same number back
  // and forth forever. `stumm` silences `melde` for the duration of the
  // jump.
  // Frozen means: the talk accepts the remote step but does not display it.
  // It only remembers where the speaker has moved to in the meantime, and
  // catches up on thawing. Without a speaker window, `FROST` is null and
  // this line costs nothing.
  var FROST = 0, FROST_ZIEL = null;
  function fernGoto(n, instant) {
    if (typeof n !== "number" || isNaN(n)) return;
    // Vor dem Vergleich mit `current`: wer im Frost vor- und wieder
    // zurueckblaettert, steht am Ende da, wo der Saal steht, und auch das ist
    // ein Ziel. Sonst galt nach dem Auftauen das vorletzte.
    if (FROST) { FROST_ZIEL = n; adRueck(n); return; }
    if (n === current) return;
    stumm++;
    try { goto(n, instant); } finally { stumm--; }
  }

  // Every step change goes across: the talk reports where it stands, the
  // speaker view requests the step. On the talk side the request is a real
  // change with a transition; the report to the speaker view, by contrast,
  // is a jump without motion, since the stage is covered up there anyway.
  function melde(n) {
    if (stumm) return;
    // Blaettert der eingefrorene Saal selbst, folgt ihm das Pult, und was es
    // vorher vorbereitet hatte, ist nicht mehr das Ziel.
    if (FROST) FROST_ZIEL = null;
    sende(ROLLE === "speaker" ? "gehe" : "schritt", { n: n });
  }

  // ── Who is on the other side, and are they still the same ────────────────
  //
  // Every window gets an id when it loads. It sits in the reply to `hallo`,
  // and that is how the other side can tell whether the same window is
  // still sitting there or a freshly loaded one. That is the whole
  // difference between "the report is repeating" and "someone over there
  // reloaded", and without it the two would silently drift apart after a
  // reload of the talk window: `window.opener` survives a reload over
  // there, the handle in the opposite direction does not.
  var SITZUNG = String(Date.now()) + "." + Math.floor(Math.random() * 1e6);
  var FERN_SITZUNG = null;   // the id that last came from the other side
  var FRISCH = 1;            // this window has never synced yet
  var WIEDER = 0;            // die Leitung war weg: beim naechsten Schlag gilt die Buehne
  var LETZTER_SCHLAG = Date.now();   // when anything last arrived at all
  var SICHT_GESENDET = 0;            // when this window last sent its own view command

  // The greeting, i.e. the reply to `hallo`. It repeats at the pace of the
  // heartbeat, so it is only acted on for a new id.
  //
  // Whoever just reloaded adopts the other's state; whoever was already
  // running passes its own on. That way a freshly reloaded talk window
  // finds its way back without the view losing its place, and a freshly
  // opened view shows what actually stands in the hall, instead of
  // claiming "bright and thawed" while it is black there.
  function begruessung(d) {
    // First, and on every beat: whatever the talk itself has decided holds.
    // It is the window that actually shows the view; here there is only the
    // indicator about it. If it lifts black or frost itself, this would
    // otherwise keep saying "frozen", and the keys would be backward: the
    // first press of `b` would switch off something that was not even on
    // anymore, and would freeze the talk again in the process, because both
    // values go together.
    sichtAbgleichen(d);
    if (ROLLE === "speaker" && d.bau && d.bau !== BAU && neuLaden(d.bau)) return;
    // Solange die Buehne ihre Ablage liest, weiss sie nicht, welche Klasse da
    // ist, und eine Folie von hier waere die der vorigen. Also abwarten.
    var kl = d.kl || {};
    if (kl.z === "laedt") return;
    if (SYNC && kl.k === ST.k && kl.nr === KL.nr && Date.now() - TAFEL_ZEIT > 1500) {
      if (d.tl) TAFEL_LETZT = d.tl;
      if (!d.tf || ST.dok.tafeln[d.tf]) tafelStellen(d.tf || null);
    }
    if (d.sitzung === FERN_SITZUNG) {
      if (WIEDER) {
        WIEDER = 0;
        adEinlesen(d.cue);
        fernGoto(d.ziel != null ? d.ziel : d.n, true);
        sichtUebernehmen(d);
        sende("hallo", { rolle: ROLLE, frisch: 1 });
      }
      klAbgleich(kl);
      return;
    }
    GEHOERT = Date.now();
    var warFrisch = FRISCH;
    FERN_SITZUNG = d.sitzung;
    FRISCH = 0;
    if (warFrisch) {
      // Die cue-Punkte vor dem Sprung: er setzt die Folie, und dafuer muss
      // feststehen, welcher Punkt auf welchem Schritt sitzt.
      adEinlesen(d.cue);
      fernGoto(d.ziel != null ? d.ziel : d.n, true);
      sichtUebernehmen(d);
      // Zeichnungen und Textfelder schickt der Vortrag nur auf ein `hallo` mit
      // `frisch`. In der App kann diese Begruessung aber die Antwort auf das
      // eines anderen Pults sein, und das eigene kam noch nicht durch: das
      // iPad blieb dann leer. Also einmal ausdruecklich danach fragen.
      sende("hallo", { rolle: ROLLE, frisch: 1 });
      return;
    }
    // Zeigt die neue Buehne eine andere Klasse oder fragt sie noch, gilt sie,
    // mit Folie und Inhalt: Ein iPad, das seit der letzten Stunde offen steht,
    // schoebe den Saal sonst auf seine alte Folie.
    if (kl.k !== ST.k || kl.z === "fragt" || d.sitzung === VORRANG) {
      adEinlesen(d.cue);
      fernGoto(d.ziel != null ? d.ziel : d.n, true);
      sichtUebernehmen(d);
      if (kl.k === ST.k) angebotSenden();
      else sende("hallo", { rolle: ROLLE, frisch: 1 });
      return;
    }
    // A new partner gets everything that stands here: the view, the step,
    // and the ink strokes.
    //
    // The view first, and that is not a matter of taste. A freshly loaded
    // talk window is thawed; if `gehe` came before `sicht`, it would carry
    // out the jump before freezing again, and the freeze would silently
    // break on reload. In this order the step lands in `FROST_ZIEL`, where
    // it belongs.
    //
    // Mit der Uhr als drittem Wert gilt derselbe Satz aus einem zweiten, neu
    // durchgerechneten Grund: andersherum bekaeme das frisch geladene
    // Buehnenfenster erst den Sprung -- einen sichtbaren Blick auf die Folie --
    // und danach die Uhr, die ihn wieder zudeckt. Genau das Aufblitzen, gegen
    // das `sichtErinnern` gebaut wurde, nur eine Zehntelsekunde spaeter.
    //
    // Dass dieses wiederholte Senden keine laufende Uhr zurueckwirft, liegt an
    // der Nummer des Laufs, die mitfaehrt: drueben stempelt nur eine neue neu.
    //
    // Und die cue-Punkte zwischen beiden, aus demselben Grund: `gehe` setzt
    // die Folie nach der Zuordnung, die dann gilt.
    sichtSenden();
    adAlleSenden();
    sende("gehe", { n: current });
    angebotSenden();
  }

  // Von wem eine Nachricht kommen darf: von dem Fenster, das dieses geoeffnet
  // hat (in der App ist das die Weiche), oder von einem, das dieses geoeffnet
  // hat -- auch nach einem Neuladen, denn `opener` drueben bleibt. Ein
  // eingebetteter Rahmen ist keines von beiden; ein `hallo` von dort machte ihn
  // sonst zum Partner, und Tinte und Texte gingen an ihn. Ohne Absender kommt
  // nur, was ein Skript dieser Seite selbst ausloest.
  function darfPartner(w) {
    if (!w) return true;
    try { if (w === window.opener || w === KIND) return true; } catch (x) {}
    try { return w !== window && w.opener === window; } catch (x) { return false; }
  }

  addEventListener("message", function (e) {
    var d = e.data;
    if (!d || d.typstage !== 1 || !d.kanal) return;
    // Two windows only belong together if they show the same deck. Without
    // this line, a speaker view would happily pair up with a foreign talk:
    // if someone navigates to a different deck in the same tab, the view
    // would then control something it does not even show. Checked before
    // anything else, so that the partner handle is not set either.
    if (d.deck !== DECK || NUR_DRUCK) return;
    if (!darfPartner(e.source)) return;
    // Whoever writes is the partner from now on. This carries across a
    // reload: the reloaded window checks in again, and the dead handle
    // simply gets overwritten in the process.
    if (e.source) PARTNER = e.source;
    LETZTER_SCHLAG = Date.now();
    if (d.kanal === "hallo") {
      // `uhrRest` faehrt zurueck, damit die Lagezeile drueben `Uhr 2:41` sagen
      // kann, ohne eine eigene Uhr zu fuehren: zwei Uhren auf dieselbe Pause
      // gehen frueher oder spaeter auseinander.
      var us = uhrStand();
      var ort = (UHR_KNOTEN && UHR_KNOTEN.dataset.art === "fest"
                 && UHR_KNOTEN.tsOrt) || {};
      sende("schritt", { n: current, folien: SLIDES.length,
                         schritte: STEPS.length, rolle: ROLLE,
                         sitzung: SITZUNG,
                         schwarz: document.documentElement.dataset.tsSchwarz ? 1 : 0,
                         frost: FROST,
                         // Wo das Pult im Frost schon steht. Ein neu geladenes
                         // finge sonst bei der Folie des Saals an, und beim
                         // Auftauen liefe der ihm davon.
                         ziel: FROST ? FROST_ZIEL : null,
                         // Welche cue-Punkte in welcher Reihenfolge gefallen
                         // sind. In jeder Antwort und nicht nur fuer ein
                         // frisches Pult: die App verteilt sie an alle, und
                         // die erste, die ein frisches sieht, kann die auf ein
                         // `hallo` des anderen sein.
                         cue: adAbschrift(),
                         uhr: us ? us.duration : 0,
                         uhrLauf: us ? us.lauf : 0,
                         // Roh und nicht gerundet: drueben rechnet
                         // `uhrZeig` dieselbe Anzeige daraus wie hier, und
                         // eine hier vorgerundete Zahl landete an der
                         // Rasterkante auf einer anderen Stufe.
                         uhrRest: us ? us.remaining : 0,
                         // Und ihre Art. Ohne sie uebernaehme eine spaeter
                         // geoeffnete Sprecheransicht eine angeheftete Uhr
                         // zwar richtig, schickte beim naechsten Schlag aber
                         // `uhrArt: "voll"` zurueck -- die Uhr schluege mitten
                         // in der Aufgabe auf Vollbild um, also auf schwarz von
                         // Rand zu Rand, und der naechste Pfeil loeschte sie.
                         uhrArt: (UHR_KNOTEN && UHR_KNOTEN.dataset.art === "fest")
                                 ? "fest" : "voll",
                         // Und wo sie haengt und wie gross. Ein frisches Pult
                         // oder ein zweites kennt sonst nur die Vorgabe und
                         // schickte sie mit seinem naechsten `sicht` herueber.
                         uhrX: ort.x, uhrY: ort.y, uhrS: ort.s,
                         // Der hinterlegte Stundenzaehler des Pults.
                         stunde: STUNDE_BUEHNE,
                         // Welche Klasse gilt, und aus welchem Bau das Deck ist.
                         kl: klKopf(), bau: BAU,
                         // Welche Tafel offen ist und welche es zuletzt war.
                         tf: TAFEL, tl: TAFEL_LETZT,
                         sf: eigenDraht() });
      // The stock only goes to a freshly loaded counterpart. Otherwise the
      // two would keep pushing the same strokes back and forth at the pace
      // of the heartbeat.
      if (d.frisch && KL.z !== "laedt") { klassenstandSenden(); standSenden(d.wer); slSenden(true); }
      else if (SL || SL_GESENDET === null) slSenden();
      // Und der Zeigepunkt geht: er gehoerte der Hand des Pults von vorher,
      // und `weg` schickt niemand mehr. Gemessen ohne diese Zeile: im Saal
      // stand er nach 70 s noch -- die Wache sah einen lebenden Partner.
      if (d.frisch) punktWeg();
    } else if (d.kanal === "schritt") {
      // With an id it is a greeting, without one a real step change. The
      // difference matters: blindly following the greeting would mean
      // jumping every second to wherever the talk stands, and that is
      // exactly what is not wanted while frozen.
      if (d.sitzung !== undefined) begruessung(d);
      else fernGoto(d.n, true);
    } else if (d.kanal === "gehe") {
      fernGoto(d.n, false);
    }
    verteile(d, e);
  });

  // Das Tor steht genau hier, vor allen Hoerern: Inhalt einer fremden Klasse
  // kommt an keinen von ihnen.
  function verteile(d, e) {
    if (INHALT[d.kanal] && !torAuf(d, e)) return;
    var hs = HOERER[d.kanal];
    if (hs) for (var i = 0; i < hs.length; i++) hs[i](d, e);
  }

  // The opened window checks in with its opener, and does so permanently.
  //
  // Once was not enough. `window.opener` survives a reload of the talk
  // window, the handle to it does not: after a reload, the talk no longer
  // knows of anyone, and because it never checks in on its own, the two
  // would stay separated forever. One message per second brings them back
  // together and costs nothing.
  function anmelden() {
    if (ROLLE !== "speaker") return false;
    var o = null;
    // First the window that opened this view itself: that is the only one
    // that exists once the talk has been closed in the meantime.
    try { if (KIND && !KIND.closed) o = KIND; } catch (x) {}
    if (!o) { try { o = window.opener; } catch (x) {} }
    if (!o) return false;
    try { if (o.closed) return false; } catch (x) {}
    PARTNER = o;
    return sende("hallo", { rolle: ROLLE, frisch: FRISCH || !SYNC ? 1 : 0 });
  }
  function anmeldeSchleife() {
    if (ROLLE !== "speaker") return;
    anmelden();
    setInterval(anmelden, 1000);
  }

  // The key opens the second window. Without a user gesture, `window.open`
  // would fall victim to the popup blocker; the keypress is the gesture.
  // The name in the second argument makes sure a second press hits the same
  // window instead of opening a third.
  function oeffneSprecher() {
    if (ROLLE === "speaker") {
      // The other way round: from the speaker view the key brings the talk
      // forward, instead of opening a speaker view of the speaker view.
      var o = partner();
      if (o) { try { o.focus(); } catch (x) {} return o; }
      try { if (KIND && !KIND.closed) { KIND.focus(); return KIND; } } catch (y) {}
      // If the talk is closed, the same key gets a new one. Otherwise the
      // view would page and draw into the void forever, and no one could
      // reach the hall anymore. The new window checks in, gets the running
      // step along with the strokes via the greeting, and thus stands where
      // the view stands.
      KIND = window.open(location.href.split("#")[0], "typstage-stage",
                        "width=1280,height=800");
      return KIND;
    }
    if (KIND) {
      try { if (!KIND.closed) { KIND.focus(); return KIND; } } catch (x) {}
    }
    var ziel = location.href.split("#")[0] + "#speaker";
    KIND = window.open(ziel, "typstage-speaker",
                       "width=1120,height=760,menubar=no,toolbar=no");
    return KIND;
  }

  // ── Strokes on the slide ───────────────────────────────────────────────────
  //
  // Drawing happens in the speaker view, seeing it happens in the talk: the
  // speaker has mouse and trackpad in front of them, not the canvas. So the
  // computation happens in fractions of the stage (0 to 1) instead of
  // pixels. Two windows are rarely the same size; a pixel value would sit
  // in a different spot over there, a fraction sits in the same one.
  //
  // Every stroke has an id of its own (`k3f9x2-17`: the window, then its
  // count) and sits on a carrier, here always a slide: `folie:<Schluessel>`.
  // All strokes stand in one list in drawing order, whatever they sit on; what
  // one slide shows is a view of it (`sicht`). And a stroke is looked up by its
  // id, never as "the last one": two speaker views drawing at once would
  // otherwise cut each other's strokes into forty pieces.
  //
  // As long as no one has drawn, `TINTE_AN` is null and this whole section
  // does not touch anything: a deck without a speaker window notices
  // nothing of it.
  var TINTE_AN = 0, TINTE_SVG = [], TINTE_FOLIE = "";
  var RADIERT = 0;         // haelt der Radiergummi gerade gedrueckt?
  // Der Textmarker: vier feste Farben, rein gespeichert. Abgedunkelt wird erst beim
  // Malen. Staerken in Punkt der Buehne: fein, mittel, breit.
  var MARKER = ["#ffe600", "#8dff7a", "#ff9ad5", "#7be3ff"];
  var STAERKE = { stift: [1.8, 3.2, 5.5], marker: [12, 20, 32] };
  // Was das Geraet sich merkt; `rad` ist "stelle" oder leer.
  var WERK = { stift: 1, marker: 1, rad: "" };
  function farben(si, grund) {
    var c = SPV.pen && SPV.pen.colors, l = c && c.length ? c : null, g = grundArt(stiftGrund(si, grund));
    l = l || [["#1c1d20", "#e5482d", "#1b63c4", "#1f8a4c"], ["#ffffff", "#ff8272", "#74b4ff", "#62cf8e"],
              ["#ffffff", "#ffc9c1", "#c3deff", "#b4f0cb"]][g];
    // Vier Plaetze am Pult; die eigene Farbe steht auf dem letzten.
    return l.slice(0, EIGEN.f ? 3 : 4).concat(EIGEN.f ? farbeAuf(EIGEN.f, g) : []);
  }
  function stiftGrund(si, grund) {
    var f = SLIDES[si == null ? tinteFolie() : si];
    if (!grund && si == null && TAFEL) grund = TAFEL_EL.dataset.papier;
    return /^#[0-9a-f]{6}/i.test(grund) ? grund : f ? folienGrund(f) : "#ffffff";
  }
  // 0 hell, 1 dunkel, 2 dazwischen, ein kraeftiges Blau etwa: Dort reichen die
  // Farben fuer dunklen Grund nicht.
  function grundArt(g) {
    return kontrast(g, "#1c1d20") >= kontrast(g, "#ffffff") ? 0 : kontrast(g, "#74b4ff") < 3 ? 2 : 1;
  }

  // ── Die eigene Stiftfarbe ─────────────────────────────────────────────────
  //
  // Eine, gewaehlt am Pult hinter "+", je Deck gemerkt. `EIGEN.f` ist sie oder
  // `null`, `t` der Zeitpunkt der letzten Wahl, `neu` steht, wenn dieses Fenster
  // sie getroffen hat. Eine aus `WAHLFARBEN` zieht mit dem Grund um, dort steht
  // dieselbe Farbe fuer hell, dunkel und dazwischen; gemerkt wird die erste. Wer
  // im Farbwaehler genau eine aussucht, behaelt genau sie.
  //
  // Die Buehne haelt sie fest und nennt sie in jeder Antwort auf `hallo`: So hat
  // sie auch ein zweites Pult. Ein frisches Pult richtet sich nach ihr, denn auf
  // dem iPad heissen Decks aus zwei Ordnern gleich.
  var WAHLFARBEN = [
    [["cOrange", "orange"], "#c96a00", "#ffb347", "#ffdcae"],
    [["cBrown", "brown"], "#80501f", "#ffe45c", "#fff3a6", ["cYellow", "yellow"]],
    [["cTeal", "turquoise"], "#0b7f88", "#5fd9dc", "#b5f3f4"],
    [["cViolet", "violet"], "#7a3cc2", "#c9a4ff", "#e6d6ff"],
    [["cPink", "pink"], "#c4247f", "#ff8fcb", "#ffcbe7"],
    [["cGrey", "grey"], "#6a6d75", "#b9bcc4", "#dcdee3"]
  ];
  var EIGEN_SCHLUESSEL = "typstage:stift:" + location.pathname;
  var EIGEN = (function () {
    try { return eigenPruefen(JSON.parse(localStorage.getItem(EIGEN_SCHLUESSEL))); } catch (x) { return eigenPruefen(); }
  })();
  function eigenPruefen(o) {
    return { f: o && /^#[0-9a-f]{6}$/.test(o.f) ? o.f : null, t: o && +o.t > 0 ? +o.t : 0 };
  }
  function farbeAuf(f, g) {
    WAHLFARBEN.forEach(function (w) { if (w[1] === f) f = w[1 + g]; });
    return f;
  }
  function eigenMerken() {
    try { localStorage.setItem(EIGEN_SCHLUESSEL, JSON.stringify({ f: EIGEN.f, t: EIGEN.t })); } catch (x) {}
  }
  function eigenDraht() { return { f: EIGEN.f, t: EIGEN.t }; }
  // Was das andere Fenster sagt. Die eigene, juengere Wahl bleibt und geht noch
  // einmal hinueber: Sie ist unterwegs oder verloren.
  function eigenHoeren(o) {
    if (!o || typeof o !== "object") return;
    var n = eigenPruefen(o);
    if (ROLLE === "speaker" ? EIGEN.neu && n.t < EIGEN.t : n.t <= EIGEN.t) {
      if (ROLLE === "speaker" && !EIGEN.offen) sende("stift", eigenDraht());
      return;
    }
    if (n.f === EIGEN.f && n.t === EIGEN.t) return;
    var alt = EIGEN.f;
    EIGEN = n;
    eigenMerken();
    if (ROLLE === "speaker" && alt !== n.f && ELN.k) farbeSetzen(FARBE);
  }
  horch("stift", eigenHoeren);
  if (ROLLE === "speaker") horch("schritt", function (d) { if (d.sf) eigenHoeren(d.sf); });

  // Worauf man in einer Flaeche schreibt. Eine Luecke kennt nur ihre Schrift: Ist
  // die hell und die Folie auch, liegt darunter eine dunkle Karte, und umgekehrt.
  function grundVon(el) {
    var s = el.dataset.gapColor, f = SLIDES[tinteFolie()];
    if (el.dataset.flGrund || !/^#[0-9a-f]{6}/i.test(s) || !f) return el.dataset.flGrund;
    return kontrast(s, folienGrund(f)) < 2 ? (kontrast(s, "#ffffff") < kontrast(s, "#1c1d20") ? "#1c1d20" : "#ffffff") : "";
  }
  var STRICH_PT = 3.2;    // so breit ist ein Strich, der es nicht sagt
  var STRICH_MAX = 2000;  // Punkte je Strich, danach beginnt ein neuer
  var STRICH_FEIN = 0.2;  // so viele Punkt darf das Verdichten abweichen
  var TOTE_MAX = 2000;    // so viele geloeschte Kennungen merkt sich ein Dokument
  var TB_MAX = 50000;     // Zeichen je Textfeld

  // Der Schluessel jeder Folie, gerechnet in Typst. An ihm haengen Striche und
  // Texte ueber den naechsten Bau hinweg. Ein aelteres Deck hat nur Nummern.
  var SCHLUESSEL = SLIDES.map(function (f, i) { return f.dataset.schluessel || "nr:" + i; });
  // Aus welchem Bau dieses Deck ist. `DECK` zaehlt nur Folien und Schritte; ein
  // neuer Export gleicher Groesse fiele damit nicht auf.
  var BAU = (function () {
    var s = document.currentScript;
    return pruefsumme((s ? s.getAttribute("src") || s.textContent.length : "") + "\n" + SCHLUESSEL.join("\n"));
  })();
  function pruefsumme(t) {
    for (var i = 0, h = 2166136261; i < t.length; i++) h = Math.imul(h ^ t.charCodeAt(i), 16777619);
    return (h >>> 0).toString(36);
  }

  function traeger(si) { return "folie:" + SCHLUESSEL[si]; }
  // Worauf gerade geschrieben wird: die offene Tafel, sonst die Folie.
  function traegerHier() { return TAFEL ? "tafel:" + TAFEL : traeger(tinteFolie()); }
  // Breite und Hoehe des Traegers in Punkt.
  function traegerMass(an) {
    var l = /^flaeche:/.test(an) && FL_NACH[an.slice(8)], m = l && l[0].querySelector(".ts-fl").dataset;
    return m && m.w > 0 && m.h > 0 ? [+m.w, +m.h] : [CFG.width, CFG.height];
  }

  // ── Was zu einer Klasse gehoert ───────────────────────────────────────────
  //
  // `ST` ist der Stand, der gerade gilt, im Speicher: das Dokument (`dok`,
  // Format v1), dazu ausgepackt, womit gearbeitet wird -- die Striche mit ihrer
  // Tabelle, die Geloeschten, die Texte und der Korb. `k` ist die Klasse: ""
  // ohne, "?" solange gefragt wird, `null` bevor etwas feststeht. Gepackt wird
  // erst beim Senden und Ablegen (`dokAbschrift`).
  //
  // Der Korb haelt die Striche, wie sie vor einem Griff von `x` oder dem Radierer
  // waren; `z` holt den juengsten Griff zurueck. Er steht in allen Fenstern gleich,
  // denn alle fuehren dieselben Ereignisse aus. Ein Eintrag traegt dazu
  //   gr  den Griff,  kn  seine Nummer, dahinter die Reihenfolge darin,
  //   nl  den letzten Strich, der danach auf Folie oder Tafel stand, auch einen
  //       gerade verdeckten,  po  seinen Platz, wenn er ganz ging.
  var ST = null;
  function standAus(k, dok, korb) {
    var st = { k: k, dok: dok, liste: [], nach: Object.create(null),
               tot: Object.create(null), korb: [],
               tb: Object.create(null), sicht: null, neu: 0 };
    dok.geloescht.forEach(function (i) { st.tot[i] = 1; });
    dok.striche.forEach(function (q) {
      if (!st.tot[q.i] && !st.nach[q.i]) strichDazu(st, strichAus(q));
    });
    dok.striche = [];
    (korb || []).forEach(function (q) { korbDazu(st, q); });
    for (var n in dok.texte) st.tb[n] = tbPruefen(dok.texte[n]);
    // Ohne Klasse stehen die Texte wie eh und je einzeln im Speicher.
    if (k === "") tbAlle().forEach(function (el) {
      var name = el.dataset.tbName;
      if (!st.tb[name]) st.tb[name] = tbLesen(name);
    });
    return st;
  }

  // Ein Strich im Speicher. `m` ist der Textmarker, `r` zaehlt, wie oft an ihm
  // radiert wurde, und `neu` an einem Punkt heisst: hier beginnt ein neues Stueck.
  function strichAus(q) {
    var s = { i: q.i, n: q.i, an: q.an, farbe: q.f, w: q.w, s: q.s, k: q.k, m: q.m,
              punkte: auspacken(q.p, traegerMass(q.an)), fertig: !q.o,
              // Ein fertiger Strich geht so weiter, wie er kam: mit Feldern, die
              // diese Fassung nicht kennt, und ohne ein zweites Runden.
              roh: q.o ? null : q, knoten: null };
    (q.ab || []).forEach(function (n) { s.punkte[n].neu = 1; });
    return s;
  }
  function strichDazu(st, s, po) {
    st.liste.splice(po >= 0 ? po : st.liste.length, 0, s); st.nach[s.i] = s;
    if (po >= 0) st.sicht = null;
    else if (st.sicht && st.sicht[s.an]) st.sicht[s.an].push(s);
    TINTE_AN = 1;
  }
  // Eine andere Fassung an denselben Platz, als neues Objekt: Der eingefrorene
  // Saal haelt das alte fest.
  function strichTausch(st, alt, q) {
    var s = strichAus(q);
    s.knoten = alt.knoten;
    st.liste[st.liste.indexOf(alt)] = st.nach[q.i] = s;
    st.sicht = null;
    return s;
  }
  function strichDraht(s) {
    if (s.roh) return s.roh;
    var q = { i: s.i, an: s.an, f: s.farbe, w: s.w, p: packen(s.punkte, traegerMass(s.an)), o: 1 };
    if (s.s) q.s = s.s;
    if (s.k) q.k = s.k;
    if (s.m) q.m = 1;
    return q;
  }
  // Gilt `q` vor `h`? Zuletzt entscheidet der Text: Zwei Pulte schneiden denselben
  // Strich zugleich, und ueberall muss dieselbe Fassung stehen bleiben.
  function strichNeuer(q, h) {
    var a = q.r || 0, b = h.r || 0;
    return a !== b ? a > b : !!q.o !== !!h.o ? !q.o
      : q.p.length !== h.p.length ? q.p.length > h.p.length : q.p.join() > h.p.join();
  }
  function stamm(i) { return String(i || "").replace(/\.[0-9]+$/, ""); }
  // Ein Eintrag aus einem anderen Fenster. Was schon wieder zurueckgeholt ist,
  // liegt nicht mehr darin.
  function korbDazu(st, q) {
    var n = strichNachfolger(q.i), t = stamm(q.i);
    if (st.tot[n] || st.liste.some(function (s) {
      return stamm(s.i) === t && (q.po >= 0 || strichDraht(s).p.join() === q.p.join());
    })) return;
    var da = st.korb.filter(function (x) { return x.i === q.i && x.gr === q.gr; })[0];
    if (!da) st.korb.push(q);
    else if (q.kn > da.kn) Object.assign(da, q);
  }
  // Was der Griff `gr` an einem Strich aendert: je Strich einmal, wie er vorher war.
  // Ging er ganz, kommt sein Platz dazu. Mehr als 20 Griffe oder 200 Striche
  // behaelt der Korb nicht, der juengste Griff aber bleibt immer ganz.
  function korbTun(st, s, gr, po) {
    var kn = 0, hier = 0, q;
    st.korb.forEach(function (x) {
      kn = Math.max(kn, Math.floor(x.kn || 0));
      if (x.gr === gr) { hier = Math.max(hier, x.kn); if (stamm(x.i) === stamm(s.i)) q = x; }
    });
    kn = hier ? hier + 1e-5 : kn + 1;
    if (!q) { st.korb.push(q = kopie(strichDraht(s))); delete q.o; q.gr = gr; q.kn = kn; }
    if (po >= 0) { q.po = po; q.kn = kn; }
    while (st.korb.length > 200 || kn - st.korb[0].kn > 20) {
      var alt = st.korb[0].gr;
      if (alt === gr) break;
      st.korb = st.korb.filter(function (x) { return x.gr !== alt; });
    }
  }
  // Die Striche eines Traegers, in Zeichenreihenfolge. Nur zum Lesen.
  function sicht(an) {
    if (!ST.sicht) ST.sicht = Object.create(null);
    return ST.sicht[an] || (ST.sicht[an] = ST.liste.filter(function (s) { return s.an === an; }));
  }

  // Aus Stuecken wird ein Strich: `p` alle Punkte, `ab`, wo ein Stueck beginnt. Sind
  // es zu viele, wird groeber verdichtet, bis es passt.
  function strichPacken(q, stuecke, mass, e) {
    var l, n;
    do {
      l = e ? stuecke.map(function (t) { return verdichten(t, mass, e); }) : stuecke;
      n = 0; q.ab = [];
      l.forEach(function (t) { if (n) q.ab.push(n); n += t.length; });
      e = 2 * e || STRICH_FEIN;
    } while (n > STRICH_MAX && e < 99);
    if (!q.ab.length) delete q.ab;
    q.p = packen([].concat.apply([], l), mass);
    return q;
  }
  function stuecke(punkte) {
    var aus = [];
    punkte.forEach(function (p, i) { if (!i || p.neu) aus.push([]); aus[aus.length - 1].push(p); });
    return aus;
  }
  // Eine Kurve durch alle Punkte, in kurze Geraden zerlegt: Liefert der Browser
  // wenige Punkte, saehe man sonst jedem Kreis seine Ecken an. Ein Knick ab 60 Grad
  // bleibt einer. An jedem Punkt gilt die Tangente des Kreises durch ihn und seine
  // Nachbarn; ein Griff ist hoechstens halb so lang wie die kuerzere Nachbarstrecke.
  function strichKurve(punkte, mass) {
    if (punkte.length < 3) return punkte;
    var p = punkte.map(function (q) { return [q.x * mass[0], q.y * mass[1]]; }), n = p.length;
    var T = p.map(function (b, i) {
      if (!i || i === n - 1) return null;
      var a = p[i - 1], d = p[i + 1], ux = b[0] - a[0], uy = b[1] - a[1], vx = d[0] - b[0], vy = d[1] - b[1];
      var l1 = Math.hypot(ux, uy) || 1e-9, l2 = Math.hypot(vx, vy) || 1e-9;
      if (ux * vx + uy * vy < .5 * l1 * l2) return null;
      var tx = ux / l1 * l2 + vx / l2 * l1, ty = uy / l1 * l2 + vy / l2 * l1, l = Math.hypot(tx, ty) || 1;
      return [tx / l, ty / l, Math.min(l1, l2)];
    }), aus = [punkte[0]];
    for (var i = 0; i < n - 1; i++) {
      var a = p[i], b = p[i + 1], s = Math.hypot(b[0] - a[0], b[1] - a[1]), A = T[i], C = T[i + 1];
      if (!A && !C || s < 1e-6) { aus.push(punkte[i + 1]); continue; }
      var ex = (b[0] - a[0]) / s, ey = (b[1] - a[1]) / s;
      // Ein freies Ende laeuft im Bogen aus, an einer Ecke gerade.
      var ende = function (t, frei) {
        var k = 2 * (t[0] * ex + t[1] * ey);
        return frei ? [k * ex - t[0], k * ey - t[1], 1e9] : [ex, ey, 1e9];
      };
      if (!A) A = ende(C, !i);
      if (!C) C = ende(A, i === n - 2);
      var griff = function (t) { return Math.min(s / (1.5 * (1 + Math.max(.3, t[0] * ex + t[1] * ey))), .5 * t[2]); };
      var h = griff(A), g = griff(C), x1 = a[0] + A[0] * h, y1 = a[1] + A[1] * h, x2 = b[0] - C[0] * g, y2 = b[1] - C[1] * g;
      var weit = Math.max(Math.hypot(a[0] - 2 * x1 + x2, a[1] - 2 * y1 + y2), Math.hypot(x1 - 2 * x2 + b[0], y1 - 2 * y2 + b[1]));
      for (var k = 1, m = Math.min(24, Math.ceil(Math.sqrt(weit / .16))); k < m; k++) {
        var t = k / m, u = 1 - t, f = [u * u * u, 3 * u * u * t, 3 * u * t * t, t * t * t];
        aus.push({ x: (f[0] * a[0] + f[1] * x1 + f[2] * x2 + f[3] * b[0]) / mass[0],
                   y: (f[0] * a[1] + f[1] * y1 + f[2] * y2 + f[3] * b[1]) / mass[1] });
      }
      aus.push(punkte[i + 1]);
    }
    return aus;
  }

  // Zehntelpunkt, das erste Paar ab links oben, danach Differenzen.
  function packen(punkte, mass) {
    var x = 0, y = 0, aus = [];
    punkte.forEach(function (p) {
      var a = Math.round(p.x * mass[0] * 10), b = Math.round(p.y * mass[1] * 10);
      aus.push(a - x, b - y); x = a; y = b;
    });
    return aus;
  }
  function auspacken(p, mass) {
    var x = 0, y = 0, aus = [];
    for (var i = 0; i + 1 < p.length; i += 2) {
      x += p[i]; y += p[i + 1];
      aus.push({ x: x / 10 / mass[0], y: y / 10 / mass[1] });
    }
    return aus;
  }
  // Ramer-Douglas-Peucker in Punkt: was naeher als `e` an der Sehne liegt, geht.
  function verdichten(punkte, mass, e) {
    if (punkte.length < 3) return punkte.slice();
    var p = punkte.map(function (q) { return [q.x * mass[0], q.y * mass[1]]; });
    var halt = [], stapel = [[0, p.length - 1]];
    halt[0] = halt[p.length - 1] = 1;
    while (stapel.length) {
      var ab = stapel.pop(), a = p[ab[0]], b = p[ab[1]], weit = 0, wo = -1;
      var dx = b[0] - a[0], dy = b[1] - a[1], l = dx * dx + dy * dy;
      for (var i = ab[0] + 1; i < ab[1]; i++) {
        var t = l ? Math.max(0, Math.min(1, ((p[i][0] - a[0]) * dx + (p[i][1] - a[1]) * dy) / l)) : 0;
        var d = Math.hypot(p[i][0] - a[0] - t * dx, p[i][1] - a[1] - t * dy);
        if (d > weit) { weit = d; wo = i; }
      }
      if (weit > e) { halt[wo] = 1; stapel.push([ab[0], wo], [wo, ab[1]]); }
    }
    return punkte.filter(function (q, i) { return halt[i]; });
  }

  function strichKennung() { return FENSTER + "-" + (STRICH_NR = STRICH_NR % 999999 + 1); }
  // Ein zurueckgeholter Strich ist ein neuer: seine alte Kennung steht unter den
  // geloeschten und wird nirgends mehr angenommen. `-17` -> `-17.1` -> `-17.2`.
  function strichNachfolger(i) {
    var m = /^(.*?)(?:\.([0-9]+))?$/.exec(i);
    return m[1] + "." + ((+m[2] || 0) + 1);
  }
  function strichPunkt(i, farbe, x, y, an, werk) {
    var p = { i: i, an: an || traegerHier(), x: x, y: y, f: farbHex(farbe),
              w: werk ? STAERKE[werk][WERK[werk]] : STRICH_PT, s: STEPS[current] ? STEPS[current].step : 1 };
    if (werk === "marker") p.m = 1;
    return p;
  }
  // Der Strich ist zu Ende. Er geht ganz, gerundet und verdichtet hinueber und
  // ersetzt in jedem Fenster, was dort unter seiner Kennung steht. Das heilt jeden
  // Punkt, der durch ein Neuladen, einen Wechsel oder eine tote Leitung fehlt.
  function strichEnde(i) {
    var s = ST.nach[i];
    if (!s || s.fertig) return;
    var mass = traegerMass(s.an), q = strichDraht(s);
    delete q.o;
    tinteSenden({ b: "ende", strich: strichPacken(q, [strichKurve(s.punkte, mass)], mass, STRICH_FEIN) });
  }
  // Der Ausschnitt der Kamera in Bruchteilen der Buehne, `undefined` in Ruhe.
  // Faehrt sie gerade, gilt ihr Ziel.
  function kameraAusschnitt() {
    var ov = SLIDES[tinteFolie()] && SLIDES[tinteFolie()].querySelector(".ts-ov");
    if (!ov || !ov.style.transform || !B.clientWidth || !window.DOMMatrix) return undefined;
    var m = amZiel({ ebene: ov, bis: ov.style.transform }, function () {
      return new DOMMatrix(getComputedStyle(ov).transform);
    });
    var k = [-m.e / m.a / B.clientWidth, -m.f / m.a / B.clientHeight, 1 / m.a, 1 / m.a]
      .map(function (z) { return +z.toFixed(5) || 0; });
    return k.every(isFinite) && k.join() !== "0,0,1,1" ? k : undefined;
  }

  // `z`: Kam seit dem letzten Griff von Radierer oder `x` kein Strich dazu, holt es
  // dessen Striche zurueck, sonst geht der letzte Strich. Dazugekommen ist, was in der
  // Liste hinter `nl` steht: Eine Luecke, die sich inzwischen zudeckte, zaehlt nicht. Immer mit Kennungen,
  // damit jedes Fenster dasselbe trifft. Gemeint ist alles, was gerade zu
  // beschreiben ist: die Tafel, oder die Folie samt ihren Flaechen und verdeckten
  // Luecken, in der Reihenfolge des Zeichnens.
  function tinteZurueck() {
    var m = strichMenge(), l = m.l[m.l.length - 1], korb = korbLetzter(ST, m.an);
    function platz(i) { return ST.liste.findIndex(function (s) { return stamm(s.i) === stamm(i); }); }
    if (korb.length && (!l || platz(l.i) <= platz(korb[0].nl))) {
      var aus = [];
      korb.forEach(function (q) {
        var da = ST.liste.filter(function (s) { return stamm(s.i) === stamm(q.i); })[0], n = kopie(q);
        delete n.kn; delete n.gr; delete n.nl;
        // Ein Strich, der noch da ist, bekommt seine alten Punkte zurueck. Einer,
        // der ganz ging, ist ein neuer: seine alte Kennung nimmt niemand mehr an.
        if (da) { n.i = da.i; n.r = (strichDraht(da).r || 0) + 1; delete n.po; }
        else if (q.po >= 0) n.i = freieKennung(q.i, ST.nach, ST.tot);
        else return;
        aus.push(n);
      });
      tinteSenden({ b: "zurueck", striche: aus, gr: korb[0].gr });
    } else if (l) tinteSenden({ b: "radier", i: l.i });
  }
  // Der juengste Griff in diesen Traegern, das zuletzt Entfernte zuerst.
  function korbLetzter(st, an) {
    var j = null;
    st.korb.forEach(function (q) { if (an[q.an] && !(j && j.kn > q.kn)) j = q; });
    return !j ? [] : st.korb.filter(function (q) { return q.gr === j.gr; }).sort(function (a, b) { return b.kn - a.kn; });
  }
  function tinteLeeren() {
    var ids = strichMenge().l.map(function (s) { return s.i; });
    if (ids.length) tinteSenden({ b: "loesch", ids: ids, gr: strichKennung(), nl: strichZuletzt(ids) });
  }
  // `sprecher.malen` von aussen: `{n, s, f, x, y}` mit eigener Strichnummer,
  // dazu `radier`, `loesch` und `weg` fuer die laufende oder die genannte
  // Folie. Ein Strich ist zu Ende, wenn der naechste beginnt oder nichts mehr
  // kommt.
  var MALEN = Object.create(null), MALEN_ID = "", MALEN_FRIST = 0;
  function tinteMalen(ev) {
    if (!ev) return;
    if (ev.i || ev.ids || ev.strich || ev.striche) { tinteSenden(ev); return; }
    var id = ev.n != null && MALEN[ev.n];
    // Dieselbe Nummer nach dem Ende oder dem Loeschen: ein neuer Strich.
    if (ev.n != null && !ev.b && (!id || !ST.nach[id] || ST.nach[id].fertig)) {
      id = MALEN[ev.n] = strichKennung();
    }
    if (MALEN_ID && MALEN_ID !== id) { strichEnde(MALEN_ID); MALEN_ID = ""; }
    var l = sicht(traeger(ev.s == null ? tinteFolie() : ev.s));
    if (ev.b === "loesch") {
      if (l.length) tinteSenden({ b: "loesch", ids: l.map(function (s) { return s.i; }) });
    } else if (ev.b === "weg") tinteZurueck();
    else if (ev.b === "radier") tinteSenden({ b: "radier", i: id });
    else {
      var p = strichPunkt(id, ev.f || farben(ev.s)[0], ev.x, ev.y);
      if (ev.s != null) p.an = traeger(ev.s);
      tinteSenden(p);
      MALEN_ID = id;
      clearTimeout(MALEN_FRIST);
      MALEN_FRIST = setTimeout(function () { strichEnde(MALEN_ID); MALEN_ID = ""; }, 400);
    }
  }

  // An SVG sized to the stage. The viewBox is the slide format itself, so
  // aspect ratio and stroke width work out without further calculation, and
  // the fractions are simply multiplied by width and height.
  // Der Textmarker bekommt sein eigenes SVG unter dem des Stifts (`m`). Es mischt
  // sich mit der Folie: So bleibt Schrift darunter lesbar, als laege er dahinter.
  // Das Mischen steht am SVG und nie am Strich, sonst dunkelten zwei uebereinander
  // nach. Auf dunklem Grund hellt er auf, mit abgedunkelter Farbe (`tsDunkel`).
  function tinteLeer(m, an) {
    var svg = document.createElementNS(NS, "svg");
    svg.setAttribute("viewBox", "0 0 " + CFG.width + " " + CFG.height);
    if (m) {
      svg.dataset.marker = "";
      svg.toggleAttribute("data-dunkel", svg.tsDunkel = grundArt(grundUnter(an)) > 0);
    }
    return svg;
  }
  // Der Grund unter einem Traeger, gleich auf welcher Folie er liegt.
  function grundUnter(an) {
    var n = an.slice(an.indexOf(":") + 1), el = /^flaeche:/.test(an) && (FL_NACH[n] || [])[0];
    if (/^tafel:/.test(an)) return TAFEL_EL ? TAFEL_EL.dataset.papier : "#ffffff";
    if (el && el.dataset.flGrund) return el.dataset.flGrund;
    var f = el ? el.closest(".ts-slide") : SLIDES[SCHLUESSEL.indexOf(n)];
    return f ? folienGrund(f) : "#ffffff";
  }
  // Die Ebene der Folie, 0 der Stift, 1 der Marker. Dessen bleibt leer, bis einer da ist.
  function tinteEbene(m) {
    var wo = m ? MARK : INK, svg = TINTE_SVG[m];
    if (svg && svg.parentNode === wo) return svg;
    wo.textContent = "";
    wo.appendChild(svg = TINTE_SVG[m] = tinteLeer(m, tinteHier()));
    if (m) wo.toggleAttribute("data-dunkel", svg.tsDunkel);
    return svg;
  }

  // Malt einen Strich in seinen Knoten `n`; fehlt der, entsteht er. Je Buendel
  // aendern sich nur Attribute. Ein zerschnittener ist ein `path`, jeder andere eine
  // `polyline`. Ein laufender zeigt schon die Kurve, die beim Loslassen bleibt. `k`
  // rechnet auf Papier zurueck: dort steht die Folie ganz da, auch wenn beim
  // Zeichnen die Kamera herangefahren war.
  function tinteStrich(s, svg, n, k) {
    var mass = traegerMass(s.an), v = k || [0, 0, 1, 1];
    var wege = stuecke(s.fertig ? s.punkte : strichKurve(s.punkte, mass)).map(function (t) {
      var l = t.map(function (p) {
        return ((v[0] + p.x * v[2]) * mass[0]).toFixed(1) + "," + ((v[1] + p.y * v[3]) * mass[1]).toFixed(1);
      });
      // Ein einzelner Punkt ist ein Tupfer: Erst mit einem zweiten an derselben
      // Stelle malen ihn die runden Enden.
      return (l[1] ? l : l.concat(l)).join(" ");
    }), art = wege.length > 1 ? "path" : "polyline";
    if (!n || n.parentNode !== svg || n.localName !== art) {
      var alt = n && n.parentNode === svg && n;
      n = document.createElementNS(NS, art);
      n.setAttribute("fill", "none");
      n.setAttribute("stroke-linecap", "round");
      n.setAttribute("stroke-linejoin", "round");
      if (alt) svg.replaceChild(n, alt); else svg.appendChild(n);
    }
    n.setAttribute("stroke-width", s.w * v[2]);
    n.setAttribute("stroke", !svg.tsDunkel ? s.farbe : "#" + s.farbe.slice(1, 7).replace(/../g, function (h) {
      return ("0" + Math.round(parseInt(h, 16) * .34).toString(16)).slice(-2);
    }));
    if (art === "path") n.setAttribute("d", "M" + wege.join("M")); else n.setAttribute("points", wege[0]);
    return n;
  }

  // The strokes of the running slide into the layer, everything else out.
  // If the right slide is already sitting there, there is nothing to do.
  function tinteStand() {
    if (!TINTE_AN || !INK || current < 0 || !STEPS[current]) return;
    var an = tinteHier();
    if (an === TINTE_FOLIE && TINTE_SVG[0] && TINTE_SVG[0].parentNode === INK) return;
    TINTE_FOLIE = an;
    TINTE_SVG = [];
    MARK.textContent = "";
    MARK.removeAttribute("data-dunkel");
    tinteEbene(0);
    (tafelHier() ? flStriche(an) : sicht(an)).forEach(function (s) { s.knoten = tinteStrich(s, tinteEbene(s.m ? 1 : 0)); });
  }
  function tinteNeu() { TINTE_FOLIE = ""; tinteStand(); }
  // Was die Ebene zeigt: eingefroren nicht das, worauf inzwischen geschrieben wird.
  function tinteHier() {
    if (FL_FROST && FL_FROST.leer) return "";
    return tafelHier() ? "tafel:" + tafelHier() : traeger(tinteFolie());
  }

  // Die Striche einer Folie fuer Standbilder: Vorschau, Uebersicht, Druck. Zurueck
  // kommen kein, ein oder zwei SVG, das des Markers zuerst -- ein Deck ohne Striche
  // bekommt keinen Knoten mehr als bisher. Mit `papier`, im Druck, zaehlt auch der
  // Ausschnitt der Kamera.
  function tinteSvg(an, klasse, papier, l) {
    var aus = [];
    l = l || sicht(an);
    [1, 0].forEach(function (m) {
      var hier = l.filter(function (s) { return !!s.m === !!m; });
      if (!hier.length) return;
      var svg = tinteLeer(m, an);
      svg.tsK = Object.create(null);
      svg.setAttribute("class", klasse);
      hier.forEach(function (s) { svg.tsK[s.i] = tinteStrich(s, svg, null, papier && s.k); });
      aus.push(svg);
    });
    return aus;
  }
  function kontrast(a, b) {
    var h = [a, b].map(function (f) {
      return [.2126, .7152, .0722].reduce(function (z, m, i) {
        var c = parseInt(f.slice(1 + 2 * i, 3 + 2 * i), 16) / 255;
        return z + m * (c <= .03928 ? c / 12.92 : Math.pow((c + .055) / 1.055, 2.4));
      }, .05);
    });
    return Math.max(h[0], h[1]) / Math.min(h[0], h[1]);
  }
  // Die Farbe unter den Strichen: Typst malt zuerst den Grund der Folie.
  function folienGrund(f) {
    if (f.tsGrund) return f.tsGrund;
    var g = f.querySelector(".ts-bg svg [fill]:not([fill=none])");
    g = g && g.getAttribute("fill");
    return (f.tsGrund = /^#[0-9a-f]{6}/i.test(g) ? g : "#ffffff");
  }
  function tinteAufBild(m, i) {
    m.querySelectorAll(".ts-tinte").forEach(function (x) { x.remove(); });
    tinteSvg(traeger(i), "ts-tinte").forEach(function (x) { m.appendChild(x); });
    lueckenStellen(m, m.tsSchritt);
    daStellen(m);
  }
  // Nur was gerade zu sehen ist; die Uebersicht holt den Rest beim Aufgehen.
  function bilderTinte() {
    var vor = ROLLE === "speaker" && ELN.vorBild && ELN.vorBild.querySelector(".ts-mini");
    if (vor) tinteAufBild(vor, TAFEL ? tinteFolie() : weiter(current).slide);
    if (OVERVIEW.dataset.on) { minis.forEach(tinteAufBild); tafelnZaehlen(); }
  }

  function tinteFolie() {
    return (current >= 0 && STEPS[current]) ? STEPS[current].slide : -1;
  }

  // A single event into the stock: either a point, or a command. Both run
  // through the same stream so the order holds. A `sende` alongside the
  // stream would arrive before the still-pending bundle, and a delete would
  // overtake the points it was supposed to delete.
  //
  // `st` ist meist der geltende Stand, nach einem Wechsel fuer zwei Sekunden
  // auch der vorige. Zurueck kommt, ob sich dort etwas Fertiges geaendert hat;
  // ein blosser Punkt zaehlt nicht.
  function tinteNimm(ev, schmutz, st) {
    if (!ev) return false;
    if (ev.b === "radier" || ev.b === "loesch") {
      var ids = ev.b === "radier" ? [ev.i] : Array.isArray(ev.ids) ? ev.ids : [];
      var weg = [];
      ids.forEach(function (i) {
        if (!STRICH_MUSTER.test(i) || st.tot[i]) return;
        // Auch einer, den dieses Fenster nie gesehen hat: er kaeme sonst noch.
        st.tot[i] = 1; st.dok.geloescht.push(i);
        if (st.nach[i]) weg.push(st.nach[i]);
      });
      if (!weg.length) return false;
      var gr = ev.b === "loesch" ? String(ev.gr || ids[0]) : ev.gr;
      weg.forEach(function (s) {
        var po = st.liste.indexOf(s);
        if (gr) korbTun(st, s, gr, po);
        st.liste.splice(po, 1);
        delete st.nach[s.i];
      });
      korbNach(st, gr, ev.nl);
      st.sicht = null;
      return true;
    }
    if (ev.b === "zurueck") {
      var da = false;
      (Array.isArray(ev.striche) ? ev.striche : []).forEach(function (q) {
        // Eine Abschrift: Das Ereignis selbst geht noch hinueber.
        q = strichPruefen(q && kopie(q));
        if (!q || st.tot[q.i]) return;
        var po = q.po, s = st.nach[q.i];
        delete q.o; delete q.po;
        if (!s) strichDazu(st, strichAus(q), po);
        else if (strichNeuer(q, strichDraht(s))) strichTausch(st, s, q);
        else return;
        da = true;
      });
      st.korb = st.korb.filter(function (q) { return !ev.gr || q.gr !== ev.gr; });
      return da;
    }
    if (ev.b === "ende") {
      var q = strichPruefen(ev.strich), s = q && st.nach[q.i];
      if (!q || st.tot[q.i]) return false;
      delete q.o;
      if (!s) strichDazu(st, s = strichAus(q));
      else if (!strichNeuer(q, strichDraht(s))) return false;
      else {
        if (ev.gr) { korbTun(st, s, ev.gr); korbNach(st, ev.gr, ev.nl); }
        s = strichTausch(st, s, q);
      }
      schmutz.push(s);
      return true;
    }
    if (ev.b || typeof ev.x !== "number" || typeof ev.y !== "number"
        || !STRICH_MUSTER.test(ev.i) || !traegerGut(ev.an) || st.tot[ev.i]) return false;
    var l = st.nach[ev.i];
    if (!l) {
      l = strichAus({ i: ev.i, an: ev.an, f: farbHex(ev.f), w: breiteGut(ev.w),
                      s: ev.s, m: ev.m === 1 ? 1 : undefined, p: [], o: 1 });
      strichDazu(st, l);
    }
    // Ein Nachzuegler hinter seinem eigenen `ende` hat nichts mehr beizutragen.
    if (l.fertig) return false;
    l.punkte.push({ x: ev.x, y: ev.y });
    PUNKT_ZULETZT = Date.now();
    schmutz.push(l);
    return false;
  }
  // Was nach dem Griff `gr` als letzter Strich dasteht, gilt fuer den ganzen Griff.
  function korbNach(st, gr, nl) {
    if (gr) st.korb.forEach(function (q) { if (q.gr === gr) q.nl = String(nl || ""); });
  }
  var PUNKT_ZULETZT = 0;   // wann zuletzt jemand zeichnete

  // A whole bundle at once, and only drawn afterward.
  function tinteBuendel(liste) {
    if (!INK || !liste || !liste.length) return;
    TINTE_AN = 1;
    var schmutz = [], neu = false, umbau = false, st = ST, tafeln = Object.create(null);
    for (var i = 0; i < liste.length; i++) {
      var vorher = st.liste.length;
      if (tinteNimm(liste[i], schmutz, st)) { dokAnders(st); neu = true; }
      if (st.liste.length < vorher || (liste[i] || {}).b === "zurueck") umbau = true;
    }
    if (umbau) { tinteNeu(); if (STEPS[current]) lueckenStellen(SLIDES[STEPS[current].slide], STEPS[current].step); }
    else tinteStand();
    var hier = FL_FROST && tafelHier() ? "" : tinteHier();
    schmutz.forEach(function (s, i) {
      if (/^tafel:/.test(s.an)) tafeln[s.an.slice(6)] = 1;
      if (/^flaeche:/.test(s.an) && st.nach[s.i] === s && schmutz.indexOf(s) === i) flLinie(s);
      if (s.an === hier && st.nach[s.i] === s && schmutz.indexOf(s) === i) {
        s.knoten = tinteStrich(s, tinteEbene(s.m ? 1 : 0), s.knoten);
      }
    });
    // Ein anderes Pult schloss die Tafel, bevor dieser Strich ankam: Sie bleibt.
    if (ROLLE !== "speaker") for (var t in tafeln) {
      if (!ST.dok.tafeln[t] || ST.dok.tafeln[t].weg) eintragSetzen("tafeln", t, { weg: false });
    }
    if (neu) { bilderTinte(); leisteMalen(); }
  }
  horch("tinte", function (d) { if (Array.isArray(d.punkte)) tinteBuendel(d.punkte); });

  // ── Das Dokument einer Klasse ─────────────────────────────────────────────
  //
  // Format v1, eines je Deck und Klasse, dasselbe im Speicher, in der Datei der
  // App, in einer gesicherten Datei und als Eingabe fuer Typst. Was diese
  // Fassung nicht kennt, bleibt darin stehen: geaendert wird das Objekt, nicht
  // neu gebaut.
  var DOK_ART = "typstage-klasse";
  var KENNUNG = /^[a-z0-9]{6}$/;
  var STRICH_MUSTER = /^[a-z0-9]{6}-[0-9]{1,6}(\.[0-9]{1,3})?$/;
  var TAFEL_MUSTER = /^tafel-[a-z0-9]{6}-[0-9]{1,6}$/;

  function kopie(o) { return JSON.parse(JSON.stringify(o)); }
  function nameGut(n) {
    return typeof n === "string" && n.length > 0 && n.length <= 200
      && !/[\u0000-\u001f\u007f-\u009f]/.test(n)
      && n !== "__proto__" && n !== "constructor" && n !== "prototype";
  }
  function traegerGut(an) {
    var m = typeof an === "string" && /^(folie|flaeche|tafel):([^]+)$/.exec(an);
    return !!m && (m[1] === "tafel" ? TAFEL_MUSTER.test(m[2]) : nameGut(m[2]));
  }
  function farbHex(f) {
    f = String(f || "").toLowerCase();
    if (/^#[0-9a-f]{3}$/.test(f)) f = f.replace(/[0-9a-f]/g, "$&$&");
    return /^#[0-9a-f]{6}([0-9a-f]{2})?$/.test(f) ? f : "#eb5e28";
  }
  function breiteGut(w) { return w > 0 && w <= 100 ? +w : STRICH_PT; }
  function strichPruefen(q) {
    if (!q || typeof q !== "object" || !STRICH_MUSTER.test(q.i) || !traegerGut(q.an)
        || !Array.isArray(q.p) || q.p.length < 2 || q.p.length % 2
        || q.p.length > 2 * STRICH_MAX || !q.p.every(Number.isFinite)) return null;
    q.f = farbHex(q.f); q.w = breiteGut(q.w); q.p = q.p.map(Math.round);
    if (!Array.isArray(q.k) || q.k.length !== 4 || !q.k.every(Number.isFinite)) delete q.k;
    if (q.m !== 1) delete q.m;
    if (!(Number.isInteger(q.r) && q.r > 0)) delete q.r;
    if (!Array.isArray(q.ab) || !q.ab.length || !q.ab.every(function (n, i) {
      return Number.isInteger(n) && n > (i && q.ab[i - 1]) && n < q.p.length / 2;
    })) delete q.ab;
    return q;
  }
  // Ein Verzeichnis aus fremder Hand: nur brauchbare Namen, und keiner davon
  // trifft je auf etwas Geerbtes.
  function verzeichnis(o, muster) {
    var aus = Object.create(null);
    if (o && typeof o === "object" && !Array.isArray(o)) Object.keys(o).forEach(function (n) {
      var e = o[n];
      if (!(muster ? muster.test(n) : nameGut(n)) || !e || typeof e !== "object") return;
      if ("r" in e && !(e.r >= 0)) e.r = 0;
      if ("von" in e && !KENNUNG.test(e.von)) e.von = "";
      aus[n] = e;
    });
    return aus;
  }

  function dokLeer(k, name) {
    return { v: 1, art: DOK_ART, ep: zufall(), rev: 0, von: FENSTER,
             deck: dateiName(), titel: TITEL,
             klasse: { id: k || "", name: name || "" }, stand: zeitStempel(),
             format: [CFG.width, CFG.height],
             folien: Object.create(null), texte: Object.create(null), striche: [],
             geloescht: [], luecken: Object.create(null), tafeln: Object.create(null),
             sammlungen: Object.create(null), verdraengt: [], verworfen: [] };
  }
  function dateiName() {
    var n = location.pathname.split("/").pop();
    try { return decodeURIComponent(n); } catch (x) { return n; }
  }
  function zeitStempel() {
    var d = new Date(jetzt()), z = -d.getTimezoneOffset();
    return new Date(d.getTime() + z * 60000).toISOString().slice(0, 19)
      + (z < 0 ? "-" : "+") + ("0" + (Math.abs(z) / 60 | 0)).slice(-2)
      + ":" + ("0" + Math.abs(z) % 60).slice(-2);
  }

  // Ein Dokument von aussen, aus der Ablage oder aus einem anderen Fenster:
  // `{ok, dok}` oder `{ok: false, grund}`. Ein neueres wird nie angefasst.
  // Einzelnes Unbrauchbares faellt heraus, das Uebrige gilt.
  function dokPruefen(o) {
    if (!o || typeof o !== "object" || o.art !== DOK_ART || !(o.v >= 1)) {
      return { ok: false, grund: "kaputt" };
    }
    if (o.v > 1) return { ok: false, grund: "neuer" };
    if (!KENNUNG.test(o.ep)) o.ep = zufall();
    if (!KENNUNG.test(o.von)) o.von = FENSTER;
    o.rev = o.rev >= 0 && isFinite(o.rev) ? Math.round(o.rev) : 0;
    if (!o.klasse || typeof o.klasse !== "object") o.klasse = { id: "", name: "" };
    o.striche = (Array.isArray(o.striche) ? o.striche : []).map(strichPruefen).filter(Boolean);
    o.geloescht = (Array.isArray(o.geloescht) ? o.geloescht : [])
      .filter(function (i) { return STRICH_MUSTER.test(i); }).slice(-TOTE_MAX);
    ["folien", "texte", "luecken", "sammlungen"].forEach(function (a) { o[a] = verzeichnis(o[a]); });
    o.tafeln = verzeichnis(o.tafeln, TAFEL_MUSTER);
    // Striche auf einer Tafel, von der sonst nichts da ist: sie bleiben erreichbar.
    o.striche.forEach(function (q) {
      var t = /^tafel:/.test(q.an) && q.an.slice(6);
      if (!t || !TAFEL_MUSTER.test(t)) return;
      if (!o.tafeln[t]) o.tafeln[t] = { r: 1, von: o.von };
      if (o.tafeln[t].weg) o.tafeln[t].weg = false;
    });
    for (var b in EINTRAG) for (var n in o[b]) eintragPruefen(b, o[b][n]);
    o.verdraengt = (Array.isArray(o.verdraengt) ? o.verdraengt : [])
      .filter(function (x) { return x && typeof x.t === "string"; }).slice(-20);
    o.verworfen = (Array.isArray(o.verworfen) ? o.verworfen : [])
      .filter(function (x) { return typeof x === "string"; }).slice(-200);
    if (!nameGut(o.bis)) delete o.bis;
    if (!o.zuletzt || !nameGut(o.zuletzt.f)) delete o.zuletzt;
    formatAngleichen(o);
    return { ok: true, dok: o };
  }
  // Das Deck hat seit dem letzten Mal ein anderes Format: mittig einpassen, wie
  // auf Papier.
  function formatAngleichen(o) {
    var f = o.format, W = CFG.width, H = CFG.height;
    if (Array.isArray(f) && f[0] > 0 && f[1] > 0
        && (Math.abs(f[0] - W) > 0.1 || Math.abs(f[1] - H) > 0.1)) {
      var m = Math.min(W / f[0], H / f[1]);
      var x0 = (W - f[0] * m) / 2, y0 = (H - f[1] * m) / 2;
      o.striche.forEach(function (q) {
        if (/^flaeche:/.test(q.an)) return;
        q.p = packen(auspacken(q.p, [1, 1]).map(function (p) {
          return { x: p.x * m + x0, y: p.y * m + y0 };
        }), [1, 1]);
        q.w = +(q.w * m).toFixed(2);
        // Der Ausschnitt zieht mit: Er sagt Papier, wo auf der Folie diese Punkte
        // liegen, und der Rand, um den sie eben rueckten, zaehlt dort nicht.
        if (q.k) q.k = [(q.k[0] * f[0] * m + x0 * (1 - q.k[2])) / W,
                        (q.k[1] * f[1] * m + y0 * (1 - q.k[3])) / H, q.k[2], q.k[3]];
      });
    }
    o.format = [W, H];
  }

  // Der Stand als Dokument. Auf der Leitung und in der Ablage traegt ein Strich,
  // an dem noch gezeichnet wird, `o: 1`: Ohne das hielte ihn, wer ihn liest, fuer
  // fertig, und der halbe verdraengte den ganzen (`vereinige`). Eine gesicherte
  // Datei und das PDF brauchen das Zeichen nicht.
  function dokAbschrift(st, leitung) {
    var d = Object.assign({}, st.dok), texte = Object.create(null);
    d.striche = st.liste.filter(function (s) { return s.punkte.length; }).map(function (s) {
      var q = strichDraht(s);
      if (q.o && !leitung) delete q.o;
      return q;
    });
    d.geloescht = st.dok.geloescht.slice(-TOTE_MAX);
    for (var n in st.tb) {
      var t = st.tb[n];
      if (t.r || t.t !== null || t.z || t.f) texte[n] = Object.assign({}, st.dok.texte[n], t);
    }
    d.texte = texte;
    d.folien = folienBuch(d);
    return d;
  }
  // Titel, Nummer und Anzahl der gleichnamigen zu jeder Folie, auf der etwas
  // steht. Danach erkennt man sie wieder, wenn das Deck sich geaendert hat; was
  // schon dasteht, bleibt darum stehen.
  function gleiche(k) {
    function ohne(x) { return x.replace(/~[0-9]+$/, ""); }
    return SCHLUESSEL.filter(function (x) { return ohne(x) === ohne(k); }).length;
  }
  // Die Folie, nach der eine Luecke oder Flaeche ohne eigenen Namen heisst.
  function folieImNamen(n) { return (/^(.*)\/[la][0-9]+$/.exec(n) || [])[1] || ""; }
  function folienBuch(d) {
    var buch = Object.assign(Object.create(null), d.folien);
    function dazu(k) {
      var i = SCHLUESSEL.indexOf(k), e = buch[k];
      // Eine andere Anzahl als beim Zeichnen bleibt stehen, bis jemand gesagt
      // hat, dass die Striche richtig liegen (`offenes`).
      if (i < 0 || (e && e.gleiche && e.gleiche !== gleiche(k))) return;
      buch[k] = Object.assign({}, e, { titel: SLIDES[i].dataset.titel || "", nr: i + 1,
                                       gleiche: gleiche(k) });
    }
    d.striche.forEach(function (q) {
      if (/^folie:/.test(q.an)) dazu(q.an.slice(6));
      else if (/^flaeche:/.test(q.an)) dazu(folieImNamen(q.an.slice(8)));
      else if (/^tafel:/.test(q.an)) dazu((d.tafeln[q.an.slice(6)] || {}).nach);
    });
    for (var n in d.luecken) if (!d.luecken[n].weg) dazu(folieImNamen(n));
    if (d.zuletzt) dazu(d.zuletzt.f);
    if (d.bis) dazu(d.bis);
    return buch;
  }

  // Hoehere Fassung gewinnt, bei gleicher das groessere Fenster. Fuer Texte,
  // Luecken, Tafeln, Sammlungen und deren Eintraege.
  function eintragNeuer(a, b) {
    var ra = +a.r || 0, rb = b ? +b.r || 0 : -1;
    return ra !== rb ? ra > rb : String(a.von || "") > String((b || {}).von || "");
  }

  // Zwei Staende derselben Epoche zu einem. Nie ersetzt einer den anderen, nur
  // weil er oefter geaendert wurde: ein iPad, das kurz ohne Netz war, hat
  // Striche, die die Buehne nicht kennt, und umgekehrt. `neu` sagt, ob `b` zu
  // `a` etwas beitrug; nur dann zaehlt `rev` weiter.
  function vereinige(a, b) {
    var neu = false, tot = Object.create(null), nach = Object.create(null);
    var d = Object.assign({}, b, a);
    a.geloescht.forEach(function (i) { tot[i] = 1; });
    d.geloescht = a.geloescht.concat(b.geloescht.filter(function (i) {
      return !tot[i] && (tot[i] = neu = 1);
    }));
    d.striche = a.striche.filter(function (q) { return !tot[q.i]; });
    d.striche.forEach(function (q, i) { nach[q.i] = i; });
    b.striche.forEach(function (q) {
      if (tot[q.i]) return;
      var i = nach[q.i], h = d.striche[i];
      if (!h) { nach[q.i] = d.striche.push(q) - 1; neu = true; return; }
      if (strichNeuer(q, h)) { d.striche[i] = q; neu = true; }
    });
    d.verworfen = a.verworfen.concat(b.verworfen.filter(function (x) {
      return a.verworfen.indexOf(x) < 0 && (neu = true);
    })).slice(-200);
    d.verdraengt = a.verdraengt.slice();
    b.verdraengt.forEach(function (x) {
      if (!d.verdraengt.some(function (y) {
        return y.art === x.art && y.name === x.name && y.t === x.t;
      })) { d.verdraengt.push(x); neu = true; }
    });
    function mische(x, y, art, feld) {
      var aus = Object.assign(Object.create(null), x);
      Object.keys(y || {}).forEach(function (n) {
        var alt = aus[n], sieg = !alt || eintragNeuer(y[n], alt);
        if (art && alt && typeof alt.t === "string" && typeof y[n].t === "string"
            && alt.t && y[n].t && alt.von !== y[n].von
            // Steht die eine ganz in der anderen, fehlt nachher nichts.
            && (sieg ? y[n].t.indexOf(alt.t) : alt.t.indexOf(y[n].t)) < 0) {
          // Zwei Haende am selben Feld: die unterlegene Fassung geht nicht verloren.
          var v = { art: art, name: n, t: sieg ? alt.t : y[n].t, zeit: zeitStempel() };
          if (!d.verdraengt.some(function (z) {
            return z.art === art && z.name === n && z.t === v.t;
          })) { d.verdraengt.push(v); neu = true; }
        }
        if (art === "werte" && alt && alt.von !== y[n].von) {
          // Zwei Staende derselben Gruppe: Was der unterlegene anders hatte, bleibt lesbar.
          var g = sieg ? y[n] : alt, u = sieg ? alt : y[n], rest = {};
          for (var f in g.weg ? {} : u.roh) if (daZahl(u.roh[f]) !== daZahl((g.roh || {})[f])) rest[f] = u.roh[f];
          if (Object.keys(rest).length && !u.weg) {
            var zeile = daZeile(DA_DEF[feld], Object.assign({}, u, { roh: rest }));
            if (!d.verdraengt.some(function (z) { return z.art === art && z.name === feld && z.t === zeile; })) {
              d.verdraengt.push({ art: art, name: feld, t: zeile, zeit: zeitStempel() }); neu = true;
            }
          }
        }
        if (sieg) { aus[n] = y[n]; neu = true; }
        // Nur auf- oder zugedeckt, und die andere Seite hat Text: der bleibt.
        if (art === "luecke" && alt && !aus[n].weg && typeof aus[n].t !== "string") {
          var t = (sieg ? alt : y[n]).t;
          if (t) { aus[n] = Object.assign({}, aus[n], { t: t }); neu = true; }
        }
      });
      return aus;
    }
    d.texte = mische(a.texte, b.texte, "text");
    d.luecken = mische(a.luecken, b.luecken, "luecke");
    d.tafeln = mische(a.tafeln, b.tafeln);
    d.sammlungen = mische(a.sammlungen, b.sammlungen);
    for (var s in d.sammlungen) {
      if (!a.sammlungen[s] || !b.sammlungen[s]) continue;
      d.sammlungen[s] = Object.assign({}, d.sammlungen[s],
        { eintraege: mische(a.sammlungen[s].eintraege, b.sammlungen[s].eintraege, "werte", s) });
    }
    d.folien = Object.assign(Object.create(null), b.folien, a.folien);
    d.verdraengt = d.verdraengt.filter(function (x) {
      return d.verworfen.indexOf(verdraengtId(x)) < 0;
    }).slice(-20);
    d.rev = neu ? Math.max(a.rev, b.rev) + 1 : a.rev;
    return { dok: d, neu: neu };
  }

  // Den Inhalt von `b` hinter den von `a`: ein Entwurf kommt zu seiner Klasse.
  // Anders als beim Vereinigen sind das zwei verschiedene Dokumente.
  function dokAnhaengen(a, b) {
    var da = Object.create(null), tot = Object.create(null);
    a.geloescht.forEach(function (i) { tot[i] = 1; });
    a.striche.forEach(function (q) { da[q.i] = 1; });
    a.striche = a.striche.slice();
    b.striche.forEach(function (q) {
      if (da[q.i]) return;
      // Hier schon einmal geloescht und jetzt wieder gewollt: ein neuer Strich.
      if (tot[q.i]) q = Object.assign({}, q, { i: freieKennung(q.i, da, tot) });
      da[q.i] = 1; a.striche.push(q);
    });
    for (var n in b.texte) {
      var alt = a.texte[n], neu = b.texte[n];
      // Schon einmal angehaengt, oder es ist dasselbe.
      if (!neu.t || (alt && alt.t && alt.t.slice(-neu.t.length) === neu.t)) continue;
      var t = textDazu(alt && alt.t, neu.t);
      if (t.length > TB_MAX) {
        b.verdraengt = b.verdraengt.concat({ art: "text", name: n, t: neu.t, zeit: zeitStempel() });
        continue;
      }
      a.texte[n] = Object.assign({}, alt || neu, {
        t: t, r: ((alt || neu).r || 0) + 1, von: FENSTER });
    }
    // In einer Luecke gilt, was die Klasse hat. Der andere Text liegt daneben.
    var l = Object.assign(Object.create(null), b.luecken, a.luecken);
    for (var g in b.luecken) {
      var x = a.luecken[g], y = b.luecken[g];
      if (!x || y.weg || !y.t || x.t === y.t) continue;
      if (x.weg) l[g] = Object.assign({}, y, { r: (+x.r || 0) + 1, von: FENSTER });
      else if (!x.t) l[g] = Object.assign({}, x, { t: y.t, r: (+x.r || 0) + 1, von: FENSTER });
      else b.verdraengt = b.verdraengt.concat({ art: "luecke", name: g, t: y.t, zeit: zeitStempel() });
    }
    a.luecken = l;
    // Eine Sammlung zieht nur in eine leere. Zwei Messreihen zu mischen hiesse
    // raten; was die Klasse nicht nimmt, bleibt als Text daneben liegen.
    var sa = Object.assign(Object.create(null), a.sammlungen);
    for (var sn in b.sammlungen) {
      var bs = b.sammlungen[sn];
      if (!daVoll(bs)) continue;
      if (!daVoll(sa[sn])) sa[sn] = Object.assign({}, bs, { r: Math.max(+bs.r || 0, sa[sn] ? +sa[sn].r || 0 : 0) + 1, von: FENSTER });
      else if (JSON.stringify(sa[sn].eintraege) !== JSON.stringify(bs.eintraege)) {
        b.verdraengt = b.verdraengt.concat({ art: "werte", name: sn, t: daAlsText(sn, bs), zeit: zeitStempel() });
      }
    }
    a.sammlungen = sa;
    ["tafeln", "folien"].forEach(function (art) {
      a[art] = Object.assign(Object.create(null), b[art], a[art]);
    });
    a.verdraengt = a.verdraengt.concat(b.verdraengt).slice(-20);
    a.rev = Math.max(a.rev, b.rev) + 1;
    return a;
  }
  function textDazu(alt, neu) {
    return (alt || "").trim() ? alt.replace(/\s+$/, "") + "\n\n" + neu : neu;
  }
  function freieKennung(i, da, tot) {
    do i = strichNachfolger(i); while (da[i] || tot[i]);
    return i;
  }
  function verdraengtId(x) {
    return x.name + "/" + pruefsumme(x.art + "/" + x.t);
  }
  // Steht in einem Dokument etwas, das jemand gemacht hat?
  function dokVoll(d) {
    return d.striche.length > 0 || Object.keys(d.texte).some(function (n) { return d.texte[n].t; })
      // Eine leere Tafel und eine wieder zugedeckte Luecke sind nichts.
      || Object.keys(d.luecken).some(function (n) { var e = d.luecken[n]; return !e.weg && (e.auf || e.t); })
      || Object.keys(d.sammlungen).some(function (n) { return daVoll(d.sammlungen[n]); });
  }

  // ── Klasse: der Automat der Buehne ────────────────────────────────────────
  //
  // Dasselbe Deck in der 7a und in der 7b, und keine sieht etwas von der
  // anderen. Welche gerade dran ist, bestimmt allein die Buehne:
  //
  //   laedt   die Ablage wird gelesen, nichts steht fest
  //   ohne    keine Klasse; wer nie eine anlegt, bleibt fuer immer hier
  //   fest    eine Klasse ist gewaehlt
  //   fragt   es gibt Klassen, aber fuer jetzt ist keine gewaehlt
  //
  // Ein Pult wuenscht (`klassenwahl`), die Buehne entscheidet und sagt allen,
  // was gilt (`klassenstand`), und was dasteht (`stand`). Umgestellt wird ein
  // Pult nur durch `stand`, also Klasse und Inhalt in einem Zug.
  var KL = { z: "laedt", k: null, name: "", nr: 0, tag: "", liste: [], ablage: "ok",
             fehler: Object.create(null), still: 0, weg: 0, spaet: 0, letzte: "" };
  var ALT = null;       // der vorige Stand, noch zwei Sekunden lang erreichbar
  var RUECK = null;     // was `leeren` oder `laden` wegnahm: {st, ersetzt}
  var ABZUG = null;     // wie die Klasse bei der Wahl oder nach der Pause aussah: {dok, t, rev}
  var WARTEND = [];     // Inhalte, die waehrend des Ladens kamen
  var VORRANG = "";     // die Sitzung einer Buehne, die mit einer anderen Klasse kam
  var GEHOERT = 0;      // wann dieses Pult die Buehne zuletzt hoerte
  var zugAus = function () {};   // beendet den laufenden Strich (`zeichnen`)

  function heute() {
    var d = new Date(jetzt());
    return d.getFullYear() + "-" + ("0" + (d.getMonth() + 1)).slice(-2)
      + "-" + ("0" + d.getDate()).slice(-2);
  }
  var KL_MERK = "ts-klasse:" + location.pathname;
  // Ueber ein Neuladen hinweg, nur in diesem Tab und nur am selben Tag. Gelesen
  // wird es allein von der Buehne; das Pult schreibt mit, weil eine Buehne, die
  // es selbst oeffnet, seinen Speicher erbt.
  function klMerken() {
    try {
      sessionStorage.setItem(KL_MERK, JSON.stringify({ k: ST.k, name: KL.name,
        tag: KL.tag, ep: ST.dok.ep }));
    } catch (x) {}
  }
  function klGemerkt() {
    var o = null;
    try { o = JSON.parse(sessionStorage.getItem(KL_MERK)); } catch (x) {}
    return o && typeof o.k === "string" && o.tag === heute() ? o : null;
  }
  // Ueberlebt das Neuladen der Buehne. Passt es nicht in den Speicher, beginnt
  // der Vergleich nach dem Neuladen von vorn.
  function abzugNeu(dok) {
    ABZUG = { dok: dok || kopie(dokAbschrift(ST)), t: jetzt(), rev: -1 };
    KL.neues = 0;
    try {
      sessionStorage.removeItem(KL_MERK + ":abzug");
      sessionStorage.setItem(KL_MERK + ":abzug", JSON.stringify({ k: ST.k, ep: ST.dok.ep, t: ABZUG.t, still: KL.still, dok: ABZUG.dok }));
    } catch (x) {}
  }
  // Nach dem Neuladen: Lag das letzte Sichern lange zurueck, war Pause.
  function abzugHolen() {
    var o = null, t = jetzt();
    try { o = JSON.parse(sessionStorage.getItem(KL_MERK + ":abzug")); } catch (x) {}
    var p = o && o.k === ST.k && o.ep === ST.dok.ep && (o.still || t - o.t < ABZUG_FRIST) && dokPruefen(o.dok);
    if (p && p.ok) { ABZUG = { dok: p.dok, t: o.t, rev: -1 }; KL.still = o.still ? 1 : 0; }
    else { KL.still = KL.zeit && t - KL.zeit > ABZUG_FRIST ? 1 : 0; abzugNeu(); }
    klassenstandSenden();
  }
  var ABZUG_FRIST = 1800000;

  // ── Die Ablage ──
  //
  // Wohin die Dokumente gehen. Alles darueber kennt nur diese vier Griffe, jeder
  // gibt eine Zusage:
  //   start()               {klassen: [{id, name, hier?}]}
  //   lies(k)               {doc, zweit?} · {doc: null} nur, wenn es nichts gibt · {fehler}
  //   schreib(k, doc, bei)  {ok} · {fehler: "konflikt", doc} · {fehler}
  //   leere(k, doc)         {ok} · {fehler}; `doc` tritt an die Stelle des alten
  // `k` ist die Klasse und "?" die Liste der Entwuerfe. Fehler heissen `voll`,
  // `gesperrt`, `rechte`, `kaputt`, `neuer`.
  var KLASSE_MUSTER = /^[\p{L}\p{N}][\p{L}\p{N} ._-]{0,23}$/u;
  var SP_KLASSE = "typstage:klasse:v1:" + location.pathname + ":";
  var SP_LISTE = "typstage:klassen:v1";
  var SP_ZULETZT = "typstage:klasse-zuletzt:" + location.pathname;
  var SP_WEG = "typstage:klasse-weg:v1:" + location.pathname;
  var SP_ENTWURF = "typstage:entwurf:v1:" + location.pathname;
  var ABLAGE_MAX = 3e6, ABLAGE_GROSS = 2e6;

  // Ausserhalb von Latin-1 zaehlt WebKit im Speicher jedes Zeichen doppelt, und
  // zwar fuer den ganzen Text; escaped nur dieses eine.
  function speicherText(o) {
    return JSON.stringify(o).replace(/[\u0100-\uffff]/g, function (c) {
      return "\\u" + ("000" + c.charCodeAt(0).toString(16)).slice(-4);
    });
  }
  function speicherFehler(x) {
    return x && (x.name === "QuotaExceededError" || x.name === "NS_ERROR_DOM_QUOTA_REACHED"
      || x.code === 22) ? "voll" : "gesperrt";
  }
  function speicherLies(n) {
    try { return JSON.parse(localStorage.getItem(n)); } catch (x) { return null; }
  }
  function ablageBrowser() {
    var letzt = Object.create(null);   // was dieses Fenster zuletzt las oder schrieb
    function ort(k) { return k === "?" ? SP_ENTWURF : SP_KLASSE + k; }
    function lies(k) { return (letzt[k] = localStorage.getItem(ort(k))); }
    // Die eine Rueckholkopie dieses Decks ist das Erste, was Platz macht.
    function setze(n, t) {
      try { localStorage.setItem(n, t); } catch (x) {
        if (n === SP_WEG || localStorage.getItem(SP_WEG) === null) throw x;
        localStorage.removeItem(SP_WEG);
        localStorage.setItem(n, t);
      }
    }
    // `nach` nennt das Dokument, das an seine Stelle trat.
    function weg(k, roh, neu) {
      var doc = roh;
      try { doc = JSON.parse(roh); } catch (x) {}
      localStorage.setItem(SP_WEG, speicherText({ k: k, nach: neu ? neu.ep : "", ersetzt: neu && dokVoll(neu) ? 1 : 0,
                                                  zeit: zeitStempel(), doc: doc }));
    }
    function ja(tun) {
      try { return Promise.resolve(tun()); } catch (x) { return Promise.resolve({ fehler: speicherFehler(x) }); }
    }
    return {
      // Ein anderes Fenster hat geschrieben, und dieses hat es zur Kenntnis genommen.
      gesehen: function (k, roh) { letzt[k] = roh; },
      start: function () { return ja(function () { return { klassen: [] }; }); },
      lies: function (k) { return ja(function () { return { doc: lies(k) }; }); },
      schreib: function (k, doc, beiseite) {
        return ja(function () {
          var t = speicherText(doc), da = localStorage.getItem(ort(k));
          if (t.length > ABLAGE_MAX) return { fehler: "voll" };
          if (da !== null && da !== letzt[k]) {
            if (!beiseite) { letzt[k] = da; return { fehler: "konflikt", doc: da }; }
          }
          if (beiseite && da !== null) weg(k, da);
          // Das Beiseitegelegte weicht nicht dem, was es verdraengt.
          if (beiseite) localStorage.setItem(ort(k), t); else setze(ort(k), t);
          letzt[k] = t;
          return { ok: true, gross: t.length > ABLAGE_GROSS };
        });
      },
      leere: function (k, doc) {
        return ja(function () {
          var t = speicherText(doc), da = localStorage.getItem(ort(k));
          if (t.length > ABLAGE_MAX) return { fehler: "voll" };
          if (da !== null) try { weg(k, da, doc); } catch (x) {
            // Kein Platz fuer zwei: erst das Neue, dann die Kopie.
            localStorage.removeItem(SP_WEG);
            localStorage.setItem(ort(k), t); letzt[k] = t;
            try { weg(k, da, doc); } catch (y) { localStorage.setItem(ort(k), da); letzt[k] = da; throw y; }
          }
          setze(ort(k), t);
          letzt[k] = t;
          return { ok: true };
        });
      }
    };
  }
  // Die Dateien neben dem Deck fuehrt die App. Ein Dokument geht als Text
  // hinueber, zurueck darf es Text oder Objekt sein.
  function ablageApp(bruecke) {
    var umzug = Object.create(null);
    function ruf(o) { return bruecke.postMessage(o); }
    function text(doc) { return JSON.stringify(doc); }
    function ort(k) { return k === "?" ? SP_ENTWURF : SP_KLASSE + k; }
    return {
      start: function () { return ruf({ tu: "start" }); },
      // Keine Datei, aber noch ein Dokument im Speicher, von einer App vor
      // dieser: es zieht um, und dort geht es erst, wenn die Datei steht.
      lies: function (k) {
        return ruf({ tu: "lies", k: k }).then(function (a) {
          var alt = null;
          if (a && !a.fehler && !a.doc) try { alt = localStorage.getItem(ort(k)); } catch (x) {}
          if (alt === null) return a;
          umzug[k] = 1;
          return { doc: alt, neu: 1 };
        });
      },
      schreib: function (k, doc, beiseite) {
        return ruf({ tu: "schreib", k: k, doc: text(doc), beiseite: !!beiseite }).then(function (a) {
          if (a && a.ok && umzug[k]) {
            delete umzug[k];
            try { localStorage.removeItem(ort(k)); } catch (x) {}
          }
          return a;
        });
      },
      leere: function (k, doc) { return ruf({ tu: "leere", k: k, doc: text(doc) }); }
    };
  }
  var APP = (function () {
    var b = null;
    try { b = window.webkit.messageHandlers.typstageApp; } catch (x) {}
    return b && b.postMessage && ROLLE !== "speaker" && !NUR_DRUCK ? b : null;
  })();
  var APP_START = null;
  var ABLAGE = APP ? ablageApp(APP) : ablageBrowser();
  var ABLAGE_FRIST = 5000;
  // Jeder Griff endet, notfalls als Fehler: eine Ablage, die nie antwortet, darf
  // die Buehne nicht anhalten.
  function griff(name, a, b, c) {
    return new Promise(function (fertig) {
      var um = false, uhr = setTimeout(function () { um = true; fertig({ fehler: "rechte" }); }, ABLAGE_FRIST);
      function aus(o) {
        clearTimeout(uhr); fertig(o || {});
        if (um && name === "start" && o && !o.fehler) klSpaeterStart(o);
      }
      try {
        Promise.resolve(ABLAGE[name](a, b, c)).then(aus, function () { aus({ fehler: "rechte" }); });
      } catch (x) { aus({ fehler: "gesperrt" }); }
    });
  }
  function dokLesen(roh) {
    try { if (typeof roh === "string") roh = JSON.parse(roh); } catch (x) { roh = null; }
    return dokPruefen(roh);
  }
  // Und ein Dokument kommt geprueft heraus.
  function ablage(name, a, b, c) {
    return griff(name, a, b, c).then(function (o) {
      if (!o.doc) return o;
      var p = dokLesen(o.doc);
      // Ein fremder Schreiber hinterliess Unlesbares: Das geht beiseite, nicht
      // verloren (`dokAblegen`).
      if (!p.ok) return { fehler: name === "schreib" ? "konflikt" : p.grund };
      o.doc = p.dok;
      // Dieselbe Epoche an zwei Orten, neben dem Deck und im Ausweichordner:
      // beides behalten. Die App raeumt den einen Ort danach auf.
      var z = o.zweit && dokLesen(o.zweit);
      if (z && z.ok && z.dok.ep === o.doc.ep) {
        var v = vereinige(o.doc, z.dok);
        o.doc = v.dok; o.neu = v.neu;
      }
      return o;
    });
  }

  // Etwas Fertiges hat sich geaendert. Nur die Buehne legt ab.
  var ABLEGEN_BALD = 0, ABLEGEN_BIS = 0, ABLEGEN_KETTE = Promise.resolve("");
  function dokAnders(st) {
    st.dok.rev++; st.dok.von = FENSTER; st.dok.stand = zeitStempel();
    st.neu = 1;
    // „noch 7a?“ bleibt stehen, bis jemand antwortet: Der erste Strich der naechsten
    // Klasse ist keine Antwort.
    if (!KL.still) KL.regung = jetzt();
    if (st === ST) BIS.sprung = 0;   // wer hier schreibt, ist nicht bloss vorbeigesprungen
    if (ROLLE !== "speaker") {
      if (st === ST) dokSchreibenBald();
      else setTimeout(function () { dokSchreiben(st); }, 300);
    }
  }
  // 600 ms nach der letzten Aenderung, spaetestens fuenf Sekunden nach der ersten,
  // oder nach `hoechstens`: Was ein iPad als angekommen liest, soll bald sicher sein.
  function dokSchreibenBald(warte, hoechstens) {
    var t = Date.now();
    ABLEGEN_BIS = Math.min(ABLEGEN_BIS || Infinity, t + (hoechstens || 5000));
    clearTimeout(ABLEGEN_BALD);
    ABLEGEN_BALD = setTimeout(function () { dokSchreiben(ST); },
      warte || Math.max(0, Math.min(600, ABLEGEN_BIS - t)));
  }
  // Ein Stand in die Ablage, der Reihe nach. Unveraendertes wird uebergangen:
  // ein zweites Fenster auf dieselbe Datei hat vielleicht schon Neueres. Zurueck
  // kommt der Fehler oder "".
  function dokSchreiben(st) {
    if (st === ST) { clearTimeout(ABLEGEN_BALD); ABLEGEN_BIS = 0; }
    if (st.k === null || NUR_DRUCK) return ABLEGEN_KETTE;
    return (ABLEGEN_KETTE = ABLEGEN_KETTE.then(function () {
      if (st !== ST && st.k === ST.k) return dokAbgeloest(st);
      return Promise.resolve(dokAblegen(st, false, 3)).then(function (f) {
        var dann = f ? null : st.dann;
        if (dann) { st.dann = null; dann(); }
        return f;
      });
    }));
  }
  // Ein Nachzuegler zu einem Stand, an dessen Platz schon ein anderer steht. Nach
  // „Leeren“, „Laden“ und „Zurueckholen“ schriebe er das Alte ueber das Neue; er
  // bleibt darum nur in der Rueckholkopie. Ist es dasselbe Dokument, weil jemand
  // schnell hin und her wechselte, kommt er dazu.
  function dokAbgeloest(st) {
    if (!st.neu) return "";
    st.neu = 0;
    if (st.dok.ep === ST.dok.ep) {
      dokFremd(ST, dokAbschrift(st, 1));
      ST.neu = 1; dokSchreibenBald();
    } else if (!RUECK || RUECK.st !== st) { KL.spaet++; klassenstandSenden(); }
    return "";
  }
  function dokAblegen(st, beiseite, mal) {
    if (!st.neu) return "";
    if (st.k === "" || st.k === "?") return entwurfAblegen(st);
    st.neu = 0;
    return ablage("schreib", st.k, dokAbschrift(st, 1), beiseite || st.beiseite).then(function (a) {
      if (a.ok) {
        st.beiseite = 0;
        klListeNachtragen(st);
        if (st === ST) { KL.gross = a.gross ? 1 : 0; KL.zeit = jetzt(); }
        ablageMelden("ok");
        return "";
      }
      st.neu = 1;
      if (a.fehler === "konflikt" && mal) {
        // Jemand anderes hat geschrieben. Dieselbe Epoche: beides behalten.
        if (!a.doc || a.doc.ep !== st.dok.ep) {
          KL.konflikt = 1;
          if (st === ST && a.doc && dokVoll(a.doc)) RUECK = { st: standAus(st.k, a.doc), ersetzt: 1 };
          return dokAblegen(st, true, 0).then(function (f) { klassenstandSenden(); return f; });
        }
        dokFremd(st, a.doc);
        return dokAblegen(st, false, mal - 1);
      }
      return ablegenGing(st, a.fehler || "rechte");
    });
  }
  function ablegenGing(st, f) {
    if (f) { st.neu = 1; if (st === ST) dokSchreibenBald(5000); }
    else if (st === ST) KL.zeit = jetzt();
    ablageMelden(f || "ok");
    return f;
  }
  // Was ein anderes Fenster zu derselben Epoche schrieb, kommt dazu.
  function dokFremd(st, fremd) {
    var b = bisIndex(fremd) > bisIndex(st.dok) ? fremd.bis : st.dok.bis;
    var v = vereinige(dokAbschrift(st, 1), fremd);
    if (b) v.dok.bis = b;
    if (!v.neu) { st.dok.bis = v.dok.bis; return; }
    dokNehmen(st, v.dok);
    if (st === ST) { dokZeigen(); standSenden(null); klassenstandSenden(); }
  }
  // Ein zweites Fenster auf dieselbe Datei, nur im Browser.
  function speicherHorchen(e) {
    if (e.key === SP_LISTE) { klListe(KL.liste); klassenstandSenden(); return; }
    if (e.key === SP_ENTWURF) { entwurfAendern(function (l) { return l; }, 0).then(klassenstandSenden); return; }
    if (KL.z !== "fest" || e.key !== SP_KLASSE + ST.k || !e.newValue || APP) return;
    var p = dokLesen(e.newValue);
    // Anderes, und hier ist auch etwas ungesichert: das klaert das Ablegen.
    if (!p.ok || (p.dok.ep !== ST.dok.ep && ST.neu)) return;
    ABLAGE.gesehen(ST.k, e.newValue);
    if (p.dok.ep === ST.dok.ep) { dokFremd(ST, p.dok); return; }
    // Dort wurde geleert oder geladen. Der Stand von hier liegt als Kopie bereit.
    var hier = ST;
    klSetzen("fest", standAus(ST.k, p.dok), KL.name, "fest");
    if (dokVoll(dokAbschrift(hier))) { KL.konflikt = 1; RUECK = { st: hier, ersetzt: 1 }; klassenstandSenden(); }
  }
  function ablageMelden(wie) {
    if (KL.ablage === wie) return;
    KL.ablage = wie;
    klassenstandSenden();
  }

  // ── Entwuerfe ──
  //
  // Was ohne Klasse entsteht, geht in eine Liste, hoechstens die fuenf neuesten:
  // `{grund: "ohne"|"frage", tag, doc}`, erkannt an der Epoche. Auf die Buehne
  // kommt davon nur, was zu genau diesem Neuladen gehoert; alles andere wird
  // angeboten (`entwuerfe`), nie von selbst gezeigt.
  var ENTWURF_LISTE = [], ENTWURF_TOT = Object.create(null), ENTWURF_MAX = 5;
  function entwurfEp(e) { return e && e.doc && typeof e.doc === "object" ? e.doc.ep : ""; }
  // `fn` macht aus der Liste die neue. Zurueck kommt der Fehler oder "".
  function entwurfAendern(fn, mal) {
    return griff("lies", "?").then(function (a) {
      if (a.fehler && a.fehler !== "kaputt" && a.fehler !== "neuer") return a.fehler;
      var l = a.doc, schlecht = !!a.fehler;
      try { if (typeof l === "string") l = JSON.parse(l); } catch (x) { l = 0; }
      if (l && l.art === DOK_ART) l = [{ grund: "frage", tag: heute(), doc: l }];
      if (l != null && !Array.isArray(l)) schlecht = true;
      l = Array.isArray(l) ? l : [];
      var n = fn(l.filter(function (e) { return !ENTWURF_TOT[entwurfEp(e)]; })).slice(0, ENTWURF_MAX);
      ENTWURF_LISTE = n;
      if (!a.neu && JSON.stringify(n) === JSON.stringify(l)) return "";
      return griff("schreib", "?", n, schlecht).then(function (b) {
        if (b.ok) return "";
        return b.fehler === "konflikt" && mal ? entwurfAendern(fn, mal - 1) : b.fehler || "rechte";
      });
    });
  }
  function entwurfAblegen(st) {
    var f = "", d = dokAbschrift(st, 1), voll = dokVoll(d);
    st.neu = 0;
    if (!st.k) {
      // Texte ohne Klasse liegen einzeln im Speicher; allein machen sie keinen
      // Entwurf. Was dort nicht ankam, noch einmal.
      if (st.tbFehler) { st.tbFehler = 0; for (var t in st.tb) if (st.tb[t].r) f = tbAblegen(t, st) || f; }
      for (var n in d.texte) if (!d.texte[n].r) delete d.texte[n];
      voll = d.striche.length + Object.keys(d.luecken).length + Object.keys(d.tafeln).length > 0
        || Object.keys(d.sammlungen).some(function (n) { return daVoll(d.sammlungen[n]); });
    }
    if (!voll && !ENTWURF_LISTE.some(function (e) { return entwurfEp(e) === d.ep; })) {
      return ablegenGing(st, f);
    }
    return entwurfAendern(function (l) {
      var rest = l.filter(function (e) {
        if (entwurfEp(e) !== d.ep) return true;
        var p = dokPruefen(kopie(e.doc));
        if (p.ok) d = vereinige(d, p.dok).dok;
        return !p.ok;
      });
      return voll ? [{ grund: st.k ? "frage" : "ohne", tag: st.tag || heute(), doc: d }].concat(rest) : rest;
    }, 3).then(function (g) { return ablegenGing(st, g || f); });
  }
  // Ein fremdes Dokument dazu, etwa eine geladene Datei ohne Klasse.
  function entwurfDazu(d, grund) {
    return (ABLEGEN_KETTE = ABLEGEN_KETTE.then(function () {
      return entwurfAendern(function (l) {
        return [{ grund: grund, tag: heute(), doc: d }].concat(l.filter(function (e) {
          return entwurfEp(e) !== d.ep; }));
      }, 3);
    }));
  }
  function entwurfWeg(ep) {
    ENTWURF_TOT[ep] = 1;
    return (ABLEGEN_KETTE = ABLEGEN_KETTE.then(function () {
      return entwurfAendern(function (l) { return l; }, 3);
    })).then(function (f) { klassenstandSenden(); return f; });
  }
  function entwuerfe() {
    if (ROLLE === "speaker") return (KL.entwuerfe || []).slice();
    return ENTWURF_LISTE.filter(function (e) {
      return entwurfEp(e) && e.doc.art === DOK_ART && entwurfEp(e) !== ST.dok.ep;
    }).map(function (e) {
      return { ep: e.doc.ep, grund: String(e.grund), tag: String(e.tag), zeit: String(e.doc.stand || ""),
               striche: (e.doc.striche || []).length, texte: Object.keys(e.doc.texte || {}).length,
               werte: Object.keys(e.doc.sammlungen || {}).some(function (n) { return daVoll(e.doc.sammlungen[n]); }) };
    });
  }

  // Ein anderes Dokument in einen bestehenden Stand.
  function dokNehmen(st, dok, korb) {
    var n = standAus(st.k, dok, korb || st.korb);
    for (var f in n) if (f !== "neu") st[f] = n[f];
    if (st.k === "") for (var t in st.tb) if (st.tb[t].r) tbAblegen(t, st);
  }

  // Alles, was von `ST` zu sehen ist.
  function dokZeigen() {
    TB = ST.tb;
    var schon = Object.create(null);
    tbAlle().forEach(function (el) {
      var n = el.dataset.tbName;
      if (!schon[n]) { schon[n] = 1; tbMalen(n); }
    });
    if (TB_OFFEN && TB_OFFEN.dataset.tbName) {
      // Nur bei anderem Text: gesetzt springt die Schreibmarke ans Ende.
      var feld = TB_OFFEN.querySelector(".ts-tb-feld"), t = tbText(TB_OFFEN);
      if (feld && feld.value !== t) feld.value = t;
    }
    if (TAFEL && !ST.dok.tafeln[TAFEL]) tafelStellen(null); else tafelMalen();
    tinteNeu();
    daZeigen();
    flZeigen();
    if (TINTE_AN) bilderTinte();
  }

  function klKopf() {
    return { z: KL.z, k: ST.k, name: KL.name, nr: KL.nr, rev: ST.dok.rev,
             ep: ST.dok.ep, tag: KL.tag, bis: ST.dok.bis || "", neues: neuesDa(), zeit: KL.zeit || 0 };
  }
  function klStandDraht() {
      var s = klKopf();
      s.liste = KL.liste; s.ablage = KL.ablage; s.fehler = Object.assign({}, KL.fehler);
      s.konflikt = KL.konflikt ? 1 : 0; s.still = KL.still; s.weg = RUECK ? 1 : 0;
      s.spaet = KL.spaet; s.letzte = KL.letzte; s.gross = KL.gross;
      s.app = APP ? 1 : 0; s.ort = (APP_START && APP_START.ort) || ""; s.pdf = KL.pdf; s.entwuerfe = entwuerfe();
      s.inhalt = { striche: ST.liste.length, texte: Object.keys(ST.tb).filter(function (n) {
        return ST.tb[n].t !== null; }).length };
      s.offen = offenes().length; s.sack = Object.keys(ST.sack || {});
      return s;
  }
  function klassenstandSenden() {
    if (ROLLE !== "speaker") sende("klassenstand", klStandDraht());
    klRufen();
  }
  function standSenden(fuer) {
    sende("stand", { fuer: fuer || null, sitzung: SITZUNG, kl: klKopf(), tf: TAFEL, doc: dokAbschrift(ST, 1),
                     korb: ST.korb });
  }
  function angebotSenden() {
    sende("angebot", { doc: dokAbschrift(ST, 1), korb: ST.korb, tag: ST.tag });
  }

  // Was in diesem Deck keinen Platz (mehr) hat oder vielleicht falsch liegt. Es
  // bleibt im Dokument, bis jemand es zuordnet, verwirft oder bestaetigt:
  //   folie       Striche einer Folie, die es nicht mehr gibt
  //   text        ein Textfeld, das es nicht mehr gibt
  //   verdraengt  ein Text, der beim Vereinigen unterlag
  //   anzahl      gleichnamige Folien kamen dazu oder gingen: liegt es richtig?
  function offenes() {
    var aus = [], je = Object.create(null), buch = ST.dok.folien;
    // Was sonst nach einer Folie heisst, wandert mit ihr und wird mit gefragt.
    function auch(k) { if (SCHLUESSEL.indexOf(k) >= 0) je[k] = je[k] || 0; }
    // Der alte Ort in Worten statt des Schluessels.
    function war(n) {
      var k = folieImNamen(n), e = buch[k] || {};
      return { titel: String(e.titel || (k || n).replace(/^[a-z]:/, "")), nr: +e.nr || 0 };
    }
    var tafeln = Object.create(null);
    tafelListe().forEach(function (t) {
      var k = ST.dok.tafeln[t].nach;
      if (k && SCHLUESSEL.indexOf(k) < 0) { je[k] = je[k] || 0; tafeln[k] = (tafeln[k] || 0) + 1; }
    });
    for (var l in ST.dok.luecken) if (ST.dok.luecken[l].t && !ST.dok.luecken[l].weg) auch(folieImNamen(l));
    ST.liste.forEach(function (s) {
      var k = /^folie:/.test(s.an) ? s.an.slice(6) : null;
      if (k !== null) je[k] = (je[k] || 0) + 1;
      else auch(/^tafel:/.test(s.an) ? (ST.dok.tafeln[s.an.slice(6)] || {}).nach : folieImNamen(s.an.slice(8)));
      // Eine Flaeche, die es nicht mehr gibt.
      if (/^flaeche:/.test(s.an) && !FL_NACH[s.an.slice(8)]) {
        var o = aus.filter(function (x) { return x.id === s.an; })[0];
        if (o) o.striche++;
        else aus.push(Object.assign({ art: "folie", id: s.an, striche: 1 }, war(s.an.slice(8))));
      }
    });
    Object.keys(je).forEach(function (k) {
      var i = SCHLUESSEL.indexOf(k), e = buch[k] || {};
      if (i >= 0 && !(e.gleiche && e.gleiche !== gleiche(k))) return;
      var art = i < 0 ? "folie" : "anzahl";
      aus.push({ art: art, id: art + ":" + k, titel: String(e.titel || k.replace(/^[a-z]:/, "")),
                 nr: i < 0 ? +e.nr || 0 : i + 1, striche: je[k], tafeln: tafeln[k] || 0 });
    });
    var felder = tbAlle().map(function (el) { return el.dataset.tbName; });
    for (var n in ST.tb) if (ST.tb[n].t !== null && felder.indexOf(n) < 0) {
      aus.push({ art: "text", id: "text:" + n, name: n, t: ST.tb[n].t });
    }
    for (var g in ST.dok.luecken) if (ST.dok.luecken[g].t && !ST.dok.luecken[g].weg && !FL_NACH[g]) {
      var wo = war(g), nr = (/\/l([0-9]+)$/.exec(g) || [])[1];
      if (nr) wo.titel += ", " + gross(wort("gap", "gap")) + " " + nr;
      aus.push(Object.assign({ art: "luecke", id: "luecke:" + g, name: g, t: ST.dok.luecken[g].t }, wo));
    }
    for (var w in ST.dok.sammlungen) if (!DA_DEF[w] && daVoll(ST.dok.sammlungen[w])) {
      aus.push({ art: "werte", id: "werte:" + w, name: w, t: daAlsText(w, ST.dok.sammlungen[w]) });
    }
    ST.dok.verdraengt.forEach(function (x) {
      aus.push({ art: "verdraengt", id: "verdraengt:" + verdraengtId(x), name: String(x.name), t: x.t, von: x.art });
    });
    return aus;
  }
  function klOffen(id) { return offenes().filter(function (x) { return x.id === id; })[0]; }
  function klGeaendert() {
    dokAnders(ST); dokZeigen(); standSenden(null); klassenstandSenden();
    return { ok: true };
  }
  // Wohin der Text `o` auf der Folie `f` kann: in ein Feld oder eine leere Luecke,
  // in die man schreibt. Ein verdraengter ohne `f` in sein eigenes Feld.
  function klZiel(o, f) {
    var folie = SLIDES[SCHLUESSEL.indexOf(f)];
    if (!folie) return { feld: tbAlle().filter(function (el) { return el.dataset.tbName === o.name; })[0] };
    var feld = folie.querySelector(".ts-textbox"), nr = (/\/l([0-9]+)$/.exec(o.name) || [])[1];
    var frei = o.art === "werte" || /\n/.test(o.t) || o.t.length > 200 || feld && o.art !== "luecke" ? [] : FL.filter(function (el) {
      var l = ST.dok.luecken[el.dataset.flName] || {};
      return folie.contains(el) && el.dataset.gapTap === "type" && (!l.t || l.weg);
    });
    var l = frei.filter(function (el) { return el.dataset.flNr === nr; })[0] || frei[0];
    return { feld: feld, luecke: l && l.dataset.flName };
  }
  function klPasst(o, f) { var z = o.art === "folie" ? 0 : klZiel(o, f); return !z || !!(z.feld || z.luecke); }
  // Auf die Folie mit dem Schluessel `f`. Mit den Strichen einer Folie ziehen ihre
  // Tafeln, Flaechen und Luecken um, soweit es sie dort gibt.
  function klZuweisen(id, f) {
    var o = klOffen(id), folie = SLIDES[SCHLUESSEL.indexOf(f)];
    if (!o || o.art === "anzahl") return { fehler: "nichts" };
    if (o.art === "folie") {
      if (!folie) return { fehler: "folie" };
      var alt = /^folie:/.test(id) && id.slice(6);
      ST.liste.slice().forEach(function (s) {
        var fl = /^flaeche:/.test(s.an) && s.an.slice(8), dort = alt && fl && folieImNamen(fl) === alt && !FL_NACH[fl];
        if (s.an !== id && !dort) return;
        var q = kopie(strichDraht(s));
        tinteNimm({ b: "radier", i: s.i }, [], ST);
        dort = dort && f + fl.slice(alt.length);
        // Was in Punkten der Flaeche zaehlte, zaehlt auf der Folie ebenso ab links oben.
        q.i = freieKennung(q.i, ST.nach, ST.tot); q.an = dort && FL_NACH[dort] ? "flaeche:" + dort : "folie:" + f;
        tinteNimm({ b: "zurueck", striche: [q] }, [], ST);
      });
      if (alt) {
        for (var t in ST.dok.tafeln) if (ST.dok.tafeln[t].nach === alt) eintragSetzen("tafeln", t, { nach: f });
        for (var g in ST.dok.luecken) {
          var e = ST.dok.luecken[g], neu = f + g.slice(alt.length), da = ST.dok.luecken[neu];
          if (folieImNamen(g) !== alt || FL_NACH[g] || e.weg || !FL_NACH[neu] || da && da.t && !da.weg) continue;
          eintragSetzen("luecken", neu, { t: e.t || "", weg: false });
          eintragSetzen("luecken", g, { weg: true });
        }
      }
      return klGeaendert();
    }
    var ziel = klZiel(o, f), feld = ziel.feld;
    if (ziel.luecke) { eintragSetzen("luecken", ziel.luecke, { t: o.t, weg: false }); return klVerwerfen(id); }
    if (!feld) return { fehler: "feld" };
    var n = feld.dataset.tbName, t = textDazu(tbStand(n).t, o.t);
    if (t.length > TB_MAX) return { fehler: "voll" };
    tbSetzen(n, t);
    return klVerwerfen(id);
  }
  function klVerwerfen(id) {
    var o = klOffen(id);
    if (!o || o.art === "anzahl") return { fehler: "nichts" };
    if (o.art === "folie") ST.liste.slice().forEach(function (s) {
      if (s.an === id || /^tafel:/.test(s.an) && "folie:" + (ST.dok.tafeln[s.an.slice(6)] || {}).nach === id) tinteNimm({ b: "radier", i: s.i }, [], ST);
    });
    else if (o.art === "text") tbSetzen(o.name, null);
    else if (o.art === "luecke") eintragSetzen("luecken", o.name, { weg: true });
    else if (o.art === "werte") delete ST.dok.sammlungen[o.name];
    else {
      ST.dok.verworfen = ST.dok.verworfen.concat(id.slice(11)).slice(-200);
      ST.dok.verdraengt = ST.dok.verdraengt.filter(function (x) { return "verdraengt:" + verdraengtId(x) !== id; });
    }
    return klGeaendert();
  }

  // Inhalt einer fremden Klasse kommt nicht herein. Einmal gefragt, an der
  // einen Stelle vor allen Hoerern.
  function torAuf(d, e) {
    // Am Pult dazu die Nummer: Nach „Leeren“ ist die Klasse dieselbe, und der
    // letzte Strich des anderen Pults gehoert noch zum alten Dokument.
    if (ROLLE === "speaker") return SYNC && d.k === ST.k && !(d.nr < KL.nr);
    var hier = d.k === ST.k && d.k !== null && d.k !== undefined;
    if (KL.z === "laedt" && !hier) { WARTEND.push([Date.now(), d, e]); return false; }
    var alt = ALT && Date.now() <= ALT.bis && d.k === ALT.st.k && d.kanal !== "angebot"
      // Beim Leeren bleibt die Klasse dieselbe; dann trennt die Nummer.
      && (!hier || (d.nr === ALT.nr && d.nr !== KL.nr));
    if (alt) {
      // Unterwegs waehrend des Wechsels: es gehoert der vorigen Klasse. Was vor
      // der Wahl entstand, gehoert der gewaehlten.
      if (ALT.war !== "fragt") { altNehmen(ALT.st, d); return false; }
      clearTimeout(ALT.stand);
      ALT.stand = setTimeout(function () { standSenden(null); }, 200);
      return true;
    }
    if (hier) return true;
    KL.spaet++;
    // Der Absender steht woanders. Hoechstens einmal je Sekunde gesagt.
    var wer = String(d.wer);
    if (Date.now() - (ABGEWIESEN[wer] || 0) > 1000) {
      ABGEWIESEN[wer] = Date.now();
      klassenstandSenden(); standSenden(d.wer);
    }
    return false;
  }
  var ABGEWIESEN = Object.create(null);
  function altNehmen(st, d) {
    if (d.kanal === "tinte") (Array.isArray(d.punkte) ? d.punkte : []).forEach(function (ev) {
      if (tinteNimm(ev, [], st)) dokAnders(st);
    });
    else if (d.kanal === "textbox" && nameGut(d.name)) {
      var t = tbPruefen(d);
      if (!eintragNeuer(t, st.tb[d.name])) return;
      st.tb[d.name] = t; dokAnders(st);
      // Beim Leeren ohne Klasse gehoert der Platz im Speicher schon dem Neuen.
      if (st.k !== ST.k) tbAblegen(d.name, st);
    }
    else if (d.kanal === "eintrag") { if (d.b === "sammlungen") saMischen(st, d.id, d.w, d.e, d); else eintragMischen(st, d.b, d.id, d.w); }
  }

  // Der neue Stand gilt, ab hier und fuer alle. Die Folie bleibt.
  // `tafel` bleibt offen: Sie kam mit.
  function klSetzen(z, st, name, war, tafel) {
    var start = KL.nr === 0, vorher = ST;
    tbZu(); zugAus();
    tafelStellen(tafel || null); if (!tafel) TAFEL_LETZT = null;
    if (!start) {
      ALT = { st: ST, nr: KL.nr, war: war, bis: Date.now() + 2000 };
      // Ein Dokument, das jemand mit Absicht begonnen hat, ist nicht unbenutzt:
      // Ein altes iPad darf es nicht mit seinem Stand ueberschreiben.
      st.dok.rev = Math.max(1, st.dok.rev);
    }
    if (ST.k && ST.k !== "?") KL.letzte = ST.k;
    if (SL && SL.st !== st) slBeenden();
    if (CSV && CSV.st !== st) csvBeenden();
    ST = st;
    // Was dort nach dem Sichern noch fertig wurde.
    if (vorher.neu && vorher.k !== st.k) dokSchreiben(vorher);
    KL.z = z; KL.k = st.k; KL.name = name || ""; KL.nr++; KL.tag = heute();
    KL.still = 0; KL.regung = jetzt(); KL.konflikt = 0; KL.faellig = 0;
    st.tag = KL.tag; KL.neues = 0; ABZUG = null;
    KL.zeit = Date.parse(st.dok.stand) || 0;
    if (KL.pdf && !KL.pdf.laeuft) KL.pdf = null;
    if (st.dok.klasse.id === "?") st.dok.klasse.id = "";
    if (z === "fest") zuletztMerken(st.k);
    bisNeu(!start);
    klMerken();
    // Das eingefrorene Bild gehoerte der vorigen Klasse.
    var frostNeu = FROST && (!start || TB_FROST_K !== st.k);
    // Bis zum Auftauen steht die Folie da, wie sie gebaut ist: Was die neue Klasse
    // hat, soll der Saal nicht schon beim Vorbereiten sehen.
    if (frostNeu) tbEinfrieren(true);
    dokZeigen();
    klassenstandSenden();
    standSenden(null);
    var w = WARTEND, t = Date.now();
    WARTEND = [];
    w.forEach(function (x) {
      if (t - x[0] <= ABLAGE_FRIST) verteile(x[1], x[2]); else KL.spaet++;
    });
    SL_FEHLT = null; slSenden(true); slMalen(); slWieder();
  }

  function klVorlauf() {
    ST = standAus(ROLLE === "speaker" ? "" : null, dokLeer(""));
    ST.tag = heute();
    TB = ST.tb;
  }
  // Die Klassen aller Decks, die dieses zuerst: `fremd` nennt die Dateien neben
  // dem Deck, der Speicher die uebrigen.
  function klListe(fremd) {
    var da = Object.create(null), hier = speicherLies(SP_LISTE);
    KL.liste = fremd.concat(Array.isArray(hier) ? hier : []).filter(function (x) {
      return x && typeof x.name === "string" && KLASSE_MUSTER.test(x.id) && !da[x.id] && (da[x.id] = 1);
    });
    if (!APP) KL.liste.forEach(function (x) {
      try { x.hier = localStorage.getItem(SP_KLASSE + x.id) === null ? 0 : 1; } catch (y) {}
    });
  }
  function klListeMerken(k, name) {
    function vorn(l) {
      return l.filter(function (x) { return x && x.id !== k; });
    }
    var hier = speicherLies(SP_LISTE);
    KL.liste = [{ id: k, name: name, hier: 1 }].concat(vorn(KL.liste));
    try {
      localStorage.setItem(SP_LISTE, speicherText([{ id: k, name: name }].concat(vorn(Array.isArray(hier) ? hier : []))));
    } catch (x) {}
  }
  // Beim Waehlen war der Speicher voll, inzwischen liegt das Dokument darin. Ohne
  // Eintrag in der Liste faende es morgen niemand mehr.
  function klListeNachtragen(st) {
    var l = speicherLies(SP_LISTE);
    if (Array.isArray(l) && l.some(function (x) { return x && x.id === st.k; })) return;
    klListeMerken(st.k, st.dok.klasse.name || klName(st.k));
    if (st === ST) zuletztMerken(st.k);
  }
  function zuletztMerken(k) {
    try { localStorage.setItem(SP_ZULETZT, speicherText({ k: k, tag: heute() })); } catch (x) {}
  }
  function klStart() {
    var m = klGemerkt(), z = speicherLies(SP_ZULETZT);
    KL.letzte = (z && typeof z.k === "string" && z.k) || "";
    KL.sekunde = jetzt();
    setInterval(klSekunde, 1000);
    setInterval(bisPruefen, 500);
    addEventListener("pagehide", function () { dokSchreiben(ST); });
    addEventListener("storage", speicherHorchen);
    document.addEventListener("visibilitychange", function () {
      if (document.hidden) dokSchreiben(ST);
    });
    KL_START = griff("start").then(function (a) { return klEinlesen(a, m); });
    KL_START.m = m;
  }
  // Beim ersten Mal fragt macOS vielleicht, ob die App an den Ordner darf, und
  // die Antwort kommt nach der Frist. Dann beginnt das Einlesen von vorn, solange
  // noch niemand etwas geschrieben oder gewaehlt hat; sonst zaehlt nur die Liste.
  var KL_START = null;
  function klSpaeterStart(a) {
    var m = KL_START.m;
    KL_START.then(function () {
      if (KL.ablage === "rechte") KL.ablage = "ok";
      KL.fehler = Object.create(null);
      if (KL.nr === 1 && !ST.dok.rev && !dokVoll(dokAbschrift(ST))) {
        KL.z = "laedt";
        KL_START = klEinlesen(a, m);
      } else { klDateien(a); klassenstandSenden(); }
    });
  }
  function klDateien(a) {
    if (APP) APP_START = a;
    klListe((Array.isArray(a.klassen) ? a.klassen : []).map(function (x) {
      return Object.assign({ hier: 1 }, x); }));
    if (a.fehler) KL.ablage = a.fehler;
    // Unlesbare stehen in der Liste mit dabei und sagen, warum.
    KL.liste.forEach(function (x) { if (x.fehler) KL.fehler[x.id] = x.fehler; });
  }
  function klEinlesen(a, m) {
    var liste = "";
    klDateien(a);
    return entwurfAendern(function (l) { return l; }, 0).then(function (f) {
      liste = f;
      var k = m ? m.k : KL.liste.length ? "?" : "", fest = k && k !== "?";
      return (fest ? ablage("lies", k) : Promise.resolve({})).then(function (d) {
        if (d.fehler && fest) { KL.fehler[k] = d.fehler; k = "?"; fest = false; d = {}; }
        var dok = d.doc;
        // Ohne Klasse nur, was zu genau diesem Neuladen gehoert.
        if (!fest && m) ENTWURF_LISTE.forEach(function (e) {
          var p = entwurfEp(e) === m.ep && dokPruefen(kopie(e.doc));
          if (p && p.ok) dok = p.dok;
        });
        if (dok && !k) tbAlle().forEach(function (el) {
          // Ohne Klasse gilt der Text im Speicher.
          var n = el.dataset.tbName, t = dok.texte[n];
          if (t) Object.assign(t, tbLesen(n), { r: t.r, von: t.von });
        });
        if (!dok) {
          dok = dokLeer(k, fest ? m.name : "");
          // Dieselbe Epoche: ein Pult, das weiterlief, bringt den Inhalt zurueck.
          if (m && KENNUNG.test(m.ep) && m.k === k) dok.ep = m.ep;
        }
        var st = standAus(k, dok), w = fest && !APP && speicherLies(SP_WEG);
        if (w && w.k === k && w.nach === dok.ep) {
          var alt = dokLesen(w.doc);
          if (alt.ok) RUECK = { st: standAus(k, alt.dok), ersetzt: !!w.ersetzt };
        }
        if (d.neu) st.neu = 1;
        klSetzen(fest ? "fest" : k ? "fragt" : "ohne", st, fest ? m.name : "");
        if (fest) abzugHolen();
        if (d.beiseite) { KL.konflikt = 1; klassenstandSenden(); }
        if (liste) ablageMelden(liste);
        if (st.neu) dokSchreibenBald();
      });
    });
  }

  // Jede Sekunde: Ist es noch dieselbe Stunde? Ein neuer Tag oder ein Mac, der
  // schlief (die Uhr sprang um mehr als zehn Minuten), heisst: vielleicht sitzt
  // jemand anderes davor. Blosse Ruhe blendet nichts aus.
  function klSekunde() {
    var t = jetzt(), sprung = t - KL.sekunde > 600000;
    KL.sekunde = t;
    if (KL.z === "laedt") return;
    // Nach einem Absturz gleich nach „Ergebnis zeigen“ bringt erst das Pult das Ende zurueck.
    if (SL && SL.lauf && SL.st === ST && (slSammlung() || {}).phase !== "offen") slBeenden();
    if (current !== KL.schritt) { KL.schritt = current; if (!KL.still) KL.regung = t; }
    if (sprung || heute() !== KL.tag) KL.faellig = 1;
    if (!KL.faellig) {
      if (KL.z === "fest" && !KL.still && t - KL.regung > ABZUG_FRIST) {
        KL.still = 1; abzugNeu(); klassenstandSenden();
      }
      return;
    }
    if (KL.z !== "fest" && !KL.liste.length) {
      KL.faellig = 0; KL.tag = ST.tag = heute(); klMerken();
      return;
    }
    // Nie mitten im Strich.
    if (Date.now() - PUNKT_ZULETZT < 2000
        && ST.liste.some(function (s) { return !s.fertig; })) return;
    var war = KL.z;
    saEnde();
    KL.z = "laedt";
    dokSchreiben(ST).then(function (f) {
      // Nicht gesichert: lieber stehen lassen als verlieren. Die naechste
      // Sekunde versucht es wieder.
      if (f) { KL.z = war; klassenstandSenden(); return; }
      uhrAus();
      klSetzen("fragt", standAus("?", dokLeer("?")), "", war);
    });
  }

  function klName(id) {
    var l = KL.liste.filter(function (x) { return x.id === id; })[0];
    return l ? l.name : id;
  }

  // ── „Neues mitnehmen“ ──
  //
  // Eine Klasse gewaehlt oder nach der Pause nicht gewechselt, geschrieben, und es
  // war die falsche. `ABZUG` ist ihr Dokument davor; was seither dazukam, zieht in
  // die richtige um. Angeboten wird es eine halbe Stunde lang, und solange „noch
  // 7a?“ dasteht: Danach fragte es sonst bei jedem gewoehnlichen Wechsel.
  function neuesDa() {
    if (!ABZUG || !KL.still && jetzt() - ABZUG.t > ABZUG_FRIST) { ABZUG = null; return (KL.neues = 0); }
    if (ABZUG.rev !== ST.dok.rev) {
      var p = neuesSeit(ST);
      ABZUG.rev = ST.dok.rev;
      KL.neues = dokVoll(p.dok) ? 1 : 0;
    }
    return KL.neues;
  }
  // `dok` traegt nur das Neue, `aus` die Kennungen seiner Striche in der alten Klasse.
  function neuesSeit(st) {
    var alt = ABZUG.dok, neu = dokAbschrift(st), dok = dokLeer(""), aus = [], da = Object.create(null);
    alt.striche.forEach(function (q) { da[q.i] = 1; });
    neu.striche.forEach(function (q) {
      if (da[q.i]) return;
      aus.push(q.i);
      dok.striche.push(Object.assign({}, q, { i: strichNachfolger(q.i) }));
      // Auf einer Tafel von frueher weitergeschrieben: Die Tafel muss mit.
      var t = /^tafel:/.test(q.an) && q.an.slice(6);
      if (t && neu.tafeln[t]) dok.tafeln[t] = neu.tafeln[t];
    });
    for (var n in neu.texte) {
      var a = (alt.texte[n] || {}).t || "", t = neu.texte[n].t || "";
      if (t === a) continue;
      // Wurde nur weitergeschrieben, geht nur das Weitere mit.
      if (a && t.indexOf(a) === 0) t = t.slice(a.length).replace(/^\s+/, "");
      if (t) dok.texte[n] = Object.assign({}, neu.texte[n], { t: t });
    }
    ["luecken", "tafeln"].forEach(function (art) {
      for (var n in neu[art]) {
        if (JSON.stringify(neu[art][n]) !== JSON.stringify(alt[art][n])) dok[art][n] = neu[art][n];
      }
    });
    for (var s in neu.sammlungen) {
      var e = Object.create(null), l = neu.sammlungen[s].eintraege, al = (alt.sammlungen[s] || {}).eintraege || {};
      for (var x in l) if (daHatRoh(l[x]) && JSON.stringify(l[x].roh) !== JSON.stringify((al[x] || {}).roh)) e[x] = l[x];
      if (Object.keys(e).length) dok.sammlungen[s] = Object.assign({}, neu.sammlungen[s], { eintraege: e });
    }
    dok.folien = neu.folien;
    return { dok: dok, aus: aus, texte: neu.texte };
  }
  // Die alte Klasse wieder wie bei der Wahl. Erst, wenn das Neue drueben liegt.
  function neuesHeraus(st, p, ziel) {
    var alt = ABZUG.dok;
    p.aus.forEach(function (i) { tinteNimm({ b: "radier", i: i }, [], st); });
    // Seither Radiertes kommt mit neuer Kennung zurueck.
    alt.striche.forEach(function (q) {
      if (!st.tot[q.i]) return;
      tinteNimm({ b: "zurueck", striche: [Object.assign({}, q, { i: freieKennung(q.i, st.nach, st.tot) })] }, [], st);
    });
    for (var n in p.texte) {
      var a = alt.texte[n] || { t: null, z: 0, f: 0 }, t = st.tb[n];
      if (a.t === t.t || p.texte[n].t !== t.t) continue;
      st.tb[n] = tbPruefen(Object.assign({}, a, { r: t.r + 1, von: FENSTER }));
    }
    ["luecken", "tafeln"].forEach(function (art) {
      for (var n in p.dok[art]) {
        // Drueben stand schon etwas, und das gilt: dann bleibt es hier.
        if (ziel[art][n]) continue;
        if (alt[art][n]) st.dok[art][n] = Object.assign({}, alt[art][n], { r: (+st.dok[art][n].r || 0) + 1, von: FENSTER });
        else delete st.dok[art][n];
      }
    });
    for (var s in p.dok.sammlungen) {
      var hier = st.dok.sammlungen[s], dort = (alt.sammlungen[s] || {}).eintraege || {};
      for (var x in p.dok.sammlungen[s].eintraege) {
        var e = hier.eintraege[x];
        // Inzwischen noch einmal geaendert: Das kam nicht mit.
        if (!e || JSON.stringify(e.roh) !== JSON.stringify(p.dok.sammlungen[s].eintraege[x].roh)) continue;
        hier.eintraege[x] = Object.assign({}, dort[x] || Object.assign({}, e, { roh: {}, w: {}, weg: true }), { r: (+e.r || 0) + 1, von: FENSTER });
      }
      // Auch der Kopf wie vorher: Was fuer die andere Klasse gezeigt wurde, zeigte
      // sonst hier die alten Werte.
      var kopf = alt.sammlungen[s] || {};
      ["ansicht", "heute"].forEach(function (k) { if (kopf[k] == null) delete hier[k]; else hier[k] = kopie(kopf[k]); });
      hier.gezeigt = kopf.gezeigt === true;
      for (var y in hier.eintraege) slOhne(hier.eintraege[y]);
      hier.r = (+hier.r || 0) + 1; hier.von = FENSTER;
    }
    st.dok.rev++; st.neu = 1;
  }

  // Der Wechsel: abschliessen, sichern, lesen, umstellen. Zurueck kommt eine
  // Zusage auf `{ok}` oder `{fehler}`. `mit` nimmt mit, was dasteht (ohne Klasse)
  // oder seit der Wahl dazukam; `beiseite` beginnt neu, wo sich nichts lesen laesst.
  function klWaehlen(k, mit, name, beiseite) {
    if (KL.z === "laedt") return Promise.resolve({ fehler: "laedt" });
    if (k === ST.k) { klBestaetigen(); return Promise.resolve({ ok: true }); }
    var war = KL.z, alt = ST;
    zugAus();
    saEnde();
    KL.z = "laedt";
    function zurueck(f) { KL.z = war; klassenstandSenden(); return { fehler: f }; }
    return dokSchreiben(alt).then(function (f) {
      if (f) return zurueck(f);
      return (k ? ablage("lies", k) : Promise.resolve({})).then(function (a) {
        // `alt` lief weiter, waehrend gelesen wurde.
        var neuAn = beiseite && (a.fehler === "kaputt" || a.fehler === "neuer");
        if (a.fehler && !neuAn) {
          KL.fehler[k] = a.fehler;
          klSetzen("fragt", war === "fragt" ? alt : standAus("?", dokLeer("?")), "", war);
          return { fehler: a.fehler };
        }
        var dok = (k && a.doc) || dokLeer(k, name), st;
        if (k) dok.klasse = Object.assign({}, dok.klasse, { id: k, name: name });
        st = standAus(k, dok);
        if (a.neu || neuAn) st.neu = 1;
        if (neuAn) st.beiseite = 1;
        // Bei der Wahl, also vor dem, was mitkommt: war sie falsch, zieht es weiter.
        var abzug = kopie(dokAbschrift(st)), entwurf = war === "fragt" || (war === "ohne" && mit);
        var p = war === "fest" && mit && neuesDa() ? neuesSeit(alt) : null;
        var ziel = kopie({ luecken: st.dok.luecken, tafeln: st.dok.tafeln });
        // Steht drueben in derselben Luecke schon ein Text, bleibt der neue hier.
        if (p) for (var n in p.dok.luecken) {
          var l = st.dok.luecken[n];
          if (l && l.t && !l.weg) delete p.dok.luecken[n];
          else delete ziel.luecken[n];
        }
        // Ebenso eine Sammlung: Sie zieht nur um, wo die andere Klasse keine hat.
        if (p) for (var sn in p.dok.sammlungen) if (daVoll(st.dok.sammlungen[sn])) delete p.dok.sammlungen[sn];
        var quelle = p ? p.dok : entwurf ? dokAbschrift(alt, 1) : null;
        // Eine offene Tafel kommt mit, auch wenn noch nichts darauf steht.
        if (quelle && (dokVoll(quelle) || TAFEL && quelle.tafeln[TAFEL])) {
          dokNehmen(st, dokAnhaengen(dokAbschrift(st, 1), quelle));
          st.neu = 1;
        }
        // Mitnehmen heisst verschieben: Erst liegt es drueben sicher.
        return (p ? dokSchreiben(st) : Promise.resolve("")).then(function (f) {
          if (f) { ablageMelden(f); return zurueck(f); }
          if (p) neuesHeraus(alt, p, ziel);
          delete KL.fehler[k];
          if (k) klListeMerken(k, name);
          RUECK = null;
          // Was von dort noch unterwegs ist, gehoert zu dem, was mitkam.
          var tafel = quelle && TAFEL && quelle.tafeln[TAFEL] && st.dok.tafeln[TAFEL];
          // Die Klassenuhr gehoerte der vorigen Klasse.
          if (war === "fest" && k && !p) uhrAus();
          klSetzen(k ? "fest" : "ohne", st, name, p || entwurf ? "fragt" : war, tafel && !tafel.weg && TAFEL);
          if (a.beiseite) { KL.konflikt = 1; klassenstandSenden(); }
          if (k) {
            abzug.texte = Object.assign(Object.create(null), abzug.texte);
            abzugNeu(abzug);
          }
          // Der Entwurf ist zugeordnet und soll nicht noch einmal angeboten werden,
          // sobald er drueben sicher liegt. Mit ihm ziehen die Texte um, die ohne
          // Klasse einzeln im Speicher stehen: Sonst erschiene der Text der 7a
          // spaeter ohne Klasse und kaeme von dort in die 7b.
          if (entwurf) {
            st.dann = function () { entwurfWeg(alt.dok.ep); if (war === "ohne") tbVergessen(alt); };
            dokSchreiben(st);
          } else if (st.neu) dokSchreibenBald();
          return { ok: true };
        });
      });
    });
  }
  // Ein neuer Name. `7A` ist `7a`; die Kennung ist zugleich ein Dateiname.
  function klKennung(name) {
    name = String(name || "").normalize("NFC").trim();
    return KLASSE_MUSTER.test(name) && !/\.$/.test(name) ? { id: name.toLowerCase(), name: name } : null;
  }
  function klNeu(name, mit) {
    var n = klKennung(name);
    if (!n) return Promise.resolve({ fehler: "name" });
    return klWaehlen(n.id, mit, KL.liste.some(function (x) { return x.id === n.id; }) ? klName(n.id) : n.name);
  }
  function klBestaetigen(id) {
    var o = id && klOffen(id);
    if (o && o.art === "anzahl") {
      var k = id.slice(7);
      ST.dok.folien[k] = Object.assign({}, ST.dok.folien[k], { nr: o.nr, gleiche: gleiche(k) });
      return klGeaendert();
    }
    // Nur ausdruecklich: Ein Tipp auf die eigene Klasse sagt nichts zu zwei Staenden.
    if (id === "konflikt") KL.konflikt = 0;
    else {
      // Es ist noch dieselbe Klasse: Was seit der Pause dazukam, ist ihres.
      if (KL.still) { KL.still = 0; abzugNeu(); }
      KL.regung = jetzt();
    }
    klassenstandSenden();
    return { ok: true };
  }
  function klLeeren() {
    if (KL.z === "laedt") return Promise.resolve({ fehler: "laedt" });
    var war = KL.z, alt = ST, dok = dokLeer(alt.k, KL.name);
    dok.rev = 1;
    zugAus();
    saEnde();
    KL.z = "laedt";
    return dokSchreiben(alt).then(function () {
      if (war === "fest") return ablage("leere", alt.k, dok);
      return entwurfWeg(alt.dok.ep).then(function (f) {
        // Nicht weg, also darf es wieder heissen, wie es hiess.
        if (f) delete ENTWURF_TOT[alt.dok.ep];
        return f ? { fehler: f } : { ok: true };
      });
    }).then(function (a) {
      KL.z = war;
      if (!a.ok) { ablageMelden(a.fehler || "rechte"); klassenstandSenden(); return { fehler: a.fehler || "rechte" }; }
      if (alt.k === "") tbVergessen(alt);
      RUECK = { st: alt };
      klSetzen(war, standAus(alt.k, dok), KL.name, war);
      return { ok: true };
    });
  }
  // Bis zum naechsten Leeren oder Wechsel. Was seither dazukam, bleibt.
  function klZurueck() {
    if (!RUECK || KL.z === "laedt") return Promise.resolve({ fehler: "nichts" });
    saEnde();
    var st = RUECK.st, jetzig = dokAbschrift(ST, 1), ersetzt = RUECK.ersetzt;
    zugAus();
    RUECK = null;
    delete ENTWURF_TOT[st.dok.ep];
    // Nach dem Laden einer Datei sind es zwei Fassungen, die man nicht mischt:
    // Die geladene geht zu den Entwuerfen.
    return (ersetzt && dokVoll(jetzig) ? entwurfDazu(jetzig, st.k ? "frage" : "ohne") : Promise.resolve("")).then(function (f) {
      if (f) { RUECK = { st: st, ersetzt: 1 }; ablageMelden(f); return { fehler: f }; }
      if (!ersetzt) dokNehmen(st, dokAnhaengen(dokAbschrift(st, 1), jetzig));
      st.neu = 1;
      if (st.k === "") for (var n in st.tb) tbAblegen(n, st);
      // Was gerade noch gezeichnet wird, kommt zu dem, was zurueck ist.
      klSetzen(KL.z, st, KL.name, ersetzt ? KL.z : "fragt");
      return dokSchreiben(st).then(function (f) { return f ? { fehler: f } : { ok: true }; });
    });
  }
  // Einen Entwurf zur gewaehlten Klasse oder wegwerfen.
  function klEntwurf(ep, weg) {
    var e = ENTWURF_LISTE.filter(function (x) { return entwurfEp(x) === ep; })[0];
    if (!e || ep === ST.dok.ep || KL.z === "laedt") return Promise.resolve({ fehler: "nichts" });
    if (!weg) {
      if (KL.z !== "fest") return Promise.resolve({ fehler: "klasse" });
      var p = dokPruefen(kopie(e.doc));
      if (!p.ok) return Promise.resolve({ fehler: p.grund });
      dokNehmen(ST, dokAnhaengen(dokAbschrift(ST, 1), p.dok));
      klGeaendert();
    }
    return (weg ? Promise.resolve("") : dokSchreiben(ST)).then(function (f) {
      return f || entwurfWeg(ep);
    }).then(function (f) { return f ? { fehler: f } : { ok: true }; });
  }

  // Eine gesicherte Datei. Es gilt die Klasse, die darin steht. Was dafuer
  // weicht, laesst sich zurueckholen; gefragt wird mit `{frage}`, und wer mit
  // `{titel: 1}` oder `{ersetzen: 1}` wiederkommt, hat geantwortet.
  function klLaden(text, wie) {
    function sag(o) { return Promise.resolve(o); }
    wie = wie || {};
    text = String(text || "");
    if (KL.z === "laedt") return sag({ fehler: "laedt" });
    if (text.length > ABLAGE_MAX) return sag({ fehler: "gross" });
    var p = dokLesen(text), d = p.dok;
    if (!p.ok) return sag({ fehler: p.grund });
    if (d.titel && d.titel !== TITEL && !wie.titel) return sag({ frage: "titel", titel: String(d.titel) });
    var n = klKennung(d.klasse.name) || klKennung(d.klasse.id), k = n ? n.id : "", war = KL.z, alt = ST;
    d.ep = zufall(); d.rev++;
    // Waehrend des Sammelns gesichert: Geladen ist es beendet und geht nicht von selbst auf.
    for (var s in d.sammlungen) d.sammlungen[s] = slFertig(d.sammlungen[s]) || d.sammlungen[s];
    d.klasse = Object.assign({}, d.klasse, n || { id: "", name: "" });
    if (!k && war !== "ohne") {
      return entwurfDazu(d, "ohne").then(function (f) {
        klassenstandSenden();
        return f ? { fehler: f } : { ok: true, entwurf: d.ep };
      });
    }
    zugAus();
    KL.z = "laedt";
    function halt(o) { KL.z = war; klassenstandSenden(); return o; }
    return dokSchreiben(alt).then(function (f) {
      if (f && k !== alt.k) return halt({ fehler: f });
      return k === alt.k ? { doc: dokAbschrift(alt) } : ablage("lies", k);
    }).then(function (a) {
      if (KL.z !== "laedt") return a;
      if (a.fehler && a.fehler !== "kaputt" && a.fehler !== "neuer") return halt({ fehler: a.fehler });
      if (!wie.ersetzen && (a.fehler || (a.doc && dokVoll(a.doc)))) {
        return halt({ frage: "ersetzen", klasse: k && klName(k), fehler: a.fehler || "",
                      striche: a.doc ? a.doc.striche.length : 0 });
      }
      // Erst jetzt steht fest, dass geladen wird: Bis hierher wurde weiter gesammelt.
      return (saEnde() ? dokSchreiben(alt) : Promise.resolve()).then(function (f) { return f && k !== alt.k ? { fehler: f } : k ? ablage(a.doc || a.fehler ? "leere" : "schreib", k, d) : { ok: 1 }; }).then(function (b) {
        if (!b.ok) { ablageMelden(b.fehler || "rechte"); return halt({ fehler: b.fehler || "rechte" }); }
        delete KL.fehler[k];
        if (k) klListeMerken(k, n.name);
        if (!k) tbVergessen(alt);
        var st = standAus(k, d), weg = k === alt.k ? alt : a.doc ? standAus(k, a.doc) : null;
        if (!k) {
          for (var t in d.texte) tbAblegen(t, st);
          st.neu = 1;
          entwurfWeg(alt.dok.ep);
        }
        klSetzen(k ? "fest" : "ohne", st, n ? n.name : "", war);
        RUECK = weg && dokVoll(dokAbschrift(weg)) ? { st: weg, ersetzt: 1 } : null;
        klassenstandSenden();
        if (st.neu) dokSchreibenBald();
        return { ok: true, k: k };
      });
    });
  }
  // In dem Fenster, in dem gedrueckt wurde: ein Herunterladen braucht die Geste.
  // Ohne Einrueckung, sonst wird die Datei mehr als doppelt so gross.
  function klSichern() {
    var d = dokAbschrift(ST), k = KL.z === "fest";
    d.klasse = Object.assign({}, d.klasse, { id: k ? ST.k : "", name: k ? KL.name : "" });
    var a = document.createElement("a");
    a.href = URL.createObjectURL(new Blob([JSON.stringify(d)], { type: "application/json" }));
    // Mit der Zeit im Namen: Sonst hiesse die zweite Datei im Browser „… (1)“, und
    // der Befehl aus `klBefehl` laese weiter die erste.
    var d2 = new Date(), zz = function (n) { return ("0" + n).slice(-2); };
    a.download = dateiName().replace(/\.html?$/i, "") + (k ? " – " + KL.name : "") + " – " + heute() + " "
      + [d2.getHours(), d2.getMinutes(), d2.getSeconds()].map(zz).join(".") + ".json";
    a.click();
    setTimeout(function () { URL.revokeObjectURL(a.href); }, 60000);
    return Promise.resolve({ ok: true, name: a.download });
  }

  // ── Bis hier ──
  //
  // Die letzte gezeigte Folie, denn die Stunde als PDF soll die naechste nicht
  // verraten. Gezeigt ist, was 1,5 s stand, weder schwarz noch eingefroren, mit
  // Pult oder im Vollbild. Ein Sprung zaehlt erst, wenn danach geblaettert oder
  // geschrieben wurde oder 20 s vergangen sind.
  var BIS = { folie: -1, seit: 0, sprung: 0, still: 0 };
  function bisIndex(d) {
    var k = d.bis, i = k ? SCHLUESSEL.indexOf(k) : -1;
    // Die Folie heisst jetzt anders: dann gilt ihre Nummer.
    return i < 0 && k && d.folien[k] ? Math.min(SLIDES.length, +d.folien[k].nr || 0) - 1 : i;
  }
  function bisSchritt(von, si) {
    if (von === si) { BIS.sprung = 0; return; }
    bisNeu(von < 0 ? si > 0 : Math.abs(si - von) > 1);
    BIS.folie = si;
  }
  function bisNeu(sprung) { BIS.seit = Date.now(); BIS.sprung = sprung ? 1 : 0; BIS.still = 0; }
  function bisPruefen() {
    var t = Date.now(), si = BIS.folie;
    if (si < 0 || KL.z === "laedt" || saalDunkel() || FROST || !(partner() || document.fullscreenElement)) {
      BIS.seit = t; return;
    }
    if (BIS.still || t - BIS.seit < (BIS.sprung ? 20000 : 1500)) return;
    BIS.still = 1;
    ST.dok.zuletzt = { f: SCHLUESSEL[si], s: STEPS[current].step };
    if (si > bisIndex(ST.dok)) ST.dok.bis = SCHLUESSEL[si];
    // Kein `rev`: niemand hat etwas gemacht.
    ST.neu = 1; dokSchreibenBald(); klassenstandSenden();
  }
  function klBis(k) {
    if (SCHLUESSEL.indexOf(k) < 0) return { fehler: "folie" };
    ST.dok.bis = k;
    BIS.still = 1;
    ST.neu = 1; dokSchreibenBald(); klassenstandSenden();
    return { ok: true };
  }

  // ── Die Stunde als PDF ──
  //
  // In der App setzt sie Typst, und die Buehne gibt ihr das Dokument mit. Sonst
  // druckt das Fenster, in dem gedrueckt wurde.
  function klPdf(mac) {
    if (!APP) {
      druckVor(true, true);
      DRUCK.einmal = 1;
      window.print();
      // Manche Ansichten drucken auf diesen Ruf hin nichts und sagen es nicht:
      // Dann bliebe das Deck auf Papier umgestellt stehen.
      return new Promise(function (fertig) {
        var bis = Date.now() + 3000;
        (function seh() {
          if (!DRUCK || DRUCK.kam) fertig({ ok: true });
          else if (Date.now() < bis) setTimeout(seh, 50);
          else { druckNach(true); fertig({ fehler: "druck" }); }
        })();
      });
    }
    if (KL.pdf && KL.pdf.laeuft) return Promise.resolve({ fehler: "laeuft" });
    if (KL.z !== "fest" && KL.z !== "ohne") return Promise.resolve({ fehler: KL.z });
    KL.pdf = { laeuft: 1 };
    klassenstandSenden();
    return dokSchreiben(ST).then(function () {
      return APP.postMessage({ tu: "pdf", k: ST.k, doc: JSON.stringify(dokAbschrift(ST)), mac: !!mac });
    }).then(function (a) { return a || {}; }, function (x) {
      return { fehler: "pdf", text: String((x && x.message) || x) };
    }).then(function (a) {
      KL.pdf = a.ok ? { ok: 1, name: String(a.pfad || "").split("/").pop(), warnung: a.warnung || "", lang: a.lang || "" }
        : { fehler: a.fehler || "pdf", text: a.text || "", lang: a.lang || "" };
      klassenstandSenden();
      return a.ok ? { ok: true, name: KL.pdf.name, warnung: KL.pdf.warnung } : KL.pdf;
    });
  }

  // Das letzte PDF, sonst die Datei der Klasse: im Finder oder zum Teilen. Nur
  // fuer den, der am Mac sitzt.
  function klZeigen(tu, mac) {
    if (!APP || !mac) return { fehler: "mac" };
    return APP.postMessage({ tu: tu, k: ST.k }).then(function (a) { return a || {}; },
      function () { return { fehler: "nichts" }; });
  }

  // Jede Bitte, vom Pult wie von der Buehne selbst.
  function klTun(d) {
    var k = String(d.w == null ? "" : d.w), aus = null;
    // Nur die Buehne weiss sicher, ob eben noch etwas dazukam.
    if (d.frag && (KL.z === "fest" ? neuesDa() : KL.z === "ohne" && dokVoll(dokAbschrift(ST)))) aus = { frage: "wechsel" };
    else if (d.tu === "waehlen") aus = k === "" || KL.liste.some(function (x) { return x.id === k; })
      ? klWaehlen(k, d.mit, k && klName(k), d.beiseite) : { fehler: "unbekannt" };
    else if (d.tu === "neu") aus = klNeu(d.name, d.mit);
    else if (d.tu === "laden") aus = klLaden(d.text, d.wie);
    else if (KL.z === "laedt") aus = { fehler: "laedt" };
    else if (d.tu === "leeren") aus = klLeeren();
    else if (d.tu === "zurueck") aus = klZurueck();
    else if (d.tu === "zuweisen") aus = klZuweisen(k, d.f);
    else if (d.tu === "verwerfen") aus = klVerwerfen(k);
    else if (d.tu === "entwurf") aus = klEntwurf(k, d.weg);
    else if (d.tu === "bestaetigen") aus = klBestaetigen(k);
    else if (d.tu === "bis") aus = klBis(k);
    else if (d.tu === "pdf") aus = klPdf(d.mac);
    else if (d.tu === "csv") aus = klCsv(k);
    else if (d.tu === "zeige" || d.tu === "teile") aus = klZeigen(d.tu, d.mac);
    return Promise.resolve(aus || { fehler: "unbekannt" });
  }

  if (ROLLE !== "speaker") {
    horch("klassenwahl", function (d) {
      function antwort(o) {
        if (typeof d.rid === "string") sende("klassenstand", Object.assign(klStandDraht(), {
          antwort: Object.assign({}, o, { rid: d.rid }) }));
      }
      // Zwei Pulte zugleich: es gilt, wer den geltenden Stand gesehen hat.
      if (d.nr !== KL.nr) { klassenstandSenden(); antwort({ fehler: "veraltet" }); return; }
      klTun(d).then(antwort);
    });
    horch("angebot", function (d) {
      var p = dokPruefen(d.doc);
      // Ohne Klasse gilt es nur am selben Tag: morgen sitzt jemand anderes da.
      if (!p.ok || ((ST.k === "" || ST.k === "?") && d.tag !== KL.tag)) { standSenden(d.wer); return; }
      var korb = (Array.isArray(d.korb) ? d.korb : []).map(strichPruefen).filter(Boolean);
      // Ein unbenutzter Stand uebernimmt auch eine andere Epoche: Die Ablage
      // hat das Neuladen nicht ueberlebt, das Pult schon.
      var fremd = p.dok.ep !== ST.dok.ep;
      if (fremd && ST.dok.rev) { KL.spaet++; klassenstandSenden(); standSenden(d.wer); return; }
      var v = vereinige(dokAbschrift(ST, 1), p.dok);
      if (!v.neu && !korb.length && !fremd) { standSenden(d.wer); return; }
      if (fremd) v.dok.ep = p.dok.ep;
      dokNehmen(ST, v.dok, ST.korb.concat(korb));
      if (v.neu) { ST.neu = 1; dokSchreibenBald(); }
      klMerken();
      // Im Frost wird Buch gefuehrt, gemalt wird beim Auftauen (`tbMalen` nimmt
      // dort das eingefrorene Bild).
      dokZeigen();
      standSenden(v.neu || fremd ? null : d.wer);
      slWieder();
    });
  } else {
    horch("klassenstand", function (d) {
      ["z", "name", "tag", "liste", "ablage", "fehler", "konflikt", "still", "weg", "spaet",
        "letzte", "inhalt", "offen", "gross", "app", "ort", "zeit", "pdf", "entwuerfe", "neues", "sack"].forEach(function (f) {
        if (f in d) KL[f] = d[f];
      });
      KL.k = d.k;
      klAntwort(d.antwort);
      // Umgestellt wird mit dem `stand`, der gleich folgt. Der laufende Strich
      // endet aber jetzt, solange er noch der alten Klasse gehoert.
      if (SYNC && d.z !== "laedt" && (d.k !== ST.k || d.ep !== ST.dok.ep)) zugAus();
      klRufen();
    });
    horch("stand", function (d) {
      var kl = d.kl || {}, p = dokPruefen(d.doc);
      if (!p.ok || typeof kl.k !== "string") return;
      var gleich = SYNC && kl.k === ST.k && p.dok.ep === ST.dok.ep;
      // Die Antwort auf die Frage eines anderen Pults. Fuer dieses gilt sie nur,
      // wenn sich etwas Grundsaetzliches geaendert hat.
      if (d.fuer && d.fuer !== FENSTER && gleich && kl.nr === KL.nr) return;
      var korb = (Array.isArray(d.korb) ? d.korb : []).map(strichPruefen).filter(Boolean);
      var eigen = !SYNC && ST.dok.rev > 0;
      // Dieselbe Klasse, aber die Buehne begann ganz von vorn und hat noch
      // nichts: Dann hat dieses Pult, was fehlt, und gibt es ihr.
      if (SYNC && !gleich && kl.k === ST.k && !p.dok.rev && ST.dok.rev
          && ((kl.k !== "" && kl.k !== "?") || kl.tag === ST.tag)) { angebotSenden(); return; }
      // Eine neue Buehne mit einer anderen Klasse gilt auch mit ihrer Folie. Ihr
      // naechster Schlag allein verriete das nicht mehr (`begruessung`).
      if (SYNC && kl.k !== ST.k && d.sitzung !== FERN_SITZUNG) VORRANG = d.sitzung;
      if (SYNC && !gleich) { zugAus(); tbZu(); }
      var gewechselt = SYNC && kl.k !== ST.k;
      if ((kl.k !== ST.k || kl.nr !== KL.nr) && (!d.tf || d.tf !== TAFEL)) { tafelStellen(null); TAFEL_LETZT = null; }
      BITTEN = Object.create(null);
      if (gleich || eigen) {
        var hier = dokAbschrift(ST, 1);
        // Vor dem ersten Abgleich hat dieses Pult nur seine eigenen Texte
        // beizutragen, nicht die, die ohne Klasse im Speicher stehen.
        if (eigen) for (var n in hier.texte) if (!hier.texte[n].r) delete hier.texte[n];
        p.dok = vereinige(p.dok, hier).dok;
      }
      ST.k = kl.k; ST.tag = kl.tag; SYNC = 1;
      dokNehmen(ST, p.dok, korb);
      // Der Speicher eines iPads ist nicht der der Buehne. Was sie nicht nennt,
      // steht im Saal nicht da, und ein alter Text von hier waere fremd.
      if (kl.k === "") for (var u in ST.tb) if (!p.dok.texte[u]) ST.tb[u] = tbPruefen(null);
      KL.z = kl.z; KL.k = kl.k; KL.nr = kl.nr; KL.name = kl.name; KL.tag = kl.tag; KL.zeit = kl.zeit;
      if (gewechselt) nachWahl();
      klMerken();
      dokZeigen();
      if (eigen) angebotSenden();
      klRufen();
    });
  }

  // Der Schlag der Buehne, jede Sekunde. Steht dieses Pult bei einer anderen
  // Klasse oder Epoche, ist ihm ein `stand` entgangen. War die Leitung weg, hat
  // es vielleicht etwas, das die Buehne nicht bekam.
  var NACHGEFRAGT = 0;
  function klAbgleich(kl) {
    var t = Date.now(), lang = t - GEHOERT > 2500;
    GEHOERT = t;
    if (!SYNC) return;
    if (kl.k === ST.k && kl.ep === ST.dok.ep && (kl.neues !== KL.neues || kl.zeit !== KL.zeit || kl.bis !== (ST.dok.bis || ""))) {
      KL.neues = kl.neues; KL.zeit = kl.zeit;
      if (kl.bis) ST.dok.bis = kl.bis; else delete ST.dok.bis;
      klRufen();
    }
    // Hoechstens einmal je Sekunde: Die Antwort darauf ist wieder ein Schlag.
    if (kl.k !== ST.k || kl.ep !== ST.dok.ep || kl.nr !== KL.nr) {
      if (t - NACHGEFRAGT < 900) return;
      NACHGEFRAGT = t;
      sende("hallo", { rolle: ROLLE, frisch: 1 });
    }
    else { ST.tag = kl.tag; if (lang) angebotSenden(); }
  }
  // Drueben laeuft ein anderer Bau desselben Decks. Einmal neu laden; hilft das
  // nicht, ist die Buehne die aeltere, und es geht weiter wie bisher. Gemerkt in
  // `history.state`: das gehoert genau diesem Fenster und ueberlebt genau das.
  function neuLaden(bau) {
    try {
      if ((history.state || {}).tsBau === bau) return false;
      history.replaceState(Object.assign({}, history.state, { tsBau: bau }), "");
    } catch (x) { return false; }
    var hub = window.__tsHub;
    if (hub && hub.sichere) hub.sichere();
    location.reload();
    return true;
  }

  // ── typstage.klasse ──
  //
  // Am Pult ist jeder Griff eine Bitte an die Buehne, auf der Buehne die Tat.
  // Beide geben eine Zusage; die des Pults sagt nur, dass die Bitte hinausging.
  var KL_HOERER = [];
  function klRufen() {
    KL_HOERER.forEach(function (fn) { try { fn(KLASSE.stand()); } catch (x) { console.error(x); } });
  }
  // Am Pult geht die Bitte hinaus, und die Buehne sagt, was daraus wurde.
  var KL_WARTET = Object.create(null), KL_RID = 0;
  function klBitte(tu, felder) {
    felder = Object.assign({ tu: tu, nr: KL.nr }, felder);
    if (ROLLE !== "speaker") return klTun(felder);
    var rid = felder.rid = FENSTER + "-" + ++KL_RID;
    if (!sende("klassenwahl", felder)) return Promise.resolve({ fehler: "allein" });
    return new Promise(function (fertig) {
      KL_WARTET[rid] = fertig;
      setTimeout(function () { klAntwort({ rid: rid, fehler: "zeit" }); }, tu === "pdf" ? 180000 : 15000);
    });
  }
  function klAntwort(a) {
    var fn = a && KL_WARTET[a.rid];
    if (!fn) return;
    delete KL_WARTET[a.rid];
    delete a.rid;
    fn(a);
  }
  var KLASSE = {
    stand: function () {
      var i = bisIndex(ST.dok);
      return { z: KL.z, k: KL.k, name: KL.name, nr: KL.nr, tag: KL.tag, rev: ST.dok.rev,
               ablage: KL.ablage, konflikt: !!KL.konflikt, fehler: Object.assign({}, KL.fehler),
               still: !!KL.still, weg: ROLLE === "speaker" ? !!KL.weg : !!RUECK,
               spaet: KL.spaet, letzte: KL.letzte, striche: ST.liste.length,
               offen: offenes().length, gross: !!KL.gross,
               app: ROLLE === "speaker" ? !!KL.app : !!APP, pdf: KL.pdf || null,
               neues: !!(ROLLE === "speaker" ? KL.neues : neuesDa()), zeit: KL.zeit || 0,
               ort: ROLLE === "speaker" ? KL.ort || "" : (APP_START && APP_START.ort) || "",
               bis: i < 0 ? null : { f: SCHLUESSEL[i], nr: i + 1 } };
    },
    liste: function () { return KL.liste.slice(); },
    waehle: function (id, wie) {
      wie = wie || {};
      return klBitte("waehlen", { w: String(id || ""), mit: !!wie.mit, beiseite: !!wie.beiseite, frag: !!wie.frag });
    },
    neu: function (name, wie) { wie = wie || {}; return klBitte("neu", { name: name, mit: !!wie.mit, frag: !!wie.frag }); },
    leeren: function () { return klBitte("leeren"); },
    zurueck: function () { return klBitte("zurueck"); },
    bestaetige: function (id) { return klBitte("bestaetigen", { w: id }); },
    sichernJetzt: function () {
      if (ROLLE === "speaker") return Promise.resolve("");
      // Auch vor dem Neuladen gerufen: Eine Sammlung beendet das nicht. Geht das
      // Deck zu, schickt die App vorher eine `lage` mit `zu`.
      return dokSchreiben(ST);
    },
    sichern: klSichern,
    laden: function (text, wie) { return klBitte("laden", { text: text, wie: wie }); },
    pdf: function () {
      if (ROLLE === "speaker" && !KL.app) return klPdf();
      return klBitte("pdf", { mac: !navigator.maxTouchPoints });
    },
    zeige: function () { return klBitte("zeige", { mac: !navigator.maxTouchPoints }); },
    teile: function () { return klBitte("teile", { mac: !navigator.maxTouchPoints }); },
    bis: function (schluessel) { return klBitte("bis", { w: schluessel }); },
    horch: function (fn) { KL_HOERER.push(fn); },
    // Ein Eintrag aus `EINTRAG`. `setze` aendert nur die genannten Felder.
    eintrag: function (b, id) { return EINTRAG[b] && ST.dok[b][id] ? kopie(ST.dok[b][id]) : null; },
    setze: eintragSetzen,
    eintragHorch: function (b, fn) { EINTRAG_HOERER.push({ b: b, fn: fn }); },
    schluessel: function (i) { return SCHLUESSEL[i]; },
    index: function (s) { return SCHLUESSEL.indexOf(s); },
    offen: offenes,
    passt: klPasst,
    zuweisen: function (id, schluessel) { return klBitte("zuweisen", { w: id, f: schluessel }); },
    verwerfen: function (id) { return klBitte("verwerfen", { w: id }); },
    entwuerfe: entwuerfe,
    entwurf: function (ep, wie) { return klBitte("entwurf", { w: ep, weg: !!(wie && wie.weg) }); }
  };

  // ── Auf Papier ────────────────────────────────────────────────────────────
  //
  // Der Browser druckt, was dasteht: jede Folie mit ihrem letzten Schritt, dazu
  // die Striche. Gestellt wird vor dem Umbruch (`beforeprint` ist synchron) und
  // danach restlos zurueck. Als `stunde` endet es bei der letzten gezeigten
  // Folie, und was keinen Platz im Deck hat, folgt auf eigenen Seiten.
  var DRUCK = null;
  function druckVor(stunde, fest) {
    // Ausdruecklich gestellt gilt, bis es ausdruecklich endet.
    if (DRUCK) { if (!fest) return DRUCK.aus; druckNach(true); }
    tbZu();
    // Aufs Papier kommt der Stand der Klasse, auch vor einem eingefrorenen Saal.
    var eis = FL_FROST, daEis = DA_FROST;
    FL_FROST = DA_FROST = null;
    var D = DRUCK = { fest: !!fest, zurueck: [], aus: null, einmal: 0 };
    function spaeter(fn) { D.zurueck.push(fn); }
    function dazu(wohin, was) { wohin.appendChild(was); spaeter(function () { was.remove(); }); }
    if (!NUR_DRUCK) {
      document.documentElement.dataset.tsDruck = "1";
      spaeter(function () { delete document.documentElement.dataset.tsDruck; });
    }
    function marke(el, wie) { el.dataset.druck = wie; spaeter(function () { delete el.dataset.druck; }); }
    finishTransitionNow();
    var bis = stunde ? bisIndex(ST.dok) : -1, seiten = [];
    SLIDES.forEach(function (f, i) {
      if (bis >= 0 && i > bis) { marke(f, "aus"); return; }
      seiten.push(f);
      stelle(i);
      var letzter = letzterSchritt(i), echt = [];
      // Aufgedeckt, wie im Standbild (`schrittBild`).
      f.querySelectorAll(".ts-el[data-ad-platz]").forEach(function (el) {
        echt.push([el, el.dataset.at]);
        el.dataset.at = el.dataset.adPlatz;
      });
      var weg = [].filter.call(f.querySelectorAll(".ts-el"), function (el) { return zustand(el, letzter) === 0; });
      echt.forEach(function (x) { x[0].dataset.at = x[1]; });
      weg.forEach(function (el) { marke(el, "aus"); });
      // Ein Daumenkino, das noch nie lief, zeigte gar kein Bild; auf Papier
      // setzt Typst das erste. Ein `still:` des Decks kommt im Browser nicht an.
      f.querySelectorAll(".ts-scene,.ts-flipbook").forEach(function (el) {
        var war = el.tsBild, an = [].map.call(el.querySelectorAll(".ts-frame"), function (b) { return b.dataset.on; });
        szeneBild(el, el.classList.contains("ts-scene") ? szeneRahmen(el, letzter) : 0);
        spaeter(function () {
          el.tsBild = war;
          [].forEach.call(el.querySelectorAll(".ts-frame"), function (b, j) {
            if (an[j] === undefined) delete b.dataset.on; else b.dataset.on = an[j];
          });
        });
      });
      tinteSvg(traeger(i), "ts-drucktinte", true).forEach(function (svg) { dazu(f, svg); });
      lueckenStellen(f, letzter, true);
      daStellen(f, true);
      druckTafeln(tafelnZu(i), f);
    });
    // Tafeln zu einer Folie, die es nicht mehr gibt.
    if (stunde) druckTafeln(tafelListe().filter(function (id) { return SCHLUESSEL.indexOf(ST.dok.tafeln[id].nach) < 0; }), B.lastChild);
    FL_FROST = eis; DA_FROST = daEis;
    spaeter(function () { daZeigen(); flZeigen(); });
    function druckTafeln(l, hinter) {
      if (TAFEL_EL) l.filter(tafelVoll).forEach(function (id) {
        var s = document.createElement("section");
        s.className = "ts-slide ts-drucktafel";
        tafelGrund(id, "", s);
        tinteSvg("tafel:" + id, "ts-drucktinte", true).forEach(function (svg) { s.appendChild(svg); });
        hinter.parentNode.insertBefore(s, hinter.nextSibling);
        spaeter(function () { s.remove(); });
        seiten.push(s); hinter = s;
      });
    }
    if (stunde) {
      druckTexte(seiten, spaeter).concat(druckRest(bis)).forEach(function (s) { seiten.push(s); });
      druckSeiten(seiten, dazu);
      var titel = document.title, k = KL.z === "fest" ? KL.name + " – " : "";
      document.title = k + TITEL + " – " + heute();
      spaeter(function () { document.title = titel; });
    }
    seiten = seiten.filter(function (s) { return s.isConnected; });
    if (seiten.length) marke(seiten[seiten.length - 1], "letzte");
    var stil = document.createElement("style");
    stil.textContent = "@page{size:" + CFG.width + "pt " + CFG.height + "pt;margin:0}";
    dazu(document.head, stil);
    return (D.aus = { seiten: seiten.length, format: [CFG.width, CFG.height] });
  }
  function druckNach(fest) {
    var D = DRUCK;
    if (!D || (D.fest && !fest && !D.einmal)) return;
    DRUCK = null;
    D.zurueck.reverse().forEach(function (fn) { fn(); });
  }
  // Ein Text, der laenger ist als sein Kasten: kleiner, und wenn das nicht
  // reicht, steht er am Ende noch einmal ganz.
  function druckTexte(seiten, spaeter) {
    var lang = [];
    seiten.forEach(function (f) {
      f.querySelectorAll(".ts-textbox").forEach(function (el) {
        var a = el.querySelector(".ts-tb-ansicht"), t = tbStand(el.dataset.tbName).t;
        if (!a || !t) return;
        var war = el.style.getPropertyValue("--tb-zoom"), z = +war || 1;
        function passt() { return a.scrollHeight <= a.clientHeight + 1; }
        for (var n = 0; n < 5 && !passt(); n++) el.style.setProperty("--tb-zoom", z /= 1.1);
        if (n) spaeter(function () { el.style.setProperty("--tb-zoom", war); });
        if (!passt()) lang.push({ kopf: el.dataset.tbName, text: t });
      });
    });
    return lang;
  }
  // Was die Klasse von einer Sammlung gesehen hat, die das Deck nicht mehr kennt:
  // nur Gezeigtes, und davon die Gruppen von heute und von „zeige Gruppen 1–n“.
  function daGesehen(s) {
    var e = s.eintraege || {}, bis = (s.ansicht || {}).bis, l = {};
    if (s.gezeigt === true) for (var n in e) {
      var nr = /^[0-9]{1,2}$/.test(e[n].g) ? +e[n].g : null;
      if (e[n].st !== "aus" && (!bis || nr !== null && nr <= bis) && !(s.heute && nr > s.heute)) l[n] = e[n];
    }
    return { eintraege: l };
  }
  function druckRest(bis) {
    var fremd = wort("annotationsOrphans", "Not assigned");
    return offenes().filter(function (o) {
      // Verdraengten Werten sieht niemand mehr an, ob die Klasse sie sehen durfte.
      if (o.von === "werte" || o.art === "folie" && !o.striche) return false;
      if (o.art === "werte") return !!(o.t = daAlsText(o.name, daGesehen(ST.dok.sammlungen[o.name])));
      // Ein Feld hinter der letzten gezeigten Folie: Was dort verdraengt wurde,
      // hat die Klasse so wenig gesehen wie die Folie.
      var wo = o.art === "verdraengt" && bis >= 0
        ? tbAlle().filter(function (el) { return el.dataset.tbName === o.name; }) : [];
      return o.art !== "anzahl" && (!wo.length || wo.some(function (el) {
        return SLIDES.indexOf(el.closest(".ts-slide")) <= bis;
      }));
    }).map(function (o) {
      return { kopf: fremd + " · " + (o.titel ? o.titel + (o.nr ? " (" + o.nr + ")" : "") : o.name),
               text: o.t || "", svg: o.art === "folie" ? tinteSvg(o.id, "ts-drucktinte", true) : null };
    });
  }
  // Aus den Resten hinter den Folien werden Seiten. Langes laeuft weiter.
  function druckSeiten(seiten, dazu) {
    seiten.filter(function (s) { return s.kopf; }).forEach(function (r) {
      var s = null, stuecke = [];
      seiten.splice(seiten.indexOf(r), 1);
      function neu() {
        s = document.createElement("section");
        s.className = "ts-slide ts-druckrest";
        bau("h2", "", s).textContent = r.kopf;
        dazu(B, s);
        seiten.push(s);
      }
      neu();
      if (r.svg) { r.svg.forEach(function (svg) { s.appendChild(svg); }); return; }
      r.text.split("\n").forEach(function (z) {
        do { stuecke.push(z.slice(0, 1200)); z = z.slice(1200); } while (z);
      });
      stuecke.forEach(function (z) {
        var p = bau("p", "", s);
        p.textContent = z;
        if (s.scrollHeight > s.clientHeight + 1 && s.children.length > 2) { neu(); s.appendChild(p); }
      });
    });
  }
  addEventListener("beforeprint", function () { druckVor(false); DRUCK.kam = 1; });
  addEventListener("afterprint", function () { druckNach(false); });

  // Was die App ruft.
  function appNimm(art, daten) {
    if (art === "abgabe") return slNimm(daten);
    if (art === "lage") return slLage(daten);
    if (art === "datei") return csvNimm(daten);
    if (art !== "druck") throw new Error("unknown: " + art);
    if (!NUR_DRUCK) throw new Error("only with #druck");
    var p = dokLesen((daten || {}).doc);
    if (!p.ok) throw new Error("cannot read these annotations: " + p.grund);
    ST = standAus("?", p.dok);
    KL.z = p.dok.klasse.name ? "fest" : "ohne"; KL.name = String(p.dok.klasse.name || "");
    dokZeigen();
    return druckVor(true, true);
  }

  // ── The pointer through to the embed ──────────────────────────────────────
  //
  // Drawing is one of two things one wants to do on a running slide. The
  // other is to operate what is embedded on it: turn a GeoGebra
  // construction, press a button in an embedded page. Both want the same
  // pointer, so a mode decides which of the two gets it. `m` switches.
  //
  // In pointer mode the position travels the same way the strokes do, in
  // fractions of the stage, and the talk window dispatches the matching
  // event inside its own frame at that spot. The speaker's own copy of the
  // frame gets the same event at the same fraction, so both sides see the
  // same gesture and the speaker is not operating something blind.
  //
  // This only reaches a frame this window may read into, which means an
  // `embed(html:)` and thus a `srcdoc`. A foreign address is another
  // origin, and there `postMessage` is the only way in; the embedded
  // document has to answer it itself. That is what `data-spiegel` is for
  // further down.
  // `zeiger`, `stift`, `marker` oder `radier`; `MALWERK` ist, womit zuletzt
  // geschrieben wurde. Seine Farben zeigt die Leiste.
  var MODUS = "stift", MALWERK = "stift", MFARBE = 0;
  var ZIEL_FERN = null;    // what took the press, so a drag stays with it

  // ── Der Zeigepunkt ────────────────────────────────────────────────────
  //
  // Der Zeigermodus reichte die Maus bisher nur in eingebettete Rahmen
  // durch. Auf einer gewoehnlichen Folie -- und das sind die meisten --
  // tat er nichts: gemessen kam der Druck als `{t:"down",x,y}` im Saal an,
  // fand dort keinen Rahmen und verfiel. Wer den Knopf mit dem Mauszeiger
  // fuer einen Laserpointer hielt, hatte recht und bekam nichts.
  //
  // Der Punkt ist genau das fehlende Stueck. Er reist auf demselben Kanal
  // wie bisher (`zeiger`), in Bruchteilen der Buehne wie die Striche, und
  // er kostet keine neue Nachrichtenart: jedes Ereignis, das ohnehin
  // hinueberfaehrt, traegt x und y. Neu sind nur zwei Arten ohne Rahmen:
  // `hin` bewegt allein den Punkt, `weg` nimmt ihn fort.
  var PUNKT = null, PUNKT_AN = 0;
  // Was der Saal sehen soll. `room.pointer: false` schaltet den Punkt ab;
  // die Bedienung eingebetteter Rahmen bleibt davon unberuehrt.
  var RAUM_ZEIGER = (CFG.room || {}).pointer;
  var PUNKT_AUS = RAUM_ZEIGER === false;
  if (RAUM_ZEIGER && typeof RAUM_ZEIGER === "object") {
    if (RAUM_ZEIGER.color) {
      document.documentElement.style.setProperty("--ts-zeiger", RAUM_ZEIGER.color);
    }
    if (RAUM_ZEIGER.size) {
      document.documentElement.style.setProperty("--ts-zeiger-gr", RAUM_ZEIGER.size);
    }
  }
  // Ohne eigene Angabe traegt der Punkt den Akzent des Decks -- dieselbe
  // Farbe, die schon die Ueberzeit der Uhr faerbt. Die zwei Ringe im
  // Stilblatt tragen den Kontrast, nicht die Farbe selbst: gemessen liegt
  // der Akzent auf dem Grund der Abschnittsfolie je nach Thema zwischen
  // 2,95 (`themes.editorial`) und 16,48 (`themes.plain`), und ein Punkt darf
  // nicht davon abhaengen.
  //
  // Ein Verfahren fuer alle diese Zahlen, damit zwei Messungen desselben
  // Paares nicht wie ein Widerspruch aussehen: die zwei Farbwerte selbst,
  // Akzent gegen den Grund der Abschnittsfolie, wie das Thema sie setzt,
  // gerechnet nach WCAG 2.1. Das ergibt `default` 3,94, `lesson` 3,76,
  // `night` 9,77, `plain` 16,48, `editorial` 2,95. Eine in Bildpunkte
  // gerenderte Seite liest eine Spur tiefer, weil der haeufigste Bildpunkt
  // geglaetteter Schrift selten genau ihre Farbe traegt. Dieselbe Zahl steht
  // so auch im CHANGELOG.
  //
  // Was die Ringe tragen, gemessen nach WCAG 2.1: auf heller Folie -- dem
  // weissen Vorgabepapier, also `themes.default` -- der DUNKLE Ring 11,20,
  // auf `themes.night` der HELLE 14,94. Der jeweils andere sinkt dann in den
  // Grund (1,00 und 1,13) und wird dort nicht gebraucht; das ist der Sinn
  // des Paares. Ein eigenes Gruen (#00c853) liest auf derselben hellen Folie
  // 2,14 im Kern und bekommt seine 11,20 trotzdem vom dunklen Ring.
  //
  // Ein Verfahren fuer alle drei Zahlen, und es laeuft ab: Saalfenster
  // 1600x900, Punkt auf 0,5/0,5 der Buehne, Vorgabegroesse 2,2 % -- also ein
  // Kasten von 35,2 px und ein Radius von 17,6 px --, Bildschirmfoto
  // unskaliert gelesen, Grund = haeufigste Farbe auf dem Kreis mit 2,5
  // Radien um die Mitte, heller Ring auf 0,57 und dunkler auf 0,71 Radien.
  // Das ist Punkt 16 von `pruefe-zeiger.js` und `pruefe-zeiger-ff.js`, die
  // bei einer Abweichung von mehr als 0,15 klagen. Dieselben Zahlen stehen
  // im CHANGELOG und in beiden Handbuechern.
  if (CFG.accent && !(RAUM_ZEIGER && RAUM_ZEIGER.color)) {
    document.documentElement.style.setProperty("--ts-zeiger", CFG.accent);
  }

  // Die Ebene entsteht erst, wenn zum ersten Mal gezeigt wird, und sie
  // entsteht in der Laufzeit und nicht im Geruest: ein Deck, das die
  // Laufzeit als eigene Datei laedt (`assets: "split"`, CDN), bekommt den
  // Punkt damit ohne neu gebautes HTML. Hinter #ts-ink eingehaengt --
  // gleiche z-Stufe, spaeter im Baum, also darueber.
  function punktEbene() {
    if (PUNKT && PUNKT.isConnected) return PUNKT;
    var wirt = (INK && INK.parentNode) || B;
    if (!wirt) return null;
    PUNKT = document.createElement("div");
    PUNKT.id = "ts-punkt";
    PUNKT.appendChild(document.createElement("div")).className = "ts-punkt-kern";
    wirt.appendChild(PUNKT);
    return PUNKT;
  }
  function punktSetzen(x, y) {
    if (PUNKT_AUS) return;
    var p = punktEbene();
    if (!p) return;
    var k = p.firstChild;
    k.style.left = (x * 100).toFixed(3) + "%";
    k.style.top = (y * 100).toFixed(3) + "%";
    if (!PUNKT_AN) { PUNKT_AN = 1; p.dataset.an = "1"; }
  }
  function punktWeg() {
    if (!PUNKT_AN) return;
    PUNKT_AN = 0;
    if (PUNKT) delete PUNKT.dataset.an;
  }
  // Beim Folienwechsel geht der Punkt aus: er zeigte auf etwas, das nicht
  // mehr da ist. Beim Schrittwechsel bleibt er -- wer auf einen Begriff
  // zeigt und dabei die naechste Zeile aufdeckt, meint weiter denselben
  // Begriff. Dieselbe Trennung fuehrt die Tinte (`tinteFolie`).
  var PUNKT_FOLIE = -1;
  function punktFolie() {
    var si = (current >= 0 && STEPS[current]) ? STEPS[current].slide : -1;
    if (si === PUNKT_FOLIE) return;
    PUNKT_FOLIE = si;
    punktWeg();
  }

  // Which frame lies under a point of the stage. Not `elementFromPoint`:
  // in the speaker view the embeds are switched off for hit testing, and
  // there they would never be found. Rectangles hold in both windows.
  function zeigerRahmen(cx, cy) {
    var st = STEPS[current];
    if (!st || !SLIDES[st.slide] || TAFEL) return null;
    var treffer = null;
    SLIDES[st.slide].querySelectorAll(".ts-el iframe").forEach(function (f) {
      var el = f.closest(".ts-el");
      if (el) {
        var cs = getComputedStyle(el);
        // Something that is not on the slide yet must not catch the
        // pointer either, otherwise a click would land on a frame the hall
        // cannot even see.
        if (cs.visibility === "hidden" || +cs.opacity < 0.05) return;
      }
      var r = f.getBoundingClientRect();
      if (!r.width || !r.height) return;
      if (cx >= r.left && cx <= r.right && cy >= r.top && cy <= r.bottom) treffer = f;
    });
    return treffer;
  }

  // One event into the frame. The constructors are taken from the frame's
  // own window, so an `instanceof` inside it says yes.
  function zeigerSchuss(win, ziel, typ, ix, iy, knopf, dy, klick) {
    var basis = { bubbles: true, cancelable: true, composed: true, view: win,
                  clientX: ix, clientY: iy, screenX: ix, screenY: iy,
                  button: 0, buttons: knopf };
    if (typ === "wheel") {
      if (!win.WheelEvent) return;
      var w = {}; for (var q in basis) w[q] = basis[q];
      w.deltaY = dy; w.deltaMode = 0;
      ziel.dispatchEvent(new win.WheelEvent("wheel", w));
      return;
    }
    // First the pointer event, then the mouse event, exactly as the
    // browser does it. And as the browser does it: whoever cancels the
    // pointer event gets no mouse event afterward. Without this line, a
    // page that listens to both would handle every gesture twice.
    if (win.PointerEvent) {
      var p = {}; for (var k in basis) p[k] = basis[k];
      p.pointerId = 1; p.pointerType = "mouse"; p.isPrimary = true;
      p.width = 1; p.height = 1; p.pressure = knopf ? 0.5 : 0;
      if (!ziel.dispatchEvent(new win.PointerEvent("pointer" + typ, p))) return;
    }
    if (!win.MouseEvent) return;
    ziel.dispatchEvent(new win.MouseEvent("mouse" + typ, basis));
    // A click is only a click if press and release met the same element.
    if (typ === "up" && klick) ziel.dispatchEvent(new win.MouseEvent("click", basis));
  }

  function zeigerZustellen(ev) {
    if (!B || !ev) return;
    // Zwei Arten ohne Rahmen. `weg` nimmt den Punkt fort, `hin` bewegt ihn
    // allein -- ein Schweben ueber der Folienkopie soll im Saal zu sehen
    // sein, aber nichts anklicken.
    if (ev.t === "weg") { punktWeg(); return; }
    if (typeof ev.x !== "number") return;
    punktSetzen(ev.x, ev.y);
    if (ev.t === "hin") return;
    var r = B.getBoundingClientRect();
    if (!r.width || !r.height) return;
    var cx = r.left + ev.x * r.width, cy = r.top + ev.y * r.height;
    var f = zeigerRahmen(cx, cy);
    if (!f) { if (ev.t === "up") ZIEL_FERN = null; return; }
    var doc = null, win = null;
    try { doc = f.contentDocument; win = f.contentWindow; } catch (x) {}
    if (!doc || !win) return;
    // The frame is spanned in slide units and scaled onto the stage. Its
    // rectangle is therefore the size on screen, while inside it counts
    // unscaled. Dividing by the scale is the whole conversion. `style.zoom`
    // stays in the chain for a frame that a previous version had sized.
    var fr = f.getBoundingClientRect();
    var z = parseFloat(f.dataset.skala) || parseFloat(f.style.zoom) || 1;
    var ix = (cx - fr.left) / z, iy = (cy - fr.top) / z;
    var unten = null;
    try { unten = doc.elementFromPoint(ix, iy); } catch (y) {}
    // While the button is down, everything goes to whoever took the press,
    // even if the pointer has long since left it. That is what makes
    // dragging a point work at all.
    var ziel = (ev.t !== "down" && ZIEL_FERN && ZIEL_FERN.isConnected)
      ? ZIEL_FERN : unten;
    if (!ziel) return;
    if (ev.t === "down") ZIEL_FERN = ziel;
    zeigerSchuss(win, ziel, ev.t, ix, iy, ev.k || 0, ev.d || 0,
                 ev.t === "up" && unten === ZIEL_FERN);
    if (ev.t === "up") ZIEL_FERN = null;
  }

  function zeigerBuendel(liste) {
    if (!liste) return;
    for (var i = 0; i < liste.length; i++) zeigerZustellen(liste[i]);
  }
  // At ourselves first, then across, and through the stream so that the
  // order of press, drag and release survives the crossing.
  function zeigerSenden(ev) {
    zeigerZustellen(ev);
    strom("zeiger", ev);
  }
  // Eingefroren nimmt dieses Fenster nichts an. Der Saal zeigt dann eine
  // andere Folie als das Pult, und ein Punkt darauf zeigte auf die falsche
  // Stelle -- gemessen ging bisher sogar ein Klick in einen eingefrorenen
  // Rahmen, waehrend der Sprecher zwei Folien weiter auf Text zeigte.
  horch("zeiger", function (d) {
    if (FROST) { punktWeg(); return; }
    zeigerBuendel(d.punkte);
    // Solange im Saal ein Punkt steht, laeuft die Wache mit. Sie ist die
    // einzige Stelle, die ein geschlossenes Pult bemerkt -- ohne sie bliebe
    // ein Punkt stehen, dessen Hand es nicht mehr gibt, bis zum naechsten
    // Folienwechsel. Sie endet mit dem Punkt.
    if (ROLLE !== "speaker" && PUNKT_AN) wacheAn();
  });

  // The counterpart in the talk window: what came from the view goes into
  // the frame of the same name. Only on the running slide, since only that
  // one is visible, and a state for a slide long since paged past would
  // land in an applet that is reset from the base anyway on the next step.
  horch("spiegel", function (d) {
    if (ROLLE === "speaker" || !d.punkte) return;
    var st = STEPS[current];
    if (!st) return;
    for (var i = 0; i < d.punkte.length; i++) {
      var p = d.punkte[i];
      SLIDES[st.slide].querySelectorAll(".ts-bridged").forEach(function (node) {
        if (node.dataset.bridge !== p.b) return;
        var f = node.querySelector("iframe");
        if (!f || !f.contentWindow || f.dataset.live !== "1") return;
        f.contentWindow.postMessage({ typstage: 1, spiegel: 1, stand: p.s }, "*");
      });
    }
  });

  // ── Talk window: black ────────────────────────────────────────────────────
  //
  // pdfpc separates two things, and that is worth adopting: *black* makes
  // the hall dark, *freeze* leaves the picture standing while the speaker
  // already keeps paging in their own view. The first hangs off an
  // attribute on the root element and is pure presentation; the second
  // sits inside `fernGoto`, because that is where the remote step arrives.
  function schwarzMedien(an) {
    var st = STEPS[current];
    if (!st) return;
    if (an) {
      gehaltene = [];
      SLIDES[st.slide].querySelectorAll("video,audio,iframe[data-ts-youtube]").forEach(function (v) {
        if (!v.paused) { gehaltene.push(v); v.pause(); }
      });
      // Ein gefuehrter Rahmen haelt am Pult an und bringt den Saal nach.
      var laufen = medienHier().filter(function (m) { return m.rahmen && !m.paused; });
      var gemerkt = laufen.map(function (m) { return { id: m.id, pult: rahmenPult(m.id) ? 1 : 0 }; });
      laufen.forEach(function (m) { medienBefehl({ id: m.id, action: "pause" }); });
      rahmenMerken(gemerkt);
      return;
    }
    // Only restart what was running before: a video the speaker had paused
    // by hand stays paused.
    //
    // Eines mit Frist wird NEU GESTELLT und nicht fortgesetzt: vierzig
    // Sekunden Schwarz verschoeben sein Ende sonst um vierzig Sekunden, und
    // punktgenau war der ganze Zweck.
    gehaltene.forEach(function (v) {
      var w = v.parentNode;
      // Im Dunkeln zurueckgeblaettert, bis es verdeckt war: dann nicht.
      if (!youtubeVisible(v)) return;
      if (w && w.dataset && w.dataset.endsAt && !w.tsMediaManual) { fristStellen(w); return; }
      var p = v.play(); if (p && p.catch) p.catch(function () {});
    });
    gehaltene = [];
    rahmenGehalten.forEach(function (g) {
      if (youtubeVisible(rahmenVon(g.id)) && (g.pult !== 2 || rahmenPult(g.id))) medienBefehl({ id: g.id, action: "play" });
    });
    rahmenMerken([]);
    // Und was im Dunkeln erst zu sehen gekommen waere, faengt jetzt an.
    mediaOn(st.slide);
  }
  // Schwarz von der eigenen Tastatur oder vom Klicker am Buehnenrechner. Dieses
  // Fenster zeigt es, also gilt es sofort, auch ohne Pult; die Pulte daneben
  // bekommen den neuen Wert und kein "umschalten" -- zwei Pulte, die beide
  // umschalten, hoeben sich auf.
  //
  // `SCHWARZ_EIGEN` haelt die Wache davon ab, ein Schwarz zu loesen, zu dem es
  // nie ein Pult gab. Die Taste dagegen liegt jetzt hier.
  var SCHWARZ_EIGEN = 0;
  function schwarzHier() {
    var an = !saalDunkel();
    if (an) document.documentElement.dataset.tsSchwarz = "1";
    else delete document.documentElement.dataset.tsSchwarz;
    SCHWARZ_EIGEN = an ? 1 : 0;
    schwarzMedien(an);
    sende("saal", { schwarz: an ? 1 : 0 });
    sichtMerken();
  }
  if (ROLLE === "speaker") horch("saal", function (d) {
    SCHWARZ = d.schwarz ? 1 : 0;
    uhrZeigen();
  });
  function auftauen() {
    FROST = 0;
    TB_FROST = FL_FROST = DA_FROST = null;
    try { sessionStorage.removeItem("ts-frost:" + DECK); } catch (x) {}
    tinteNeu();
    tbAlle().forEach(function (el) { tbMalen(el.dataset.tbName, true); });
    tafelMalen(); daZeigen(); flZeigen(); slMalen();
    // On thawing, the talk catches up on what it missed.
    var z = FROST_ZIEL;
    FROST_ZIEL = null;
    if (z != null && z !== current) fernGoto(z, false);
    // Derselbe Schritt, aber vielleicht andere cue-Punkte darauf.
    else if (STEPS[current] && adHier().length) { stumm++; try { goto(current, true); } finally { stumm--; } }
  }
  function sichtLoesen() {
    // Und der Zeigepunkt. Er haengt an einer Hand, die nicht mehr da ist:
    // ein Pult, das geschlossen wurde, nimmt seinen Punkt sonst nicht mit,
    // und im Saal stuende er bis zum naechsten Folienwechsel.
    punktWeg();
    if (document.documentElement.dataset.tsSchwarz && !SCHWARZ_EIGEN) {
      delete document.documentElement.dataset.tsSchwarz;
      schwarzMedien(false);
    }
    if (FROST) auftauen();
    // Und die Vollbilduhr. Sie deckt den Saal genauso zu wie schwarz, es
    // steht nur etwas darauf; ohne diese Zeile waere sie ein neuer Weg,
    // einen Saal dunkel zurueckzulassen -- und im Buehnenfenster gibt es
    // keine Taste dagegen, und es soll dort keine geben.
    // Nur eine fremde. Die eigene fuehrt dieses Fenster, und ein Partner, der
    // nie da war, kann sie nicht zurueckgelassen haben.
    if (UHR && !UHR.eigen) uhrAus();
    sichtMerken();
  }

  // A reload of the talk window used to let the hall go bright for the
  // duration of loading, until the next heartbeat brought the black back:
  // a visible flash onto a slide no one is supposed to see. `sessionStorage`
  // belongs to exactly this one tab and survives exactly its reload,
  // nothing more is asked of it. The channel remains `postMessage`; this
  // here is only a memory across the load, and if it fails, everything is
  // as before.
  // Die Uhr kommt als dritter Wert dazu, und sie ist der einzige, der eine Zeit
  // mitbringt. Buehnenzeit ueberlebt kein Neuladen -- in der neuen Seite faengt
  // sie wieder bei null an, ein Stempel von vorher ist dort eine beliebige
  // Zahl. Gemerkt wird deshalb eine WANDUHR-FRIST, `Date.now() + rest*1000`:
  // der Augenblick, an dem die Uhr ablaufen wird. Beim Wiederherstellen wird
  // daraus eine Restdauer, mit der sich die Uhr in Buehnenzeit neu spannt. Die
  // eine Stelle, an der sich die beiden Basen beruehren.
  //
  // Unter festgenagelter Uhr ist die Frist Unsinn -- `rest` steht still,
  // `Date.now()` nicht. Hinnehmbar: ein Prueflauf laedt nicht neu, und
  // ausserhalb eines Prueflaufs ist nichts festgenagelt.
  function sichtMerken() {
    try {
      var u = "";
      if (UHR) {
        var rest = UHR.rest == null ? UHR.dauer - UHR.vor : UHR.rest;
        u = ":" + Math.round(jetzt() + rest * 1000) + "," + UHR.dauer
              + "," + UHR.lauf + "," + (UHR.eigen ? 1 : 0);
        // Und Art, Ort und Groesse. Ohne sie kaeme eine angeheftete Uhr als
        // Vollbild wieder und deckte die Aufgabe zu -- und das Pult uebernaehme
        // die falsche Art aus der Begruessung.
        var o = UHR_KNOTEN && UHR_KNOTEN.tsOrt;
        if (o && o.art === "fest") {
          u += ",fest," + (+o.x || 0) + "," + (+o.y || 0) + "," + (+o.s || 1);
        }
      }
      sessionStorage.setItem("ts-sicht:" + DECK,
        (document.documentElement.dataset.tsSchwarz ? (SCHWARZ_EIGEN ? "2" : "1") : "0")
          + (FROST ? "1" : "0") + u);
    } catch (x) {}
  }
  function sichtErinnern() {
    if (ROLLE === "speaker") return;
    var alt = null;
    try { alt = sessionStorage.getItem("ts-sicht:" + DECK); } catch (x) { return; }
    if (!alt || alt === "00") return;
    if (/[12]/.test(alt.charAt(0))) {
      SCHWARZ_EIGEN = alt.charAt(0) === "2" ? 1 : 0;
      document.documentElement.dataset.tsSchwarz = "1";
      var weiter = null;
      try { weiter = JSON.parse(sessionStorage.getItem("ts-rahmen:" + DECK)); } catch (x) {}
      schwarzMedien(true);
      if (Array.isArray(weiter)) rahmenMerken(weiter.filter(function (g) {
        return g && g.pult && rahmenVon(g.id); }).map(function (g) { return { id: g.id, pult: 2 }; }));
    }
    if (alt.charAt(1) === "1") { FROST = 1; tbFrostErinnern(); }
    // Aus der Frist wieder eine Dauer. Was das Laden gekostet hat, ist der Uhr
    // abgezogen: die Klasse draussen wartet ja auch. Abgelaufen heisst nicht
    // abgeschaltet -- sie kommt in ihrer Ueberzeit wieder.
    var st = alt.indexOf(":") > 0 ? alt.slice(alt.indexOf(":") + 1).split(",") : null;
    // Vertraeglich nach hinten: ein Stand von gestern hat drei Felder, das
    // vierte ist dann `undefined` und `+undefined || 0` gibt 0 -- also genau
    // das bisherige Verhalten. Dasselbe Muster wie in `standErinnern`.
    if (st && st.length >= 3) {
      var dauer = +st[1], verstrichen = dauer - (+st[0] - jetzt()) / 1000;
      // Eine Frist jenseits des Deckels hat niemand mehr im Blick -- der
      // Rechner stand ueber Nacht. Dann bleibt die Uhr aus.
      if (isFinite(dauer) && isFinite(verstrichen)
          && verstrichen < dauer + UHR_DECKEL) {
        uhrStellen(dauer, +st[2], verstrichen, +st[3] || 0);
        if (st[4] === "fest") {
          uhrOrt("fest", +st[5], +st[6], +st[7]);
          sichtMerken();
        }
      }
    }
    // The guard lifts that again right away if no one is there anymore: a
    // memory without a partner is exactly the case it was built for.
    wacheAn();
  }

  // A hall that stays black because the window was closed with a keypress
  // is the worst thing this view can cause: in the talk window there is no
  // key against it, and there should not be one either, because a deck
  // without a speaker view must not gain a new dependency on one. If the
  // heartbeat stays absent or the partner is gone, the talk lifts black and
  // frost on its own. The guard only runs once either one is on, and stops
  // again as soon as both are off.
  var WACHE = 0, WACHE_SCHLAG = 0;
  function wacheAn() {
    if (WACHE) return;
    WACHE_SCHLAG = Date.now();
    WACHE = setInterval(function () {
      var jetzt = Date.now();
      var eigenerVerzug = jetzt - WACHE_SCHLAG;
      WACHE_SCHLAG = jetzt;
      // `UHR` steht mit in dieser Bedingung, sonst liefe die Wache bei einer
      // blossen Vollbilduhr gar nicht erst -- und dann waere sie das einzige,
      // was einen Saal ohne Sprecherfenster zugedeckt zuruecklaesst.
      // Eine Uhr, die dieses Fenster selbst fuehrt, geht die Wache nichts an:
      // sie deckt den Saal nicht zu, und es gibt keinen Partner, dessen
      // Verschwinden sie aufheben muesste. Ohne diese Ausnahme raeumte die
      // Wache jede per Ziffer gestartete Uhr rund eine Sekunde nach dem
      // Neuladen wieder ab.
      if (!FROST && (!document.documentElement.dataset.tsSchwarz || SCHWARZ_EIGEN)
          && (!UHR || UHR.eigen) && !PUNKT_AN) {
        clearInterval(WACHE); WACHE = 0; return;
      }
      // What is measured is the partner, not the clock. `closed` on the
      // window handle is exactly that signal: it is synchronous, it does
      // not lie, and it is one of the few properties that can be read even
      // across origin boundaries. That makes it work in the case where
      // Firefox gives every local file its own origin.
      if (!partner()) { sichtLoesen(); return; }
      // If this thread itself stalled, a stale `LETZTER_SCHLAG` says
      // nothing about the partner: its messages are then still sitting in
      // the queue and will be delivered momentarily. Whoever confuses that
      // would lift the freeze because this window itself was busy for a
      // moment. So a delayed beat of our own resets the deadline instead.
      if (eigenerVerzug > 2500) { LETZTER_SCHLAG = jetzt; return; }
      // What remains is a coarse net for the one case `closed` does not
      // know: the window stands open but meanwhile carries a different
      // page. One minute, so a mere stall does not fall into it.
      if (jetzt - LETZTER_SCHLAG > 60000) sichtLoesen();
    }, 1000);
  }

  if (ROLLE !== "speaker") horch("sicht", function (d) {
    // Nur bei einem echten Wechsel. `sicht` traegt immer alle Werte: eine
    // Uhr, die im Dunkeln gestellt wird, meldet Schwarz noch einmal, und beim
    // zweiten Mal liefe nichts mehr, was sich `schwarzMedien` merken koennte
    // -- nach dem Hellschalten blieb das Video stehen.
    if (d.schwarz != null && !!d.schwarz !== saalDunkel()) {
      if (d.schwarz) document.documentElement.dataset.tsSchwarz = "1";
      else delete document.documentElement.dataset.tsSchwarz;
      SCHWARZ_EIGEN = 0;
      schwarzMedien(!!d.schwarz);
    }
    if (d.frost != null) {
      // Und der schon stehende Punkt geht mit. Die Schranke in
      // `horch("zeiger")` faengt nur, was WAEHREND des Frosts ankommt --
      // gemessen: Punkt auf 0,4/0,4, Taste `e`, die Hand bleibt liegen, und
      // im Saal stand er weiter; nach zwei Pfeilen am Pult stand er immer
      // noch dort, auf einer Folie, die das Pult laengst verlassen hatte. Er
      // ging erst weg, als der Sprecher die Maus wieder bewegte. Ein Punkt
      // ohne Hand zeigt auf nichts.
      if (d.frost) { if (!FROST) tbEinfrieren(); FROST = 1; punktWeg(); } else if (FROST) auftauen();
    }
    // Der dritte Wert. `uhr` ist die ganze Dauer in Sekunden, 0 heisst aus,
    // `uhrLauf` die Nummer des Laufs. An ihr allein haengt, ob neu gestempelt
    // wird: kaeme dieselbe Nachricht ein zweites Mal, etwa weil ein Partner
    // sich neu anmeldet, spraenge die Uhr sonst mitten in der Pause auf ihren
    // Anfang. Gleicher Lauf heisst nur nachziehen. Das ist der Unterschied zu
    // `schwarz` und `frost`, die keine Zeit mitbringen.
    if (d.uhr != null) {
      // Eine eigene Uhr ueberlebt ein Pult, das noch nichts von ihr weiss.
      // Der Abgleich drueben holt sie sich innerhalb von anderthalb Sekunden
      // ueber die Begruessungsantwort; bis dahin darf sein `uhr: 0` sie nicht
      // abraeumen.
      if (!d.uhr) { if (UHR && !UHR.eigen) uhrAus(); }
      else if (!UHR || UHR.lauf !== d.uhrLauf) uhrStellen(d.uhr, d.uhrLauf, 0);
      // Von hier an fuehrt das Pult sie: dieselbe Laufnummer kommt zurueck,
      // also hat es sie uebernommen, und das Eigentum faellt.
      else { uhrDauer(d.uhr); UHR.eigen = 0; }
      // Art und Ort kommen bei *jedem* Schlag mit und nicht nur beim Stempeln:
      // eine Uhr, die am Pult gerade verschoben wird, soll drueben mitwandern.
      if (UHR) uhrOrt(d.uhrArt, d.uhrX, d.uhrY, d.uhrS);
    }
    if (FROST || document.documentElement.dataset.tsSchwarz || UHR) wacheAn();
    sichtMerken();
  });

  // ── Speaker view: the building blocks ─────────────────────────────────────

  // A slide's note as plain text, empty if there is none and always empty in
  // the talk window. It sits as `data-note` on the overlay layer, because that
  // was set in the context of the slide. The typeset note is `notizModell`.
  function notiz(i) {
    var f = SLIDES[i];
    return (f && attr(f, "note")) || "";
  }

  // What the next keypress would do: another step on the same slide, a new
  // slide, or nothing more. `STEPS` knows this, because it holds each
  // step's slide.
  function weiter(n) {
    if (n == null) n = current;
    var hier = STEPS[n], nach = STEPS[n + 1];
    if (!nach) {
      return { art: "ende", index: n, slide: hier ? hier.slide : 0,
               step: hier ? hier.step : 1 };
    }
    return { art: (hier && nach.slide === hier.slide) ? "schritt" : "folie",
             index: n + 1, slide: nach.slide, step: nach.step };
  }

  // A slide as a still image, and specifically at a *particular* step.
  // `miniatur` cannot do that: there only the background is copied, and the
  // faded-in parts sit as sprites in the overlay layer. For the preview
  // that is the whole difference, because the question is not "what does
  // the next slide look like" but "what stands there after the next
  // keypress", and that is often the same slide with one more part.
  //
  // `stelle` first, because the sprites get their places from the marks in
  // the background. A slide that has never been on has none yet.
  // Ein geklontes SVG bringt die Namen seiner Teile mit, und im Dokument gibt
  // es sie damit zweimal. Ein `href="#..."` und ein `url(#...)` treffen dann
  // *das erste* Vorkommen -- also das Original. Gemessen auf `ziehen`: der
  // Klon der Szene stand mit 120x89 Pixeln sichtbar da, trug 19 465 Zeichen
  // Inhalt, und gemalt wurde nichts. Der Schnittpfad des Klons zeigte auf den
  // Schnittpfad der laufenden Folie, und der liegt in einem anderen
  // Koordinatensystem: alles fiel heraus.
  //
  // Also bekommen die Namen im Klon eine eigene Endung. Nur im Klon -- das
  // Original bleibt, wie es ist.
  var KLON_NR = 0;
  function namenEindeutig(wurzel) {
    var nr = ++KLON_NR, karte = {};
    wurzel.querySelectorAll("[id]").forEach(function (e) {
      var alt = e.id, neu = alt + "-k" + nr;
      karte[alt] = neu;
      e.id = neu;
    });
    if (!Object.keys(karte).length) return;
    var zeiger = ["href", "xlink:href", "clip-path", "mask", "fill", "stroke",
                  "filter", "marker-start", "marker-mid", "marker-end"];
    wurzel.querySelectorAll("*").forEach(function (e) {
      zeiger.forEach(function (a) {
        var v = e.getAttribute(a);
        if (!v) return;
        var m = /^#(.+)$/.exec(v);
        if (m && karte[m[1]]) { e.setAttribute(a, "#" + karte[m[1]]); return; }
        var u = /^url\(#(.+)\)$/.exec(v.trim());
        if (u && karte[u[1]]) e.setAttribute(a, "url(#" + karte[u[1]] + ")");
      });
    });
  }

  // ── Notiz und Loesung lesen ───────────────────────────────────────────────
  //
  // Aus dem gesetzten HTML wird eine flache Liste von Teilen, in der Reihenfolge
  // der Quelle:
  //
  //   {art: "zeile",   at, tief, nr, leit, el}   ein Punkt, ein Absatz, ein Satz
  //   {art: "tabelle", at, el}                   steht nicht im Text, sondern
  //   {art: "bild",    at, el}                   daneben in der Materialkachel
  //
  // `at` ist der Schritt aus `/ 3:` oder `null` fuer die ganze Folie -- auch dann,
  // wenn es den Schritt auf dieser Folie nicht gibt. `leit` ist das Anfangswort
  // ("Fehler", "Frage") ohne Doppelpunkt; im `el` steht es dann nicht mehr. `nr`
  // ist die Nummer in einer gezaehlten Liste. `el` haengt an keinem Dokument und
  // bleibt unberuehrt: eingehaengt wird, was `teilBauen` daraus macht.
  var LEITWORT = /^\s*(\p{Lu}[^:.!?\u201e\u201c\u201d"()]{0,24}?)\s*:(?=\s|$)/u;
  // Das HTML dazu beschreibt `src/notes.typ`: Zeilen aus `/ 3:` stehen in
  // einem `.ts-nz` mit `data-at`, ein Bild in einem `.ts-bild`. Ein gezeichnetes
  // Zeichen (`.ts-zeichen`) fliesst dagegen in seiner Zeile mit.
  var NZ_BLOCK = ".ts-nz,p,div,ul,ol,pre,blockquote,h1,h2,h3,h4,h5,h6";
  var NZ_MATERIAL = "table,.ts-bild,img,figure";
  function notizLesen(inhalt, schritte, saetze) {
    var teile = [];
    function schrittZahl(t) {
      var n = +t;
      return n >= 1 && n <= schritte && n % 1 === 0 ? n : null;
    }
    function zeile(knoten, at, wo) {
      var el = document.createElement("span");
      knoten.forEach(function (n) { el.appendChild(document.importNode(n, true)); });
      if (!el.textContent.trim() && !el.querySelector("svg")) return;
      (wo.satz ? satzTeilen(el) : [el]).forEach(function (e) {
        teile.push({ art: "zeile", at: at, tief: wo.tief, nr: wo.nr, leit: leitwort(e), el: e });
        wo.nr = null;
      });
    }
    // Was in einer Zeile fliesst, sammelt sich in `lose`, bis ein Block oder ein
    // Stueck Material kommt. `wo`: {tief, nr, satz, liste}.
    function gehe(eltern, at, wo) {
      var lose = [];
      function leeren() { if (lose.length) zeile(lose, at, wo); lose = []; }
      eltern.childNodes.forEach(function (n) {
        if (n.nodeType !== 1) { if (n.nodeType === 3) lose.push(n); return; }
        // Ein Umbruch von Hand macht eine Zeile, in einer Liste nur einen Umbruch.
        if (n.tagName === "BR" && wo.satz) { leeren(); return; }
        var block = n.matches(NZ_BLOCK);
        if (n.matches(NZ_MATERIAL)) {
          leeren();
          teile.push({ art: n.matches("table") || n.querySelector("table") ? "tabelle" : "bild",
                       at: at, el: document.importNode(n, true) });
          return;
        }
        if (!block && !n.querySelector(NZ_BLOCK + "," + NZ_MATERIAL)) { lose.push(n); return; }
        leeren();
        if (n.matches("ul,ol")) {
          var nr = n.matches("ol") ? +(n.getAttribute("start") || 1) : 0;
          for (var li = n.firstElementChild; li; li = li.nextElementSibling) {
            if (nr) nr = +(li.getAttribute("value") || nr);
            gehe(li, at, { tief: wo.liste ? wo.tief + 1 : wo.tief, nr: nr ? nr++ : null,
                           satz: false, liste: true });
          }
        } else if (n.matches(".ts-nz")) {
          // Mit Schritt oder Wort hat jemand die Zeile selbst gemacht; geteilt
          // wird sie nicht mehr.
          gehe(n, n.dataset.at ? schrittZahl(n.dataset.at) : at,
               { tief: wo.tief, nr: null, satz: false });
        } else gehe(n, at, wo);
      });
      leeren();
    }
    if (inhalt) gehe(inhalt, null, { tief: 0, nr: null, satz: !!saetze, liste: false });
    return teileSortiert(teile);
  }
  function teileSortiert(teile) {
    return { teile: teile,
             zeilen: teile.filter(function (t) { return t.art === "zeile"; }),
             material: teile.filter(function (t) { return t.art !== "zeile"; }) };
  }
  // Nimmt das Anfangswort aus der Zeile heraus und gibt es zurueck.
  function leitwort(el) {
    // `/ Schnelle: ...` ist schon ausgezeichnet.
    var fertig = el.querySelector(".ts-nw");
    if (fertig) {
      var wort = fertig.textContent.trim().replace(/\s*:$/, "");
      var danach = fertig.nextSibling;
      fertig.remove();
      if (danach && danach.nodeType === 3) danach.data = danach.data.replace(/^\s+/, "");
      return wort;
    }
    var w = document.createTreeWalker(el, NodeFilter.SHOW_TEXT), t = w.nextNode();
    while (t && !t.data.trim()) t = w.nextNode();
    // Nur ganz vorn: steht eine Formel davor, ist es kein Anfangswort.
    if (!t || (t.parentNode.closest && t.parentNode.closest("math"))) return "";
    var m = LEITWORT.exec(t.data);
    if (!m) return "";
    // Allein ist es keins, sondern die ganze Zeile.
    if (!el.textContent.trim().slice(m[0].trim().length).trim()) return "";
    t.data = t.data.slice(m[0].length).replace(/^\s+/, "");
    // Der Zwischenraum kann auch erst im naechsten Knoten stehen.
    if (!t.data) {
      var n = w.nextNode();
      if (n && !(n.parentNode.closest && n.parentNode.closest("math"))) n.data = n.data.replace(/^\s+/, "");
    }
    return m[1].trim();
  }
  // Eine alte Notiz ist oft ein Absatz. Er wird an Satzgrenzen geteilt, samt
  // Auszeichnung und Formeln darin.
  function satzTeilen(el) {
    var voll = el.textContent, saetze = satzGrenzen(voll);
    if (saetze.length < 2) return [el];
    function ort(k) {
      var w = document.createTreeWalker(el, NodeFilter.SHOW_TEXT), n, a = 0;
      while ((n = w.nextNode())) {
        if (a + n.length >= k) return [n, k - a];
        a += n.length;
      }
      return [el, el.childNodes.length];
    }
    var pos = 0, aus = [];
    saetze.forEach(function (s) {
      var r = document.createRange(), a = ort(pos), b;
      if (pos) r.setStart(a[0], a[1]); else r.setStart(el, 0);
      pos += s.length;
      b = ort(pos);
      if (pos < voll.length) r.setEnd(b[0], b[1]); else r.setEnd(el, el.childNodes.length);
      var d = document.createElement("span");
      d.appendChild(r.cloneContents());
      if (s.trim()) aus.push(d);
    });
    return aus;
  }
  // Abkuerzungen, nach denen kein Satz endet, auch wenn ein grosser Buchstabe
  // folgt.
  var KURZWORT = /(^|[\s(\u201e"])((\p{L}\.\s?){1,3}|(ca|bzw|Nr|S|Abb|usw|vgl|Std|Min|min|evtl|ggf|Kl|Bsp|Dr|Mr|Mrs|vs|etc|approx|No|Fig|p|ex|env|cf)\.)\s*$/u;
  // "am 3. Mai": die Zahl endet keinen Satz, ausser als Ergebnis ("= 3.").
  function satzEnde(vorher, danach) {
    if (danach.trim().length < 4 || /[\p{L}\p{N},;]\s*$/u.test(vorher)) return false;
    if (!/^[\s\u201e\u201c\u00ab\u00bb"(\u00bf\u00a1]*[\p{Lu}\p{Lo}\p{N}\p{S}\u2013-]/u.test(danach)) return false;
    if (/[=\u00b7:\u2248+\u2212\/]\s*\d+\.\s*$/.test(vorher)) return true;
    return !KURZWORT.test(vorher) && !/(^|[\s(])\d{1,2}\.\s*$/.test(vorher);
  }
  function satzGrenzen(text) {
    var roh;
    if (window.Intl && Intl.Segmenter) {
      roh = Array.from(new Intl.Segmenter(document.documentElement.lang || "de",
        { granularity: "sentence" }).segment(text), function (a) { return a.segment; });
    } else roh = text.match(/[^.!?]*[.!?]+["\u201c\u201d\u00bb)]*\s*|[^.!?]+$/g) || [text];
    var aus = [];
    roh.forEach(function (s) {
      var v = aus[aus.length - 1];
      if (v != null && !satzEnde(v, s)) aus[aus.length - 1] += s;
      else aus.push(s);
    });
    return aus;
  }

  // Die Notiz einer Folie, einmal gelesen. Ein Deck ohne `<template>` hat nur den
  // Klartext in `data-note`; der wird Zeile fuer Zeile und Satz fuer Satz geteilt.
  var NOTIZ_MODELL = [];
  function notizModell(i) {
    if (ROLLE !== "speaker" || !SLIDES[i]) return teileSortiert([]);
    if (NOTIZ_MODELL[i]) return NOTIZ_MODELL[i];
    var roh = PULT_ROH[i].notiz;
    if (!roh && notiz(i)) {
      roh = document.createDocumentFragment();
      notiz(i).split("\n").forEach(function (z) {
        // Der Klartext schreibt eine Liste als "\u2022 Punkt" oder "- Punkt".
        var p = /^\s*(?:[-*\u2022\u2013])\s+/.exec(z);
        var e = document.createElement(p ? "ul" : "p");
        (p ? e.appendChild(document.createElement("li")) : e).textContent = p ? z.slice(p[0].length) : z;
        roh.appendChild(e);
      });
    }
    return NOTIZ_MODELL[i] = notizLesen(roh, letzterSchritt(i), true);
  }
  // Die Musterloesungen einer Folie, je Ziel eine: `[{ziel, teile, zeilen,
  // material}]`. `ziel` ist der Name des Feldes oder "slide". Zuerst das Feld,
  // das gefragt ist, dann die ganze Folie, dann die uebrigen Felder; mehrere zum
  // selben Ziel stehen untereinander. Auf der Buehne immer leer.
  //
  // Weder der Inhalt noch ob er offen ist, geht je durch `sende`, `strom` oder in
  // eine Ablage. Wer hier etwas ergaenzt, haelt das ein.
  var LOESUNG_MODELL = [];
  function loesungen(i, feld) {
    if (ROLLE !== "speaker" || !SLIDES[i]) return [];
    if (!LOESUNG_MODELL[i]) {
      var nach = Object.create(null), liste = [];
      PULT_ROH[i].loesung.forEach(function (l) {
        var m = notizLesen(l.inhalt, letzterSchritt(i), false);
        if (!m.teile.length) return;
        if (!nach[l.ziel]) liste.push(nach[l.ziel] = { ziel: l.ziel, teile: [] });
        nach[l.ziel].teile = nach[l.ziel].teile.concat(m.teile);
      });
      LOESUNG_MODELL[i] = liste.map(function (l) {
        var m = teileSortiert(l.teile);
        m.ziel = l.ziel;
        return m;
      });
    }
    function rang(l) { return feld && l.ziel === feld ? 0 : l.ziel === "slide" ? 1 : 2; }
    return LOESUNG_MODELL[i].slice().sort(function (a, b) { return rang(a) - rang(b); });
  }
  // Ein Teil zum Einhaengen, bei jedem Ruf ein neuer. Das Anfangswort steht als
  // `<b class="ts-nz-leit">` davor, und die Namen in seinen SVGs gibt es nur hier.
  function teilBauen(teil) {
    var k = document.createElement("div");
    k.appendChild(teil.el.cloneNode(true));
    // Kein Verweis am Pult: Wer eine Zeile antippt, will sie gross sehen. Ein
    // Netzlink ersetzte sonst das Pult, und ein Querverweis ueberschriebe
    // `#speaker` in der Adresse; nach dem Neuladen waere es eine zweite Buehne.
    k.querySelectorAll("a").forEach(function (a) {
      while (a.firstChild) a.parentNode.insertBefore(a.firstChild, a);
      a.remove();
    });
    namenEindeutig(k);
    var el = k.firstChild;
    if (teil.leit) {
      el.insertBefore(document.createTextNode(" "), el.firstChild);
      var b = document.createElement("b");
      b.className = "ts-nz-leit";
      b.textContent = teil.leit + ":";
      el.insertBefore(b, el.firstChild);
    }
    return el;
  }

  // `alles` zeigt auch die cue-Punkte, die noch niemand genannt hat, jeden auf
  // dem Schritt, fuer den er geschrieben ist. So fragt die Uebersicht: was
  // steht auf dieser Folie. Die Vorschau am Pult fragt, was nach dem naechsten
  // Tastendruck dasteht, und da steht ein ungenannter Punkt nicht.
  function schrittBild(si, schritt, alles) {
    var f = SLIDES[si];
    var m = document.createElement("div");
    m.className = "ts-mini";
    if (!f) return m;
    stelle(si);
    var cp = f.querySelector(".ts-chromep");
    m.innerHTML = f.querySelector(".ts-bg").innerHTML + (cp ? '<div class="ts-minizier">' + cp.innerHTML + "</div>" : "");
    // Auch hier: derselbe Name zweimal im Dokument, und die Verweise des
    // Standbildes zeigen auf die laufende Folie.
    namenEindeutig(m);
    // Die Seitenzahl liegt wie auf der Buehne ueber den Elementen, sonst deckt
    // eine gefuellte Flaeche sie zu.
    var zier = m.querySelector(".ts-minizier");
    var ov = f.querySelector(".ts-ov");
    if (ov) {
      // Read off the originals, applied to the copies further down. A nested
      // element inherits `data-after` from its host, and that lookup needs the
      // slide around it, which the detached copy no longer has.
      var stufen = [], echt = [];
      if (alles) ov.querySelectorAll(".ts-el[data-ad-platz]").forEach(function (el) {
        echt.push([el, el.dataset.at]);
        el.dataset.at = el.dataset.adPlatz;
      });
      ov.querySelectorAll(".ts-el").forEach(function (el) {
        stufen.push(zustand(el, schritt));
      });
      echt.forEach(function (x) { x[0].dataset.at = x[1]; });
      var k = ov.cloneNode(true);
      namenEindeutig(k);
      // A cloned iframe would load the foreign document a second time, a
      // cloned video would play sound a second time. Neither belongs in a
      // still image.
      k.querySelectorAll("iframe,video,audio").forEach(function (x) {
        // Eine ruhige Flaeche haelt den Platz; blosser Ton hat keinen.
        if (x.tagName !== "AUDIO" || x.controls) x.parentNode.dataset.platz = "1";
        x.remove();
      });
      // Und die Schreibfläche samt Leiste: im Standbild steht der gesetzte
      // Text, nicht das offene Feld.
      tbStandbild(k);
      // Und die Ziffern einer adaptiven Gruppe. Sie stehen als Geschwister
      // neben ihren Punkten und werden deshalb mitgeklont -- in der Vorschau
      // schweben sie dann ohne den Text, zu dem sie gehoeren. Waehlen kann man
      // dort ohnehin nicht.
      k.querySelectorAll(".ts-ad-nr,.ts-gap-nr").forEach(function (x) { x.remove(); });
      daStellen(k);
      // Und eine Feder, die gerade faehrt. Der Klon nimmt die Strichelung als
      // Stil mit -- die Animation bleibt beim Original, ihr Ausgangswert nicht
      // --, und so stuende in einem Standbild ein Strich auf halber Strecke,
      // und zwar fuer immer: der Klon wird nie fertig, weil er nie faehrt.
      // Ein Standbild zeigt den Ruhezustand, und dort ist die Zeichnung fertig.
      k.querySelectorAll("[data-ts-feder]").forEach(function (x) {
        x.style.strokeDasharray = "";
        x.style.strokeDashoffset = "";
        x.removeAttribute("data-ts-feder");
      });
      // Und die Szenen auf den Halt, der nach dem naechsten Tastendruck gilt.
      // Der Klon traegt das Bild, das gerade im Vortrag steht; gefragt ist
      // aber, was dann dasteht. Ohne das zeigte die Vorschau eine Szene, die
      // sich nie bewegt.
      k.querySelectorAll(".ts-scene").forEach(function (el) {
        var i = szeneRahmen(el, schritt);
        var f = el.querySelectorAll(".ts-frame");
        for (var j = 0; j < f.length; j++) {
          if (j === i) f[j].dataset.on = "1"; else delete f[j].dataset.on;
        }
      });
      k.querySelectorAll(".ts-el").forEach(function (el, i) {
        el.removeAttribute("data-hold");
        // The preview answers "what stands there after the next keypress",
        // so it has to show the muted state too: otherwise a point that only
        // steps back would look to the speaker as if it had gone.
        var z = stufen[i];
        el.style.opacity = z === 2 ? "1" : (z === 1 ? String(DIM) : "0");
      });
      m.appendChild(k);
    }
    // Und die Kamera. Sie gehoert ins Standbild aus dem Grund, aus dem es
    // dieses Bild ueberhaupt gibt: gefragt ist nicht, wie die Folie aussieht,
    // sondern was nach dem naechsten Tastendruck dasteht -- und faehrt die
    // Kamera dann hinein, ist der Ausschnitt die Antwort. Gemessen wird an der
    // echten Folie, gesetzt wird auf dem Klon: die Verschiebung steht in
    // Prozent und gilt in einem Kasten von zweihundert Pixeln so wie auf der
    // Buehne.
    //
    // Der Klon *musste* ohnehin angefasst werden. `cloneNode` nimmt das
    // Stilattribut mit, also auch eine laufende Fahrt der Sprite-Ebene -- die
    // Kopie des Hintergrunds dagegen entsteht aus `innerHTML` und traegt sie
    // nicht. Ungefragt stuenden die beiden Haelften des Standbilds
    // gegeneinander verschoben.
    var kam = kameraStand(si, schritt);
    var fahrt = kam ? kameraFahrt(f, kam) : folgeFahrt(f, schritt);
    var grund = m.querySelector("svg"), ebene = m.querySelector(".ts-ov");
    // Eine Folie mit Leinwand: der Hintergrund steht wie auf der Buehne auf der
    // ganzen Leinwand (die Sprite-Ebene bringt ihr Mass im Stil mit), und der
    // Kopf liegt still darueber. Als Stil und nicht als Regel, weil das
    // Stilblatt jedes SVG im Standbild auf hundert Prozent zieht.
    var lw = leinwandVon(f), kopf = f.querySelector(".ts-kopf");
    if (lw && grund) {
      grund.style.setProperty("width", (lw.w / CFG.width * 100) + "%", "important");
      grund.style.setProperty("height", (lw.h / CFG.height * 100) + "%", "important");
    }
    if (kopf) {
      kopf = m.appendChild(kopf.cloneNode(true));
      namenEindeutig(kopf);
      kopf.querySelectorAll("svg").forEach(function (s) {
        s.style.position = "static";
        s.style.setProperty("height", "auto", "important");
      });
    }
    if (grund) grund.style.transform = fahrt;
    if (ebene) ebene.style.transform = fahrt;
    m.querySelectorAll(".ts-gap").forEach(function (el) {
      ["role", "tabindex", "aria-pressed", "data-bedienbar", "data-offen"].forEach(function (a) { el.removeAttribute(a); });
    });
    if (zier) m.appendChild(zier);
    // Zuletzt und ohne Fahrt: Auch auf der Buehne liegt die Tinte still.
    m.tsSchritt = schritt;
    tinteAufBild(m, si);
    return m;
  }

  // ── Speaker view: the view ────────────────────────────────────────────────
  //
  // It is built at runtime and not written into the file: the same file
  // carries both views, and the talk window is not supposed to notice
  // anything of this one.
  //
  // The running slide is not rebuilt. It is this window's real stage,
  // which runs along anyway; it is only moved to its place instead of
  // being covered up. That does not only save the rebuild: it thereby
  // shows the running step along with transitions, and the drawing layer
  // already sits over it without any extra work, in exactly the same
  // geometry as on the other side.
  var W = CFG.words || {};
  var SPW = W.sp || {};
  function wort(k, r) { return SPW[k] || r; }
  function hilfeKlasse(t) { return t && t.replace("⇧L|", "⇧K|" + kw("label") + " · ⇧L|"); }
  // Die Woerter zur Klasse; `#` steht fuer das, was hineinkommt.
  var KW = SPW.klasse || {};
  // Woerter der Laufzeit, die `config.typ` nicht mitgibt.
  var NW = {
    de: { orphan: "# ohne Folie", orphans: "Nicht zugeordnet: #. Unter \u201eKlasse\u201c zuordnen.",
          resume: "Weiter bei Folie #", hidden: "#: Werte nicht gezeigt, im PDF leer", board: "Beamer zeigt die Tafel", cut: "Kein Mac \u00b7 Geschriebenes kommt nach",
          minutes: "Minuten", less: "weniger", more: "mehr", pens: ["Schwarz", "Rot", "Blau", "Gr\u00fcn"], markers: ["Gelb", "Gr\u00fcn", "Rosa", "Blau"] },
    fr: { orphan: "# sans diapo", orphans: "Non attribu\u00e9s : #. \u00c0 attribuer sous \u00ab Classe \u00bb.",
          resume: "Reprendre \u00e0 la diapo #", hidden: "# : valeurs non montr\u00e9es, vides dans le PDF", board: "Projecteur : tableau", cut: "Pas de Mac \u00b7 les \u00e9crits suivront",
          minutes: "Minutes", less: "moins", more: "plus", pens: ["Noir", "Rouge", "Bleu", "Vert"], markers: ["Jaune", "Vert", "Rose", "Bleu"] }
  }[document.documentElement.lang.slice(0, 2)]
    || { orphan: "# without slide", orphans: "Not assigned: #. Assign them under \u201cClass\u201d.",
         resume: "Continue at slide #", hidden: "#: values not shown, empty in the PDF", board: "Projector shows the board", cut: "No Mac \u00b7 what you write will follow",
         minutes: "Minutes", less: "less", more: "more", pens: ["Black", "Red", "Blue", "Green"], markers: ["Yellow", "Green", "Pink", "Blue"] };
  // Die Woerter der festen Plaetze und der Blaetter; `{}` fuellt die Laufzeit.
  function pw(k, a, b) { return String((SPW.pult || {})[k] || k).replace("{}", a).replace("{}", b); }
  function nw(k, was) { return NW[k].replace("#", function () { return was; }); }
  function kw(k, was) { return String(KW[k] || k).replace("#", function () { return was; }); }

  var PLATZ = null;        // the box in the frame the stage moves to
  var LEIB = null;         // its grid, whose columns depend on the window
  var ELN = {};            // the displays, looked up once
  var gebaut = 0;
  var UHR_START = 0;       // since when counting runs, 0 = not started yet
  var ZIEL_MIN = 0;        // planned duration in minutes, 0 = no plan

  // Was die Lehrkraft am Teiler gezogen hat, 0 = Vorgabe aus `plan`. `side`: Anteil
  // der Folie an der Breite (.45 bis .7), wo die Notiz daneben steht. `high`: Anteil
  // an ihrer vorgesehenen Hoehe (.6 bis 1), wo die Notiz darunter steht.
  var TEIL = { side: 0, high: 0 };
  // Wo die Notiz im Querformat steht, und um wie viel `+` und `-` ihre Schrift
  // verschieben. Von selbst wechselt sie den Platz nie.
  var NOTIZ_ORT = "side", LUPE_DELTA = 0;

  // ── Was das Pult zeigt: Module und Voreinstellungen ──────────────────────
  //
  // Zwei Ebenen, und sie duerfen nicht verwechselt werden. *Verfuegbar* ist,
  // was das Deck erlaubt (`speaker-view.clock/target/tools` in Typst) und was
  // es inhaltlich gibt (ein Deck ohne Notizen hat keine Notiz) -- das ist
  // hart, samt Tasten, und steht in `modulDa`. *Sichtbar* ist, was die
  // Lehrkraft am Pult davon sehen will -- das ist weich: ausgeblendet heisst
  // nur nicht gezeigt, die Tasten wirken weiter. `r` setzt die Stunde auch
  // dann zurueck, wenn die Anzeige dafuer gerade nicht dasteht.
  //
  // Die Kennungen sind englisch und oeffentlich: dieselben Woerter stehen
  // in Typst, im Speicher und in `typstage.pult`. Eine
  // Uebersetzung dazwischen waere eine Stelle mehr, an der zwei Namen fuer
  // dieselbe Sache auseinanderlaufen.
  //
  // `slide` steht mit in der Liste, ist aber nie abwaehlbar: ein Pult ohne
  // die laufende Folie ist keines, und die Folie ist zugleich die
  // Zeichenflaeche.
  var PULT_MODULE = ["slide", "next", "notes", "elapsed", "progress",
                     "target", "clock", "tools", "media", "solution", "values"];
  // Drei feste Voreinstellungen, nicht umbenennbar. `full` ist das Pult,
  // wie es immer war; `lesson` behaelt, was man im Klassenzimmer braucht
  // -- die Klassenuhr ja, die Vortragsuhren nein --; `minimal` nur das, was
  // man liest.
  var PULT_VOR = {
    full: PULT_MODULE.slice(),
    lesson: ["slide", "next", "notes", "clock", "tools", "media", "solution", "values"],
    minimal: ["slide", "next", "notes", "solution", "values"]
  };
  // Die Auswahl, als Menge der gewuenschten Module. Sie haelt auch Module,
  // die das Deck gar nicht hat: die Auswahl ist ein Wunsch, der fuer jedes
  // Deck gilt, und ein Deck ohne Uhr soll den Wunsch "Uhr an" nicht
  // loeschen -- im naechsten Deck mit Uhr ist er wieder richtig.
  var SICHTBAR = {};
  PULT_VOR.full.forEach(function (m) { SICHTBAR[m] = 1; });
  var PULT_PRESET = "full";
  // Malt der Finger? `null`: ja, bis ein Stift aufgesetzt hat (`PEN_DA`). Danach
  // schreibt der Stift, und der Finger zeigt, bis ein Finger ein Werkzeug waehlt.
  var FINGER = null, PEN_DA = false;
  function fingerMalt() { return FINGER == null ? !PEN_DA : FINGER; }
  // Die ausgelieferte App fuer das iPad bringt eine eigene Leiste mit Pfeilen mit.
  var FORM_APP = /\bTypstageRemote\/1\b/.test(navigator.userAgent);

  // Was das Pult sich merkt, und wo. Drei Lebensdauern, drei Orte:
  //
  //   die Stunde     -- `UHR_START`, seit wann gezaehlt wird. Sie gehoert zu
  //                     diesem Vortrag in diesem Fenster und steht in
  //                     `sessionStorage` (`ts-pult:` + `DECK`). Dazu geht sie
  //                     bei jeder Aenderung an die Buehne, die sie haelt und
  //                     einem neu geoeffneten Pult zurueckgibt (siehe
  //                     `stundeAbgleich`): ein Pult ist ein eigenes Fenster,
  //                     und dessen `sessionStorage` stirbt mit ihm.
  //   die Zieldauer  -- je Deck, in `localStorage` unter dem Pfad der Datei.
  //   alles andere   -- global, in `localStorage` unter `typstage:pult:v1`
  //                     (siehe ganz oben bei `pultSchreiben`).
  //
  // Geschrieben wird feldweise und nur, was sich gegen den zuletzt
  // gelesenen oder geschriebenen Stand wirklich geaendert hat (`PULT_BASIS`).
  // Das ist keine Sparsamkeit, sondern die Rangfolge: was im Speicher steht,
  // schlaegt die Vorgabe aus Typst. Schriebe jedes `standMerken` alle Felder,
  // stuende nach dem ersten `r` auch `hidden` im Speicher, und ein Deck mit
  // eigenen `modules` zeigte sein Pult ab dann nie wieder so, wie sein Autor
  // es will -- obwohl niemand etwas angefasst hat.
  //
  // Die Aufteilung mit vier Nachkommastellen: 0,0001 des Topfes sind auf
  // einem 5000 px hohen Schirm ein halbes Pixel.
  var PULT_BASIS = null;
  var STUNDE_GESENDET = -1;   // was zuletzt an die Buehne ging
  function vier(x) { return Math.round(x * 1e4) / 1e4; }
  function pultFelder() {
    // Nur, was von der Vorgabe abweicht.
    var werk;
    for (var w in WERK) if (WERK[w] !== (w === "rad" ? "" : 1)) (werk = werk || {})[w] = WERK[w];
    return {
      preset: PULT_PRESET,
      hidden: PULT_MODULE.filter(function (m) { return !SICHTBAR[m]; }),
      split: { side: vier(TEIL.side), high: vier(TEIL.high) },
      notesAt: NOTIZ_ORT,
      lupeDelta: LUPE_DELTA || undefined,
      finger: FINGER == null ? undefined : FINGER,
      werk: werk
    };
  }
  // Die Stunde steht im Pult unter zwei Schluesseln: `ts-pult:` liest das
  // Pult selbst beim Neuladen, `ts-stunde:` liest eine Buehne beim Start.
  // Den zweiten muss das Pult mitfuehren, weil eine Buehne, die es mit `n`
  // selbst oeffnet, eine Kopie *seines* `sessionStorage` erbt. Stuende dort
  // noch der Wert, den das Pult beim eigenen Oeffnen von der alten Buehne
  // geerbt hat, holte die neue Buehne eine laengst zurueckgesetzte Stunde
  // zurueck -- und das Pult uebernaehme sie nach `r` (dann ist `UHR_START`
  // 0) im naechsten `hallo` brav wieder.
  function stundeAblegen() {
    try {
      sessionStorage.setItem("ts-pult:" + DECK, String(UHR_START));
      sessionStorage.setItem("ts-stunde:" + DECK, String(UHR_START || 0));
    } catch (x) {}
  }
  function standMerken() {
    if (ROLLE !== "speaker") return;
    stundeAblegen();
    if (UHR_START !== STUNDE_GESENDET && sende("stunde", { start: UHR_START })) {
      STUNDE_GESENDET = UHR_START;
    }
    zielMerken();
    if (!PULT_BASIS) return;
    var jetzt = pultFelder(), neu = {}, was = 0;
    var gleich = function (k) { return JSON.stringify(jetzt[k]) === JSON.stringify(PULT_BASIS[k]); };
    // Voreinstellung und Liste gehen zusammen: eine ohne die andere waere
    // ein Stand, den es nie gab.
    if (!gleich("preset") || !gleich("hidden")) {
      neu.preset = jetzt.preset; neu.hidden = jetzt.hidden; was = 1;
    }
    ["split", "notesAt", "lupeDelta", "finger", "werk"].forEach(function (k) {
      if (!gleich(k)) { neu[k] = jetzt[k]; was = 1; }
    });
    if (!was) return;
    pultSchreiben(neu);
    PULT_BASIS = jetzt;
  }
  // Die Antwort der Buehne auf `hallo`, gesehen vom Pult. Gehandelt wird
  // einmal je Buehnensitzung, nicht bei jedem Schlag: die Antwort kommt
  // jede Sekunde, und eine, die schon unterwegs war, als `r` gedrueckt
  // wurde, truege den alten Wert noch einmal heran -- die Stunde stuende
  // nach dem Zuruecksetzen gleich wieder da.
  //
  // Hat das Pult selbst keine Stunde (frisch geoeffnet), uebernimmt es die
  // der Buehne. Hat es eine, und die Buehne kennt eine andere (die Buehne
  // wurde ohne ihren Speicher neu geladen, oder das Pult war schneller als
  // sein erstes `stunde`), geht die eigene hinueber.
  var STUNDE_SITZUNG = null;
  function stundeAbgleich(d) {
    if (d.sitzung === STUNDE_SITZUNG) return;
    STUNDE_SITZUNG = d.sitzung;
    var dort = +d.stunde > 0 ? +d.stunde : 0;
    if (!UHR_START && dort && dort <= Date.now()) {
      UHR_START = dort;
      STUNDE_GESENDET = dort;
      stundeAblegen();
      sprecherUhr();
    } else if (dort !== UHR_START) {
      if (sende("stunde", { start: UHR_START })) STUNDE_GESENDET = UHR_START;
    } else {
      STUNDE_GESENDET = UHR_START;
    }
  }
  var ZIEL_GEMERKT = 0;
  function zielMerken() {
    if (ZIEL_MIN === ZIEL_GEMERKT) return;
    ZIEL_GEMERKT = ZIEL_MIN;
    speicherLeg(ZIEL_SCHLUESSEL, ZIEL_MIN > 0 ? String(ZIEL_MIN) : null);
  }

  // Die Auswahl roh setzen, ohne anzuwenden und ohne zu merken -- fuer den
  // Start und das Zuruecksetzen, wo beides erst am Schluss einmal geschieht.
  function auswahlRoh(liste) {
    PULT_MODULE.forEach(function (m) { SICHTBAR[m] = 0; });
    liste.forEach(function (m) { if (PULT_MODULE.indexOf(m) >= 0) SICHTBAR[m] = 1; });
    SICHTBAR.slide = 1;
  }
  function pultVorgaben(gemerkt) {
    auswahlRoh(PULT_VOR.full);
    if (Array.isArray(SPV.modules)) auswahlRoh(SPV.modules);
    else if (PULT_VOR.hasOwnProperty(SPV.preset)) auswahlRoh(PULT_VOR[SPV.preset]);
    var s = gemerkt ? pultLesen() : {}, t = s.split && typeof s.split === "object" ? s.split : {};
    NOTIZ_ORT = s.notesAt === "below" ? "below" : "side";
    FINGER = typeof s.finger === "boolean" ? s.finger : null;
    var w = s.werk || {};
    WERK = { stift: STAERKE.stift[w.stift] ? +w.stift : 1, marker: STAERKE.marker[w.marker] ? +w.marker : 1,
             rad: w.rad === "stelle" ? w.rad : "" };
    if (Array.isArray(s.hidden)) {
      auswahlRoh(PULT_MODULE.filter(function (m) { return s.hidden.indexOf(m) < 0; }));
    } else if (PULT_VOR.hasOwnProperty(s.preset)) {
      auswahlRoh(PULT_VOR[s.preset]);
    }
    PULT_PRESET = voreinstellungJetzt();
    TEIL = { side: t.side >= .45 && t.side <= .7 ? +t.side : 0, high: t.high >= .6 && t.high < 1 ? +t.high : 0 };
    LUPE_DELTA = Math.max(-10, Math.min(30, Math.round(+s.lupeDelta) || 0));
    PULT_BASIS = pultFelder();
  }

  function standErinnern() {
    if (ROLLE !== "speaker") return;
    try {
      // Nur das erste Feld: frueher standen hier fuenf, durch Kommas
      // getrennt, und ein Tab von vorhin liest sich so weiter richtig.
      var t = (sessionStorage.getItem("ts-pult:" + DECK) || "").split(",");
      if (+t[0] > 0) UHR_START = +t[0];
    } catch (x) {}
    var z = +speicherHol(ZIEL_SCHLUESSEL);
    if (z > 0) ZIEL_MIN = z;
    ZIEL_GEMERKT = ZIEL_MIN;
    pultVorgaben(true);
  }
  // Die Vollbilduhr, von hier aus gesehen. `SAAL_SEK` ist die Dauer, die
  // drueben laeuft (0 = aus), `SAAL_NR` die laufende Nummer des Laufs, und
  // `SAAL_REST` das, was das Buehnenfenster zuletzt zurueckgemeldet hat.
  // Diese Ansicht fuehrt die Uhr nicht, sie liest sie ab: zwei Uhren, die
  // dieselbe Pause zaehlen, gehen frueher oder spaeter auseinander.
  var SAAL_SEK = 0, SAAL_NR = 0, SAAL_REST = 0;
  // Zwei Arten Uhr, und der Unterschied ist nicht die Groesse, sondern was
  // sie ueber den Saal sagt.
  //
  //   "voll" -- das Vollbild. Der Saal macht Pause, die Folie ist zugedeckt,
  //             und der naechste Tastendruck beendet beides zugleich:
  //             weiterblaettern heisst weitermachen.
  //   "fest" -- eine Uhr *auf* der Folie. Die Klasse arbeitet, die Folie mit
  //             der Aufgabe bleibt stehen, und am Pult sieht man schon
  //             einmal nach, was danach kommt. Blaettern beendet sie
  //             deshalb ausdruecklich *nicht* -- das war der teuerste
  //             offene Punkt der Bedienungspruefung.
  //
  // `SAAL_X`/`SAAL_Y` sind Bruchteile der Buehne, gemessen an der linken
  // oberen Ecke der Uhr. Bruchteile und nicht Pixel: die Buehne ist in
  // beiden Fenstern verschieden gross, und die Uhr soll in beiden an
  // derselben Stelle der *Folie* stehen.
  var SAAL_ART = "voll", SAAL_X = 0.72, SAAL_Y = 0.78;
  // Wie gross die angeheftete Uhr ist, als Vielfaches ihrer Grundgroesse.
  // Ein Faktor und keine Pixel, aus demselben Grund wie bei Ort und
  // Bruchteilen: die Buehne ist in beiden Fenstern verschieden gross.
  var SAAL_S = 1;
  var NOTIZ_PX = 21;
  var SCHWARZ = 0, EIS = 0;
  var VORSCHAU = "";
  var STAND_FOLIE = -1;    // fuer welche Folie das Pult zuletzt nachzog
  // Zaehlt die Striche dieses Fensters. Mit `FENSTER` davor ist die Kennung
  // auch nach einem Neuladen neu.
  var STRICH_NR = 0, STRICH_ID = "", MALT = 0, FARBE = 0, LETZT = null;
  // `OFFEN` is the held-back first point, `GESETZT` remembers whether
  // anything of the running stroke has already gone out, `DRAUSSEN` whether
  // the pointer currently stands beside the slide.
  var OFFEN = null, GESETZT = 0, DRAUSSEN = 0;
  // `ZEIGT` is the same for pointer mode: the button is down and the
  // gesture belongs to the embed.
  var ZEIGT = 0;

  function bau(tag, klasse, wohin) {
    var e = document.createElement(tag);
    if (klasse) e.className = klasse;
    if (wohin) wohin.appendChild(e);
    return e;
  }
  // Die Zeichen der Werkzeuge als Pfade und nicht als Schriftzeichen.
  // `✎`, `⌫` und `☞` sind auf jedem System anders gross, anders
  // schwer und manchmal bunt -- der Zeiger kam als Emoji heraus, der Radierer
  // als Kasten mit Kreuz. Ein Pfad ist ueberall derselbe Pfad, nimmt mit
  // `currentColor` die Farbe seines Knopfes an und laesst sich auf den halben
  // Pixel genau neben ein 11-px-Wort stellen.
  var WZ_ZEICHEN = {
    // Raster 24, Linie 1.5. `f` ist der eine Pfad, der gefuellt wird.
    stift:  { d: ["M4.5 19.5l1.100-4.300L16 4.800a1.600 1.600 0 0 1 2.300 0l.900 .900a1.600 1.600 0 0 1 0 2.300L8.800 18.400z",
                  "M14.300 6.500l3.200 3.200"] },
    radier: { d: ["M9 19.500h11M4.600 14.200l8.900-8.900a1.600 1.600 0 0 1 2.300 0l3.700 3.700a1.600 1.600 0 0 1 0 2.300"
                  + "l-8.200 8.200H8.700l-4.100-4.100a.9 .9 0 0 1 0-1.200zM9.500 9.300l6 6"] },
    undo:   { d: ["M8 5L4 9l4 4M4 9h10.500a5 5 0 0 1 0 10H11"] },
    links:  { d: ["M14.500 5l-7 7 7 7"] },
    rechts: { d: ["M9.500 5l7 7-7 7"] },
    schirm: { d: ["M5 4.500h14a2 2 0 0 1 2 2v8.500a2 2 0 0 1 -2 2h-14a2 2 0 0 1 -2 -2v-8.500a2 2 0 0 1 2 -2z", "M9 20.500h6"] },
    tafel:  { d: ["M5 4h14a2 2 0 0 1 2 2v8.500a2 2 0 0 1 -2 2h-14a2 2 0 0 1 -2 -2v-8.500a2 2 0 0 1 2 -2z", "M8.500 16.500L6.500 21M15.500 16.500l2 4.500"] },
    karo:   { d: ["M4 8.500h16M4 15.500h16M8.500 4v16M15.500 4v16"] },
    linien: { d: ["M4 6h16M4 12h16M4 18h16"] },
    plus:   { d: ["M12 5v14M5 12h14"] },
    punkte: { dick: 1, d: ["M6 6h.01M12 6h.01M18 6h.01M6 12h.01M12 12h.01M18 12h.01M6 18h.01M12 18h.01M18 18h.01"] },
    koordinaten: { d: ["M12 20.500v-17M3.500 12h17M9.500 6L12 3.500L14.500 6M18 9.500L20.500 12L18 14.500"] },
    blanko: { d: ["M5 5h14v14h-14z"] },
    dunkel: { f: 0, d: ["M5 4.500h14a2 2 0 0 1 2 2v8.500a2 2 0 0 1 -2 2h-14a2 2 0 0 1 -2 -2v-8.500a2 2 0 0 1 2 -2z", "M9 20.500h6"] },
    mehr:   { dick: 1, d: ["M5.500 12h.01M12 12h.01M18.500 12h.01"] },
    haken:  { d: ["M5 12.500l4.500 4.500L19 7"] },
    eis:    { d: ["M12 2.500v19M3.800 7.200l16.400 9.600M20.200 7.200L3.800 16.800",
                  "M9.500 4.300L12 6.500l2.500-2.200M9.500 19.700l2.500-2.200 2.500 2.200"] },
    folien: { d: ["M3.500 4.500h7v6h-7zM13.500 4.500h7v6h-7zM3.500 13.500h7v6h-7zM13.500 13.500h7v6h-7z"] },
    leer:   { d: ["M4.500 6.500h15M9 6.500V4h6v2.500M6.500 6.500l.900 13.500h9.200l.900-13.500M10 10.500v5.500M14 10.500v5.500"] },
    finger: { d: ["M9 12.500V5.200a1.500 1.500 0 0 1 3 0v5.600l5 1c1.300 .300 2 1.200 1.800 2.500l-.800 6.200h-7.500l-4.700-6a1.400 1.400 0 0 1 2-1.900z"] },
    licht:  { f: 1, d: ["M12 4a8 8 0 1 0 0 16a8 8 0 1 0 0 -16z", "M12 4a8 8 0 0 1 0 16z"] },
    zeit:   { d: ["M12 3.500a8.500 8.500 0 1 0 0 17a8.500 8.500 0 1 0 0 -17z", "M12 7v5l3.500 2"] },
    tasten: { d: ["M4.500 6h15a2 2 0 0 1 2 2v8a2 2 0 0 1 -2 2h-15a2 2 0 0 1 -2 -2v-8a2 2 0 0 1 2 -2z",
                  "M6 10h.01M10 10h.01M14 10h.01M18 10h.01M8 14.300h8"] },
    regler: { d: ["M4 8h9M17 8h3M4 16h3M11 16h9", "M15 6a2 2 0 1 0 0 4a2 2 0 1 0 0 -4zM9 14a2 2 0 1 0 0 4a2 2 0 1 0 0 -4z"] },
    schloss: { d: ["M7 10.5h10a2 2 0 0 1 2 2v5.5a2 2 0 0 1 -2 2h-10a2 2 0 0 1 -2 -2v-5.500a2 2 0 0 1 2 -2z",
                          "M8 10.500V7.800a4 4 0 0 1 8 0v2.700"] },
    tablet:  { d: ["M7.500 3h9a2 2 0 0 1 2 2v14a2 2 0 0 1 -2 2h-9a2 2 0 0 1 -2 -2v-14a2 2 0 0 1 2 -2z", "M10.500 18h3"] },
    marker:  { d: ["M8.500 13.200L15.800 4.300l4.200 3.500-7.500 8.700z", "M8.500 13.200l-2 3.300 2.200 1.900 3.800-1.900M3.500 20.500h9"] },
    luecke:  { d: ["M4 7v10M4 17h16M20 7v10M9 12h6"] },
    tab:     { d: ["M4 5h16v14H4zM4 10h16M10 5v14"] },
    spiel:   { d: ["M8 5v14l11-7z"] },
    pause:   { d: ["M8.500 5v14M15.500 5v14"] },
    vor:     { d: ["M5 6v12l8-6zM13 6v12l8-6z"] },
    rueck:   { d: ["M19 6v12l-8-6zM11 6v12l-8-6z"] },
    am:      { d: ["M4 18L9 6l5 12M5.700 14h6.600M17 12h4"] },
    ap:      { d: ["M4 18L9 6l5 12M5.700 14h6.600M17 12h4M19 10v4"] },
    schrift: { d: ["M3 18L8 6l5 12M4.700 14h6.600M21 18v-6.500M21 14.700a3 3.300 0 1 1 0-.1"] },
    zu:      { d: ["M6 6l12 12M18 6L6 18"] },
    unten:   { d: ["M6 9.500l6 6 6-6"] },
    warn:    { d: ["M12 4.200L3 19.500h18zM12 10v4.500M12 17h.01"] },
    leute:   { d: ["M9 5.300a3.200 3.200 0 1 0 0 6.400a3.200 3.200 0 1 0 0 -6.400z",
                   "M3 19.500c0-3.600 2.600-5.700 6-5.700s6 2.100 6 5.700M15.500 5.600a3.200 3.200 0 0 1 0 5.800M17.300 14.300c2.300 .700 3.700 2.500 3.700 5.200"] },
    qr:      { d: ["M4 4h6v6H4zM14 4h6v6h-6zM4 14h6v6H4zM14 14h2.500v2.500M20 14v2.500M14 20h2.500M20 20h-.01"] },
    tippen:  { d: ["M5 4h14v16H5zM9 8.500h.01M12 8.500h.01M15 8.500h.01M9 12h.01M12 12h.01M15 12h.01M9 15.500h6"] },
    weg:     { d: ["M8 6h12v12H8l-5-6zM11 9.500l5 5M16 9.500l-5 5"] },
    pdf:     { d: ["M13.500 3H6v18h12V7.500zM13.500 3v4.500H18M12 11v6.500M9.300 15l2.700 2.700 2.700-2.700"] },
    auge:    { d: ["M2.500 12S6 5.500 12 5.500 21.500 12 21.500 12 18 18.500 12 18.500 2.500 12 2.500 12z",
                          "M12 9.200a2.800 2.800 0 1 0 0 5.600a2.800 2.800 0 1 0 0 -5.600z", "M4 20L20 4"] },
    gross:   { d: ["M14 4h6v6M10 20H4v-6M20 4l-6.500 6.500M4 20l6.500-6.500"] },
    klein:   { d: ["M20 10h-6V4M4 14h6v6M14 10l6-6M10 14l-6 6"] }
  };
  var SVGNS = "http://www.w3.org/2000/svg";
  function wzBild(wohin, name) {
    var s = document.createElementNS(SVGNS, "svg");
    s.setAttribute("viewBox", "0 0 24 24");
    s.setAttribute("class", "ts-sp-zeichen");
    // Das Zeichen sagt nichts, was der Name nicht schon sagt: aus dem
    // Baum genommen, damit ein Vorleser nicht zweimal dasselbe meldet.
    s.setAttribute("aria-hidden", "true");
    s.setAttribute("focusable", "false");
    var z = WZ_ZEICHEN[name];
    if (z) {
      if (z.dick) s.style.strokeWidth = "2.8";
      for (var i = 0; i < z.d.length; i++) {
        var pf = document.createElementNS(SVGNS, "path");
        pf.setAttribute("d", z.d[i]);
        if (z.f === i) pf.setAttribute("fill", "currentColor");
        s.appendChild(pf);
      }
    }
    if (wohin) wohin.appendChild(s);
    return s;
  }

  function zwei(z) { return (z < 10 ? "0" : "") + z; }
  function mmss(sek) {
    var v = sek < 0 ? "-" : "";
    sek = Math.abs(Math.round(sek));
    var h = Math.floor(sek / 3600), m = Math.floor(sek / 60) % 60;
    return v + (h ? h + ":" + zwei(m) : String(m)) + ":" + zwei(sek % 60);
  }

  // The clock runs from the first keypress, not from loading: whoever
  // opens the view early and is still talking to the hall does not want a
  // wrong number in front of them.
  function uhrAn() { if (!UHR_START) { UHR_START = Date.now(); standMerken(); } }

  // Der Zustand des Beamers, oben in der Mitte. Weicht er von dieser Folie ab,
  // wird daraus der groesste Knopf des Kopfes, und ein Tipp hebt den Zustand auf.
  // Von den dreien zaehlt der schwerste: ohne Vortragsfenster kommt nichts an,
  // schwarz verdeckt, eingefroren haengt nur nach.
  function saalLage() {
    // Ohne Notizkachel ist dies der einzige Weg zum Aufdecken und geht darum vor.
    if (SPIEGEL && ZU && !modulZeigt("notes")) return "spiegel";
    return GETRENNT ? "weg" : SCHWARZ ? "schwarz" : EIS ? "eis" : SPIEGEL ? "spiegel" : "";
  }
  function lageZeigen() {
    if (!ELN.saalKnopf || !PLAN) return;
    var lage = saalLage(), k = ELN.saalKnopf, S = slDa(), n = saName();
    // Ueber die App ist das Gegenueber eine Leitung und kein Fenster: Von hier
    // aus laesst sich dort nichts oeffnen, und der Knopf verspricht es nicht.
    var leitung = FORM_APP || (window.MessagePort && partner() instanceof MessagePort);
    var kurz = pw(lage === "weg" ? "bmGone" : lage === "schwarz" ? "bmBlack" : lage === "eis" ? "bmFrozen" : lage === "spiegel" ? "bmMirror"
      : S && S.karte && S.qr ? "bmQr" : TAFEL ? "bmBoard" : n && saImSaal(n) ? "bmResult" : "bmSlide", tafelListe().indexOf(TAFEL) + 1);
    if (lage) k.dataset.an = lage; else delete k.dataset.an;
    k.disabled = !lage || (lage === "weg" && !!leitung);
    // Nur bei neuem Wort: `aria-live` sagte es sonst bei jedem Malen an.
    var saalWort = PLAN.form === "handy" ? gross(kurz) : pw("projector", kurz);
    if (ELN.saalWort.textContent !== saalWort) ELN.saalWort.textContent = saalWort;
    k.title = lage === "weg" ? (window.__tsHub && window.__tsHub.haelt ? nw("cut") : leitung ? wort("beamerCut", "No connection to the projector")
                                : wort("beamerLost", "No talk window \u00b7 tap to open"))
      : lage === "schwarz" ? wort("beamerBlack", "Projector is black \u00b7 tap to show")
      : lage === "eis" ? wort("beamerFrozen", "Projector frozen \u00b7 tap to release")
      : lage === "spiegel" ? SPIEGEL_WORTE[0] + " \u00b7 " + SPIEGEL_WORTE[ZU ? 3 : 4] : pw("projector", kurz);
    k.setAttribute("aria-label", k.title);
    var bild = lage === "schwarz" ? "dunkel" : "schirm";
    if (k.dataset.bild !== bild) {
      k.dataset.bild = bild;
      k.replaceChild(wzBild(null, bild), k.firstChild);
    }
    // Der Schleier ueber der Folie im Pult: Man sieht, was die Klasse sieht, ohne
    // ein Schild ueber dem Bild. Der Laser liegt weiter obenauf.
    document.documentElement.dataset.tsSaal = SCHWARZ ? "schwarz" : GETRENNT ? "weg" : EIS ? "eis" : "";
  }
  function saalAuf() {
    if (saalLage() === "spiegel") zudecken(!ZU);
    else if (GETRENNT) oeffneSprecher();
    else if (SCHWARZ) { SCHWARZ = 0; sichtSenden(); }
    else if (EIS) { EIS = 0; sichtSenden(); }
  }

  // Die Klassenuhr steht als Zahl auf ihrem Knopf und im Blatt. Ist die Buehne
  // weg, weiss das Pult die Zeit nicht: ein Strich, kein `0:00`.
  function uhrZeigen() {
    if (!gebaut) return;
    festZeigen(!SAAL_SEK ? "aus" : GETRENNT ? "blind" : SAAL_REST < 0 ? "ueber" : "laeuft");
    leisteMalen();
  }

  // If no one on the other side answers anymore, that has to be visible.
  // Otherwise the speaker keeps paging into a canvas that has long since
  // stopped following them: the window may be closed, carry a different
  // deck, or the machine at the projector may have hung. Five seconds, so
  // that a single dropped heartbeat reports nothing.
  var GETRENNT = 0;
  function verbindungStand() {
    if (ROLLE !== "speaker") return;
    var weg = (!partner() || Date.now() - LETZTER_SCHLAG > 5000) ? 1 : 0;
    if (weg === GETRENNT) return;
    GETRENNT = weg;
    uhrZeigen();
  }
  // Die angeheftete Uhr im Sprecherfenster. Sie wird hier nicht empfangen --
  // `horch("sicht")` gilt nur drueben --, sondern aus dem eigenen Stand
  // gezeichnet: das Pult weiss, was es geschickt hat. Ohne sie saehe man am
  // Pult nicht, wo die Uhr auf der Folie steht, und haette nichts zum
  // Anfassen.
  function festZeigen(lage) {
    if (ROLLE !== "speaker" || !UHR_KNOTEN) return;
    var an = SAAL_SEK && SAAL_ART === "fest" && lage !== "aus";
    if (!an) {
      delete document.documentElement.dataset.tsClock;
      delete UHR_KNOTEN.dataset.art;
      return;
    }
    document.documentElement.dataset.tsClock = "1";
    uhrOrt("fest", SAAL_X, SAAL_Y, SAAL_S);
    var drueber = SAAL_REST < 0;
    if (UHR_ZAHL) UHR_ZAHL.textContent =
      uhrText(uhrZeig(SAAL_REST, SAAL_SEK), drueber, false);
    if (UHR_WORT) UHR_WORT.textContent = drueber ? wort("over", "over") : "";
    if (drueber) document.documentElement.dataset.tsClockOver = "1";
    else delete document.documentElement.dataset.tsClockOver;
  }

  // Die angeheftete Uhr laesst sich am Pult verschieben. Sie liegt ueber der
  // Buehne, die zugleich die Zeichenflaeche ist -- deshalb haelt sie das
  // Ereignis auf: ein Zug, der auf ihr beginnt, soll sie bewegen und keinen
  // Strich ziehen. Gesendet wird waehrend des Ziehens, nicht erst am Ende:
  // wer eine Uhr aus dem Weg schiebt, will drueben sehen, wohin.
  function festZiehen() {
    if (ROLLE !== "speaker" || !UHR_KNOTEN) return;
    var greift = null;
    // ── Rand oder Mitte ───────────────────────────────────────────────────
    //
    // Ein Zug am Rand zieht die Uhr groesser oder kleiner, einer in der Mitte
    // schiebt sie. Kein sichtbarer Anfasser, sondern eine Randzone: die Uhr
    // ist ein kleiner Kasten, und vier Ecken darauf waeren mehr Beiwerk als
    // Uhr. Der Zeiger sagt, woran man ist.
    var RAND = 12;
    function amRand(ev) {
      var r = UHR_KNOTEN.getBoundingClientRect();
      return ev.clientX - r.left < RAND || r.right - ev.clientX < RAND ||
             ev.clientY - r.top < RAND || r.bottom - ev.clientY < RAND;
    }
    UHR_KNOTEN.addEventListener("pointerdown", function (ev) {
      if (UHR_KNOTEN.dataset.art !== "fest") return;
      var r = UHR_KNOTEN.getBoundingClientRect();
      if (amRand(ev)) {
        // Gemessen wird der Abstand zur Mitte, nicht zu einer Kante. Damit
        // zieht jede Kante und jede Ecke gleich, und es braucht keine
        // Fallunterscheidung, welche gegriffen wurde.
        var mx = r.left + r.width / 2, my = r.top + r.height / 2;
        var d0 = Math.hypot(ev.clientX - mx, ev.clientY - my);
        greift = { art: "groesse", d0: Math.max(8, d0), s0: SAAL_S };
      } else {
        greift = { art: "ort", dx: ev.clientX - r.left, dy: ev.clientY - r.top };
      }
      try { UHR_KNOTEN.setPointerCapture(ev.pointerId); } catch (x) {}
      ev.preventDefault();
      ev.stopPropagation();
    });
    // Ohne Zug sagt der Zeiger, was ein Zug taete.
    UHR_KNOTEN.addEventListener("pointermove", function (ev) {
      if (greift || UHR_KNOTEN.dataset.art !== "fest") return;
      UHR_KNOTEN.style.cursor = amRand(ev) ? "nwse-resize" : "grab";
    });
    UHR_KNOTEN.addEventListener("pointerleave", function () {
      UHR_KNOTEN.style.cursor = "";
    });
    UHR_KNOTEN.addEventListener("pointermove", function (ev) {
      if (!greift) return;
      if (greift.art === "groesse") {
        var b0 = B.getBoundingClientRect();
        if (!b0.width || !b0.height) return;
        var r0 = UHR_KNOTEN.getBoundingClientRect();
        var mx = r0.left + r0.width / 2, my = r0.top + r0.height / 2;
        var d = Math.hypot(ev.clientX - mx, ev.clientY - my);
        // Grenzen, damit die Uhr weder zum Punkt schrumpft noch die Folie
        // verdeckt. Nach oben zusaetzlich das, was auf die Buehne passt.
        var passt = Math.min(b0.width / Math.max(40, r0.width),
                             b0.height / Math.max(24, r0.height)) * SAAL_S;
        SAAL_S = Math.max(0.4, Math.min(Math.min(4, passt),
                                        greift.s0 * d / greift.d0));
        uhrOrt("fest", SAAL_X, SAAL_Y, SAAL_S);
        // Eine gewachsene Uhr kann ueber den Rand geraten sein. Derselbe
        // Riegel wie beim Schieben, sonst steht sie drueben halb daneben.
        var r1 = UHR_KNOTEN.getBoundingClientRect();
        SAAL_X = Math.max(0, Math.min(1 - r1.width / b0.width, SAAL_X));
        SAAL_Y = Math.max(0, Math.min(1 - r1.height / b0.height, SAAL_Y));
        uhrOrt("fest", SAAL_X, SAAL_Y, SAAL_S);
        sichtSenden();
        ev.preventDefault();
        ev.stopPropagation();
        return;
      }
      var b = B.getBoundingClientRect();
      if (!b.width || !b.height) return;
      var r = UHR_KNOTEN.getBoundingClientRect();
      // In der Buehne gehalten, ganz: eine Uhr, die halb ueber den Rand
      // haengt, steht drueben halb neben der Folie.
      var x = (ev.clientX - greift.dx - b.left) / b.width;
      var y = (ev.clientY - greift.dy - b.top) / b.height;
      SAAL_X = Math.max(0, Math.min(1 - r.width / b.width, x));
      SAAL_Y = Math.max(0, Math.min(1 - r.height / b.height, y));
      uhrOrt("fest", SAAL_X, SAAL_Y, SAAL_S);
      sichtSenden();
      ev.preventDefault();
      ev.stopPropagation();
    });
    var los = function (ev) {
      if (!greift) return;
      greift = null;
      try { UHR_KNOTEN.releasePointerCapture(ev.pointerId); } catch (x) {}
      standMerken();
      ev.stopPropagation();
    };
    UHR_KNOTEN.addEventListener("pointerup", los);
    UHR_KNOTEN.addEventListener("pointercancel", los);
  }

  function sichtSenden() {
    if (ROLLE !== "speaker") return;
    SICHT_GESENDET = Date.now();
    sende("sicht", { schwarz: SCHWARZ, frost: EIS,
                     uhr: SAAL_SEK, uhrLauf: SAAL_NR,
                     uhrArt: SAAL_ART, uhrX: SAAL_X, uhrY: SAAL_Y,
                     uhrS: SAAL_S });
    uhrZeigen();
  }
  // What holds on the other side also holds here, continuously and not
  // only at the handshake. A reply sent off before our own keypress knows
  // nothing of it yet; shortly after a command of our own, our own value
  // therefore wins, and the next beat confirms it anyway.
  function sichtAbgleichen(d) {
    if (ROLLE !== "speaker" || d.schwarz == null) return;
    if (Date.now() - SICHT_GESENDET < 1500) return;
    var s = d.schwarz ? 1 : 0, f = d.frost ? 1 : 0;
    var u = +d.uhr || 0, n = +d.uhrLauf || 0, r = +d.uhrRest || 0;
    // Verglichen wird die angezeigte Sekunde und nicht der rohe Rest: sonst
    // baute die Lagezeile sich viermal je Sekunde neu auf.
    //
    // ZWEI Regeln, weil hier zwei Dinge haengen. Die Kachel rundet nach ihrer
    // eigenen (`mmss`) -- sie ist das Instrument des Pults und liest
    // sekundengenau, auch wenn die Wand gerastert steht. Die angeheftete Uhr
    // daneben liest nach `uhrZeig`, wie die Wand. Nur `Math.round` zu
    // vergleichen liess sie stehenbleiben: bei 329,5 Sekunden Rest sind
    // round(329,5) und round(330) beide 330, also galt nichts als neu -- und
    // das Pult zeigte 05:30, waehrend an der Wand schon 05:29 stand.
    var neu = (s !== SCHWARZ || f !== EIS || u !== SAAL_SEK || n !== SAAL_NR
               || Math.round(r) !== Math.round(SAAL_REST)
               || uhrZeig(r, u) !== uhrZeig(SAAL_REST, SAAL_SEK));
    SCHWARZ = s; EIS = f; SAAL_SEK = u; SAAL_NR = n; SAAL_REST = r;
    // Und ihre Art, aber nur solange eine Uhr laeuft: eine abgelaufene traegt
    // keine, und die Vorgabe des Pults ist "voll". Ohne diese Zeile schluege
    // eine im Buehnenfenster per Ziffer gestartete Uhr beim naechsten Schlag
    // auf Vollbild um -- und der naechste Pfeil am Pult loeschte sie.
    if (u && d.uhrArt) SAAL_ART = d.uhrArt === "fest" ? "fest" : "voll";
    if (u && ortUebernehmen(d)) neu = true;
    if (neu) uhrZeigen();
  }
  // Ort und Groesse der angehefteten Uhr, wie sie drueben haengt. Gibt
  // zurueck, ob sich etwas geaendert hat. Eine Buehne ohne diese Angaben
  // (Vollbild, aeltere Fassung) aendert nichts.
  function ortUebernehmen(d) {
    if (d.uhrArt !== "fest" || typeof d.uhrX !== "number"
        || typeof d.uhrY !== "number") return false;
    var s = +d.uhrS > 0 ? +d.uhrS : 1;
    if (d.uhrX === SAAL_X && d.uhrY === SAAL_Y && s === SAAL_S) return false;
    SAAL_X = d.uhrX; SAAL_Y = d.uhrY; SAAL_S = s;
    return true;
  }
  // What holds on the other side holds here. A freshly opened view would
  // otherwise claim "bright and thawed" while the hall is black, and the
  // first press of `b` would make it worse instead of better.
  function sichtUebernehmen(d) {
    if (ROLLE !== "speaker") return;
    SCHWARZ = d.schwarz ? 1 : 0;
    EIS = d.frost ? 1 : 0;
    // Und die Uhr, mit ihrer Nummer: ohne sie bekaeme eine frisch geladene
    // Ansicht beim ersten `sichtSenden` einen neuen Lauf, und die Pause im Saal
    // spraenge auf ihren Anfang zurueck.
    SAAL_SEK = +d.uhr || 0; SAAL_NR = +d.uhrLauf || 0; SAAL_REST = +d.uhrRest || 0;
    if (SAAL_SEK && d.uhrArt) SAAL_ART = d.uhrArt === "fest" ? "fest" : "voll";
    if (SAAL_SEK) ortUebernehmen(d);
    uhrZeigen();
    // Und einmal zurueck, mit derselben Laufnummer. Das stempelt drueben
    // nichts neu -- daran haengt allein die Nummer --, aber es ist die
    // Bestaetigung, auf die eine Uhr wartet, die das Buehnenfenster bis eben
    // selbst gefuehrt hat: erst damit gibt sie das Eigentum ab, und erst
    // danach kann dieses Pult sie auch wieder beenden. Ohne diese Zeile nahm
    // das Buehnenfenster jedes `uhr: 0` von hier fuer ein Pult, das seine Uhr
    // noch nicht kennt -- und die `0` blieb auf beiden Seiten wirkungslos.
    if (SAAL_SEK) sichtSenden();
  }

  function tinteSenden(ev) {
    tinteBuendel([ev]);   // at ourselves first, then across
    strom("tinte", ev);
    // Ein Befehl wartet nicht auf das naechste Bild: Ein Fenster, das gleich
    // danach neu laedt, haette sein `ende` sonst nie abgeschickt.
    if (ev.b) stromAus();
  }

  // ── Hell oder dunkel ──────────────────────────────────────────────────────
  //
  // Woran sich das Erscheinungsbild richtet, ist eine Entscheidung mit drei
  // Kandidaten, und zwei davon sind falsch.
  //
  // *Nicht am Thema des Decks.* Eine Palette sagt, wie die Wand aussieht.
  // Das Pult ist nicht die Wand: dasselbe Nachtdeck laeuft morgens um acht
  // im hellen Raum und abends im abgedunkelten, und davor sitzt beide Male
  // dieselbe Lehrkraft. Ein Deck, das seine Farben dem Pult aufzwingt, gibt
  // die falsche Antwort auf die richtige Frage. Dazu kommt: die Sprecherbox
  // ist Werkzeug und kein Vortrag. Wechselte sie mit dem Deck die Farbe,
  // muesste man sie in jeder Stunde neu lesen lernen.
  //
  // *Nicht allein an einer Taste.* Wer eine Stunde beginnt, soll nicht
  // zuerst die Beleuchtung einstellen.
  //
  // Also `prefers-color-scheme` als Vorgabe -- das einzige Signal, das dem
  // Raum, in dem der *Rechner* steht, schon folgt -- und `l` als
  // Widerspruch, wenn der Raum anders ist, als das Betriebssystem denkt.
  // (`l` wie Licht, light, lumiere: in allen drei Sprachen derselbe
  // Buchstabe, dieselbe Ueberlegung wie bei `d`. Und weit weg von den
  // teuren Nachbarschaften r-t-z und c-x.) Die Wahl steht im Pultspeicher
  // (`light` unter `typstage:pult:v1`) und gilt damit ueber Neuladen,
  // Decks und Tage hinweg.
  //
  // Geschrieben wird immer ein ausdrueckliches `hell` oder `dunkel`, nie
  // gar nichts. Damit steht jede Farbe genau zweimal im Stilblatt und keine
  // nur einmal, und es braucht dort weder Mediaabfrage noch `:not()`.
  // Kennt der Browser die Vorliebe nicht, gilt dunkel: so sah diese Ansicht
  // immer aus, und das Klassenzimmer beim Vortrag ist abgedunkelt.
  // Ohne Startwert, und das mit Absicht: `lichtHorchen` laeuft ganz oben,
  // gleich nach der Rolle, und hat den gespeicherten Wert dann schon hier
  // hineingelegt. Ein `= ""` an dieser Stelle setzte ihn beim Erreichen der
  // Zeile wieder zurueck -- danach hielte `folgen` die Wahl fuer "niemand
  // hat widersprochen" und kippte das Pult beim naechsten Wechsel der
  // Systemeinstellung zurueck ins Dunkle.
  var LICHT_HAND;
  function lichtStellen() {
    // Vorgabe ist dunkel, ohne die Systemeinstellung zu fragen. Ein Pult
    // steht im abgedunkelten Raum, und ein helles Fenster neben einer dunklen
    // Wand blendet. Wer es hell will, sagt es mit `⇧L`; die Wahl wird
    // gespeichert.
    var hell = LICHT_HAND === "hell";
    document.documentElement.dataset.tsLicht = hell ? "hell" : "dunkel";
  }
  function lichtUm() {
    LICHT_HAND = document.documentElement.dataset.tsLicht === "dunkel"
      ? "hell" : "dunkel";
    // Global gespeichert wie die anderen Pulteinstellungen: wer sein Pult
    // hell will, will es in jedem Deck hell und morgen auch noch.
    pultSchreiben({ light: LICHT_HAND });
    lichtStellen();
    hint(LICHT_HAND === "hell" ? wort("light", "light") : wort("dark", "dark"));
  }
  function lichtHorchen() {
    var gemerkt = pultLesen().light;
    LICHT_HAND = (gemerkt === "hell" || gemerkt === "dunkel") ? gemerkt : "";
    lichtStellen();
    if (!window.matchMedia) return;
    var m = window.matchMedia("(prefers-color-scheme: light)");
    // Der Rechner wechselt bei Sonnenuntergang von selbst. Solange niemand
    // widersprochen hat, folgt die Ansicht mit.
    var folgen = function () { if (!LICHT_HAND) lichtStellen(); };
    if (m.addEventListener) m.addEventListener("change", folgen);
    else if (m.addListener) m.addListener(folgen);
  }

  // ── Der Plan: wo was steht ────────────────────────────────────────────────
  //
  // Eine reine Funktion der Fenstergroesse. Gemessen wird nichts: Kein Inhalt,
  // Zustand, Wort und keine Schrift verschiebt einen Knopf. Alles als [links,
  // oben, breit, hoch] im Fenster. `o` traegt, was die Lehrkraft ausdruecklich
  // gewaehlt hat (Teiler, Notiz unten, Zeichenwerkzeuge) und das Seitenmass `v`.
  function plan(w, h, o) {
    var v = o.v, form = h < 520 ? "flach" : w < 768 ? "handy" : w >= 1160 ? "lang" : w > h ? "quer" : "hoch";
    var P = { form: form, haar: [] }, L, y, b, bw, bh, sw, zug = o.high || 1;
    P.zwei = form === "hoch" || form === "flach";
    if (form === "handy") {
      L = o.tools ? 172 : 120; y = h - L; b = w - 24;
      bh = Math.round(Math.min(Math.round(b / v), y - 270) * zug);
      bw = Math.min(b, Math.round(bh * v));
      P.kopf = [12, 2, b, 46];
      P.bild = [12 + Math.round((b - bw) / 2), 50, bw, bh];
      P.zeile = [12, 50 + bh, b, 48];
      P.notiz = [12, 102 + bh, b, y - 110 - bh];
      P.leiste = [0, y, w, L];
      P.blatt = [6, 50, w - 12, y + (o.tools ? 3 : -49)];
      P.pal = [Math.round((w - 352) / 2), y + 4, 44, 48];
      sw = Math.floor((w - 12) / 4);
      P.slot = [6, h - 118, sw, 52];
      var ww = Math.min(96, Math.round(w * .197)), zw = Math.min(62, Math.round(w * .135)), tw = Math.floor((w - 12 - ww - zw) / 4);
      P.haupt = [[6, zw], [6 + zw, tw], [6 + zw + tw, tw], [6 + zw + 2 * tw, tw], [6 + zw + 3 * tw, tw], [w - 6 - ww, ww]]
        .map(function (a) { return [a[0], h - 64, a[1], 60]; });
      return P;
    }
    function reihe(a, e, y, h, zw, tw, ww) {
      var m = Math.round(a + zw + (e - ww - a - zw - 4 * tw) / 2);
      return [[a, zw], [m, tw], [m + tw, tw], [m + 2 * tw, tw], [m + 3 * tw, tw], [e - ww, ww]]
        .map(function (k) { return [k[0], y, k[1], h]; });
    }
    if (form === "flach") {
      y = h - 108;
      bw = Math.min(Math.round((y - 47) * v), w - 354); bh = Math.round(bw / v);
      P.kopf = [8, 0, w - 16, 44];
      P.bild = [8, 44, bw, bh];
      P.zeile = [16 + bw, 44, w - 24 - bw, 48];
      P.notiz = [16 + bw, 94, w - 24 - bw, y - 97];
      P.leiste = [0, y, w, 108];
      P.blatt = h < 390 ? [8, 0, w - 16, y - 2] : [8, 44, w - 16, y - 46];
      P.pal = [8, y + 4, 44, 48];
      sw = Math.floor((w - 384) / 4);
      P.slot = [w - 8 - 4 * sw, y + 4, sw, 48];
      P.haupt = reihe(8, w - 8, y + 56, 50, 84, 92, 150);
      return P;
    }
    var R = 12, u, max;
    L = form === "lang" ? 72 : 128; y = h - R - L; b = w - 2 * R;
    P.kopf = [R, 4, b, 48];
    P.leiste = [R, y, b, L];
    max = Math.round((y - 116) * v);
    bh = y - 358;
    P.kannUnten = form !== "hoch" && Math.round(bh * v) >= 430;
    if (o.unten && P.kannUnten) {
      // Unter der Folie bleiben 240 fuer Notiz und Blatt, in voller Breite.
      bw = Math.min(Math.round(bh * v), Math.round(b * .6)); bh = Math.round(bw / v);
      u = 110 + bh;
      P.bild = [R, 56, bw, bh];
      P.zeile = [R, 58 + bh, bw, 48];
      P.notiz = P.blatt = [R, u, b, y - 8 - u];
      P.vorn = [R + bw + 14, 56, b - bw - 14, bh];
      P.unten = P.zwei = true;
    } else if (form !== "hoch") {
      bw = Math.min(Math.round(b * (o.side || .6)), max, o.side ? b - 370 : max); bh = Math.round(bw / v);
      P.bild = [R, 56, bw, bh];
      P.zeile = [R, 58 + bh, bw, 48];
      P.notiz = P.blatt = [R + bw + 10, 56, b - bw - 10, y - 64];
      P.vorn = [R, 110 + bh, bw, y - 118 - bh];
      if (P.vorn[3] < 130) P.vorn = null;
    } else {
      bw = Math.min(b, Math.round((y - 418) * v)); bh = Math.round(bw / v * zug); bw = Math.round(bh * v);
      u = 110 + bh;
      var nw = Math.round(b * .65);
      P.bild = [R, 56, bw, bh];
      P.zeile = [R, 58 + bh, b, 48];
      P.notiz = [R, u, nw, y - 8 - u];
      P.vorn = [R + nw + 10, u, b - nw - 10, y - 8 - u];
      P.blatt = [R, u, b, y - 8 - u];
    }
    if (form === "lang") {
      var g = w >= 1360, a = R + 6, z = g ? 92 : 70, t = g ? 78 : 62, e = g ? 170 : 124;
      sw = g ? 88 : 72;
      P.haupt = [[a, z], [a + z + 4, t], [a + z + 4 + t, t], [a + z + 4 + 2 * t, t], [a + z + 4 + 3 * t, t], [w - R - 6 - e, e]]
        .map(function (k) { return [k[0], y + 6, k[1], 60]; });
      var px = a + z + 4 + 4 * t + (g ? 33 : 15);
      P.pal = [px, y + 12, 44, 48];
      P.slot = [w - R - 6 - e - (g ? 16 : 8) - 4 * sw, y + 6, sw, 60];
      P.haar = [[px - (g ? 16 : 8), y + 16, 1, 40], [P.slot[0] - (g ? 16 : 6), y + 16, 1, 40]];
      return P;
    }
    P.pal = [R + 6, y + 6, 44, 48];
    sw = Math.min(88, Math.floor((b - 380) / 4));
    P.slot = [w - R - 6 - 4 * sw, y + 6, sw, 48];
    P.haar = [[P.slot[0] - 9, y + 12, 1, 36]];
    P.haupt = reihe(R + 6, w - R - 6, y + 60, 62, 110, 86, 180);
    return P;
  }
  // Das Mass des Fensters. Nimmt ihm die Bildschirmtastatur Hoehe, waehrend
  // jemand schreibt, gilt weiter das alte: Die Leiste bleibt, wo sie ist.
  var PLAN = null, MASS = [0, 0];
  function fensterMass() {
    var a = document.activeElement;
    if (!(innerWidth === MASS[0] && innerHeight < MASS[1] && a && tippt({ target: a }))) MASS = [innerWidth, innerHeight];
    return MASS;
  }
  // Wer das Feld verlaesst, ohne dass die Hoehe zurueckkommt, hatte keine Tastatur,
  // sondern ein kleineres Fenster. Eine Tastatur ist bis dahin zu.
  addEventListener("focusout", function () {
    if (ROLLE === "speaker") setTimeout(function () { if (innerHeight !== MASS[1]) fit(); }, 400);
  });
  function legen(el, r, o) {
    if (!el) return;
    var s = el.style;
    o = o || [0, 0];
    s.left = r[0] - o[0] + "px"; s.top = r[1] - o[1] + "px";
    s.width = Math.max(0, r[2]) + "px"; s.height = Math.max(0, r[3]) + "px";
  }
  function da(el, an) { if (el && el.hidden === !!an) el.hidden = !an; }

  // Legt alles an seinen Platz. Reihen, Kopf und Bildzeile haengen nur am Plan;
  // was ein Zustand aendert, setzt `leisteMalen`.
  function seiteLegen() {
    if (ROLLE !== "speaker" || !LEIB || !PLATZ || !innerWidth || !innerHeight) return;
    var v = CFG.width / CFG.height, m = fensterMass(), k = ELN.k, i;
    var P = PLAN = plan(m[0], m[1], { v: v, side: TEIL.side, high: TEIL.high,
      unten: NOTIZ_ORT === "below" && modulZeigt("notes"), tools: modulZeigt("tools") });
    SPRECHERBOX.dataset.form = P.form;
    var eng = P.form === "handy" || P.form === "flach", kb = eng ? 112 : 150, zb = eng ? 64 : 90, b = P.kopf[2];
    legen(ELN.kopf, P.kopf);
    legen(ELN.schild, [0, 0, kb, P.kopf[3]]);
    legen(ELN.saalKnopf, [kb + 6, 0, b - kb - zb - 12, P.kopf[3]]);
    legen(ELN.kopfzeit, [b - zb, 0, zb, P.kopf[3]]);
    legen(ELN.buehne, P.bild);

    legen(ELN.zeile, P.zeile);
    b = P.zeile[2];
    var lb = ortBreit(eng) - 4, tb = eng ? Math.min(140, b - 224) : 190, pb = eng ? 67 : 74, fb = Math.min(90, Math.floor((b - 164) / 2));
    function inZeile(id, x, br) { legen(k[id], [x, 1, br, 46]); }
    inZeile("folien", 0, lb);
    ["mzurueck", "mspiel", "mvor", "medien"].forEach(function (id, j) { inZeile(id, (eng ? 150 : b - 182) + 46 * j, 44); });
    inZeile("tvor", 0, 44); inZeile("tname", 44, tb); inZeile("tnach", 44 + tb, 44);
    inZeile("papier", b - 2 * pb, pb); inZeile("neu", b - pb, pb);
    inZeile("fkleiner", 0, 48); inZeile("fgroesser", 54, 48); inZeile("fschrift", 108, 48);
    inZeile("fleeren", b - 2 * fb - 4, fb); inZeile("ffertig", b - fb, fb);

    var r = P.leiste;
    legen(ELN.wzTraeger, r);
    for (i = 0; i < 2; i++) { da(ELN.haar[i], P.haar[i]); if (P.haar[i]) legen(ELN.haar[i], P.haar[i], r); }
    ["f0", "f1", "f2", "f3", "marker", "radier", "undo", "zeichnen"].forEach(function (id, j) {
      legen(k[id], [P.pal[0] + 44 * j, P.pal[1], 44, 48], r);
    });
    ["luecke", "werte", "ergebnis", "uhr"].forEach(function (id, j) {
      legen(k[id], [P.slot[0] + j * P.slot[2], P.slot[1], P.slot[2], P.slot[3]], r);
    });
    ["zurueck", "stift", "tafel", "schwarz", "mehr", "weiter"].forEach(function (id, j) { legen(k[id], P.haupt[j], r); });

    modulStellen();
    vorschauLegen(P, v);
    notizLegen(P);
    blattLegen();
    ortZeigen(folieHier());
    uhrZeigen();
  }
  // Platz fuer „Folie 28/32“ und „Schritt 11/12“, in der breitesten Schrift.
  function ortBreit(eng) { return eng ? 152 : 256; }
  // Ein ausgeblendetes Modul laesst seinen Platz leer, nichts rueckt nach.
  function modulStellen() {
    var k = ELN.k;
    [["tools", ["stift", "tafel", "f0", "f1", "f2", "f3", "marker", "radier", "undo", "zeichnen"]],
     ["values", ["werte", "ergebnis"]], ["clock", ["uhr"]], ["progress", ["folien"]], ["solution", ["loesung"]]].forEach(function (m) {
      var an = modulZeigt(m[0]);
      m[1].forEach(function (id) { da(k[id], an); });
    });
  }

  // Was als Naechstes kommt: gross unter oder neben der Folie, sonst klein am Ende
  // der Bildzeile. Daneben, seit wann die Stunde laeuft und wie lange sie noch geht.
  function vorschauLegen(P, v) {
    var f = P.vorn, z = P.zeile, eng = P.form === "handy" || P.form === "flach", b, h, x;
    ELN.vorBild.toggleAttribute("data-klein", !f);
    da(ELN.vorMarke, f && modulZeigt("next"));
    if (f) {
      h = Math.max(20, Math.min(f[3] - 24, Math.floor(Math.min(f[2], 440) / v) - 1, P.form === "hoch" ? f[3] - 80 : 1e4));
      var neben = f[2] - h * v > 150, y = f[1] + 22;
      if (!neben) h = Math.min(h, f[3] - 78);
      b = Math.round(h * v);
      x = f[0] + b + 14;
      legen(ELN.vorMarke, [f[0], f[1], b, 20]);
      legen(ELN.vorBild, [f[0], y, b, h]);
      if (!modulZeigt("next")) neben = false;
      legen(ELN.info, neben ? [x, f[1], f[2] - b - 14, 48] : [f[0], modulZeigt("next") ? y + h + 6 : f[1], f[2], 48]);
      P.stoff = neben ? [x, f[1] + 52, f[2] - b - 14, f[3] - 54] : [f[0], y + h + 62, f[2], f[3] - h - 84];
      if (P.stoff[2] < 150 || P.stoff[3] < 110) P.stoff = null;
    } else {
      // Hoechstens 85 mal 45, im Mass der Folie: Sonst bliebe daneben Papier stehen.
      h = Math.min(45, Math.floor(85 / v)); b = Math.round(h * v); x = ortBreit(eng);
      legen(ELN.vorBild, [z[0] + z[2] - b, z[1] + 2, b, h]);
      legen(ELN.info, [z[0] + x, z[1] + 6, z[2] - x - b - 6, 36]);
    }
  }

  // Die Notiz, darin Loesung oder Klassenkarte, daneben das Material.
  function notizLegen(P) {
    var k = ELN.k, N = P.notiz, i = folieHier(), hat = modulZeigt("notes"), gross = GROSS && !!P.vorn && hat;
    if (gross) {
      N = P.form === "hoch" ? [N[0], N[1], P.leiste[2], N[3]]
        : [Math.round(P.bild[0] + P.bild[2] * .45), P.bild[1], 0, P.leiste[1] - 8 - P.bild[1]];
      if (!N[2]) N[2] = P.leiste[0] + P.leiste[2] - N[0];
    }
    // Die Buehne liegt ueber allem hier; unter der grossen Notiz endet sie.
    B.style.clipPath = gross && P.form !== "hoch" ? "inset(0 " + (P.bild[0] + P.bild[2] - N[0]) + "px 0 0)" : "";
    var kasten = ELN.notizKasten, x = P.form === "hoch" ? 96 : N[2] - (P.vorn ? 256 : 212);
    kasten.toggleAttribute("data-gross", gross);
    kasten.toggleAttribute("data-ohne", !hat);
    kasten.toggleAttribute("data-zu", ZU);
    da(kasten, hat || modulZeigt("solution"));
    legen(kasten, N);
    da(k.auge, !kasten.hidden);
    da(k.gross, P.vorn && hat);
    [["loesung", 76], ["kleiner", 44], ["groesser", 44], ["auge", 44], ["gross", 44]].forEach(function (a) {
      legen(k[a[0]], [x, 2, a[1], 46]); x += a[1];
    });
    var T = [N[0], N[1] + 50, N[2], N[3] - 50], offen = LSG_AUF && !ZU && loesungDa(i), karte = karteDa(), hoch = T[3];
    da(ELN.loesung, offen);
    if (offen) { legen(ELN.loesung, T); loesungMalen(i, T[3]); } else loesungWeg();
    da(ELN.karte, karte);
    if (karte) {
      legen(ELN.karte, [T[0], T[1], T[2], 0]);
      ELN.karte.style.height = "auto"; ELN.karte.style.maxHeight = T[3] + "px";
      ELN.karte.toggleAttribute("data-eng", T[3] < 200);
      karteMalen();
      var kh = ELN.karte.offsetHeight;
      ELN.karte.style.top = T[1] + T[3] - kh + "px";
      hoch = T[3] - kh - 8;
    }
    ELN.notiz.style.height = Math.max(0, hoch) + "px";
    ELN.notiz.style.visibility = hoch < 50 || offen ? "hidden" : "";
    var stoff = notizModell(i).material;
    if (hat) notizMalen(!!stoff.length && !P.stoff);
    var weit = MAT_GROSS && !ZU && stoff.length && hat, frei = P.stoff && stoff.length && !ZU && hat;
    da(ELN.material, weit || frei);
    if (weit) { legen(ELN.material, N); materialMalen(stoff, i, N[2] - 40, N[3] - 72, 30, true); }
    else if (frei) { legen(ELN.material, P.stoff); materialMalen(stoff, i, P.stoff[2] - 24, P.stoff[3] - 32, 22, false); }
    else { ELN.material.textContent = ""; MAT_BILD = ""; }
    teilerStellen(P, gross);
  }

  // ── Der Teiler zwischen Folie und Notiz ───────────────────────────────────
  //
  // Quer an der Naht. Wo die Notiz unter der Folie steht, ist ihr Titel der
  // Griff: Die Naht selbst ist fuer einen Finger zu schmal.
  function teilerBauen() {
    var g = bau("div", "ts-sp-teiler", LEIB), zug = null, takt = 0;
    g.setAttribute("role", "separator");
    g.setAttribute("aria-label", wort("split", "slide / note split"));
    g.title = wort("splitTip", "drag for more note \u00b7 double-click resets");
    g.tabIndex = 0;
    function quer() { return PLAN.form === "quer" || PLAN.form === "lang"; }
    function jetzt() { return quer() ? takt && TEIL.side || PLAN.bild[2] / (MASS[0] - 24) : TEIL.high || 1; }
    function setzen(a) {
      if (quer()) TEIL.side = Math.max(.45, Math.min(.7, a)); else TEIL.high = Math.max(.6, Math.min(1, a));
      if (!takt) takt = requestAnimationFrame(function () { takt = 0; fit(); });
    }
    function zurueck() { TEIL[quer() ? "side" : "high"] = 0; fit(); standMerken(); }
    g.addEventListener("pointerdown", function (e) {
      if (e.button || zug || OVERVIEW.dataset.on) return;
      var a = jetzt();
      zug = { id: e.pointerId, a: a, von: quer() ? e.clientX : e.clientY, mass: quer() ? MASS[0] - 24 : PLAN.bild[3] / a };
      try { g.setPointerCapture(e.pointerId); } catch (x) {}
      g.dataset.zieht = "1";
      e.preventDefault();
    });
    g.addEventListener("pointermove", function (e) {
      if (zug && e.pointerId === zug.id) setzen(zug.a + ((quer() ? e.clientX : e.clientY) - zug.von) / zug.mass);
    });
    ["pointerup", "pointercancel"].forEach(function (n) {
      g.addEventListener(n, function (e) {
        if (!zug || e.pointerId !== zug.id) return;
        if (n === "pointercancel") setzen(zug.a);
        zug = null; delete g.dataset.zieht;
        fit(); standMerken();
      });
    });
    g.addEventListener("dblclick", zurueck);
    g.addEventListener("keydown", function (e) {
      if (kuerzel(e)) return;
      var a = jetzt(), s = e.shiftKey ? .08 : .02;
      if (e.key === "Enter") zurueck();
      else {
        if (e.key === "ArrowLeft" || e.key === "ArrowUp") a -= s;
        else if (e.key === "ArrowRight" || e.key === "ArrowDown") a += s;
        else if (e.key === "Home") a = 0;
        else if (e.key === "End") a = 1;
        else return;
        setzen(a); standMerken();
      }
      e.preventDefault(); e.stopPropagation();
    });
    return g;
  }
  function teilerStellen(P, gross) {
    var g = ELN.teiler, N = P.notiz, quer = P.form !== "hoch" && P.form !== "handy";
    da(g, P.form !== "flach" && !P.unten && !gross && modulZeigt("notes"));
    if (g.hidden) return;
    legen(g, quer ? [N[0] - 13, N[1], 16, N[3]] : [N[0], N[1] - 4, 96, 50]);
    g.setAttribute("aria-orientation", quer ? "vertical" : "horizontal");
    g.setAttribute("aria-valuemin", quer ? 45 : 60);
    g.setAttribute("aria-valuemax", quer ? 70 : 100);
    g.setAttribute("aria-valuenow", Math.round((quer ? P.bild[2] / (MASS[0] - 24) : TEIL.high || 1) * 100));
  }

  // Gibt es das Modul in diesem Deck ueberhaupt? Die harte Ebene: was hier
  // nein sagt, kann keine Auswahl einschalten.
  function modulDa(id) {
    if (PULT_MODULE.indexOf(id) < 0) return false;
    if (id === "clock") return SPV.clock !== false;
    if (id === "target") return SPV.target !== false;
    if (id === "tools") return SPV.tools !== false;
    // Ein Deck ohne Notizen hat keine Notiz -- entschieden einmal je Deck in
    // `sprecherAufbau`, nicht je Folie.
    if (id === "notes") return !LEIB || LEIB.dataset.notiz !== "keine";
    if (id === "solution") return PULT_ROH.some(function (p) { return p.loesung.length > 0; });
    if (id === "values") return DA.length > 0;
    return true;
  }
  // Steht das Modul gerade da? Auswahl geschnitten mit Verfuegbarkeit.
  function modulZeigt(id) { return modulDa(id) && !!SICHTBAR[id]; }
  // Welche Voreinstellung die Auswahl gerade ist, oder `custom`. Verglichen
  // wird der Wunsch ueber *alle* Module und nicht nur die verfuegbaren: so
  // heisst dieselbe Auswahl in jedem Deck gleich, und in einem Deck ohne
  // Uhr springt "Unterricht" nicht still auf "Schlank" um.
  function voreinstellungJetzt() {
    for (var p in PULT_VOR) {
      var gleich = true;
      for (var i = 0; i < PULT_MODULE.length && gleich; i++) {
        var m = PULT_MODULE[i];
        if (m === "slide") continue;
        if (!!SICHTBAR[m] !== (PULT_VOR[p].indexOf(m) >= 0)) gleich = false;
      }
      if (gleich) return p;
    }
    return "custom";
  }
  // Ein Modul an oder aus. Gibt `false` zurueck, wenn es die Kennung nicht
  // gibt oder sie nicht abwaehlbar ist (`slide`). Ein hart abgeschaltetes
  // Modul nimmt den Wunsch trotzdem an -- er gilt fuer das naechste Deck --,
  // zeigt aber nichts.
  function modulSetzen(id, an) {
    if (PULT_MODULE.indexOf(id) < 0 || id === "slide") return false;
    SICHTBAR[id] = an ? 1 : 0;
    PULT_PRESET = voreinstellungJetzt();
    pultAnwenden();
    standMerken();
    return true;
  }
  function voreinstellungSetzen(id) {
    if (!PULT_VOR.hasOwnProperty(id)) return false;
    auswahlRoh(PULT_VOR[id]);
    PULT_PRESET = id;
    pultAnwenden();
    standMerken();
    return true;
  }
  function pultZuruecksetzen() {
    if (ROLLE !== "speaker") return;
    speicherLeg(PULT_SCHLUESSEL, null);
    // Die Lichtwahl steht im selben Eintrag und geht mit.
    LICHT_HAND = "";
    lichtStellen();
    pultVorgaben(false);
    pultAnwenden();
  }
  // Steht ueberhaupt etwas im Speicher? Fuer `typstage.pult.stand()` --
  // ein Pult, das nach `#speaker&reset` noch etwas Gespeichertes meldet,
  // hat nicht zurueckgesetzt. Gemeint ist der dauerhafte Speicher: ist
  // `localStorage` nicht schreibbar, liest `pultLesen` aus dem Ersatz im
  // Arbeitsspeicher, und der stirbt mit dem Fenster. Das als "gespeichert"
  // zu melden, waehrend das Blatt "nicht gespeichert" zeigt, waere fuer
  // die App und fuer Pruefungen eine Luege.
  function pultGespeichert() {
    if (!SPEICHER_FEST) return false;
    var s = pultLesen();
    for (var k in s) if (k !== "v") return true;
    return false;
  }
  function pultAnwenden() {
    if (ROLLE === "speaker" && LEIB) fit();
  }

  // ── Kopf, Leiste und Menue ────────────────────────────────────────────────
  //
  // Der Kopf sagt, wo man ist und was der Beamer zeigt; die Leiste traegt, was
  // man im Stehen braucht; alles Seltene liegt hinter "Mehr". Was ein Knopf hier
  // tut, tut er ueber seine Taste (`tasteSenden`): so gibt es fuer jede Wirkung
  // genau einen Weg.
  function gross(t) { return t && !/^iP/.test(t) ? t.charAt(0).toUpperCase() + t.slice(1) : t || ""; }
  // Ein Knopf darf die Taste schicken, die er ersetzt: dieselbe Handlung, ein Weg.
  function tasteSenden(k, um) {
    document.dispatchEvent(new KeyboardEvent("keydown",
      { key: k, shiftKey: !!um, bubbles: true, cancelable: true }));
  }
  function knopfBauen(wohin, zeichen, text, tun, klasse) {
    var k = bau("button", klasse || "ts-sp-kn", wohin);
    k.type = "button";
    if (zeichen) wzBild(k, zeichen);
    bau("span", "", k).textContent = text;
    k.addEventListener("click", tun);
    return k;
  }
  // Ein Knopf mit dem Fokus loest auf Leertaste selbst aus. Liefe sie weiter
  // ans Fenster, blaetterte sie zugleich.
  function knopfTasten(e) {
    if ((e.key === " " || e.key === "Enter") && (e.target.tagName === "BUTTON" || e.target.type === "color")) e.stopPropagation();
  }

  // ── Feste Knoepfe ─────────────────────────────────────────────────────────
  //
  // Einmal gebaut, von `seiteLegen` an ihren Platz gelegt. Danach aendern sich
  // nur Attribute, Zeichen und Zahl (`knopfStand`): Unter einem liegenden
  // Finger verschwindet kein Knopf. `oft` heisst, zweimal schnell getippt ist
  // zweimal gemeint.
  function platzKnopf(wohin, id, zeichen, text, name, tun, oft) {
    var k = ELN.k[id] = bau("button", "ts-sp-fk", wohin), o = bau("span", "ts-sp-o", k);
    k.type = "button";
    k.dataset.k = id;
    if (oft) k.dataset.oft = "1";
    if (zeichen) { wzBild(o, zeichen); k.dataset.zeichen = zeichen; }
    bau("b", "", o);
    if (text) bau("span", "ts-sp-w", k).textContent = text;
    k.title = name || text;
    if (name) k.setAttribute("aria-label", name.replace(/  \(.*/, ""));
    k.addEventListener("click", tun);
    return k;
  }
  function knopfName(id, name) {
    var k = ELN.k[id];
    if (!k || k.title === name) return;
    k.title = name;
    k.setAttribute("aria-label", name.replace(/  \([^(]*$/, ""));
  }
  // `an`, `saal` (die Klasse sieht es), `rahmen` (naechster Schritt), `aus`.
  function knopfStand(id, s) {
    var k = ELN.k[id];
    if (!k) return;
    if (k.disabled !== !!s.aus) k.disabled = !!s.aus;
    if (s.an != null) k.setAttribute("aria-pressed", String(!!s.an));
    k.toggleAttribute("data-saal", !!s.saal);
    k.toggleAttribute("data-rahmen", !!s.rahmen);
    var o = k.firstChild, zahl = o.lastChild;
    if (s.zahl != null && zahl.textContent !== s.zahl) zahl.textContent = s.zahl;
    if (s.zeichen && k.dataset.zeichen !== s.zeichen) {
      o.replaceChild(wzBild(null, s.zeichen), o.firstChild);
      k.dataset.zeichen = s.zeichen;
    }
  }

  // ── Der Kopf: Klasse, was die Klasse sieht, Uhrzeit ───────────────────────
  function kopfBauen() {
    var k = ELN.kopf = bau("div", "ts-sp-kopf", SPRECHERBOX);
    schildBauen();
    ELN.saalKnopf = knopfBauen(k, "schirm", "", saalAuf, "ts-sp-saal");
    ELN.saalWort = ELN.saalKnopf.lastChild;
    ELN.saalKnopf.setAttribute("aria-live", "polite");
    ELN.kopfzeit = bau("div", "ts-sp-kopfzeit", k);
  }

  // ── Die Bildzeile: Sie bedient das Bild darueber ──────────────────────────
  function zeileBauen() {
    var z = ELN.zeile = bau("div", "ts-sp-zeile", LEIB);
    function k(id, zeichen, text, name, tun, oft) { return platzKnopf(z, id, zeichen, text, name, tun, oft); }
    var f = k("folien", "folien", "", pw("allSlides") + "  (o)", function () { tasteSenden("o"); });
    f.removeAttribute("aria-label");
    ELN.ort = bau("span", "ts-sp-ort", f);
    k("mzurueck", "rueck", "", "\u221210 s  (j)", function () { medienEins(-10); }, 1);
    k("mspiel", "spiel", "", pw("play") + " / " + pw("pause") + "  (k)", function () { medienEins(0); }, 1);
    k("mvor", "vor", "", "+10 s  (l)", function () { medienEins(10); }, 1);
    k("medien", "mehr", "", pw("media"), function () { blattUm("medien"); });
    if (TAFEL_EL) {
      k("tvor", "links", "", pw("boardPrev"), function () { tafelUmblaettern(-1); }, 1);
      var n = k("tname", "", "", "", function () { blattUm("tafeln"); });
      n.textContent = "";
      ELN.tafelNr = bau("b", "", n); ELN.tafelZu = bau("span", "ts-sp-w", n);
      k("tnach", "rechts", "", pw("boardNext"), function () { tafelUmblaettern(1); }, 1);
      k("papier", "karo", pw("paper"), "", function () { blattUm("tafeln"); });
      k("neu", "plus", pw("new"), "", tafelNeu);
    }
    k("fkleiner", "am", pw("field"), TB_WORTE.smaller || "smaller text", function () { tbZoom(-1); }, 1);
    k("fgroesser", "ap", pw("field"), TB_WORTE.bigger || "larger text", function () { tbZoom(1); }, 1);
    k("fschrift", "schrift", "", TB_WORTE.font || "change font", tbSchrift, 1);
    k("fleeren", "", TB_WORTE.clear || "Clear", "", tbLeeren);
    k("ffertig", "", TB_WORTE.done || "Done", "", function () { tbZu(); });
    // Beim Schreiben behaelt das Feld den Fokus.
    z.addEventListener("mousedown", function (e) { e.preventDefault(); });
  }

  // ── Die Leiste: Zeichenreihe, Folienreihe, Hauptreihe ─────────────────────
  function leisteBauen() {
    var w = ELN.wzTraeger = bau("div", "ts-sp-leiste", LEIB);
    // Ein Klick hier darf den Fokus nicht behalten, sonst antwortete danach der
    // Knopf auf die Leertaste und nicht das Deck.
    w.addEventListener("mousedown", function (ev) {
      ev.preventDefault();
      if (document.activeElement) document.activeElement.blur();
    });
    // Wer das Werkzeug mit dem Finger nimmt, will es mit dem Finger benutzen. Setzt der
    // Stift wieder auf, gilt der Finger wieder als Ballen.
    addEventListener("pointerdown", function (ev) {
      if (PEN_DA && ev.pointerType === "touch" && ev.target.closest && ev.target.closest("[data-wz],.ts-sp-tupf")) { PEN_DA = false; leisteMalen(); }
    }, true);
    ELN.haar = [bau("i", "ts-sp-haar", w), bau("i", "ts-sp-haar", w)];
    function k(id, zeichen, text, name, tun, oft) { return platzKnopf(w, id, zeichen, text, name, tun, oft); }
    k("zurueck", "links", "", wort("back", "Back"), function () { tasteSenden("ArrowLeft"); }, 1).classList.add("ts-sp-bl", "ts-sp-zurueck");
    k("stift", "stift", pw("pen"), pw("pen") + "  (m)", modusUm).dataset.wz = "stift";
    if (TAFEL_EL) k("tafel", "tafel", pw("board"), pw("board") + "  (\u21e7B)", tafelTaste);
    k("schwarz", "dunkel", pw("black"), pw("black") + "  (b)", function () { tasteSenden("b"); }).classList.add("ts-sp-schwarz");
    k("mehr", "mehr", pw("more"), pw("more") + "  (,)", function () { blattUm("mehr"); });
    [0, 1, 2, 3].forEach(function (i) {
      var t = k("f" + i, "", "", NW.pens[i] + "  (c)", function () { farbeNehmen(i); modusSetzen(MALWERK); }, 1);
      t.classList.add("ts-sp-tupf");
      bau("i", "", t);
    });
    k("marker", "marker", "", pw("marker") + "  (\u21e7M)", markerUm).dataset.wz = "marker";
    k("radier", "radier", "", pw("eraser"), function () { modusSetzen(MODUS === "radier" ? "stift" : "radier"); }).dataset.wz = "radier";
    k("undo", "undo", "", pw("undo") + "  (z)", tinteZurueck, 1);
    k("zeichnen", "regler", "", pw("drawSet"), function () { blattUm("zeichnen"); });
    k("luecke", "luecke", pw("gap"), "", function () {
      var x = lueckenHier().filter(function (x) { return x.da && !x.auf; })[0];
      if (x) eintragSetzen("luecken", x.n, { auf: true });
    }, 1);
    k("werte", "tab", dw("title"), "", function () { if (SA_AUF) saZu(); else saUm(true, saDran()); });
    k("ergebnis", "schirm", dw("result"), "", saErgebnis).dataset.t = "zeig";
    k("uhr", "zeit", pw("clock"), pw("clock") + "  (t)", function () { blattUm("uhr"); });
    k("weiter", "rechts", "", wort("forward", "Next"), function () { tasteSenden("ArrowRight"); }, 1).classList.add("ts-sp-bl", "ts-sp-weiter");
  }

  // Setzt nur Zustaende, keine Lagen. Darf beliebig oft kommen.
  function leisteMalen() {
    if (!gebaut || !PLAN || current < 0) return;
    var k = ELN.k, l = lueckenHier(), auf = l.filter(function (x) { return x.auf; }).length, m = strichMenge();
    knopfStand("zurueck", { aus: !current && !TAFEL });
    knopfStand("stift", { an: MODUS === "stift" });
    knopfStand("tafel", { an: !!TAFEL });
    knopfStand("schwarz", { an: SCHWARZ, saal: SCHWARZ });
    knopfStand("mehr", { an: BLATT_NAME === "mehr" });
    var mk = MALWERK === "marker", f = mk ? MARKER : farben();
    for (var i = 0; i < 4; i++) {
      var t = k["f" + i], n = (mk ? NW.markers : NW.pens)[i];
      if (f[i]) t.lastChild.style.background = f[i];
      t.toggleAttribute("data-eckig", mk);
      if (t.getAttribute("aria-label") !== n) { t.setAttribute("aria-label", n); t.title = n + "  (c)"; }
      knopfStand("f" + i, { an: MODUS === MALWERK && i === (mk ? MFARBE : FARBE), aus: !f[i] });
    }
    knopfStand("marker", { an: MODUS === "marker" });
    knopfStand("radier", { an: MODUS === "radier" });
    knopfStand("undo", { aus: !m.l.length && !korbLetzter(ST, m.an).length });
    knopfStand("zeichnen", { an: BLATT_NAME === "zeichnen" });
    var dran = l.filter(function (x) { return x.da && !x.auf; })[0];
    if (k.luecke) { k.luecke.title = dran ? lueckenName(dran.el) : pw("gap"); k.luecke.setAttribute("aria-label", k.luecke.title); }
    knopfStand("luecke", { zahl: l.length ? auf + "/" + l.length : "", aus: !dran });
    var lauft = SAAL_SEK > 0, drueber = lauft && !GETRENNT && SAAL_REST < 0;
    // Laeuft die Uhr, steht der Rest auch am Pult, selbst bei ausgeblendeter Uhr.
    da(k.uhr, modulZeigt("clock") || lauft);
    knopfStand("uhr", { an: BLATT_NAME === "uhr", saal: lauft && !SCHWARZ,
      zahl: !lauft ? "" : GETRENNT ? "\u2014" : (SAAL_REST < 0 ? "+" : "") + mmss(Math.abs(SAAL_REST)) });
    // Die Ueberzeit sieht die Lehrkraft so deutlich wie die Klasse.
    k.uhr.toggleAttribute("data-ueber", drueber);
    k.uhr.setAttribute("aria-label", drueber ? wort("over", "over") : pw("clock"));
    werteStand();
    lageZeigen();

    var n = tafelListe(), t = n.indexOf(TAFEL), art = TB_OFFEN ? "text" : TAFEL ? "tafel" : "folie";
    var med = art === "folie" && modulZeigt("media") && medienHier().length > 0, klein = art === "folie" && !med;
    da(k.folien, art === "folie" && modulZeigt("progress"));
    ["mzurueck", "mspiel", "mvor", "medien"].forEach(function (id) { da(k[id], med); });
    ["tvor", "tname", "tnach", "papier", "neu"].forEach(function (id) { da(k[id], art === "tafel"); });
    ["fkleiner", "fgroesser", "fleeren", "ffertig"].forEach(function (id) { da(k[id], art === "text"); });
    da(k.fschrift, art === "text" && !!TB_OFFEN.dataset.tbAlt);
    var kasten = art === "text" && TB_OFFEN.matches(".ts-textbox");
    ["fkleiner", "fgroesser", "fleeren"].forEach(function (id) { knopfStand(id, { aus: !kasten }); });
    da(ELN.vorBild, modulZeigt("next") && (PLAN.vorn || klein));
    da(ELN.info, PLAN.vorn || klein);
    if (med) {
      var x = medienEiner(), weite = x.rahmen ? x.schritt || "1" : "10 s";
      knopfStand("mspiel", { zeichen: x.paused ? "spiel" : "pause", aus: x.failed });
      knopfName("mzurueck", "\u2212" + (x.schritt ? " " : "") + weite + "  (j)");
      knopfName("mvor", "+" + (x.schritt ? " " : "") + weite + "  (l)");
    }
    // Startet ein Film nicht, steht der Grund im Blatt und das „!“ an dessen Knopf.
    knopfStand("medien", { an: BLATT_NAME === "medien", zahl: med && medienHier().some(function (m) { return m.warnt; }) ? "!" : "" });
    if (art === "tafel") {
      var e = ST.dok.tafeln[TAFEL] || {}, zu = pw("boardTo", SCHLUESSEL.indexOf(e.nach) + 1), wie = pw("boardOf", t + 1, n.length);
      ELN.tafelNr.textContent = wie; ELN.tafelZu.textContent = zu;
      k.tname.title = wie + ", " + zu;
      knopfStand("tvor", { aus: t < 1 }); knopfStand("tnach", { aus: t >= n.length - 1 });
      knopfStand("papier", { an: BLATT_NAME === "tafeln", zeichen: e.grund === "leer" ? "blanko" : e.grund || "karo" });
      knopfStand("neu", { aus: !tafelVoll(TAFEL) });
    }

    knopfStand("loesung", { an: LSG_AUF, aus: !loesungDa(folieHier()) });
    knopfStand("auge", { an: ZU });
    knopfStand("gross", { an: GROSS, zeichen: GROSS ? "klein" : "gross" });
    blattMalen();
  }
  function ortZeigen(si) {
    var viele = 0, hier = 0, eng = PLAN && (PLAN.form === "handy" || PLAN.form === "flach");
    STEPS.forEach(function (s, i) { if (s.slide === si) { viele++; if (i <= current) hier++; } });
    ELN.ort.innerHTML = "";
    ELN.ort.appendChild(document.createTextNode(pw("slide") + " "));
    bau("b", "", ELN.ort).textContent = si + 1;
    ELN.ort.appendChild(document.createTextNode("/" + SLIDES.length + (eng ? "\n" : " \u00b7 ") + pw("step") + " " + hier + "/" + viele));
  }
  function tafelUmblaettern(um) {
    var t = tafelListe(), i = t.indexOf(TAFEL) + um;
    if (t[i]) tafelOeffnen(t[i]);
  }

  // Die Knoepfe der Bildzeile gelten dem Film, den man zuletzt bedient hat.
  var MEDIUM = null;
  function medienEiner() {
    var l = medienHier();
    return l.filter(function (m) { return m.id === MEDIUM; })[0] || l.filter(function (m) { return !m.klang; })[0] || l[0];
  }
  function medienEins(um) {
    var m = medienEiner();
    if (m && m.rahmen && um) medienBefehl({ id: m.id, action: um < 0 ? "zurueck" : "vor" });
    else if (m) medienBefehl(um ? { id: m.id, action: "seek", time: m.time + um } : { id: m.id, action: "toggle" });
  }

  // ── Farben ────────────────────────────────────────────────────────────────
  //
  // Vier Plaetze. Eine weitere oder eigene Farbe steht auf dem vierten.
  function eigenSetzen(f, fest) {
    EIGEN = { f: f, t: Math.max(Date.now(), EIGEN.t + 1), neu: 1, offen: !fest };
    if (f) { if (MODUS !== "stift") modusSetzen("stift"); farbeSetzen(Math.min(3, farben().length - 1)); }
    else farbeSetzen(FARBE);
    if (!fest) return;
    eigenMerken();
    sende("stift", eigenDraht());
    if (f) farbeNehmen(FARBE);
  }
  // Eine Farbe des Werkzeugs, das die Leiste zeigt.
  function farbeNehmen(i) {
    if (MALWERK === "marker") { MFARBE = i % 4; leisteMalen(); return; }
    farbeSetzen(i);
    if (EIGEN.f && FARBE === farben().length - 1 && kontrast(farben()[FARBE], stiftGrund()) < 1.5) {
      hint(wort("penFaint", "hard to see on this slide"));
    }
  }

  // ── Zuruecknehmen ─────────────────────────────────────────────────────────
  // `r`: Die Stunde faengt neu an. Das Vorige liegt bereit, bis das Blatt es holt.
  var STUNDE_ALT = 0;
  function stundeZurueck() {
    if (!UHR_START && !STUNDE_ALT) return;
    var alt = UHR_START;
    UHR_START = alt ? 0 : STUNDE_ALT; STUNDE_ALT = alt;
    sprecherUhr(); standMerken();
  }

  // ── Das Blatt ─────────────────────────────────────────────────────────────
  //
  // Ein Ort fuer alles Aufklappbare, hoechstens eines offen, `x` immer oben
  // rechts. Ein Eintrag: `titel`, `bauen(leib)`, dazu nach Bedarf `malen` bei
  // jeder Aenderung, `zu` beim Schliessen, `folie` (gehoert zur Folie) und
  // `halt` (sagt ja, wenn es noch offen bleiben muss).
  var BLATT = null, BLATT_NAME = "", BLATT_VON = null, FRAGE = null, RUHE = 0, LETZT_K = null, LETZT_T = 0, MIT_TASTE = false;
  var BLAETTER = {
    mehr: { titel: function () { return pw("more"); }, bauen: mehrBauen },
    uhr: { titel: function () { return pw("clock"); }, bauen: uhrBauen, malen: uhrMalen },
    zeichnen: { titel: function () { return pw("draw"); }, bauen: zeichnenBauen,
      zu: function () { if (EIGEN.offen) eigenSetzen(EIGEN.f, true); } },
    tafeln: { titel: function () { return pw("boards"); }, bauen: tafelnBauen, malen: tafelnMalen },
    luecken: { titel: function () { return pw("gaps"); }, bauen: lueckenBlatt, folie: 1 },
    medien: { titel: function () { return pw("media"); }, bauen: function (o) {
      MEDIEN_ZEILE = bau("div", "ts-sp-medien", o); MEDIEN_KEY = ""; medienZeigen();
    }, zu: function () { MEDIEN_ZEILE = null; }, folie: 1 },
    klasse: { titel: function () { return kw("label"); }, bauen: function (o) { klBauen(o, ["oben", "wahl", "neu", "frage", "mehr"]); }, malen: klMalen, zu: klWeg },
    pdf: { titel: function () { return kw("pdf"); }, bauen: function (o) { klBauen(o, ["frage", "pdf"]); }, malen: klMalen, zu: klWeg },
    ansicht: { titel: function () { return wort("viewTitle", "View"); }, bauen: ansichtBauen },
    tasten: { titel: function () { return pw("keys"); }, bauen: tastenBauen },
    werte: { titel: function () { return (saDef() || {}).n; }, bauen: function (o) { o.appendChild(ELN.werte); }, malen: saMalen, zu: saWeg, halt: saHalt },
    frage: { titel: function () { return FRAGE ? FRAGE.ja : ""; }, bauen: function () {} }
  };
  function blattBauen() {
    var b = BLATT = schwebend("ts-sp-blatt", "");
    b.id = "ts-sp-blatt";
    b.hidden = true;
    b.setAttribute("role", "dialog");
    var kopf = bau("div", "ts-sp-blattkopf", b);
    b.tsTitel = bau("h2", "", kopf);
    var zu = knopfBauen(kopf, "zu", "", function () { blattZu(true); }, "ts-sp-blattzu");
    zu.title = pw("close") + "  (Esc)";
    zu.setAttribute("aria-label", pw("close"));
    b.tsLeib = bau("div", "ts-sp-blattleib", b);
    b.tsFrage = bau("div", "ts-sp-nachfrage", b);
    b.tsFrage.setAttribute("role", "alert");
    b.tsFrage.hidden = true;
  }
  function blattOeffnen(name) {
    if (ROLLE !== "speaker" || !gebaut || !BLAETTER[name]) return false;
    if (BLATT_NAME === name) { frageZu(); return true; }
    if (!BLATT_NAME) BLATT_VON = document.activeElement;
    blattLeeren();
    if (name !== "medien" && name !== "zeichnen" && name !== "frage") tbZu();
    BLATT_NAME = name;
    BLATT.dataset.name = name;
    BLATT.hidden = false;
    MAT_GROSS = false;
    blattLegen();
    blattTitel();
    BLAETTER[name].bauen(BLATT.tsLeib);
    BLATT.tsLeib.scrollTop = 0;
    RUHE = Date.now() + 400;
    leisteMalen();
    if (MIT_TASTE) blattFokus();
    return true;
  }
  function blattTitel() {
    var t = gross(BLAETTER[BLATT_NAME].titel() || "");
    BLATT.tsTitel.textContent = t;
    BLATT.setAttribute("aria-label", t);
  }
  function blattFokus() {
    var k = BLATT.querySelector(FRAGE ? ".ts-sp-nachfrage button" : ".ts-sp-blattleib button:not(:disabled)");
    if (k) k.focus({ preventScroll: true });
  }
  function blattLeeren() {
    var b = BLAETTER[BLATT_NAME];
    BLATT_NAME = "";
    FRAGE = null; BLATT.tsFrage.hidden = true; BLATT.tsLeib.hidden = false;
    if (b && b.zu) b.zu();
    BLATT.tsLeib.textContent = "";
  }
  // `hand`: ausdruecklich geschlossen. Dann darf ein Blatt einmal widersprechen.
  function blattZu(hand) {
    if (!BLATT_NAME) return false;
    if (FRAGE && hand) { frageZu(); return true; }
    var b = BLAETTER[BLATT_NAME], drin = BLATT.contains(document.activeElement), v = BLATT_VON;
    if (hand && b.halt && b.halt()) return true;
    blattLeeren();
    BLATT.hidden = true;
    RUHE = Date.now() + 400;
    if (drin) { if (v && v !== document.body && v.isConnected) v.focus({ preventScroll: true }); else document.activeElement.blur(); }
    leisteMalen();
    return true;
  }
  function blattUm(name) { return BLATT_NAME === name ? !blattZu(true) : blattOeffnen(name); }
  // Eine Bildschirmtastatur nimmt dem Blatt nur unten Platz.
  function blattLegen() {
    if (!BLATT_NAME || !PLAN) return;
    var r = PLAN.blatt, vv = window.visualViewport, h = r[3];
    if (vv && BLATT.contains(document.activeElement) && tippt({ target: document.activeElement })) {
      h = Math.max(160, Math.min(h, vv.offsetTop + vv.height - r[1] - 8));
    }
    legen(BLATT, [r[0], r[1], r[2], h]);
    BLATT.toggleAttribute("data-zwei", PLAN.zwei);
    BLATT.toggleAttribute("data-flach", r[3] < 500 && r[2] > 640);
  }
  if (window.visualViewport) visualViewport.addEventListener("resize", blattLegen);
  function blattMalen() {
    if (FRAGE && FRAGE.ort !== frageOrt()) frageZu();
    if (!BLATT_NAME) return;
    BLATT.tsLeib.querySelectorAll("button").forEach(function (k) { if (k.tsStand) k.tsStand(); });
    if (BLAETTER[BLATT_NAME].malen) BLAETTER[BLATT_NAME].malen();
  }

  // Was sich nicht zuruecknehmen laesst, fragt an der Stelle des Inhalts, ohne
  // Frist: links Abbrechen, rechts die Tat beim Namen.
  // Sie gilt der Klasse und der Tafel, fuer die gefragt wurde (`blattMalen`).
  function frageOrt() { return [ST.k, KL.nr, TAFEL].join(); }
  function frage(satz, ja, tun, nein, sonst) {
    var f = { ja: ja, ort: frageOrt() };
    FRAGE = f;
    if (!BLATT_NAME) { blattOeffnen("frage"); FRAGE = f; blattTitel(); }
    var o = BLATT.tsFrage;
    o.textContent = "";
    bau("p", "", o).textContent = satz;
    var r = bau("div", "", o);
    blattTaste(r, nein || pw("cancel"), function () { frageZu(); if (sonst) sonst(); }).dataset.rahmen = "1";
    blattTaste(r, gross(ja), function () { frageZu(); tun(); }).dataset.t = "ja";
    o.hidden = false; BLATT.tsLeib.hidden = true;
    RUHE = Date.now() + 400;
    if (MIT_TASTE) blattFokus();
  }
  function frageZu() {
    if (!FRAGE) return;
    FRAGE = null;
    BLATT.tsFrage.hidden = true; BLATT.tsLeib.hidden = false;
    RUHE = Date.now() + 400;
    if (BLATT_NAME === "frage") blattZu();
  }

  // Wechselt ein Tipp das Blatt, liegt unter dem Finger etwas anderes. 400 ms
  // zaehlt dort nur, was man absichtlich schnell tippt (`data-oft`).
  addEventListener("pointerdown", function () { MIT_TASTE = false; }, true);
  addEventListener("keydown", function () { MIT_TASTE = true; }, true);
  if (ROLLE === "speaker") addEventListener("click", function (e) {
    var k = e.detail && e.target.closest && e.target.closest("button"), t = Date.now();
    if (!k || !(SPRECHERBOX.contains(k) || BLATT && BLATT.contains(k))) return;
    var selbst = k === LETZT_K, oft = k.dataset.oft && (selbst || SPRECHERBOX.contains(k));
    if (!oft && (t < RUHE || selbst && t < LETZT_T + 400)) { e.stopImmediatePropagation(); e.preventDefault(); return; }
    LETZT_K = k; LETZT_T = t;
  }, true);

  // Ein Kasten, in dem die Pfeile den Fokus fuehren. Nach einem Klick gibt ihn
  // der Knopf wieder her: Die Leertaste blaettert.
  function schwebend(klasse, name) {
    var b = bau("div", klasse, document.body);
    b.setAttribute("aria-label", name);
    b.addEventListener("click", function (ev) {
      var a = document.activeElement;
      if (ev.detail && a && b.contains(a) && a.tagName !== "INPUT") a.blur();
    }, true);
    b.addEventListener("keydown", function (ev) {
      knopfTasten(ev);
      var n = ev.key === "ArrowDown" ? 1 : ev.key === "ArrowUp" ? -1 : 0;
      if (!n || ev.defaultPrevented) return;
      var l = [].slice.call(b.querySelectorAll("button:not(:disabled),input[type=color]")), i = l.indexOf(document.activeElement);
      if (l.length) l[(i + n + l.length) % l.length].focus();
      ev.preventDefault(); ev.stopPropagation();
    });
    return b;
  }

  // ── Bausteine der Blaetter ────────────────────────────────────────────────
  //
  // `an` und `da` sind Funktionen; `blattMalen` fragt sie.
  function blattStand(k, an, da) {
    k.tsStand = function () {
      if (an) k.setAttribute("aria-pressed", String(!!an()));
      if (da) k.disabled = !da();
    };
    k.tsStand();
    return k;
  }
  function blattZeile(wohin, zeichen, text, tun, o) {
    o = o || {};
    var k = knopfBauen(wohin, zeichen, gross(text), tun, "ts-sp-zl");
    if (o.an) wzBild(k, "haken").classList.add("ts-sp-hk");
    if (o.taste) bau("kbd", "", k).textContent = o.taste;
    return blattStand(k, o.an, o.da);
  }
  function blattTaste(wohin, text, tun, an, da, zeichen) {
    return blattStand(knopfBauen(wohin, zeichen, text, tun, "ts-sp-taste"), an, da);
  }
  function blattSeg(wohin, name, l) {
    var s = bau("div", "ts-sp-seg", wohin);
    s.setAttribute("role", "group");
    s.setAttribute("aria-label", name);
    l.forEach(function (a) { a[4] = blattTaste(s, a[0], a[1], a[2], null, a[3]); });
    return s;
  }
  function spalten(o) { return bau("div", "ts-sp-spalten", o); }

  // ── Mehr ──────────────────────────────────────────────────────────────────
  function mehrBauen(o) {
    var s = spalten(o);
    function z(zeichen, text, tun, e) { return blattZeile(s, zeichen, text, tun, e); }
    function blatt(n) { return function () { blattOeffnen(n); }; }
    function zu(tun) { return function () { blattZu(); tun(); }; }
    z("eis", pw("freeze"), zu(function () { tasteSenden("e"); }), { taste: "e", an: function () { return EIS; } });
    if (DA.length) z("tablet", dw("collect") + " \u2026", function () { saUm(true, saDran()); }, { da: function () { return modulZeigt("values") && !!saDran(); } });
    z("luecke", pw("gaps") + " \u2026", blatt("luecken"), { da: function () { return lueckenHier().length > 0; } });
    z("leute", kw("label") + " \u2026", blatt("klasse"), { taste: "\u21e7K" });
    z("folien", pw("allSlides"), zu(function () { tasteSenden("o"); }), { taste: "o" });
    z("pdf", kw("pdf") + " \u2026", blatt("pdf"));
    z("licht", pw("light"), lichtUm, { taste: "\u21e7L" });
    z("regler", wort("viewTitle", "View") + " \u2026", blatt("ansicht"));
    z("tasten", pw("keys") + " \u2026", blatt("tasten"), { taste: "?" });
  }

  function tastenBauen(o) {
    var s = spalten(o);
    tastenListe(hilfeKlasse(W.helpSpeaker || W.help || "")).forEach(function (g) {
      var d = bau("div", "", s);
      bau("h4", "", d).textContent = g.name;
      g.tasten.forEach(function (x) {
        var z = bau("div", "ts-sp-tafelzeile", d);
        kappen(bau("span", "", z), x[0]);
        bau("span", "", z).textContent = x[1];
      });
    });
  }

  // ── Zeichnen einstellen ───────────────────────────────────────────────────
  function zeichnenBauen(o) {
    var s = spalten(o), g = grundArt(stiftGrund());
    // Drei Reihen, je ein Werkzeug. Sie lassen das Blatt offen; was schon dasteht,
    // aendert sich nicht.
    function reihe(name, werk, l) {
      var z = bau("div", "ts-sp-werkreihe", s);
      bau("span", "", z).textContent = pw(name);
      return blattSeg(z, pw(name), l.map(function (x) {
        return [x[1], function () { WERK[werk] = x[0]; standMerken(); leisteMalen(); }, function () { return WERK[werk] === x[0]; }];
      }));
    }
    ["stift", "marker"].forEach(function (werk) {
      [].forEach.call(reihe(werk === "stift" ? "pen" : "marker", werk, [[0, ""], [1, ""], [2, ""]]).children, function (t, i) {
        // So dick, wie der Strich auf der Folie am Pult wird.
        var b = bau("i", "", t);
        b.style.height = Math.max(1, STAERKE[werk][i] * B.clientWidth / CFG.width) + "px";
        if (werk === "marker") b.style.background = MARKER[MFARBE];
        t.title = pw(["wFine", "wMedium", "wBroad"][i]);
        t.setAttribute("aria-label", t.title);
      });
    });
    reihe("eraser", "rad", [["", pw("eraseStroke")], ["stelle", pw("eraseSpot")]]);
    var r = bau("div", "ts-sp-farbreihe", s);
    WAHLFARBEN.forEach(function (x) {
      var n = g && x[4] || x[0], t = knopfBauen(r, "", "", function () { blattZu(); eigenSetzen(x[1], true); }, "ts-sp-tupf");
      bau("i", "", t).style.background = x[1 + g];
      t.title = gross(wort(n[0], n[1]));
      t.setAttribute("aria-label", t.title);
      blattStand(t, function () { return x[1] === EIGEN.f; });
    });
    var z = bau("label", "ts-sp-zl", s), fleck = bau("i", "", z), feld = bau("input", "", z);
    bau("span", "", z).textContent = pw("own");
    // Ein echtes Farbfeld ueber der ganzen Zeile, kein Knopf, der eines anklickt: iPadOS oeffnet die
    // Farbauswahl nur auf den eigenen Tipp. Waehrend der Auswahl faerbt die
    // Farbe nur hier; an die Buehne geht sie, wenn die Wahl steht.
    feld.type = "color";
    fleck.style.background = feld.value = farben()[FARBE].slice(0, 7);
    feld.addEventListener("input", function () { fleck.style.background = feld.value; eigenSetzen(feld.value); });
    feld.addEventListener("change", function () { eigenSetzen(feld.value, true); });
    blattZeile(s, "undo", wort("penRemove", "Remove own colour"), function () { eigenSetzen(null, true); }, { da: function () { return !!EIGEN.f; } });
    blattZeile(s, "finger", pw("finger"), function () { FINGER = !fingerMalt(); standMerken(); leisteMalen(); }, { an: fingerMalt });
    blattZeile(s, "leer", pw("wipe"), function () { blattZu(); tinteLeeren(); }, { taste: "x", da: function () { return strichMenge().l.length > 0; } });
  }

  // ── Luecken einzeln ───────────────────────────────────────────────────────
  function lueckenBlatt(o) {
    var s = spalten(o), l = lueckenHier();
    function hier(n) { return lueckenHier().filter(function (x) { return x.n === n; })[0] || {}; }
    function alle(auf) {
      return function () { lueckenHier().forEach(function (x) { if (x.da && x.auf !== auf) eintragSetzen("luecken", x.n, { auf: auf }); }); };
    }
    l.forEach(function (x) {
      blattZeile(s, "luecke", lueckenName(x.el), function () { eintragSetzen("luecken", x.n, { auf: !hier(x.n).auf }); },
        { an: function () { return hier(x.n).auf; }, da: function () { return hier(x.n).da; }, taste: x.nr < 10 ? String(x.nr) : "" }).dataset.oft = "1";
    });
    var r = bau("div", "ts-sp-zweier", s);
    [["showAll", true], ["hideAll", false]].forEach(function (a) {
      blattTaste(r, pw(a[0]), alle(a[1]), null, function () { return lueckenHier().some(function (x) { return x.da && x.auf !== a[1]; }); });
    });
  }

  // ── Tafeln ────────────────────────────────────────────────────────────────
  function tafelnBauen(o) {
    var l = [];
    bau("p", "ts-sp-zusatz", o).textContent = pw("paper");
    for (var g in TAFEL_GRUND) (function (g) {
      l.push([gross(wort(TAFEL_GRUND[g][0], TAFEL_GRUND[g][1])), function () { if (TAFEL) eintragSetzen("tafeln", TAFEL, { grund: g }); },
              function () { return (ST.dok.tafeln[TAFEL] || {}).grund === g; }, g === "leer" ? "blanko" : g]);
    })(g);
    blattSeg(o, pw("paper"), l).dataset.hoch = "1";
    bau("div", "ts-sp-tafeln", o);
    blattZeile(o, "leer", pw("boardDrop"), function () {
      frage(pw("askDrop"), pw("drop"), function () {
        var id = TAFEL, t = tafelListe(), i = t.indexOf(id), n = t[i + 1] || t[i - 1];
        tinteSenden({ b: "loesch", ids: sicht("tafel:" + id).map(function (s) { return s.i; }) });
        tafelSagen(n || null);
      });
    }, { da: function () { return !!TAFEL && tafelVoll(TAFEL); } });
  }
  function tafelnMalen() {
    var o = BLATT.querySelector(".ts-sp-tafeln"), l = tafelListe();
    var bild = JSON.stringify([TAFEL, l.map(function (id) { return [id, ST.dok.tafeln[id], sicht("tafel:" + id).length]; })]);
    if (!TAFEL) { blattZu(); return; }
    if (o.tsBild === bild) return;
    o.tsBild = bild;
    o.textContent = "";
    l.forEach(function (id, i) {
      var k = bau("button", "ts-sp-tafelbild", o), b = bau("span", "", k);
      k.type = "button";
      b.style.aspectRatio = CFG.width + "/" + CFG.height;
      tafelGrund(id, "", b);
      tinteSvg("tafel:" + id, "ts-sp-tafeltinte").forEach(function (t) { b.appendChild(t); });
      bau("b", "", k).textContent = pw("boardOf", i + 1, l.length);
      // Mit ihrem Titel: Die gedruckte Nummer zaehlt manche Folie nicht mit.
      var f = SCHLUESSEL.indexOf(ST.dok.tafeln[id].nach);
      bau("small", "", k).textContent = pw("boardTo", f + 1);
      if (f >= 0 && SLIDES[f].dataset.titel) bau("small", "", k).textContent = SLIDES[f].dataset.titel;
      k.setAttribute("aria-pressed", String(id === TAFEL));
      k.addEventListener("click", function () { tafelOeffnen(id); });
    });
  }

  // ── Uhr: die Klassenuhr, darunter Stunde und Ziel ─────────────────────────
  var UHR_MIN = 5, FELD_ART = "voll";
  function zahlFeld(wohin, klasse, name, setze) {
    var f = bau("input", klasse, wohin);
    f.type = "text"; f.inputMode = "numeric"; f.maxLength = 3; f.enterKeyHint = "done"; f.autocomplete = "off";
    f.setAttribute("aria-label", name);
    f.addEventListener("focus", function () { f.select(); });
    function nimm() { setze(Math.max(0, parseInt(f.value, 10) || 0)); }
    f.addEventListener("input", nimm);
    f.addEventListener("keydown", function (ev) {
      if (feldDurchreichen(ev, function () { f.blur(); })) return;
      // Dieselbe Taste noch einmal schliesst; andere Buchstaben sind keine Zahl.
      if (/^[a-z]$/i.test(ev.key) && !kuerzel(ev)) {
        if (/[dt]/i.test(ev.key)) blattZu();
        ev.preventDefault(); ev.stopPropagation(); return;
      }
      if (ev.key !== "Enter" && ev.key !== "Escape") return;
      if (ev.key === "Enter") nimm();
      if (ev.key === "Enter" && f === ELN.uhrFeld) uhrStarten(UHR_MIN, FELD_ART);
      f.blur();
      ev.preventDefault(); ev.stopPropagation();
    });
    return f;
  }
  function uhrBauen(o) {
    var s = spalten(o), u = bau("div", "ts-sp-uhr", s), r = bau("div", "ts-sp-uhrzahl", u);
    UHR_MIN = geplanteUhr() || UHR_MIN;
    FELD_ART = SAAL_SEK ? SAAL_ART : geplanteUhr() ? "fest" : FELD_ART;
    function frei() { return !SAAL_SEK; }
    function lauft() { return SAAL_SEK > 0; }
    function stufe(wo, zeichen, name, tun, da) {
      var k = blattTaste(wo, zeichen, tun, null, da);
      k.dataset.oft = "1"; k.setAttribute("aria-label", name);
      return k;
    }
    stufe(r, "\u2212", "\u22121 min", function () { UHR_MIN = Math.max(1, UHR_MIN - 1); uhrMalen(); }, frei);
    ELN.uhrRest = bau("b", "", r);
    ELN.uhrPaar = bau("label", "", r);
    ELN.uhrFeld = zahlFeld(ELN.uhrPaar, "ts-sp-uhrfeld", nw("minutes"), function (n) { UHR_MIN = Math.max(1, n); });
    bau("span", "", ELN.uhrPaar).textContent = "min";
    stufe(r, "+", "+1 min", function () { UHR_MIN = Math.min(600, UHR_MIN + 1); uhrMalen(); }, frei);
    blattSeg(u, pw("clock"), [["voll", "full"], ["fest", "pinned"]].map(function (a) {
      return [gross(wort(a[1], a[1])), function () {
        FELD_ART = a[0];
        if (SAAL_SEK) { SAAL_ART = a[0]; sichtSenden(); }
        uhrZeigen();
      }, function () { return (SAAL_SEK ? SAAL_ART : FELD_ART) === a[0]; }];
    }));
    var d = bau("div", "ts-sp-dreier", u);
    blattTaste(d, pw("stop"), function () { uhrSaalAus(); }, null, lauft);
    stufe(d, pw("plusOne"), pw("plusOne"), function () { uhrSaalMehr(60); }, lauft);
    ELN.uhrLos = blattTaste(d, pw("start"), function () { uhrStarten(UHR_MIN, FELD_ART); }, null, frei);

    var t = bau("div", "", s), z1 = bau("div", "ts-sp-wert", t), z2 = bau("div", "ts-sp-wert", t);
    bau("span", "", z1).textContent = pw("running");
    ELN.zeit = bau("b", "", z1);
    var null_ = blattTaste(z1, "", stundeZurueck, null, function () { return UHR_START || STUNDE_ALT; }, "undo");
    null_.title = pw("reset") + "  (r)"; null_.setAttribute("aria-label", pw("reset"));
    if (SPV.target !== false) {
      bau("span", "", z2).textContent = pw("goal");
      stufe(z2, "\u2212", pw("goal") + " \u22125", function () { zielSetzen(Math.max(0, ZIEL_MIN - 5)); });
      var zl = bau("label", "", z2);
      ELN.ziel = zahlFeld(zl, "ts-sp-ziel", pw("goal"), zielSetzen);
      ELN.ziel.placeholder = "\u2013";
      bau("span", "", zl).textContent = "min";
      stufe(z2, "+", pw("goal") + " +5", function () { zielSetzen(ZIEL_MIN + 5); });
      ELN.takt = bau("p", "ts-sp-zusatz", t);
    }
    blattZeile(t, "zeit", pw("times"), function () {
      var an = !SICHTBAR.elapsed;
      SICHTBAR.elapsed = SICHTBAR.target = an ? 1 : 0;
      PULT_PRESET = voreinstellungJetzt();
      pultAnwenden(); standMerken();
    }, { taste: "d", an: function () { return SICHTBAR.elapsed; } });
  }
  function zielSetzen(n) { ZIEL_MIN = Math.min(600, n); standMerken(); sprecherUhr(); uhrMalen(); }
  function uhrMalen() {
    if (BLATT_NAME !== "uhr") return;
    var an = SAAL_SEK > 0, f = document.activeElement;
    da(ELN.uhrRest, an); da(ELN.uhrPaar, !an);
    ELN.uhrRest.textContent = !an ? "" : GETRENNT ? "\u2014" : (SAAL_REST < 0 ? "+" : "") + mmss(Math.abs(SAAL_REST));
    ELN.uhrRest.toggleAttribute("data-saal", an && !SCHWARZ);
    if (f !== ELN.uhrFeld) ELN.uhrFeld.value = String(UHR_MIN);
    ELN.uhrLos.toggleAttribute("data-rahmen", !an);
    if (SPV.target !== false && f !== ELN.ziel) ELN.ziel.value = ZIEL_MIN ? String(ZIEL_MIN) : "";
  }

  // ── Ansicht ───────────────────────────────────────────────────────────────
  function ansichtBauen(o) {
    var namen = {
      next: "modNext", notes: "modNotes", elapsed: "modElapsed", progress: "modProgress", target: "modTarget",
      clock: "modClock", tools: "modTools", media: "modMedia", solution: "modSolution"
    }, s;
    blattSeg(o, wort("viewPresets", "presets"), [["full", "presetFull", "Full"], ["lesson", "presetLesson", "Lesson"], ["minimal", "presetMinimal", "Minimal"]].map(function (p) {
      return [wort(p[1], p[2]), function () { voreinstellungSetzen(p[0]); }, function () { return PULT_PRESET === p[0]; }];
    }));
    s = spalten(o);
    PULT_MODULE.forEach(function (m) {
      if (m === "slide") return;
      var k = blattZeile(s, "", namen[m] ? wort(namen[m], m) : DW.modValues, function () { modulSetzen(m, !SICHTBAR[m]); },
        { an: function () { return modulDa(m) && SICHTBAR[m]; }, da: function () { return modulDa(m); } });
      k.id = "ts-sp-modul-" + m;
      k.dataset.oft = "1";
      if (!modulDa(m)) bau("small", "", k).textContent = m === "notes" ? wort("viewNoNotes", "no notes in this deck") : wort("viewOff", "switched off in this deck");
    });
    var ort = [["side", "notesSide", "right"], ["below", "notesBelow", "below"]].map(function (p) {
      return [wort("viewNotesAt", "note") + " " + wort(p[1], p[2]), function () { notizOrtSetzen(p[0]); }];
    });
    blattSeg(o, wort("viewNotesAt", "note"), ort);
    ort.forEach(function (a, i) {
      a[4].dataset.ort = i ? "below" : "side";
      blattStand(a[4], function () { return !!PLAN.unten === !!i && PLAN.form !== "hoch" || PLAN.form === "hoch" && !!i; }, function () { return PLAN.kannUnten; });
    });
    if (!SPEICHER_FEST) bau("p", "ts-sp-zusatz", o).textContent = wort("viewNotStored", "settings are not saved in this browser");
    blattTaste(o, wort("viewReset", "reset everything"), function () { pultZuruecksetzen(); hint(wort("viewResetDone", "view reset")); }).classList.add("ts-sp-blattreset");
  }

  // ── Die Klasse am Pult ────────────────────────────────────────────────────
  //
  // Drei Teile, sonst steht nirgends etwas zur Klasse: das Schild im Kopf, die
  // Karte „Welche Klasse?“ und das Blatt „Klasse“. Alle drei lesen
  // `typstage.klasse.stand()` und tun etwas nur ueber `typstage.klasse`. Auf der
  // Buehne ohne Pult gibt es davon allein die Wahl (`KLB.saal`).
  //
  //   KLB        das offene Blatt, sonst null
  //   KL_FRAGE   was gerade zu beantworten ist: {art, …}, sonst null
  //   KL_MELD    der Satz zum letzten Griff, {wo: "wahl"|"pdf"|"mehr", text}
  var KLB = null, KLB_VORHER = null, KL_FRAGE = null, KL_MELD = null;
  var KL_RUHT = false, KL_PDF_ALT = null, KL_PDF_BIS = 0;

  function klHatInhalt() { return dokVoll(dokAbschrift(ST)); }
  function klWieviel(n, t, w) {
    var a = [];
    if (w && DW.title) a.push(DW.title);
    if (n || !t && !a.length) a.push(n === 1 ? kw("stroke") : kw("strokes", n));
    if (t) a.push(t === 1 ? kw("text") : kw("texts", t));
    return a.join(", ");
  }
  // Ein Satz zu einer Fehlerkennung des Kerns.
  function klSatz(f, name) {
    if (f === "voll" && KLASSE.stand().app) f = "voll-app";
    return KW["f-" + f] ? kw("f-" + f, name) : kw("f-sonst");
  }
  function klUngesichert(s) { return s.ablage && s.ablage !== "ok" && s.ablage !== "konflikt"; }

  // ── Schild ──
  function schildBauen() {
    var p = ELN.kopf, k = ELN.schild = bau("button", "ts-kl-schild", p);
    k.type = "button";
    k.setAttribute("aria-haspopup", "dialog");
    k.setAttribute("aria-expanded", "false");
    wzBild(k, "warn");
    var w = bau("span", "ts-kl-wort", k);
    bau("b", "", w); bau("small", "", w);
    wzBild(k, "unten");
    ELN.schildSag = bau("span", "ts-kl-sag", p);
    ELN.schildSag.setAttribute("aria-live", "polite");
    // Auch „noch 7a?“ oeffnet das Blatt: Dort bestaetigt ein Tipp auf die 7a, und
    // wer wechseln will, ist schon da.
    k.addEventListener("click", function () { klBlatt(); });
    schildMalen(KLASSE.stand());
  }
  function ohneFolie() { return KLASSE.offen().filter(function (x) { return /^(folie|luecke|text)$/.test(x.art); }).length; }
  // Das Pult nach einer Wahl: Was liegt lose, und wo ging es letztes Mal weiter?
  function nachWahl() {
    var n = ohneFolie(), z = ST.dok.zuletzt, i = -1;
    if (n) hint(nw("orphans", n));
    if (z) STEPS.forEach(function (s, j) { if (SCHLUESSEL[s.slide] === z.f && (i < 0 || s.step === z.s)) i = j; });
    KL_WEITER = KL.z === "fest" && i >= 0 && STEPS[i].slide !== folieHier() ? { i: i, von: current } : null;
  }
  function schildMalen(s) {
    var k = ELN.schild;
    // Beim Laden steht das Bisherige: Es dauert meist keine Zehntelsekunde.
    if (!k || s.z === "laedt") return;
    var p = s.pdf, name = s.z === "fest" ? (s.still ? kw("still", s.name) : s.name)
      : s.z === "fragt" ? kw("ask-short") : kw("label");
    var neben = klUngesichert(s) ? kw("unsaved") : s.konflikt ? kw("conflict")
      : p && p.laeuft ? kw("working") : p && p.fehler && KL_PDF_BIS ? kw("failed")
      : p && p.ok && Date.now() < KL_PDF_BIS ? kw("ready") : ohneFolie() ? nw("orphan", ohneFolie()) : "";
    var warn = klUngesichert(s) || !!s.konflikt || neben === kw("failed") && !!neben;
    if (k.dataset.bild === name + "|" + neben) return;
    k.dataset.bild = name + "|" + neben;
    k.querySelector("b").textContent = name;
    k.querySelector("small").textContent = neben;
    k.toggleAttribute("data-frage", s.z === "fragt");
    k.toggleAttribute("data-warn", warn);
    k.title = kw("label") + "  (\u21e7K)";
    k.setAttribute("aria-label", (s.z === "fest" ? kw("label") + " " : "") + name + (neben ? ", " + neben : ""));
    if (ELN.schildSag.textContent !== neben) ELN.schildSag.textContent = neben;
  }

  // ── Klassenknoepfe, fuer Karte, Blatt und Buehne ──
  function klRaster(wohin, max, zusatz) {
    var s = KLASSE.stand(), r = bau("div", "ts-kl-raster", wohin);
    var k = function (name, id, neben) {
      var b = knopfBauen(r, "", name, function () { klGeh(Object.assign({ id: id, name: name }, zusatz)); }, "ts-sp-kn");
      if (!id || name.length > 8) b.dataset.klein = "1";
      b.dataset.t = "k:" + id;
      if (neben) bau("small", "", b).textContent = neben;
      if ((s.z === "fest" || s.z === "ohne") && s.k === id) b.setAttribute("aria-current", "true");
      return b;
    };
    KLASSE.liste().slice(0, max).forEach(function (x) {
      k(x.name, x.id, x.id === s.letzte && s.k !== x.id ? kw("last") : "");
    });
    k(kw("no-class"), "");
    return r;
  }
  // Der eine Weg in eine Klasse. `mit` fehlt, solange niemand gesagt hat, was mit
  // dem geschehen soll, was gerade dasteht.
  function klGeh(z) {
    var s = KLASSE.stand(), hier = !z.neu && z.id === s.k && (s.z === "fest" || s.z === "ohne");
    if (KL_RUHT) return;
    tbZu(); saFertig();
    // Wer vor dem Eintippen oder Sammeln gefragt wurde, macht danach dort weiter.
    function fertig() { var dann = SA_DANN; klBlatt(false); if (dann) dann(); }
    if (hier && !z.beiseite) { KLASSE.bestaetige(); if (!z.pdf) fertig(); return; }
    var wie = { mit: z.mit, beiseite: z.beiseite, frag: z.mit == null };
    klTu("wahl", z.neu ? KLASSE.neu(z.name, wie) : KLASSE.waehle(z.id, wie), function (a) {
      if (a.frage) { klFrage({ art: "wechsel", z: z }); return; }
      if (a.ok) { if (z.pdf) klStunde(); else fertig(); return; }
      if (a.fehler === "kaputt" || a.fehler === "neuer") klFrage({ art: "kaputt", z: z, fehler: a.fehler });
      else klBlatt(true);
      return a.fehler === "kaputt" || a.fehler === "neuer";
    });
  }
  function klFrage(f) { KL_FRAGE = f; KL_MELD = null; if (!KLB) klBlatt(true); klMalen(); klFokus(); }
  // Eine Bitte hinaus; solange sie laeuft, nimmt das Blatt keine zweite an.
  // Sagt `dann` nichts, steht bei einem Fehler sein Satz am Ort `wo`.
  function klTu(wo, zusage, dann) {
    KL_RUHT = true; KL_FRAGE = null; KL_MELD = null;
    klMalen();
    zusage.then(function (a) {
      KL_RUHT = false;
      a = a || {};
      if (!(dann && dann(a)) && a.fehler) KL_MELD = { wo: wo, text: a.text || klSatz(a.fehler) };
      klMalen();
    });
  }

  // ── Karte ──
  //
  // Nur solange nichts gewaehlt ist, und nur, bis jemand weiterblaettert. Die
  // ersten zwei Sekunden zaehlt das nicht: Da holt sich das Pult seine Folie.
  // Danach steht am selben Platz „Weiter bei Folie 7“, auch das bis zum Blaettern.
  var KL_KARTE = { nr: -1, zu: false, seit: 0, schritt: 0 }, KL_WEITER = null;
  function karteDa() {
    var s = KL.z, o = KL_KARTE, t = Date.now();
    if (KL_WEITER && (s !== "fest" || current !== KL_WEITER.von)) KL_WEITER = null;
    if (LSG_AUF || SA_AUF || TB_OFFEN) return false;
    if (KL_WEITER) return true;
    if (s !== "fragt") return false;
    if (o.nr !== KL.nr) KL_KARTE = o = { nr: KL.nr, zu: false, seit: t, schritt: current };
    if (current !== o.schritt) { if (t - o.seit > 2000) o.zu = true; o.schritt = current; }
    return !o.zu;
  }
  function karteMalen() {
    var k = ELN.karte, e = KLASSE.entwuerfe()[0];
    var bild = JSON.stringify(KL_WEITER || [KLASSE.liste(), KL.letzte, e, k.clientWidth]);
    if (k.dataset.bild === bild) return;
    k.dataset.bild = bild;
    k.textContent = "";
    k.toggleAttribute("data-weiter", !!KL_WEITER);
    if (KL_WEITER) {
      var i = KL_WEITER.i;
      knopfBauen(k, "", nw("resume", STEPS[i].slide + 1), function () { goto(i, true); });
      return;
    }
    var kopf = bau("div", "ts-sp-lsgkopf", k);
    bau("b", "", kopf).textContent = kw("ask");
    bau("span", "ts-sp-zusatz", kopf).textContent = kw("goon");
    var r = klRaster(k, 6);
    knopfBauen(r, "", kw("other"), function () { klBlatt(true); }, "ts-sp-kn").dataset.klein = "1";
    r.dataset.spalten = r.childElementCount > 4 && k.clientWidth > 380 ? 3 : 2;
    if (e) knopfBauen(k, "", klEntwurfSatz(e), function () { klBlatt(true); }, "ts-kl-zeile");
  }
  function klEntwurfSatz(e) {
    var d = new Date(e.tag + "T12:00");
    return kw("draft") + ": " + (isNaN(d) ? "" : d.toLocaleDateString(document.documentElement.lang || undefined,
      { weekday: "short", day: "numeric", month: "numeric" }) + ", ") + klWieviel(e.striche, e.texte, e.werte);
  }

  // ── Blatt ──
  function klBlatt(auf, ziel) {
    if (ROLLE === "speaker") {
      if (auf == null) auf = BLATT_NAME !== "klasse";
      if (auf) { if (blattOeffnen("klasse") && ziel) klFokus(ziel); } else if (KLB) return blattZu();
      return !!auf && gebaut;
    }
    if (auf == null) auf = !KLB;
    if (!auf) {
      if (!KLB) return false;
      var el = KLB.el, drin = el.contains(document.activeElement), z = KLB_VORHER;
      klWeg(); el.remove();
      if (drin && z && z !== document.body && document.contains(z)) z.focus();
      return true;
    }
    if (KLB) return true;
    tbZu();
    KLB_VORHER = document.activeElement;
    var b = schwebend("ts-kl-saal", kw("label")), kopf = bau("div", "ts-sp-blattkopf", b);
    b.setAttribute("role", "dialog");
    bau("b", "", kopf).textContent = kw("ask");
    var zu = knopfBauen(kopf, "zu", "", function () { klBlatt(false); }, "ts-sp-blattzu");
    zu.setAttribute("aria-label", pw("close"));
    b.addEventListener("click", function (e) { e.stopPropagation(); });
    klBauen(b, ["wahl", "neu", "frage"]);
    klMalen();
    klFokus(ziel);
    return true;
  }
  function klWeg() { KLB = KLB_VORHER = KL_FRAGE = KL_MELD = SA_DANN = null; }
  // `teile` sagt, was von der Klasse dasteht: am Beamer nur die Wahl.
  function klBauen(el, teile) {
    KLB = { el: el, saal: ROLLE !== "speaker", bild: "", nr: KL.nr };
    KL_PDF_BIS = 0;
    teile.forEach(function (n) { KLB[n] = bau("div", "ts-kl-" + n, el); });
    if (!KLB.neu) return;
    var f = KLB.feld = bau("input", "", KLB.neu);
    f.placeholder = kw("new"); f.setAttribute("aria-label", kw("new"));
    f.maxLength = 24; f.autocomplete = "off"; f.autocapitalize = "off"; f.spellcheck = false;
    f.enterKeyHint = "done";
    knopfBauen(KLB.neu, "", kw("create"), klAnlegen).dataset.t = "neu";
    f.addEventListener("input", function () { if (KL_MELD) { KL_MELD = null; klMalen(); } });
    f.addEventListener("focus", function () { setTimeout(function () { if (f.isConnected) f.scrollIntoView({ block: "nearest" }); }, 350); });
    f.addEventListener("keydown", function (e) {
      e.stopPropagation();
      if (e.key === "Escape") klBlatt(false); else if (e.key === "Enter") klAnlegen(); else return;
      e.preventDefault();
    });
  }
  function klFokus(ziel) {
    if (!KLB) return;
    var z = KLB.frage.querySelector("button") || KLB.el.querySelector(ziel || "[aria-current]") || KLB.el.querySelector(".ts-kl-raster button");
    if (z) z.focus({ preventScroll: !ziel });
    if (z && ziel) z.scrollIntoView({ block: "nearest" });
  }

  function klAnlegen() {
    var n = klKennung(KLB.feld.value);
    if (!n) { KL_MELD = { wo: "wahl", text: kw("f-name") }; klMalen(); KLB.feld.focus(); return; }
    var da = KLASSE.liste().filter(function (x) { return x.id === n.id; })[0];
    KLB.feld.value = ""; KLB.feld.blur();
    klGeh(da ? { id: da.id, name: da.name, pdf: klPdfFrage() } : { neu: 1, id: n.id, name: n.name, pdf: klPdfFrage() });
  }
  function klPdfFrage() { return KL_FRAGE && KL_FRAGE.art === "pdf" ? 1 : 0; }

  // Alles ausser dem Feld neu, wenn sich etwas geaendert hat. Der Fokus bleibt auf
  // dem Knopf, auf dem er stand (`data-t`).
  function klMalen() {
    if (!KLB) return;
    var s = KLASSE.stand(), hier = folieHier() + 1;
    // Inzwischen eine andere Klasse: Die Frage von vorhin gilt nicht mehr.
    if (KLB.nr !== KL.nr) { KLB.nr = KL.nr; KL_MELD = null; if (!klPdfFrage()) KL_FRAGE = null; }
    if (s.z === "laedt") s = Object.assign(s, KLB.zuletzt ? { z: KLB.zuletzt } : {}); else KLB.zuletzt = s.z;
    var bild = JSON.stringify([s, KLASSE.liste(), KL_FRAGE && Object.assign({}, KL_FRAGE, { text: 0 }), KL_MELD,
      KL_RUHT, hier, s.offen, KLASSE.entwuerfe()]);
    if (bild === KLB.bild) return;
    KLB.bild = bild;
    var a = document.activeElement, war = KLB.el.contains(a) && a.dataset.t, rollt = KLB.el.scrollTop;
    KLB.el.toggleAttribute("data-ruht", KL_RUHT);
    ["oben", "wahl", "frage", "pdf", "mehr"].forEach(function (n) { if (KLB[n]) KLB[n].textContent = ""; });
    if (KLB.oben) klOben(KLB.oben, s);
    if (KLB.wahl) klRaster(KLB.wahl, 99);
    if (KL_FRAGE && KL_FRAGE.art !== "pdf") klFrageMalen(KLB.frage);
    klMelden(KLB.frage, "wahl"); if (!KLB.mehr) klMelden(KLB.frage, "mehr");
    if (KLB.pdf) klPdfMalen(KLB.pdf, s, hier);
    if (KLB.mehr) klMehrMalen(KLB.mehr, s);
    if (war) {
      var z = [].filter.call(KLB.el.querySelectorAll("[data-t]"), function (x) { return x.dataset.t === war; })[0];
      if (z) z.focus({ preventScroll: true });
    }
    KLB.el.scrollTop = rollt;
  }
  function klMelden(wohin, wo) {
    if (!KL_MELD || KL_MELD.wo !== wo) return;
    var p = bau("p", "ts-kl-meld", wohin);
    p.setAttribute("role", "status");
    p.textContent = KL_MELD.text;
  }
  // Ein Satz und seine Knoepfe: [[Wort, Tat], …].
  function klSatzMit(wohin, satz, knoepfe, warn) {
    var d = bau("div", "ts-kl-satz", wohin);
    if (warn) wzBild(d, "warn");
    var p = bau("p", "", d);
    p.textContent = satz;
    if (warn) p.setAttribute("role", "alert");
    if (knoepfe) knoepfe.forEach(function (k) { knopfBauen(d, "", k[0], k[1]).dataset.t = k[2] || k[0]; });
    return d;
  }
  // Was sich nicht zuruecknehmen laesst, fragt im Blatt nach.
  function klFragt(id, name, tun, satz) {
    return [name, function () { frage(satz || kw("confirm"), name, tun); }, id];
  }

  // Oben genau eine Lage: der eine Fehler oder wo es liegt.
  function klOben(o, s) {
    var name = s.z === "fest" ? s.name : s.z === "fragt" ? kw("ask") : kw("no-class"), app = s.app;
    if (klUngesichert(s)) klSatzMit(o, klSatz(s.ablage), app ? null : [[kw("save"), klDatei]], 1);
    else if (s.konflikt) klSatzMit(o, kw("f-konflikt"), [[kw("noted"), function () { KLASSE.bestaetige("konflikt"); }]], 1);
    else {
      var p = bau("p", "ts-kl-stand", o);
      bau("b", "", p).textContent = name;
      if (s.zeit && s.z !== "fragt") p.appendChild(document.createTextNode(" \u00b7 " + kw("saved") + " "
        + new Date(s.zeit).toLocaleTimeString([], { hour: "numeric", minute: "2-digit" })));
      if (app && /\//.test(s.ort)) bau("p", "ts-sp-zusatz", o).textContent = kw("elsewhere", s.ort);
      if (!app) bau("p", "ts-sp-zusatz", o).textContent = kw("lasting");
    }
    if (s.spaet) bau("p", "ts-sp-zusatz", o).textContent = kw("late");
    if (s.weg) klSatzMit(o, kw("gone", name), [[kw("undo"), function () { klTu("mehr", KLASSE.zurueck()); }]]);
    KLASSE.entwuerfe().slice(0, 5).forEach(function (e) {
      var k = [klFragt("e:" + e.ep, kw("drop"), function () { klTu("wahl", KLASSE.entwurf(e.ep, { weg: 1 })); })];
      if (s.z === "fest") k.unshift([kw("to-class", s.name), function () { klTu("wahl", KLASSE.entwurf(e.ep)); }, "zu:" + e.ep]);
      klSatzMit(o, klEntwurfSatz(e), k);
    });
  }

  function klFrageMalen(o) {
    var f = KL_FRAGE, z = f.z, weg = [kw("cancel"), function () { KL_FRAGE = null; klMalen(); }];
    var mit = function (m) { return function () { klGeh(Object.assign({}, z, { mit: m })); }; };
    if (f.art === "wechsel") {
      var fest = KLASSE.stand().z === "fest";
      klSatzMit(o, kw(fest ? "new-work" : "there", KLASSE.stand().name), [
        [fest ? z.id ? kw("take", z.name) : kw("take-along") : kw("keep"), mit(true)],
        [fest || !z.neu ? kw("only-switch") : kw("empty"), mit(false)], weg]);
    } else if (f.art === "kaputt") {
      klSatzMit(o, klSatz(f.fehler, z.name) + " " + kw("aside"), [
        [kw("fresh"), function () { klGeh(Object.assign({}, z, { beiseite: 1, mit: false })); }], weg], 1);
    } else if (f.art === "datei") {
      klSatzMit(o, f.frage.frage === "titel" ? kw("foreign", f.frage.titel)
        : f.frage.fehler ? klSatz(f.frage.fehler, f.frage.klasse || kw("no-class"))
        : kw("has", f.frage.klasse || kw("no-class")) + " " + klWieviel(f.frage.striche, 0) + ".",
        [[f.frage.frage === "titel" ? kw("anyway") : kw("replace"), function () {
          var wie = Object.assign({}, f.wie); wie[f.frage.frage] = 1;
          klLies(f.text, wie);
        }], weg]);
    }
  }

  // ── Die Stunde als PDF ──
  function klStunde() {
    var s = KLASSE.stand();
    if (s.z === "fragt") { klFrage({ art: "pdf" }); return; }
    if (s.pdf && s.pdf.laeuft) return;
    KL_FRAGE = KL_MELD = null;
    klMalen();
    // Nicht ueber `klTu`: Es dauert, und solange soll man alles andere tun koennen.
    KLASSE.pdf().then(function (a) {
      // Was die App selbst meldet, steht schon in `stand().pdf`.
      var p = KLASSE.stand().pdf;
      if (a && a.fehler && a.fehler !== "laeuft" && !(p && p.fehler === a.fehler)) KL_MELD = { wo: "pdf", text: klSatz(a.fehler) };
      klMalen();
    });
    klMalen();
  }
  function klPdfMalen(o, s, hier) {
    var p = s.pdf;
    if (klPdfFrage()) {
      bau("p", "ts-kl-titel", o).textContent = kw("pdf-for");
      klRaster(o, 99, { pdf: 1 });
      return;
    }
    // Ein iPad an einer aelteren App: Es kann weder drucken noch darum bitten.
    if (!s.app && FORM_APP) { klSatzMit(o, kw("onmac")); return; }
    // Erst der Umfang, dann die Tat. Wer zu frueh abgeschnitten hat, kommt zurueck;
    // steht er weiter vorn als die Grenze, geht auch „nur bis hier“.
    var ganz = !s.bis || s.bis.nr >= SLIDES.length, n = ganz ? hier : s.bis.nr;
    function bis(i) { return function () { klTu("pdf", KLASSE.bis(KLASSE.schluessel(i - 1))); }; }
    var l = [[gross(kw("all")), bis(SLIDES.length), function () { return ganz; }],
             [gross(kw("until", n)), bis(n), function () { return !ganz; }]];
    if (n !== hier) l.push([gross(kw("until-here", hier)), bis(hier), function () { return false; }]);
    [].forEach.call(blattSeg(o, kw("pdf"), l).children, function (k, i) { k.dataset.t = ["alle", "bis", "hier"][i]; });
    var los = knopfBauen(o, "pdf", s.app ? kw("make") : kw("print"), klStunde, "ts-sp-kn ts-kl-druck");
    los.dataset.t = "pdf";
    los.disabled = !!(p && p.laeuft);
    for (n in DA_DEF) if (daVoll(ST.dok.sammlungen[n]) && !saLage(n).gezeigt && DA.some(function (el) {
      return el.dataset.daName === n && (!s.bis || SLIDES.indexOf(el.closest(".ts-slide")) < s.bis.nr);
    })) bau("p", "ts-sp-zusatz", o).textContent = nw("hidden", n);
    if (!s.app) knopfBauen(o, "", kw("command"), klBefehl).dataset.t = "befehl";
    if (p && p.laeuft) klSatzMit(o, kw("setting")).setAttribute("role", "status");
    else if (p && p.ok) {
      var mac = !navigator.maxTouchPoints;
      klSatzMit(o, kw("done", p.name) + (p.warnung ? "\n" + p.warnung : ""), !mac ? null : [
        [kw("reveal"), function () { klTu("pdf", KLASSE.zeige()); }], [kw("share"), function () { klTu("pdf", KLASSE.teile()); }]]);
    } else if (p && p.fehler) klSatzMit(o, p.text || kw("f-pdf"), null, 1);
    if (p && p.lang && !p.laeuft) {
      var d = bau("details", "", o);
      bau("summary", "", d).textContent = kw("details");
      bau("pre", "", d).textContent = p.lang;
    }
    klMelden(o, "pdf");
  }

  // ── „Mehr“ im Blatt ──
  function klMehrMalen(o, s) {
    var offen = KLASSE.offen(), touch = navigator.maxTouchPoints > 0;
    if (offen.some(function (x) { return x.art !== "anzahl"; })) bau("p", "ts-kl-titel", o).textContent = kw("orphans");
    offen.forEach(function (x) {
      if (x.art === "anzahl") {
        klSatzMit(o, kw("count", x.titel).replace(/#(?=[^#]*$)/, gleiche(x.id.slice(7))) + " " + kw("recount"), [
          [kw("look"), function () {
            goto(STEPS.findIndex(function (st) { return st.slide === x.nr - 1; }), true);
          }, "sieh:" + x.id],
          [kw("yes"), function () { klTu("mehr", KLASSE.bestaetige(x.id)); }, "ja:" + x.id]]);
        return;
      }
      var tun = [klFragt("w:" + x.id, kw("drop"), function () { klTu("mehr", KLASSE.verwerfen(x.id)); })], f = KLASSE.schluessel(folieHier());
      if (KLASSE.passt(x, f)) tun.unshift([kw("assign"), function () { klTu("mehr", KLASSE.zuweisen(x.id, f)); }, "an:" + x.id]);
      // An der alten Stelle steht meist dieselbe Folie, nur anders benannt.
      if (x.nr && x.nr <= SLIDES.length && x.nr - 1 !== folieHier()) tun.unshift([kw("look") + " (" + x.nr + ")", function () {
        goto(STEPS.findIndex(function (st) { return st.slide === x.nr - 1; }), true);
      }, "sieh:" + x.id]);
      klSatzMit(o, (x.titel ? kw("was", x.titel) + (x.nr ? " (" + x.nr + ")" : "") + ": " : "")
        + (x.art === "folie" ? [x.striche ? klWieviel(x.striche, 0) : "", x.tafeln ? wort(x.tafeln > 1 ? "boardsMore" : "boardMore", x.tafeln > 1 ? "+ {} boards" : "+ 1 board").replace("{}", x.tafeln) : ""].filter(Boolean).join(" ").replace(/^\+ /, "")
        : (x.art === "text" || x.art === "luecke" ? "" : x.art === "werte" ? x.name + ": " : kw("earlier") + ": ") + "\u201e" + klKurz(x.t) + "\u201c"), tun);
    });
    if (s.app && touch) bau("p", "ts-sp-zusatz", o).textContent = kw("files-mac");
    else {
      var r = bau("div", "ts-kl-reihe", o);
      if (!s.app) knopfBauen(r, "", kw("save"), klDatei).dataset.t = "sichern";
      // Nach einem PDF zeigte derselbe Griff das PDF.
      else if (s.z === "fest" && !(s.pdf && s.pdf.ok)) knopfBauen(r, "", kw("reveal-file"), function () { klTu("mehr", KLASSE.zeige()); }).dataset.t = "zeige";
      knopfBauen(r, "", kw("load"), klOeffnen).dataset.t = "laden";
    }
    if (s.z !== "fragt" && klHatInhalt()) {
      var l = klFragt("leeren", s.z === "fest" ? kw("clear", s.name) : kw("clear-all"), function () { klTu("mehr", KLASSE.leeren()); },
        s.z === "fest" ? kw("clear-sure", s.name) : "");
      knopfBauen(o, "leer", l[0], l[1]).dataset.t = "leeren";
    }
    klMelden(o, "mehr");
  }
  function klKurz(t) { t = String(t || "").replace(/\s+/g, " ").trim(); return t.length > 60 ? t.slice(0, 58) + " \u2026" : t; }

  // ── Dateien ──
  function klDatei() {
    KLASSE.sichern().then(function (a) { KL_MELD = { wo: "mehr", text: kw("written", a.name) }; klMalen(); });
  }
  function klOeffnen() {
    var f = document.createElement("input");
    f.type = "file"; f.accept = ".json,application/json";
    f.addEventListener("change", function () { if (f.files[0]) f.files[0].text().then(function (t) { klLies(t, {}); }); });
    f.click();
    KLB.datei = f;                    // haelt es am Leben, bis gewaehlt ist
  }
  function klLies(text, wie) {
    klTu("mehr", KLASSE.laden(text, wie), function (a) {
      if (a.frage) { klFrage({ art: "datei", frage: a, text: text, wie: wie }); return; }
      if (a.ok) KL_MELD = { wo: "mehr", text: a.entwurf ? kw("loaded-draft") : kw("loaded") };
    });
  }
  // Die Datei und dazu der Befehl, der aus der Quelle das PDF setzt. Gelesen wird
  // sie mit `cat`: Typst sieht nur in seinen eigenen Ordner. In einfachen
  // Anfuehrungszeichen bleibt fuer die Shell jedes Zeichen, was es ist.
  function klBefehl() {
    var s = KLASSE.stand(), q = function (t) { return "'" + t.replace(/'/g, "'\\''") + "'"; };
    if (JSON.stringify(dokAbschrift(ST)).length > 700000) { KL_MELD = { wo: "pdf", text: kw("f-befehl") }; klMalen(); return; }
    KLASSE.sichern().then(function (a) {
      var ordner = location.protocol === "file:" ? decodeURIComponent(location.pathname).replace(/[^/]*$/, "") : "";
      var pdf = [s.z === "fest" ? s.name : "", TITEL, s.tag || heute()].filter(Boolean).join(" \u2013 ").replace(/[\/:]/g, "-") + ".pdf";
      return klKopieren("typst compile " + q(ordner + dateiName().replace(/\.html?$/i, "") + ".typ") + " " + q(pdf)
        + " --input typstage-annotations=\"$(cat ~/Downloads/" + q(a.name) + ")\"");
    }).then(function () { return kw("copied"); }, function () { return kw("f-kopie"); }).then(function (t) {
      KL_MELD = { wo: "pdf", text: t }; klMalen();
    });
  }
  function klKopieren(t) {
    return (navigator.clipboard ? navigator.clipboard.writeText(t) : Promise.reject()).catch(function () {
      var f = bau("textarea", "", document.body);
      f.value = t; f.select();
      var gut = document.execCommand("copy");
      f.remove();
      if (!gut) throw new Error("copy");
    });
  }

  // ── Was der Kern meldet ──
  var KL_KARTE_WAR = false, KL_HINT = "";
  var KL_SPAETER = 0;
  KLASSE.horch(function sag(s) {
    if (ROLLE !== "speaker") {
      // Ohne Pult sagt es die Buehne, einmal je Lage.
      // Von der Ablage nur, wenn hier etwas steht, das verloren ginge. Solange
      // nichts da ist, sieht sie wieder nach: Ein zweiter Fehler meldet sich nicht.
      var offen = s.z !== "fragt" && klUngesichert(s), lage = s.z === "fragt" ? "f" + s.nr : offen && klHatInhalt() ? s.ablage : "";
      clearTimeout(KL_SPAETER);
      if (offen && !lage) KL_SPAETER = setTimeout(function () { sag(KLASSE.stand()); }, 3000);
      if (lage && lage !== KL_HINT) setTimeout(function () {
        if (!partner() && KL_HINT === lage) hint(s.z === "fragt" ? kw("ask") + "  \u21e7K" : klSatz(s.ablage));
      }, 3000);
      KL_HINT = lage;
      if (KLB && partner()) klBlatt(false);
      klMalen();
      return;
    }
    if (!gebaut) return;
    var p = JSON.stringify(s.pdf);
    if (KL_PDF_ALT !== null && p !== KL_PDF_ALT && s.pdf && !s.pdf.laeuft && !KLB) {
      KL_PDF_BIS = Date.now() + 6000;
      setTimeout(function () { schildMalen(KLASSE.stand()); }, 6050);
    }
    KL_PDF_ALT = p;
    schildMalen(s);
    klMalen();
    var da = karteDa();
    if (da !== KL_KARTE_WAR) { KL_KARTE_WAR = da; fit(); }
    else if (da) karteMalen();
  });

  function sprecherAufbau() {
    if (ROLLE !== "speaker" || !SPRECHERBOX) return;

    // Die eigene App bringt Pfeile mit. Zurueck und Weiter wuerden sich dort
    // verdoppeln; ihre Plaetze bleiben leer.
    if (FORM_APP) SPRECHERBOX.dataset.app = "1";
    SPRECHERBOX.addEventListener("keydown", knopfTasten);
    ELN.k = {};
    LEIB = bau("div", "ts-sp-leib", SPRECHERBOX);
    kopfBauen();

    // Nach einem echten Klick gibt der Knopf den Fokus wieder her: Die Leertaste
    // blaettert, und in Safari landete der erste Klick sonst auf dem Knopf von eben.
    // Mit der Tastatur ausgeloest (`detail` 0) bleibt der Fokus stehen.
    SPRECHERBOX.addEventListener("click", function (ev) {
      var a = document.activeElement;
      if (!ev.detail || !a || !SPRECHERBOX.contains(a)) return;
      if (a.tagName === "BUTTON" || a === ELN.material) a.blur();
    }, true);

    ELN.buehne = bau("div", "ts-sp-buehne", LEIB);
    PLATZ = bau("div", "ts-sp-platz", ELN.buehne);
    zeileBauen();

    ELN.vorMarke = bau("div", "ts-sp-vormarke", LEIB);
    ELN.vorMarke.textContent = pw("next");
    ELN.vorBild = bau("div", "ts-sp-vorbild", LEIB);
    ELN.info = bau("div", "ts-sp-info", LEIB);

    var nk = ELN.notizKasten = bau("div", "ts-sp-notizkasten", LEIB);
    bau("div", "ts-sp-marke", nk).textContent = gross(wort("note", "note"));
    platzKnopf(nk, "loesung", "schloss", wort("solution", "Solution"), wort("solution", "Solution") + "  (\u21e7S)", function () { loesungUm(); });
    platzKnopf(nk, "kleiner", "am", "", (TB_WORTE.smaller || "smaller text") + "  (-)", function () { notizGroesse(-2); }, 1);
    platzKnopf(nk, "groesser", "ap", "", (TB_WORTE.bigger || "larger text") + "  (+)", function () { notizGroesse(2); }, 1);
    platzKnopf(nk, "auge", "auge", "", wort("coverAll", "cover note and solution"), function () { zudecken(); });
    platzKnopf(nk, "gross", "gross", "", wort("noteLarge", "enlarge note"), function () { GROSS = !GROSS; MAT_GROSS = false; fit(); });
    ELN.notiz = bau("div", "ts-sp-notiz", nk);
    ELN.notiz.addEventListener("scroll", notizStand);
    // Ein Tipp auf eine Zeile zeigt sie ganz; noch einmal, und es gilt wieder der
    // Schritt der Folie.
    ELN.notiz.addEventListener("click", function (e) {
      var z = e.target.closest && e.target.closest(".ts-nz-zeile");
      if (!z) return;
      GUCK = GUCK === +z.dataset.i ? null : +z.dataset.i;
      seiteLegen();
    });
    // Was statt der Notiz dasteht, wenn sie zugedeckt ist.
    var decke = bau("div", "ts-sp-decke", nk);
    wzBild(decke, "auge");
    ELN.deckeWort = bau("b", "", decke);
    ELN.deckeSatz = bau("span", "", decke);
    ELN.deckeAuf = bau("button", "ts-sp-kn", decke);
    ELN.deckeAuf.type = "button";
    deckeSagen();
    ELN.deckeAuf.addEventListener("click", function () { zudecken(false); });

    // Die Karte der Musterloesung. Ihr Inhalt entsteht erst beim Aufklappen.
    var lk = ELN.loesung = bau("div", "ts-sp-loesung", LEIB);
    lk.hidden = true;
    lk.setAttribute("role", "region");
    lk.setAttribute("aria-label", wort("solution", "Solution"));
    bau("span", "ts-sp-zusatz", lk).textContent = wort("onlyHere", "visible only here");
    // Wer in ein Textfeld schreibt, darf Notiz und Loesung bedienen, ohne dass
    // das Feld zugeht: Der Klick nimmt ihm den Fokus nicht.
    [nk, lk].forEach(function (k) {
      k.addEventListener("mousedown", function (e) { if (TB_OFFEN) e.preventDefault(); });
    });
    ELN.loesungLeib = bau("div", "ts-sp-lsgleib", lk);
    ELN.loesungLeib.addEventListener("scroll", function () { mehrZeigen(ELN.loesungLeib, lk); });
    ELN.karte = bau("div", "ts-kl-karte", LEIB);
    ELN.karte.hidden = true;
    ELN.karte.setAttribute("role", "region");
    ELN.karte.setAttribute("aria-label", kw("ask"));
    ELN.material = bau("div", "ts-sp-material", LEIB);
    ELN.material.dataset.wort = gross(wort("note", "note"));
    ELN.material.hidden = true;
    ELN.material.setAttribute("role", "button");
    ELN.material.tabIndex = 0;
    ELN.material.addEventListener("click", function () { MAT_GROSS = !MAT_GROSS; fit(); });
    ELN.material.addEventListener("keydown", function (e) {
      if ((e.key !== "Enter" && e.key !== " ") || kuerzel(e)) return;
      if (!e.repeat) { MAT_GROSS = !MAT_GROSS; fit(); }
      e.preventDefault(); e.stopPropagation();
    });
    // Offen bleibt nichts, wenn das Fenster den Fokus verliert.
    addEventListener("blur", function () { setTimeout(loesungBeimWechsel, 0); });
    document.addEventListener("visibilitychange", loesungBeimWechsel);

    // Ob ueberhaupt eine Folie eine Notiz hat, entscheidet sich einmal je Deck.
    if (!SLIDES.some(function (f, i) { return notiz(i) || PULT_ROH[i].notiz; })) LEIB.dataset.notiz = "keine";
    ELN.teiler = teilerBauen();
    leisteBauen();
    blattBauen();
    if (DA.length) saBauen();

    // Der Ton gehoert auf die Buehne.
    document.querySelectorAll("video,audio").forEach(function (v) { v.muted = true; });

    tasten();
    zeichnen();
    festZiehen();
    farbeSetzen(0);
    modusSetzen("stift");
    standErinnern();
    gebaut = 1;
    document.documentElement.dataset.tsFertig = "1";

    // Blaettert die Buehne von sich aus, laeuft die Stunde.
    var fern = null;
    horch("schritt", function (d) {
      if (d.sitzung !== undefined) { stundeAbgleich(d); return; }   // a greeting, not a step
      if (fern !== null && fern !== d.n) uhrAn();
      fern = d.n;
    });

    setInterval(sprecherUhr, 250);
    fit();
    sprecherStand();
    sprecherUhr();
    uhrZeigen();
    // `shortcuts: true` im Deck: alle Tasten gleich zu Beginn.
    if (SPV.shortcuts === true) blattOeffnen("tasten");
  }

  // Pen or pointer. Everything that hangs off it is one attribute on the
  // root element, so the look follows without a second place to keep in
  // step: in pointer mode the colour swatches step back, and an embed that
  // mirrors itself gets the pointer locally (see the style sheet).
  function modusSetzen(m) {
    MODUS = /^(zeiger|radier|marker)$/.test(m) ? m : "stift";
    if (STAERKE[MODUS]) MALWERK = MODUS;
    document.documentElement.dataset.tsModus = MODUS;
    // A half-drawn stroke and a held press must not survive the switch.
    MALT = 0; ZEIGT = 0; RADIERT = 0; LETZT = null; OFFEN = null; GESETZT = 0;
    // Und der Punkt auch nicht: er gehoert zum Zeigermodus, und wer zum
    // Stift greift, zeigt nicht mehr.
    if (MODUS !== "zeiger" && (PUNKT_AN || partner())) zeigerSenden({ t: "weg" });
    if (ELN.k) { farbeSetzen(FARBE); leisteMalen(); }
    // Die Meldung stand frueher in `modusUm` und damit nur am Tastenweg:
    // gemessen sagte `m` "nichts zu zeigen", der Knopf daneben schwieg. Sie
    // steht jetzt hier, wo beide Wege durchkommen -- und sie ist nur noch
    // dann wahr, wenn ein Deck den Punkt abbestellt hat (`room: (pointer:
    // false)`) UND auf dieser Folie kein Rahmen liegt. Mit Punkt gibt es auf
    // jeder Folie etwas zu zeigen.
    if (MODUS === "zeiger" && PUNKT_AUS && current >= 0 && STEPS[current]) {
      var f = SLIDES[STEPS[current].slide];
      if (f && !f.querySelector("iframe")) {
        hint(wort("pointerNone", "nothing to point at on this slide"));
      }
    }
  }
  // Knopf und Taste tun dasselbe: beide gehen durch `modusSetzen`, und dort
  // steht auch die Meldung. Vorher hing sie an dieser Stelle und damit nur
  // an der Taste.
  function modusUm() {
    modusSetzen(MODUS === "stift" ? "zeiger" : "stift");
  }

  function markerUm() { modusSetzen(MODUS === "marker" ? "stift" : "marker"); }

  function farbeSetzen(i) {
    FARBE = i % farben().length;
    leisteMalen();
  }

  // `+` und `-` verschieben die Groesse, die `notizMalen` von selbst findet.
  function notizGroesse(d) {
    LUPE_DELTA = Math.max(-10, Math.min(30, LUPE_DELTA + d));
    seiteLegen(); standMerken();
  }
  // A line that is simply cut off at the bottom edge reads as if the note
  // had ended. Hence a gradient and an arrow as soon as more is coming, and
  // two keys for scrolling: during the talk the hands are not on the mouse.
  function notizStand() {
    if (ELN.notiz && ELN.notizKasten) mehrZeigen(ELN.notiz, ELN.notizKasten);
  }
  // Der Pfeil unten rechts an `kasten`, solange in `n` noch etwas kommt. Einmal
  // zu lang, bleibt rechts eine Spalte frei, damit er auf keinem Wort liegt.
  function mehrZeigen(n, kasten) {
    var tief = n.scrollHeight - n.clientHeight, breit = n.scrollWidth - n.clientWidth;
    if (tief > 4) kasten.dataset.lang = "1"; else delete kasten.dataset.lang;
    if (tief - n.scrollTop > 4) kasten.dataset.mehr = "\u2193";
    else if (breit - n.scrollLeft > 4) kasten.dataset.mehr = "\u2192";
    else delete kasten.dataset.mehr;
  }

  // ── Die Notiz ─────────────────────────────────────────────────────────────
  //
  //   GUCK        die Zeile, die jemand angetippt hat, sonst null
  //   GROSS       Notiz gross, Folie klein
  //   MAT_GROSS   das Material liegt gross ueber der Notizspalte
  //   ZU          Notiz, Material und Loesung sind zugedeckt
  //   LSG_AUF     die Karte ist offen. Steht nur hier: Sie wird weder
  //               gespeichert noch gesendet.
  //   LSG_FELD    das zuletzt angetippte Feld, seine Loesung steht vorn
  //
  // Keiner dieser Zustaende ueberlebt ein Neuladen.
  var GUCK = null, GROSS = false, MAT_GROSS = false, ZU = false;
  var LSG_AUF = false, LSG_FELD = "";
  // Was gerade gemalt ist, damit ein Fensterzug nicht je Bild neu misst.
  var NOTIZ_BILD = "", LSG_BILD = "", MAT_BILD = "";

  function folieHier() { return (STEPS[current] || STEPS[0] || { slide: 0 }).slide; }
  function schrittHier() { return (STEPS[current] || { step: 1 }).step; }
  function loesungDa(i) { return !!(PULT_ROH[i] && PULT_ROH[i].loesung.length && loesungen(i).length); }

  function passt(e) { return e.scrollHeight <= e.clientHeight + 1 && e.scrollWidth <= e.clientWidth + 1; }

  // Eine Abbildung auf ein Mass bringen. Typst schreibt Punkte an das SVG, und
  // ein Bild bringt seine eigene Groesse mit.
  function abbildungMass(el, b, h) {
    var s = el.matches("svg,img") ? el : el.querySelector("svg,img");
    if (!s) return;
    var rest = el.textContent.trim() && el.querySelector("figcaption") ? 28 : 0;
    var vb = (s.getAttribute("viewBox") || "").split(/[ ,]+/);
    var sb = +vb[2] || s.naturalWidth || parseFloat(s.getAttribute("width")) || 0;
    var sh = +vb[3] || s.naturalHeight || parseFloat(s.getAttribute("height")) || 0;
    if (!sb || !sh) {
      // Noch nicht geladen: dann noch einmal, wenn die Masse da sind.
      if (s.tagName === "IMG") s.addEventListener("load", function () { abbildungMass(el, b, h); }, { once: true });
      return;
    }
    var k = Math.min(b / sb, Math.max(20, h - rest) / sh);
    s.style.width = Math.max(1, sb * k) + "px";
    s.style.height = Math.max(1, sh * k) + "px";
  }
  function papier(teil, wohin) {
    var p = bau("div", "ts-sp-papier", wohin);
    p.appendChild(teilBauen(teil));
    return p;
  }

  // ── Die Notizzeilen ───────────────────────────────────────────────────────
  //
  // Drei Stufen, die erste passende gilt:
  //
  //   ganz    alle Zeilen ungekuerzt; jetzt 30 bis 24 px, die uebrigen 4 px
  //           kleiner und nie unter 20. Ohne Schritte alles gleich, 30 bis 22.
  //   lupe    der Teil zum Schritt ganz (28 bis 24), die uebrigen zwei- oder einzeilig;
  //           bleibt Platz, wird die naechste Zeile wieder ganz.
  //   rollt   der Rest. Der Teil zum Schritt wird herangerollt.
  //
  // `+` und `-` verschieben das Ergebnis um `LUPE_DELTA`. Gesucht wird ohne
  // sie: Sonst waehlte die Suche nach `+` einfach die naechstkleinere Stufe,
  // und auf dem Schirm geschaehe nichts.
  function notizMalen(mitStoff) {
    var n = ELN.notiz, i = folieHier(), m = notizModell(i), z = m.zeilen, schritt = schrittHier();
    var mitS = z.some(function (t) { return t.at != null; });
    var bild = [i, mitS ? schritt : 0, GUCK, LUPE_DELTA, mitStoff, n.clientWidth, n.clientHeight].join();
    if (bild === NOTIZ_BILD) return;
    NOTIZ_BILD = bild;
    n.textContent = "";
    delete ELN.notizKasten.dataset.lang; delete n.dataset.eng;
    n.toggleAttribute("data-schritte", mitS);
    var teile = mitStoff ? m.teile : z;
    n.toggleAttribute("data-leer", !teile.length);
    if (!teile.length) {
      n.textContent = W.noNote || "no note";
      n.dataset.art = "leer";
      notizStand();
      return;
    }

    var jetzt = GUCK != null && z[GUCK] ? [z[GUCK]]
              : mitS ? z.filter(function (t) { return t.at === schritt; }) : [];
    var kn = [], kasten = null, vorigerAt = null;
    function malen() {
      n.textContent = ""; kn = []; kasten = null; vorigerAt = null;
      teile.forEach(function (t) {
        if (t.art !== "zeile") {
          kasten = null;
          var g = t.art === "bild" ? papier(t, n) : bau("div", "ts-sp-tabelle", n);
          if (t.art !== "bild") g.appendChild(teilBauen(t));
          else abbildungMass(g.firstChild, Math.min(360, n.clientWidth - 40), 260);
          return;
        }
        var j = jetzt.indexOf(t) >= 0;
        if (j && !kasten) kasten = bau("div", "ts-nz-jetzt", n);
        if (!j) kasten = null;
        var d = bau("div", "ts-nz-zeile", j ? kasten : n);
        d.dataset.lage = j ? "jetzt" : !jetzt.length ? ""
          : mitS && t.at != null && t.at < schritt ? "vorbei" : "spaeter";
        if (t.tief) d.style.marginLeft = t.tief * 1.1 + "em";
        if (t.nr) bau("span", "ts-nz-nr", d).textContent = t.nr + ". ";
        d.appendChild(teilBauen(t));
        if (t.at != null && t.at !== vorigerAt) bau("span", "ts-nz-schritt", d).textContent = t.at;
        vorigerAt = t.at;
        d.dataset.i = z.indexOf(t);
        kn.push(d);
      });
    }
    function groesse(gj, gr, kurz) {
      kn.forEach(function (d) {
        var j = d.dataset.lage === "jetzt";
        d.style.fontSize = Math.max(14, (j ? gj : gr) + LUPE_DELTA) + "px";
        if (kurz && !j) d.dataset.kurz = kurz; else delete d.dataset.kurz;
      });
      return passt(n);
    }
    malen();
    // In einer schmalen Spalte ist 30 px kein Text mehr, sondern ein Plakat.
    var eng = n.clientWidth < 400 ? 5 : 0;
    var d0 = LUPE_DELTA, art = "", kurz = 1, gj, gr;
    LUPE_DELTA = 0;
    for (gj = 30 - eng; gj >= (jetzt.length ? 24 : 22) - eng; gj--) {
      gr = jetzt.length ? Math.max(20 - eng, gj - 4) : gj;
      if (groesse(gj, gr, false)) { art = "ganz"; break; }
    }
    if (!art && z.length) {
      if (!jetzt.length) { jetzt = [z[0]]; malen(); }
      // Von den uebrigen zwei Zeilen, wo Platz ist, sonst eine.
      for (kurz = 2; kurz && !art; kurz -= !art) for (gj = 28 - eng; gj >= 24 - eng; gj--) {
        gr = Math.max(20 - eng, gj - 6);
        if (groesse(gj, gr, kurz)) { art = "lupe"; break; }
      }
    }
    if (!art) {
      gj = 24 - eng; gr = 20 - eng; n.dataset.eng = "1";
      if (groesse(gj, gr, kurz = 1)) art = "lupe"; else { art = "rollt"; delete n.dataset.eng; }
    }
    LUPE_DELTA = d0;
    if (d0) {
      var ok = groesse(gj, gr, art !== "ganz" && kurz);
      if (!ok && art !== "rollt") {
        if (!jetzt.length && z.length) { jetzt = [z[0]]; malen(); }
        art = "lupe"; ok = groesse(gj, gr, 1);
      }
      if (!ok) art = "rollt";
    }
    if (art === "lupe") {
      var ks = n.querySelector(".ts-nz-jetzt"), nach = ks && ks.nextElementSibling;
      if (nach && nach.dataset.kurz) {
        var war = nach.dataset.kurz;
        delete nach.dataset.kurz;
        if (!passt(n)) nach.dataset.kurz = war;
      }
    }
    NOTIZ_PX = Math.max(14, gj + d0);
    n.dataset.art = art;
    if (art !== "rollt") n.scrollTop = 0; else heranrollen(n);
    notizStand();
  }
  // Der Teil zum Schritt nach oben. Er beginnt auf der Kante seiner Zeile, sonst
  // stuende darueber eine halbe.
  function heranrollen(n) {
    var j = n.querySelector(".ts-nz-jetzt");
    var y = j && j.previousElementSibling ? Math.round(j.getBoundingClientRect().top - n.getBoundingClientRect().top + n.scrollTop) - 2 : 0;
    // Laesst sich nicht so weit rollen, bliebe oben eine halbe Zeile: Dann kommt unten
    // Luft dazu. Steht der Teil auch ohne Rollen ganz da, dann lieber von oben.
    var fehlt = y - (n.scrollHeight - n.clientHeight);
    if (fehlt > 0 && y + j.offsetHeight < n.clientHeight) y = 0;
    else if (fehlt > 0) n.lastElementChild.style.paddingBottom = fehlt + 8 + "px";
    n.scrollTop = y;
  }
  // ↑ ↓ rechts: die naechste Zeile vergroessern statt zu rollen.
  function notizGucken(richtung) {
    var n = notizModell(folieHier()).zeilen.length;
    if (!n || ZU) return;
    if (GUCK == null) {
      // Von der Zeile aus, die schon gross ist.
      var j = ELN.notiz.querySelectorAll(".ts-nz-jetzt .ts-nz-zeile");
      GUCK = j.length ? +j[richtung > 0 ? j.length - 1 : 0].dataset.i + richtung
           : richtung > 0 ? 0 : n - 1;
    } else GUCK += richtung;
    GUCK = Math.max(0, Math.min(n - 1, GUCK));
    notizMalen();
  }

  // ── Material: Tabelle und Abbildung neben dem Text ────────────────────────
  function materialMalen(stoff, folie, b, h, schrift, gross) {
    var m = ELN.material, bild = [folie, b, h, gross].join();
    if (bild === MAT_BILD) return;
    MAT_BILD = bild;
    m.textContent = "";
    if (gross) m.dataset.gross = "1"; else delete m.dataset.gross;
    m.setAttribute("aria-label", gross ? wort("matClose", "tap to close") : wort("matOpen", "enlarge table and figure"));
    var tab = stoff.filter(function (t) { return t.art === "tabelle"; });
    var bilder = stoff.filter(function (t) { return t.art !== "tabelle"; });
    // In einer flachen Kachel nebeneinander, je Art ein Stapel.
    var neben = tab.length && bilder.length && b / h > 1.4;
    if (neben) m.dataset.neben = "1"; else delete m.dataset.neben;
    var links = bau("div", "ts-sp-stapel", m), rechts = neben ? bau("div", "ts-sp-stapel", m) : links;
    var bb = b, tb = b;
    // Was die Tabellen brauchen, bekommen sie, solange jeder Abbildung ein
    // Mindestmass bleibt. Alle tragen dieselbe Schrift. In der kleinen Kachel darf
    // sie unter 14 px fallen: Sie ist dann ein Bild, das man antippt, und gross
    // steht dieselbe Tabelle lesbar da.
    var luecken = (neben ? tab.length : stoff.length) - 1;
    var platz = h - 12 * luecken - (neben ? 0 : bilder.length * Math.min(90, h * 0.35 / bilder.length));
    var kn = tab.map(function (t) {
      var d = bau("div", "ts-sp-tabelle", links);
      d.appendChild(teilBauen(t));
      return d;
    });
    if (neben) {
      // Lesbare Tabellen zuerst, die Abbildung nimmt den Rest, mindestens 106.
      links.style.fontSize = "14px";
      bb = Math.max(106, Math.min(h * 1.1, b - 8 - Math.max.apply(null, kn.map(function (d) { return d.firstChild.offsetWidth; }))));
      tb = b - bb - 8;
    }
    function hoehe() { return kn.reduce(function (s, d) { return s + d.offsetHeight; }, 0); }
    for (var g = schrift; g >= (gross ? 14 : 8); g--) {
      links.style.fontSize = g + "px";
      if (hoehe() <= platz && kn.every(function (d) { return d.firstChild.offsetWidth <= tb; })) break;
    }
    // Passt sie auch so nicht, rollt der Stapel, und der Pfeil sagt es.
    var rest = neben ? h : h - 12 * luecken - Math.min(hoehe(), platz);
    bilder.forEach(function (t) {
      abbildungMass(papier(t, rechts).firstChild, bb - 16,
                    (neben ? (h - 12 * (bilder.length - 1)) : rest) / bilder.length - 16);
    });
    links.style.maxWidth = tb + "px"; links.style.maxHeight = h + "px";
    links.addEventListener("scroll", function () { mehrZeigen(links, m); });
    mehrZeigen(links, m);
    if (gross) bau("div", "ts-sp-zusatz", m).textContent = wort("matClose", "tap to close");
  }

  // ── Die Loesung ───────────────────────────────────────────────────────────
  //
  // Offen haengt sie in `#ts-speaker`, und zu heisst: der Inhalt ist fort und
  // nicht nur versteckt. `folgt` stellt die Karte so hoch wie ihren Inhalt.
  function loesungMalen(i, hoch) {
    var k = ELN.loesung, schritt = schrittHier();
    var bild = [i, schritt, LSG_FELD, k.clientWidth, hoch, LUPE_DELTA].join();
    if (bild === LSG_BILD) return;
    LSG_BILD = bild;
    var leib = ELN.loesungLeib, liste = loesungen(i, LSG_FELD), da = 0;
    leib.textContent = "";
    delete k.dataset.lang;
    liste.forEach(function (l) {
      // Mehrere stehen untereinander, jede unter ihrem Namen.
      if (liste.length > 1) {
        bau("div", "ts-sp-zusatz", leib).textContent = zielName(l.ziel);
      }
      l.teile.forEach(function (t) {
        var d = bau("div", "ts-sp-lsgteil", leib);
        if (t.at === schritt) d.dataset.lage = "jetzt";
        if (t.tief) d.style.marginLeft = t.tief * 1.1 + "em";
        if (t.nr) bau("span", "ts-nz-nr", d).textContent = t.nr + ". ";
        if (t.art === "bild") {
          da = 1;
          abbildungMass(papier(t, d).firstChild, k.clientWidth - 60, Math.min(300, hoch - 90));
        } else if (t.art === "tabelle") {
          bau("div", "ts-sp-tabelle", d).appendChild(teilBauen(t));
        } else d.appendChild(teilBauen(t));
      });
    });
    for (var g = 26; g >= 19; g--) {
      leib.style.fontSize = Math.max(14, g + LUPE_DELTA) + "px";
      if (passt(leib)) break;
    }
    // Erst die Abbildung gibt nach, dann wird gerollt.
    var bilder = leib.querySelectorAll(".ts-sp-papier"), zuviel = leib.scrollHeight - leib.clientHeight;
    if (zuviel > 0 && bilder.length) {
      bilder.forEach(function (p) {
        abbildungMass(p.firstChild, k.clientWidth - 60,
                      Math.max(100, p.offsetHeight - 16 - Math.ceil(zuviel / bilder.length)));
      });
    }
    mehrZeigen(leib, k);
    var j = leib.querySelector('[data-lage="jetzt"]');
    if (j && !passt(leib)) leib.scrollTop = Math.max(0, j.offsetTop - leib.offsetTop - 2);
    mehrZeigen(leib, k);
  }
  // Ein Name, den jemand vergeben hat, sonst „Luecke 2“.
  function zielName(n) {
    var el = (FL_NACH[n] || [])[0];
    return n === "slide" ? wort("current", "current slide") : !el || el.dataset.flFrei ? n
      : el.classList.contains("ts-gap") ? lueckenName(el) : wort("area", "Drawing area") + " " + el.dataset.flNr;
  }
  function loesungWeg() {
    if (ELN.loesungLeib) ELN.loesungLeib.textContent = "";
    LSG_BILD = "";
  }
  // Auf, zu oder umschalten. Ohne Loesung zu dieser Folie geschieht nichts.
  function loesungUm(auf) {
    var soll = auf == null ? !LSG_AUF : !!auf;
    if (soll && !loesungDa(folieHier())) return false;
    if (soll && ZU) { zuSagen(); return false; }
    if (soll === LSG_AUF) return soll;
    LSG_AUF = soll;
    if (soll) MAT_GROSS = false;
    fit();
    return soll;
  }
  // Notiz, Material und Loesung mit einem Griff weg und wieder her. Die Loesung
  // kommt nicht mit zurueck.
  function zudecken(an) {
    ZU = an == null ? !ZU : !!an;
    ZU_SPIEGEL = false;
    if (ZU) { LSG_AUF = false; MAT_GROSS = false; saUm(false); }
    if (SPIEGEL) try { sessionStorage.setItem("ts-spiegel", ZU ? "" : SPIEGEL); } catch (x) {}
    fit();
    uhrZeigen();
  }

  // Der Schirm mit diesem Pult wird gespiegelt oder uebertragen. Das wissen nur
  // die Apps, ein Browser erfaehrt es nicht. `nr` ist die Nummer dieser
  // Spiegelung, 0 heisst keine. Jede neue deckt zu; aufgedeckt gilt fuer diese
  // eine, auch nach einem Neuladen. Endet sie, ist die Notiz von selbst wieder da.
  var SPIEGEL = 0, ZU_SPIEGEL = false;
  var SPIEGEL_WORTE = {
    de: ["Bildschirm wird gespiegelt", "Notiz und L\u00f6sung sind zugedeckt, damit die Klasse sie nicht sieht.",
         "Trotzdem zeigen", "tippen zum Aufdecken", "tippen zum Zudecken"],
    fr: ["L'\u00e9cran est recopi\u00e9", "Note et solution sont masqu\u00e9es pour que la classe ne les voie pas.",
         "Afficher quand m\u00eame", "toucher pour d\u00e9voiler", "toucher pour masquer"]
  }[document.documentElement.lang.slice(0, 2)]
    || ["Screen is mirrored", "Note and solution are covered so that the class does not see them.",
        "Show anyway", "tap to uncover", "tap to cover"];
  function gespiegelt(nr) {
    nr = +nr || 0;
    // Ein Deck, das nichts zu verbergen hat, sagt auch nichts.
    if (nr === SPIEGEL || !modulDa("notes") && !modulDa("solution") && !modulDa("values")) return;
    SPIEGEL = nr;
    var auf = "";
    try { auf = sessionStorage.getItem("ts-spiegel"); } catch (x) {}
    if (nr && !ZU && auf !== String(nr)) { zudecken(true); ZU_SPIEGEL = true; }
    else if (!nr && ZU_SPIEGEL) zudecken(false);
    deckeSagen();
    uhrZeigen();
  }
  function deckeSagen() {
    ELN.deckeWort.textContent = SPIEGEL ? SPIEGEL_WORTE[0] : wort("covered", "Covered");
    ELN.deckeSatz.textContent = SPIEGEL ? SPIEGEL_WORTE[1] : "";
    ELN.deckeAuf.textContent = SPIEGEL ? SPIEGEL_WORTE[2] : wort("showAgain", "Show again");
  }
  // Loesung und Werte bleiben zu, solange zugedeckt ist. Der Knopf sagt, warum.
  function zuSagen() { hint(SPIEGEL ? SPIEGEL_WORTE[1] : wort("covered", "Covered")); }
  function pultSchliessen() {
    if (ROLLE !== "speaker") return false;
    // Beim Sammeln erst den Code vom Beamer, dann das Blatt.
    if (BLATT_NAME === "werte" && !FRAGE && slKarteZu()) return true;
    if (blattZu(true)) return true;
    if (MAT_GROSS) { MAT_GROSS = false; fit(); return true; }
    if (slKarteZu()) return true;
    if (LSG_AUF) { loesungUm(false); return true; }
    if (TAFEL) { tafelSagen(null); return true; }
    return false;
  }

  // Bei jedem Schritt. Hat die Notiz keine Teile je Schritt, bleibt sie stehen,
  // wo sie steht: Wer hinuntergerollt hat, soll nicht nach oben springen.
  function notizNachSchritt(neueFolie) {
    var mitS = notizModell(folieHier()).zeilen.some(function (t) { return t.at != null; });
    if (neueFolie || mitS) GUCK = null;
    MAT_GROSS = false;
    if (neueFolie) { LSG_AUF = false; LSG_FELD = ""; }
    KL_KARTE_WAR = karteDa();
    seiteLegen();
  }
  function loesungBeimWechsel() {
    if (LSG_AUF && (document.hidden || !document.hasFocus())) loesungUm(false);
  }
  function notizOrtSetzen(ort) {
    if (ort !== "side" && ort !== "below") return NOTIZ_ORT;
    NOTIZ_ORT = ort;
    MAT_GROSS = false; GUCK = null;
    pultAnwenden();
    standMerken();
    return NOTIZ_ORT;
  }

  // ── Die Vollbilduhr, von der Sprecheransicht aus ──────────────────────────
  //
  // Hier steht nur die Rechnung: eine Dauer und eine Nummer, beide ueber den
  // `sicht`-Kanal. Gezaehlt wird drueben, in Buehnenzeit; diese Ansicht liest
  // nur die Zahl ab, die zurueckkommt.
  function uhrStarten(min, art) {
    var m = Math.max(1, Math.round(+min || 0));
    SAAL_ART = art === "fest" ? "fest" : "voll";
    SAAL_SEK = m * 60;
    // Eine neue Nummer heisst drueben: neu stempeln. Nur hier wird sie erhoeht.
    SAAL_NR++;
    SAAL_REST = SAAL_SEK;
    sichtSenden();
  }
  function uhrSaalAus() {
    if (!SAAL_SEK) return false;
    SAAL_SEK = 0; SAAL_REST = 0;
    sichtSenden();
    return true;
  }
  // Eine Minute mehr oder weniger. Gesendet wird die neue ganze Dauer und nicht
  // der Zuwachs: eine Nachricht, die zweimal ankommt, richtet dann nichts an.
  function uhrSaalMehr(sek) {
    if (!SAAL_SEK) return false;
    SAAL_SEK = Math.max(60, SAAL_SEK + sek);
    SAAL_REST += sek;
    sichtSenden();
    return true;
  }
  // Das Minutenfeld nimmt den Platz der Zahl ein, die es gleich setzt --
  // in der Kachel, um die es geht, und nicht mehr als 51 Pixel breiter
  // Kasten in der unteren Ecke, achthundert Pixel von der Stelle entfernt,
  // an der das Auge die Zeit sucht.
  // Tasten, die dem Saal gelten und nicht dem Feld. Steht ein Zahlenfeld
  // offen, waren sie bisher verloren: gemessen blaetterte `→` nicht, `e`
  // fror nicht ein, und `b` verdunkelte nicht, sondern *loeschte still die
  // eingegebene Zahl* -- ein Zahlenfeld nimmt keinen Buchstaben an und
  // raeumt sich dabei selbst ab. Zwei Befehle verloren, null Rueckmeldung,
  // mitten in einer Stunde.
  //
  // Jetzt schliesst so eine Taste das Feld und tut danach, wofuer sie da
  // ist. Ausgefuehrt wird sie neu ausgeloest und nicht hier nachgebaut: der
  // grosse Empfaenger steigt bei `tippt(e)` aus, und `e.target` steht fest,
  // sobald das Ereignis unterwegs ist -- ein blosses `blur()` kaeme dafuer
  // zu spaet.
  // Ohne `p`, aus demselben Grund wie oben in `TASTEN_DECK`.
  var SAALTASTEN = {
    b: 1, e: 1, m: 1, M: 1, x: 1, z: 1, c: 1, o: 1, f: 1, n: 1,
    ArrowLeft: 1, ArrowRight: 1, PageUp: 1, PageDown: 1, Home: 1, End: 1
  };
  function feldDurchreichen(ev, zu) {
    if (!SAALTASTEN[ev.key] || ev.metaKey || ev.ctrlKey || ev.altKey) return false;
    zu();
    ev.preventDefault();
    ev.stopPropagation();
    var k = ev.key, um = ev.shiftKey;
    setTimeout(function () {
      document.dispatchEvent(new KeyboardEvent("keydown",
        { key: k, shiftKey: um, bubbles: true, cancelable: true }));
    }, 0);
    return true;
  }

  // Was die Folie als Minuten vorsieht (`slide(clock: 5)`).
  function geplanteUhr() {
    if (current < 0 || !STEPS[current]) return 0;
    var f = SLIDES[STEPS[current].slide];
    return f ? Math.max(0, +attr(f, "clock") || 0) : 0;
  }
  // Zieldauer (`d`) und Klassenuhr (`t`) stehen in demselben Blatt.
  function uhrBlatt(feld, art) {
    blattOeffnen("uhr");
    if (art) { FELD_ART = art; leisteMalen(); }
    var f = ELN[feld];
    if (f && f.isConnected) f.focus({ preventScroll: true });
  }

  // ── The speaker view's keys ───────────────────────────────────────────────
  //
  // A receiver of its own, only registered during setup: in the talk
  // window it does not exist at all. Paging, overview, and fullscreen come
  // from the shared control further up and do not appear here again.
  function tasten() {
    addEventListener("keydown", function (e) {
      if (tippt(e)) return;
      // Das eine Kuerzel, das hierher gehoert: Zuruecknehmen heisst ueberall
      // Cmd+Z oder Strg+Z, und nach dem Zeichnen greift die Hand danach.
      if ((e.metaKey || e.ctrlKey) && !e.altKey && !e.shiftKey && e.key === "z"
          && SPV.tools !== false) {
        tinteZurueck();
        e.preventDefault();
        return;
      }
      if (kuerzel(e)) return;
      var k = e.key;
      if (k === "ArrowRight" || k === "ArrowLeft" || k === "PageDown" ||
          k === "PageUp" || k === " " || k === "Home" || k === "End") {
        // Umschalt und Pfeil verlaengern die laufende Uhr.
        //
        // Der Entwurf sah `t` gehalten dafuer vor; verworfen. Eine gehaltene
        // Buchstabentaste ist ein Zustand, den nur ein `keyup` aufhebt, und
        // beim Fensterwechsel -- am Rednerpult die haeufigste Handbewegung --
        // kommt keines mehr an. Danach staende `t` fuer immer als gedrueckt da
        // und die Pfeile blaetterten nicht mehr: der eine Tastendruck, der
        // immer sitzen muss. Umschalt faehrt im selben Ereignis mit, also gibt
        // es den Zustand nicht. Und die Geste kostet nichts: solange die Uhr
        // laeuft, ist der blosse Pfeil ohnehin vergeben, er beendet sie.
        //
        // Ausgefuehrt wird sie eine Ebene tiefer, in der gemeinsamen Steuerung:
        // beide Empfaenger haengen am selben `window`, `stopPropagation` haelt
        // den anderen also nicht auf, und die Reihenfolge der Anmeldung haengt
        // daran, wann die Ansicht aufgebaut war. Hier steht nur, was hier
        // nicht geschehen soll.
        if (e.shiftKey && SAAL_SEK
            && (k === "ArrowRight" || k === "ArrowLeft")) return;
        // Blaettern beendet die *Vollbilduhr* und deckt die Folie auf: was
        // man nach der Pause tut, ist weitermachen. Eine angeheftete Uhr
        // bleibt stehen -- sie gehoert der Klasse, die gerade arbeitet, und
        // nicht der Folie, die am Pult gerade gesucht wird.
        if (SAAL_ART !== "fest") uhrSaalAus();
        uhrAn(); return;
      }
      // Up and down are free in the shared control: they enlarge the next line
      // of the note. In the talk window this receiver does not exist.
      if (k === "ArrowDown" || k === "ArrowUp") {
        var hin = k === "ArrowDown" ? 1 : -1;
        notizGucken(hin);
        e.preventDefault(); return;
      }
      // Die Loesung. Gehalten flackerte sie auf und zu; und der Klicker schickt
      // diese Taste nicht.
      if (k === "S") { if (!e.repeat) loesungUm(); e.preventDefault(); return; }
      // `.` schickt die Schwarztaste der meisten Klicker.
      // Mit Umschalt oeffnet derselbe Buchstabe die Tafel, eine Ebene tiefer.
      if ((/^b$/i.test(k) && !e.shiftKey) || k === ".") {
        if (!e.repeat) { SCHWARZ = SCHWARZ ? 0 : 1; sichtSenden(); }
      }
      // `t` wie timer. Laeuft sie, beendet derselbe Druck sie -- wie `b` und
      // `e`, nur mit einer Frage davor.
      // `⇧t` ist die angeheftete Uhr: dieselbe Frage nach den Minuten, aber
      // sie deckt den Saal nicht zu und ueberlebt das Blaettern. Der Platz
      // war seit dem Einbau der Vollbilduhr dafuer freigehalten.
      //
      // Gepruefte wird der Buchstabe und nicht `k === "t"`: mit Umschalt
      // meldet der Browser `"T"`, und ein Vergleich auf das kleine `t`
      // ginge fuer die angeheftete Uhr nie auf -- gemessen startete `⇧t`
      // das Vollbild.
      // Eine abbestellte Uhr nimmt ihre Tasten mit. Eine Uhr, die man
      // nicht sieht, aber mit ⇧T starten kann, waere schlimmer als keine.
      else if ((k === "t" || k === "T") && SPV.clock !== false) {
        if (!uhrSaalAus()) uhrBlatt("uhrFeld", e.shiftKey ? "fest" : "voll");
        e.preventDefault();
      }
      else if (k === "e") { if (!e.repeat) { EIS = EIS ? 0 : 1; sichtSenden(); } }
      // Die Zieldauer sass auf `t` und zog auf `d` um -- duration, Dauer,
      // duree, in allen drei Sprachen derselbe Buchstabe. Der gute Buchstabe
      // gehoert dem, was man oft drueckt: die Zieldauer wird einmal je Vortrag
      // gesetzt, die Klassenuhr mehrmals je Stunde.
      else if (k === "d") { uhrBlatt("ziel"); e.preventDefault(); }
      // `r` liegt neben `t` und `z`; ein zweites `r` holt die Zeit zurueck.
      else if (k === "r") {
        stundeZurueck();
      }
      else if (k === "L") { lichtUm(); }
      else if (k === "m" && SPV.tools !== false) { modusUm(); }
      else if (k === "M" && SPV.tools !== false) { markerUm(); }
      else if (k === "c" && SPV.tools !== false) { farbeNehmen((MALWERK === "marker" ? MFARBE : FARBE) + 1); }
      else if (k === "z" && SPV.tools !== false) {
        tinteZurueck();
      }
      // `x` gehoert zu den Zeichenwerkzeugen wie `z`: die Tastenleiste fuehrt
      // es bei `tools:false` schon lange als still, nur gewirkt hat es weiter
      // -- eine Taste, die eine Zeichnung loescht, die man gar nicht machen
      // konnte, und das ohne Knopf, der zeigt, dass es sie gibt.
      else if (k === "x" && SPV.tools !== false) {
        tinteLeeren();
      }
      else if (k === ",") {
        blattUm("mehr");
        e.preventDefault();
      }
      else if (k === "+" || k === "=") { notizGroesse(2); }
      else if (k === "-" || k === "_") { notizGroesse(-2); }
    });
  }

  // ── Drawing ────────────────────────────────────────────────────────────────
  //
  // The pointer handlers sit on the stage itself, since it sits on top
  // here. A click does not page in this role anyway (see the control
  // handler), so the place is free.
  function zeichnen() {
    function anteil(e) {
      var r = B.getBoundingClientRect();
      if (!r.width || !r.height) return null;
      return { x: (e.clientX - r.left) / r.width,
               y: (e.clientY - r.top) / r.height };
    }
    // Worauf der laufende Strich liegt, entschieden am Ansatz: die Folie, die
    // Tafel oder eine Flaeche darauf. Der Rest des Zugs bleibt dort, auch ueber
    // den Rand hinaus.
    var ZIEL = { an: "" }, STRICH_ENDE = null;
    function aufTraeger(e) {
      var o = ortVon(ZIEL);
      return o.b && o.h ? { x: (e.clientX - o.x) / o.b, y: (e.clientY - o.y) / o.h, z: o.b / B.clientWidth } : null;
    }
    // Jitter costs bandwidth and adds no visible picture. A fast stroke has
    // large gaps and loses nothing by it.
    function weitGenug(p) {
      if (!LETZT) return true;
      var dx = (p.x - LETZT.x) * p.z, dy = (p.y - LETZT.y) * p.z;
      return dx * dx + dy * dy > 0.000004;   // a good 0.2% of the stage width
    }
    // Nothing outside the slide into the stock. A pointer dragged past the
    // edge would otherwise yield values like 1.4 or -0.2 that no one ever
    // gets to see (`#ts-ink` clips them off) and that still travel into
    // every transcript. If it comes back, a new stroke begins instead of
    // jumping across the slide.
    function drin(p) { return p.x >= 0 && p.x <= 1 && p.y >= 0 && p.y <= 1; }
    function punkt(e) {
      var b = anteil(e);
      if (!b) return;
      if (!drin(b)) { DRAUSSEN = 1; return; }
      if (DRAUSSEN) {
        strichAb(); DRAUSSEN = 0; LETZT = null; OFFEN = null;
      }
      // Mit gedrueckter Taste geblaettert: der Rest gehoert auf die neue Folie.
      if (ZIEL.el ? flOffen().indexOf(ZIEL.el) < 0 : ZIEL.an !== traegerHier()) {
        strichAb(); LETZT = null; OFFEN = null; TIPP = null;
        ZIEL = { an: traegerHier() };
      }
      var p = aufTraeger(e);
      if (!p || !weitGenug(p)) return;
      LETZT = p;
      if (GESETZT) { schicke(p); return; }
      // The first point waits until a second one arrives. A mere click
      // would otherwise create a stroke out of one point: `getBBox` is 0 by
      // 0, nothing is visible, and undo would then clear away this ghost
      // instead of the stroke the speaker actually meant. Ueber etwas, das man
      // antippen kann, warten alle, bis der Weg fuer einen Strich reicht.
      (OFFEN = OFFEN || []).push(p);
      if (!TIPP && OFFEN.length > 1) offenAb();
    }
    function offenAb() {
      var l = OFFEN || [];
      OFFEN = null;
      l.forEach(schicke);
    }
    function schicke(p) {
      var s = GESETZT && ST.nach[STRICH_ID];
      // Nach 2000 Punkten beginnt ein neuer Strich, am letzten des alten.
      if (s && s.punkte.length >= STRICH_MAX) {
        var weiter = s.punkte[s.punkte.length - 1];
        strichAb();
        schicke({ x: weiter.x, y: weiter.y });
      }
      var neu = !GESETZT;
      if (neu) STRICH_ID = strichKennung();
      GESETZT = 1;
      tinteSenden(strichPunkt(STRICH_ID, ZUG_WZ === "marker" ? MARKER[MFARBE] : farben(null, ZIEL.el && grundVon(ZIEL.el))[FARBE],
        p.x, p.y, ZIEL.an, ZUG_WZ));
      // Wo die Kamera beim Ansetzen stand: Papier rechnet damit zurueck.
      if (neu && ST.nach[STRICH_ID] && /^folie:/.test(ZIEL.an)) ST.nach[STRICH_ID].k = kameraAusschnitt();
    }
    // Der laufende Strich ist fertig, und jedes Fenster bekommt ihn ganz.
    function strichAb() {
      if (GESETZT) {
        strichEnde(STRICH_ID);
        if (ZIEL.el && ZIEL.el.classList.contains("ts-gap")) FL_KLEBT = { el: ZIEL.el, t: Date.now() };
      }
      GESETZT = 0;
    }
    // Die Klasse wechselt mitten im Zug: der Strich endet noch bei der alten,
    // und bis zum Loslassen zeichnet diese Hand nichts mehr.
    zugAus = function () {
      radiereJetzt();
      strichAb();
      MALT = 0; RADIERT = 0; LETZT = null; OFFEN = null;
      if (FIT_SPAETER) fit();
    };
    // Was der Radierer beruehrt: alles, was naeher als sein Radius an dem Weg liegt,
    // den er seit dem letzten Mal nahm. Gerechnet wird mit Linien und nicht mit
    // Punkten: Ein zuegiger Strich hat weite Luecken, ein zuegiger Radierer auch.
    // Hoechstens alle 50 ms geht etwas hinaus, je Strich ein Ereignis, das ihn ganz
    // traegt. So ist jeder Zwischenstand gueltig, auch wenn der Zug abbricht.
    // Auf jeder Folie ist es ein eigener Griff, auch wenn jemand mitten im Zug blaettert.
    var RAD_WEG = [], RAD_GR = "", RAD_ZEIT = 0, RAD_FRIST = 0, RAD_AN = "";
    function radiere(e) {
      var p = { x: e.clientX, y: e.clientY };
      if (RAD_AN !== traegerHier()) { RAD_AN = traegerHier(); RAD_GR = strichKennung(); RAD_WEG = []; LETZT = null; }
      RAD_WEG.push([LETZT || p, p]);
      LETZT = p;
      clearTimeout(RAD_FRIST);
      if (Date.now() - RAD_ZEIT >= 50) radiereJetzt(); else RAD_FRIST = setTimeout(radiereJetzt, 50);
    }
    function radiereJetzt() {
      var weg = RAD_WEG, b = B.getBoundingClientRect().width, r = Math.max(6, (WERK.rad ? .012 : .018) * b);
      clearTimeout(RAD_FRIST);
      RAD_WEG = []; RAD_ZEIT = Date.now();
      if (!b || !weg.length) return;
      traegerMenge().forEach(function (z) {
        var o = ortVon(z), mass = traegerMass(z.an), f = o.b / mass[0];
        var w = weg.map(function (s) { return s.map(function (p) { return [(p.x - o.x) / f, (p.y - o.y) / f]; }); });
        sicht(z.an).slice().forEach(function (s) {
          // An dem zeichnet gerade ein anderes Pult.
          if (!s.fertig && s.i.slice(0, 6) !== FENSTER && Date.now() - PUNKT_ZULETZT < 2000) return;
          var rest = w.reduce(function (l, c) { return schneide(l, c[0], c[1], r / f + s.w / 2, s.w); },
            stuecke(s.punkte).map(function (t) { return t.map(function (p) { return [p.x * mass[0], p.y * mass[1]]; }); }));
          if (!rest.neu) return;
          var nl = strichZuletzt(rest.length ? [] : [s.i]);
          if (!rest.length) { tinteSenden({ b: "radier", i: s.i, gr: RAD_GR, nl: nl }); return; }
          var q = strichPacken(kopie(strichDraht(s)), rest.map(function (t) {
            return t.map(function (p) { return { x: p[0] / mass[0], y: p[1] / mass[1] }; });
          }), mass);
          delete q.o;
          q.r = (q.r || 0) + 1;
          tinteSenden({ b: "ende", strich: q, gr: RAD_GR, nl: nl });
        });
      });
    }
    // Was von den Stuecken bleibt, wenn der Radierer von `c` nach `d` faehrt; `neu`
    // steht daran, wenn er etwas traf. Ein ganzer Strich geht stueckweise.
    function schneide(teile, c, d, r, breit) {
      var aus = [];
      aus.neu = teile.neu;
      teile.forEach(function (t) {
        var lauf = [t[0]], stueck = [], hit = false;
        function ab() {
          var l = 0;
          for (var i = 1; i < lauf.length; i++) l += Math.hypot(lauf[i][0] - lauf[i - 1][0], lauf[i][1] - lauf[i - 1][1]);
          if (l >= breit / 2) stueck.push(lauf);
          lauf = [];
        }
        for (var i = 0; i < Math.max(1, t.length - 1); i++) {
          var a = t[i], b = t[i + 1] || a, w = treffer(a, b, c, d, r);
          if (!w) { if (!lauf.length) lauf.push(a); lauf.push(b); continue; }
          hit = true;
          if (w[0] > 0) { if (!lauf.length) lauf.push(a); lauf.push(auf(a, b, w[0])); }
          ab();
          if (w[1] < 1) lauf = [auf(a, b, w[1]), b];
        }
        if (!hit) { aus.push(t); return; }
        aus.neu = true;
        ab();
        if (WERK.rad) aus.push.apply(aus, stueck);
      });
      return aus;
    }
    function auf(a, b, t) { return [a[0] + t * (b[0] - a[0]), a[1] + t * (b[1] - a[1])]; }
    // Welcher Abschnitt der Strecke a-b liegt naeher als `r` an der Strecke c-d? Der
    // Abstand ist konvex: Gesucht wird erst die naechste Stelle, dann beide Raender.
    function treffer(a, b, c, d, r) {
      var x = d[0] - c[0], y = d[1] - c[1], q = x * x + y * y;
      function f(t) {
        var p = auf(a, b, t), u = q ? Math.max(0, Math.min(1, ((p[0] - c[0]) * x + (p[1] - c[1]) * y) / q)) : 0;
        return Math.hypot(p[0] - c[0] - u * x, p[1] - c[1] - u * y);
      }
      var a0 = f(0), b0 = f(1), u = 0, v = 1;
      if (a0 + b0 - Math.hypot(b[0] - a[0], b[1] - a[1]) >= 2 * r) return null;
      for (var i = 0; i < 30; i++) {
        var p = u + (v - u) / 3, s = v - (v - u) / 3;
        if (f(p) < f(s)) v = s; else u = p;
      }
      var m = a0 < f(u) ? 0 : b0 < f(u) ? 1 : u;
      // Ein Zehntel Spiel: Der gerundete Rand von eben ist kein neuer Treffer.
      if (f(m) >= r - .15) return null;
      function rand(o, i) {
        for (var k = 0; k < 20; k++) { var n = (o + i) / 2; if (f(n) < r) i = n; else o = n; }
        return i;
      }
      return [a0 < r ? 0 : rand(0, m), b0 < r ? 1 : rand(1, m)];
    }

    // Ein Schweben erzeugt mehr Ereignisse, als ein Bild zeigen kann.
    // `strom` buendelt zwar pro Bild, sammelt dabei aber jeden Punkt --
    // gemessen 4 bis 9 Punkte je Buendel, von denen nur der letzte etwas
    // bewegt. Hier bleibt darum nur der letzte stehen; ein Zug mit
    // gedrueckter Taste geht weiter Punkt fuer Punkt hinueber, denn dort
    // ist die Reihenfolge die Geste.
    var HIN_TAKT = 0, HIN_P = null;
    function hinSenden(p) {
      if (PUNKT_AUS) return;   // kein Punkt, kein Grund fuer die Leitung
      HIN_P = p;
      if (HIN_TAKT) return;
      HIN_TAKT = window.requestAnimationFrame
        ? requestAnimationFrame(hinRaus) : setTimeout(hinRaus, 16);
    }
    function hinRaus() {
      HIN_TAKT = 0;
      // Wer im selben Bild zum Stift gewechselt hat, zeigt nicht mehr: der Punkt
      // kaeme sonst nach seinem eigenen `weg` und bliebe stehen.
      if (HIN_P && MODUS === "zeiger") zeigerSenden({ t: "hin", x: HIN_P.x, y: HIN_P.y, k: 0 });
      HIN_P = null;
    }
    function hinAus() {
      HIN_P = null;
      zeigerSenden({ t: "weg" });
    }

    // Ein Zug gehoert dem Zeiger, der ihn begonnen hat. Zwei Beruehrungen
    // zugleich -- Stift und Handballen -- schrieben sonst in denselben Strich,
    // und der sprang zwischen beiden hin und her. Der Stift hat Vorrang: Setzt
    // er auf, waehrend ein Finger malt, war der Finger der Ballen, und dessen
    // Strich geht wieder.
    var ZUG = null, ZUG_ART = "", ZUG_WZ = "", TIPP = null, TIPP_ZEIT = null, DRUCK_ORT = null;
    // Was diese Beruehrung tut. Der Stift schreibt immer, auch ohne gewaehltes
    // Werkzeug. Der Finger bedient, sobald ein Stift da war; bis dahin malt er,
    // sonst gaebe es ohne Stift gar keinen Weg.
    function werkzeugFuer(e) {
      if (e.pointerType === "pen") {
        PEN_DA = true;
        return MODUS === "zeiger" && SPV.tools !== false ? MALWERK : MODUS;
      }
      if (e.pointerType === "touch" && !fingerMalt()) return "zeiger";
      return MODUS;
    }
    // Das Textfeld unter dem Zeiger, soweit man hineinschreiben darf.
    function textfeld(e) {
      var f = e.target && e.target.closest && e.target.closest(".ts-textbox,.ts-gap");
      return f && f.dataset.bedienbar ? f : null;
    }
    // Ein Tipp auf eine Luecke oder ein Textfeld. Maus und Finger bedienen immer.
    // Der Stift bedient nur, was leer ist: Wo schon etwas steht oder eben noch
    // geschrieben wurde, ist sein Tupfer ein Komma oder der Punkt auf dem i,
    // und die Loesung bleibt verdeckt.
    function tippen(el, stift, x, y) {
      if (stift && !el.hasAttribute("data-auf")) {
        var e = STRICH_ENDE, nah = el.getBoundingClientRect().height + 44;
        if (beschrieben(el) || (e && Date.now() - e.t < 1500 && Math.hypot(x - e.x, y - e.y) < nah)) return false;
      }
      if (el.dataset.flName) lueckeTun(el); else tbAuf(el);
      return true;
    }
    // Nach dem Loslassen kommt noch ein Klick, einer. Kommt er allein, hat das
    // Sieb der App die Beruehrung geschluckt oder der Zeiger bedient: dann ist er
    // der Tipp.
    B.addEventListener("click", function (e) {
      var eben = TIPP_ZEIT, ort = DRUCK_ORT;
      function nah(o) { return Math.hypot(e.clientX - o.x, e.clientY - o.y) < 10; }
      TIPP_ZEIT = DRUCK_ORT = null;
      if (eben && Date.now() - eben.t < 350 && nah(eben)) { e.stopPropagation(); return; }
      if (!eben && ort && !nah(ort)) return;
      var el = lueckeUnter(e.clientX, e.clientY);
      if (!el && !(e.target.closest && e.target.closest(".ts-textbox,.ts-embed,.ts-bridged,.ts-video,.ts-audio"))) {
        var t = saTreffer(e.clientX, e.clientY);
        if (t) { e.stopPropagation(); saTipp(t); return; }
      }
      if (!el || TB_OFFEN === el || (e.target.closest && e.target.closest(".ts-textbox"))) return;
      e.stopPropagation();
      tippen(el, false);
    }, true);
    function zugLaeuft() { return MALT || ZEIGT || RADIERT; }
    function fremd(e) { return zugLaeuft() && e.pointerId !== ZUG; }

    B.addEventListener("pointerdown", function (e) {
      if (e.button !== 0) return;
      var feld = textfeld(e);
      // Ein offenes Feld behaelt seine Beruehrungen: dort steht der Schreibfleck.
      if (feld && feld.dataset.offen) return;
      if (fremd(e)) {
        if (e.pointerType !== "pen" || ZUG_ART === "pen") { e.preventDefault(); return; }
        if (MALT && GESETZT) tinteSenden({ b: "radier", i: STRICH_ID });
        GESETZT = 0; MALT = 0; ZEIGT = 0; RADIERT = 0;
      }
      ZUG = e.pointerId; ZUG_ART = e.pointerType; ZUG_WZ = werkzeugFuer(e);
      DRUCK_ORT = { x: e.clientX, y: e.clientY };
      // Der Radierer deckt nichts auf.
      if (!feld && ZUG_WZ !== "radier") feld = lueckeUnter(e.clientX, e.clientY);
      // Ein Tipp oeffnet das Feld, gleich mit welchem Werkzeug. Erst ein Weg
      // macht daraus einen Strich.
      TIPP = feld ? { el: feld, x: e.clientX, y: e.clientY } : null;
      // Eine Tabelle oder ein Diagramm oeffnet nur, wer nicht den Stift haelt.
      if (!feld && STAERKE[ZUG_WZ] && e.pointerType !== "pen") {
        var da = saTreffer(e.clientX, e.clientY);
        if (da) TIPP = { da: da, x: e.clientX, y: e.clientY };
      }
      if (feld && ZUG_WZ === "zeiger") return;
      if (ZUG_WZ === "radier") {
        RADIERT = 1; RAD_AN = ""; RAD_ZEIT = 0;
        try { B.setPointerCapture(e.pointerId); } catch (x) {}
        radiere(e);
        e.preventDefault();
        return;
      }
      if (ZUG_WZ === "zeiger") {
        var p0 = anteil(e);
        if (!p0 || !drin(p0)) return;
        ZEIGT = 1;
        try { B.setPointerCapture(e.pointerId); } catch (x) {}
        zeigerSenden({ t: "down", x: p0.x, y: p0.y, k: 1 });
        e.preventDefault();
        return;
      }
      MALT = 1; LETZT = null; DRAUSSEN = 0; OFFEN = null; GESETZT = 0;
      ZIEL = traegerUnter(e.clientX, e.clientY, ZUG_WZ === "marker");
      // Without capture, the stroke would end as soon as the pointer leaves
      // the stage.
      try { B.setPointerCapture(e.pointerId); } catch (x) {}
      punkt(e);
      e.preventDefault();
    });
    B.addEventListener("pointermove", function (e) {
      if (fremd(e)) return;
      if (TIPP) {
        if (Math.hypot(e.clientX - TIPP.x, e.clientY - TIPP.y) < 6) { if (MALT) punkt(e); return; }
        TIPP = null;
      }
      var wz = zugLaeuft() ? ZUG_WZ : MODUS;
      if (wz === "radier") {
        if (RADIERT) { radiere(e); e.preventDefault(); }
        return;
      }
      if (wz === "zeiger") {
        var pm = anteil(e);
        if (!pm) return;
        // Frueher ging hier ohne gedrueckte Taste nichts hinueber, und der
        // Grund stand daneben: im Saal aenderte sich davon nichts. Seit es
        // den Punkt gibt, aendert sich etwas -- das Schweben *ist* das
        // Zeigen. Gedrueckt bleibt es wie bisher: der Zug geht in den
        // Rahmen darunter.
        if (!ZEIGT) {
          if (!drin(pm)) { hinAus(); return; }
          hinSenden(pm);
          return;
        }
        zeigerSenden({ t: "move", x: pm.x, y: pm.y, k: 1 });
        e.preventDefault();
        return;
      }
      if (!MALT) return;
      // The browser coalesces fast movements into one event and keeps the
      // in-between points aside. Whoever does not pick them up gets an
      // angular line on a fast drag.
      var liste = e.getCoalescedEvents ? e.getCoalescedEvents() : null;
      if (liste && liste.length) { for (var i = 0; i < liste.length; i++) punkt(liste[i]); }
      else punkt(e);
      e.preventDefault();
    });
    // `touch-action:none` haelt das Rollen auf, nicht aber die Wischerkennung:
    // Chrome sah unter Linux in einem Strich, der in der Bewegung endet, einen
    // Schwung und verbrauchte den naechsten Tipp damit, ihn anzuhalten. Der
    // Knopf danach bekam keinen `click`, gleich welcher. Ein Weg, der malt,
    // gehoert darum ganz uns. Der Tipp ohne Weg bleibt unberuehrt.
    B.addEventListener("touchmove", function (e) {
      if (zugLaeuft() && !TIPP && e.cancelable) e.preventDefault();
    }, { passive: false });
    function schluss(e) {
      if (fremd(e)) return;
      zugEnde(e);
      // Ein abgebrochener Druck ist kein halber Tipp.
      if (e.type === "pointercancel") DRUCK_ORT = null;
      if (FIT_SPAETER) fit();
    }
    function zugEnde(e) {
      var feld = TIPP; TIPP = null;
      if (e.type === "pointerup" && zugLaeuft() && ZUG_WZ !== "zeiger") TIPP_ZEIT = { t: Date.now(), x: e.clientX, y: e.clientY };
      if (feld && e.type === "pointerup" && ZUG_WZ !== "zeiger" && (feld.da ? (saTipp(feld.da), true) : tippen(feld.el, ZUG_ART === "pen", feld.x, feld.y))) {
        MALT = 0; RADIERT = 0; LETZT = null; OFFEN = null;
        try { B.releasePointerCapture(e.pointerId); } catch (x) {}
        return;
      }
      if (ZUG_WZ === "radier") {
        radiereJetzt();
        RADIERT = 0; LETZT = null;
        try { B.releasePointerCapture(e.pointerId); } catch (x) {}
        return;
      }
      if (ZUG_WZ === "zeiger") {
        if (!ZEIGT) return;
        ZEIGT = 0;
        try { B.releasePointerCapture(e.pointerId); } catch (x) {}
        var pe = anteil(e);
        if (pe) zeigerSenden({ t: "up", x: pe.x, y: pe.y, k: 0 });
        // Der Finger zeigt auch mit gewaehltem Stift. Dann nimmt niemand sonst
        // den Punkt wieder weg.
        if (MODUS !== "zeiger") hinAus();
        return;
      }
      if (!MALT) return;
      // A held-back first point that was never followed by a second was a
      // click and not a stroke. It is dropped. Not so with the pen: there it
      // is the dot on an i, nicht aber mit dem Marker.
      if (OFFEN && !GESETZT && e.type === "pointerup" && ZUG_ART === "pen" && ZUG_WZ === "stift") offenAb();
      if (GESETZT) STRICH_ENDE = { t: Date.now(), x: e.clientX, y: e.clientY };
      strichAb();
      MALT = 0; LETZT = null; OFFEN = null;
      try { B.releasePointerCapture(e.pointerId); } catch (x) {}
    }
    B.addEventListener("pointerup", schluss);
    B.addEventListener("pointercancel", schluss);
    // Wer die Folienkopie verlaesst, zeigt nicht mehr. Mit dem Finger
    // kommt dieses Ereignis nach dem Loslassen von selbst -- der Punkt
    // haengt also nicht an einer Beruehrung, die niemand mehr haelt.
    B.addEventListener("pointerleave", function () {
      if (MODUS === "zeiger") hinAus();
    });
    // Und wer in einen spiegelnden Rahmen faehrt. Der bekommt im Zeigermodus
    // die Maus (Stilblatt, `.ts-bridged[data-spiegel="1"]`), damit eine
    // Konstruktion sich auch vom Pult aus bedienen laesst -- von da an sieht
    // die Buehne keine Bewegung mehr, und `pointerleave` kommt nicht, weil der
    // Rahmen IN der Buehne liegt. Gemessen an einem GeoGebra-Applet: der
    // Sprecher fuhr aus 0,030/0,522 mitten auf die Konstruktion, und im Saal
    // stand der Punkt weiter bei 0,030/0,522 -- er zeigte auf eine Stelle, auf
    // die niemand mehr zeigte. Ein stehengebliebener Punkt ist schlimmer als
    // keiner. `pointerover` auf dem Rahmenknoten ist der letzte Augenblick,
    // den dieses Fenster vom Eintritt sieht; die Ereignisse IM Rahmen danach
    // treten nicht mehr nach aussen.
    B.addEventListener("pointerover", function (e) {
      if (MODUS !== "zeiger") return;
      var z = e.target;
      if (z && z.closest && z.closest('[data-spiegel="1"]')) hinAus();
    });
    // Und wer das Fenster verlaesst. Ein Punkt, der im Saal stehen bleibt,
    // waehrend das Pult laengst in einem anderen Programm ist, zeigt auf
    // nichts.
    addEventListener("blur", function () {
      if (MODUS === "zeiger") hinAus();
    });
    // A construction is zoomed with the wheel, and that is worth carrying
    // across too. Not passive, because the page behind it must not scroll
    // along.
    B.addEventListener("wheel", function (e) {
      if (MODUS !== "zeiger") return;
      var p = anteil(e);
      if (!p || !drin(p)) return;
      if (!zeigerRahmen(e.clientX, e.clientY)) return;
      zeigerSenden({ t: "wheel", x: p.x, y: p.y, k: 0, d: e.deltaY });
      e.preventDefault();
    }, { passive: false });
  }

  function sprecherUhr() {
    if (!gebaut) return;
    verbindungStand();
    var j = new Date(), v = UHR_START ? (Date.now() - UHR_START) / 1000 : 0, l = [], rest = ZIEL_MIN - Math.floor(v / 60);
    ELN.kopfzeit.textContent = zwei(j.getHours()) + ":" + zwei(j.getMinutes());
    // Seit wann, und wie lange noch; ueber dem Ziel, wie viel darueber.
    if (modulZeigt("elapsed")) l.push(pw("since", Math.floor(v / 60)));
    if (modulZeigt("target") && ZIEL_MIN) l.push(rest < 0 ? pw("over", -rest) : pw("left", rest));
    if (ELN.info.innerText !== l.join("\n")) {
      ELN.info.textContent = "";
      l.forEach(function (t) { bau("div", "", ELN.info).textContent = t; });
    }
    ELN.info.toggleAttribute("data-ueber", !!ZIEL_MIN && rest < 0);
    if (BLATT_NAME !== "uhr") return;
    ELN.zeit.textContent = mmss(v);
    if (!ELN.takt) return;
    // Ob der Vortrag im Plan liegt, gemessen an den Schritten.
    var plan = ZIEL_MIN * 60, d = current + 1 - v / plan * STEPS.length, gut = Math.abs(d) < 1;
    ELN.takt.textContent = !plan || !UHR_START ? "" : gut ? wort("onplan", "on plan")
      : mmss(Math.abs(d) * plan / STEPS.length) + " " + (d > 0 ? wort("ahead", "ahead") : wort("behind", "behind"));
  }

  function sprecherStand() {
    if (ROLLE !== "speaker" || !SPRECHERBOX || !gebaut) return;
    var st = STEPS[current] || { slide: 0, step: 1 };

    var andereFolie = STAND_FOLIE !== st.slide;
    STAND_FOLIE = st.slide;
    if (andereFolie && BLATT_NAME) {
      if (BLAETTER[BLATT_NAME].folie) blattZu(); else frageZu();
    }
    schildMalen(KLASSE.stand());
    // Eine Folie mit anderem Grund hat andere Stiftfarben.
    if (andereFolie) farbeSetzen(FARBE);
    klMalen();
    uhrZeigen();

    // An der Tafel ist der naechste Klick der zurueck zur Folie.
    var w = TAFEL ? { art: "tafel", slide: st.slide, step: st.step } : weiter(current);
    var schluessel = w.art + "|" + w.slide + "|" + w.step;
    if (schluessel !== VORSCHAU) {
      VORSCHAU = schluessel;
      ELN.vorBild.textContent = "";
      if (w.art === "ende") bau("span", "ts-sp-ende", ELN.vorBild).textContent = wort("end", "end of talk");
      else ELN.vorBild.appendChild(schrittBild(w.slide, w.step));
    }
    notizNachSchritt(andereFolie);
    saNachSchritt(andereFolie);
    sprecherUhr();
  }

  // ── Anzeigen ──────────────────────────────────────────────────────────────
  var current = -1;

  function goto(n, instant) {
    // Ein Deck ohne Folien hat keinen Schritt, und `Math.max(0, -1)` machte
    // daraus trotzdem die Null: `STEPS[0]` war `undefined`, und drei Zeilen
    // spaeter starb die ganze Laufzeit an `SLIDES[dst.slide]`. Das Handbuch
    // zeigt an 22 Stellen einen `presentation`-Aufruf fuer sich allein, um
    // eine Einstellung zu erklaeren -- daraus wird eine gueltige leere Seite,
    // und die soll leer sein, nicht tot.
    if (!STEPS.length) return;
    // Ein Sprung raeumt auf, bevor er springt. `finishTransitionNow` haengt
    // sonst allein an `fly`, und `fly` laeuft bei `instant` nicht: Pos1, Ende,
    // ein Wechsel der Adresse oder Vor/Zurueck im Browser gingen daran vorbei.
    // Die alte Animation laeuft mit `fill: "both"` weiter, und sie trifft
    // unter Umstaenden genau die Folie, auf die gesprungen wurde.
    //
    // Nachgestellt, 300 ms nach einem Pos1 mitten in einem Uebergang: die
    // Zielfolie stand bei `translateX(-13.8px)` und 0,70 Deckkraft, die alte
    // lag mit 0,30 darueber, beide noch in Bewegung -- bis der Zeitgeber des
    // alten Uebergangs ablief und es an seinen Platz sprang.
    if (instant) finishTransitionNow();
    // Ein Sprung geht auch von der Tafel aus; `blaettern` schliesst sie nur.
    if (TAFEL && !stumm) tafelSagen(null);
    if (!stumm) slKarteZu();
    n = Math.max(0, Math.min(STEPS.length - 1, n));
    var prev = current < 0 ? null : STEPS[current];
    var dst = STEPS[n];
    var changed = !prev || prev.slide !== dst.slide;
    var back = current > n;
    current = n;

    // Vor allem anderen: was ein Flug hochgezogen hat, gehoert zurueck in
    // seine Folie, bevor irgendjemand dort wieder Elemente sucht.
    nachzueglerZurueck();

    if (changed) stelle(dst.slide);
    lueckenStellen(SLIDES[dst.slide], dst.step);
    lueckenBedienbar(dst.slide, dst.step);

    // Auch die Kamera, bevor ein Flug auf der neuen Folie sein Ziel misst: Er
    // fand dort sonst den Ausschnitt vom letzten Besuch.
    if (changed) kameraStellen(dst.slide, dst.step, true);

    var hasMorph = false;
    UMKEHR_REST = 0;
    if (changed && prev && !instant) {
      hasMorph = flugFolie(prev.slide, dst.slide, CFG.duration, dst.step);
    } else if (!changed && prev && !instant && prev.step !== dst.step) {
      // Derselbe Flug, nur ohne Folienwechsel. `hasMorph` bleibt hier
      // unberuehrt: es entscheidet allein, ob der *Folien*uebergang zur Blende
      // wird, und einen Folienuebergang gibt es auf diesem Weg nicht.
      flugSchritt(dst.slide, prev.step, dst.step, CFG.duration);
    }

    if (changed && prev) {
      mediaOff(prev.slide);
      stopBridges(prev.slide);
      transition(SLIDES[prev.slide], SLIDES[dst.slide], back, instant, hasMorph);
    } else if (!prev) {
      SLIDES.forEach(function (f) { delete f.dataset.on; delete f.dataset.off; });
      SLIDES[dst.slide].dataset.on = "1";
    }

    // The chrome layer follows the slide but does not travel along with
    // it: it sits above the stage and is only faded in and out. Outside
    // the two branches above, because one applies only to the very first
    // slide and the other passes the change on to `transition`.
    CHROME.forEach(function (c, i) {
      if (i === dst.slide) c.dataset.on = "1"; else delete c.dataset.on;
    });
    // Die Leiste wandert nicht mit dem Chrome, sie wächst. `instant` ist der
    // Sprung -- Übersicht, Pos1, Ende, Adresszeile --, und ein Sprung ist
    // keine Fahrt.
    fortschrittStellen(dst.slide, instant);

    SLIDES[dst.slide].querySelectorAll(".ts-el").forEach(function (el) {
      var d = +erbt(el, "duration") || CFG.duration;
      var delay = back ? 0 : (+erbt(el, "delay") || 0);
      // Where the element stands now and where it belongs. `data-on` alone no
      // longer answers the first question: drawn muted is a third state, and
      // it has to be told apart from drawn, or paging back would find nothing
      // to bring up again.
      var war = el.dataset.on !== "1" ? 0 : (el.dataset.dim === "1" ? 1 : 2);
      var wird = zustand(el, dst.step);

      // Entering a slide or jumping into it plays no effects, so the whole run
      // is replayed as state. That is what puts a dimmed element back where it
      // belongs after a reload, after paging in from the other side, and in
      // the speaker view.
      if (instant || changed) { clearAnims(el); ruhe(el, wird); return; }
      if (wird === war) return;
      ruhe(el, wird);

      if (war === 0) {
        // Straight to full is the entrance. Straight to muted only happens on
        // a jump that skipped the whole range, and then the point has no
        // arrival to play: it simply is there, quietly.
        //
        // Rueckwaerts ist der Auftritt eines Wartenden das Spiegelbild des
        // Wartens selbst. Vorwaerts bleibt die abtretende Stufe stehen, bis
        // die neue da ist, und die geteilte Tinte steht die ganze Zeit voll
        // da. Rueckwaerts kommt die *kleinere* Stufe herein, und sie liegt
        // vollstaendig unter der groesseren, die noch abtritt: sie hat nichts
        // zu blenden, sie ist einfach da, und was verschwindet, ist allein
        // die Tinte, die die groessere mehr hat. Blendete sie stattdessen
        // auf, blendeten wieder zwei fast gleiche Bilder gegeneinander --
        // gemessen sank die geteilte Tinte dabei auf 0,7522.
        if (wird === 2) {
          fadeIn(el, back && erbt(el, "exit") === "hold"
                     ? "hold" : (erbt(el, "enter") || "fade-up"), d, delay);
        } else fadeTo(el, 0, DIM, d);
      } else if (wird === 0) {
        var von = war === 1 ? DIM : 1;
        if (back) fadeOut(el, erbt(el, "enter") || "fade-up", d, von);
        else fadeOut(el, erbt(el, "exit") || "fade", d * 0.75, von);
      } else if (wird === 1) {
        fadeTo(el, 1, DIM, d);
      } else {
        fadeTo(el, DIM, 1, d);
      }
    });

    // Die Szenen dieser Folie an den Halt ziehen, der auf diesem Schritt gilt.
    // Nach den Sprites, weil `ruhe` dort gerade die Deckkraft gesetzt hat und
    // eine Szene, die noch gar nicht da ist, nichts zu ziehen hat.
    SLIDES[dst.slide].querySelectorAll(".ts-scene").forEach(function (el) {
      szeneZiehen(el, dst.step, instant || changed);
    });

    // Und die Kamera auf den Ausschnitt, der auf diesem Schritt gilt. Nach
    // `stelle()`, weil sie die Rechtecke der Pins liest, und nach den Sprites,
    // weil ein Pin in einem Sprite erst zaehlt, wenn dieses seinen Platz hat.
    kameraStellen(dst.slide, dst.step, instant || changed, UMKEHR_REST);

    tbStellen(dst.slide, dst.step);
    mediaOn(dst.slide);
    youtubeTick();
    drive(dst.slide, dst.step, back || changed, prev && prev.step);
    // The running step belongs in the hash, but only in the talk window.
    // In the speaker window `#speaker` sits there, and that has to stay:
    // whoever reloads wants the speaker view back, not the talk.
    if (ROLLE !== "speaker") {
      var wunsch = hashFuer(dst.slide, dst.step);
      adresseSetzen(wunsch);
    }
    // Weiterblaettern am Pult heisst weitermachen, gleich womit: Pfeil,
    // cue-Ziffer, Wischen, Uebersicht. Nur an den Pfeiltasten hing es vorher,
    // und eine cue-Ziffer liess die Vollbilduhr stehen.
    if (ROLLE === "speaker" && prev && prev !== dst && !stumm) {
      if (SAAL_ART !== "fest") uhrSaalAus();
      uhrAn();
    }
    melde(n);
    leisteMalen();
    sprecherStand();
    tinteStand();
    punktFolie();
    bisSchritt(prev ? prev.slide : -1, dst.slide);
    mark();
    // Before the badges are painted: which points count as named can change
    // with the step, and the badges follow from that.
    adRueck();
    adMerken();
    // Last, because `ruhe` above has just written an opacity onto every
    // element: a point still waiting to be called out would otherwise be
    // invisible to the speaker as well, and there is nothing to choose from
    // in an empty column.
    adSprecher();

    // Ganz zuletzt, nachdem Vorschau, Marken und Sprecheransicht oben noch
    // einmal unter der Folie gesucht haben.
    nachzueglerHoch();
  }

  function gotoHash(hash, instant) {
    var value = String(hash || "").replace(/^#/, "");
    var slide = /^slide-(\d+)(?:-(\d+))?$/.exec(value);
    if (slide) {
      var folie = +slide[1] - 1;
      var schritt = slide[2] ? +slide[2] : 1;
      // Der letzte Schritt dieser Folie, falls der gewuenschte nicht (mehr)
      // da ist: Ein Link auf `#slide-3-9` soll auf Folie 3 landen und nicht
      // ins Leere, wenn die Folie inzwischen kuerzer ist.
      var treffer = -1;
      for (var i = 0; i < STEPS.length; i++) {
        if (STEPS[i].slide !== folie) continue;
        if (STEPS[i].step <= schritt || treffer < 0) treffer = i;
      }
      if (treffer >= 0) goto(treffer, instant);
      return;
    }
    // Die alte Form: der laufende Schritt ueber das ganze Deck. Sie wird
    // nicht mehr geschrieben, aber gelesen -- Lesezeichen aus 0.1.2 tragen
    // sie, und ein Link, der einmal galt, soll gelten bleiben.
    var n = +value - 1;
    if (!isNaN(n)) goto(n, instant);
  }

  // Safari laesst nur rund hundert `replaceState` in zehn Sekunden zu und wirft
  // danach einen SecurityError. Eine gehaltene Pfeiltaste kommt dorthin, und
  // der Fehler riss `goto` mittendrin ab: das Pult bekam den Schritt nicht
  // mehr. Dann steht die Adresse eben kurz zurueck, und ein Nachzuegler
  // schreibt die letzte.
  var ADRESSE_SPAET = 0;
  function adresseSetzen(hash) {
    clearTimeout(ADRESSE_SPAET);
    if (location.hash === hash || NUR_DRUCK) return;
    try { history.replaceState(null, "", hash); } catch (x) {
      ADRESSE_SPAET = setTimeout(function () { adresseSetzen(hash); }, 1000);
    }
  }

  // Die Adresse eines Schritts: Folie und Schritt darin, beide von eins an
  // gezaehlt, und der erste Schritt ohne Nummer (`#slide-3`).
  //
  // Nicht der laufende Index ueber das ganze Deck, der bis 0.1.2 im Feld
  // stand: Wer eine Folie einfuegt, verschiebt damit jeden Link, der dahinter
  // zeigt -- gemessen ruecken auf dem Rundgang durch eine Folie vor Nummer 43
  // saemtliche Adressen dahinter um deren Schrittzahl weiter.
  function hashFuer(folie, schritt) {
    return "#slide-" + (folie + 1) + (schritt > 1 ? "-" + schritt : "");
  }

  // ── Slide transitions ─────────────────────────────────────────────────────
  //

  // Where the incoming slide comes from. "right" is the default.
  function shove(from, dist) {
    if (from === "left") return { rein: "translateX(-" + dist + ")",
                                  raus: "translateX(" + dist + ")" };
    if (from === "top") return { rein: "translateY(-" + dist + ")",
                                 raus: "translateY(" + dist + ")" };
    if (from === "bottom") return { rein: "translateY(" + dist + ")",
                                    raus: "translateY(-" + dist + ")" };
    return { rein: "translateX(" + dist + ")", raus: "translateX(-" + dist + ")" };
  }

  // The closed state of a wipe, depending on the edge it starts at.
  function curtain(from) {
    if (from === "right") return "inset(0 0 0 100%)";
    if (from === "top") return "inset(0 0 100% 0)";
    if (from === "bottom") return "inset(100% 0 0 0)";
    return "inset(0 100% 0 0)";
  }

  var GANZ_ZU_SEHEN = "inset(0 0 0 0)";
  var RUND_AUF = "circle(75% at 50% 50%)";
  var RUND_ZU = "circle(0% at 50% 50%)";

  var TRANSITION = {
    "none": null,

    "fade": function () { return {
      rein: [{ opacity: 1 }, { opacity: 1 }],
      raus: [{ opacity: 1 }, { opacity: 0 }], oben: "alt" }; },

    "slide": function (o) {
      var v = shove(o.from, "46px");
      return {
        rein: [{ opacity: 0, transform: v.rein }, { opacity: 1, transform: "none" }],
        raus: [{ opacity: 1, transform: "none" }, { opacity: 0, transform: v.raus }] };
    },

    "push": function (o) {
      var v = shove(o.from, "100%");
      return {
        rein: [{ transform: v.rein }, { transform: "none" }],
        raus: [{ transform: "none" }, { transform: v.raus }] };
    },

    "cover": function (o) {
      var v = shove(o.from, "100%");
      return {
        rein: [{ transform: v.rein }, { transform: "none" }],
        raus: [{ opacity: 1 }, { opacity: 1 }], oben: "neu" };
    },

    "uncover": function (o) {
      var v = shove(o.from, "100%");
      return {
        rein: [{ opacity: 1 }, { opacity: 1 }],
        raus: [{ transform: "none" }, { transform: v.raus }], oben: "alt" };
    },

    "zoom": function (o) {
      var raus = o.direction === "out";
      return {
        rein: [{ opacity: 0, transform: "scale(" + (raus ? 1.18 : 0.82) + ")" },
               { opacity: 1, transform: "none" }],
        raus: [{ opacity: 1, transform: "none" },
               { opacity: 0, transform: "scale(" + (raus ? 0.82 : 1.18) + ")" }] };
    },

    "blur": function () { return {
      rein: [{ opacity: 0, filter: "blur(16px)" }, { opacity: 1, filter: "blur(0px)" }],
      raus: [{ opacity: 1, filter: "blur(0px)" }, { opacity: 0, filter: "blur(16px)" }] }; },

    "iris": function (o) {
      if (o.direction === "close") return {
        rein: [{ opacity: 1 }, { opacity: 1 }],
        raus: [{ clipPath: RUND_AUF }, { clipPath: RUND_ZU }], oben: "alt" };
      return {
        rein: [{ clipPath: RUND_ZU }, { clipPath: RUND_AUF }],
        raus: [{ opacity: 1 }, { opacity: 1 }], oben: "neu" };
    },

    "wipe": function (o) {
      var zu = curtain(o.from);
      if (o.direction === "close") return {
        rein: [{ opacity: 1 }, { opacity: 1 }],
        raus: [{ clipPath: GANZ_ZU_SEHEN }, { clipPath: zu }], oben: "alt" };
      return {
        rein: [{ clipPath: zu }, { clipPath: GANZ_ZU_SEHEN }],
        raus: [{ opacity: 1 }, { opacity: 1 }], oben: "neu" };
    },

    "flip": function (o) {
      var dreh = o.axis === "x" ? "rotateX" : "rotateY";
      return {
        rein: [{ transform: dreh + "(180deg)" }, { transform: dreh + "(0deg)" }],
        raus: [{ transform: dreh + "(0deg)" }, { transform: dreh + "(-180deg)" }],
        d3: true, ruecken: true };
    },

    "cube": function (o, W, H) {
      var quer = o.axis !== "x";
      var dreh = quer ? "rotateY" : "rotateX";
      var K = quer ? W : H;
      var h = "translateZ(" + (-K / 2) + "px) ";
      var v = " translateZ(" + (K / 2) + "px)";
      return {
        rein: [{ transform: h + dreh + "(" + (quer ? 90 : -90) + "deg)" + v },
               { transform: h + dreh + "(0deg)" + v }],
        raus: [{ transform: h + dreh + "(0deg)" + v },
               { transform: h + dreh + "(" + (quer ? -90 : 90) + "deg)" + v }],
        d3: true, ruecken: true };
    }
  };

  function reverse(a) {
    return {
      rein: a.raus.slice().reverse(),
      raus: a.rein.slice().reverse(),
      oben: a.oben === "neu" ? "alt" : (a.oben === "alt" ? "neu" : a.oben),
      d3: a.d3, ruecken: a.ruecken
    };
  }

  function asSpec(x) {
    if (!x) return { kind: "fade" };
    if (typeof x === "string") {
      if (x.charAt(0) === "{") { try { return JSON.parse(x); } catch (e) {} }
      return { kind: x };
    }
    return x;
  }

  // Der Folienwechsel, der gerade läuft: die beiden Folien und ihre beiden
  // Animationen. Wie bei den Flügen gebraucht, um ihn umkehren zu können,
  // statt ihn abzubrechen.
  var LAUFENDER_WECHSEL = null;

  function transition(alt, neu, back, instant, hasMorph) {
    neu.dataset.on = "1";
    SLIDES.forEach(function (f) { if (f !== neu) delete f.dataset.on; });

    // ── Den laufenden Wechsel umkehren ─────────────────────────────────────
    //
    // Wer mitten im Wechsel zurückblättert, meint den Weg zurück. Abgebrochen
    // und neu begonnen sprang das Bild dabei an die Ruhelage der Zielfolie;
    // rückwärts weitergelaufen fährt es einfach dorthin zurück, wo es
    // hergekommen ist. Die Zeit, die schon gelaufen ist, ist zugleich die
    // Zeit, die der Rückweg noch braucht.
    var lauf = LAUFENDER_WECHSEL;
    if (!instant && lauf && lauf.alt === neu && lauf.neu === alt
        && lauf.anims.length) {
      LAUFENDER_WECHSEL = null;
      clearTimeout(lauf.zeit);
      var gelaufen = 0;
      lauf.anims.forEach(function (a) {
        try {
          a.onfinish = null;
          gelaufen = Math.max(gelaufen, +a.currentTime || 0);
          a.playbackRate = -1;
        } catch (e) {}
      });
      // Die Rollen tauschen: Verlassen wird jetzt die Folie, die eben noch
      // hereinkam. Ohne das Zeichen verschwand sie bei 0,7 Deckkraft auf einen
      // Schlag, statt zurueckzulaufen.
      alt.dataset.off = "1";
      delete neu.dataset.off;
      lauf.anims[1].onfinish = lauf.ende;
      lauf.zeit = setTimeout(lauf.ende, Math.max(60, gelaufen) + 40);
      return;
    }

    // Was hier noch laeuft, raeumt sein eigenes `ende` weg. Beide Folien
    // gehoeren ab jetzt diesem Wechsel.
    resetStyle(alt); resetStyle(neu);
    delete alt.dataset.off; delete neu.dataset.off;
    alt.mo_wechsel = neu.mo_wechsel = null;

    var later = back ? alt : neu;
    var o = asSpec(hasMorph ? "fade"
                               : (attr(later, "transition") || CFG.transition));
    var bau = TRANSITION[o.kind] === undefined ? TRANSITION["fade"] : TRANSITION[o.kind];
    // Asked for less motion, every transition becomes the cross-fade. All the
    // others move the whole slide, and a slide is the largest thing on the
    // screen: `slide` and `push` and `cover` carry it across, `zoom` grows it,
    // `flip` and `cube` turn it, `iris` and `wipe` drag an edge over it. The
    // fade keeps what a transition is actually for, which is to mark the cut
    // between one slide and the next, and it keeps it at the same length.
    // `"none"` stays untouched, because nothing is already what it does.
    if (bau && wenigerBewegung()) bau = TRANSITION["fade"];
    if (instant || !bau) return;

    var d = CFG.transitionDuration;
    var box = B.getBoundingClientRect();
    var kind = bau(o, box.width, box.height);
    if (back) kind = reverse(kind);

    if (kind.d3) {
      B.style.perspective = Math.round(box.width * 1.4) + "px";
      if (kind.ruecken) {
        alt.style.backfaceVisibility = "hidden";
        neu.style.backfaceVisibility = "hidden";
      }
    }
    if (kind.achse) {
      neu.style.transformOrigin = kind.achse.neu;
      alt.style.transformOrigin = kind.achse.alt;
    }
    neu.style.zIndex = kind.oben === "alt" ? "1" : "2";
    alt.style.zIndex = kind.oben === "alt" ? "2" : "1";

    // Wo die beiden Folien gerade stehen, falls noch etwas lief: ein Wechsel,
    // der einen anderen ablöst (nicht umkehrt), beginnt dort und nicht an der
    // Ruhelage.
    var standNeu = standJetzt(neu), standAlt = standJetzt(alt);
    var rein = kind.rein.slice(), raus = kind.raus.slice();
    if (standNeu) rein[0] = abJetzt(rein[0], standNeu);
    if (standAlt) raus[0] = abJetzt(raus[0], standAlt);

    var e = neu.animate(rein, { duration: d, easing: EASE, fill: "both" });
    e.onfinish = function () { try { e.cancel(); } catch (x) {} };

    alt.dataset.off = "1";
    var a = alt.animate(raus, { duration: d, easing: EASE, fill: "both" });
    var w = { alt: alt, neu: neu, anims: [e, a], zeit: null };
    // Aufgeraeumt wird nur, was noch diesem Wechsel gehoert: Bei A nach B nach
    // C steht B laengst im naechsten, und der erste nahm ihm mittendrin die
    // Ebene und dem Wuerfel die Perspektive.
    w.ende = function () {
      if (w.fertig) return;
      w.fertig = true;
      clearTimeout(w.zeit);
      w.anims.forEach(function (x) { try { x.cancel(); } catch (y) {} });
      [alt, neu].forEach(function (f) {
        if (f.mo_wechsel !== w) return;
        f.mo_wechsel = null;
        delete f.dataset.off;
        resetStyle(f);
      });
      if (!LAUFENDER_WECHSEL || LAUFENDER_WECHSEL === w) {
        LAUFENDER_WECHSEL = null;
        B.style.perspective = "";
      }
    };
    alt.mo_wechsel = neu.mo_wechsel = w;
    LAUFENDER_WECHSEL = w;
    a.onfinish = w.ende;
    w.zeit = setTimeout(w.ende, d + 80);
  }

  function resetStyle(f) {
    f.style.zIndex = "";
    f.style.transformOrigin = "";
    f.style.backfaceVisibility = "";
  }

  // ── Overview ──────────────────────────────────────────────────────────────
  //
  // A slide as a still thumbnail. Factored out because the speaker view
  // needs the same thing, there for the slide that comes next.
  //
  // Footer and progress no longer sit in `.ts-bg` but in the layer above
  // the stage. For the thumbnail, the print copy that is embedded in every
  // slide anyway is therefore taken along, otherwise the thumbnails would
  // have no page number. What the thumbnail does not show are the animated
  // parts: it always stands at the first step of its slide.
  // Der letzte Schritt einer Folie -- der einzige, auf dem alles steht, was sie
  // ueberhaupt zeigt.
  function letzterSchritt(i) {
    var s = 1;
    for (var k = 0; k < STEPS.length; k++) {
      if (STEPS[k].slide === i && STEPS[k].step > s) s = STEPS[k].step;
    }
    return s;
  }

  // Das Standbild einer Folie fuer die Uebersicht.
  //
  // Frueher stand hier eine eigene, aermere Fassung: sie kopierte `.ts-bg` und
  // sonst nichts. Ein verfolgtes Element haelt dort aber nur seinen Platz --
  // sichtbar wird es erst als Sprite in `.ts-ov` --, und so fehlte in der
  // Uebersicht alles, was `anim`, `stagger`, `morph`, `tiles` oder `scene`
  // beitragen. Auf einer Folie, die im Wesentlichen daraus besteht, blieb eine
  // fast leere Flaeche uebrig, und zwischen zwanzig fast leeren Flaechen
  // findet niemand etwas.
  //
  // `schrittBild` kann das alles laengst -- es baut die Vorschau der
  // Sprecheransicht. Gefragt wird nach dem *letzten* Schritt: die Uebersicht
  // beantwortet "was steht auf dieser Folie", nicht "wo bin ich gerade".
  function miniatur(i) {
    return schrittBild(i, letzterSchritt(i), true);
  }

  var minis = [];
  // Ein behaltenes Bild in die Kachel. Was seither geschrieben oder gezeichnet
  // wurde -- oder in einer anderen Klasse nicht mehr dasteht --, kennt es nicht.
  function bildEinsetzen(m, bild, i) {
    m.innerHTML = bild.innerHTML;
    m.tsSchritt = bild.tsSchritt;
    m.querySelectorAll(".ts-textbox").forEach(function (el) { tbMalenIn(el); });
    tinteAufBild(m, i);
  }
  function buildOverview() {
    if (minis.length) return;
    SLIDES.forEach(function (f, i) {
      var fach = document.createElement("figure");
      fach.className = "ts-mini-fach";
      var m = miniatur(i);
      // Eine Huelle um die Kachel, damit die Schrittzone darueber liegen kann.
      // Nicht *in* der Kachel: beim Ueberfahren wird deren `innerHTML`
      // ersetzt, und die Zone loeschte sich damit selbst.
      var huelle = document.createElement("div");
      huelle.className = "ts-mini-huelle";
      huelle.appendChild(m);
      fach.appendChild(huelle);
      function hin(sk) {
        OVERVIEW.removeAttribute("data-on");
        // Auf der laufenden Folie heisst der Tipp nur: zurueck.
        if (!sk && i === folieHier()) return;
        for (var k = 0; k < STEPS.length; k++) {
          if (STEPS[k].slide === i && (!sk || STEPS[k].step === sk)) { goto(k, true); return; }
        }
      }
      // Nummer und Titel darunter. Ohne den Namen unterscheiden sich zwei
      // aehnliche Folien im Standbild kaum, und die Nummer ist ohnehin das,
      // wonach im Vortrag gegriffen wird.
      var schild = document.createElement("figcaption");
      schild.className = "ts-mini-schild";
      var nr = document.createElement("b");
      nr.textContent = String(i + 1);
      schild.appendChild(nr);
      var titel = f && f.dataset.titel;
      if (titel) {
        var t = document.createElement("span");
        t.textContent = titel;
        schild.appendChild(t);
      }
      // ── Die Schrittleiste ─────────────────────────────────────────────
      //
      // Eine Kachel zeigt die Folie in ihrem letzten Schritt. Was davor
      // passiert, sieht man in der Uebersicht sonst nicht -- und wer eine
      // bestimmte Stelle sucht, will genau dorthin und nicht an den Anfang
      // der Folie.
      //
      // Die Zone liegt im unteren Drittel der Kachel, ein Feld je Schritt.
      // Die oberen zwei Drittel gehoeren der Folie selbst: ein Klick dort
      // geht an ihren Anfang. So braucht die Uebersicht keine zweite Zeile
      // unter dem Bild, und der Griff nach einem Schritt liegt dort, wo man
      // ohnehin hinsieht.
      //
      // Der Preis: man streift die Zone auf dem Weg zur Kachel. Deshalb ist
      // die Marke *immer* zu sehen und nicht erst beim Ueberfahren -- wer
      // an den Anfang will, sieht vorher, wohin er nicht zielen darf.
      //
      // Eine Folie mit einem Schritt bekommt keine Zone: dort gibt es nichts
      // zu waehlen, und ein Streifen, der immer voll ist, sagt nichts.
      var n = letzterSchritt(i);
      var leiste = document.createElement("div");
      leiste.className = "ts-mini-schritte";
      if (n < 2) {
        leiste.dataset.leer = "1";
      } else {
        // Die Bilder werden erst beim ersten Ueberfahren gebaut und dann
        // behalten. `schrittBild` klont die ganze Folie; das fuer jeden
        // Schritt jeder Folie im Voraus zu tun, zahlte den Preis auch dort,
        // wo niemand hinsieht.
        var bilder = [];
        for (var sN = 1; sN <= n; sN++) {
          (function (sk) {
            var feld = document.createElement("button");
            feld.type = "button";
            feld.className = "ts-mini-schritt";
            feld.dataset.schritt = String(sk);
            feld.title = sk + "/" + n;
            feld.addEventListener("mouseenter", function () {
              if (!bilder[sk]) bilder[sk] = schrittBild(i, sk, true);
              bildEinsetzen(m, bilder[sk], i);
            });
            feld.addEventListener("click", function (e) {
              // Wie bei der Kachel: hier erledigt, nicht weiterreichen.
              e.stopPropagation();
              hin(sk);
            });
            leiste.appendChild(feld);
          })(sN);
        }
        // Beim Verlassen der Leiste steht wieder das Bild der ganzen Folie da,
        // damit die Uebersicht nach dem Herumfahren nicht durcheinander ist.
        leiste.addEventListener("mouseleave", function () {
          if (!bilder[n]) bilder[n] = schrittBild(i, n, true);
          bildEinsetzen(m, bilder[n], i);
        });
        huelle.appendChild(leiste);
      }
      fach.appendChild(schild);
      fach.addEventListener("click", function (e) {
        // Der Klick ist hier erledigt und darf nicht weiter nach oben. Sonst
        // sieht ihn auch der Blätter-Klick am Fenster -- und dessen Wache
        // ("ist die Uebersicht offen?") greift dann nicht mehr, weil die
        // Zeile darunter sie gerade geschlossen hat. Gemessen: ein Klick auf
        // eine Kachel in der rechten Haelfte landete einen Schritt zu weit,
        // einer links blaetterte zurueck und wurde nur von der Untergrenze
        // aufgehalten. Die Folie erschien kurz und wanderte weiter.
        e.stopPropagation();
        hin();
      });
      OVERVIEW.appendChild(fach);
      minis.push(m);
    });
    // Mit dem Finger wieder hinaus: der Knopf oben oder ein Tipp daneben.
    OVERVIEW.addEventListener("click", function (e) {
      if (e.target !== OVERVIEW) return;
      e.stopPropagation();
      OVERVIEW.removeAttribute("data-on");
    });
    if (ROLLE !== "speaker") return;
    var zu = knopfBauen(OVERVIEW, "zu", "", function () { OVERVIEW.removeAttribute("data-on"); }, "ts-ov-zu");
    zu.setAttribute("aria-label", wort("viewClose", "close"));
  }
  // Das Feld, das `mark` zuletzt markiert hat. Es gibt hoechstens eines, und
  // es zu suchen hiess, die ganze Uebersicht zu durchlaufen -- je Folie einen
  // Vollklon des Hintergrunds, auf dem Rundgang zehntausende Knoten --, bei
  // jedem Tastendruck, sobald jemand einmal `o` gedrueckt hatte.
  var MARK_FELD = null;
  function mark() {
    if (!minis.length) return;
    var f = STEPS[current].slide;
    for (var i = 0; i < minis.length; i++) {
      if (i === f) minis[i].dataset.hier = "1"; else delete minis[i].dataset.hier;
    }
    // Und in der Leiste der laufenden Folie das Feld des laufenden Schritts.
    // Nur dort: zwei markierte Felder in zwei Folien saehen aus wie zwei
    // Stellen, an denen der Vortrag steht.
    var jetzt = STEPS[current].step;
    if (MARK_FELD) { delete MARK_FELD.dataset.jetzt; MARK_FELD = null; }
    var fach = OVERVIEW.children[f];
    var feld = fach && fach.querySelector(
      '.ts-mini-schritt[data-schritt="' + jetzt + '"]');
    if (feld) { feld.dataset.jetzt = "1"; MARK_FELD = feld; }
  }

  function kappen(wohin, tasten) {
    tasten.split(/\s+/).forEach(function (k) {
      if (k) bau("kbd", "ts-sp-kappe", wohin).textContent = k;
    });
  }
  // Die Tasten des Hilfetexts, als `{name, tasten: [[Taste, Wort]]}` je Gruppe.
  function tastenListe(text) {
    var aus = [];
    // Tasten, die zu einer abbestellten Kachel gehoeren, stehen hier nicht.
    // Eine Leiste, die `⇧t` bewirbt, waehrend die Uhr abbestellt ist,
    // erzaehlt dem Vortragenden etwas, das nicht stimmt -- und sie tut es an
    // der einen Stelle, an der er nachsieht, wenn er unsicher ist.
    //
    // Verglichen wird die Beschriftung, wie sie im Hilfetext steht: `⇧← ⇧→`
    // ist *ein* Eintrag mit zwei Tasten, nicht zwei Eintraege.
    var still = {};
    if (SPV.clock === false) {
      still["t"] = 1; still["⇧T"] = 1; still["⇧t"] = 1; still["⇧← ⇧→"] = 1;
      // Und die Ziffern, buchstabengleich zum Hilfetext. Eine Leiste, die
      // `1–9` bewirbt, waehrend die Uhr abbestellt ist, erzaehlt dem
      // Vortragenden etwas, das nicht stimmt.
      still["1–9"] = 1; still["0"] = 1;
    }
    if (SPV.target === false) still["d"] = 1;
    if (!modulDa("solution")) still["⇧S"] = 1;
    if (SPV.tools === false) {
      still["m"] = 1; still["c"] = 1; still["z"] = 1; still["x"] = 1;
    }
    String(text).split("\u00a7").forEach(function (roh) {
      var t = roh.trim();
      if (!t) return;
      var doppel = t.indexOf(":");
      var name = doppel > 0 ? t.slice(0, doppel).trim() : "";
      var rest = doppel > 0 ? t.slice(doppel + 1) : t;
      var g = { name: name, tasten: [] };
      rest.split("\u00b7").forEach(function (stueck) {
        var e = stueck.trim();
        if (!e) return;
        var teil = e.split("|");
        var tasten = teil.length > 1 ? teil[0].trim() : e;
        if (!still[tasten]) g.tasten.push([tasten, teil.length > 1 ? teil.slice(1).join("|").trim() : ""]);
      });
      // Eine Gruppe, deren Tasten alle abbestellt sind, geht mit.
      if (g.tasten.length) aus.push(g);
    });
    // Zuletzt die Klangtasten des Decks. Im Hilfetext koennen sie nicht
    // stehen: welche es sind, waehlt das Deck, und der Text ist uebersetzt
    // und fest. Eine Taste, die es gibt und die niemand findet, ist so
    // schlecht wie eine beworbene, die nichts tut.
    var toene = Object.keys(klangTabelle());
    if (toene.length) {
      aus.push({ name: wort("sound", "sound"), tasten: toene.map(function (k) {
        return [k, klangTabelle()[k].getAttribute("src") || ""];
      }) });
    }
    return aus;
  }

  function uhrNachmessen() {
    if (!UHR_KNOTEN || UHR_KNOTEN.dataset.art !== "fest") return;
    var ort = UHR_KNOTEN.tsOrt;
    if (ort) uhrOrt(ort.art, ort.x, ort.y, ort.s);
  }

  var FIT_SPAETER = 0;
  function fit() {
    // Mitten im Strich rueckt am Pult nichts; `zeichnen` holt es nach.
    if (ROLLE === "speaker" && (MALT || RADIERT)) { FIT_SPAETER = 1; return; }
    FIT_SPAETER = 0;
    var v = CFG.width / CFG.height;
    // Thumbnails and printed pages hold their shape with padding, which needs
    // the ratio as a number: it is not 16:9 for every deck.
    document.documentElement.style.setProperty(
      "--ts-ratio", (100 / v) + "%");
    document.documentElement.style.setProperty("--ts-druck-b", CFG.width + "pt");
    document.documentElement.style.setProperty("--ts-druck-h", CFG.height + "pt");
    seiteLegen();
    // In the speaker view the stage does not fill the window but the box
    // reserved for it in the frame. It remains the real stage while doing
    // so: the same slides, the same step, the same drawing layer.
    var r = (ROLLE === "speaker" && PLATZ) ? PLATZ.getBoundingClientRect() : null;
    if (r && (r.width < 20 || r.height < 20)) r = null;
    var raumB = r ? r.width : innerWidth, raumH = r ? r.height : innerHeight;
    var bw = Math.min(raumB, raumH * v);
    B.style.width = bw + "px";
    B.style.height = (bw / v) + "px";
    if (r) {
      B.style.left = (r.left + (r.width - bw) / 2) + "px";
      B.style.top = (r.top + (r.height - bw / v) / 2) + "px";
    }
    // Die Schranke, die die Schwesterstelle im ResizeObserver schon hat: ein
    // Deck ohne Folien hat keinen Schritt null. Das Handbuch zeigt an 22
    // Stellen einen `presentation`-Aufruf fuer sich allein, um eine
    // Einstellung zu erklaeren -- daraus wird eine gueltige, leere Seite, und
    // die darf nicht mit einem Zugriff auf `undefined` sterben.
    if (current >= 0 && STEPS[current]) stelle(STEPS[current].slide);
    // Die angeheftete Uhr steht in festen Pixeln, gerechnet aus der Buehne.
    // Mit Pult setzt der Herzschlag sie jede Sekunde neu; eine Uhr, die dieses
    // Fenster selbst fuehrt, wurde bisher genau einmal gesetzt -- ein Druck auf
    // `f`, ein gezogenes Fenster oder der Beamer schoben sie danach von der
    // Folie. Also hier, wo ohnehin alles neu vermessen wird.
    uhrNachmessen();
  }
  addEventListener("resize", fit);

  // A page that comes back from the background is not the page that went
  // away. iOS restores it from its cache without firing a `resize`, and an
  // embedded frame then stands at a scale that no longer matches the stage.
  // Reported from an iPhone and seen in both directions: once the text in
  // the frame came back too large for the slide, once the drawing in it came
  // back at a quarter of its width.
  //
  // The frame is sized in slide points and then zoomed, and the stored
  // measurement decides whether that is written again. If the browser drops
  // the scale but keeps the attribute, the stored measurement says "already
  // correct" and nothing ever repairs it. So it is thrown away here and
  // everything is placed anew.
  function neuVermessen() {
    document.querySelectorAll(".ts-el iframe").forEach(function (f) {
      delete f.dataset.mass;
    });
    fit();
    // And again afterwards. A measurement taken at the moment of the return
    // is not to be trusted: iOS reports a viewport that is still on its way,
    // and a scale computed from it would be written into the frame and stay
    // there. Reported from the phone after the first attempt at this: the
    // drawing then came back small every time instead of only sometimes.
    if (window.requestAnimationFrame) requestAnimationFrame(function () { fit(); });
    setTimeout(fit, 250);
  }

  // The measurement that really settles it. Whatever the reason the stage
  // ends up with a different box, the elements on it are placed again: a
  // rotated phone, a window dragged to another screen, a restored page whose
  // viewport arrived late. An event says *that* something happened, this says
  // *when it is over*, and only the second one can be trusted.
  //
  // No loop: this only places what sits on the stage and never writes the
  // stage's own size. Where the scale comes out the same, the stored
  // measurement stops it before anything is written at all.
  if (window.ResizeObserver) {
    try {
      new ResizeObserver(function () {
        uhrNachmessen();
        if (current >= 0 && STEPS[current]) stelle(STEPS[current].slide);
      }).observe(B);
    } catch (x) {}
  }
  addEventListener("pageshow", neuVermessen);
  addEventListener("orientationchange", neuVermessen);
  // On `document`, not on the window: that is where the event is defined,
  // and it saves the question of whether it bubbles.
  document.addEventListener("visibilitychange", function () {
    if (!document.hidden) neuVermessen();
  });

  // ── Controls ───────────────────────────────────────────────────────────────
  var hintTimer;
  function hint(t) {
    HINT.textContent = t;
    HINT.dataset.on = "1";
    clearTimeout(hintTimer);
    hintTimer = setTimeout(function () { delete HINT.dataset.on; }, 2600);
  }
  // Ein Kuerzel des Browsers oder des Systems: Cmd+R, Ctrl+F, Alt+Pfeil. Es
  // gehoert nicht dem Vortrag -- Cmd+R stellte am Pult sonst erst die Stunde
  // auf null und lud dann neu. AltGr meldet unter Windows Ctrl und Alt zugleich
  // und schreibt doch nur ein Zeichen.
  function kuerzel(e) {
    return (e.metaKey || e.ctrlKey || e.altKey)
      && !(e.getModifierState && e.getModifierState("AltGraph"));
  }
  // The speaker view has an input field for the planned duration. A space
  // key inside it is a space character, not a page turn.
  function tippt(e) {
    var t = e.target;
    if (!t || !t.tagName) return false;
    var n = t.tagName.toLowerCase();
    // Im Farbfeld tippt niemand: Die Tasten gehoeren weiter dem Vortrag.
    return n === "input" && t.type !== "color" || n === "textarea" || n === "select" || !!t.isContentEditable;
  }

  // ── Text boxes ─────────────────────────────────────────────────────────────
  //
  // A box typeset by Typst, with a writing surface over it. What is typed is
  // simple Markdown; it is rendered by building DOM nodes and filling them
  // with text nodes only. Nothing a person types is ever parsed as HTML, and
  // there is deliberately no `innerHTML` anywhere in this section.
  //
  // The rules of the Markdown stand twice, here and in `src/textbox.typ` for
  // paper. Whoever changes one changes both.
  //
  // The state per name is `{t, z, f}`: the text (`null` while it is still the
  // default from the source), the size steps and the chosen face. It lives in
  // `localStorage` under the file's path and the name, and it crosses to the
  // other window on the same channel as the ink. Where the storage refuses, it
  // lives in this object until the window closes.
  var TB = Object.create(null);
  var TB_OFFEN = null;     // the box element being written in
  var TB_SCHLUCK = false;  // the press that closed a box pages nothing
  var TB_WORTE = (CFG.words || {}).textbox || {};
  var TB_ZEICHEN = new RegExp(
    "\\*\\*\\*(\\S|\\S.*?\\S)\\*\\*\\*"
    + "|\\*\\*(\\S|\\S.*?\\S)\\*\\*"
    + "|\\*(\\S|\\S.*?\\S)\\*"
    + "|(^|[^\\p{L}\\p{N}_])(?:__(\\S|\\S.*?\\S)__|_(\\S|\\S.*?\\S)_)(?![\\p{L}\\p{N}_])",
    "u");

  function tbSchluckt() { return TB_SCHLUCK; }

  function tbInline(s, ziel) {
    // `\*` and `\_` mean the character itself.
    s = s.replace(/\\\*/g, "").replace(/\\_/g, "");
    tbStueck(s, ziel);
  }
  function tbStueck(s, ziel) {
    var m = TB_ZEICHEN.exec(s);
    if (!m) {
      if (s) ziel.appendChild(document.createTextNode(
        s.replace(//g, "*").replace(//g, "_")));
      return;
    }
    var vor = m[4] || "";    // the character in front of an underscore
    tbStueck(s.slice(0, m.index) + vor, ziel);
    var fett = m[1] != null || m[2] != null || m[5] != null;
    var schraeg = m[1] != null || m[3] != null || m[6] != null;
    var innen = [m[1], m[2], m[3], m[5], m[6]].filter(function (x) {
      return x != null;
    })[0];
    var knoten = ziel;
    if (fett) knoten = knoten.appendChild(document.createElement("strong"));
    if (schraeg) knoten = knoten.appendChild(document.createElement("em"));
    tbStueck(innen, knoten);
    tbStueck(s.slice(m.index + m[0].length), ziel);
  }

  function tbZeile(wohin, klasse) {
    var d = wohin.appendChild(document.createElement("div"));
    d.className = klasse;
    return d;
  }
  function tbMarkdown(quelle, wohin) {
    wohin.textContent = "";
    quelle.replace(/\r/g, "").replace(/\t/g, "    ").split("\n").forEach(function (z) {
      var kopf = /^(#{1,3})\s+(.*)$/.exec(z);
      var punkt = /^( *)([-*+]|[0-9]{1,3}[.)])\s+(.*)$/.exec(z);
      if (!z.trim()) tbZeile(wohin, "ts-tb-leer");
      else if (kopf) tbInline(kopf[2], tbZeile(wohin, "ts-tb-h" + kopf[1].length));
      else if (punkt) {
        var li = tbZeile(wohin, "ts-tb-li");
        li.style.marginLeft = (Math.min(3, punkt[1].length >> 1) * 1.2) + "em";
        li.appendChild(document.createElement("span")).textContent =
          punkt[2].length > 1 ? punkt[2] : "•";
        tbInline(punkt[3], li.appendChild(document.createElement("span")));
      } else tbInline(z.replace(/^\s+/, ""), tbZeile(wohin, "ts-tb-p"));
    });
  }

  function tbSchluessel(name) {
    return "typstage:text:" + location.pathname + ":" + name;
  }
  function tbPruefen(o) {
    o = o && typeof o === "object" ? o : {};
    return { t: typeof o.t === "string" ? o.t.slice(0, TB_MAX) : null,
             z: Math.max(-6, Math.min(10, Math.round(+o.z) || 0)),
             f: o.f ? 1 : 0,
             // Die wievielte Fassung und von welchem Fenster (`eintragNeuer`).
             r: o.r > 0 ? Math.round(+o.r) || 0 : 0,
             von: KENNUNG.test(o.von) ? o.von : "" };
  }
  // Mit einer Klasse steht alles schon in `TB` (`dokZeigen`), und solange die
  // Buehne liest, ist noch nichts zu zeigen.
  function tbStand(name) {
    if (TB[name]) return TB[name];
    return ST.k === "" ? (TB[name] = tbLesen(name)) : tbPruefen(null);
  }
  function tbLesen(name) {
    var o = null;
    try { o = JSON.parse(localStorage.getItem(tbSchluessel(name))); } catch (x) {}
    o = tbPruefen(o);
    o.r = 0; o.von = "";
    return o;
  }
  function tbMerken(name) {
    dokAnders(ST);
    tbAblegen(name, ST);
  }
  // Was ohne Klasse einzeln im Speicher steht, ist umgezogen oder geleert.
  function tbVergessen(st) {
    for (var n in st.tb) try { localStorage.removeItem(tbSchluessel(n)); } catch (x) {}
  }
  // Nur ohne Klasse, dort wie eh und je. Ein Pult, das den Stand der Buehne noch
  // erwartet, weiss nicht, ob das gilt; sein Text geht mit dem `angebot`.
  function tbAblegen(name, st) {
    if (st.k !== "" || (ROLLE === "speaker" && !SYNC && partner())) return "";
    var s = st.tb[name];
    try {
      if (s.t === null && !s.z && !s.f) localStorage.removeItem(tbSchluessel(name));
      else localStorage.setItem(tbSchluessel(name),
        JSON.stringify({ t: s.t, z: s.z, f: s.f }));
      return "";
    } catch (x) {
      // Gemeldet und noch einmal versucht wird es beim Ablegen.
      st.tbFehler = st.neu = 1;
      return speicherFehler(x);
    }
  }
  // Ein Text, den nicht das offene Feld aendert: Zuordnen, Verwerfen.
  function tbSetzen(name, t) {
    TB[name] = tbPruefen(Object.assign({}, tbStand(name),
      { t: t, r: (tbStand(name).r || 0) + 1, von: FENSTER }));
    tbMerken(name);
    tbMalen(name);
    tbSenden(name);
  }
  // Was der eingefrorene Saal zeigt. Das Pult schreibt im Frost weiter, und der
  // neue Text steht schon im Speicher -- ein Neuladen des Vortragsfensters
  // malte ihn von dort. Also haelt das Einfrieren fest, was gerade dasteht, in
  // `sessionStorage`, das genau dieses Neuladen ueberlebt.
  // Mit der Klasse, der es gehoert: nach einem Wechsel gilt es nicht mehr.
  var TB_FROST = null, TB_FROST_K = null;
  // `leer`: nach einem Klassenwechsel, dann ohne alles Geschriebene.
  function tbEinfrieren(leer) {
    var stand = {};
    TB_FROST_K = ST.k;
    flEinfrieren(leer);
    DA_FROST = leer ? {} : kopie(ST.dok.sammlungen);
    tbAlle().forEach(function (el) {
      var n = el.dataset.tbName;
      stand[n] = tbPruefen(leer ? null : tbStand(n));
    });
    TB_FROST = stand;
    try {
      sessionStorage.setItem("ts-frost:" + DECK, JSON.stringify({ k: ST.k, s: stand, fl: flFrostMerken(), da: DA_FROST }));
    } catch (x) {}
  }
  function tbFrostErinnern() {
    var o = null;
    try { o = JSON.parse(sessionStorage.getItem("ts-frost:" + DECK)); } catch (x) {}
    // Die Buehne weiss hier noch nicht, welche Klasse gilt; was sie sich ueber
    // das Neuladen gemerkt hat, muss dieselbe nennen.
    if (!o || typeof o.s !== "object" || o.k !== (klGemerkt() || { k: "" }).k) return;
    TB_FROST = Object.create(null); TB_FROST_K = o.k;
    if (o.fl && o.fl.l && o.fl.s) flFrostErinnern(o.fl);
    if (DA.length) {
      DA_FROST = verzeichnis(o.da);
      for (var s in DA_FROST) daKopfPruefen(DA_FROST[s]);
      daZeigen();
    }
    for (var n in o.s) { TB_FROST[n] = tbPruefen(o.s[n]); tbMalen(n); }
  }
  function tbText(el, stand) {
    var s = stand || tbStand(el.dataset.tbName);
    return s.t === null ? (el.dataset.tbDefault || "") : s.t;
  }

  // Every box of this name, the still images in the overview and the preview
  // included. `unten` scrolls to the end, where somebody else is writing.
  function tbMalen(name, unten) {
    document.querySelectorAll(".ts-textbox").forEach(function (el) {
      if (el.dataset.tbName === name) tbMalenIn(el, unten);
    });
  }
  function tbMalenIn(el, unten) {
    var name = el.dataset.tbName;
    var s = (TB_FROST && TB_FROST[name]) || tbStand(name);
    var a = el.querySelector(".ts-tb-ansicht");
    if (!a) return;
    el.style.setProperty("--tb-zoom", Math.pow(1.1, s.z));
    el.style.fontFamily = (s.f && el.dataset.tbAlt) || el.dataset.tbFont || "";
    if (el.dataset.tbWeight) el.style.fontWeight = el.dataset.tbWeight;
    tbMarkdown(tbText(el, s), a);
    if (unten) a.scrollTop = a.scrollHeight;
  }

  function tbSenden(name) {
    var s = tbStand(name);
    sende("textbox", { name: name, t: s.t, z: s.z, f: s.f, r: s.r, von: s.von });
  }
  function tbAlle() {
    var liste = [];
    SLIDES.forEach(function (f) {
      liste.push.apply(liste, f.querySelectorAll(".ts-textbox"));
    });
    return liste;
  }
  function tbAendern(el, felder) {
    var name = el.dataset.tbName, s = tbStand(name);
    for (var k in felder) s[k] = felder[k];
    if (s.t === (el.dataset.tbDefault || "")) s.t = null;
    s.r = (s.r || 0) + 1; s.von = FENSTER;
    TB[name] = tbPruefen(s);
    tbMerken(name);
    // Hier im Fenster selbst geschrieben: das soll auch dastehen.
    if (TB_FROST) delete TB_FROST[name];
    tbMalen(name);
    tbSenden(name);
  }
  horch("textbox", function (d) {
    if (!nameGut(d.name)) return;
    var neu = tbPruefen(d);
    // Von einem iPad, das ohne Leitung weiterschrieb: Hier hat inzwischen
    // vielleicht auch jemand geschrieben. Also vereinigen, dann bleibt beides.
    if (d.nach && ROLLE !== "speaker") {
      var o = dokAbschrift(ST, 1);
      o.texte = Object.create(null); o.texte[d.name] = neu;
      dokFremd(ST, o);
      ST.neu = 1; dokSchreibenBald();
      return;
    }
    // Ein Echo oder ein Text, den dieses Fenster schon ueberholt hat.
    if (!eintragNeuer(neu, tbStand(d.name))) return;
    TB[d.name] = neu;
    tbMerken(d.name);
    // A frozen hall shows nothing new; `auftauen` paints it.
    if (FROST && ROLLE !== "speaker") return;
    tbMalen(d.name, true);
    if (TB_OFFEN && TB_OFFEN.dataset.tbName === d.name) {
      var feld = TB_OFFEN.querySelector(".ts-tb-feld"), t = tbText(TB_OFFEN);
      if (feld && feld.value !== t) feld.value = t;
    }
  });

  // Typing through the browser's own command keeps its undo history.
  function tbEinsetzen(feld, von, bis, text) {
    feld.setSelectionRange(von, bis);
    var ging = false;
    try {
      ging = text ? document.execCommand("insertText", false, text)
                  : (von === bis || document.execCommand("delete"));
    } catch (x) {}
    if (!ging) {
      feld.setRangeText(text, von, bis, "end");
      feld.dispatchEvent(new Event("input", { bubbles: true }));
    }
  }
  function tbTaste(e, el, feld) {
    // Nothing typed here is a command to the presentation.
    e.stopPropagation();
    if (e.isComposing) return;
    if (e.key === "Escape" || (e.key === "Enter" && (e.metaKey || e.ctrlKey))) {
      e.preventDefault();
      tbZu();
      return;
    }
    if (e.metaKey || e.ctrlKey || e.altKey) return;
    var a = feld.selectionStart, b = feld.selectionEnd, v = feld.value;
    var anfang = v.lastIndexOf("\n", a - 1) + 1;
    if (e.key === "Tab") {
      // Two spaces in or out: one list level.
      e.preventDefault();
      if (!e.shiftKey) {
        tbEinsetzen(feld, anfang, anfang, "  ");
        feld.setSelectionRange(a + 2, b + 2);
      } else {
        var weg = /^ {0,2}/.exec(v.slice(anfang))[0].length;
        if (!weg) return;
        tbEinsetzen(feld, anfang, anfang + weg, "");
        feld.setSelectionRange(Math.max(anfang, a - weg), Math.max(anfang, b - weg));
      }
      return;
    }
    if (e.key === "Enter" && !e.shiftKey && a === b) {
      // A list carries on; Enter on an empty point ends it.
      var m = /^( *)([-*+]|([0-9]{1,3})([.)]))( +)(.*)$/.exec(v.slice(anfang, a));
      if (!m) return;
      e.preventDefault();
      if (!m[6].trim() && (a === v.length || v[a] === "\n")) {
        tbEinsetzen(feld, anfang, a, "");
        return;
      }
      var marke = m[3] ? (+m[3] + 1) + m[4] : m[2];
      tbEinsetzen(feld, a, a, "\n" + m[1] + marke + " ");
    }
  }

  var TB_LEISTE = null;
  function tbKnopf(leiste, schild, name, tun) {
    var k = leiste.appendChild(document.createElement("button"));
    k.type = "button";
    k.textContent = schild;
    if (name) { k.title = name; k.setAttribute("aria-label", name); }
    k.addEventListener("click", tun);
    return k;
  }

  // Die Griffe des offenen Feldes. Am Pult liegen sie in der Bildzeile, auf der
  // Buehne unter dem Feld.
  function tbZoom(um) { if (TB_OFFEN) tbAendern(TB_OFFEN, { z: tbStand(TB_OFFEN.dataset.tbName).z + um }); }
  function tbSchrift() { if (TB_OFFEN) tbAendern(TB_OFFEN, { f: tbStand(TB_OFFEN.dataset.tbName).f ? 0 : 1 }); }
  var TB_SICHER = 0;
  function tbLeeren() {
    var el = TB_OFFEN, feld = el && el.querySelector(".ts-tb-feld"), k = this;
    if (!el) return;
    function weg() {
      if (feld.isConnected) feld.value = el.dataset.tbDefault || "";
      tbAendern(el, { t: null });
    }
    if (ROLLE === "speaker") { frage(pw("askText"), TB_WORTE.clear || "Clear", weg); return; }
    if (Date.now() < TB_SICHER) { TB_SICHER = 0; k.textContent = TB_WORTE.clear || "Clear"; weg(); return; }
    TB_SICHER = Date.now() + 3000;
    k.textContent = TB_WORTE.confirm || "Really clear?";
    setTimeout(function () { if (k.isConnected) k.textContent = TB_WORTE.clear || "Clear"; }, 3000);
  }

  function tbAuf(el) {
    if (TB_OFFEN === el || (ROLLE !== "speaker" && KL.z === "laedt")) return;
    tbZu();
    if (ROLLE === "speaker") {
      LSG_FELD = el.dataset.tbName;
    }
    TB_OFFEN = el;
    el.dataset.offen = "1";
    leisteMalen();
    var wirt = el.querySelector(".ts-tb");
    var feld = document.createElement("textarea");
    feld.className = "ts-tb-feld";
    feld.setAttribute("aria-label", TB_WORTE.label || "Text");
    feld.spellcheck = false;
    feld.maxLength = TB_MAX;
    feld.value = tbText(el);
    feld.addEventListener("input", function () { tbAendern(el, { t: feld.value }); });
    feld.addEventListener("keydown", function (e) { tbTaste(e, el, feld); });
    // The focus moved elsewhere in this page. A window that merely lost the
    // focus to another one keeps its box open.
    feld.addEventListener("blur", function () {
      setTimeout(function () {
        if (TB_OFFEN === el && document.activeElement !== feld) tbZu();
      }, 0);
    });
    wirt.appendChild(feld);

    // Am Pult steht die Leiste im Kopf neben "Fertig": auf der verkleinerten
    // Folie waeren die Knoepfe fuer einen Finger zu klein.
    if (ROLLE !== "speaker") {
      var leiste = TB_LEISTE = wirt.appendChild(document.createElement("div"));
      leiste.className = "ts-tb-leiste";
      leiste.addEventListener("mousedown", function (e) { e.preventDefault(); });
      leiste.addEventListener("click", function (e) { e.stopPropagation(); });
      tbKnopf(leiste, "A\u2212", TB_WORTE.smaller, function () { tbZoom(-1); });
      tbKnopf(leiste, "A+", TB_WORTE.bigger, function () { tbZoom(1); });
      if (el.dataset.tbAlt) tbKnopf(leiste, "Aa", TB_WORTE.font, tbSchrift);
      tbKnopf(leiste, TB_WORTE.clear || "Clear", "", tbLeeren);
      tbKnopf(leiste, TB_WORTE.done || "Done", "Esc", tbZu);
    }

    feld.focus({ preventScroll: true });
    feld.setSelectionRange(feld.value.length, feld.value.length);
    feld.scrollTop = feld.scrollHeight;
    if (ROLLE === "speaker" && LSG_AUF) fit();
  }

  function tbZu() {
    var el = TB_OFFEN;
    if (!el) return;
    TB_OFFEN = null;   // first: removing the field raises a blur of its own
    var feld = el.querySelector(".ts-tb-feld");
    var oben = feld ? feld.scrollTop : 0;
    if (feld) feld.remove();
    if (TB_LEISTE) TB_LEISTE.remove();
    TB_LEISTE = null;
    delete el.dataset.offen;
    if (document.activeElement && el.contains(document.activeElement)) {
      document.activeElement.blur();
    }
    var a = el.querySelector(".ts-tb-ansicht");
    if (a) a.scrollTop = oben;
    leisteMalen();
  }

  function tbBauen() {
    if (CFG.accent) {
      document.documentElement.style.setProperty("--ts-tb-akzent", CFG.accent);
    }
    tbAlle().forEach(function (el) {
      var wirt = el.querySelector(".ts-tb");
      if (!wirt) return;
      wirt.appendChild(document.createElement("div")).className = "ts-tb-ansicht";
      el.style.setProperty("--tb-groesse", el.dataset.tbSize);
      el.style.setProperty("--tb-rand", el.dataset.tbInset);
      el.style.setProperty("--tb-ecke", el.dataset.tbRadius);
      if (el.dataset.tbColor) el.style.color = el.dataset.tbColor;
      el.setAttribute("role", "group");
      el.setAttribute("aria-label", (TB_WORTE.label || "Text box") + ": " + el.dataset.tbName);
      el.title = TB_WORTE.hint || "";
      el.addEventListener("click", function (e) {
        e.stopPropagation();
        if (el.dataset.bedienbar) tbAuf(el);
      });
      // In the speaker view the stage is a drawing surface, and the pen writes
      // over a box as well. There `zeichnen` tells a stroke from a tap.
      if (ROLLE !== "speaker") {
        el.addEventListener("pointerdown", function (e) { e.stopPropagation(); });
      }
      el.addEventListener("wheel", function (e) { e.stopPropagation(); }, { passive: true });
      el.addEventListener("keydown", function (e) {
        if (e.target !== el) return;
        if (e.key === "Enter") { e.preventDefault(); e.stopPropagation(); tbAuf(el); }
      });
      tbMalen(el.dataset.tbName);
    });
  }

  // The width of the box in points of the slide: the style sheet sizes the
  // text from it, in the stage and in every still image alike.
  function tbBreite(el, w) {
    if (w > 0) el.style.setProperty("--tb-breite", w);
  }

  // A box takes the pointer only while it is there to be seen.
  function tbStellen(si, schritt) {
    tbAlle().forEach(function (el) {
      var da = SLIDES[si].contains(el) && zustand(el, schritt) > 0;
      if (da) { el.dataset.bedienbar = "1"; el.tabIndex = 0; }
      else {
        delete el.dataset.bedienbar;
        el.removeAttribute("tabindex");
        if (TB_OFFEN === el) tbZu();
        else if (document.activeElement === el) el.blur();
      }
    });
  }

  function tbStandbild(wurzel) {
    wurzel.querySelectorAll(".ts-tb-feld,.ts-tb-leiste").forEach(function (x) { x.remove(); });
    wurzel.querySelectorAll(".ts-textbox").forEach(function (el) {
      delete el.dataset.offen;
      delete el.dataset.bedienbar;
      el.removeAttribute("tabindex");
      el.removeAttribute("title");
    });
  }

  // A press outside an open box closes it, and that is all it does: it must
  // not page on at the same time. In the speaker view only the stage swallows
  // it, so that a button beside it works at the first press.
  addEventListener("pointerdown", function (e) {
    TB_SCHLUCK = false;
    if (!TB_OFFEN || TB_OFFEN.contains(e.target)) return;
    // Notiz und Loesung liegen beim Schreiben daneben: Wer dort rollt oder
    // zudeckt, ist mit dem Feld nicht fertig. Und im Kopf schliesst erst der
    // Klick (`kopfBauen`): Er ordnet sich dabei um, und beim Finger traefe der
    // Klick sonst, was dann unter ihm liegt.
    if (ROLLE === "speaker" && e.target.closest(".ts-sp-notizkasten,.ts-sp-loesung,.ts-sp-zeile,.ts-sp-blatt")) return;
    var t = e.target;
    var anderes = (t.closest && t.closest(".ts-textbox,.ts-gap")) ||
      (ROLLE === "speaker" && B.contains(t) && lueckeUnter(e.clientX, e.clientY));
    var aufBuehne = ROLLE !== "speaker" || B.contains(t);
    tbZu();
    if (!anderes && aufBuehne) {
      TB_SCHLUCK = true;
      e.stopPropagation();
      e.preventDefault();
    }
  }, true);
  addEventListener("click", function (e) {
    if (!TB_SCHLUCK) return;
    TB_SCHLUCK = false;
    e.stopImmediatePropagation();
    e.preventDefault();
  }, true);

  // ── Schreibflaechen, Luecken, Tafel ────────────────────────────────────────
  //
  // Eine Flaeche (`.ts-surface`) und eine Luecke (`.ts-gap`) sind Traeger wie
  // eine Folie: ihre Striche stehen in derselben Liste, mit `flaeche:<Name>`.
  // Der Name kommt immer aus dem HTML. Was eine Luecke sonst zeigt, steht im
  // Dokument unter `luecken`, eine Tafel unter `tafeln`; beides aendert nur
  // `eintragSetzen`. Gezeichnet wird auf der Tafel in dieselbe Ebene wie auf der
  // Folie (`#ts-ink`), sie selbst ist nur Papier darunter.
  var FL = [], FL_NACH = Object.create(null);
  // Was der eingefrorene Saal davon zeigt: {l Luecken, s Striche je Traeger,
  // t Tafel, g ihr Grund}; nach einem Neuladen statt `s` nur `i`, die Kennungen.
  // Mit `leer` steht da gar nichts Geschriebenes, auch nicht auf der Folie.
  var FL_FROST = null;
  var TAFEL_EL = document.getElementById("ts-tafel");
  var TAFEL = null;            // die offene; das letzte Wort hat die Buehne
  var TAFEL_LETZT = null;      // die zuletzt offene, seit die Klasse gewaehlt ist
  var TAFEL_VOR = null;        // Werkzeug und Farbe vor dem Oeffnen
  var TAFEL_NR = 0, TAFEL_ZEIT = 0;
  var TAFEL_GRUND = { karo: ["squares", "Squares"], linien: ["lines", "Lines"], punkte: ["dots", "Dots"],
                      koordinaten: ["axes", "Axes"], leer: ["blank", "Blank"] };

  // Eintraege, die ein Pult feldweise aendert. `pruefe` gibt, was davon taugt,
  // `zeige` malt es. Eine weitere Art braucht nur hier ihre Zeile.
  var EINTRAG = {
    luecken: { zeige: function (id) { lueckenNeu(id); }, pruefe: function (e) {
      if (typeof e.auf !== "boolean") delete e.auf;
      if (typeof e.t === "string") e.t = e.t.replace(/[\r\n\t]+/g, " ").slice(0, 200); else delete e.t;
      return e;
    } },
    tafeln: { muster: TAFEL_MUSTER, zeige: function () { tafelMalen(); leisteMalen(); }, pruefe: function (e) {
      if (!TAFEL_GRUND[e.grund]) e.grund = "leer";
      if (!nameGut(e.nach)) e.nach = "";
      e.nr = e.nr > 0 ? Math.round(+e.nr) || 1 : 1;
      return e;
    } }
  };
  function eintragPruefen(b, e) {
    if (typeof e.weg !== "boolean") delete e.weg;
    return EINTRAG[b].pruefe(e);
  }
  function eintragMischen(st, b, id, w) {
    var o = EINTRAG[b];
    if (!o || !w || typeof w !== "object" || !(o.muster ? o.muster.test(id) : nameGut(id))) return null;
    var alt = st.dok[b][id], e = eintragPruefen(b, Object.assign({}, alt, w));
    e.r = (alt && +alt.r || 0) + 1; e.von = FENSTER;
    st.dok[b][id] = e;
    dokAnders(st);
    return e;
  }
  // Am Pult gilt es sofort und geht als Bitte hinaus, nur mit dem Geaenderten.
  // Bis die Buehne sie bestaetigt, haelt `BITTEN` die eigenen Felder fest: Ein
  // Echo, das sie noch nicht kennt, deckte eine Luecke sonst kurz wieder zu.
  var BITTEN = Object.create(null), BITTE_NR = 0;
  function eintragSetzen(b, id, w) {
    if (b === "sammlungen") return saBitte(id, w);
    if (ROLLE !== "speaker" && KL.z === "laedt") return false;
    var e = eintragMischen(ST, b, id, w), s = b + "/" + id;
    if (!e) return false;
    stromAus();
    if (ROLLE === "speaker") {
      var n = ++BITTE_NR;
      if (sende("eintrag", { b: b, id: id, w: w, n: n }) && SYNC) {
        BITTEN[s] = { n: n, w: Object.assign({}, (BITTEN[s] || {}).w, w) };
      }
    } else {
      sende("eintrag", { b: b, id: id, w: e });
      // Hier im Saal selbst getippt: das soll auch dastehen.
      if (FL_FROST && b === "luecken") FL_FROST.l[id] = kopie(e);
    }
    eintragDa(b, id);
    return true;
  }
  function eintragDa(b, id) {
    EINTRAG[b].zeige(id);
    EINTRAG_HOERER.forEach(function (h) {
      if (h.b === b) try { h.fn(id, ST.dok[b][id]); } catch (x) { console.error(x); }
    });
  }
  var EINTRAG_HOERER = [];
  horch("eintrag", function (d) {
    var b = d.b, id = d.id, w = d.w, s = b + "/" + id;
    if (!Object.prototype.hasOwnProperty.call(EINTRAG, b) || !w || typeof w !== "object") return;
    if (b === "sammlungen") { saHorch(d); return; }
    if (ROLLE !== "speaker") {
      w = Object.assign({}, w); delete w.r; delete w.von;
      var alt = ST.dok[b][id];
      // Ohne Leitung getippt, und hier steht inzwischen etwas anderes.
      if (d.nach && b === "luecken" && typeof w.t === "string" && alt && alt.t && alt.t !== w.t) {
        ST.dok.verdraengt = ST.dok.verdraengt.concat({ art: "luecke", name: id, t: alt.t, zeit: zeitStempel() }).slice(-20);
      }
      var e = eintragMischen(ST, b, id, w);
      if (!e) return;
      eintragDa(b, id);
      sende("eintrag", { b: b, id: id, w: e, an: d.wer, n: d.n });
      return;
    }
    if (!(EINTRAG[b].muster ? EINTRAG[b].muster.test(id) : nameGut(id))) return;
    var offen = BITTEN[s], neu = eintragPruefen(b, Object.assign({}, w));
    if (offen && d.an === FENSTER && d.n >= offen.n) { delete BITTEN[s]; offen = null; }
    if (!eintragNeuer(neu, ST.dok[b][id])) return;
    if (offen) Object.assign(neu, offen.w);
    ST.dok[b][id] = neu;
    dokAnders(ST);
    eintragDa(b, id);
  });

  // ── Einfrieren ──
  function flEinfrieren(leer) {
    var s = Object.create(null);
    if (leer) { FL_FROST = { l: Object.create(null), s: s, t: null, g: "", leer: 1 }; return; }
    FL.forEach(function (el) { var an = "flaeche:" + el.dataset.flName; s[an] = sicht(an).slice(); });
    if (TAFEL) s["tafel:" + TAFEL] = sicht("tafel:" + TAFEL).slice();
    FL_FROST = { l: kopie(ST.dok.luecken), s: s, t: TAFEL, g: TAFEL ? ST.dok.tafeln[TAFEL].grund : "" };
  }
  // Die Striche selbst: Bis zum Neuladen kann an ihnen radiert worden sein.
  function flFrostMerken() {
    var s = {};
    for (var an in FL_FROST.s) s[an] = FL_FROST.s[an].map(strichDraht);
    return { l: FL_FROST.l, s: s, t: FL_FROST.t, g: FL_FROST.g, leer: FL_FROST.leer };
  }
  function flFrostErinnern(o) {
    var s = Object.create(null);
    for (var an in o.s) s[an] = o.s[an].map(strichPruefen).filter(Boolean).map(strichAus);
    FL_FROST = { l: verzeichnis(o.l), s: s, t: o.t, g: o.g, leer: o.leer };
    tafelMalen();
  }
  function flStriche(an) { return FL_FROST ? FL_FROST.s[an] || [] : sicht(an); }
  function flLuecke(name) { return (FL_FROST ? FL_FROST.l : ST.dok.luecken)[name] || {}; }
  // Welche Tafel hier zu sehen ist; am Pult und ohne Frost die offene.
  function tafelHier() { return FL_FROST ? FL_FROST.t || null : TAFEL; }

  // ── Malen ──
  function lueckeOffen(el, schritt) {
    if (!el.querySelector(".ts-gap-loesung")) return false;
    var auf = flLuecke(el.dataset.flName).auf;
    return typeof auf === "boolean" ? auf : !!el.dataset.gapAuf && activeAt(el.dataset.gapAuf, schritt);
  }
  // Alle Flaechen und Luecken unter `wurzel` auf den Stand des Schritts. Fuer die
  // Folie selbst, fuer jedes Standbild und, mit `papier`, fuer den Druck.
  function lueckenStellen(wurzel, schritt, papier) {
    if (!FL.length) return;
    wurzel.querySelectorAll(".ts-surface,.ts-gap").forEach(function (el) {
      var fl = el.querySelector(".ts-fl"), an = "flaeche:" + el.dataset.flName;
      var gap = el.classList.contains("ts-gap"), offen = gap && lueckeOffen(el, schritt);
      fl.querySelectorAll("svg").forEach(function (x) { x.remove(); });
      if (gap) {
        el.toggleAttribute("data-auf", offen);
        el.setAttribute("aria-pressed", String(offen));
        el.setAttribute("aria-label", lueckenName(el) + ", " + (offen
          ? wort("gapOpen", "revealed") + (el.dataset.gapText ? ": " + el.dataset.gapText : "")
          : wort("gapCovered", "covered") + (flLuecke(el.dataset.flName).t ? ": " + flLuecke(el.dataset.flName).t : "")));
        var l = el.querySelector(".ts-gap-loesung");
        if (l) l.setAttribute("aria-hidden", String(!offen));
      }
      var svg = offen ? [] : tinteSvg(an, "ts-fltinte", papier, flStriche(an));
      svg.reverse().forEach(function (x) { flMass(x, fl); fl.insertBefore(x, fl.firstChild); });
      var t = gap && !offen && flLuecke(el.dataset.flName).t;
      if (gap) el.toggleAttribute("data-voll", offen || svg.length > 0 || !!(t && t.trim()));
      if (t && t.trim()) fl.insertBefore(lueckenText(el, fl, t.trim()), fl.firstChild);
    });
  }
  // Der Kasten zaehlt in seinen eigenen Punkten; liefe der Strich in denen der
  // Folie, laege er im zweiten gleichnamigen anderswo.
  function flMass(svg, fl) { svg.setAttribute("viewBox", "0 0 " + fl.dataset.w + " " + fl.dataset.h); }
  var FL_STIFT = null;
  function lueckenText(el, fl, t) {
    var svg = document.createElementNS(NS, "svg"), x = document.createElementNS(NS, "text"), g = +el.dataset.gapSize || 20;
    var w = +fl.dataset.w, h = +fl.dataset.h, z = 1;
    flMass(svg, fl);
    svg.setAttribute("class", "ts-gap-text");
    // Zu breit: bis auf 60 Prozent kleiner, dann gekuerzt, wie auf Papier.
    FL_STIFT = FL_STIFT || document.createElement("canvas").getContext("2d");
    FL_STIFT.font = g + "px " + getComputedStyle(B).fontFamily;
    var breit = function (s) { return FL_STIFT.measureText(s).width; };
    if (breit(t) > w) {
      z = Math.max(.6, w / breit(t));
      if (breit(t) * z > w * 1.001) {
        for (var c = Array.from(t); c.length && breit(c.join("") + "…") * z > w;) c.pop();
        t = c.join("") + "…";
      }
      // Die Schrift des Systems laeuft klein etwas weiter, als gemessen.
      x.setAttribute("textLength", w);
      x.setAttribute("lengthAdjust", "spacingAndGlyphs");
    }
    x.setAttribute("x", w / 2);
    x.setAttribute("y", el.dataset.gapBase ? h - el.dataset.gapBase : h / 2);
    if (!el.dataset.gapBase) x.setAttribute("dominant-baseline", "central");
    x.setAttribute("text-anchor", "middle");
    x.setAttribute("font-size", (g * z).toFixed(2));
    x.setAttribute("fill", el.dataset.gapColor || "#1c1d20");
    x.textContent = t;
    svg.appendChild(x);
    return svg;
  }
  function lueckenName(el) { return gross(wort("gap", "gap")) + " " + el.dataset.flNr; }
  // Ein laufender Strich, je Buendel ein Attribut wie auf der Folie.
  function flLinie(s) {
    if (FL_FROST) return;
    (FL_NACH[s.an.slice(8)] || []).forEach(function (el) {
      if (!SLIDES[tinteFolie()].contains(el) || el.hasAttribute("data-auf")) return;
      var fl = el.querySelector(".ts-fl"), svg = fl.querySelector(".ts-fltinte" + (s.m ? "[data-marker]" : ":not([data-marker])"));
      if (!svg) {
        svg = tinteLeer(s.m, s.an);
        svg.setAttribute("class", "ts-fltinte");
        flMass(svg, fl); svg.tsK = Object.create(null);
        fl.insertBefore(svg, s.m ? fl.firstChild : null);
        el.dataset.voll = "";
      }
      svg.tsK[s.i] = tinteStrich(s, svg, svg.tsK[s.i]);
    });
  }
  // Die laufende Folie und was man davon verkleinert sieht.
  function flZeigen() {
    if (!STEPS[current]) return;
    lueckenStellen(SLIDES[STEPS[current].slide], STEPS[current].step);
    if (FL.length || TAFEL_EL) bilderTinte();
    leisteMalen();
  }
  function lueckenNeu(name) {
    // Ein Feld, in das gerade jemand tippt, bekommt mit, was der andere schrieb.
    var f = TB_OFFEN && TB_OFFEN.dataset.flName === name && TB_OFFEN.querySelector("input");
    if (f && f.value !== (flLuecke(name).t || "")) f.value = flLuecke(name).t || "";
    flZeigen();
  }

  function lueckenBauen() {
    SLIDES.forEach(function (f) {
      FL.push.apply(FL, f.querySelectorAll(".ts-surface,.ts-gap"));
      // Die Nummern aus dem Objektplatz, nur wo es dort mehrere gibt.
      var l = f.querySelectorAll(".ts-gap-loesung");
      if (ROLLE === "speaker" && l.length > 1) l.forEach(function (x) {
        var n = bau("span", "ts-gap-nr", x.parentNode);
        n.textContent = x.parentNode.dataset.flNr;
        n.style.color = x.parentNode.dataset.gapColor || "";
      });
    });
    FL.forEach(function (el) {
      var n = el.dataset.flName;
      (FL_NACH[n] || (FL_NACH[n] = [])).push(el);
      if (!el.classList.contains("ts-gap")) {
        el.setAttribute("role", "img");
        el.setAttribute("aria-label", wort("area", "Drawing area") + (el.dataset.flFrei ? " " + n : ""));
        return;
      }
      el.setAttribute("role", "button");
      // Ein Klick nimmt keinen Fokus: Die Leertaste danach soll blaettern.
      el.addEventListener("mousedown", function (e) { if (TB_OFFEN !== el) e.preventDefault(); });
      el.addEventListener("click", function (e) {
        if (ROLLE === "speaker") return;       // dort entscheidet `zeichnen`
        e.stopPropagation();
        if (el.dataset.bedienbar && TB_OFFEN !== el) lueckeTun(el);
      });
      el.addEventListener("keydown", function (e) {
        if (e.target !== el || (e.key !== "Enter" && e.key !== " ")) return;
        e.preventDefault(); e.stopPropagation();
        if (!e.repeat) lueckeTun(el);
      });
    });
    if (TAFEL_EL) TAFEL_EL.setAttribute("role", "region");
  }
  // Zu bedienen ist nur, was auf der Folie steht; davor liegt vielleicht die Tafel.
  function lueckenBedienbar(si, schritt) {
    FL.forEach(function (el) {
      if (!el.classList.contains("ts-gap")) return;
      if (SLIDES[si].contains(el) && zustand(el, schritt) > 0) { el.dataset.bedienbar = "1"; el.tabIndex = 0; }
      else {
        delete el.dataset.bedienbar;
        el.removeAttribute("tabindex");
        if (TB_OFFEN === el) tbZu();
      }
    });
  }
  function lueckeTun(el) {
    var offen = lueckeOffen(el, STEPS[current].step), n = el.dataset.flName;
    if (el.dataset.gapTap === "type" && !offen) { lueckeTippen(el); return; }
    if (el.querySelector(".ts-gap-loesung")) eintragSetzen("luecken", n, { auf: !offen });
  }
  // Ein einzeiliges Feld in der Luecke. Fuer den Rest der Laufzeit ist es ein
  // offenes Textfeld: Der Klick daneben schliesst es, der Kopf zeigt „Fertig“.
  function lueckeTippen(el) {
    if (TB_OFFEN === el || (ROLLE !== "speaker" && KL.z === "laedt")) return;
    tbZu();
    if (ROLLE === "speaker") { LSG_FELD = el.dataset.flName; }
    TB_OFFEN = el;
    el.dataset.offen = "1";
    leisteMalen();
    var n = el.dataset.flName, f = document.createElement("input");
    f.type = "text"; f.maxLength = 200; f.autocomplete = "off"; f.spellcheck = false;
    f.className = "ts-tb-feld ts-gap-feld";
    f.setAttribute("aria-label", lueckenName(el));
    f.value = flLuecke(n).t || "";
    f.style.fontSize = "calc(100cqw * " + (+el.dataset.gapSize || 20) + " / " + el.querySelector(".ts-fl").dataset.w + ")";
    f.style.color = el.dataset.gapColor || "";
    f.addEventListener("input", function () { eintragSetzen("luecken", n, { t: f.value.slice(0, 200) }); });
    f.addEventListener("keydown", function (e) {
      e.stopPropagation();
      if (!e.isComposing && (e.key === "Enter" || e.key === "Escape")) { e.preventDefault(); tbZu(); }
    });
    f.addEventListener("blur", function () {
      setTimeout(function () { if (TB_OFFEN === el && document.activeElement !== f) tbZu(); }, 0);
    });
    el.querySelector(".ts-fl").appendChild(f);
    f.focus({ preventScroll: true });
    if (ROLLE === "speaker" && LSG_AUF) fit();
  }

  // ── Wohin geschrieben wird ──
  // Was auf der laufenden Folie beschrieben werden kann, eine offene Luecke nicht.
  function flOffen() {
    var st = STEPS[current];
    if (TAFEL || !st) return [];
    return FL.filter(function (el) {
      return SLIDES[st.slide].contains(el) && zustand(el, st.step) > 0 && !el.hasAttribute("data-auf");
    });
  }
  // Die Tafel, oder die Folie und alles, was darauf zu beschreiben ist. Fuer
  // `z`, `x` und den Radierer.
  function traegerMenge() {
    return [{ an: traegerHier() }].concat(flOffen().map(function (el) {
      return { an: "flaeche:" + el.dataset.flName, el: el };
    }));
  }
  function strichMenge() {
    var an = Object.create(null);
    traegerMenge().forEach(function (z) { an[z.an] = 1; });
    return { an: an, l: ST.liste.filter(function (s) { return an[s.an]; }) };
  }
  // Der letzte Strich auf der Tafel oder der Folie ohne `ids`, samt den Flaechen, die
  // gerade nicht zu sehen sind.
  function strichZuletzt(ids) {
    var an = Object.create(null), i = "";
    an[traegerHier()] = 1;
    if (!TAFEL) FL.forEach(function (el) { if (SLIDES[STEPS[current].slide].contains(el)) an["flaeche:" + el.dataset.flName] = 1; });
    ST.liste.forEach(function (s) { if (an[s.an] && ids.indexOf(s.i) < 0) i = s.i; });
    return i;
  }
  // Wo ein Traeger liegt: Ecke und das, was ein Ganzes seiner Bruchteile misst.
  // Bei jedem Ereignis neu, die Kamera faehrt vielleicht gerade.
  function ortVon(z) {
    var fl = z.el && z.el.querySelector(".ts-fl"), r = (fl || B).getBoundingClientRect(), m = traegerMass(z.an);
    return { x: r.left, y: r.top, b: fl ? r.width * m[0] / fl.dataset.w : r.width,
             h: fl ? r.height * m[1] / fl.dataset.h : r.height, r: r };
  }
  function mitteWeg(r, x, y) { return Math.hypot(x - r.left - r.width / 2, y - r.top - r.height / 2); }
  function naechste(els, x, y, zone) {
    var gut = null, weit = Infinity;
    els.forEach(function (el) {
      var r = el.getBoundingClientRect(), z = zone(r), w = mitteWeg(r, x, y);
      if (r.width && x >= r.left - z[0] && x <= r.right + z[0] && y >= r.top - z[1] && y <= r.bottom + z[1] && w < weit) { gut = el; weit = w; }
    });
    return gut;
  }
  // Zum Antippen mindestens 44 px, zum Schreiben nur das Rechteck und etwas Rand:
  // Mit einer Zone fuer beides finge die Luecke Striche, die daneben gehoeren.
  function lueckeUnter(x, y) {
    if (TAFEL || !STEPS[current]) return null;
    return naechste(FL.filter(function (el) { return el.dataset.bedienbar; }), x, y, function (r) {
      return [Math.max(0, 22 - r.width / 2), Math.max(0, 22 - r.height / 2)];
    });
  }
  var FL_KLEBT = null;   // {el, t}: wo gerade ein Strich endete
  // Der Marker schreibt nie in eine Luecke: Sie gaelte sonst als beschrieben.
  function traegerUnter(x, y, marker) {
    var da = flOffen().filter(function (el) { return !marker || !el.classList.contains("ts-gap"); }), el = naechste(da, x, y, function () { return [6, 6]; });
    // i-Punkte und Bruchstriche liegen oft knapp daneben.
    if (!el && FL_KLEBT && Date.now() - FL_KLEBT.t < 1500 && da.indexOf(FL_KLEBT.el) >= 0) {
      el = naechste([FL_KLEBT.el], x, y, function (r) { return [r.height, r.height]; });
    }
    return el ? { an: "flaeche:" + el.dataset.flName, el: el } : { an: traegerHier() };
  }
  // Liegt in dem Kasten schon ein Strich, sein eigener oder einer der Folie?
  function beschrieben(el) {
    if (el.dataset.flName && sicht("flaeche:" + el.dataset.flName).length) return true;
    var r = el.getBoundingClientRect(), o = B.getBoundingClientRect();
    return sicht(traeger(tinteFolie())).some(function (s) {
      return !s.m && s.punkte.some(function (p) {
        var x = o.left + p.x * o.width, y = o.top + p.y * o.height;
        return x >= r.left && x <= r.right && y >= r.top && y <= r.bottom;
      });
    });
  }

  // ── Tafel ──
  function tafelVoll(id) { return sicht("tafel:" + id).length > 0; }
  function tafelListe() {
    var t = ST.dok.tafeln;
    function wo(id) { var i = SCHLUESSEL.indexOf(t[id].nach); return i < 0 ? 1e9 : i; }
    return Object.keys(t).filter(function (id) { return id === TAFEL || tafelVoll(id); })
      .sort(function (a, b) { return wo(a) - wo(b) || t[a].nr - t[b].nr; });
  }
  function tafelnZu(i) { return tafelListe().filter(function (id) { return ST.dok.tafeln[id].nach === SCHLUESSEL[i]; }); }
  function tafelGrund(id, grund, wohin) {
    var v = document.querySelector('.ts-tafel-grund[data-grund="' + (grund || (ST.dok.tafeln[id] || {}).grund) + '"]');
    wohin.style.background = TAFEL_EL.dataset.papier;
    if (v) { wohin.appendChild(v.content.cloneNode(true)); namenEindeutig(wohin); }
  }
  function tafelMalen() {
    if (!TAFEL_EL) return;
    var id = tafelHier(), g = id && (FL_FROST ? FL_FROST.g : (ST.dok.tafeln[id] || {}).grund), l = tafelListe();
    if (TAFEL_EL.dataset.grund !== (g || "")) {
      TAFEL_EL.textContent = "";
      if (id) tafelGrund(id, g, TAFEL_EL);
      TAFEL_EL.dataset.grund = g || "";
    }
    TAFEL_EL.toggleAttribute("data-on", !!id);
    TAFEL_EL.setAttribute("aria-label", wort("boardCount", "Board {} of {}").replace("{}", l.indexOf(id) + 1).replace("{}", l.length));
    SLIDES.forEach(function (f) { f.toggleAttribute("inert", !!id); });
    tinteStand();
  }
  // Hier umgestellt, ohne es weiterzusagen.
  function tafelStellen(id) {
    if (id === TAFEL) return;
    zugAus(); tbZu();
    TAFEL = id;
    if (id) TAFEL_LETZT = id;
    tafelMalen();
    if (!id && TAFEL_VOR) {
      var v = TAFEL_VOR;
      TAFEL_VOR = null;
      FARBE = v.f; MALWERK = v.w; modusSetzen(v.m);
    } else if (ELN.k) farbeSetzen(FARBE);
    saNachSchritt(true);
    leisteMalen();
    sprecherStand();
  }
  function tafelSagen(id) {
    var alt = TAFEL;
    if (id && !ST.dok.tafeln[id]) return;
    if (id) slKarteZu();
    tafelStellen(id);
    // Leer verlassen, war sie nie da.
    if (alt && alt !== id && !tafelVoll(alt)) eintragSetzen("tafeln", alt, { weg: true });
    TAFEL_ZEIT = Date.now();
    stromAus();
    sende("tafel", { t: id, n: ++TAFEL_NR });
  }
  function tafelNeu() {
    var t = ST.dok.tafeln, n = 0, grund = "karo", nr = 0, id;
    if (ROLLE !== "speaker" && KL.z === "laedt") return;
    tafelListe().forEach(function (i) { if (t[i].nr > nr) { nr = t[i].nr; grund = t[i].grund; } });
    if (t[TAFEL_LETZT]) grund = t[TAFEL_LETZT].grund;
    do id = "tafel-" + FENSTER + "-" + ++n; while (t[id]);
    eintragSetzen("tafeln", id, { nach: SCHLUESSEL[tinteFolie()], nr: nr + 1, grund: grund });
    tafelOeffnen(id);
  }
  function tafelOeffnen(id) {
    var neu = !TAFEL && ROLLE === "speaker", vor = neu ? { m: MODUS, f: FARBE, w: MALWERK } : TAFEL_VOR;
    tafelSagen(id);
    TAFEL_VOR = vor;
    if (neu && MODUS !== "stift") modusSetzen("stift");
  }
  // Das erste Oeffnen nach der Klassenwahl gibt immer eine leere: Nie steht das
  // Bild der letzten Stunde ungefragt vor der Klasse.
  function tafelTaste() {
    if (!TAFEL_EL || !STEPS[current]) return;
    if (TAFEL) tafelSagen(null);
    else if (TAFEL_LETZT && ST.dok.tafeln[TAFEL_LETZT] && tafelVoll(TAFEL_LETZT)) tafelOeffnen(TAFEL_LETZT);
    else tafelNeu();
  }
  horch("tafel", function (d) {
    if (ROLLE === "speaker") {
      // Das Echo auf einen Druck, dem schon der naechste folgte.
      if (d.an === FENSTER && d.n < TAFEL_NR) return;
      if (d.t === null || ST.dok.tafeln[d.t]) tafelStellen(d.t);
      return;
    }
    var e = TAFEL_EL && TAFEL_MUSTER.test(d.t) && ST.dok.tafeln[d.t];
    if (KL.z !== "laedt" && (d.t === null || (e && (!e.weg || tafelVoll(d.t))))) tafelStellen(d.t);
    sende("tafel", { t: TAFEL, an: d.wer, n: d.n });
  });
  // Weiter und zurueck, gleich womit: Von der Tafel geht es erst auf die Folie.
  function blaettern(um) {
    if (TAFEL) { tafelSagen(null); return; }
    if (slKarteZu()) return;
    if (um < 0 || !adPfeil()) goto(current + um);
  }

  function lueckenHier() {
    var st = STEPS[current], da = Object.create(null);
    return !st || TAFEL ? [] : FL.filter(function (el) {
      var n = el.dataset.flName;
      return SLIDES[st.slide].contains(el) && el.querySelector(".ts-gap-loesung") && !da[n] && (da[n] = 1);
    }).map(function (el) {
      return { n: el.dataset.flName, nr: +el.dataset.flNr, el: el, da: zustand(el, st.step) > 0, auf: lueckeOffen(el, st.step) };
    });
  }
  // An der Kachel der Uebersicht, am Pult zum Antippen.
  function tafelnZaehlen() {
    minis.forEach(function (m, i) {
      var k = OVERVIEW.children[i].querySelector(".ts-mini-tafeln"), t = tafelnZu(i);
      if (!k && t.length) {
        k = bau(ROLLE === "speaker" ? "button" : "span", "ts-mini-tafeln", OVERVIEW.children[i].querySelector(".ts-mini-schild"));
        if (ROLLE === "speaker") k.addEventListener("click", function (e) {
          e.stopPropagation();
          var l = tafelnZu(i);
          OVERVIEW.removeAttribute("data-on");
          goto(STEPS.findIndex(function (s) { return s.slide === i; }), true);
          tafelOeffnen(l[l.length - 1]);
        });
      }
      if (!k) return;
      k.hidden = !t.length;
      k.textContent = t.length === 1 ? wort("boardMore", "+ 1 board") : wort("boardsMore", "+ {} boards").replace("{}", t.length);
    });
  }

  // ── Werte der Klasse ───────────────────────────────────────────────────────
  //
  // Eine Sammlung nimmt auf, was die Klasse misst oder zaehlt; Tabelle und
  // Diagramm (`.ts-data`) zeigen sie. Sie steht im Dokument der Klasse unter
  // `sammlungen`, das letzte Wort hat die Buehne:
  //
  //   {r, von, gezeigt, heute, ansicht: {prozent, gerade, bis}, phase,
  //    eintraege: {<Kennung>: {r, von, nr, g, q, zn, ger, ab, roh, w, st, weg}}}
  //
  // `roh` ist, was getippt wurde, `w` die Zahl dazu; die rechnet immer der aus,
  // der sie bekommt. Ein Pult schickt nur, was sich aendert, und malt erst, wenn
  // die Buehne den ganzen Eintrag zurueckschickt: Zwei Pulte schreiben so
  // verschiedene Felder derselben Gruppe, und keines ueberschreibt das andere.
  // Nicht gezeigte Werte stehen auf der Buehne in keinem Knoten.
  var DA = [], DA_DEF = Object.create(null), DA_GEO = Object.create(null);
  var DA_FROST = null;         // `sammlungen`, wie der eingefrorene Saal sie zeigt
  var DA_MAX = 500, DW = SPW.values || {};
  function dw(k) {
    var i = 1, a = arguments;
    return String(DW[k] || k).replace(/\{\}/g, function () { return i < a.length ? a[i++] : ""; });
  }
  function daStand(n) { return (DA_FROST || ST.dok.sammlungen)[n] || {}; }
  function daGruppe(def, g) { return def.gz != null ? def.w.gruppe.replace("{}", g) : g; }
  function daFeld(f) { return f.l + (f.e ? " (" + f.e + ")" : ""); }
  function daText(x, k) { return String(+x.toFixed(6)).replace("-", "\u2212").replace(".", k); }

  // <rechnung>
  // Dieselben Regeln stehen in src/rechnung.typ: Papier rechnet dort, der
  // Browser hier, und beide muessen dieselbe Liste herausbekommen. Wer eine
  // Regel aendert, aendert beide; `pruefe-rechnung.js` vergleicht sie und liest
  // diesen Abschnitt zwischen den beiden Marken.
  // Kein `pow`, `log`, `toFixed` oder `Math.round` auf Messwerte.
  const ZEHN = [1e-6, 1e-5, 1e-4, 1e-3, 1e-2, 1e-1, 1, 10, 100, 1e3, 1e4, 1e5, 1e6, 1e7, 1e8, 1e9, 1e10, 1e11, 1e12];
  const ZAHL = /^[+\-−]?[0-9]{1,9}([.,][0-9]{1,6})?$/;
  const daZahl = (roh) => {
    if (typeof roh !== "string") return null;
    const s = roh.trim();
    return ZAHL.test(s) ? Number(s.replace(",", ".").replace("−", "-").replace("+", "")) : null;
  };
  const daFest = (x, d, k) => {
    const n = Math.floor(Math.abs(x) * ZEHN[6 + d] + 0.5);
    let s = String(n);
    while (s.length <= d) s = "0" + s;
    const t = d === 0 ? s : s.slice(0, -d) + k + s.slice(-d);
    return x < 0 && n > 0 ? "−" + t : t;
  };
  const daDrei = (x, k) => {
    const a = Math.abs(x);
    if (a < 0.0000005) return "0";
    let n = -4;
    for (let i = -4; i < 13; i++) if (a >= ZEHN[6 + i]) n = i;
    return daFest(x, Math.min(6, Math.max(0, 2 - n)), k);
  };
  const daMass = (x) => {
    const a = Math.abs(x) * 1000, n = Math.floor(a), m = a - n >= 0.5 ? n + 1 : n;
    return (x < 0 ? -m : m) / 1000;
  };
  const daSkala = (lo, hi) => {
    const roh = (hi - lo) / 5;
    for (let k = -6; k < 13; k++) for (const m of [1, 2, 5]) {
      const st = m * ZEHN[6 + k];
      if (st >= roh * 0.999999) {
        return { k, st, a: Math.floor(lo / st + 0.000001), b: Math.ceil(hi / st - 0.000001) };
      }
    }
    return null;
  };
  // Fuer ganze Zahlen nie feiner als eins.
  const daTeilung = (lo, hi, ganz) => {
    const s = daSkala(lo, hi);
    return ganz && s.k < 0 && hi - lo >= 1 ? { k: 0, st: 1, a: Math.floor(lo + 0.000001), b: Math.ceil(hi - 0.000001) } : s;
  };
  const daAusgleich = (p, art) => {
    let a = 0, b = 0;
    if (art === "proportional") {
      for (const q of p) { a += q[0] * q[1]; b += q[0] * q[0]; }
      return b === 0 ? null : { m: a / b, b: 0 };
    }
    // Lauter gleiche x: Die Summe unten ist dann nicht null, sondern Rundungsrest.
    if (p.every((q) => q[0] === p[0][0])) return null;
    let sx = 0, sy = 0;
    for (const q of p) { sx += q[0]; sy += q[1]; }
    const mx = sx / p.length, my = sy / p.length;
    for (const q of p) { const d = q[0] - mx; a += d * (q[1] - my); b += d * d; }
    if (b === 0) return null;
    const m = a / b;
    return { m, b: my - m * mx };
  };
  // Die Eintraege, geordnet und eingeordnet: z Zahlen je Feld, i Platz der
  // Gruppe, voll, aus, heute, sicht. Gruppen, die das Deck nicht kennt, fehlen,
  // und was aus einer Zeit mit `multiple` uebrig ist, wenn es sie nicht mehr gibt.
  const daEintraege = (def, s) => {
    const alle = def.g ? def.g.length : 0;
    const heute = def.gz == null ? alle : Math.min(alle, s.heute ?? alle);
    const bis = (s.ansicht || {}).bis ?? -1;
    return Object.entries(s.eintraege || {})
      .filter(([, e]) => e.weg !== true)
      .map(([id, e]) => {
        const name = e.g ?? null, p = def.g && name !== null ? def.g.indexOf(name) : -1;
        const i = p < 0 ? null : p, roh = e.roh || {};
        const z = def.f.map((f) => daZahl(roh[f.n])), da = i === null || i < heute;
        return { id, nr: e.nr ?? 0, name, i, z, roh: def.f.map((f) => roh[f.n] ?? null),
                 voll: z.every((v) => v !== null), aus: e.st === "aus", heute: da,
                 sicht: da && (bis < 0 || (i !== null && i < bis)) };
      })
      .sort((a, b) => a.nr - b.nr || (a.id < b.id ? -1 : a.id > b.id ? 1 : 0))
      .filter((x) => def.m ? !def.g || x.i !== null || x.name === null
        : !def.g ? x.id === "e" : x.i !== null && x.id === "g:" + x.name);
  };
  const daGueltig = (e) => e.voll && !e.aus && e.sicht;

  const daListe = (art, def, geo, s, papier) => {
    const zeig = s.gezeigt === true;
    if (papier && !zeig) s = {};
    const ansicht = s.ansicht || {}, alle = daEintraege(def, s), gut = alle.filter(daGueltig);
    const g = geo.g, L = [];
    const summeVon = (j) => { let a = 0; for (const e of gut) a += e.z[j]; return a; };
    const einsetzen = (wort, n) => wort.replaceAll("{}", String(n));

    const passend = (gr, t, b) => daMass(Math.min(gr, Math.max(gr * 0.5, b / ([...t].length * 0.56))));

    if (art === "tab") {
      const text = (r) => r.trim().replace(",", def.k).replace(".", def.k).replace("-", "−").replace("+", "");
      const summen = geo.summe && zeig && gut.length ? def.f.map((_, j) => daFest(summeVon(j), 0, def.k)) : [];
      // Alle Zahlen gleich gross, und so, dass die laengste in ihre Spalte passt.
      let lang = 1;
      for (const t of summen) lang = Math.max(lang, t.length);
      if (zeig) for (const e of alle) if (e.sicht && !e.aus) e.roh.forEach((r, j) => { if (e.z[j] !== null) lang = Math.max(lang, text(r).length); });
      const zg = daMass(Math.min(g, (geo.w - geo.x0) / def.f.length / (lang * 0.57 + 0.35)));
      const zeile = (e, y, gross) => {
        const gr = Math.min(gross, zg);
        // Blass, solange Zahlen fehlen: So lange zaehlt die Zeile nicht.
        if (zeig && e.sicht) {
          e.roh.forEach((r, j) => {
            if (e.z[j] === null) return;
            if (e.aus) L.push(["t", geo.sx[j], y, "end", "–", "leise", gr]);
            else L.push(["t", geo.sx[j], y, "end", text(r), e.voll ? "wert" : "leise", gr]);
          });
        } else if (!papier && e.voll && !e.aus && e.heute) for (const x of geo.sx) L.push(["h", daMass(x - 0.35 * gr), y, daMass(0.7 * gr)]);
      };
      if (def.m) {
        const n = alle.length, hoch = geo.zeilen * geo.zeile;
        const platz = Math.floor(geo.zeilen / 0.6 + 0.000001);
        const k = Math.min(platz, Math.max(geo.zeilen, n)), z = hoch / k;
        const gr = daMass(g * Math.min(1, z / geo.zeile)), erste = n > platz ? n - platz + 1 : 0;
        for (let i = 0; i < k; i++) {
          const y = daMass(geo.kopf + (i + 0.5) * z), unten = daMass(geo.kopf + (i + 1) * z);
          L.push(["l", 0, unten, geo.w, unten, "gitter"]);
          if (erste > 0 && i === 0) { L.push(["t", geo.nx, y, "start", einsetzen(def.w.aelter, erste), "leise", gr]); continue; }
          const nr = erste + i - (erste > 0 ? 1 : 0), e = alle[nr];
          const vorn = !def.g ? String(nr + 1) : !e || e.i === null ? ""
            : def.gz != null ? einsetzen(def.w.gruppe, e.name) : e.name;
          if (vorn !== "") L.push(["t", geo.nx, y, "start", vorn, "leise", gr]);
          if (e) zeile(e, y, gr);
        }
      } else for (const e of alle) zeile(e, daMass(geo.kopf + ((e.i ?? 0) + 0.5) * geo.zeile), g);
      summen.forEach((t, j) => L.push(["t", geo.sx[j], daMass(geo.kopf + (geo.zeilen + 0.5) * geo.zeile), "end", t, "summe", zg]));
      return L;
    }

    const { x0, y0, x1, y1 } = geo, klein = g * 0.8;
    const striche = (sk, lo, hi, fest) => {
      const von = fest ? Math.ceil(lo / sk.st - 0.000001) : sk.a, bis = fest ? Math.floor(hi / sk.st + 0.000001) : sk.b, o = [];
      for (let i = von; i <= bis; i++) o.push([i * sk.st, i === 0 ? "0" : daFest(i * sk.st, Math.min(6, Math.max(0, -sk.k)), def.k)]);
      return o;
    };
    const aus = alle.filter((e) => e.aus && e.voll && e.sicht).length;
    // Unter der Punktwolke steht der Achsentitel in derselben Zeile; das
    // Ausgeblendete rueckt dort nach oben rechts.
    const nZeile = (n) => {
      const u = einsetzen(def.w.aus, aus), dran = aus && art === "balken" ? " (" + u + ")" : "";
      L.push(["t", x0, geo.yn, "start", "n = " + daFest(n, 0, def.k) + dran, "leise", daMass(klein)]);
      if (aus && !dran) L.push(["t", x1, daMass(0.5 * g), "end", u, "leise", passend(klein, u, 6.4 * g)]);
    };
    const verdeckt = () => {
      const da = alle.filter((e) => e.voll && !e.aus && e.heute).length;
      const mx = daMass((x0 + x1) / 2), my = daMass((y0 + y1) / 2);
      if (!da) return;
      const t = !def.g && !def.m ? def.w.da : def.m ? (da === 1 ? def.w.wert : einsetzen(def.w.werte, da))
        : def.w.von.replace("{}", String(da)).replace("{}", String(def.gz == null ? def.g.length : Math.min(def.g.length, s.heute ?? def.g.length)));
      L.push(["t", mx, my, "middle", t, "stand", daMass(g * 1.1)]);
    };

    if (art === "balken") {
      const anteil = ansicht.prozent ?? geo.prozent, achse = anteil === geo.prozent ? geo.achse : null;
      const summen = def.f.map((_, j) => summeVon(j));
      let n = 0;
      for (const v of summen) n += v;
      const da = zeig && gut.length > 0 && (!anteil || (n > 0 && Math.min(...summen) >= 0));
      const werte = da && anteil ? summen.map((v) => v / n * 100) : summen;
      const bezug = geo.bezug == null ? null : anteil ? geo.bezug * 100 : da ? geo.bezug * n : null;
      const ganz = !anteil && def.f.every((f) => f.ganz);
      let lo = 0, hi = 1, sk = null;
      if (achse) { [lo, hi] = achse; sk = daTeilung(lo, hi, ganz); }
      else if (da) {
        const mit = bezug === null ? werte : [...werte, bezug];
        lo = Math.min(0, ...mit) * 1.1; hi = Math.max(0, ...mit) * 1.1;
        if (lo === hi) hi = 1;
        if (anteil) hi = Math.min(hi, 100);
        sk = daTeilung(lo, hi, ganz); lo = sk.a * sk.st; hi = sk.b * sk.st;
      }
      const Y = (v) => y1 - (y1 - y0) * (v - lo) / (hi - lo);
      if (!sk) for (let i = 0; i < 6; i++) { const y = daMass(y1 - (y1 - y0) * i / 5); L.push(["l", x0, y, x1, y, "gitter"]); }
      else for (const [v, w] of striche(sk, lo, hi, !!achse)) {
        const t = anteil ? w + "\u00a0%" : w, y = daMass(Y(v));
        L.push(["l", x0, y, x1, y, "gitter"], ["t", daMass(x0 - 6), y, "end", t, "achse", passend(klein, t, x0 - 6)]);
      }
      const nul = Math.min(hi, Math.max(lo, 0)), b = (x1 - x0) / summen.length;
      // Die Bezugslinie. Eine Zahl, durch die sie ginge, rueckt ueber sie hinaus.
      const by = bezug !== null && sk && bezug >= lo && bezug <= hi ? daMass(Y(bezug)) : null;
      if (da) werte.forEach((v, i) => {
        const w = Math.min(hi, Math.max(lo, v)), oben = Y(Math.max(w, nul)), unten = Y(Math.min(w, nul));
        if (unten - oben > 0) L.push(["r", daMass(x0 + b * (i + 0.18)), daMass(oben), daMass(b * 0.64), daMass(unten - oben)]);
        const t = anteil ? daFest(v, werte.length > 8 ? 0 : 1, def.k) : def.f[i].ganz ? daFest(v, 0, def.k) : daDrei(v, def.k);
        const gr = passend(g, t, b), mitte = daMass(x0 + b * (i + 0.5));
        if (achse && v > hi) L.push(["a", mitte, y0, "o"]); else if (achse && v < lo) L.push(["a", mitte, y1, "u"]);
        let ty = v < 0 ? unten + gr * 0.75 : oben - gr * 0.75;
        if (by !== null && Math.abs(by - ty) < gr * 0.6) ty = v < 0 ? by + gr * 0.6 : by - gr * 0.6;
        L.push(["t", mitte, daMass(ty), "middle", t, "wert", gr]);
      });
      if (by !== null) L.push(["l", x0, by, x1, by, "bezug"]);
      const y = daMass(Y(nul));
      L.push(["l", x0, y, x1, y, "achse"]);
      if (da) nZeile(def.f.every((f) => f.zaehl) ? n : gut.length); else if (!papier && !zeig) verdeckt();
      return L;
    }

    const p = zeig ? gut.map((e) => [e.z[geo.x], e.z[geo.y]]) : [];
    const bereich = (achse, werte, ganz) => {
      if (achse) return { lo: achse[0], hi: achse[1], sk: daTeilung(achse[0], achse[1], ganz), fest: true };
      if (!werte.length) return { lo: 0, hi: 1, sk: null, fest: false };
      let lo = Math.min(...werte), hi = Math.max(...werte);
      const nah = geo.fit === "proportional";
      if (lo >= 0 && (nah || lo <= hi / 2)) lo = 0;
      if (hi <= 0 && (nah || hi >= lo / 2)) hi = 0;
      if (lo === hi) { if (lo > 0) lo = 0; else if (lo < 0) hi = 0; else hi = 1; }
      const sk = daTeilung(lo, hi, ganz);
      return { lo: sk.a * sk.st, hi: sk.b * sk.st, sk, fest: false };
    };
    const ax = bereich(geo.ax, p.map((q) => q[0]), def.f[geo.x].ganz), ay = bereich(geo.ay, p.map((q) => q[1]), def.f[geo.y].ganz);
    const X = (v) => x0 + (x1 - x0) * (v - ax.lo) / (ax.hi - ax.lo), Y = (v) => y1 - (y1 - y0) * (v - ay.lo) / (ay.hi - ay.lo);
    if (!ax.sk) for (let i = 0; i < 6; i++) { const x = daMass(x0 + (x1 - x0) * i / 5); L.push(["l", x, y0, x, y1, "gitter"]); }
    else {
      const st = striche(ax.sk, ax.lo, ax.hi, ax.fest), b = (x1 - x0) / Math.max(1, st.length);
      for (const [v, t] of st) L.push(["l", daMass(X(v)), y0, daMass(X(v)), y1, "gitter"], ["t", daMass(X(v)), geo.yt, "middle", t, "achse", passend(klein, t, b)]);
    }
    if (!ay.sk) for (let i = 0; i < 6; i++) { const y = daMass(y1 - (y1 - y0) * i / 5); L.push(["l", x0, y, x1, y, "gitter"]); }
    else for (const [v, t] of striche(ay.sk, ay.lo, ay.hi, ay.fest)) L.push(["l", x0, daMass(Y(v)), x1, daMass(Y(v)), "gitter"], ["t", daMass(x0 - 6), daMass(Y(v)), "end", t, "achse", passend(klein, t, x0 - 6)]);
    const ox = daMass(X(Math.min(ax.hi, Math.max(ax.lo, 0)))), oy = daMass(Y(Math.min(ay.hi, Math.max(ay.lo, 0))));
    L.push(["l", ox, y0, ox, y1, "achse"], ["l", x0, oy, x1, oy, "achse"]);
    const gerade = ansicht.gerade === true && geo.fit && p.length ? daAusgleich(p, geo.fit) : null;
    if (gerade) {
      const { m, b } = gerade;
      let xs = ax.lo, xe = ax.hi;
      if (m > 0) { xs = Math.max(xs, (ay.lo - b) / m); xe = Math.min(xe, (ay.hi - b) / m); }
      else if (m < 0) { xs = Math.max(xs, (ay.hi - b) / m); xe = Math.min(xe, (ay.lo - b) / m); }
      if (xs < xe && (m !== 0 || (b >= ay.lo && b <= ay.hi))) L.push(["l", daMass(X(xs)), daMass(Y(m * xs + b)), daMass(X(xe)), daMass(Y(m * xe + b)), "gerade"]);
    }
    for (const [x, y] of p) {
      // Nur eine feste Achse laesst etwas draussen; sonst waere es Rundung.
      const fern = ax.fest && x < ax.lo ? "l" : ax.fest && x > ax.hi ? "r" : ay.fest && y > ay.hi ? "o" : ay.fest && y < ay.lo ? "u" : null;
      const px = daMass(X(Math.min(ax.hi, Math.max(ax.lo, x)))), py = daMass(Y(Math.min(ay.hi, Math.max(ay.lo, y))));
      L.push(fern ? ["a", px, py, fern] : ["p", px, py]);
    }
    if (gerade) {
      const { m, b } = gerade;
      // Ein langer Name sprengt die Gleichung; dann steht der Schluessel des Feldes.
      const kurz = (f) => [...f.l].length <= 3 || [...f.l].length <= [...f.n].length ? f.l : f.n;
      const mt = daDrei(m, def.k), bt = daDrei(Math.abs(b), def.k);
      const t = kurz(def.f[geo.y]) + " = " + (mt === "0" ? daDrei(b, def.k)
        : mt + " · " + kurz(def.f[geo.x]) + (bt === "0" ? "" : (b > 0 ? " + " : " − ") + bt));
      const gr = passend(g, t, x1 - x0 - 12), breit = [...t].length * gr * 0.6 + 12, v = ay.hi - (ay.hi - ay.lo) * 1.8 * g / (y1 - y0);
      const quer = m !== 0 && (m > 0 ? X((v - b) / m) < x0 + breit : X((v - b) / m) > x1 - breit);
      const y = daMass(quer ? y1 - g : y0 + g);
      L.push((m < 0) !== quer ? ["t", daMass(x1 - 6), y, "end", t, "gleichung", gr] : ["t", daMass(x0 + 6), y, "start", t, "gleichung", gr]);
    }
    if (p.length) nZeile(p.length); else if (!papier && !zeig) verdeckt();
    return L;
  };
  // </rechnung>

  // ── Pruefen und Mischen ──
  function daHatRoh(e) { return !!e && !e.weg && !!e.roh && Object.keys(e.roh).length > 0; }
  function daVoll(s) { return !!s && Object.keys(s.eintraege || {}).some(function (n) { return daHatRoh(s.eintraege[n]); }); }
  function daZahlen(e) {
    e.w = {};
    for (var f in e.roh) e.w[f] = daZahl(e.roh[f]);
    return e;
  }
  // Aus fremder Hand: Was keine Zahl ist, faellt heraus, der Rest gilt.
  function daEintragPruefen(e) {
    var roh = {};
    if (e.roh && typeof e.roh === "object") Object.keys(e.roh).forEach(function (f) {
      if (nameGut(f) && typeof e.roh[f] === "string" && daZahl(e.roh[f]) !== null) roh[f] = e.roh[f].trim();
    });
    e.roh = roh;
    e.nr = e.nr > 0 && isFinite(e.nr) ? Math.round(e.nr) : 1;
    if (!nameGut(e.g)) delete e.g;
    // Was fehlt, bleibt weg: Lesen allein soll an einer Datei nichts aendern.
    if (e.q !== undefined && e.q !== "app" && e.q !== "csv") e.q = "hand";
    if (!/^[a-z0-9]{6}-[0-9]{1,9}$/.test(e.zn)) delete e.zn;
    if (e.st !== undefined && e.st !== "aus") e.st = "ok";
    if (e.weg !== true) delete e.weg;
    if (typeof e.ger !== "string") delete e.ger;
    if (!Array.isArray(e.ab) || typeof e.ab[0] !== "string" || !(e.ab[1] > 0)) delete e.ab;
    return e.w === undefined ? e : daZahlen(e);
  }
  function daAnsicht(alt, w) {
    var a = Object.assign({}, alt);
    ["prozent", "gerade"].forEach(function (n) { if (n in w) { if (typeof w[n] === "boolean") a[n] = w[n]; else delete a[n]; } });
    if ("bis" in w) { if (w.bis > 0 && w.bis < 1000) a.bis = Math.round(w.bis); else delete a.bis; }
    return a;
  }
  function daKopfPruefen(s) {
    if (s.gezeigt !== undefined) s.gezeigt = s.gezeigt === true;
    if (s.heute > 0 && s.heute < 1000) s.heute = Math.round(s.heute); else delete s.heute;
    if (s.ansicht && typeof s.ansicht === "object") s.ansicht = daAnsicht({}, s.ansicht); else delete s.ansicht;
    if (["zu", "offen", "fertig"].indexOf(s.phase) < 0) delete s.phase;
    if (typeof s.seit !== "string") delete s.seit;
    s.eintraege = verzeichnis(s.eintraege);
    for (var n in s.eintraege) daEintragPruefen(s.eintraege[n]);
    return daStutzen(s);
  }
  // Geleertes bleibt als Kennung stehen, damit ein altes iPad es nicht
  // zurueckbringt; die aeltesten davon gehen, wenn es zu viele werden.
  function daStutzen(s) {
    var alle = Object.keys(s.eintraege);
    if (alle.length > 2 * DA_MAX) alle.filter(function (n) { return s.eintraege[n].weg; })
      .sort(function (a, b) { return s.eintraege[a].nr - s.eintraege[b].nr; })
      .slice(0, alle.length - 2 * DA_MAX).forEach(function (n) { delete s.eintraege[n]; });
    return s;
  }
  // Die eine Regel fuer eine Eingabe, am Pult, auf der Buehne und spaeter fuer
  // die Geraete der Klasse: {ok, w} oder {ok: false, feld, grund, satz}.
  function saPruefe(name, roh) {
    var def = DA_DEF[name], w = {}, aus = null;
    if (!def || !roh || typeof roh !== "object") return { ok: false, feld: "", grund: "unbekannt", satz: "" };
    Object.keys(roh).some(function (n) {
      var f = def.f.filter(function (x) { return x.n === n; })[0], x = daZahl(roh[n]), g = "";
      if (roh[n] === null && f) return false;
      if (!f) g = "unbekannt";
      else if (x === null) g = "notNumber";
      else if (f.ganz && x !== Math.floor(x)) g = "whole";
      else if (f.min != null && x < f.min) g = "atLeast";
      else if (f.max != null && x > f.max) g = "atMost";
      if (g) aus = { ok: false, feld: n, grund: g,
                     satz: g === "unbekannt" ? "" : dw(g, g === "atLeast" ? daText(f.min, def.k) : g === "atMost" ? daText(f.max, def.k) : "") };
      w[n] = x;
      return !!g;
    });
    return aus || { ok: true, w: w };
  }
  function daKennungGut(def, e, da) {
    if (!nameGut(e)) return false;
    if (da) return true;
    return def.m ? /^[a-z0-9]{6}(?:[a-z0-9]{2})?-[0-9]{1,6}$/.test(e)
      : def.g ? e.slice(0, 2) === "g:" && def.g.indexOf(e.slice(2)) >= 0 : e === "e";
  }
  function daNummer(s) {
    var n = 0;
    for (var e in s.eintraege) n = Math.max(n, s.eintraege[e].nr || 0);
    return n + 1;
  }
  // Eine Bitte in den Stand mischen. Ohne `e` gilt sie der ganzen Sammlung. `m`
  // sagt, von wem sie kommt: {wer, n, nach}, von einem Geraet der Klasse dazu
  // {app: {ger, ab}}. Zurueck kommt "eintrag", "kopf", "ganz" oder null.
  function saMischen(st, name, w, e, m) {
    var def = DA_DEF[name], alle = st.dok.sammlungen, s = alle[name], neu;
    if (!def || !w || typeof w !== "object") return null;
    m = m || {};
    csvStill(name);
    // Zeigen beendet das Sammeln, auch fuer das, was gerade unterwegs ist.
    // Auch eines, auf dessen Oeffnen die App noch nicht geantwortet hat.
    if (e == null && w.gezeigt === true) {
      if (SL && SL.st === st && SL.id === name) slBeenden(); else slAufraeumen(st, name);
      s = alle[name];
    }
    s = s || { r: 0, von: FENSTER, gezeigt: false, eintraege: Object.create(null) };
    if (e == null) {
      neu = Object.assign({}, s);
      if (w.leeren) {
        (st.sack || (st.sack = {}))[name] = kopie(s.eintraege);
        neu.eintraege = Object.create(null);
        for (var n in s.eintraege) {
          var x = s.eintraege[n];
          neu.eintraege[n] = x.weg ? x : Object.assign({}, x, { roh: {}, w: {}, st: "ok", weg: true, r: (+x.r || 0) + 1, von: FENSTER });
          // Auch von Hand Geloeschtes liest eine Datei danach wieder ein.
          delete neu.eintraege[n].zn;
          slLeer(neu.eintraege[n], s);
        }
        daStutzen(neu);
        neu.gezeigt = false;
        if (neu.ansicht) neu.ansicht = daAnsicht(neu.ansicht, { bis: null });
        if (CSV && CSV.st === st && CSV.id === name) csvBeenden(dw("csvCleared"));
      } else if (w.zurueck) {
        var sack = (st.sack || {})[name];
        if (!sack) return null;
        delete st.sack[name];
        neu.eintraege = Object.assign(Object.create(null), s.eintraege);
        // Was inzwischen neu dasteht, bleibt; das Alte fuellt die Luecken.
        for (var z in sack) {
          var alt = neu.eintraege[z];
          // Kam inzwischen eine neue Abgabe, gilt sie als Ganzes.
          if (sack[z].weg || alt && !alt.weg && alt.ab) continue;
          neu.eintraege[z] = daZahlen(Object.assign({}, sack[z], alt && !alt.weg ? { st: alt.st, roh: Object.assign({}, sack[z].roh, alt.roh) } : {},
            { r: (alt ? +alt.r || 0 : 0) + 1, von: FENSTER }));
          // Zurueckgeholt ist von Hand: Ein iPad ersetzt es nicht mehr.
          if (s.phase === "offen") neu.eintraege[z].q = "hand"; else slOhne(neu.eintraege[z]);
        }
      } else {
        if (typeof w.gezeigt === "boolean") neu.gezeigt = w.gezeigt;
        if ("heute" in w) { if (def.gz != null && w.heute >= 1 && w.heute < def.g.length) neu.heute = Math.round(w.heute); else delete neu.heute; }
        if (w.ansicht && typeof w.ansicht === "object") neu.ansicht = daAnsicht(s.ansicht, w.ansicht);
        // Ob gesammelt wird, sagt nur `slOeffnen`: Dahinter steht die App.
        if (m.phase) { neu.phase = m.phase; neu.seit = m.seit; }
      }
      neu.r = (+s.r || 0) + 1; neu.von = FENSTER;
      alle[name] = neu;
      dokAnders(st);
      return w.leeren || w.zurueck ? "ganz" : "kopf";
    }
    var war = s.eintraege[e];
    if (!daKennungGut(def, e, war)) return null;
    if (!war || war.weg) {
      if (Object.keys(s.eintraege).filter(function (k) { return !s.eintraege[k].weg; }).length >= DA_MAX) return null;
    }
    neu = Object.assign({ nr: daNummer(s), roh: {}, st: "ok" }, war);
    if (!def.m && def.g) neu.g = e.slice(2);
    if (war && war.weg) { neu.nr = daNummer(s); neu.st = "ok"; delete neu.zl; if (!m.app) slOhne(neu); }
    delete neu.weg;
    // Eine Abgabe vom Geraet (Schritt 4) gilt als Ganzes, von Hand zaehlt jedes Feld einzeln.
    var roh = m.app && w.roh ? {} : Object.assign({}, neu.roh);
    if (w.roh) {
      if (!saPruefe(name, w.roh).ok) return null;
      for (var f in w.roh) {
        // Ohne Leitung getippt, und hier steht inzwischen etwas anderes.
        if (m.nach && roh[f] != null && w.roh[f] !== null && daZahl(roh[f]) !== daZahl(w.roh[f])) {
          st.dok.verdraengt = st.dok.verdraengt.concat({ art: "werte", name: name, zeit: zeitStempel(),
            t: daZeile(def, Object.assign({}, neu, { roh: JSON.parse("{" + JSON.stringify(f) + ":" + JSON.stringify(roh[f]) + "}") })) }).slice(-20);
        }
        if (w.roh[f] === null) delete roh[f]; else roh[f] = w.roh[f].trim();
      }
    }
    if (w.plus && typeof w.plus === "object") {
      // Nachgereicht kommt eine Bitte vielleicht zweimal. Fuer jedes Fenster
      // zaehlt darum nur, was nach seiner letzten kam.
      if (m.wer && m.n > 0) {
        var zl = Object.assign({}, neu.zl);
        if (zl[m.wer] >= m.n) return null;
        delete zl[m.wer]; zl[m.wer] = m.n;
        Object.keys(zl).slice(0, -4).forEach(function (k) { delete zl[k]; });
        neu.zl = zl;
      }
      def.f.forEach(function (x) { if (roh[x.n] == null && !(x.min > 0) && !(x.max < 0)) roh[x.n] = "0"; });
      // Geprueft wird nur, was gezaehlt wurde: Neben einem Feld, das inzwischen
      // anders heisst, bliebe sonst jedes +1 ohne Wirkung.
      var gez = {};
      for (var p in w.plus) {
        if (!(Math.abs(w.plus[p]) <= 99)) return null;
        roh[p] = gez[p] = daText((daZahl(roh[p]) || 0) + Math.round(w.plus[p]), def.k);
      }
      if (!saPruefe(name, gez).ok) return null;
    }
    if ("g" in w && def.m) { if (def.g && def.g.indexOf(w.g) >= 0) neu.g = w.g; else if (w.g === null) delete neu.g; }
    if (w.st === "aus" || w.st === "ok") neu.st = w.st;
    // Wer von Hand neue Zahlen eintraegt, will sie auch sehen.
    else if (!m.app && (w.roh || w.plus)) neu.st = "ok";
    neu.roh = roh;
    // Von Hand geaendert ist es der Wert der Lehrkraft; ein iPad ersetzt ihn nicht mehr.
    neu.q = m.app ? "app" : w.roh || w.plus || "g" in w ? "hand" : neu.q || "hand";
    if (m.app) { neu.ger = m.app.ger; neu.ab = m.app.ab; }
    // Von Hand wieder leer: Der Eintrag ist fort, seine Kennung bleibt.
    if (!Object.keys(roh).length) { neu.weg = true; slLeer(neu, s); }
    neu.r = (war ? +war.r || 0 : 0) + 1; neu.von = FENSTER;
    s.eintraege[e] = daZahlen(neu);
    alle[name] = s;
    dokAnders(st);
    return "eintrag";
  }

  // ── Der Weg dorthin ──
  //
  // Am Pult eine Bitte, auf der Buehne die Tat. Was unterwegs ist, haelt
  // `DA_WARTET` fest, nur damit das Werteblatt es schon grau zeigt.
  var DA_WARTET = [];
  function saOhneLeitung() { return ROLLE === "speaker" && (!SYNC || GETRENNT || !partner()); }
  function saBitte(name, w, e) {
    if (!DA_DEF[name] || KL.z === "laedt" || saOhneLeitung()) return false;
    // Solange keine Klasse feststeht, wird nichts gesammelt.
    if (e != null && KL.z === "fragt") return false;
    if (ROLLE !== "speaker") {
      var art = saMischen(ST, name, w, e);
      if (!art) return false;
      saEcho(name, e, art, {});
      eintragDa("sammlungen", name);
      return true;
    }
    var n = ++BITTE_NR, d = { b: "sammlungen", id: name, w: w, n: n };
    if (e != null) d.e = e;
    if (!sende("eintrag", d)) return false;
    DA_WARTET.push({ n: n, id: name, e: e, w: w });
    // Ohne Antwort noch einmal, mit derselben Nummer: Doppelt zaehlt die Buehne
    // nicht. Danach gilt es als verloren, und das Blatt sagt es.
    var mal = 0, frist = setInterval(function () {
      var x = DA_WARTET.filter(function (y) { return y.n === n; })[0];
      if (!x) return clearInterval(frist);
      // Ohne Leitung haelt die App die Bitte fest und reicht sie nach: nicht verloren.
      var hub = window.__tsHub;
      if (hub && hub.haelt && hub.haelt(n)) return;
      if (!mal++) { sende("eintrag", d); return; }
      clearInterval(frist);
      DA_WARTET.splice(DA_WARTET.indexOf(x), 1);
      var t = w.roh ? Object.keys(w.roh).map(function (f) { return w.roh[f] || ""; }).join() : w.plus ? "+1" : dw("title");
      hint(dw("refused", t, dw("lost")));
      saMalen();
    }, 2500);
    saMalen();
    return true;
  }
  function saEcho(name, e, art, d) {
    var s = ST.dok.sammlungen[name], w = null;
    if (s && art !== "ganz" && e != null) w = s.eintraege[e] || null;
    else if (s) { w = Object.assign({}, s); if (art !== "ganz") delete w.eintraege; }
    sende("eintrag", { b: "sammlungen", id: name, e: e, w: w || {}, ganz: art === "ganz" ? 1 : 0, an: d.wer, n: d.n });
    if (art === "ganz") klassenstandSenden();
  }
  function saHorch(d) {
    var name = d.id, alle = ST.dok.sammlungen, s = alle[name], w = d.w;
    if (!nameGut(name)) return;
    if (ROLLE !== "speaker") {
      var art = saMischen(ST, name, w, d.e, d);
      // Auch wenn nichts daraus wurde: Das Pult soll zeigen, was gilt.
      saEcho(name, d.e, art, d);
      if (art) eintragDa("sammlungen", name);
      return;
    }
    if (d.an === FENSTER) DA_WARTET = DA_WARTET.filter(function (x) { return x.n > d.n || x.id !== name || x.e !== d.e; });
    if (d.e != null) {
      if (!nameGut(d.e)) return;
      if (w.r) {
        w = daEintragPruefen(Object.assign({}, w));
        if (!s) s = alle[name] = { r: 0, von: "", gezeigt: false, eintraege: Object.create(null) };
        if (eintragNeuer(w, s.eintraege[d.e])) { s.eintraege[d.e] = w; dokAnders(ST); }
      }
    } else if (w.r) {
      var e = d.ganz ? verzeichnis(w.eintraege) : {};
      if (eintragNeuer(w, s)) {
        w = daKopfPruefen(Object.assign({}, w, { eintraege: Object.assign({}, s && s.eintraege) }));
        for (var n in e) if (eintragNeuer(e[n], w.eintraege[n])) w.eintraege[n] = daEintragPruefen(e[n]);
        alle[name] = w; dokAnders(ST);
      }
    }
    eintragDa("sammlungen", name);
  }
  EINTRAG.sammlungen = { pruefe: daKopfPruefen, zeige: function (name) { daZeigen(name, true); if (!FROST || ROLLE === "speaker") slMalen(); leisteMalen(); if (SL && name === SL.id) slAbgleich(); } };

  // Ein Eintrag als Zeile Text: fuer den Rest auf Papier und unter „Nicht zugeordnet“.
  function daZeile(def, e) {
    var l = Object.keys(e.roh || {}).map(function (f) {
      var x = def && def.f.filter(function (y) { return y.n === f; })[0];
      return (x ? daFeld(x) : f) + " = " + e.roh[f];
    });
    return (e.g ? (def ? daGruppe(def, e.g) : e.g) + ": " : "") + l.join("; ");
  }
  function daAlsText(name, s) {
    var l = s.eintraege || {};
    return Object.keys(l).filter(function (n) { return daHatRoh(l[n]); })
      .sort(function (a, b) { return l[a].nr - l[b].nr; })
      .map(function (n) { return daZeile(DA_DEF[name], l[n]); }).join("\n");
  }
  // Alle Eintraege, wie das Pult sie braucht, auch die leeren Gruppen von heute
  // und die, die das Deck nicht kennt: `notiz` ist, was daran auffaellt.
  function saLage(name) {
    var def = DA_DEF[name], s = ST.dok.sammlungen[name] || {}, l = daEintraege(def, s), da = Object.create(null);
    var alle = def.g ? def.g.length : 0, heute = def.gz == null ? alle : Math.min(alle, s.heute || alle);
    l.forEach(function (x) { da[x.id] = 1; });
    if (def.g && !def.m) def.g.forEach(function (g, i) {
      if (!da["g:" + g] && i < heute) l.push({ id: "g:" + g, nr: 0, name: g, i: i, z: def.f.map(function () { return null; }),
        roh: def.f.map(function () { return null; }), voll: false, aus: false, heute: true, sicht: false });
    });
    if (!def.g && !def.m && !da.e) l.push({ id: "e", nr: 0, name: null, i: null, z: def.f.map(function () { return null; }),
      roh: def.f.map(function () { return null; }), voll: false, aus: false, heute: true, sicht: false });
    for (var n in s.eintraege) if (!da[n] && daHatRoh(s.eintraege[n])) {
      var e = s.eintraege[n];
      l.push({ id: n, nr: e.nr, name: e.g || null, i: null, fremd: true, z: def.f.map(function (f) { return daZahl(e.roh[f.n]); }),
               roh: def.f.map(function (f) { return e.roh[f.n] || null; }), voll: false, aus: e.st === "aus", heute: false, sicht: false });
    }
    l.forEach(function (x) {
      // Felder, die das Deck nicht mehr hat: Sie bleiben liegen und sind zu sehen.
      var r = ((s.eintraege || {})[x.id] || {}).roh || {};
      x.alt = {};
      Object.keys(r).forEach(function (f) { if (!def.f.some(function (y) { return y.n === f; })) x.alt[f] = r[f]; });
      x.rest = Object.keys(x.alt).map(function (f) { return f + " = " + x.alt[f]; }).join("; ");
      x.leer = !x.rest && x.z.every(function (v) { return v === null; });
      x.notiz = x.fremd ? dw("notInDeck") : saNotiz(def, name, x);
    });
    if (!def.m) l.sort(function (a, b) { return (a.i == null ? 1e6 : a.i) - (b.i == null ? 1e6 : b.i); });
    var fertig = l.filter(function (x) { return x.voll && !x.aus && x.heute; }).length;
    return { def: def, s: s, l: l, heute: heute, fertig: fertig, gezeigt: s.gezeigt === true,
             auffall: l.some(function (x) { return x.notiz && !x.aus && (x.fremd || x.heute && (x.voll || !!x.rest)); }),
             zahl: def.m ? String(fertig) : def.g ? dw("of", fertig, heute) : "" };
  }
  function saSumme(def, z) {
    var a = 0;
    z.forEach(function (v) { a += v || 0; });
    return +a.toFixed(6);
  }
  function saNotiz(def, name, x) {
    if (x.leer) return "";
    if (!x.voll) return dw("incomplete") + (x.rest ? ": " + x.rest : "");
    if (def.s != null) {
      var d = +(saSumme(def, x.z) - def.s).toFixed(6);
      if (d) return daText(d + def.s, def.k) + " " + dw("of", "", daText(def.s, def.k)).trim() + ", "
        + (d < 0 ? dw("missing", daText(-d, def.k)) : dw("tooMany", daText(d, def.k)));
    }
    var fern = DA.some(function (el) {
      if (el.dataset.daName !== name || el.dataset.daArt !== "punkte") return false;
      var g = daGeo(el), a = x.z[g.x], b = x.z[g.y];
      return g.ax && (a < g.ax[0] || a > g.ax[1]) || g.ay && (b < g.ay[0] || b > g.ay[1]);
    });
    return fern ? dw("outside") : "";
  }

  // ── Malen ──
  function daGeo(el) {
    var t = el.dataset.daGeo;
    return DA_GEO[t] || (DA_GEO[t] = JSON.parse(t));
  }
  function daKnoten(z, geo, f, svg) {
    var n = document.createElementNS(NS, { l: "line", r: "rect", p: "circle", a: "path", h: "path", t: "text" }[z[0]]);
    var stil = { gitter: [f.linie, .5], achse: [f.ink, 1], gerade: [f.ink, 1.6], bezug: [f.ink, 1.3] }[z[5]];
    if (z[0] === "l") {
      n.setAttribute("stroke", stil[0]); n.setAttribute("stroke-width", stil[1]);
      if (z[5] === "bezug") n.setAttribute("stroke-dasharray", "5 4");
    } else if (z[0] === "r" || z[0] === "p") {
      n.setAttribute("fill", f.fill); n.setAttribute("stroke", f.ink); n.setAttribute("stroke-width", .7);
    } else if (z[0] === "a") n.setAttribute("fill", f.ink);
    else if (z[0] === "h") {
      n.setAttribute("fill", "none"); n.setAttribute("stroke", f.leise);
      n.setAttribute("stroke-width", .1 * z[3]); n.setAttribute("stroke-linecap", "round"); n.setAttribute("stroke-linejoin", "round");
    } else {
      n.setAttribute("fill", /^(wert|summe|gleichung)$/.test(z[5]) ? f.ink : f.leise);
      if (/^(summe|gleichung)$/.test(z[5])) n.setAttribute("font-weight", 600);
      n.setAttribute("text-anchor", z[3]);
      n.textContent = z[4];
    }
    daSetzen(n, z, geo);
    svg.appendChild(n);
    return n;
  }
  function daSetzen(n, z, geo) {
    function setze(o) { for (var k in o) n.setAttribute(k, +o[k].toFixed(3)); }
    if (z[0] === "l") setze({ x1: z[1], y1: z[2], x2: z[3], y2: z[4] });
    else if (z[0] === "r") setze({ x: z[1], y: z[2], width: z[3], height: z[4] });
    else if (z[0] === "p") setze({ cx: z[1], cy: z[2], r: .2 * geo.g });
    else if (z[0] === "t") setze({ x: z[1], y: z[2] + geo.kap * z[6] / 2, "font-size": z[6] });
    else {
      var p;
      if (z[0] === "h") p = [[-.3, .02], [-.08, .25], [.34, -.26]].map(function (q) { return [z[1] + q[0] * z[3], z[2] + q[1] * z[3]]; });
      else {
        // Die Spitze liegt auf dem Punkt, der Pfeil zeigt nach draussen.
        var a = .4 * geo.g, dx = { l: 1, r: -1 }[z[3]] || 0, dy = { o: 1, u: -1 }[z[3]] || 0;
        p = [[z[1], z[2]], [z[1] + dx * a + dy * a / 2, z[2] + dy * a + dx * a / 2], [z[1] + dx * a - dy * a / 2, z[2] + dy * a - dx * a / 2]];
      }
      n.setAttribute("d", "M" + p.map(function (q) { return q.map(function (v) { return +v.toFixed(3); }).join(" "); }).join("L") + (z[0] === "a" ? "Z" : ""));
    }
  }
  function daGleichartig(a, b) {
    return a.length === b.length && a.every(function (z, i) {
      return z[0] === b[i][0] && (z[0] !== "l" || z[5] === b[i][5]) && (z[0] !== "t" || z[3] === b[i][3] && z[5] === b[i][5]);
    });
  }
  function daMalen(el, s, papier, weich) {
    var def = DA_DEF[el.dataset.daName], wirt = el.querySelector(".ts-da");
    if (!def || !wirt) return;
    var geo = daGeo(el), L = daListe(el.dataset.daArt, def, geo, s, papier), war = el.tsListe;
    daSagen(el, def, s, papier);
    if (war && el.tsBild === JSON.stringify(L) && wirt.firstChild) return;
    clearTimeout(el.tsLauf); el.tsLauf = 0;
    el.tsListe = L; el.tsBild = JSON.stringify(L);
    wirt.textContent = "";
    if (!L.length) return;
    var svg = document.createElementNS(NS, "svg"), f = JSON.parse(el.dataset.daFarben);
    svg.setAttribute("viewBox", "0 0 " + geo.w + " " + geo.h);
    svg.setAttribute("aria-hidden", "true");
    svg.style.fontFamily = el.dataset.daFont;
    if (el.dataset.daWeight) svg.style.fontWeight = el.dataset.daWeight;
    var n = L.map(function (z) { return daKnoten(z, geo, f, svg); });
    wirt.appendChild(svg);
    if (!weich || !war || !daGleichartig(war, L) || wenigerBewegung() || !el.dataset.on) return;
    // Derselbe Aufbau mit anderen Zahlen: Balken und Punkte gleiten dorthin. Ein
    // verdecktes Fenster malt keine Bilder, darum steht am Ende die Frist.
    var t0 = performance.now(), lauf = el.tsLauf = setTimeout(function () { schritt(1); el.tsLauf = 0; }, 450);
    function schritt(t) {
      t = 1 - Math.pow(1 - t, 3);
      n.forEach(function (k, i) {
        daSetzen(k, L[i].map(function (v, j) { var a = war[i][j]; return typeof v === "number" && j < 5 ? a + (v - a) * t : v; }), geo);
      });
    }
    schritt(0);
    requestAnimationFrame(function bild() {
      if (el.tsLauf !== lauf) return;
      var t = Math.min(1, (performance.now() - t0) / 350);
      schritt(t);
      if (t < 1) requestAnimationFrame(bild); else { clearTimeout(lauf); el.tsLauf = 0; }
    });
  }
  // Was ein Vorleser dazu sagt: Zahlen nur, wenn sie auch dastehen.
  function daSagen(el, def, s, papier) {
    var alt = el.querySelector(".ts-nurlaut"), art = el.dataset.daArt, l = daEintraege(def, s), zeig = s.gezeigt === true;
    if (alt) alt.remove();
    if (papier) return;
    var gut = l.filter(daGueltig), k = def.k, name = dw("title") + " " + def.n;
    var da = l.filter(function (e) { return e.voll && !e.aus && e.heute; }).length;
    if (!zeig) name += da ? ", " + dw("covered") : "";
    else if (art === "balken") el.tsNur = def.f.map(function (f, j) {
      return daFeld(f) + ": " + daText(gut.reduce(function (a, e) { return a + e.z[j]; }, 0), k); }).join(", ");
    else if (art === "punkte") { var g = daGeo(el); el.tsNur = gut.map(function (e) { return daText(e.z[g.x], k) + " | " + daText(e.z[g.y], k); }).join(", "); }
    if (zeig && art !== "tab" && gut.length) name += ": " + el.tsNur;
    delete el.tsNur;
    el.setAttribute("role", art === "tab" ? "group" : "img");
    el.setAttribute("aria-label", name);
    if (art !== "tab" || !zeig || !l.length) return;
    var t = bau("table", "ts-nurlaut", el), kopf = bau("tr", "", t);
    bau("th", "", kopf).textContent = def.g ? dw("group") : dw("nr");
    def.f.forEach(function (f) { bau("th", "", kopf).textContent = daFeld(f); });
    l.filter(function (e) { return e.sicht; }).forEach(function (e, i) {
      var z = bau("tr", "", t);
      bau("th", "", z).textContent = e.name ? daGruppe(def, e.name) : i + 1;
      e.roh.forEach(function (r, j) { bau("td", "", z).textContent = e.aus ? "\u2013" : e.z[j] === null ? "" : r; });
    });
  }
  // Alle Tabellen und Diagramme dieses Namens, auch in Vorschau und Uebersicht:
  // Ein Standbild, das noch zeigt, was eben verdeckt wurde, waere ein Leck. Das
  // Werteblatt malt seines selbst.
  function daZeigen(name, weich) {
    if (!DA.length) return;
    document.querySelectorAll(".ts-data").forEach(function (el) {
      if (name != null && el.dataset.daName !== name || el.closest(".ts-sp-werte")) return;
      daMalen(el, daStand(el.dataset.daName), false, weich && SLIDES.length && STEPS[current] && SLIDES[STEPS[current].slide].contains(el));
    });
  }
  // Unter `wurzel`: fuer ein Standbild und, mit `papier`, fuer den Druck.
  function daStellen(wurzel, papier) {
    if (DA.length) wurzel.querySelectorAll(".ts-data").forEach(function (el) { daMalen(el, daStand(el.dataset.daName), papier); });
  }
  function daBauen() {
    SLIDES.forEach(function (f) { DA.push.apply(DA, f.querySelectorAll(".ts-data")); });
    DA.forEach(function (el) {
      if (!DA_DEF[el.dataset.daName]) DA_DEF[el.dataset.daName] = JSON.parse(el.dataset.daDef);
      var svg = el.querySelector("svg");
      if (svg) svg.setAttribute("aria-hidden", "true");
    });
    daZeigen();
  }

  // ── Als CSV ──
  function saCsv(name) {
    var def = DA_DEF[name], L = saLage(name), k = def.k, t = k === "," ? ";" : ",";
    function text(x) {
      x = String(x);
      // Eine Tabellenkalkulation rechnete sonst aus, was hier nur ein Name ist.
      if (/^[=+\-@\t]/.test(x)) x = "'" + x;
      return x.indexOf(t) >= 0 || /["\r\n]/.test(x) ? '"' + x.replace(/"/g, '""') + '"' : x;
    }
    function wert(r) { return r == null ? "" : r.replace("\u2212", "-").replace("+", "").replace(/[.,]/, k); }
    var mehr = {};
    L.l.forEach(function (e) { Object.assign(mehr, e.alt); });
    mehr = Object.keys(mehr);
    var zeilen = [[dw("nr")].concat(def.g ? [dw("group")] : [], [dw("state")], def.f.map(daFeld), mehr).map(text)];
    L.l.filter(function (e) { return !e.leer || e.fremd; }).forEach(function (e, i) {
      zeilen.push([i + 1].concat(def.g ? [text(e.name || "")] : [],
        [text(e.aus ? dw("excluded") : e.voll ? dw("valid") : dw(e.fremd ? "notInDeck" : "incomplete"))],
        e.roh.map(wert), mehr.map(function (f) { return wert(e.alt[f]); })));
    });
    return "\ufeff" + zeilen.map(function (z) { return z.join(t); }).join("\r\n") + "\r\n";
  }
  // Am Mac: Die App legt die Datei ab, ohne sie oder mit einer aelteren der Browser.
  function saCsvSichern(name) {
    function selbst() {
      var a = document.createElement("a"), n = [KL.z === "fest" ? KL.name : "", name, heute()].filter(Boolean).join(" \u2013 ").replace(/[\/:\\]/g, "-") + ".csv";
      a.href = URL.createObjectURL(new Blob([saCsv(name)], { type: "text/csv;charset=utf-8" }));
      a.download = n;
      a.click();
      setTimeout(function () { URL.revokeObjectURL(a.href); }, 60000);
      return { ok: true, name: n };
    }
    if (!(ROLLE === "speaker" ? KL.app : APP)) return Promise.resolve(selbst());
    return klBitte("csv", { w: name, mac: true }).then(function (a) { return a.fehler === "alt" ? selbst() : a; });
  }
  function klCsv(name) {
    if (!DA_DEF[name]) return { fehler: "unbekannt" };
    if (!APP) return { fehler: "alt" };
    return APP.postMessage({ tu: "csv", k: ST.k, klasse: KL.z === "fest" ? KL.name : "", id: name, text: saCsv(name) }).then(function (a) {
      return a && a.ok ? { ok: true, name: String(a.pfad || "").split("/").pop() } : Object.assign({ fehler: "rechte" }, a);
    }, function () { return { fehler: "alt" }; });
  }

  // ── Das Werteblatt ──
  //
  // Eine Tabelle, darunter beim Eintippen das Zahlenfeld (auf dem iPad kommt so
  // keine Tastatur hoch), dazu ein Fuss mit vier Schaltern. Nur am Pult. Gebaut
  // wird es je Sammlung einmal (`saGeruest`); danach setzt `saMalen` nur Worte und
  // Zustaende: Ein liegender Finger behaelt seinen Knopf, auch wenn gerade ein
  // Wert von einem iPad kommt.
  //   tipp Zahlenfeld offen, det Details offen, e Eintrag, j Feld,
  //   t was getippt ist (null: nichts), g Gruppe eines neuen Eintrags, marke Zeile
  var SA_AUF = false, SA = { name: "", e: null, g: null, j: 0, t: null, fehler: "" }, SA_T = null;
  var SA_NR = 0, SA_SATZ = "", SA_LETZT = "", SA_KL = 0, SA_FRAGTE = 0, SA_DANN = null;

  // Die Sammlungen dieser Folie, in der Reihenfolge, in der sie dastehen.
  function saHier() {
    var st = STEPS[current], da = Object.create(null);
    return !st || TAFEL ? [] : DA.filter(function (el) {
      var n = el.dataset.daName;
      return SLIDES[st.slide].contains(el) && !da[n] && (da[n] = 1);
    }).map(function (el) { return el.dataset.daName; });
  }
  function saName() { var l = saHier(); return l.indexOf(SA_LETZT) >= 0 ? SA_LETZT : l[0] || ""; }
  // Sieht der Saal diese Werte gerade wirklich?
  function saImSaal(name) {
    var st = STEPS[current];
    return (ST.dok.sammlungen[name] || {}).gezeigt === true && !!st && DA.some(function (el) {
      return el.dataset.daName === name && SLIDES[st.slide].contains(el) && zustand(el, st.step) > 0; });
  }

  // Die Sammlung, um die es geht: die der Folie, sonst die, fuer die gerade
  // iPads eingeladen sind oder eine Datei gelesen wird.
  function saDran() { var c = csvLage(); return saName() || (slDa() || {}).id || c.lauf && DA_DEF[c.id] && c.id || ""; }
  // "Werte" und "Ergebnis" in der Leiste. Der Stand bleibt auch auf anderen Folien
  // und an der Tafel stehen, solange gesammelt wird.
  function werteStand() {
    if (!DA.length) { knopfStand("werte", { aus: 1 }); knopfStand("ergebnis", { aus: 1 }); return; }
    var name = saDran(), L = name ? saLage(name) : null, S = slDa(name || null), C = csvDa(name), hier = saName(), def = L && L.def;
    var auf = L && (L.auffall || !!S && Object.keys(S.neu).concat(Object.keys(S.nein)).length > 0);
    var gruppen = def && def.g && !def.m, voll = L && daVoll(L.s);
    knopfStand("werte", { aus: !L, an: SA_AUF, zeichen: S ? "tablet" : C ? C.stoer ? "warn" : "pdf" : "tab",
      zahl: L && (L.zahl || S || C) ? (gruppen ? L.fertig + "/" + L.heute : L.zahl || "0") + (auf ? " !" : "") : "" });
    ELN.k.werte.toggleAttribute("data-ipads", !!S);
    knopfStand("ergebnis", { aus: !hier || saOhneLeitung() || !voll && !L.gezeigt, an: !!hier && L.gezeigt,
      saal: !!hier && saImSaal(hier) && !SCHWARZ,
      rahmen: !!hier && gruppen && voll && !L.gezeigt && !saFehlt(L).length });
  }
  // Die Gruppen, von denen noch etwas fehlt.
  function saFehlt(L) { return L.def.g && !L.def.m ? L.l.filter(function (x) { return x.heute && !x.voll && !x.aus && !x.fremd; }) : []; }
  // Zeigen und verdecken. Wird noch gesammelt und fehlt jemand, fragt es zuerst.
  function saErgebnis() {
    var name = saName(), L = name && saLage(name), n;
    if (!L || SA_AUF && !saFertig()) return;
    function tun() { SA_LETZT = name; saBitte(name, { gezeigt: !L.gezeigt }); }
    n = slDa(name) && !L.gezeigt ? saFehlt(L).length : 0;
    if (n) frage(n === 1 ? dw("askShowOne") : dw("askShow", n), dw("reveal"), tun); else tun();
  }

  // ── Auf und zu ──
  function saDef() { return DA_DEF[SA.name]; }
  // Eine Gruppe je Zeile, bei `multiple` ein Eintrag; sonst (Handzeichen) ein Feld.
  function saFelder(def) { return !def.g && !def.m; }
  function saUm(auf, name, wohin) {
    if (ROLLE !== "speaker" || !gebaut) return false;
    if (!auf) return SA_AUF && blattZu();
    name = name || saName();
    if (!DA_DEF[name]) return false;
    if (ZU) { zuSagen(); return false; }
    LSG_AUF = false; MAT_GROSS = false;
    if (SA_AUF) saFertig();
    else { SA_KL = KL.nr; SA_FRAGTE = KL.z === "fragt" ? Infinity : 0; }
    if (!SA_AUF || SA.name !== name) SA = { name: name, e: null, g: null, j: 0, t: null, fehler: "" };
    SA_LETZT = name; SA_SATZ = "";
    if (SA_AUF) blattTitel(); else { SA_AUF = true; blattOeffnen("werte"); }
    if (wohin) {
      Object.assign(SA, { t: null, fehler: "", tipp: 0, det: 0, marke: null }, wohin);
      if (wohin.fort) SA_SATZ = dw("notToday", daGruppe(saDef(), wohin.fort));
    }
    fit();
    saMalen();
    ELN.werte.focus({ preventScroll: true });
    return true;
  }
  // Solange keine Klasse feststeht, geht nichts hinein: Erst fragt das Blatt
  // „Klasse“, und nach der Wahl geht es hier von selbst weiter.
  function saKlasse(dann) {
    if (KL.z !== "fragt") return false;
    klBlatt(true);
    var nr = KL.nr;
    SA_DANN = function () { SA_DANN = null; dann(); if (KL.nr === nr) SA_FRAGTE = Date.now() + 5000; };
    return true;
  }
  // Das Blatt geht zu oder wechselt.
  function saWeg() {
    if (!saFertig()) hint(dw("refused", SA.t, SA.fehler));
    SA_AUF = false; SA.t = null; SA.fehler = ""; SA_SATZ = "";
    // Bei zwei Sammlungen stand dort die Wahl; das naechste Blatt braucht ihn wieder.
    BLATT.tsTitel.hidden = false;
    if (SA_T) SA_T.kopf.remove();
    SA_T = null;
    ELN.werte.textContent = "";
  }
  // Erstes Schliessen mit einem Wert, der nicht geht: Es sagt, warum.
  function saHalt() {
    if (SA.zu || saFertig()) return false;
    SA.zu = 1;
    return true;
  }
  function saZu() { return blattZu(true); }

  // ── Eingeben ──
  // Was in einem Feld steht, mit dem, was noch unterwegs ist: {t, offen}.
  function saWert(j, id) {
    var s = ST.dok.sammlungen[SA.name], f = saDef().f[j].n, e = s && id && s.eintraege[id], t = e && !e.weg && e.roh[f] != null ? e.roh[f] : "", offen = false;
    DA_WARTET.forEach(function (x) {
      if (x.id !== SA.name || x.e !== id || x.e == null) return;
      if (x.w.roh && f in x.w.roh) { t = x.w.roh[f] || ""; offen = true; }
      if (x.w.plus) {
        t = t || "0";
        if (x.w.plus[f]) { t = daText((daZahl(t) || 0) + x.w.plus[f], saDef().k); offen = true; }
      }
    });
    return { t: t, offen: offen };
  }
  // Das erste leere Feld eines Eintrags, -1 wenn alle etwas haben.
  function saLuecke(id) { return saDef().f.findIndex(function (f, j) { return !saWert(j, id).t; }); }
  // Die naechste Gruppe von heute, der noch etwas fehlt.
  function saNaechste(nach) {
    var l = saLage(SA.name).l.filter(function (x) { return x.heute && !x.fremd; }), i = l.findIndex(function (x) { return x.id === nach; });
    for (var n = 1; n <= l.length; n++) { var x = l[(i + n) % l.length]; if (!x.aus && saLuecke(x.id) >= 0) return x.id; }
    return null;
  }
  // Was getippt ist, hinausschicken. Ungueltiges bleibt stehen und sagt, warum.
  function saFertig() {
    if (!SA_AUF || SA.t == null) return true;
    var def = saDef(), f = def.f[SA.j], t = SA.t.replace(/[.,]$/, ""), war = saWert(SA.j, SA.e).t;
    if (t === war.replace(/[.,]/, def.k) || (t === "" && !war)) { SA.t = null; SA.fehler = ""; return true; }
    var roh = {}, p;
    roh[f.n] = t === "" ? null : t;
    p = saPruefe(SA.name, roh);
    if (!p.ok) { SA.fehler = p.satz; saMalen(); return false; }
    var w = { roh: roh }, neu = !SA.e;
    if (neu) {
      var s = ST.dok.sammlungen[SA.name] || { eintraege: {} };
      if (Object.keys(s.eintraege).filter(function (n) { return !s.eintraege[n].weg; }).length >= DA_MAX) { SA.fehler = dw("full", DA_MAX); saMalen(); return false; }
      do SA_NR++; while (s.eintraege[FENSTER + "-" + SA_NR]);
      SA.e = FENSTER + "-" + SA_NR;
      if (def.g && SA.g != null) w.g = SA.g;
    }
    if (!saBitte(SA.name, w, SA.e)) { if (neu) SA.e = null; SA.fehler = dw("lost"); saMalen(); return false; }
    SA.t = null; SA.fehler = "";
    return true;
  }
  // Das Zahlenfeld auf, an diesem Feld.
  function saFeld(id, j) {
    if (saKlasse(function () { saUm(true, SA.name, { tipp: 1, e: id, j: j }); }) || !saFertig()) return;
    Object.assign(SA, { tipp: 1, det: 0, e: id, j: j, marke: null });
    saMalen();
  }
  // „Eintippen“: dort weiter, wo noch etwas fehlt.
  function saEintippen() {
    if (!saFertig()) return;
    if (SA.tipp && !SA.det) { SA.tipp = 0; saMalen(); return; }
    var def = saDef(), id = def.m ? null : def.g ? saNaechste(null) || "g:" + def.g[0] : "e";
    saFeld(id, id ? Math.max(0, saLuecke(id)) : 0);
  }
  function saTippe(z) {
    if (!SA.tipp || saGesperrt() || saFremd()) return;
    var k = saDef().k, t = SA.t, f = saDef().f[SA.j];
    if (z === "weg") t = t === null ? saWert(SA.j, SA.e).t.slice(0, -1) : t.slice(0, -1);
    else if (z === "-") {
      if (!(f.min == null || f.min < 0)) return;
      t = t === null ? saWert(SA.j, SA.e).t : t;
      t = /^[\-\u2212]/.test(t) ? t.slice(1) : "\u2212" + t;
    } else if (z === ",") {
      if (f.ganz) return;
      t = t || "0";
      if (/[.,]/.test(t)) return;
      t += k;
    } else {
      t = t === null ? "" : t;
      if (t.length >= 16) return;
      t = (/^[\-\u2212]?0$/.test(t) ? t.slice(0, -1) : t) + z;
    }
    SA.t = t; SA.fehler = ""; SA.zu = 0;
    saMalen();
  }
  function saMehrals(n) {
    if (saGesperrt() || !saFertig()) return;
    var w = {}, f = saDef().f[SA.j], x = (daZahl(saWert(SA.j, SA.e).t) || 0) + n;
    if ((f.min != null && x < f.min) || (f.max != null && x > f.max)) {
      SA.fehler = x < f.min ? dw("atLeast", daText(f.min, saDef().k)) : dw("atMost", daText(f.max, saDef().k));
      saMalen(); return;
    }
    SA.fehler = "";
    w[f.n] = n;
    saBitte(SA.name, { plus: w }, SA.e);
  }
  // OK: das naechste Feld, nach dem letzten die naechste Gruppe, der etwas fehlt,
  // oder ein neuer Eintrag. Fehlt nichts mehr, geht das Zahlenfeld zu.
  function saWeiter(um) {
    if (!SA.tipp || saGesperrt() || !saFertig()) return;
    var def = saDef(), j = SA.j + um, n;
    if (j >= 0 && j < def.f.length) SA.j = j;
    else if (um > 0) {
      if (def.m && SA.e) { SA.e = null; SA.j = 0; }
      else if (def.g && !def.m && (n = saNaechste(SA.e))) { SA.e = n; SA.j = saLuecke(n); }
      else SA.tipp = 0;
    }
    saMalen();
  }
  function saGruppeUm(um) {
    if (!SA.tipp || !saFertig()) return;
    var def = saDef();
    if (saFelder(def)) SA.j = Math.max(0, Math.min(def.f.length - 1, SA.j + um));
    else {
      var l = saLage(SA.name).l.filter(function (x) { return !x.fremd && (def.m || x.heute); });
      if (def.m) l.push({ id: null });
      SA.e = l[Math.max(0, Math.min(l.length - 1, l.findIndex(function (x) { return x.id === SA.e; }) + um))].id;
    }
    saMalen();
  }
  function saGesperrt() { return KL.z === "laedt" || KL.z === "fragt" || saOhneLeitung(); }
  // Ein Eintrag, den dieses Deck nicht kennt: ansehen und ausblenden, mehr nicht.
  function saFremd() { return !!SA.e && saLage(SA.name).l.some(function (x) { return x.id === SA.e && x.fremd; }); }

  // ── iPads sammeln, der zweite Schalter ──
  // Was ein iPad meldete, nachdem hier jemand von Hand schrieb.
  function saNehmen(id) {
    var def = saDef(), S = slDa(SA.name), l = S && S.nein[id], roh = {};
    if (!l) return false;
    if (saGesperrt() || !saFertig()) return true;
    def.f.forEach(function (f, j) { roh[f.n] = l[j]; });
    frage(saWer(def, saLage(SA.name).l.filter(function (x) { return x.id === id; })[0]) + ": " + slNein(def, id), dw("take"),
      function () { saBitte(SA.name, { roh: roh }, id); });
    return true;
  }
  function saSammeln() {
    var name = SA.name, def = saDef(), S = slDa();
    if (SL_WARTET || !saFertig() || saKlasse(function () { saUm(true, name); saSammeln(); })) return;
    function los(neu) { Object.assign(SA, { tipp: 0, det: 0, marke: null }); slWunsch("oeffne", neu ? { id: name, neu: 1 } : { id: name }); }
    function auf() {
      if (def.g && !def.m && !saFehlt(saLage(name)).length) frage(dw("askAgain"), dw("clearGo"), function () { los(1); });
      else los();
    }
    // Es laeuft immer nur eine Sammlung, vielleicht die andere dieser Folie.
    if (S) frage(dw("askEnd"), dw("end"), S.id === name ? function () { slWunsch("beende", { id: name }); } : auf);
    else if (csvDa(name)) frage(dw("csvAsk"), dw("end"), auf); else auf();
  }
  function saDetails() { if (saFertig()) { SA.det = SA.det ? 0 : 1; saMalen(); } }

  // ── Das Geruest ──
  function saGeruest(def) {
    var k = ELN.werte, T = SA_T, f = saFelder(def), zu;
    if (T) T.kopf.remove();
    k.textContent = "";
    T = SA_T = { name: SA.name, f: f, z: Object.create(null), kopf: bau("div", "ts-sp-wkopf") };
    zu = BLATT.querySelector(".ts-sp-blattzu");
    zu.parentNode.insertBefore(T.kopf, zu);
    T.um = bau("div", "ts-sp-seg", T.kopf);
    T.stand = bau("small", "ts-sp-wstand", T.kopf);
    T.satz = bau("p", "ts-sp-wsatz", k);
    T.satz.setAttribute("role", "status");
    // Die Spalten: Nummer, Felder, Zustand. Ab sieben Feldern rollt die Mitte.
    T.liste = bau("div", "ts-sp-wliste", k);
    T.liste.style.setProperty("--wf", def.f.length);
    if (!f) {
      var l = def.g ? def.g.map(String) : ["999"], n = Math.max.apply(null, l.map(function (g) { return g.length; }));
      if (def.m) n = def.g ? n + 4 : 3;
      if (n > 2) T.liste.style.setProperty("--wn", "min(30%," + (n * .62 + .6).toFixed(1) + "em)");
      var kopf = bau("div", "ts-sp-wreihe", T.liste);
      bau("span", "", kopf);
      def.f.forEach(function (x) { bau("span", "", kopf).textContent = daFeld(x); });
      bau("span", "", kopf);
    }
    T.leib = bau("div", "", T.liste);
    if (def.m) saKnopf(T.liste, "+ " + pw("new"), "neu", function () { saFeld(null, 0); });
    T.rechts = bau("div", "ts-sp-wrechts", k);
    saPad(T, def);
    T.bild = bau("div", "ts-sp-wbild", T.rechts);
    saDetailsBauen(T, def);
    T.fuss = bau("div", "ts-sp-wfuss", k);
    platzKnopf(T.fuss, "w-tippen", "tippen", dw("typeIn"), "", saEintippen);
    platzKnopf(T.fuss, "w-ipads", "tablet", dw("collect"), "", saSammeln);
    platzKnopf(T.fuss, "w-qr", "qr", dw("qrCode"), "", function () { var S = slDa(SA.name); if (S) slKarte(!S.karte); });
    platzKnopf(T.fuss, "w-details", "mehr", dw("details"), "", saDetails);
  }
  function saKnopf(wohin, text, t, tun, name) {
    var b = blattTaste(wohin, text, tun);
    b.dataset.t = t;
    if (name) b.setAttribute("aria-label", name);
    return b;
  }
  function saPad(T, def) {
    var p = T.pad = bau("div", "ts-sp-wpad", T.rechts), o, feld;
    if (def.m && def.g) {
      T.gr = bau("div", "ts-sp-wgr", p);
      def.g.forEach(function (g) {
        saKnopf(T.gr, g, "g:" + g, function () {
          var x = T.jetzt, da = x ? x.name : SA.g;
          SA.g = da === g ? null : g;
          if (SA.e) saBitte(SA.name, { g: SA.g }, SA.e);
          saMalen();
        }, daGruppe(def, g));
      });
    }
    o = bau("div", "ts-sp-woben", p);
    T.wer = bau("span", "", o);
    bau("b", "", T.wer); bau("br", "", T.wer); bau("span", "", T.wer);
    T.zaehlen = T.f && def.f.every(function (x) { return x.ganz; });
    if (T.zaehlen) {
      T.a = saKnopf(o, "\u22121", "z:m1", function () { saMehrals(-1); });
      T.b = saKnopf(o, "+1", "z:p1", function () { saMehrals(1); });
      T.a.dataset.oft = T.b.dataset.oft = "1";
    } else {
      T.a = saKnopf(o, dw("counts"), "zaehlt", function () { if (saFertig()) saBitte(SA.name, { st: T.jetzt.aus ? "ok" : "aus" }, SA.e); });
      T.b = saKnopf(o, dw("release"), "frei", function () { slWunsch("loese", { id: SA.name, g: slGebunden(def, T.jetzt) }); });
    }
    feld = T.tasten = bau("div", "ts-sp-wzahlen", p);
    [7, 8, 9, 0, "weg", 4, 5, 6, ",", "-", 1, 2, 3, "ok"].forEach(function (z) {
      var b = saKnopf(feld, z === "weg" ? "" : z === "," ? def.k : z === "-" ? "\u00b1" : z === "ok" ? dw("ok") + " \u21b5" : String(z),
        "z:" + ({ ",": "komma", "-": "vz" }[z] || z), function () { if (z === "ok") saWeiter(1); else saTippe(String(z)); }, z === "weg" ? dw("del") : "");
      if (z === "weg") wzBild(b, "weg");
      b.dataset.oft = "1";
    });
  }
  // Was man selten braucht. Was gerade nicht geht, ist blass und bleibt stehen.
  function saDetailsBauen(T, def) {
    var d = T.det = bau("div", "ts-sp-wdet", ELN.werte), s = spalten(d), a = bau("div", "", s), b = bau("div", "", s), name = SA.name;
    var alle = DA.filter(function (el) { return el.dataset.daName === name; }), hier = SLIDES[STEPS[current].slide];
    function erst(fn) { return alle.filter(function (el) { return hier.contains(el) && fn(el); })[0] || alle.filter(fn)[0]; }
    function frei() { return !saOhneLeitung() && KL.z !== "laedt"; }
    function ipad() { return !!slDa(name) && !SL_WARTET && !saOhneLeitung(); }
    function ansicht(w) { return function () { saBitte(name, { ansicht: w() }); }; }
    function lage() { return saLage(name); }
    var balken = erst(function (el) { return el.dataset.daArt === "balken"; }), gerade = erst(function (el) { return el.dataset.daArt === "punkte" && daGeo(el).fit; });
    T.bildEl = erst(function (el) { return el.dataset.daArt !== "tab"; });
    T.detBild = T.bildEl ? bau("div", "", a) : null;
    function stufe(t, text, wert, max, setze) {
      var o = bau("div", "ts-sp-wstufe", a), v;
      bau("span", "", o).textContent = gross(text);
      blattStand(saKnopf(o, "\u2212", t + "-", function () { setze(wert() - 1); }, text + " \u2212"), null, function () { return frei() && wert() > 1; }).dataset.oft = "1";
      v = bau("b", "", o);
      blattStand(saKnopf(o, "+", t + "+", function () { setze(wert() + 1); }, text + " +"), null, function () {
        v.textContent = wert(); return frei() && wert() < max(); }).dataset.oft = "1";
    }
    if (balken) {
      var pr = function () { var x = (lage().s.ansicht || {}).prozent; return typeof x === "boolean" ? x : !!daGeo(balken).prozent; };
      blattSeg(a, dw("details"), [[dw("percent"), ansicht(function () { return { prozent: true }; }), pr],
        [dw("count"), ansicht(function () { return { prozent: false }; }), function () { return !pr(); }]]);
    }
    if (def.g) stufe("bis", dw("upTo"), function () { var L = lage(); return Math.min((L.s.ansicht || {}).bis || L.heute, L.heute); }, function () { return lage().heute; },
      function (n) { saBitte(name, { ansicht: { bis: n >= lage().heute ? null : n } }); });
    if (def.gz != null) stufe("heute", dw("groupsToday"), function () { return lage().heute; }, function () { return def.g.length; }, function (n) {
      var L = lage(), weg = L.l.filter(function (x) { return x.i !== null && x.i >= n && x.i < L.heute && !x.leer; });
      if (n < L.heute && weg.length) frage(dw("askFewer", daGruppe(def, weg[weg.length - 1].name)), dw("exclude"), function () { saBitte(name, { heute: n }); });
      else saBitte(name, { heute: n });
    });
    function zeile(t, zeichen, text, tun, o) { var k = blattZeile(b, zeichen, text, tun, o); k.dataset.t = t; return k; }
    csvBauen(b, name, zeile);
    if (gerade) {
      var ger = function () { return (lage().s.ansicht || {}).gerade === true; };
      zeile("gerade", "regler", dw("line"), ansicht(function () { return { gerade: !ger() }; }), { an: ger, da: frei });
    }
    if (slGeht(def)) {
      if (def.g) zeile("sl:weiter", "tablet", dw("passOn"), function () { slWunsch("weitergeben", { id: name, an: slDa(name).weitergeben ? 0 : 1 }); },
        { an: function () { return !!(slDa(name) || {}).weitergeben; }, da: ipad });
      zeile("sl:code", "qr", dw("newCode") + " \u2026", function () {
        frage(dw("askCode"), dw("newCode"), function () { slWunsch("neuercode", { id: name }); }); }, { da: ipad });
      zeile("sl:adresse", "schirm", dw("otherAddress"), function () { slWunsch("adresse", { id: name }); }, { da: function () { return ipad() && slDa(name).wahl > 1; } });
    }
    zeile("csv", "pdf", dw("csv"), function () {
      saCsvSichern(name).then(function (r) { SA_SATZ = r.ok ? dw("saved", r.name) : r.text || klSatz(r.fehler || "rechte"); saMalen(); });
    }, { da: function () { return daVoll(lage().s) && (!!KL.app || !navigator.maxTouchPoints); } });
    zeile("leeren", "leer", dw("clear") + " \u2026", function () { frage(dw("askClear"), dw("empty"), function () { saBitte(name, { leeren: true }); }); },
      { da: function () { return frei() && daVoll(lage().s); } });
    zeile("zurueck", "undo", dw("bringBack"), function () { saBitte(name, { zurueck: true }); }, { da: function () { return frei() && (KL.sack || []).indexOf(name) >= 0; } });
  }

  // ── Malen ──
  function saText(el, t) { if (el.textContent !== t) el.textContent = t; }
  // Der Satz hat zwei Zeilen Platz. Am Handy mit breiter Schrift reichen sie nicht immer:
  // Dann wird der Dateiname `n` darin kuerzer und geht zuletzt ganz, nicht das Ende des Satzes.
  function saPassend(el, t, n) {
    if (!n || t.indexOf(n) < 0) { el.tsSoll = ""; saText(el, t); return; }
    var soll = el.clientWidth + "|" + t;
    if (el.tsSoll === soll) return;
    el.tsSoll = soll;
    [n, csvKurz(n, 14), "CSV"].some(function (k) {
      saText(el, t.split(n).join(k));
      return el.scrollHeight <= el.clientHeight + 1;
    });
  }
  // Rechts in der Zeile: [Zeichen, Wort, was ein Vorleser sagt].
  function saZustand(def, S, x) {
    if (x.aus) return ["", "\u2013", dw(S && S.neu[x.id] ? "newExcluded" : "excluded")];
    if (S && S.nein[x.id]) return ["", "!", dw("wanted")];
    if (x.leer) return slGebunden(def, x) ? ["tablet", "", dw("ipad")] : ["", "", ""];
    if (x.voll && !x.notiz) return ["haken", "", dw("valid")];
    if (!x.voll && !x.rest && !x.fremd) return ["", "", x.notiz];
    return ["", (def.s != null && x.voll && saSumme(def, x.z) !== def.s ? daText(saSumme(def, x.z), def.k) + " " : "") + "!", x.notiz];
  }
  function saZeile(T, def, S, x, nr) {
    var id = x.id || "", z = T.z[id], n = T.f ? 1 : def.f.length, i;
    if (!z) {
      z = T.z[id] = bau("div", "ts-sp-wreihe ts-sp-wzeile");
      z.dataset.id = id;
      bau("b", "", z);
      for (i = 0; i < n; i++) (function (j) {
        var c = bau("button", "ts-sp-wfeld", z);
        c.type = "button"; c.dataset.oft = "1"; c.dataset.t = "f:" + id + ":" + j;
        c.addEventListener("click", function (e) { e.stopPropagation(); saFeld(x.id, j); });
      })(T.f ? nr : i);
      if (!T.f) {
        i = bau("small", "", z);
        i.dataset.zeichen = "";
        // Auf dem „!“ einer Gruppe, deren iPad etwas anderes meldet, steht die Frage.
        i.addEventListener("click", function (e) { if (saNehmen(x.id)) e.stopPropagation(); });
      }
      // Der Rand der Zeile gilt dem ersten Feld.
      z.addEventListener("click", function () { saFeld(x.id, T.f ? nr : 0); });
    }
    var wer = T.f ? daFeld(def.f[nr]) : def.m ? nr + 1 + (x.name ? " \u00b7 " + x.name : "") : String(x.name);
    var sag = T.f ? "" : def.m ? dw("nr") + " " + (nr + 1) + (x.name ? ", " + daGruppe(def, x.name) : "") : daGruppe(def, x.name);
    var hier = !!SA.tipp && !SA.det && (T.f ? SA.j === nr : (SA.e || "") === id);
    saText(z.firstChild, wer);
    z.toggleAttribute("data-jetzt", hier);
    z.toggleAttribute("data-marke", !!id && SA.marke === id);
    z.toggleAttribute("data-aus", !T.f && !!x.aus);
    for (i = 0; i < n; i++) {
      var j = T.f ? nr : i, c = z.children[i + 1], w = saWert(j, x.id), an = hier && j === SA.j, t = (an && SA.t !== null ? SA.t : w.t).replace(/[.,]/, def.k);
      saText(c, t || (an ? "" : T.f ? "\u2013" : "\u00b7"));
      c.toggleAttribute("data-an", an);
      c.toggleAttribute("data-leer", !t);
      c.toggleAttribute("data-offen", w.offen && !(an && SA.t !== null));
      c.toggleAttribute("data-fehler", an && !!SA.fehler);
      c.setAttribute("aria-label", (sag ? sag + ", " : "") + daFeld(def.f[j]) + (t ? ": " + t : ""));
      if (an) { c.setAttribute("aria-current", "true"); T.feld = c; } else c.removeAttribute("aria-current");
      if (an) T.zeile = z;
    }
    if (T.f) return z;
    var st = saZustand(def, S, x), s = z.lastChild;
    if (s.dataset.zeichen !== st[0] || !st[0] && s.textContent !== st[1]) {
      s.textContent = st[1]; s.dataset.zeichen = st[0];
      if (st[0]) wzBild(s, st[0]);
    }
    if (st[2]) { s.setAttribute("role", S && S.nein[id] ? "button" : "img"); s.setAttribute("aria-label", st[2]); s.title = st[2]; }
    else { s.removeAttribute("role"); s.removeAttribute("aria-label"); s.title = ""; }
    return z;
  }
  // Der eine Satz: erst, was nicht stimmt, sonst, wo die Klasse gerade steht.
  function saSatz(L, S, F) {
    var def = L.def, x = SA_T.jetzt, C = csvSagt(SA.name), geht = slGeht(def) && !!KL.app && F !== "alt", n = L.l.filter(function (y) { return !y.leer; }).length, fehlt, nein;
    if (SA.fehler) return "! " + SA.fehler;
    if (SA_SATZ) return SA_SATZ;
    if (saOhneLeitung()) return "! " + gross(dw("lost"));
    if (C && C.stoer) return "! " + C.satz;
    if (F === "netz" || S && /^(netz|port)$/.test(S.warnung)) return "! " + dw("noNet");
    if (S && S.warnung === "umzug") return "! " + dw("moved");
    if (S && S.karte && SCHWARZ) return dw("black");
    if (S && S.karte && EIS) return dw("frozen");
    if (S && !S.da && S.stufe) return dw("nobody");
    if (x && SA.tipp && !SA_T.f) {
      nein = slNein(def, x.id);
      if (nein || x.notiz && (x.fremd || x.rest || x.voll && (def.s == null || saSumme(def, x.z) === def.s)))
        return "! " + saWer(def, x) + ": " + (nein || x.notiz);
    }
    if (C && C.satz) return C.satz + (C.voll ? "" : " " + dw(L.gezeigt ? "sShown" : "sHidden"));
    if (SA_T.zaehlen) {
      fehlt = saSumme(def, L.l[0].z);
      return (fehlt === 1 ? dw("sVoteOne") : dw("sVotes", daText(fehlt, def.k))) + " " + dw(L.gezeigt ? "sShown" : "sHidden");
    }
    if (L.gezeigt) return dw("sShown") + (geht ? " " + dw("sAgain") : "");
    var da = !S ? "" : S.da === 1 ? dw("ipadOne") : S.da ? dw("ipadMany", S.da) : dw("sNone");
    if (S && !n) return (S.karte ? dw("sQr") + " " : "") + da;
    if (!n && F !== "zu") return KL.app && !geht ? dw("sHidden") : dw(geht ? "sEmpty" : "sNoApp");
    fehlt = saFehlt(L);
    if (def.g && !def.m && !fehlt.length) return dw("sAll");
    var l = fehlt.map(function (y) { return y.name; }).join(", ");
    l = def.m ? dw("nValues", n) : !def.g ? "" : fehlt.length === 1 ? dw("missOne", l) : fehlt.length > 4 || l.length > 24 ? dw("missMany", fehlt.length) : dw("missGroups", l);
    return [F === "zu" ? dw("collectOver") : da, l, F === "zu" || S && !def.m ? "" : dw("sHidden")].filter(Boolean).join(" ");
  }
  function saWer(def, x) { return def.m ? dw("nr") + " " + (SA_T.l.findIndex(function (y) { return y.id === x.id; }) + 1) : daGruppe(def, x.name); }
  function saMalen() {
    if (!SA_AUF || !ELN.werte.isConnected) return;
    var k = ELN.werte, L = saLage(SA.name), def = L.def, T = SA_T, S = slDa(SA.name), zwei = !!PLAN.zwei, zu = saGesperrt(), i;
    var F = SL_LAGE.k === ST.k && SL_LAGE.fehlt; F = F && F.id === SA.name ? F.was : "";
    if (!T || T.name !== SA.name) { saGeruest(def); T = SA_T; }
    // Die Zeilen: jede Gruppe von heute, dann, was das Deck nicht kennt.
    var l = T.l = L.l.filter(function (x) { return def.m || T.f || x.heute || x.fremd; }), neu = null;
    if (SA.tipp && !T.f && !l.some(function (x) { return x.id === SA.e; })) {
      if (def.m) neu = { id: SA.e, name: SA.g, z: [], leer: true, neu: 1 };
      else { SA.e = l[0].id; SA.t = null; }
    }
    T.jetzt = l.filter(function (x) { return x.id === SA.e; })[0] || null;
    T.zeile = T.feld = null;
    var reihen = T.f ? def.f.map(function (f, j) { T.z.e = T["r" + j]; return T["r" + j] = saZeile(T, def, S, l[0], j); })
      : l.concat(neu || []).map(function (x, j) { return saZeile(T, def, S, x, j); });
    // Wer unten steht, sieht auch die naechste Zeile der Datei.
    var o = T.liste, mit = !SA.tipp && !SA.det && csvDa(SA.name) && T.leib.children.length && reihen.length > T.leib.children.length
      && o.scrollTop + o.clientHeight > o.scrollHeight - 4;
    for (i = 0; i < reihen.length; i++) if (T.leib.children[i] !== reihen[i]) T.leib.insertBefore(reihen[i], T.leib.children[i] || null);
    while (T.leib.children.length > reihen.length) { delete T.z[T.leib.lastChild.dataset.id]; T.leib.lastChild.remove(); }
    // Kopf und Satz
    var hier = saHier(), um = hier.length > 1 && hier.indexOf(SA.name) >= 0, wahl = um ? hier.join("|") : "";
    if (T.wahl !== wahl) {
      T.wahl = wahl; T.um.textContent = "";
      if (um) hier.forEach(function (n) { saKnopf(T.um, n, "s:" + n, function () { if (n !== SA.name && saFertig()) saUm(true, n); }); });
    }
    BLATT.tsTitel.hidden = um; T.um.hidden = !um;
    if (um) hier.forEach(function (n, j) {
      var b = T.um.children[j], lauft = !!slDa(n), bild = b.querySelector("svg");
      b.setAttribute("aria-pressed", String(n === SA.name));
      if (lauft && !bild) b.insertBefore(wzBild(null, "tablet"), b.firstChild); else if (!lauft && bild) bild.remove();
    });
    var fremd = hier.indexOf(SA.name) < 0 ? SLIDES.findIndex(function (f) { return DA.some(function (el) { return el.dataset.daName === SA.name && f.contains(el); }); }) + 1 : 0;
    saText(T.stand, [L.zahl, S && S.code ? slCode(S) : "", fremd && zwei ? pw("boardTo", fremd) : ""].filter(Boolean).join(" \u00b7 "));
    if (T.satz.parentNode !== (zwei ? T.kopf : k)) (zwei ? T.kopf : k).insertBefore(T.satz, zwei ? null : T.liste);
    saPassend(T.satz, KL.z === "laedt" ? "" : saSatz(L, S, F), (csvSagt(SA.name) || {}).name);
    // Was offen ist
    T.liste.hidden = !!SA.det; T.det.hidden = !SA.det;
    T.rechts.hidden = !!SA.det || !zwei && !SA.tipp;
    T.pad.hidden = !SA.tipp;
    k.toggleAttribute("data-det", !!SA.det);
    k.style.setProperty("--wh", Math.max(44, Math.min(56, Math.floor((PLAN.blatt[3] - 540) / 3))) + "px");
    k.toggleAttribute("data-breit", innerWidth >= 800);
    k.toggleAttribute("data-eng", innerWidth < 375);
    if (SA.tipp) saPadMalen(T, def, S, zu);
    if (SA.det) T.det.querySelectorAll("button").forEach(function (b) { if (b.tsStand) b.tsStand(); });
    saBild(T, L, SA.det ? T.detBild : zwei && !SA.tipp ? T.rechts : null);
    // Der Fuss
    var geht = slGeht(def) && !!KL.app && F !== "alt", oeffnet = SL_LAGE.oeffnet === SA.name;
    knopfStand("w-tippen", { an: SA.tipp && !SA.det });
    knopfStand("w-ipads", { an: !!S || oeffnet, aus: !geht || saOhneLeitung() || KL.z === "laedt", rahmen: geht && !S && !oeffnet && !SA.tipp && !daVoll(L.s) });
    knopfStand("w-qr", { an: !!S && !!S.karte && !!S.qr, saal: !!S && !!S.karte && !!S.qr && !SCHWARZ, aus: !S || !S.qr || saOhneLeitung() });
    knopfStand("w-details", { an: SA.det });
    saRollen(T);
    if (mit) o.scrollTop = o.scrollHeight;
  }
  function saPadMalen(T, def, S, zu) {
    var x = T.jetzt, f = def.f[SA.j], fremd = x && x.fremd, z = def.f.map(function (y, j) {
      return daZahl((j === SA.j && SA.t !== null ? SA.t : saWert(j, SA.e).t).replace(/[.,]$/, "")); });
    var leer = z.every(function (v) { return v === null; }), wer = T.wer.children;
    saText(wer[0], T.f ? daFeld(f) : x ? saWer(def, x) : dw("nr") + " " + (T.l.length + 1));
    // Darunter die Summe, sonst das Feld, wo sein Name mehr sagt als die Spalte.
    saText(wer[2], T.zaehlen ? "" : def.s != null && !leer ? dw("of", daText(saSumme(def, z), def.k), daText(def.s, def.k))
      : !T.f && daFeld(f).length > 2 ? daFeld(f) : z[SA.j] === null ? dw("stillOpen") : "");
    if (T.zaehlen) T.a.disabled = T.b.disabled = zu;
    else {
      T.a.disabled = zu || !x || x.leer && !fremd; T.a.setAttribute("aria-pressed", String(!T.a.disabled && !x.aus));
      T.b.disabled = zu || !!SL_WARTET || !x || !slGebunden(def, x);
    }
    if (T.gr) def.g.forEach(function (g, i) { T.gr.children[i].disabled = zu; T.gr.children[i].setAttribute("aria-pressed", String((x ? x.name : SA.g) === g)); });
    [].forEach.call(T.tasten.children, function (b) {
      var t = b.dataset.t;
      b.disabled = zu || fremd && t !== "z:ok" || t === "z:komma" && !!f.ganz || t === "z:vz" && !(f.min == null || f.min < 0);
    });
  }
  // Das Bild fuer die Lehrkraft, mit allem, was da ist.
  function saBild(T, L, ziel) {
    T.bild.hidden = !ziel || !T.bildEl;
    if (T.bild.hidden) return;
    if (T.bild.parentNode !== ziel) ziel.appendChild(T.bild);
    var c = T.bild.firstChild, geo = daGeo(T.bildEl), b = ziel.clientWidth, h = SA.det ? PLAN.form === "flach" ? 90 : 130 : Math.round(b * 9 / 16), m;
    if (!b) return;
    if (!c) {
      c = T.bildEl.cloneNode(true);
      namenEindeutig(c);
      c.className = "ts-data"; c.removeAttribute("style"); c.tsListe = null;
      T.bild.appendChild(c);
      T.bild.style.background = folienGrund(SLIDES.filter(function (f) { return f.contains(T.bildEl); })[0]);
    }
    m = Math.min((b - 16) / geo.w, (h - 12) / geo.h);
    T.bild.style.height = h + "px";
    c.style.cssText = "position:relative;width:" + Math.round(geo.w * m) + "px;height:" + Math.round(geo.h * m) + "px";
    // Noch nichts zu sehen: auch kein leeres Blatt Papier.
    T.bild.style.visibility = L.fertig ? "" : "hidden";
    var offen = Object.assign({}, L.s, { gezeigt: true, ansicht: Object.assign({}, L.s.ansicht) });
    delete offen.ansicht.bis;
    daMalen(c, offen);
  }
  // Die gewaehlte Zeile ins Bild, aber nur, wenn sich die Wahl aendert: Wer
  // selbst rollt, dem rutscht nichts weg.
  function saRollen(T) {
    var o = T.liste, wo = [SA.tipp, SA.e, SA.j, SA.marke, SA.det, o.clientHeight].join(), z = T.zeile || T.leib.querySelector("[data-marke]");
    if (wo === T.wo || SA.det) return;
    T.wo = wo;
    if (!z) return;
    var kopf = T.f ? 0 : 18, y = z.offsetTop, h = z.offsetHeight, c = T.feld, l, r;
    if (y - kopf < o.scrollTop) o.scrollTop = y - kopf; else if (y + h > o.scrollTop + o.clientHeight) o.scrollTop = y + h - o.clientHeight;
    if (!c || T.f || o.scrollWidth <= o.clientWidth) return;
    l = c.offsetLeft - z.firstChild.offsetWidth; r = c.offsetLeft + c.offsetWidth + z.lastChild.offsetWidth;
    if (l < o.scrollLeft) o.scrollLeft = l; else if (r > o.scrollLeft + o.clientWidth) o.scrollLeft = r - o.clientWidth;
  }

  // ── Tasten ──
  function saBauen() {
    ELN.werte = bau("section", "ts-sp-werte");
    ELN.werte.tabIndex = -1;
    var k = ELN.werte;
    // Der Fokus bleibt am Blatt: Nach einem Tipp gehen die Ziffern der Tastatur
    // weiter hierher und nicht an die Uhr.
    k.addEventListener("mousedown", function (e) { e.preventDefault(); k.focus({ preventScroll: true }); });
    k.addEventListener("click", function (e) { if (e.detail && !k.contains(document.activeElement)) k.focus({ preventScroll: true }); });
    // Was das Blatt zuletzt meldete, gilt bis zum naechsten Griff.
    k.addEventListener("click", function () { SA_SATZ = ""; }, true);
    k.addEventListener("keydown", saTaste);
    // Auch nach einem Griff daneben, etwa in die Leiste: Solange das Blatt offen
    // ist, gehoeren die Ziffern ihm und nicht der Uhr. Was ein Knopf als Taste
    // schickt, kommt vom Dokument selbst und bleibt, was es ist.
    addEventListener("keydown", function (e) {
      if (!SA_AUF || e.target === document || k.contains(e.target) || tippt(e) || !/^([0-9,.]|Backspace|Enter)$/.test(e.key)) return;
      if (e.target.closest && e.target.closest("dialog,[role=dialog],[role=menu]")) return;
      saTaste(e);
    }, true);
  }
  function saTaste(e) {
    if (e.metaKey || e.ctrlKey || e.altKey || !SA_AUF) return;
    var knopf = e.target.tagName === "BUTTON" && !(SA.tipp && e.target.classList.contains("ts-sp-wfeld"));
    if (knopf && (e.key === "Enter" || e.key === " ")) { if (ELN.werte.contains(e.target)) e.stopPropagation(); return; }
    var tun = null;
    if (/^[0-9]$/.test(e.key)) tun = function () { if (!SA.tipp) saEintippen(); saTippe(e.key); };
    else if (/^[,.]$/.test(e.key)) tun = function () { saTippe(","); };
    else if (e.key === "-") tun = function () { saTippe("-"); };
    else if (e.key === "Backspace") tun = function () { saTippe("weg"); };
    else if (e.key === "Enter") tun = function () { saWeiter(e.shiftKey ? -1 : 1); };
    else if (e.key === "ArrowUp" || e.key === "ArrowDown") tun = function () { saGruppeUm(e.key === "ArrowUp" ? -1 : 1); };
    if (!tun) return;
    e.preventDefault(); e.stopPropagation();
    if (!SA.det) tun();
  }

  // ── Tippen auf der Folie ──
  //
  // Finger und Maus oeffnen das Blatt an der Zelle oder am Punkt; der Stift
  // schreibt, auch als Tupfer. Die Buehne kennt nichts davon.
  function saTreffer(x, y) {
    var st = STEPS[current];
    if (ROLLE !== "speaker" || TAFEL || !st || !modulZeigt("values")) return null;
    for (var i = DA.length - 1; i >= 0; i--) {
      var el = DA[i], r = el.getBoundingClientRect();
      if (!r.width || !SLIDES[st.slide].contains(el) || zustand(el, st.step) < 2) continue;
      if (x < r.left || x > r.right || y < r.top || y > r.bottom) continue;
      return { el: el, x: x, y: y };
    }
    return null;
  }
  function saTipp(t) {
    var el = t.el, name = el.dataset.daName, def = DA_DEF[name], geo = daGeo(el), r = el.getBoundingClientRect(), m = geo.w / r.width;
    var px = (t.x - r.left) * m, py = (t.y - r.top) * m, L = saLage(name), nah = null, n = -1;
    if (el.dataset.daArt === "tab") {
      var j = Math.max(0, Math.min(def.f.length - 1, Math.floor((px - geo.x0) / ((geo.x1 - geo.x0) / def.f.length)))), e = def.g || def.m ? null : "e";
      var i = Math.max(0, Math.floor((py - geo.kopf) / geo.zeile));
      if (def.m) {
        // Wie die Tabelle selbst: Viele Zeilen werden niedriger, die aeltesten fallen weg.
        var alle = L.l.filter(function (x) { return !x.fremd; }), platz = Math.floor(geo.zeilen / 0.6 + 0.000001), zahl = Math.min(platz, Math.max(geo.zeilen, alle.length));
        i = Math.max(0, Math.floor((py - geo.kopf) / (geo.zeilen * geo.zeile / zahl)));
        var erste = alle.length > platz ? alle.length - platz + 1 : 0, x = alle[erste ? erste + i - 1 : i];
        e = x ? x.id : null;
        if (!x) j = 0;
      } else if (def.g) {
        // Eine Gruppe, die heute nicht dabei ist, oder die Summe: nie eine andere Zeile.
        if (i >= L.heute) return saUm(true, name, i < def.g.length ? { det: 1, fort: def.g[i] } : null);
        e = "g:" + def.g[i];
      }
      e = { tipp: 1, e: e, j: j };
      return saKlasse(function () { saUm(true, name, e); }) || saUm(true, name, e);
    }
    // 22 Pixel um einen Punkt: so gross wie ein Finger.
    if (el.dataset.daArt === "punkte" && L.gezeigt) {
      var gut = daEintraege(def, daStand(name)).filter(daGueltig), weit = 22 * m;
      daListe("punkte", def, geo, daStand(name), false).forEach(function (z) {
        if (z[0] !== "p" && z[0] !== "a") return;
        var d = Math.hypot(z[1] - px, z[2] - py);
        n++;
        if (d <= weit) { weit = d; nah = gut[n].id; }
      });
    }
    return saUm(true, name, { marke: nah });
  }

  // Nach jedem Schritt: Das Blatt bleibt, wenn die neue Folie dieselbe Sammlung
  // zeigt. Ein gueltiges Feld geht vorher noch hinaus.
  function saNachSchritt(neueFolie) {
    if (!SA_AUF || !neueFolie) return;
    var l = saHier();
    if (l.indexOf(SA.name) < 0 && (l.length || !slDa(SA.name) && !csvDa(SA.name))) blattZu(); else { saFertig(); saMalen(); }
  }
  KLASSE.horch(function () {
    if (ROLLE !== "speaker" || !gebaut || !DA.length) return;
    if (SA_KL !== KL.nr) {
      DA_WARTET = [];
      // Aus der Frage im Blatt heraus gewaehlt: dann geht es dort weiter. Erst kommt
      // die Klasse, die neue Nummer kurz danach.
      var bleibt = Date.now() < SA_FRAGTE;
      if (KL.z !== "laedt" && KL.z !== "fragt") SA_FRAGTE = 0;
      SA_KL = KL.nr;
      if (SA_AUF) { SA.t = null; SA.fehler = ""; if (!bleibt) saUm(false); }
    }
    if (KL.z === "fragt") SA_FRAGTE = Infinity; else if (SA_FRAGTE === Infinity) SA_FRAGTE = Date.now() + 5000;
    leisteMalen();
  });

  // ── Von aussen ──
  var SAMMLUNG = {
    liste: function () {
      return Object.keys(DA_DEF).map(function (n) {
        var d = DA_DEF[n];
        return { id: n, felder: d.f.map(function (f) { return f.n; }), gruppen: d.g, mehrere: d.m, summe: d.s,
                 folien: SLIDES.map(function (f, i) { return DA.some(function (el) { return el.dataset.daName === n && f.contains(el); }) ? i : -1; }).filter(function (i) { return i >= 0; }) };
      });
    },
    stand: function (id) {
      if (!DA_DEF[id]) return null;
      var L = saLage(id), s = kopie(L.s);
      return { gezeigt: L.gezeigt, phase: s.phase || "zu", heute: L.heute, fertig: L.fertig, auffaellig: L.auffall, ansicht: s.ansicht || {},
               eintraege: L.l.map(function (x) { return { id: x.id, g: x.name, roh: x.roh, voll: x.voll, aus: x.aus, notiz: x.notiz }; }) };
    },
    pruefe: saPruefe,
    // Ohne Kennung: die Gruppe, der eine Eintrag oder, bei `multiple`, ein neuer.
    setze: function (id, w) {
      var d = DA_DEF[id], e = w && w.id;
      if (!d || !w) return false;
      if (e == null) { if (d.m) { do SA_NR++; while (((ST.dok.sammlungen[id] || {}).eintraege || {})[FENSTER + "-" + SA_NR]); } e = d.m ? FENSTER + "-" + SA_NR : d.g ? "g:" + w.g : "e"; }
      var b = { roh: w.roh };
      if (d.m && "g" in w) b.g = w.g;
      return saPruefe(id, w.roh).ok && saBitte(id, b, e);
    },
    plus: function (id, e, feld, n) { var p = {}; p[feld] = n; return saBitte(id, { plus: p }, e == null ? "e" : e); },
    ausblenden: function (id, e, ja) { return saBitte(id, { st: ja === false ? "ok" : "aus" }, e); },
    zeige: function (id, ja) { return saBitte(id, { gezeigt: ja !== false }); },
    ansicht: function (id, w) { return saBitte(id, { ansicht: w }); },
    heute: function (id, n) { return saBitte(id, { heute: n }); },
    leeren: function (id) { return saBitte(id, { leeren: true }); },
    zurueck: function (id) { return saBitte(id, { zurueck: true }); },
    csv: function (id) { return DA_DEF[id] ? saCsv(id) : null; },
    // Von Schuelergeraeten, nur mit der Mac-App. `neu` leert vorher.
    oeffne: function (id, neu) { return slGeht(DA_DEF[id]) && slWunsch("oeffne", { id: id, neu: neu ? 1 : 0 }) !== false && (slSenden(), true); },
    schliesse: function (id) { return slWunsch("beende", { id: id }) !== false && (slSenden(), true); },
    karte: function (ja) { if (!slDa()) return false; slKarte(ja !== false); return true; },
    loese: function (id, g) {
      var d = DA_DEF[id], i = d && d.g ? d.g.indexOf(String(g)) + 1 : 0;
      return !!i && slWunsch("loese", { id: id, g: i }) !== false && (slSenden(), true);
    },
    lage: function () { return kopie(SL_LAGE); },
    horch: function (id, fn) { EINTRAG_HOERER.push({ b: "sammlungen", fn: function (n) { if (n === id) fn(SAMMLUNG.stand(id)); } }); }
  };

  // ── Werte von Schuelergeraeten ─────────────────────────────────────────────
  //
  // Nur mit der Mac-App: Sie oeffnet im WLAN eine kleine Seite, die iPads geben
  // dort ab, und jede Abgabe kommt ueber `typstage.app.nimm` auf die Buehne. Ob
  // etwas gilt, entscheidet allein sie (`slNimm`), und jede Abgabe bekommt eine
  // Quittung. Verdeckt bleibt alles, bis die Lehrkraft es zeigt; damit endet
  // auch das Sammeln.
  //
  //   SL        was hier gerade sammelt, nur auf der Buehne, sonst null
  //   SL_LAGE   dasselbe, wie es an die Pulte geht (`sammellage`)
  //
  // Solange gesammelt wird, traegt ein Eintrag `ger` (von welchem Geraet) und
  // `ab` ([Kennung der Abgabe, Fassung]). `ab` heisst: kam in dieser Sammlung vom
  // iPad und darf vom iPad ersetzt werden, solange `q` nicht "hand" ist. Beides
  // verschwindet am Ende.
  var SL = null, SL_LAGE = { id: null }, SL_FEHLT = null, SL_GESENDET = "", SL_NR = 0;
  var SL_WILL = null;          // am Pult: {n, an}, die Karte gedrueckt, noch ohne Antwort
  var SL_WARTET = 0;           // am Pult: ein Wunsch ist unterwegs
  var SL_FRIST = 12000, SL_SEIT = Date.now();

  function slRuf(was, o) {
    try {
      return Promise.resolve(APP.postMessage(Object.assign({ tu: "sammeln", was: was }, o)))
        .then(function (a) { return a || {}; }, function () { return { fehler: "alt" }; });
    } catch (x) { return Promise.resolve({ fehler: "alt" }); }
  }
  function slSammlung() { return SL && SL.st.dok.sammlungen[SL.id]; }
  function slKurz(t) { t = Array.from(String(t == null ? "" : t).trim()); return t.length > 60 ? t.slice(0, 59).join("").trim() + "\u2026" : t.join(""); }
  // Handzeichen gibt niemand am iPad ab.
  function slGeht(def) { return !!def && !!(def.g || def.m) && def.f.length <= 12; }
  function slHeute(name) { var def = DA_DEF[name]; return def.g ? def.g.slice(0, saLage(name).heute) : null; }
  // Der Titel der Folie, auf der die Werte stehen, zuerst der gerade gezeigten.
  function slTitel(name) {
    var st = STEPS[current], alle = SLIDES.filter(function (f) {
      return DA.some(function (el) { return el.dataset.daName === name && f.contains(el); }); });
    var f = st && alle.indexOf(SLIDES[st.slide]) >= 0 ? SLIDES[st.slide] : alle[0];
    return slKurz(f && f.dataset.titel || DA_DEF[name].n);
  }
  // Was die Schuelergeraete erfahren, Feld fuer Feld aufgezaehlt: Loesung, Notiz und
  // Klasse stehen nicht dabei, und was `da-def` einmal dazubekommt, auch nicht.
  function slPlan(name) {
    var def = DA_DEF[name], lang = document.documentElement.lang.slice(0, 2);
    return {
      titel: slTitel(name), sprache: lang === "de" || lang === "fr" ? lang : "en", komma: def.k,
      felder: def.f.map(function (x) {
        return { n: x.n, l: slKurz(x.l), e: slKurz(x.e), min: x.min == null ? null : x.min, max: x.max == null ? null : x.max,
                 ganz: !!x.ganz, achse: x.achse || null };
      }),
      gruppen: def.g && slHeute(name).map(slKurz), mehrfach: !!def.m, gesamt: def.s == null ? null : def.s
    };
  }
  function slNummer(e) { var def = DA_DEF[SL.id], i = def.g && e.g != null ? def.g.indexOf(e.g) : -1; return i < 0 ? null : i + 1; }
  // Alles, was von Geraeten hier liegt; `leer`: was davon geleert wurde. Was in
  // beidem fehlt, ging hier verloren, und das iPad sendet es noch einmal.
  function slBekannt(leer) {
    var l = (slSammlung() || {}).eintraege || {}, aus = [];
    if (leer) {
      for (var m in l) if (l[m].weg && l[m].ab) aus.push({ id: l[m].ab[0], n: l[m].ab[1] });
      return aus;
    }
    for (var n in l) if (!l[n].weg && l[n].ger && Array.isArray(l[n].ab)) {
      var o = { id: l[n].ab[0], n: l[n].ab[1], ger: l[n].ger }, g = slNummer(l[n]);
      if (g) o.g = g;
      aus.push(o);
    }
    return aus;
  }
  // Gruppen mit Werten von frueher. Was waehrend des Sammelns von Hand kommt,
  // gehoert nicht dazu: Dort sagt erst die Abgabe, dass die Lehrkraft sie hat.
  function slVoll(erst) {
    var def = DA_DEF[SL.id], l = (slSammlung() || {}).eintraege || {}, aus = [];
    if (!def.g || def.m) return aus;
    def.g.forEach(function (g, i) {
      var e = l["g:" + g];
      if (daHatRoh(e) && !e.ab && (erst || SL.voll.indexOf(i + 1) >= 0)) aus.push(i + 1);
    });
    return aus;
  }

  // ── Auf und zu, auf der Buehne ──
  //
  // `seit` nur beim Wiederoeffnen nach dem Neuladen oder einem Absturz: Mit
  // derselben Zeit gibt die App denselben Code zurueck, und die iPads merken nichts.
  function slOeffnen(name, neu, seit) {
    var def = DA_DEF[name];
    if (ROLLE === "speaker" || !APP || !slGeht(def) || KL.z !== "fest" && KL.z !== "ohne") return false;
    if (SL && SL.id === name && SL.st === ST && !neu) { slKarte(true); return true; }
    slBeenden();
    if (CSV && CSV.id === name) csvBeenden();
    csvStill(name);
    var S = SL = { id: name, k: ST.k, st: ST, lauf: "", seit: seit || zeitStempel(), nein: {}, neu: {},
      da: 0, belegt: [], adressen: [], i: 0, qr: null, code: "", warnung: "", weitergeben: 0, karte: 0, stufe: 0, voll: [], gemeldet: {} };
    SL_FEHLT = null;
    if (!neu) S.voll = slVoll(true);
    slSenden();
    var fertig = false, bekannt = neu ? [] : slBekannt(), ruf = { id: name, k: String(ST.k == null ? "" : ST.k), seit: S.seit, plan: slPlan(name), bekannt: bekannt, geleert: neu ? [] : slBekannt(1), voll: S.voll };
    // Wieder geoeffnet: Was die App inzwischen beendet hat, bleibt zu.
    if (seit) ruf.wieder = true;
    function kam(a) {
      if (fertig) { if (a.lauf) slRuf("beende", { lauf: a.lauf }); return; }
      fertig = true;
      if (SL !== S) { if (a.lauf) slRuf("beende", { lauf: a.lauf }); return; }
      if (!a.ok || !a.lauf) {
        SL = null;
        // Zu alt oder schon beendet ist beim Wiederoeffnen kein Fehler, nur das Ende.
        if (!seit || a.fehler !== "zeit" && a.fehler !== "zu") SL_FEHLT = { id: name, was: a.fehler === "alt" || a.fehler === "zu" ? a.fehler : "netz" };
        slAufraeumen(S.st, name);
        slSenden();
        return;
      }
      S.heute = JSON.stringify(slHeute(name));
      slAntwort(S, a);
      if (neu && daVoll(S.st.dok.sammlungen[name])) slSchreib({ leeren: true });
      if (!seit) slSchreib({ gezeigt: false }, null, { phase: "offen", seit: S.seit });
      bekannt.forEach(function (x) { S.gemeldet[x.id] = x.n; });
      slFristen(S);
      if (seit) slPlanSenden(); else slKarte(true);
      slSenden();
    }
    slRuf("oeffne", ruf).then(kam);
    setTimeout(function () { if (!fertig) kam({ fehler: "port" }); fertig = true; }, SL_FRIST);
    return true;
  }
  function slAntwort(S, a) {
    if (typeof a.lauf === "string" && a.lauf) S.lauf = a.lauf;
    if (typeof a.code === "string") S.code = a.code;
    if (Array.isArray(a.adressen)) S.adressen = a.adressen.map(String);
    if ("qr" in a) S.qr = a.qr && a.qr.n > 0 && typeof a.qr.bits === "string" ? { n: a.qr.n, bits: a.qr.bits } : null;
    if (a.i >= 0) S.i = +a.i;
    if (typeof a.warnung === "string") S.warnung = a.warnung;
  }
  // Eine Minute ohne iPad: Das Pult schlaegt vor, die Werte zuzurufen.
  function slFristen(S) {
    clearTimeout(S.uhr); S.stufe = 0;
    S.uhr = setTimeout(function () { S.stufe = 1; if (SL === S) slSenden(); }, 60000);
  }
  function slSchreib(w, e, m) {
    var art = saMischen(SL.st, SL.id, w, e, m);
    if (art && SL.st === ST) { saEcho(SL.id, e, art, {}); eintragDa("sammlungen", SL.id); }
    return art;
  }
  function slBeenden(zu) {
    var S = SL;
    if (!S) return false;
    SL = null; SL_SEIT = 0;
    clearTimeout(S.uhr);
    if (S.lauf && !zu) slRuf("beende", { lauf: S.lauf });
    SL_FEHLT = zu ? { id: S.id, was: "zu" } : null;
    slAufraeumen(S.st, S.id);
    slSenden();
    return true;
  }
  function slOhne(e) { delete e.ger; delete e.ab; return e; }
  // Geleert: Solange gesammelt wird, bleibt stehen, welche Abgabe es war.
  function slLeer(e, s) { if (s.phase === "offen") delete e.ger; else slOhne(e); }
  // Dieselbe Sammlung beendet, ohne Geraetekennung; null, wenn keine lief.
  function slFertig(s) {
    if (!s || s.phase !== "offen") return null;
    var neu = Object.assign({}, s, { phase: "fertig", eintraege: Object.assign(Object.create(null), s.eintraege), r: (+s.r || 0) + 1, von: FENSTER });
    for (var e in neu.eintraege) {
      var x = neu.eintraege[e];
      if ("ger" in x || "ab" in x) neu.eintraege[e] = slOhne(Object.assign({}, x, { r: (+x.r || 0) + 1, von: FENSTER }));
    }
    return neu;
  }
  // Im Dokument ist die Sammlung beendet, und keine Geraetekennung bleibt stehen.
  function slAufraeumen(st, name) {
    var neu = slFertig(st.dok.sammlungen[name]), sack = (st.sack || {})[name];
    for (var n in sack) slOhne(sack[n]);
    if (!neu) return false;
    st.dok.sammlungen[name] = neu;
    dokAnders(st);
    if (st === ST) { saEcho(name, null, "ganz", {}); eintragDa("sammlungen", name); }
    return true;
  }
  // Nach dem Neuladen: Was noch offen dasteht, geht mit demselben Code weiter.
  // Ohne die App gilt es als beendet, und geschrieben wird nichts.
  function slWieder() {
    if (!APP || SL || KL.z !== "fest" && KL.z !== "ohne") return;
    var alle = ST.dok.sammlungen, l = Object.keys(alle).filter(function (n) { return alle[n].phase === "offen"; })
      .sort(function (a, b) { return (Date.parse(alle[a].seit) || 0) - (Date.parse(alle[b].seit) || 0); }), letzte = l[l.length - 1];
    l.forEach(function (n) {
      if (n !== letzte || !alle[n].seit || alle[n].gezeigt || !slOeffnen(n, false, alle[n].seit)) slAufraeumen(ST, n);
    });
  }

  // ── Eine Abgabe ──
  var SL_GRUND = { notNumber: "zahl", whole: "ganz", atLeast: "klein", atMost: "gross", unbekannt: "form" };
  function slNimm(a) {
    // Die Klasse wird noch geladen, oder die App antwortet noch: ohne Quittung
    // fragt das iPad in einer Sekunde wieder. Kurz nach dem Neuladen bringt
    // vielleicht erst das Pult den Stand zurueck; „zu“ waere dann endgueltig.
    if (KL.z === "laedt" || SL && !SL.lauf || !SL && Date.now() - SL_SEIT < 6000) return "warte";
    a = a || {};
    // Ein nachgereichtes Dokument hat die Sammlung inzwischen beendet.
    if (SL && (slSammlung() || {}).phase !== "offen") slBeenden();
    var grund = slGilt(a), s = slSammlung();
    slRuf("quittung", Object.assign({ lauf: a.lauf, id: a.id, n: a.n }, grund ? { grund: grund } : {}));
    if (!SL) slRuf("beende", { lauf: a.lauf });
    if (!grund && s) dokSchreibenBald(0, 1000);
    slSenden();
    return grund;
  }
  // Der Grund der Ablehnung, oder "" und der Wert steht da.
  function slGilt(a) {
    var s = slSammlung(), def = SL && DA_DEF[SL.id], n = +a.n, roh = {};
    if (!SL || a.lauf !== SL.lauf || SL.st !== ST || !s || s.phase !== "offen" || s.gezeigt) return "zu";
    var g = def.g && a.g != null ? def.g[a.g - 1] : null, e = def.m ? String(a.id) : "g:" + g;
    if (!(n > 0) || !/^[a-z0-9]{8}-[0-9]{1,3}$/.test(a.id) || typeof a.ger !== "string" || !a.roh || typeof a.roh !== "object"
        || def.g && g == null || def.g && slHeute(SL.id).indexOf(g) < 0) return "form";
    var war = s.eintraege[e], da = war && !war.weg ? war : null;
    // Was schon da ist oder neuer: noch einmal quittieren, nie schreiben.
    if (da && da.ab && da.ab[0] === a.id && da.ab[1] >= n) return "";
    if (def.f.some(function (f) { return typeof a.roh[f.n] !== "string"; })) return "form";
    def.f.forEach(function (f) { roh[f.n] = a.roh[f.n]; });
    if (daHatRoh(da) && (da.q === "hand" || !da.ab)) {
      if (da.q !== "hand" && !def.m) return "belegt";
      if (saPruefe(SL.id, roh).ok) SL.nein[e] = def.f.map(function (f) { return roh[f.n]; });
      return "gesperrt";
    }
    var p = saPruefe(SL.id, roh);
    if (!p.ok) return SL_GRUND[p.grund] || "form";
    var w = { roh: roh };
    if (def.m && g != null) w.g = g;
    // Vorher: Sonst meldete `slAbgleich` der App als neu, was sie gerade selbst bringt.
    var alt = SL.gemeldet[a.id];
    SL.gemeldet[a.id] = n;
    if (!slSchreib(w, e, { app: { ger: a.ger, ab: [a.id, n] } })) { SL.gemeldet[a.id] = alt; return "voll"; }
    delete SL.nein[e];
    if (s.eintraege[e].st === "aus") SL.neu[e] = 1;
    return "";
  }
  function slLage(d) {
    if (!SL || !d || !SL.lauf || d.lauf !== SL.lauf) return;
    if (d.zu) { slBeenden(d.zu); return; }
    var alt = SL.warnung;
    slAntwort(SL, d);
    SL.da = +d.da || 0;
    SL.belegt = (Array.isArray(d.belegt) ? d.belegt : []).map(Number);
    // Ein neuer Weg bekommt wieder seine Zeit.
    if (alt !== SL.warnung && SL.warnung === "umzug") slFristen(SL);
    slSenden();
  }
  // Nach jeder Aenderung am Stand: Was die App noch zu wissen glaubt, hier aber
  // nicht mehr gilt, erfaehrt sie als ganze Liste.
  function slAbgleich() {
    if (!SL || !SL.lauf || SL.st !== ST) return;
    var hat = {}, liste = slBekannt(), l = slSammlung().eintraege, voll = slVoll(), heute = JSON.stringify(slHeute(SL.id));
    liste.forEach(function (x) { hat[x.id] = x.n; });
    // Uebernommen oder von Hand gleichgezogen: Dann will niemand mehr etwas aendern.
    for (var n in SL.nein) if (!daHatRoh(l[n]) || DA_DEF[SL.id].f.every(function (f, j) { return daZahl(l[n].roh[f.n]) === daZahl(SL.nein[n][j]); })) delete SL.nein[n];
    for (var m in SL.neu) if (!daHatRoh(l[m]) || l[m].st !== "aus") delete SL.neu[m];
    slSenden();
    // Weniger als gemeldet, oder mehr: Das Pult brachte zurueck, was hier beim Absturz fehlte.
    var fort = Object.keys(Object.assign({}, SL.gemeldet, hat)).some(function (id) { return hat[id] !== SL.gemeldet[id]; });
    if (!fort && voll.length === SL.voll.length && heute === SL.heute) return;
    SL.voll = voll; SL.heute = heute; SL.gemeldet = hat;
    slPlanSenden();
  }
  function slPlanSenden() {
    var g = slHeute(SL.id);
    slRuf("plan", { lauf: SL.lauf, heute: g && g.map(slKurz), weitergeben: !!SL.weitergeben, bekannt: slBekannt(), geleert: slBekannt(1), voll: SL.voll });
  }
  // Ein geloestes Geraet: Der Wert bleibt, aber er gehoert keinem mehr.
  function slFrei(g) {
    var l = slSammlung().eintraege;
    for (var n in l) if (l[n].ger && (g == null || slNummer(l[n]) === g)) {
      delete SL.gemeldet[(l[n].ab || [])[0]];
      l[n] = Object.assign({}, l[n], { r: (+l[n].r || 0) + 1, von: FENSTER });
      delete l[n].ger;
      dokAnders(ST);
      saEcho(SL.id, n, "eintrag", {});
    }
    eintragDa("sammlungen", SL.id);
  }

  // ── Wuensche vom Pult ──
  function slWunsch(tu, d) {
    d = d || {};
    if (ROLLE === "speaker") {
      if (saOhneLeitung()) { hint(dw("lost")); return false; }
      var n = ++SL_NR;
      if (!sende("sammelwunsch", Object.assign({ tu: tu, n: n }, d))) return false;
      SL_WARTET = n;
      setTimeout(function () {
        if (SL_WARTET !== n) return;
        SL_WARTET = 0; hint(dw("lost"));
        // Ohne Antwort steht im Saal auch keine Karte.
        if (SL_WILL && SL_WILL.an) SL_LAGE.karte = 0;
        SL_WILL = null;
        slNeu();
      }, 4000);
      saMalen();
      return true;
    }
    return slTun(tu, d);
  }
  function slTun(tu, d) {
    if (/^csv:/.test(tu)) return csvTun(tu.slice(4), d);
    if (tu === "oeffne") return slOeffnen(d.id, !!d.neu);
    if (!SL || !SL.lauf || d.id != null && d.id !== SL.id) return false;
    var S = SL;
    if (tu === "beende") return slBeenden();
    if (tu === "karte") { S.karte = d.an ? 1 : 0; if (S.karte && TAFEL) tafelSagen(null); return true; }
    if (tu === "loese") {
      var g = +d.g;
      if (S.belegt.indexOf(g) < 0) return false;
      slRuf("loese", { lauf: S.lauf, g: g });
      S.belegt = S.belegt.filter(function (x) { return x !== g; });
      slFrei(g);
      return true;
    }
    if (tu === "adresse") {
      if (S.adressen.length < 2) return false;
      slRuf("adresse", { lauf: S.lauf, i: (S.i + 1) % S.adressen.length }).then(function (a) {
        if (SL === S && a.ok) { slAntwort(S, a); slFristen(S); slSenden(); }
      });
      return true;
    }
    if (tu === "neuercode") {
      slRuf("neuercode", { lauf: S.lauf }).then(function (a) {
        if (SL !== S || !a.ok) return;
        slAntwort(S, a);
        S.da = 0; S.belegt = [];
        slFrei(null);
        slFristen(S);
        slKarte(true);
      });
      return true;
    }
    if (tu === "weitergeben") { S.weitergeben = d.an ? 1 : 0; slPlanSenden(); return true; }
    return false;
  }
  if (ROLLE !== "speaker") horch("sammelwunsch", function (d) {
    slTun(d.tu, d);
    // Auch wenn nichts daraus wurde: Das Pult soll zeigen, was gilt.
    slSenden(true, d);
  });

  // ── Die Lage, an alle ──
  function slSenden(immer, d) {
    if (ROLLE === "speaker") return;
    var S = SL, o = S && S.lauf ? { id: S.id, lauf: S.lauf, karte: S.karte, adresse: S.adressen[S.i] || "", wahl: S.adressen.length, code: S.code, qr: S.qr,
      da: S.da, belegt: S.belegt, weitergeben: S.weitergeben, seit: S.seit, warnung: S.warnung, nein: S.nein, neu: S.neu, stufe: S.stufe }
      : { id: null, oeffnet: S ? S.id : null, fehlt: SL_FEHLT };
    o.k = ST.k;
    o.csv = csvDraht();
    var t = JSON.stringify(o);
    if (t === SL_GESENDET && !immer) return;
    SL_LAGE = kopie(o);
    if (d) { o.an = d.wer; o.n = d.n; }
    // Gleich nach dem Neuladen ist noch niemand da: Der naechste Schlag schickt es.
    SL_GESENDET = sende("sammellage", o) ? t : null;
    slNeu();
  }
  if (ROLLE === "speaker") horch("sammellage", function (d) {
    if (d.an === FENSTER && d.n >= SL_WARTET) SL_WARTET = 0;
    if (SL_WILL && (d.an === FENSTER && d.n >= SL_WILL.n || Date.now() > SL_WILL.bis)) SL_WILL = null;
    var war = SL_LAGE.id;
    SL_LAGE = Object.assign({}, d, { belegt: Array.isArray(d.belegt) ? d.belegt : [], nein: d.nein || {}, neu: d.neu || {} });
    if (SL_WILL) SL_LAGE.karte = SL_WILL.an;
    // Zwei Sammlungen auf einer Folie: Gemeint ist die, fuer die jetzt gesammelt wird.
    if (d.id && d.id !== war && !SA_AUF) SA_LETZT = d.id;
    slNeu();
    csvFragen();
  });
  function slNeu() {
    if (!FROST || ROLLE === "speaker") slMalen();
    if (ROLLE === "speaker") uhrZeigen();
  }
  // Was gerade gesammelt wird, fuer die Klasse, die hier gilt; mit `name` nur diese.
  function slDa(name) {
    return SL_LAGE.id && SL_LAGE.k === ST.k && DA_DEF[SL_LAGE.id] && (name == null || SL_LAGE.id === name) ? SL_LAGE : null;
  }

  // ── Der Code auf der Folie ──
  //
  // Ein Kind der Buehne, gleich vor der Uhr: ueber Folie, Flug und Tinte, unter der
  // Klassenuhr, und die Regel fuer den schwarzen Saal deckt sie mit zu. Schwarz auf
  // Weiss in jedem Theme, sonst liest es die Kamera nicht.
  var SL_KARTE = null, SL_KBILD = "";
  function slKarte(an) {
    if (ROLLE !== "speaker") { if (!SL) return; slTun("karte", { an: an }); slSenden(); return; }
    var L = slDa();
    if (!L) return;
    // Ohne Leitung geht sie nur hier weg, damit das Blaettern nicht haengt.
    if (slWunsch("karte", { id: L.id, an: an ? 1 : 0 })) SL_WILL = { n: SL_NR, an: an ? 1 : 0, bis: Date.now() + 3000 };
    else if (an) return;
    L.karte = an ? 1 : 0;
    slNeu();
  }
  // Weiter, Zurueck und Escape nehmen erst die Karte weg; gesammelt wird weiter.
  function slKarteZu() { var L = slDa(); if (!L || !L.karte) return false; slKarte(false); return !!L.qr; }
  function slCode(L) { return L.code.replace(/^(.{3})(.+)$/, "$1 $2"); }
  function slMalen() {
    var L = slDa(), an = !!L && !!L.karte && !!L.qr, w = an && saLage(L.id);
    // Wie viele da sind, und nie, was sie abgegeben haben.
    var da = !an ? "" : w.def.m ? dw("nValues", w.fertig) : dw("groupsIn", w.fertig, w.heute);
    var bild = an ? JSON.stringify([L.id, L.qr, L.adresse, L.code, da]) : "";
    if (bild === SL_KBILD) return;
    SL_KBILD = bild;
    if (!an) { if (SL_KARTE) { SL_KARTE.remove(); SL_KARTE = null; } return; }
    if (!SL_KARTE) {
      SL_KARTE = document.createElement("div");
      SL_KARTE.id = "ts-einladung";
      SL_KARTE.setAttribute("role", "img");
      // Am Pult liegt sie auf der Zeichenflaeche: Ein Strich darauf waere unsichtbar.
      if (ROLLE === "speaker") SL_KARTE.addEventListener("pointerdown", function (e) { e.stopPropagation(); });
      B.insertBefore(SL_KARTE, UHR_KNOTEN && UHR_KNOTEN.parentNode === B ? UHR_KNOTEN : null);
    }
    var k = SL_KARTE, code = slCode(L), t;
    k.textContent = "";
    k.setAttribute("aria-label", dw("scan") + ". " + dw("browser") + " " + L.adresse + ", " + dw("code") + " " + code);
    k.appendChild(slQr(L.qr));
    t = bau("div", "ts-sl-text", k);
    [["b", slTitel(L.id)], ["span", dw("scan")], ["small", dw("browser")], ["span", L.adresse, "ts-sl-adresse"],
     ["small", dw("code")], ["span", code, "ts-sl-code"], ["span", da, "ts-sl-da"]].forEach(function (x) { bau(x[0], x[2] || "", t).textContent = x[1]; });
  }
  // Ein Pfad mit einem Quadrat je dunklem Modul. Vier Module Rand braucht der Code,
  // eines bringt er mit.
  function slQr(q) {
    var s = document.createElementNS(NS, "svg"), p = document.createElementNS(NS, "path"), d = "";
    for (var i = 0; i < q.bits.length; i++) if (q.bits[i] === "1") d += "M" + i % q.n + " " + Math.floor(i / q.n) + "h1v1h-1z";
    s.setAttribute("viewBox", "-3 -3 " + (q.n + 6) + " " + (q.n + 6));
    s.setAttribute("shape-rendering", "crispEdges");
    s.setAttribute("aria-hidden", "true");
    p.setAttribute("d", d);
    s.appendChild(p);
    return s;
  }

  // An welche Gruppe ein iPad gebunden ist: ihre Nummer, sonst 0.
  function slGebunden(def, x) {
    var S = slDa(SA.name), i = S && def.g && x.name != null ? def.g.indexOf(x.name) + 1 : 0;
    return i && S.belegt.indexOf(i) >= 0 ? i : 0;
  }
  function slNein(def, id) {
    var S = slDa(SA.name), l = S && S.nein[id];
    return l ? dw("wanted") + " " + l.map(function (r) { return String(r).replace(/[.,]/, def.k); }).join(" \u00b7 ") : "";
  }

  // ── Werte aus einer CSV-Datei ──────────────────────────────────────────────
  //
  // Nur mit der Mac-App: Dort waehlt man die Datei, die App sieht im Takt nach und
  // reicht ihren Text ueber `typstage.app.nimm`. Was darin zu welchem Feld gehoert
  // und was eine Zahl ist, entscheidet die Buehne; geraten wird nie still. Fuer die
  // Eintraege, die aus ihr kamen, ist die Datei die Wahrheit. Was von Hand oder vom
  // iPad kam, bleibt.
  //
  //   CSV        was hier gerade gelesen wird, nur auf der Buehne, sonst null
  //   CSV_ENDE   was danach noch zu sagen ist: {id, k, satz, stoer}
  //
  // An die Pulte geht beides mit der `sammellage` (`csvDraht`). Ein Eintrag aus einer
  // Datei traegt `q: "csv"` und `zn`: aus welcher Datei und Zeile.
  var CSV = null, CSV_ENDE = null, CSV_TAKT = 5;
  var CSV_FRUEH = null;        // eine Antwort steht aus: Text, der schon vor ihr kam

  function csvRuf(was, o) {
    try {
      return Promise.resolve(APP.postMessage(Object.assign({ tu: "datei", was: was }, o)))
        .then(function (a) { return a || {}; }, function () { return { fehler: "alt" }; });
    } catch (x) { return Promise.resolve({ fehler: "alt" }); }
  }
  // Die gemerkten Dateien je Sammlung; eine aeltere App nennt keine.
  function csvDateien() { return APP_START && APP_START.dateien; }
  // Alles Einsammeln zu Ende: Die Klasse wechselt.
  function saEnde() { var a = slBeenden(), b = csvBeenden(); return a || b; }

  // ── Lesen ──
  function csvKlar(t, genau) { t = t.trim().replace(/^'(?=[=+\-@])/, "").normalize("NFKC").replace(/\s+/g, ""); return genau ? t : t.toLowerCase(); }
  // Der Text einer Zahl, wie ihn `daZahl` nimmt, sonst null. Feiner als sechs
  // Stellen geht nicht; was dabei sichtlich anders wuerde, gilt als unlesbar.
  function csvZahl(t) {
    t = t.trim();
    if (daZahl(t) !== null) return t;
    if (!/^[+\-\u2212]?(\d+([.,]\d*)?|[.,]\d+)(e[+\-\u2212]?\d+)?$/i.test(t)) return null;
    var x = Number(t.replace(",", ".").replace(/\u2212/g, "-")), y = Math.abs(x) < 1e9 ? x.toFixed(6).replace(/\.?0+$/, "") : "";
    return daZahl(y) === null || Math.abs(y - x) > Math.abs(x) / 1000 ? null : y;
  }
  // Womit die Zahl ihr Dezimalzeichen verraet, sonst "". "1.234" kann beides sein.
  function csvBeleg(t) {
    var m = /^[+\-\u2212]?(\d*)([.,])(\d*)(e.*)?$/i.exec(t = t.trim());
    if (m) return !m[4] && /^[1-9]\d{0,2}$/.test(m[1]) && m[3].length === 3 ? "" : m[2];
    m = /^[+\-\u2212]?\d{1,3}(?:([.,])\d{3})+([.,])\d+$/.exec(t);
    return !m ? "" : m[1] !== m[2] ? m[2] : m[2] === "." ? "," : ".";
  }
  function csvTrenner(zeile) {
    zeile = zeile.replace(/"[^"]*"/g, "");
    return ["\t", ";", ","].filter(function (t) { return zeile.indexOf(t) >= 0; })[0] || null;
  }
  // Zeilen aus Zellen, mit der Zeilennummer der Datei. Ein Anfuehrungszeichen zaehlt nur
  // am Anfang einer Zelle; geht eines nie zu, war es keines.
  function csvTeilen(text, t, von, ohne) {
    var aus = [], zeile = [], zelle = "", nr = von, ab = von, in_ = false;
    function zelleZu() { zeile.push(zelle); zelle = ""; }
    function zeileZu() { zelleZu(); aus.push({ nr: ab, z: zeile, leer: zeile.length < 2 && !zeile[0].trim() }); zeile = []; }
    for (var i = 0; i < text.length; i++) {
      var c = text[i];
      if (in_) {
        if (c === '"') { if (text[i + 1] === '"') { zelle += c; i++; } else in_ = false; }
        else { zelle += c; if (c === "\n") nr++; }
      } else if (c === '"' && !ohne && !zelle.trim()) { in_ = true; zelle = ""; }
      else if (c === t) zelleZu();
      else if (c === "\n") { zeileZu(); ab = ++nr; }
      else zelle += c;
    }
    if (in_) return csvTeilen(text, t, von, true);
    zeileZu();
    return aus;
  }
  function csvEinheit(e) { return String(e || "").normalize("NFKC").replace(/\s+/g, ""); }
  // Eine Ueberschrift, zerlegt: {n: Name, e: Einheit}, ohne Einheit null.
  function csvTeil(t) {
    var m = /^(.+?)\s*(?:\((.*)\)|\[(.*)\]|\/(.+)|\sin\s+(\S+))$/i.exec(t.trim());
    return m && { n: m[1], e: csvEinheit(m[2] || m[3] || m[4] || m[5]) };
  }
  // Zu jedem Feld seine Spalte: erst genau so geschrieben (t ist nicht T), dann ohne Gross
  // und Klein, wenn es eindeutig bleibt. Jeweils erst der ganze Name, dann ohne die
  // Einheit dahinter, zuerst mit der richtigen. Zuletzt "U_A/V" fuer U: nur, wenn die Einheit
  // stimmt, keine zweite Spalte so heisst und damit jedes Feld seine hat. Auch das wird gesagt.
  function csvFelder(def, kopf, R) {
    var sp = def.f.map(function () { return -1; }), teile = kopf.map(csvTeil);
    function gleich(f, t, k) { return [f.n, f.l, daFeld(f)].some(function (x) { return csvKlar(String(x), k) === csvKlar(t, k); }); }
    function passt(f, i, k) { return gleich(f, kopf[i], k) || !!teile[i] && gleich(f, teile[i].n, k); }
    [0, 1, 2, 3, 4, 5].forEach(function (lauf) {
      var genau = lauf < 3;
      def.f.forEach(function (f, j) {
        if (sp[j] >= 0) return;
        var i = kopf.findIndex(function (t, i) {
          var u = teile[i];
          if (sp.indexOf(i) >= 0) return false;
          return lauf % 3 ? !!u && gleich(f, u.n, genau) && (lauf % 3 > 1 || !f.e || u.e === csvEinheit(f.e)) : gleich(f, t, genau);
        });
        if (i < 0) return;
        if (!genau) {
          if (kopf.filter(function (t, n) { return passt(f, n); }).length > 1 || def.f.filter(function (g) { return passt(g, i); }).length > 1) return;
          // Ein einzelner Buchstabe in falscher Groesse ist oft etwas anderes: Das wird gesagt.
          var b = csvKlar(teile[i] && lauf > 3 ? teile[i].n : kopf[i]);
          if (b.length < 2) { if (lauf > 4) return; R.klein = R.klein || [kopf[i].trim(), csvKlar(f.n) === b ? f.n : f.l]; }
        }
        sp[j] = i;
        if (lauf % 3 > 1 && !R.einheit) R.einheit = [kopf[i].trim(), f.e];
      });
    });
    var mit = sp.map(function (s, j) {
      if (s >= 0) return s;
      var f = def.f[j], l = kopf.map(function (t, i) { return i; }).filter(function (i) {
        var u = teile[i], m = u && /^(.+)_[A-Z]$/.exec(u.n);
        return !!m && gleich(f, m[1], true) && !!f.e && u.e === csvEinheit(f.e);
      });
      return l.length === 1 && sp.indexOf(l[0]) < 0 ? l[0] : -1;
    });
    if (mit.every(function (i, j) { return i >= 0 && mit.indexOf(i) === j; })) mit.forEach(function (i, j) {
      if (sp[j] < 0) R.klein = R.klein ? [R.klein[0] + ", " + kopf[i].trim(), R.klein[1] + ", " + def.f[j].l] : [kopf[i].trim(), def.f[j].l];
      sp[j] = i;
    });
    return sp;
  }
  // Wo die Ueberschriften stehen. Davor duerfen Titel und Angaben des Messprogramms stehen.
  // Gesucht wird nur bis zur ersten Zeile, die schon Messwerte sein koennen.
  function csvKopf(def, text) {
    var best = null, erste = null, breit = 0;
    for (var i = 0, ab = 0, e; i < 40 && ab < text.length; i++, ab = e + 1) {
      e = text.indexOf("\n", ab); if (e < 0) e = text.length;
      var z = text.slice(ab, e), t = csvTrenner(z), l = csvTeilen(z, t, 1)[0].z.filter(function (x) { return x.trim(); });
      if (!l.length) continue;
      var zahlen = l.filter(function (x) { return csvZahl(x) !== null; }).length, da = csvFelder(def, l, {}).filter(function (x) { return x >= 0; }).length;
      var hier = { ab: ab, nr: i + 1, t: t, da: da };
      // Heissen die Felder wie Zahlen, sieht auch eine Datenzeile wie ein Kopf aus.
      if (da && !/=$/.test(l[0].trim()) && (!erste || !zahlen || da === def.f.length && l.length > breit) && (!best || da > best.da)) best = hier;
      erste = erste || hier;
      breit = Math.max(breit, l.length);
      if (best ? best !== hier && zahlen : zahlen === l.length) break;
    }
    return best || erste;
  }
  // Passt keine Ueberschrift: nach der Einheit, wo sie eindeutig ist, der Rest der Reihe nach.
  function csvReihe(def, kopf, frei, R) {
    var u = kopf.map(function (t) { return (csvTeil(t) || {}).e || ""; }), rest = frei.slice();
    var sp = def.f.map(function (f) {
      var e = csvEinheit(f.e), l = rest.filter(function (i) { return e && u[i] === e; });
      return l.length === 1 && def.f.filter(function (g) { return csvEinheit(g.e) === e; }).length === 1 ? l[0] : -1;
    });
    rest = rest.filter(function (i) { return sp.indexOf(i) < 0; });
    sp = sp.map(function (i) { return i < 0 ? rest.shift() : i; });
    R.reihe = sp.some(function (i, j) { return i !== frei[j]; }) ? "csvByUnit" : "csvOrder";
    def.f.forEach(function (f, j) { if (!R.einheit && f.e && u[sp[j]] && u[sp[j]] !== csvEinheit(f.e)) R.einheit = [kopf[sp[j]].trim(), f.e]; });
    return sp;
  }
  // Steht in jeder Zelle nur eine Einheit?
  var CSV_EINHEIT = /^(?:(?:[pn\u03bcmcdhkMG]?(?:mol|min|bar|rad|Ohm|Pa|Hz|cd|lx|dB|Wh|VA|eV|[msgAVWJNKCFTHlLh\u03a9])|\u00b0C?|\u00b0F|%)\^?-?\d?(?:[\u00b7*\/](?=.)|$))+$/;
  function csvEinheiten(def, l) {
    l = l.map(function (x) { return x.trim(); }).filter(Boolean);
    return l.length > 0 && l.every(function (x) {
      return /^(\(.*\)|\[.*\])$/.test(x) || CSV_EINHEIT.test(csvEinheit(x)) || def.f.some(function (f) { return f.e && csvEinheit(f.e) === csvEinheit(x); });
    });
  }
  function csvGruppe(def, t) {
    var k = csvKlar(t);
    return def.g.filter(function (g) {
      var a = csvKlar(String(g));
      return a === k || csvKlar(daGruppe(def, g)) === k || a === k.replace(/^(gruppe|groupe|group)?0*(?=.)/, "");
    })[0];
  }
  // Was in der Datei steht: {e: [{i, g, roh, aus}], n: Zeilen} und, was daran auffaellt,
  // oder {fehler}. `platz` ist, wie viele Eintraege noch hineinpassen.
  function csvLies(name, text, fest, platz) {
    var def = DA_DEF[name], R = { e: [], n: 0, schlecht: 0, aussen: 0 }, felder = def.f.length, jeEine = !!def.g && !def.m;
    text = text.replace(/^\ufeff/, "").replace(/\r+\n|\r/g, "\n");
    // Vielleicht wird die letzte Zeile gerade noch geschrieben.
    if (!fest) text = text.slice(0, text.lastIndexOf("\n") + 1);
    text = text.replace(/^[^\S\n]*"?sep=.?"?[^\S\n]*(?=\n)/i, "");
    var K = csvKopf(def, text);
    if (!K) return { fehler: "csvEmpty" };
    var t = K.t, zeilen = csvTeilen(text.slice(K.ab), t, K.nr), roh = zeilen[0].z, kopf = roh.slice();
    function voll(z) { var n = z.length; while (n > 1 && !z[n - 1].trim()) n--; return n; }
    kopf.length = voll(kopf);
    var sp = csvFelder(def, kopf, R), da = sp.filter(function (i) { return i >= 0; }).length;
    var zahlen = kopf.filter(function (z) { return csvZahl(z) !== null; }).length;
    // Lauter Zahlen, und sie sind nicht die Felder: Die Ueberschrift fehlt.
    var ohne = da < felder && zahlen > 0 && kopf.every(function (z) { return !z.trim() || csvZahl(z) !== null; });
    if (ohne) {
      da = 0; sp = sp.map(function () { return -1; });
      for (var b = zeilen.reduce(function (n, z) { return Math.max(n, voll(z.z)); }, 0); kopf.length < b;) kopf.push("");
    } else {
      zeilen.shift();
      // Manche Programme schreiben die Ueberschriften bei jedem Start noch einmal.
      zeilen = zeilen.filter(function (z) { return z.leer || z.z.length !== roh.length || z.z.some(function (x, i) { return x !== roh[i]; }); });
    }
    function wo(i) { return i >= 0; }
    var breit = kopf.length, erste = zeilen.findIndex(function (z) { return !z.leer; }), eh = !ohne && erste >= 0 && zeilen[erste].z;
    if (eh && csvEinheiten(def, da ? sp.filter(wo).map(function (i) { return eh[i] || ""; }) : eh)) zeilen.splice(0, erste + 1); else eh = null;
    // Eine leere Zeile zwischen den Daten ist der Platz einer Gruppe, die nichts hat.
    erste = zeilen.findIndex(function (z) { return !z.leer; });
    zeilen = zeilen.filter(function (z, i) { return !z.leer || jeEine && (breit < 2 || i > erste); });
    var daten = zeilen.filter(function (z) { return !z.leer; });
    function finde(l) { l = l.map(function (x) { return csvKlar(x); }); return ohne ? -1 : kopf.findIndex(function (z, i) { return sp.indexOf(i) < 0 && l.indexOf(csvKlar(z)) >= 0; }); }
    var gs = def.g ? finde([dw("group"), "Gruppe", "Group", "Groupe"]) : -1, st = finde([dw("state"), "Status"]), nr = finde([dw("nr"), "Nr", "Nr."]);
    var frei = kopf.map(function (z, i) { return i; }).filter(function (i) { return i !== gs && i !== st && i !== nr; });
    // Ohne Ueberschrift dafuer: die erste freie Spalte, wenn darin lauter Gruppen stehen.
    if (def.g && gs < 0 && daten.length && !(!da && frei.length === felder)) {
      var g0 = frei.filter(function (i) { return sp.indexOf(i) < 0; })[0];
      if (g0 != null && daten.every(function (z) { return csvGruppe(def, z.z[g0] || "") != null; })) { gs = g0; R.nach = kopf[g0].trim(); frei.splice(frei.indexOf(g0), 1); }
    }
    // Sonst sagt die Nummer, welche Gruppe es ist.
    var nummer = jeEine && gs < 0 && nr >= 0;
    if (nummer) gs = nr;
    // Trennt das Komma, verraet auch eine leere Zelle zu viel ein Dezimalkomma.
    var zuBreit = daten.filter(function (z) {
      z.breit = z.z.slice(breit).some(function (x) { return x.trim(); }) || t === "," && !ohne && z.z.length > roh.length && z.z.join("").indexOf(".") < 0;
      return z.breit;
    });
    // Ebenso lauter ganze Zahlen ohne Ueberschrift. Steht eine da, passen nur die Namen nicht.
    if (t === "," && (zuBreit.length || ohne && frei.length > felder && daten.every(function (z) { return z.z.join("").indexOf(".") < 0; }))) return { fehler: "csvComma" };
    if (!da) {
      if (frei.length !== felder || zahlen && !ohne || daten.length && frei.some(function (i) { var x = (daten[0].z[i] || "").trim(); return x && csvZahl(x) === null && csvBeleg(x) === ""; }))
        return { fehler: "csvNone" };
      R.einheit = null;
      sp = csvReihe(def, kopf, frei, R);
    }
    if (eh) def.f.forEach(function (f, j) {
      var x = csvEinheit(eh[sp[j]]).replace(/^[(\[]|[)\]]$/g, "");
      if (f.e && x && x !== csvEinheit(f.e) && !R.einheit) R.einheit = [kopf[sp[j]].trim() + " (" + x + ")", f.e];
    });
    R.fehlt = def.f.filter(function (f, j) { return sp[j] < 0; }).map(daFeld);
    if (zuBreit.length) R.breit = zuBreit[0].nr;
    // Zeigt die Datei ihr Dezimalzeichen, ist "1.234" neben "0,5" keine 1,234.
    var beleg = {};
    zeilen.forEach(function (z) {
      z.da = false;
      if (!z.breit) sp.forEach(function (i) { var x = i >= 0 && z.z[i] || ""; if (x.trim()) { z.da = true; beleg[csvBeleg(x)] = 1; } });
    });
    if (!jeEine) zeilen = zeilen.filter(function (z) { return z.da; });
    R.n = zeilen.filter(function (z) { return z.da; }).length;
    if (def.m && R.n > platz) R.neueste = platz;
    var gruppen = Object.create(null);
    zeilen.forEach(function (z, i) {
      if (def.m && i < R.n - platz || !z.da) return;
      var e = { i: i + 1, roh: {}, g: null, aus: st >= 0 && csvKlar(z.z[st] || "") === csvKlar(dw("excluded")) }, gt = gs >= 0 ? (z.z[gs] || "").trim() : "";
      if (gt || gs >= 0 && !def.m) e.g = csvGruppe(def, gt);
      else if (jeEine) e.g = def.g[i];
      if (nummer && e.g === undefined && def.gz == null && /^\d+$/.test(gt)) e.g = def.g[gt - 1];
      if (e.g === undefined) { if (!R.fremd) R.fremd = gs >= 0 ? [z.nr, csvKurz(gt, 18)] : []; return; }
      sp.forEach(function (s, j) {
        var f = def.f[j], x = s < 0 ? "" : (z.z[s] || "").trim(), v = x && csvZahl(x), w = {}, m = /^\D?\d+([.,])/.exec(x), p;
        if (!x) return;
        if (m && csvBeleg(x) === "" && beleg[m[1] === "." ? "," : "."]) v = null;
        w[f.n] = v;
        p = v === null ? null : saPruefe(name, w);
        if (p && p.ok) e.roh[f.n] = v;
        else if (p) { if (!R.aussen++) R.grenze = [z.nr, f.l + " " + p.satz]; }
        else if (!R.schlecht++) R.zuerst = z.nr;
      });
      e.voll = Object.keys(e.roh).length === felder;
      if (jeEine) { if (gruppen[e.g] && !R.doppelt) R.doppelt = daGruppe(def, e.g); gruppen[e.g] = e; }
      else R.e.push(e);
    });
    if (jeEine) R.e = def.g.map(function (g) { return gruppen[g]; }).filter(Boolean);
    // Ein Handzeichen hat nur eine Zeile, die letzte vollstaendige.
    if (!def.g && !def.m) R.e = (R.e.filter(function (e) { return e.voll; }).length ? R.e.filter(function (e) { return e.voll; }) : R.e).slice(-1);
    return R;
  }

  // ── In den Stand ──
  //
  // Feste Kennungen: die Gruppe, bei `multiple` die Datei und einer von so vielen
  // Plaetzen, wie es Eintraege geben darf. Waechst die Datei darueber hinaus, uebernimmt
  // die neue Zeile den Platz der aeltesten, und Geloeschtes wird nicht mehr.
  function csvIhrer(C, e) { return e.q === "csv" && !!e.zn && e.zn.slice(0, 7) === C.vor; }
  // Was aus einer anderen Datei kam und noch dasteht.
  function csvAlte(C) {
    var l = (C.st.dok.sammlungen[C.id] || {}).eintraege || {};
    return Object.keys(l).filter(function (n) { return !l[n].weg && l[n].q === "csv" && !csvIhrer(C, l[n]); });
  }
  function csvSchreib(C, tun) {
    var name = C.id, alle = C.st.dok.sammlungen, s = alle[name] || { r: 0, von: "", gezeigt: false, eintraege: Object.create(null) }, l = s.eintraege, neu = [];
    function setze(id, e) { l[id] = daZahlen(Object.assign(e, { r: (+(l[id] || {}).r || 0) + 1, von: FENSTER })); neu.push(id); }
    tun(s, l, setze, function (id) { setze(id, Object.assign({}, l[id], { roh: {}, st: "ok", weg: true })); });
    if (!neu.length) return;
    var ganz = neu.length > 8;
    if (ganz) { s.r = (+s.r || 0) + 1; s.von = FENSTER; daStutzen(s); }
    alle[name] = s;
    dokAnders(C.st);
    if (ganz) saEcho(name, null, "ganz", {}); else neu.forEach(function (id) { saEcho(name, id, "eintrag", {}); });
    eintragDa("sammlungen", name);
  }
  // Die ganzen Zeilen eines Textes.
  function csvGanz(t) { return t.slice(0, Math.max(t.lastIndexOf("\n"), t.lastIndexOf("\r")) + 1); }
  function csvNimmText(C, d) {
    csvSchreib(C, function (s, l, setze, weg) {
      var name = C.id, def = DA_DEF[name], da = Object.create(null), naechste = daNummer(s), fehlte = C.fehlte || {};
      var platz = DA_MAX - Object.keys(l).filter(function (n) { return !l[n].weg && !csvIhrer(C, l[n]); }).length;
      var R = csvLies(name, d.text, d.fest === true, platz);
      if (R.fehler && C.r && !C.r.fehler) R.n = C.r.n;
      // Hat die Datei neu begonnen? Ist sie nur kuerzer, wird sie vielleicht gerade neu geschrieben.
      var alt = C.text === null ? "" : csvGanz(C.text), jetzt_ = csvGanz(d.text), kurz = !d.fest && alt.length > jetzt_.length && !alt.indexOf(jetzt_);
      var anders = !kurz && jetzt_.slice(0, alt.length) !== alt;
      if (!kurz) C.text = d.text;
      C.r = R; C.d = d; C.zeit = csvZeit(d.zeit);
      if (R.fehler) return;
      R.hand = 0;
      // Die Zeilen stehen wie in der Datei, auch wenn eine spaeter lesbar wird.
      var eine = Object.keys(l).filter(function (id) { return csvIhrer(C, l[id]); })[0], vor = eine ? l[eine].nr - l[eine].zn.slice(7) : naechste - 1;
      // Eine neue Messung in derselben Datei: Keine Zeile ist, wie sie war. Dann gilt auch
      // nicht mehr, welche ausgeblendet war.
      var war = Object.create(null), frisch = !!def.m && (anders || !alt);
      if (frisch) {
        Object.keys(l).forEach(function (id) { if (csvIhrer(C, l[id]) && !l[id].weg) war[l[id].zn] = JSON.stringify(l[id].roh); });
        frisch = !R.e.some(function (e) { return war[C.vor + e.i] === JSON.stringify(e.roh); });
      }
      R.e.forEach(function (e) {
        var zn = C.vor + (def.m ? e.i : 0), k = (e.i - 1) % DA_MAX + 1, id = def.m ? C.vor + k : def.g ? "g:" + e.g : "e", w = l[id];
        function fremd() { return !!w && w.q !== "csv" && (w.zn === zn || daHatRoh(w)); }
        // Den Platz haelt eine aeltere Zeile, die jemand geaendert hat.
        while (def.m && fremd() && w.zn !== zn) { k += DA_MAX; id = C.vor + k; w = l[id]; }
        if (fremd()) { if (daHatRoh(w)) R.hand++; return; }
        if (!Object.keys(e.roh).length) return;
        da[id] = 1;
        var selbe = !!w && !w.weg && w.zn === zn;
        var x = { nr: def.m ? vor + e.i : selbe ? w.nr : naechste++, roh: e.roh, st: selbe && !frisch ? w.st : e.aus ? "aus" : "ok", q: "csv", zn: zn };
        if (e.g !== null) x.g = e.g;
        if (selbe && x.g === w.g && x.st === w.st && JSON.stringify(x.roh) === JSON.stringify(w.roh)) return;
        setze(id, x);
      });
      // Was nicht mehr dasteht, geht. Fehlt es nur in einem Text, an dem gerade geschrieben
      // wird, wartet es auf den naechsten.
      C.fehlte = Object.create(null);
      Object.keys(l).forEach(function (id) {
        if (da[id] || l[id].weg || !csvIhrer(C, l[id])) return;
        if (d.fest || anders || fehlte[id]) weg(id); else C.fehlte[id] = 1;
      });
    });
  }
  // Wann die Datei zuletzt geschrieben wurde, an einem anderen Tag das Datum.
  function csvZeit(sek) {
    var d = new Date(sek > 0 ? sek * 1000 : jetzt()), t = [d.getHours(), d.getMinutes(), d.getSeconds()].map(function (x) { return ("0" + x).slice(-2); });
    return d.toDateString() === new Date(jetzt()).toDateString() ? t.join(":")
      : dw("csvDay", d.toLocaleDateString(document.documentElement.lang || "en", { day: "numeric", month: "short" }).replace(/\.$/, ""));
  }
  // Was die App bringt: Text, eine Stoerung, oder dass sie vorbei ist.
  function csvNimm(d) {
    if (!d || !CSV || d.lauf !== CSV.lauf) { if (d && CSV_FRUEH) CSV_FRUEH.push(d); return; }
    CSV.stoer = d.fehler || "";
    if (typeof d.text === "string") csvNimmText(CSV, d);
    slSenden();
  }

  // ── Auf und zu, auf der Buehne ──
  function csvTun(was, d) {
    var name = d.id;
    if (!APP || !csvDateien() || !DA_DEF[name] || CSV_FRUEH) return false;
    if (was === "waehle" || was === "weiter") {
      if (KL.z !== "fest" && KL.z !== "ohne") return false;
      var st = ST;
      CSV_FRUEH = []; CSV_ENDE = null;
      csvRuf(was, { id: name, takt: CSV_TAKT }).then(function (a) {
        var frueh = CSV_FRUEH, gut = !!a.ok && typeof a.lauf === "string" && /^[a-z0-9]{6}$/.test(a.ort);
        CSV_FRUEH = null;
        // Mit der neuen Datei endet in der App die vorige.
        if (gut) CSV = null;
        if (ST !== st || KL.z === "laedt") { if (gut) csvRuf("beende", { lauf: a.lauf }); return; }
        if (!gut) { if (!a.ab) CSV_ENDE = { id: name, k: ST.k, satz: dw("csvFail"), stoer: 1 }; slSenden(); return; }
        if (SL && SL.id === name) slBeenden();
        var n = String(a.name);
        // `wer`: Dieses Pult fragt nach den Werten der vorigen Datei.
        CSV = { id: name, st: st, lauf: a.lauf, name: n, vor: a.ort + "-", stoer: "", r: null, d: null, text: null, zeit: "", wer: was === "waehle" ? d.wer : null };
        csvDateien()[name] = n;
        frueh.forEach(csvNimm);
        slSenden();
      });
      return true;
    }
    if (!CSV || CSV.id !== name) return false;
    if (was === "beende") return csvBeenden(dw("csvDone", csvKurz(CSV.name, 22)));
    if (was === "behalte" || was === "ersetze") {
      CSV.wer = null;
      if (was === "ersetze") csvSchreib(CSV, function (s, l, setze, weg) { csvAlte(CSV).forEach(weg); });
      if (CSV.d) csvNimmText(CSV, CSV.d);
      return true;
    }
    CSV_TAKT = +d.takt === 10 ? 10 : 5;
    csvRuf("takt", { lauf: CSV.lauf, takt: CSV_TAKT });
    return true;
  }
  // Was nach dem Ende dastand, gilt bis zum naechsten Griff.
  function csvStill(name) { if (!CSV && CSV_ENDE && CSV_ENDE.id === name) { CSV_ENDE = null; slSenden(); } }
  function csvBeenden(satz) {
    if (!CSV) return false;
    csvRuf("beende", { lauf: CSV.lauf });
    CSV_ENDE = satz ? { id: CSV.id, k: CSV.st.k, satz: satz } : null;
    CSV = null;
    slSenden();
    return true;
  }

  // ── Was die Pulte davon wissen ──
  function csvKurz(n, max) { n = Array.from(n); return n.length > max ? n.slice(0, max - 9).join("") + "\u2026" + n.slice(-8).join("") : n.join(""); }
  // Hinter dem Stand hat eine Bemerkung Platz: die wichtigste.
  function csvNotiz(R, def) {
    var weg = R.schlecht + R.aussen;
    return R.einheit ? dw(weg ? "csvUnitLost" : "csvUnit", R.einheit[0], R.einheit[1], weg) : R.fehlt.length ? dw("csvLack", R.fehlt.join(", "))
      : R.schlecht ? dw("csvBad", R.schlecht, R.zuerst) : R.aussen ? dw("csvOut", R.aussen, R.grenze[0], R.grenze[1])
      : R.fremd ? R.fremd.length ? dw("csvGroup", R.fremd[0], R.fremd[1]) : dw("csvRest", def.g.length)
      : R.breit ? dw("csvWide", R.breit) : R.doppelt ? dw("csvTwice", R.doppelt) : R.neueste === 0 ? dw("csvFull", DA_MAX)
      : R.reihe ? dw(R.reihe) : R.klein ? dw("csvCase", R.klein[0], R.klein[1]) : R.nach ? dw("csvBy", R.nach)
      : R.hand ? dw("csvHand", R.hand) : R.neueste != null ? dw("csvLast", R.neueste, R.n) : "";
  }
  function csvDraht() {
    var C = CSV, R = C && C.r, o = { geht: csvDateien() ? 1 : 0, dateien: csvDateien() || {}, takt: CSV_TAKT };
    if (!C) return Object.assign(o, CSV_ENDE && CSV_ENDE.k === ST.k ? { id: CSV_ENDE.id, satz: CSV_ENDE.satz, stoer: CSV_ENDE.stoer || 0, voll: 1 } : {});
    var n = csvKurz(C.name, 22), f = { weg: "csvGone", leer: "csvEmpty", gross: "csvBig" }[C.stoer] || C.stoer && "csvLocked" || R && R.fehler, b = !f && R && csvNotiz(R, DA_DEF[C.id]);
    return Object.assign(o, { id: C.id, lauf: C.lauf, wer: C.wer, name: n, alte: C.wer && R ? csvAlte(C).length : 0, stoer: f ? 1 : 0, voll: b ? 1 : 0,
      satz: f ? dw(f, n, csvKurz(DA_DEF[C.id].f.map(daFeld).join(", "), 40)) : !R ? dw("csvWait", n) : (R.n === 1 ? dw("csvRow", n, C.zeit) : dw("csvRows", n, R.n, C.zeit)) + (b ? " " + b : "") });
  }
  function csvLage() { return SL_LAGE.k === ST.k && SL_LAGE.csv || {}; }
  // Fuer den Satz im Blatt: was zu dieser Sammlung zu sagen ist.
  function csvSagt(name) { var c = csvLage(); return c.id === name && DA_DEF[name] ? c : null; }
  function csvDa(name) { var c = csvSagt(name); return c && c.lauf ? c : null; }
  // Liegen noch Werte einer anderen Datei da, fragt das Pult, an dem gewaehlt wurde, einmal.
  var CSV_GEFRAGT = "";
  function csvFragen() {
    var c = csvLage();
    if (!c.alte || c.wer !== FENSTER || c.lauf === CSV_GEFRAGT || FRAGE) return;
    CSV_GEFRAGT = c.lauf;
    frage(dw(c.alte === 1 ? "csvKeepOne" : "csvKeep", c.alte), dw("csvReplace"), function () { slWunsch("csv:ersetze", { id: c.id }); },
      dw("csvStay"), function () { slWunsch("csv:behalte", { id: c.id }); });
  }
  function csvBauen(wohin, name, zeile) {
    function frei() { return !!csvLage().geht && !SL_WARTET && !saGesperrt(); }
    function datei() { var d = csvLage().dateien || {}; return Object.prototype.hasOwnProperty.call(d, name) ? String(d[name]) : ""; }
    function los(was) {
      return function () {
        function tun() { slWunsch("csv:" + was, { id: name }); }
        var c = csvLage();
        if (slDa(name)) frage(dw("askEnd"), dw("end"), tun);
        else if (c.lauf && c.id !== name) frage(dw("csvOther", c.id), dw("end"), tun); else tun();
      };
    }
    var mac = !navigator.maxTouchPoints, k = zeile("csv:waehle", "tab", dw("csvRead") + " \u2026", los("waehle"), { da: function () { return mac && frei(); } });
    var hin = bau("small", "", k), w = zeile("csv:weiter", "spiel", dw("csvMore"), los("weiter"), { da: function () { return frei() && !!datei() && !csvDa(name); } });
    var stand = k.tsStand, stand2 = w.tsStand, r = bau("div", "ts-sp-wdatei", wohin), seg;
    k.tsStand = function () { stand(); saText(hin, !csvLage().geht ? dw("csvApp") : mac ? "" : dw("csvMac")); };
    w.tsStand = function () { stand2(); saText(w.children[1], !datei() ? dw("csvMore") : dw(csvDa(name) ? "csvNow" : "csvMoreOf", csvKurz(datei(), 22))); w.toggleAttribute("data-liest", !!csvDa(name)); };
    k.tsStand(); w.tsStand();
    seg = blattSeg(r, dw("csvRead"), [5, 10].map(function (n) {
      return [dw("csvEvery", n), function () { slWunsch("csv:takt", { id: name, takt: n }); }, function () { return (csvLage().takt || 5) === n; }];
    }));
    [seg.children[0], seg.children[1], blattTaste(r, dw("end"), function () { slWunsch("csv:beende", { id: name }); })].forEach(function (b, i) {
      b.dataset.t = "csv:" + ["5", "10", "beende"][i];
      blattStand(b, i < 2 ? function () { return (csvLage().takt || 5) === [5, 10][i]; } : null, function () { return !!csvDa(name) && frei(); });
    });
  }

  // ── Adaptive groups ────────────────────────────────────────────────────────
  //
  // Points a class calls out in whatever order they come. Every member of a
  // group carries `data-ad` (its name) and `data-ad-nr` (which point it
  // belongs to); a point and everything tied to it -- a drawing layer, a
  // sentence beside it -- share one number and therefore one step. Swapping
  // the step moves them together, so no separate link is needed.
  //
  // The group owns as many steps as it has points. Which point gets which of
  // them is decided here, at the keyboard; the count never changes, and with
  // it neither the progress bar, nor `info().step.total`, nor the overflow
  // check, nor the handout.
  var AD = {};

  function adSammeln() {
    AD = {};
    // Geschluesselt nach Folie *und* Name, nicht nach Name allein. Eine Gruppe
    // gehoert zu einer Folie, und die Ziffern beginnen auf jeder Folie wieder
    // bei 1 -- zwei gleichnamige Gruppen auf zwei Folien sind zwei Gruppen mit
    // je einer 1. Unter dem blossen Namen verschmolzen sie zu einer, die dann
    // auf der falschen Folie sass und deren zweite Haelfte auf keine Taste
    // mehr hoerte.
    //
    // Die Folie kommt aus dem DOM und nicht aus der Auszeichnung: Typst darf
    // sie nicht mitliefern, weil ein gelesener Folienzaehler in einem
    // gemessenen Element das Dokument um seine Konvergenz braechte. Hier steht
    // sie ohnehin, in `SLIDES`.
    [].forEach.call(document.querySelectorAll(".ts-el[data-ad]"), function (el) {
      var si = SLIDES.findIndex(function (sec) { return sec.contains(el); });
      var name = el.dataset.ad;
      var key = si + "|" + name;
      var g = AD[key]
        || (AD[key] = { name: name, folie: si, reihen: {}, plaetze: [], folge: [] });
      var nr = +el.dataset.adNr;
      (g.reihen[nr] || (g.reihen[nr] = [])).push(el);
      // The step the point was written for. Remembered once, because
      // `data-at` is what gets rewritten below.
      if (!el.dataset.adPlatz) el.dataset.adPlatz = el.dataset.at;
    });
    Object.keys(AD).forEach(function (key) {
      var g = AD[key];
      g.plaetze = Object.keys(g.reihen)
        .map(function (nr) { return g.reihen[nr][0].dataset.adPlatz; })
        .sort(function (a, b) { return parseInt(a, 10) - parseInt(b, 10); });
      g.aus = (STEPS.length + 2) + "-";
    });
    // Nothing has been called out yet, so every point stands aside. Without
    // this the first point would simply appear on its own step, which is the
    // behaviour an adaptive group exists to replace.
    Object.keys(AD).forEach(function (key) { adStellen(key, false); });
    adSprecher();
  }

  // `malen` is false while the deck is being set up: there is no current step
  // yet, and `goto` would have nothing to go to.
  // `schluessel` ist "Folie|Name", nicht der Name: siehe `adSammeln`.
  function adStellen(schluessel, malen) {
    var g = AD[schluessel];
    if (!g) return;
    Object.keys(g.reihen).forEach(function (nr) {
      var p = g.folge.indexOf(+nr);
      var at = p >= 0 ? g.plaetze[p] : g.aus;
      g.reihen[nr].forEach(function (el) { el.dataset.at = at; });
    });
    adSprecher();
    if (malen !== false) goto(current, true);
  }

  // The digits, and only in the speaker view. A point that has not been called
  // out yet is invisible in the hall -- that is the whole idea -- but the
  // speaker has to see what there is to choose from, and which digit picks
  // it. So it stands there pale, with its number in front of it.
  //
  // Written as inline style rather than as a CSS rule, and not out of taste:
  // the stylesheet is embedded in every deck, so a rule would move the
  // typeset fingerprint the deck check keeps per platform -- and the Linux
  // value cannot be re-recorded from here.
  function adSprecher() {
    if (ROLLE !== "speaker") return;
    Object.keys(AD).forEach(function (key) {
      var g = AD[key];
      Object.keys(g.reihen).forEach(function (nr) {
        var offen = g.folge.indexOf(+nr) < 0;
        g.reihen[nr].forEach(function (el, i) {
          if (offen) {
            // Erst die laufende Ueberblendung abbrechen. Ein Punkt, der eben
            // zurueckgenommen wurde, blendet gerade aus, und ihr Abschluss
            // setzt die Deckkraft danach auf 0 -- gemessen stand genau der
            // zuletzt zurueckgenommene Punkt unsichtbar da, waehrend seine
            // Ziffer schon wieder zur Auswahl einlud.
            clearAnims(el);
            el.style.opacity = "0.3";
            el.style.visibility = "visible";
          } else {
            // Nicht auf "" zuruecksetzen: `ruhe` hat die Deckkraft eben als
            // Inline-Stil gesetzt, und ein leerer Wert faellt auf die
            // Stilvorlage zurueck, wo ein Element unsichtbar ist. Gemessen:
            // ein genannter Punkt verschwand, sobald der naechste genannt
            // wurde. Also dieselbe Entscheidung noch einmal treffen.
            var z = zustand(el, STEPS[current] ? STEPS[current].step : 1);
            el.style.opacity = z === 2 ? "1" : (z === 1 ? String(DIM) : "0");
            el.style.visibility = "";
          }
          // One badge per point, on the first member. The layer that travels
          // with it needs no second number.
          // Beside the point, not inside it. A badge inside inherits the
          // element's opacity, and a point waiting to be called stands at 0.3
          // -- measured, the digit was as pale as the text it labels and no
          // help at all. As a sibling it keeps its own strength and takes the
          // point's own left/top, which `setzen` has already written.
          // Nur das erste Mitglied raeumt auf und legt an. Lief das Aufraeumen
          // fuer jedes Mitglied, entfernte die Schicht die Marke, die ihr
          // eigener Punkt gerade angelegt hatte -- gemessen: keine einzige
          // Ziffer im Bild, obwohl jede angelegt worden war.
          if (i > 0) return;
          var eig = el.parentNode
            && el.parentNode.querySelector(':scope > .ts-ad-nr[data-fuer="' + key + "-" + nr + '"]');
          if (eig) eig.remove();
          if (!offen) return;
          var b = document.createElement("span");
          b.className = "ts-ad-nr";
          b.dataset.fuer = key + "-" + nr;
          b.textContent = nr;
          b.style.left = el.style.left;
          b.style.top = el.style.top;
          // An explicit colour, not `currentColor`: beside `color:#fff` in the
          // same declaration that resolves to white, and the badge was white
          // on white -- measured, invisible in the speaker view.
          //
          // Placed inside the element, not to its left: a point sits at the
          // left edge of its column, and anything outside is clipped away.
          var wo = "left:" + (el.style.left || "0") + ";top:" + (el.style.top || "0") + ";";
          b.style.cssText = "position:absolute;" + wo
            + "font:700 0.95em/1.5 system-ui,sans-serif;width:1.5em;"
            + "height:1.5em;border-radius:50%;text-align:center;"
            // Weiss auf fast schwarz misst 18,08 -- die Ziffer soll man
            // lesen, nicht suchen. Der Ring drumherum traegt sie auch auf
            // einer dunklen Folie: dort steht der schwarze Kern sonst auf
            // schwarzem Grund.
            + "background:" + AD_FLAECHE + ";color:" + AD_SATZ + ";opacity:1;"
            + "box-shadow:0 0 0 1.5px #ffffff,0 1px 3px #00000059;"
            // Auf den Aufzaehlungspunkt, nicht daneben: die Ziffer nimmt den
            // Platz des Punktes ein, den sie ohnehin ersetzt, und die Zeile
            // rueckt nicht.
            //
            // Sie war dabei aber zu gross: 1,55em breit bei einem Einzug von
            // 1,19em, und zwischen ihrem rechten Rand und dem ersten
            // Buchstaben blieben zwei Pixel -- gemessen bei 1600x900. Auf
            // 1,3em geschrumpft und um vierzig Prozent nach links geschoben
            // deckt sie den Punkt weiterhin ganz, laesst dem Wort zehn Pixel
            // Luft und ragt dabei nur sechs Pixel in den Rand hinein, wo bei
            // keinem der Themen etwas steht.
            + "pointer-events:none;z-index:5;transform:translate(-40%,6%)";
          if (el.parentNode) el.parentNode.appendChild(b);
        });
      });
    });
  }

  // The other window's assignment. Sent whenever a digit is pressed, so both
  // windows agree on which point took which step -- the reveal itself then
  // falls out of the ordinary step machinery.
  horch("adaptiv", function (d) {
    var g = AD[d.gruppe];
    if (!g || !d.folge) return;
    g.folge = d.folge.slice();
    // Neu zeichnen, aber stumm. Ein gewoehnliches `goto` meldet den eigenen
    // Schritt zurueck, und das ist hier der *alte* -- die Zuordnung kommt vor
    // dem Schritt an. Gemessen: die Halle meldete 4 zurueck, `fernGoto` zog
    // das Sprecherfenster von 5 auf 4, und die Fernsteuerung hinkte fortan
    // einen Schritt hinterher, waehrend die Halle richtig stand.
    stumm++;
    adFrisch = true;
    // Neu gezeichnet wird nur, was gerade zu sehen ist -- und im Frost gar
    // nichts: dort wird nur Buch gefuehrt, das Bild kommt mit dem Auftauen.
    // Gezeichnet hiess bisher auch, dass `adRueck` nach dem *stehenden*
    // Schritt aufraeumte, und der liegt im Frost hinter dem des Pults: die
    // Punkte der vorigen cue-Folie waren weg.
    var malen = !FROST && !!STEPS[current] && STEPS[current].slide === g.folie;
    try { adStellen(d.gruppe, malen); } finally { stumm--; adFrisch = null; }
  });

  // Der Stand aller Gruppen, fuer ein Fenster, das neu dazukommt: Schluessel
  // auf Reihenfolge. `null`, wenn das Deck keine Gruppe hat.
  function adAbschrift() {
    var aus = null;
    for (var k in AD) (aus || (aus = {}))[k] = AD[k].folge.slice();
    return aus;
  }
  // Und wieder herein, ohne zu zeichnen: ein Sprung folgt. Geprueft wird, weil
  // der Stand auch aus dem Speicher kommt und das Deck seither ein anderes
  // sein kann.
  function adEinlesen(stand) {
    if (!stand || typeof stand !== "object") return;
    for (var k in AD) {
      if (!Array.isArray(stand[k])) continue;
      AD[k].folge = stand[k].map(Number).filter(function (n, i, l) {
        return n in AD[k].reihen && l.indexOf(n) === i;
      });
      adStellen(k, false);
    }
  }
  function adAlleSenden() {
    for (var k in AD) sende("adaptiv", { gruppe: k, folge: AD[k].folge.slice() });
  }
  // Die Buehne merkt sich, was sie zeigt, ueber ein Neuladen hinweg -- auch
  // ohne Pult, und eingefroren ist es etwas anderes als der Stand des Pults.
  // Geschrieben wird am Ende von `goto`, also genau dann, wenn gezeichnet
  // wurde.
  function adMerken() {
    if (ROLLE === "speaker") return;
    var stand = adAbschrift();
    if (!stand) return;
    try { sessionStorage.setItem("ts-cue:" + DECK, JSON.stringify(stand)); } catch (x) {}
  }
  function adErinnern() {
    if (ROLLE === "speaker") return;
    try { adEinlesen(JSON.parse(sessionStorage.getItem("ts-cue:" + DECK))); } catch (x) {}
  }

  // Backwards takes reveals back, and that is not a nicety: every forward key
  // reveals a point, so without this a group is used up after one pass and
  // offers nothing on the way back -- measured, after four steps back and
  // forward the numbers were gone and every point stood.
  //
  // Before the slide means none, on it means as many as the current step
  // carries, past it means all: the deck reads the same going back as it did
  // going forward.
  // Steht, waehrend eine Zuordnung von drüben gezeichnet wird. Die Zuordnung
  // reist vor dem Schritt, und ohne diese Ausnahme naehme
  // `adRueck` sie sofort wieder zurueck -- gemessen kam in der Halle nichts
  // mehr an, obwohl beide Nachrichten ankamen.
  var adFrisch = null;

  // `n` ist der Schritt, nach dem gerechnet wird, ohne Angabe der laufende. Im
  // Frost ist es der des Pults (`fernGoto`): gezeichnet wird hier ohnehin
  // nichts.
  function adRueck(n) {
    var st = STEPS[n == null ? current : n];
    if (!st || adFrisch) return;
    var si = st.slide, schritt = st.step;
    Object.keys(AD).forEach(function (schluessel) {
      var g = AD[schluessel];
      var erlaubt;
      if (g.folie < 0 || si < g.folie) { erlaubt = 0; }
      else if (si > g.folie) { erlaubt = g.folge.length; }
      else {
        erlaubt = g.plaetze.filter(function (pl) {
          return parseInt(pl, 10) <= schritt;
        }).length;
      }
      if (g.folge.length > erlaubt) {
        g.folge.length = erlaubt;
        adStellen(schluessel, false);
      }
    });
  }

  // A forward key on a slide whose group still has unnamed points takes the
  // next one in written order. That makes an adaptive group a superset of a
  // staggered list rather than a mode beside it: press only arrows and you get
  // the order as written, press a digit and you get that point, and the two
  // mix freely. Without it three keypresses in a row did nothing visible --
  // measured -- which reads as broken even though it was correct.
  function adPfeil() {
    var namen = adHier();
    if (!namen.length) return false;
    var g = AD[namen[0]];
    var offen = Object.keys(g.reihen).map(Number)
      .filter(function (n) { return g.folge.indexOf(n) < 0; })
      .sort(function (a, b) { return a - b; });
    if (!offen.length) return false;
    // Nur vorwärts, und nur wenn die Gruppe an der Reihe ist. `platz <= hier`
    // haelt sie zurueck, wenn jemand ueber den Hash oder `End` hinter sie
    // gesprungen ist -- mit dem Pfeil soll er nicht rueckwaerts hineinfallen.
    // `platz > hier + 1` haelt sie zurueck, solange vor ihr noch gewoehnliche
    // Schritte stehen: dann faellt der Tastendruck durch und `goto(current+1)`
    // blaettert einen Halt weiter, bis ihr erster Punkt der naechste Halt ist.
    //
    // Ohne die zweite Haelfte greift die Gruppe auf *jedem* Schritt davor, und
    // `adTaste` springt auf den Schritt ihres Punktes -- gemessen an einem Deck
    // mit zwei Fragen und einem Zahlenstrahl vor der Gruppe: ein Pfeil von
    // Schritt 1 landete auf 4 und verschluckte beide Halte dazwischen. Solange
    // jede Probe ihre Gruppe auf Schritt 1 beginnen liess, war der Fehler nicht
    // zu sehen, weil dort der erste Punkt zufaellig der naechste Halt ist.
    var platz = parseInt(g.plaetze[g.folge.length], 10);
    var hier = STEPS[current].step;
    if ((platz <= hier && !(platz === 1 && hier === 1 && !g.folge.length)) || platz > hier + 1) return false;
    return adTaste(offen[0]);
  }

  // Which groups are on the slide the deck is standing on.
  // Gibt Schluessel zurueck, keine Namen -- alles, was damit weiterarbeitet,
  // greift auf `AD` zu.
  function adHier() {
    var sec = SLIDES[STEPS[current].slide];
    return Object.keys(AD).filter(function (schluessel) {
      return Object.keys(AD[schluessel].reihen).some(function (nr) {
        return AD[schluessel].reihen[nr].some(function (el) { return sec.contains(el); });
      });
    });
  }

  // A digit reveals that point of the group on this slide. Pressed again it
  // does nothing: taking a point back is what paging backwards is for.
  function adTaste(ziffer) {
    var namen = adHier();
    if (!namen.length) return false;
    var g = AD[namen[0]];
    if (!(ziffer in g.reihen)) return false;
    if (g.folge.indexOf(ziffer) >= 0) return false;
    g.folge.push(ziffer);
    adStellen(namen[0], false);
    // Und in das andere Fenster. Ohne das kennt die Halle die Zuordnung nicht:
    // sie geht auf den Schritt, den der Sprecher meldet, hat dort aber jeden
    // Punkt beiseitegestellt und zeigt nichts. Gemessen -- in der Halle blieb
    // jeder Punkt auf dem Ausweichbereich, waehrend im Sprecherfenster alles
    // richtig stand.
    sende("adaptiv", { gruppe: namen[0], folge: g.folge.slice() });
    // And go there. Naming a point and then having to press onwards would be
    // two moves for one thought; the step is the one the point just took, so
    // the count and the progress bar say the same as before.
    //
    // `data-at` counts steps *within the slide*, `goto` takes the index over
    // the whole deck. Confusing the two was measured to jump to slide one on
    // any deck with more than a single slide -- and a one-slide test deck
    // cannot tell the difference, because there the two numbers agree.
    var lokal = parseInt(g.plaetze[g.folge.length - 1], 10);
    var si = STEPS[current].slide;
    for (var k = 0; k < STEPS.length; k++) {
      if (STEPS[k].slide === si && STEPS[k].step === lokal) { goto(k, false); break; }
    }
    return true;
  }

  addEventListener("keydown", function (e) {
    if (tippt(e) || kuerzel(e)) return;
    if (e.key === "Escape" && ROLLE !== "speaker" && klBlatt(false)) { e.preventDefault(); return; }
    if (e.key === "Escape" && ROLLE !== "speaker" && !OVERVIEW.dataset.on && TAFEL) { tafelSagen(null); e.preventDefault(); return; }
    if (e.key === "Escape" && ROLLE !== "speaker" && !OVERVIEW.dataset.on && slKarteZu()) { e.preventDefault(); return; }
    if (e.key === "Escape" && !OVERVIEW.dataset.on && pultSchliessen()) { e.preventDefault(); return; }
    // Umschalt und Pfeil verlaengern die laufende Vollbilduhr, statt zu
    // blaettern. `uhrSaalMehr` gibt `false`, wenn keine laeuft -- im
    // Buehnenfenster nie eine, gefuehrt wird sie drueben --, und dann faellt
    // die Zeile durch: Umschalt und Pfeil blaettern wie eh und je.
    if (e.shiftKey && (e.key === "ArrowRight" || e.key === "ArrowLeft")
        && uhrSaalMehr(e.key === "ArrowRight" ? 60 : -60)) {
      e.preventDefault(); return;
    }
    // Die Ziffern gehoeren der Folie, auf der man steht: traegt sie eine
    // cue-Gruppe, rufen sie deren Punkte, sonst stellen sie die Klassenuhr.
    //
    // Entschieden wird am Zustand der Folie und nicht daran, ob `adTaste`
    // etwas getan hat. Drei seiner vier `false`-Ausgaenge liegen mitten auf
    // einer cue-Folie -- eine Ziffer jenseits der Punktzahl, eine zweite
    // Gruppe, und der wiederholte Druck derselben Ziffer, der dort
    // ausdruecklich als folgenlos zugesichert ist. Jeder von ihnen haette
    // sonst eine Uhr gestartet, die niemand wollte.
    if (/^[0-9]$/.test(e.key) && !e.metaKey && !e.ctrlKey && !e.altKey) {
      // Eine klemmende Ziffer darf die Uhr nicht je Anschlag neu stempeln --
      // die Pause spraenge im Takt der Tastaturwiederholung auf ihren Anfang.
      if (e.repeat) { e.preventDefault(); return; }
      // Ein Deck ohne Folien hat keinen Schritt null; `adHier` liest ihn.
      var cue = (current >= 0 && STEPS[current]) ? adHier().length : 0;
      if (cue) {
        if (e.key !== "0" && adTaste(+e.key)) { e.preventDefault(); return; }
      } else if (KLB) {
        // Wer bei offenem Blatt tippt, meint einen Namen und keine Uhr.
        e.preventDefault(); return;
      } else if (e.key !== "0" && lueckenHier().length) {
        // Die Nummern stehen auf den Luecken. Eine, die es nicht gibt, tut nichts.
        var l = lueckenHier().filter(function (x) { return x.da && x.nr === +e.key; })[0];
        if (l) eintragSetzen("luecken", l.n, { auf: !l.auf });
        e.preventDefault(); return;
      } else if (uhrZiffer(+e.key)) { e.preventDefault(); return; }
    }
    // ⇧K oeffnet die Klasse; mit Feststelltaste, aber ohne Umschalt, bleibt es
    // die Medienpause. Auf der Buehne nur, wenn kein Pult da ist.
    if (e.shiftKey && /^k$/i.test(e.key)) {
      // Gibt es noch keine Klasse, geht der Cursor gleich in das Feld.
      if (!e.repeat && (ROLLE === "speaker" || !partner())) klBlatt(null, KLASSE.liste().length ? "" : ".ts-kl-neu input");
      e.preventDefault(); return;
    }
    if (e.shiftKey && /^b$/i.test(e.key)) {
      if (!e.repeat) tafelTaste();
      e.preventDefault(); return;
    }
    if (/^([jkl]|K)$/.test(e.key)) {
      if (!/k/i.test(e.key) || !e.repeat) medienTaste(e.key.toLowerCase());
      e.preventDefault(); return;
    }
    // Und die Klangtasten des Decks. Eine gehaltene Taste gongt nicht im Takt
    // der Tastaturwiederholung.
    if (!e.metaKey && !e.ctrlKey && !e.altKey && klangTabelle()[e.key]) {
      if (!e.repeat) klangSpielen(e.key);
      e.preventDefault();
      return;
    }
    if (e.key === "ArrowRight" || e.key === "PageDown" || e.key === " ") {
      blaettern(1);
      e.preventDefault();
    }
    else if (e.key === "ArrowLeft" || e.key === "PageUp") { blaettern(-1); e.preventDefault(); }
    else if (e.key === "Home") goto(0, true);
    else if (e.key === "End") goto(STEPS.length - 1, true);
    // Am Pult fuehrt `tasten()` das Schwarz.
    else if ((/^b$/i.test(e.key) || e.key === ".") && ROLLE !== "speaker") {
      if (!e.repeat) schwarzHier();
      e.preventDefault();
    }
    // `Escape` schliesst die Uebersicht nur. Im Vortragsfenster ist es auch der
    // Weg aus dem Vollbild, und die Klasse saehe sie dann aufklappen.
    else if (e.key === "Escape" && !OVERVIEW.dataset.on) return;
    else if (e.key === "o" || e.key === "Escape") {
      buildOverview();
      if (OVERVIEW.dataset.on) OVERVIEW.removeAttribute("data-on");
      else { OVERVIEW.dataset.on = "1"; bilderTinte(); mark(); }
    } else if (e.key === "f") {
      if (document.fullscreenElement) document.exitFullscreen();
      else document.documentElement.requestFullscreen();
    } else if (e.key === "?" && ROLLE === "speaker") {
      blattUm("tasten");
      e.preventDefault();
    } else if (e.key === "?") {
      // Im Balken als Fliesstext: die Trennzeichen der Vorlage werden zu
      // Zwischenraum, der Gruppenname bleibt stehen.
      hint(String(CFG.words.help).replace(/\|/g, " ").replace(/\s*\u00a7\s*/g, "   "));
    }
    // The second window. The keypress is at the same time the user
    // gesture, without which the popup blocker would swallow
    // `window.open`.
    else if (e.key === "n") { oeffneSprecher(); }
  });
  addEventListener("click", function (e) {
    // In the speaker view, `#ts-speaker` covers the stage. A click there
    // applies to whatever gets built into it and should not also page
    // forward on the side.
    if (ROLLE === "speaker") return;
    if (OVERVIEW.dataset.on) return;
    if (e.target.closest && e.target.closest(".ts-embed, .ts-textbox, .ts-gap")) return;
    // A click on a link follows the link. Paging as well would leave the
    // talk on a different slide than the one the speaker pointed at.
    if (e.target.closest && e.target.closest("a")) return;
    blaetternHin(e.clientX < innerWidth * 0.25 ? -1 : 1);
  });
  // Der Klick geht einen Schritt weiter, ohne nach cue-Punkten zu fragen.
  function blaetternHin(um) { if (TAFEL) tafelSagen(null); else if (!slKarteZu()) goto(current + um); }
  // ── Swiping ───────────────────────────────────────────────────────────────
  //
  // A phone has no arrow keys. Tapping already pages, because a tap raises a
  // click, but a swipe is the gesture people reach for there, and doing
  // nothing at all is the wrong answer.
  //
  // The direction is the natural one: the finger pushes the slide out of the
  // frame towards the left, so the next one comes in behind it. That matches
  // what the slide transition does anyway.
  //
  // In the speaker view the finger draws on the stage, so a swipe there must
  // not page. Outside the stage it may: the note and the preview are a fine
  // place to swipe on a tablet.
  var WISCH = null;

  function wischErlaubt(z) {
    if (OVERVIEW.dataset.on) return false;
    if (!z || !z.closest) return true;
    if (z.closest(".ts-embed")) return false;
    // Ein Tipp auf ein Textfeld schreibt, und einer, der ein offenes Feld
    // gerade geschlossen hat, hat damit seine Arbeit getan.
    if (z.closest(".ts-textbox, .ts-gap") || tbSchluckt()) return false;
    if (ROLLE === "speaker" && z.closest("#ts-stage")) return false;
    // Der Teiler zieht senkrecht, und ein senkrechter Zug ist keine
    // Wischgeste. Die Schwelle weiter unten faengt ihn zwar meistens ab
    // (`|dx| >= |dy| * 1.3`), aber "meistens" ist keine Grenze: ein Zug, der
    // ein wenig schraeg laeuft, blaetterte auf dem Tablet mitten im Ziehen
    // weiter.
    // Im Blatt gehoert jeder Zug dem Blatt, etwa dem Regler eines Films.
    if (z.closest(".ts-sp-teiler, .ts-sp-blatt")) return false;
    // In the speaker view almost everything has a meaning of its own, from
    // the colour swatch to the input field. A tap must not page there, a
    // swipe may; the check further down separates the two.
    return true;
  }

  addEventListener("touchstart", function (e) {
    // Zwei Finger sind ein Zoom und keine Geste von uns.
    if (e.touches.length !== 1 || !wischErlaubt(e.target)) { WISCH = null; return; }
    var t = e.touches[0];
    WISCH = { x: t.clientX, y: t.clientY, zeit: Date.now() };
  }, { passive: true });

  addEventListener("touchmove", function (e) {
    if (WISCH && e.touches.length !== 1) WISCH = null;
  }, { passive: true });

  addEventListener("touchend", function (e) {
    if (!WISCH) return;
    var t = e.changedTouches[0], a = WISCH;
    WISCH = null;
    if (!t) return;
    var dx = t.clientX - a.x, dy = t.clientY - a.y, dauer = Date.now() - a.zeit;
    // The threshold grows with the device: 48 pixels are a swipe on a
    // phone and a twitch on a large tablet.
    var genug = Math.max(48, innerWidth * 0.07);
    var wisch = dauer <= 900 && Math.abs(dx) >= genug
                && Math.abs(dx) >= Math.abs(dy) * 1.3;
    // A tap has to be handled here as well and must not be left to the
    // click.
    //
    // On an iPhone tapping did nothing at all, while the same spot paged in
    // Chrome. The reason is not ours: iOS Safari only builds a click out of
    // a touch if the element it hit strikes it as clickable, that is a link,
    // a button, a form field or something with a click listener of its own.
    // The stage is none of those, and a listener on the window therefore
    // never hears that click. An emulated phone in Chrome does not show
    // this, because Chrome always builds the click.
    var tipp = !wisch && dauer <= 500
               && Math.abs(dx) < 12 && Math.abs(dy) < 12
               && ROLLE !== "speaker";
    if (!wisch && !tipp) return;
    // Ein Tipp auf einen Link folgt dem Link, wie der Klick oben. Den baut der
    // Browser, wenn ihn niemand aufhaelt.
    if (tipp && e.target.closest && e.target.closest("a")) return;
    // `preventDefault` holds back the click a browser would otherwise build
    // afterwards out of the same touch. Without it the gesture would still
    // be right, but the click would page a second time right after.
    e.preventDefault();
    blaetternHin(wisch ? (dx < 0 ? 1 : -1) : t.clientX < innerWidth * 0.25 ? -1 : 1);
  }, { passive: false });

  addEventListener("touchcancel", function () { WISCH = null; }, { passive: true });

  addEventListener("hashchange", function () {
    // In the speaker window the hash is the role, not a step number. It is
    // neither written nor read there.
    if (ROLLE === "speaker") return;
    gotoHash(location.hash, true);
  });

  fit();
  // Before the first `goto`, because the very first step already has to know
  // whether a point of an adaptive group has been called out yet -- none has,
  // so all of them stand aside until a digit says otherwise.
  lueckenBauen();
  klVorlauf();
  daBauen();
  tbBauen();
  adSammeln();
  adErinnern();
  // Die Klangtasten gehoeren dem Saal und nicht dem Minutenfeld: steht es
  // offen, schliesst die Taste es und spielt danach. Die Ziffern stehen hier
  // NICHT -- die gehoeren dort dem Feld, das sie gerade entgegennimmt.
  for (var kt in klangTabelle()) SAALTASTEN[kt] = 1;
  // Und der Befehl vom Pult. Die Anmeldung steht HIER und nicht bei
  // `klangSpielen`: `horch` ist zwar hochgezogen, `HOERER` aber nicht, und
  // eine Anmeldung oberhalb von dessen Zuweisung lief gegen `undefined` und
  // riss die ganze Laufzeit mit -- gemessen, `typstage` gab es danach nicht.
  MEDIEN.forEach(function (v) {
    ["play", "pause", "ended", "seeked", "loadedmetadata"].forEach(function (name) {
      v.addEventListener(name, function () {
        if (ROLLE !== "speaker") medienSagen();
      });
    });
  });
  horch("medientaste", function (d) {
    if (ROLLE === "speaker" || !/^[jkl]$/.test(d.key)) return;
    medienTaste(d.key);
    medienSagen();
  });
  if (ROLLE !== "speaker") horch("rahmenstand", rahmenEingang);
  horch("medien", function (d) {
    if (ROLLE === "speaker" && d.fuer === FENSTER) {
      if (d.still && rahmenVon(d.id)) rahmenVon(d.id).tsStill = 1;
      rahmenAnwenden(d);
    }
    if (ROLLE !== "speaker") {
      if (medienHier().some(function (m) { return m.id === d.id; })) medienBefehl(d);
      medienSagen();
    }
  });
  horch("medienstand", function (d) {
    if (ROLLE !== "speaker" || !Array.isArray(d.items)) return;
    MEDIEN_FERN = d.items;
    // Keep the muted preview at the same position and playback state.
    d.items.forEach(function (m) {
      var v = medienAlle()[m.id];
      if (!v || (v.tsYouTube && !youtubeVisible(v))) return;
      // A blocked preview must not retry autoplay on every state packet.
      if (v.tsYouTube && (v.tsYouTube.error || v.tsYouTube.notice)) return;
      var drift = Math.abs(v.currentTime - m.time);
      var seeking = v.tsYouTube && (v.tsYouTube.seek
        || (v.tsYouTube.ready && v.tsYouTube.player.getPlayerState() === 3));
      if (!seeking && drift > (v.tsYouTube && !m.paused ? 1.5 : .5)) medienAnwenden({ id: m.id, action: "seek", time: m.time });
      if (v.paused !== m.paused) medienAnwenden({ id: m.id, action: m.paused ? "pause" : "play" });
    });
    medienZeigen();
  });
  if (ROLLE !== "speaker") horch("klang", function (d) {
    if (d && d.klang) klangSpielen(String(d.klang));
  });
  // Und der Ziffernwunsch aus dem Buehnenfenster. Ausgefuehrt wird er hier,
  // wo die Uhr gefuehrt wird -- derselbe Weg, den `⇧t` nimmt.
  if (ROLLE === "speaker") horch("uhrziffer", function (d) {
    uhrZiffer(Math.max(0, Math.min(9, Math.round(+(d && d.min) || 0))));
  });
  // The speaker view starts at the first slide and waits for the talk to
  // tell it where it stands. The talk itself takes the number from the
  // hash, this one time and never again after that.
  if (ROLLE === "speaker") goto(0, true);
  else if (location.hash && /^#slide-\d+(-\d+)?$/.test(location.hash)) {
    gotoHash(location.hash, true);
  } else {
    goto(Math.max(0, (+location.hash.slice(1) || 1) - 1), true);
  }
  // After the first `goto`, so `schwarzMedien` knows the slide, and still
  // before the first frame: that way the hall stays dark instead of
  // briefly flashing.
  if (!NUR_DRUCK) sichtErinnern();
  sprecherAufbau();
  if (ROLLE === "speaker") gespiegelt(window.tsGespiegelt);
  if (ROLLE !== "speaker" && !NUR_DRUCK) klStart();
  anmeldeSchleife();

  window.typstage = {
    goto: goto, steps: STEPS, slides: SLIDES,
    state: function () { return current; },
    geo: vermessen, build: CFG.build,

    // ── Second window ────────────────────────────────────────────────────
    // `rolle` is "stage" or "speaker" and is fixed from load time on.
    // `box` is the empty container of the speaker view, `ink` the layer
    // above the stage in the talk window where outside content may be drawn.
    rolle: ROLLE,
    box: SPRECHERBOX,
    // Die Vollbilduhr von aussen, in Sekunden. An der Tastatur haengt sie in
    // der Sprecheransicht; wer sie ohne zweites Fenster stellen will -- ein
    // Prueflauf, ein eigenes Knopfwerk neben dem Deck --, nimmt diese drei.
    clock: { start: function (sek) { uhrStellen(sek); },
             stop: uhrAus, set: uhrDauer },
    ink: INK,
    miniatur: miniatur,
    notiz: notiz,
    weiter: weiter,
    oeffneSprecher: oeffneSprecher,
    kanal: {
      sende: sende, strom: strom, horch: horch,
      partner: partner, anmelden: anmelden,
      verbunden: function () { return !!partner(); }
    },

    klasse: KLASSE,
    sammlung: SAMMLUNG,
    // Was die App ruft. `start` ist ihre Antwort beim Oeffnen, `null` ohne App.
    app: { da: !!APP, get start() { return APP_START; }, nimm: appNimm },

    // ── Was das Pult zeigt ──────────────────────────────────────────────────
    // Fuer Pruefungen und fuer die App, die es per `evaluateJavaScript` im
    // Moderatorenfenster ruft. Nur in der Sprecherrolle wirksam; im
    // Vortragsfenster gibt es kein Pult, und jeder Ruf antwortet `null`.
    //
    //   stand()            {preset, visible, available, stored, split, notesAt}
    //   notizOrt(ort)      "side" | "below"; ohne Argument nur lesen
    //   voreinstellung(id) "full" | "lesson" | "minimal"
    //   modul(id, an)      ein Modul ein- oder ausblenden
    //   blatt(offen)       das Blatt "Ansicht anpassen" auf/zu (ohne
    //                      Argument umschalten); gibt zurueck, ob es offen ist
    //   zuruecksetzen()    Pultstand aus dem Speicher loeschen, zurueck auf
    //                      Typst und Vorgabe (Zieldauern bleiben)
    //
    // `stored` sagt, ob ueberhaupt ein Pultstand dauerhaft (in
    // `localStorage`) steht -- bei nicht schreibbarem Speicher immer `false`;
    // `visible` ist, was gerade dasteht, samt einer nur voruebergehend
    // eingeblendeten Klassenuhr oder Zieldauer.
    pult: {
      // Diese Ansicht hat ihre eigene Leiste mit Pfeilen. Ein Aufsatz, der
      // sonst eigene darueberlegt, fragt danach.
      leiste: 1,
      // Die Leitung der App steht wieder, und sie hat nachgereicht, was fehlte.
      wieder: function () { WIEDER = 1; },
      stand: function () {
        if (ROLLE !== "speaker") return null;
        return {
          preset: PULT_PRESET,
          visible: PULT_MODULE.filter(modulZeigt),
          available: PULT_MODULE.filter(modulDa),
          stored: pultGespeichert(),
          split: { side: TEIL.side, high: TEIL.high },
          form: PLAN && PLAN.form,
          notesAt: NOTIZ_ORT
        };
      },
      voreinstellung: function (id) {
        return ROLLE === "speaker" ? voreinstellungSetzen(id) : null;
      },
      modul: function (id, an) {
        return ROLLE === "speaker" ? modulSetzen(id, an !== false) : null;
      },
      // Was zu Folie `i` nur die Lehrkraft sieht, siehe `notizLesen`. `baue`
      // macht aus einem Teil einen Knoten zum Einhaengen. Auf der Buehne leer.
      notiz: notizModell,
      loesungen: loesungen,
      baue: teilBauen,
      // Von den Apps, siehe `gespiegelt`; vor dem Laden setzen sie `window.tsGespiegelt`.
      gespiegelt: function (nr) { if (ROLLE === "speaker") gespiegelt(nr); },
      notizOrt: function (ort) { return ROLLE === "speaker" ? notizOrtSetzen(ort) : null; },
      blatt: function (offen) {
        if (ROLLE !== "speaker") return null;
        return typeof offen === "string" ? blattOeffnen(offen) : offen === false ? !blattZu() : blattOeffnen("ansicht");
      },
      zuruecksetzen: function () {
        if (ROLLE !== "speaker") return null;
        pultZuruecksetzen();
        return true;
      }
    },

    // ── Speaker view ────────────────────────────────────────────────────────
    // For measuring, and for anything from outside that wants at it.
    sprecher: {
      zeit: function () { return UHR_START ? (Date.now() - UHR_START) / 1000 : 0; },
      ziel: function (m) {
        if (m == null) return ZIEL_MIN;
        ZIEL_MIN = Math.max(0, +m || 0);
        uhrMalen();
        standMerken();
        sprecherUhr();
        return ZIEL_MIN;
      },
      striche: function (i) { return sicht(traeger(i == null ? tinteFolie() : i)); },
      malen: tinteMalen,
      farbe: function (i) { if (i != null) farbeSetzen(i); return farben()[FARBE]; },
      schwarz: function () { return !!SCHWARZ; },
      frost: function () { return !!EIS; },
      eingefroren: function () { return !!FROST; },
      notizPx: function () { return NOTIZ_PX; },
      platz: function () { return PLATZ; },
      // Der Anteil der Folie, wie ihn der Teiler stellt: quer an der Breite, hoch
      // an ihrer vorgesehenen Hoehe. 0 setzt auf die Vorgabe zurueck.
      teil: function (a) {
        var q = PLAN.form === "quer" || PLAN.form === "lang";
        if (a != null) { TEIL[q ? "side" : "high"] = +a > 0 ? Math.max(q ? .45 : .6, Math.min(q ? .7 : 1, +a)) : 0; fit(); standMerken(); }
        return q ? TEIL.side || .6 : TEIL.high || 1;
      },
      bild: schrittBild
    },

    // ── Check surface, part two: the agreed report ──────────────────────────
    //
    // A check run should not have to reach into the runtime. Everything one
    // needs sits here, behind a version number, so a script notices when it
    // meets a deck older than itself instead of quietly measuring nothing.
    //
    // There is no build switch on this. A switch would mean checking a
    // runtime that is not the one shipped, which is the one thing a check may
    // never do.
    //
    // Was sie kostet, selbst gemessen und mit dem Verfahren, das CONTRIBUTING
    // nennt: jedes Beispiel zweimal gebaut -- einmal wie ausgeliefert, einmal
    // mit dem ganzen `pruef`-Objekt auf `{}` gekuerzt --, die Seiten mit gzip
    // gepackt und verglichen: die ausgelieferte Seite ist groesser als
    // dieselbe ohne `pruef`, ueber die fuenfzehn Beispiele ohne Applet um
    // 0,4 % (`tour`) bis 1,4 % (`theme-plain`), ueber alle siebzehn um bis
    // zu 2,4 % (`geogebra`, die kleinste Seite des Satzes) -- auf eine Stelle
    // gerundet mit gzip auf Stufe 6 wie auf Stufe 9 dieselben drei Zahlen.
    // Ueber einem Prozent liegen mit Stufe 9 elf der siebzehn, mit Stufe 6
    // zehn: `anziehen` liegt einmal knapp darueber und einmal knapp darunter.
    // Dieselben Zahlen stehen in CONTRIBUTING.md.
    //
    // Hier stand bis hierher "Measured on the six example decks it costs
    // under one percent of the compressed page" -- falsch in allen drei
    // Stuecken: sechs Beispiele waren es nie, unter einem Prozent blieben
    // damals nur sechs der siebzehn, und CONTRIBUTING im selben Baum nannte
    // schon andere Zahlen.
    pruef: {
      // Zwei, seit `ziffer`, `punkt` und `adaptiv` dazugekommen sind. Ein Lauf,
      // der eine cue-Gruppe bedienen will, muss ein Deck von gestern daran
      // erkennen koennen -- sonst misst er dort still 0/0 und nennt es heil.
      //
      // Drei, seit `clock` dazugekommen ist, aus demselben Grund: ein Lauf,
      // der die Vollbilduhr misst, faende an einem Deck von gestern schlicht
      // `undefined` vor und koennte das nicht von einer Uhr unterscheiden,
      // die nicht laeuft.
      //
      // Vier, seit die Uhr ein Raster hat und seit es `klang` gibt. Beides
      // veraendert, was ein Lauf misst: `clock().text` liest jetzt die
      // gerasterte Anzeige, und ein Ton hatte im Decklauf bisher ueberhaupt
      // keine Zahl.
      //
      // Fuenf, seit es den Zeigepunkt und `zeiger()` gibt. Ein Lauf, der ihn
      // misst, faende an einem Deck von gestern keine Punktebene vor und
      // koennte das nicht von einem abbestellten Punkt (`room: (pointer:
      // false)`) unterscheiden -- beides sieht von aussen gleich aus und
      // bedeutet Verschiedenes. Gemessen war das keine graue Sorge: die erste
      // Fassung von `pruefe-zeiger.js` griff an dieser Oberflaeche vorbei
      // direkt nach `#ts-punkt`, `.ts-punkt-kern` und `--ts-zeiger`, und wer
      // einen dieser drei Namen umbenannt haette, haette still gemessene
      // Nullen bekommen statt einer Klage.
      //
      // Mit `klasse()`, `vereinige()` und `bau` waere es sieben. Hochgezaehlt
      // wird zusammen mit `pruefe-decks.js`, das genau diese Zahl verlangt und
      // sonst kein Deck mehr misst.
      fassung: 7,
      klasse: function () {
        return { fenster: FENSTER, sync: SYNC, k: ST.k, ep: ST.dok.ep,
                 rev: ST.dok.rev, dok: dokAbschrift(ST), korb: ST.korb };
      },
      vereinige: function (a, b) { return vereinige(a, b).dok; },
      // Die Zeichenlisten einer Sammlung, wie sie in diesem Fenster gelten.
      sammlung: function (id) {
        return DA.filter(function (el) { return el.dataset.daName === id; }).map(function (el) {
          return { art: el.dataset.daArt, liste: daListe(el.dataset.daArt, DA_DEF[id], daGeo(el), daStand(id), false) };
        });
      },
      // Das Deck auf Papier stellen und zurueck. Mit `true` als Stunden-PDF, also
      // nur bis zur letzten gezeigten Folie; zurueck kommt {seiten, format}.
      druck: function (an) { return an ? druckVor(true, true) : druckNach(true); },
      // Was zuletzt gespielt wurde, und wie oft ueberhaupt. Ohne den Zaehler
      // liesse sich "hat gespielt" nicht von "spielte schon vorher" trennen.
      klang: function () {
        return { tasten: Object.keys(klangTabelle()),
                 zuletzt: KLANG_ZULETZT, mal: KLANG_MAL };
      },
      // Der Zeigepunkt, so wie eine Probe ihn ohnehin ausrechnen muesste:
      // in Bruchteilen der Buehne und in Prozent ihrer Breite, nicht in
      // Pixeln. Die zwei Fenster sind verschieden gross -- gemessen 622,2 px
      // am Pult in Chrome und 618,7 px in Firefox, beide gegen 1600 px im
      // Saal --, und der Punkt steht in Bruchteilen.
      //
      // `aus` und `ebene` trennen die zwei Faelle, die von aussen gleich
      // aussehen: abbestellt (`room: (pointer: false)`) und noch nie gezeigt.
      // Die Ebene entsteht erst beim ersten Zeigen.
      //
      // `zeiger` und nicht `punkt`: `punkt()` ist seit den cue-Gruppen der
      // Pfeil einer adaptiven Gruppe und schon vergeben. Gemessen: mit beiden
      // unter demselben Namen gewann der spaetere, und diese Probe bekam aus
      // `JSON.stringify(pruef.punkt())` schlicht `false` -- ein stiller
      // Fehlgriff der Art, gegen die `fassung` steht.
      // Was der letzte Flug getan hat: je `morph` die Glyphenzahl beider
      // Seiten, die geltende Grenze, ob Zeichen fuer Zeichen geflogen wurde,
      // ob dabei nur die benannten Stuecke reisten, und die gepinnten
      // Gruppen mit ihrer Groesse. Von aussen ist das sonst nicht zu sehen:
      // ein Flug dauert 900 ms, und wer ihn fotografiert, sieht Geister,
      // aber nicht, welche Glyphe zu welchem Namen gehoert. Genau daran
      // haengen die beiden gemeldeten Fehler (#17 und #18).
      flug: function () { return LETZTER_FLUG; },
      zeiger: function () {
        var aus = !!PUNKT_AUS;
        var farbe = getComputedStyle(document.documentElement)
                      .getPropertyValue("--ts-zeiger").trim();
        if (!PUNKT || !PUNKT.isConnected || !B) {
          return { aus: aus, ebene: false, an: false, x: null, y: null,
                   px: null, buehne: null, anteil: null, deckkraft: 0,
                   farbe: farbe };
        }
        var k = PUNKT.firstChild.getBoundingClientRect();
        var r = B.getBoundingClientRect();
        return {
          aus: aus, ebene: true, an: !!PUNKT_AN,
          x: r.width ? +((k.left + k.width / 2 - r.left) / r.width).toFixed(4) : null,
          y: r.height ? +((k.top + k.height / 2 - r.top) / r.height).toFixed(4) : null,
          px: +k.width.toFixed(1), buehne: +r.width.toFixed(1),
          anteil: r.width ? +(k.width / r.width * 100).toFixed(2) : null,
          // Eigene Zahl und nicht aus `an` abgeleitet: `b` blendet die ganze
          // Ebene aus, und danach fragt eine Probe anders als danach, ob ein
          // Punkt gesetzt ist. Zwei Fragen, zwei Zahlen.
          deckkraft: +getComputedStyle(PUNKT).opacity,
          farbe: farbe
        };
      },

      // Die Wanduhr festnageln, wie `uhr()` die Buehnenzeit. Ohne das waere
      // jede Messung an einer Videofrist tagesabhaengig -- und die Frist in
      // `sichtMerken`, die ein Neuladen ueberbrueckt, war bisher ueberhaupt
      // nicht messbar. `null` gibt sie wieder frei.
      wanduhr: function (ms) {
        if (ms === undefined) return WANDUHR;
        WANDUHR = ms == null ? null : +ms;
        return WANDUHR;
      },
      // Die Fristvideos der laufenden Folie. `lage` trennt zwei Zustaende, die
      // gleich aussehen und Verschiedenes bedeuten: ein Video, das auf seinem
      // ersten Bild wartet, und eines, dessen Frist verpasst ist.
      video: function () {
        return FRISTEN.map(function (f) {
          var v = f.el.querySelector("video");
          var wann = f.el.dataset.endsAt;
          if (wann === "auto") wann = (CFG.room || {}).bell;
          var rest = fristSek(wann);
          return {
            endsAt: f.el.dataset.endsAt,
            rest: rest,
            sichtbar: f.el.dataset.on === "1",
            gestellt: !!f.gestellt,
            dauer: v && isFinite(v.duration) ? v.duration : null,
            stand: v ? v.currentTime : null,
            // Roh und nicht aus `lage` abgeleitet: `lage` rechnet die Regel
            // ein zweites Mal, und eine Probe, die nur sie liest, misst die
            // Regel gegen sich selbst statt gegen das Verhalten.
            pausiert: v ? v.paused : null,
            lage: !v ? "kein-video"
              : (v.readyState < 1 || !isFinite(v.duration) || !v.duration)
                ? "ohne-metadaten"
              : (rest == null || rest > FRIST_DECKEL) ? "ohne-frist"
              : rest >= v.duration ? "wartet"
              : v.paused ? "steht" : "laeuft"
          };
        });
      },
      bau: BAU,
      deck: DECK,
      rolle: ROLLE,
      folien: SLIDES.length,
      schritte: STEPS.length,
      elemente: document.querySelectorAll(".ts-el").length,

      // Where the talk stands. `schritt` counts from zero like `goto`, `hash`
      // is the same step counted from one -- the number that stood in the
      // address until 0.1.2. Seit 0.2.0 steht dort die Folie und der Schritt
      // darin (`#slide-3-2`); wer die Adresse selbst messen will, liest
      // `location.hash`.
      stand: function () {
        var st = current >= 0 ? STEPS[current] : null;
        return {
          schritt: current, hash: current + 1,
          folie: st ? st.slide : -1, aufFolie: st ? st.step : -1,
          // Drawn and drawn-muted are counted apart. Whoever only asks "is it
          // there" does not see it when `after: "dimmed"` stops dimming.
          //
          // Twice, over two different areas, because they answer two
          // questions. Over the whole deck the numbers carry the history: a
          // slide left behind keeps its sprites drawn, so the count grows as
          // the talk walks on, and a sprite that changes on a slide nobody is
          // looking at shows up in it. Over the running slide alone they are
          // the state, and only that one can be held against a fresh jump
          // into the same step, which has no history behind it.
          sichtbar: document.querySelectorAll('.ts-el[data-on="1"]').length,
          gedimmt: document.querySelectorAll('.ts-el[data-dim="1"]').length,
          folieSichtbar: st
            ? SLIDES[st.slide].querySelectorAll('.ts-el[data-on="1"]').length : 0,
          folieGedimmt: st
            ? SLIDES[st.slide].querySelectorAll('.ts-el[data-dim="1"]').length : 0,
          flieger: FLUG,
          // Wie viele Pfade sich seit dem Laden selbst gezeichnet haben. Ein
          // laufender Zaehler, aus demselben Grund wie `flieger`: am DOM
          // abgelesen waere die Zahl davon abhaengig, wann jemand fragt.
          feder: FEDER,
          // Und die Gegenprobe im Ruhezustand: kein Pfad darf noch eine Feder
          // tragen. Bleibt eine stehen, ist ein Strich auf halber Strecke
          // eingefroren -- sichtbar waere das erst bei dem einen Deck, das den
          // Sprung genau dorthin macht.
          // Nur auf der Buehne gezaehlt und nicht im ganzen Dokument: die
          // Sprecheransicht haelt daneben ein Standbild des naechsten
          // Schritts, und ein Standbild ist kein Zustand.
          federOffen: (B || document).querySelectorAll("[data-ts-feder]").length,
          fehler: FEHLER.length
        };
      },
      fehler: function () { return FEHLER.slice(); },

      // Was die Vollbilduhr zeigt, oder `null`, wenn keine laeuft.
      //
      // `remaining` sind Sekunden und darf negativ sein -- das ist die
      // Ueberzeit. `text` ist, was an der Wand steht, ohne die freigehaltene
      // Vorzeichenspalte: `2:41` oder `+1:11`. Beide kommen aus `beat`, also
      // faellt die Uhr unter `pruef.uhr()` still und derselbe Zeitpunkt gibt in
      // zwei Laeufen dieselbe Zahl.
      clock: function () {
        var u = uhrStand();
        return u && { mode: u.mode, duration: u.duration,
                      remaining: u.remaining, over: u.over, text: u.text };
      },

      // ── Eine cue-Gruppe von aussen bedienen ──────────────────────────────
      //
      // Die Ziffern einer adaptiven Gruppe liegen an der Tastatur, und ein
      // Prueflauf hat keine Hand. `goto()` allein loest sie nicht aus: es geht
      // auf einen Schritt, aber es nennt keinen Punkt, und ein nicht genannter
      // Punkt steht auf `g.aus` -- weit hinter dem letzten Schritt des Decks.
      // Eine cue-Folie meldete deshalb im Decklauf durchgehend 0/0, und was an
      // ihr neu ist, war ungeprueft. Gemessen an examples/vortragen.typ: 13
      // seiner 44 Schritte sah der Lauf gar nicht.
      //
      // Drei Griffe, und alle drei tun genau, was die Tastatur tut.
      // `ziffer(n)` ist die Zifferntaste: sie nennt den Punkt n der Gruppe auf
      // der laufenden Folie und geht auf dessen Schritt. `punkt()` ist der
      // Pfeil: er nimmt den naechsten in geschriebener Reihenfolge. Beide
      // geben zurueck, ob etwas genannt wurde -- `false` heisst, dass hier
      // keine Gruppe steht oder der Punkt schon gefallen ist, und dann bleibt
      // dem Aufrufer das gewoehnliche Weiterblaettern.
      //
      // Zuruecknehmen steht hier nicht: das ist das Zurueckblaettern, und
      // `goto()` besorgt es von selbst (`adRueck`).
      ziffer: function (n) { return adTaste(+n); },
      punkt: function () { return adPfeil(); },

      // Was die Gruppen gerade zeigen, damit ein Lauf weiss, ob er zu bedienen
      // hat und mit welcher Ziffer. `nummern` sind alle Punkte in
      // geschriebener Reihenfolge, `folge` die schon genannten in der
      // Reihenfolge, in der sie fielen, `plaetze` die Schritte innerhalb der
      // Folie, die die Gruppe zu vergeben hat.
      adaptiv: function () {
        return Object.keys(AD).map(function (key) {
          var g = AD[key];
          return {
            name: g.name, folie: g.folie,
            nummern: Object.keys(g.reihen).map(Number)
              .sort(function (a, b) { return a - b; }),
            plaetze: g.plaetze.slice(),
            folge: g.folge.slice()
          };
        });
      },

      // Pin the wall clock, or hand it back with no argument.
      // A number or nothing. Without the check `uhr("abc")` pins the clock to
      // NaN and every flipbook shows nonsense until someone calls `uhr()`.
      // Wechselt die Uhr die Art -- Wanduhr gegen festgenagelt --, faengt
      // jedes laufende Daumenkino von vorn an. Sein Startstempel steht in der
      // Zeit, die vorher galt, und in der neuen ist er eine beliebige Zahl.
      // Das Weiterstellen einer schon festgenagelten Uhr laesst ihn stehen:
      // genau daran misst ein Prueflauf, dass das Kino ueberhaupt laeuft.
      uhr: function (ms) {
        var vorher = PRUEFUHR;
        if (ms == null) { PRUEFUHR = null; }
        else {
          var n = +ms;
          if (!isFinite(n)) { throw new TypeError("typstage: uhr() takes a number of milliseconds, or nothing"); }
          PRUEFUHR = n;
        }
        if ((vorher === null) !== (PRUEFUHR === null)) {
          ticking.forEach(function (t) { t.t0 = null; t.letztes = -1; });
          uhrZeitwechsel();
        }
        return PRUEFUHR;
      },

      // Resolves once no animation is running anymore. This is what replaces
      // a fixed wait, which is either too short on a loaded machine or wasted
      // everywhere else, and either way makes a run depend on the day.
      // Resolves with "ruhig", or with "frist" if the deadline ran out while
      // something was still moving, so a run can tell the two apart instead
      // of trusting a settled screen it never saw.
      //
      // It waits for animations and for nothing else. A change that a plain
      // `setTimeout` makes later, such as the fly layer being emptied, is not
      // covered; whoever needs that has to ask at a moment that does not
      // depend on it.
      ruhig: function (frist) {
        var ende = Date.now() + (frist == null ? 4000 : frist);
        return new Promise(function (fertig) {
          (function runde() {
            var alle = document.getAnimations ? document.getAnimations() : [];
            var laeuft = alle.filter(function (a) { return a.playState === "running"; });
            if (!laeuft.length || Date.now() > ende) {
              // Two frames after the last animation, so the styles it left
              // behind have been applied before anyone measures. With a
              // timer beside them, because a hidden tab stops handing out
              // frames altogether -- measured, the promise then never
              // settled and the caller waited for ever. A deadline that only
              // covers the loop and not the way out is no deadline.
              var raus = false;
              var fertigEinmal = function (wie) {
                if (raus) return;
                raus = true;
                fertig(wie);
              };
              setTimeout(function () { fertigEinmal("keine-bilder"); }, 250);
              requestAnimationFrame(function () {
                requestAnimationFrame(function () {
                  fertigEinmal(Date.now() > ende && laeuft.length ? "frist" : "ruhig");
                });
              });
              return;
            }
            Promise.race([
              Promise.all(laeuft.map(function (a) { return a.finished; }))
                .catch(function () {}),
              new Promise(function (r) { setTimeout(r, 120); })
            ]).then(runde);
          })();
        });
      }
    }
  };
})();
