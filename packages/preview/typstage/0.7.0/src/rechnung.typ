// Rechnen und Zeichnen der Klassenwerte: aus den Einträgen einer Sammlung wird
// eine Liste einfacher Zeichen (Linien, Rechtecke, Punkte, Texte in pt).
//
// Dieselben Regeln stehen in der Laufzeit, Abschnitt „Rechnung“: Papier rechnet
// hier, der Browser dort, und beide müssen dieselbe Liste herausbekommen. Wer
// eine Regel ändert, ändert beide; `pruefe-rechnung.js` vergleicht sie.
//
// Die Gleichheit bis aufs letzte Bit hängt an drei Verboten: keine Potenz und
// kein Logarithmus (Zehnerpotenzen stehen in der Tabelle), kein `calc.round`
// auf Messwerte, und jede Summe als Schleife in der Reihenfolge der Einträge.
//
// Diese Datei importiert nichts.

#let zehn = (0.000001, 0.00001, 0.0001, 0.001, 0.01, 0.1, 1.0, 10.0, 100.0,
             1000.0, 10000.0, 100000.0, 1000000.0, 10000000.0, 100000000.0,
             1000000000.0, 10000000000.0, 100000000000.0, 1000000000000.0)

#let zahl-muster = regex("^[+\-−]?[0-9]{1,9}([.,][0-9]{1,6})?$")

/// Eine Eingabe als Zahl, `none`, wenn es keine ist.
#let zahl(roh) = {
  if type(roh) != str { return none }
  let s = roh.trim()
  if s.match(zahl-muster) == none { none } else {
    float(s.replace(",", ".").replace("−", "-").replace("+", ""))
  }
}

/// Feste Nachkommastellen, kaufmännisch gerundet, mit echtem Minus, nie „−0“.
#let fest(x, d, k) = {
  let n = calc.floor(calc.abs(x) * zehn.at(6 + d) + 0.5)
  let s = str(int(n))
  while s.len() <= d { s = "0" + s }
  let t = if d == 0 { s } else { s.slice(0, s.len() - d) + k + s.slice(s.len() - d) }
  if x < 0 and n > 0 { "−" + t } else { t }
}

/// Drei gültige Stellen, höchstens sechs Nachkommastellen; was darunter liegt,
/// ist „0“.
#let drei(x, k) = {
  let a = calc.abs(x)
  if a < 0.0000005 { return "0" }
  let n = -4
  for i in range(-4, 13) { if a >= zehn.at(6 + i) { n = i } }
  fest(x, calc.min(6, calc.max(0, 2 - n)), k)
}

/// Ein Maß auf drei Stellen, damit beide Listen Zeichen für Zeichen gleichen.
#let maß(x) = {
  let a = calc.abs(x) * 1000.0
  let n = calc.floor(a)
  let m = if a - n >= 0.5 { n + 1 } else { n }
  (if x < 0 { -m } else { m }) / 1000.0
}

/// Die kleinste Teilung 1, 2 oder 5 mal Zehnerpotenz, die von `lo` bis `hi`
/// mit höchstens fünf Schritten auskommt. `a` und `b` sind die äußeren Vielfachen.
#let skala(lo, hi) = {
  let roh = (hi - lo) / 5.0
  for k in range(-6, 13) {
    for m in (1.0, 2.0, 5.0) {
      let st = m * zehn.at(6 + k)
      if st >= roh * 0.999999 {
        return (k: k, st: st, a: calc.floor(lo / st + 0.000001),
                b: calc.ceil(hi / st - 0.000001))
      }
    }
  }
  none
}

/// Dieselbe Teilung, für ganze Zahlen aber nie feiner als eins.
#let teilung(lo, hi, ganz) = {
  let s = skala(lo, hi)
  if ganz and s.k < 0 and hi - lo >= 1.0 {
    (k: 0, st: 1.0, a: calc.floor(lo + 0.000001), b: calc.ceil(hi - 0.000001))
  } else { s }
}

/// Die Ausgleichsgerade `y = m·x + b` durch Paare `(x, y)`, oder `none`.
#let ausgleich(p, art) = {
  if art == "proportional" {
    let (a, b) = (0.0, 0.0)
    for q in p { a += q.at(0) * q.at(1); b += q.at(0) * q.at(0) }
    if b == 0.0 { none } else { (m: a / b, b: 0.0) }
  } else {
    // Lauter gleiche x: Die Summe unten ist dann nicht null, sondern Rundungsrest.
    if p.all(q => q.at(0) == p.first().at(0)) { return none }
    let (sx, sy) = (0.0, 0.0)
    for q in p { sx += q.at(0); sy += q.at(1) }
    let mx = sx / p.len()
    let my = sy / p.len()
    let (a, b) = (0.0, 0.0)
    for q in p { let d = q.at(0) - mx; a += d * (q.at(1) - my); b += d * d }
    if b == 0.0 { none } else { let m = a / b; (m: m, b: my - m * mx) }
  }
}

// ── Einträge ────────────────────────────────────────────────────────────────

/// Die Einträge einer Sammlung, geordnet und eingeordnet: `z` die Zahlen je
/// Feld, `i` der Platz der Gruppe, `voll` alle Felder da, `aus` ausgeblendet,
/// `sicht` heute dabei und innerhalb von `ansicht.bis`.
///
/// Eine Gruppe, die es im Deck nicht gibt, fehlt hier ganz. Ebenso, was aus
/// einer Zeit mit `multiple: true` übrig ist, wenn jede Gruppe nur noch einen
/// Eintrag hat: Zwei Zeilen lägen sonst übereinander.
#let eintraege(def, s) = {
  let nz(x, sonst) = if x == none { sonst } else { x }
  let g = def.g
  let alle = if g == none { 0 } else { g.len() }
  let heute = if def.gz == none { alle } else { calc.min(alle, nz(s.at("heute", default: none), alle)) }
  let bis = nz(nz(s.at("ansicht", default: none), (:)).at("bis", default: none), -1)
  nz(s.at("eintraege", default: none), (:)).pairs()
    .filter(((_, e)) => e.at("weg", default: false) != true)
    .map(((id, e)) => (id: id, nr: nz(e.at("nr", default: none), 0), e: e))
    .sorted(key: x => (x.nr, x.id))
    .map(x => {
      let name = x.e.at("g", default: none)
      let i = if g == none or name == none { none } else { g.position(n => n == name) }
      let roh = nz(x.e.at("roh", default: none), (:))
      let z = def.f.map(f => zahl(roh.at(f.n, default: none)))
      (id: x.id, name: name, i: i, z: z,
       roh: def.f.map(f => roh.at(f.n, default: none)),
       voll: z.all(v => v != none),
       aus: x.e.at("st", default: "ok") == "aus",
       heute: i == none or i < heute,
       sicht: (i == none or i < heute) and (bis < 0 or i != none and i < bis))
    })
    .filter(x => if def.m { g == none or x.i != none or x.name == none }
      else { if g == none { x.id == "e" } else { x.i != none and x.id == "g:" + x.name } })
}

/// Was in Summen, Balken und Gerade eingeht.
#let gueltig(e) = e.voll and not e.aus and e.sicht

// ── Zeichenliste ────────────────────────────────────────────────────────────

#let einsetzen(wort, n) = wort.replace("{}", str(n))

/// Die Zeichen einer Tabelle (`art` „tab“), eines Balkendiagramms („balken“)
/// oder einer Punktwolke („punkte“). `def` beschreibt die Sammlung, `geo` die
/// Maße, `s` ist ihr Stand. Alle drei haben die Form aus `da-def`, `da-geo` und
/// dem Klassendokument.
///
/// Mit `papier: true` steht nur da, was die Klasse sehen durfte: Verdecktes
/// bleibt leer, ohne Haken und ohne „5 von 6“.
#let zeichenliste(art, def, geo, s, papier) = {
  let nz(x, sonst) = if x == none { sonst } else { x }
  let zeig = s.at("gezeigt", default: false) == true
  let s = if papier and not zeig { (:) } else { s }
  let ansicht = nz(s.at("ansicht", default: none), (:))
  let alle = eintraege(def, s)
  let gut = alle.filter(gueltig)
  let g = geo.g
  let L = ()

  if art == "tab" {
    let text(r) = r.trim().replace(",", def.k).replace(".", def.k).replace("-", "−").replace("+", "")
    let summen = if geo.summe and zeig and gut.len() > 0 {
      range(def.f.len()).map(j => {
        let a = 0.0
        for e in gut { a += e.z.at(j) }
        fest(a, 0, def.k)
      })
    } else { () }
    // Alle Zahlen gleich groß, und so, dass die längste in ihre Spalte passt.
    let lang = 1
    for t in summen { lang = calc.max(lang, t.clusters().len()) }
    if zeig {
      for e in alle {
        if e.sicht and not e.aus {
          for (j, r) in e.roh.enumerate() {
            if e.z.at(j) != none { lang = calc.max(lang, text(r).clusters().len()) }
          }
        }
      }
    }
    let zg = maß(calc.min(g, (geo.w - geo.x0) / def.f.len() / (lang * 0.57 + 0.35)))
    // Eine Zeile mit Werten: Zahlen (blass, solange welche fehlen und sie nicht zählt), Striche oder verdeckt je Zelle ein Haken.
    let zeile(e, y, gr) = {
      let gr = calc.min(gr, zg)
      if zeig and e.sicht {
        for (j, r) in e.roh.enumerate() {
          if e.z.at(j) == none { continue }
          let x = geo.sx.at(j)
          if e.aus { (("t", x, y, "end", "–", "leise", gr),) } else { (("t", x, y, "end", text(r), if e.voll { "wert" } else { "leise" }, gr),) }
        }
      } else if not papier and e.voll and not e.aus and e.heute {
        for x in geo.sx { (("h", maß(x - 0.35 * gr), y, maß(0.7 * gr)),) }
      }
    }
    if def.m {
      let n = alle.len()
      let hoch = geo.zeilen * geo.zeile
      let platz = calc.floor(geo.zeilen / 0.6 + 0.000001)
      let k = calc.min(platz, calc.max(geo.zeilen, n))
      let z = hoch / k
      let gr = maß(g * calc.min(1.0, z / geo.zeile))
      let erste = if n > platz { n - platz + 1 } else { 0 }
      for i in range(k) {
        let y = maß(geo.kopf + (i + 0.5) * z)
        L.push(("l", 0.0, maß(geo.kopf + (i + 1) * z), geo.w, maß(geo.kopf + (i + 1) * z), "gitter"))
        if erste > 0 and i == 0 {
          L.push(("t", geo.nx, y, "start", einsetzen(def.w.aelter, erste), "leise", gr))
          continue
        }
        let nr = erste + i - (if erste > 0 { 1 } else { 0 })
        let e = alle.at(nr, default: none)
        let vorn = if def.g == none { str(nr + 1) }
          else if e == none or e.i == none { "" }
          else if def.gz != none { einsetzen(def.w.gruppe, e.name) } else { e.name }
        if vorn != "" { L.push(("t", geo.nx, y, "start", vorn, "leise", gr)) }
        if e != none { L += zeile(e, y, gr) }
      }
    } else {
      for e in alle {
        L += zeile(e, maß(geo.kopf + (nz(e.i, 0) + 0.5) * geo.zeile), g)
      }
    }
    for (j, t) in summen.enumerate() {
      L.push(("t", geo.sx.at(j), maß(geo.kopf + (geo.zeilen + 0.5) * geo.zeile), "end", t, "summe", zg))
    }
    return L
  }

  // Diagramme.
  let (x0, y0, x1, y1) = (geo.x0, geo.y0, geo.x1, geo.y1)
  let klein = g * 0.8
  // So groß, wie `n` Zeichen in `b` Punkte passen; eine Ziffer ist 0,56 breit.
  let passend(gr, t, b) = maß(calc.min(gr, calc.max(gr * 0.5, b / (t.clusters().len() * 0.56))))
  // Die Teilstriche einer Achse: (Wert, Text). Bei fester Achse nur die darin.
  let striche(sk, lo, hi, fest-achse) = {
    let von = if fest-achse { calc.ceil(lo / sk.st - 0.000001) } else { sk.a }
    let bis = if fest-achse { calc.floor(hi / sk.st + 0.000001) } else { sk.b }
    range(von, bis + 1).map(i => (i * sk.st, if i == 0 { "0" } else {
      fest(i * sk.st, calc.min(6, calc.max(0, -sk.k)), def.k)
    }))
  }
  let aus = alle.filter(e => e.aus and e.voll and e.sicht).len()
  // Unter der Punktwolke steht der Achsentitel in derselben Zeile; das
  // Ausgeblendete rückt dort nach oben rechts.
  let n-zeile(n) = {
    let t = "n = " + fest(n, 0, def.k)
    let u = einsetzen(def.w.aus, aus)
    if aus == 0 { (("t", x0, geo.yn, "start", t, "leise", maß(klein)),) }
    else if art == "balken" { (("t", x0, geo.yn, "start", t + " (" + u + ")", "leise", maß(klein)),) }
    else { (("t", x0, geo.yn, "start", t, "leise", maß(klein)),
            ("t", x1, maß(0.5 * g), "end", u, "leise", passend(klein, u, 6.4 * g))) }
  }
  // Verdeckt: wie viele schon da sind, nie was.
  let verdeckt() = {
    let da = alle.filter(e => e.voll and not e.aus and e.heute).len()
    let (mx, my) = (maß((x0 + x1) / 2.0), maß((y0 + y1) / 2.0))
    if da == 0 { () } else {
      let t = if def.g == none and not def.m { def.w.da } else if def.m { if da == 1 { def.w.wert } else { einsetzen(def.w.werte, da) } } else {
        let von = if def.gz == none { def.g.len() } else {
          calc.min(def.g.len(), nz(s.at("heute", default: none), def.g.len()))
        }
        def.w.von.replace("{}", str(da), count: 1).replace("{}", str(von), count: 1)
      }
      (("t", mx, my, "middle", t, "stand", maß(g * 1.1)),)
    }
  }

  if art == "balken" {
    let anteil = nz(ansicht.at("prozent", default: none), geo.prozent)
    let achse = if anteil == geo.prozent { geo.achse }
    let summen = def.f.enumerate().map(((j, _)) => {
      let a = 0.0
      for e in gut { a += e.z.at(j) }
      a
    })
    let n = 0.0
    for v in summen { n += v }
    let kleinste = calc.min(..summen)
    let da = zeig and gut.len() > 0 and (not anteil or (n > 0.0 and kleinste >= 0.0))
    let werte = if da and anteil { summen.map(v => v / n * 100.0) } else { summen }
    let bezug = if geo.bezug == none { none }
      else if anteil { geo.bezug * 100.0 } else if da { geo.bezug * n }
    let (lo, hi, sk) = (0.0, 1.0, none)
    let ganz = not anteil and def.f.all(f => f.ganz)
    if achse != none {
      (lo, hi) = achse
      sk = teilung(lo, hi, ganz)
    } else if da {
      let mit = if bezug == none { werte } else { werte + (bezug,) }
      lo = calc.min(0.0, ..mit) * 1.1
      hi = calc.max(0.0, ..mit) * 1.1
      if lo == hi { hi = 1.0 }
      if anteil { hi = calc.min(hi, 100.0) }
      sk = teilung(lo, hi, ganz)
      (lo, hi) = (sk.a * sk.st, sk.b * sk.st)
    }
    let Y(v) = y1 - (y1 - y0) * (v - lo) / (hi - lo)
    if sk == none {
      for i in range(6) {
        let y = maß(y1 - (y1 - y0) * i / 5.0)
        L.push(("l", x0, y, x1, y, "gitter"))
      }
    } else {
      for (v, t) in striche(sk, lo, hi, achse != none) {
        let t = if anteil { t + "\u{a0}%" } else { t }
        L.push(("l", x0, maß(Y(v)), x1, maß(Y(v)), "gitter"))
        L.push(("t", maß(x0 - 6.0), maß(Y(v)), "end", t, "achse", passend(klein, t, x0 - 6.0)))
      }
    }
    let null = calc.min(hi, calc.max(lo, 0.0))
    let b = (x1 - x0) / summen.len()
    // Die Bezugslinie. Eine Zahl, durch die sie ginge, rückt über sie hinaus.
    let by = if bezug != none and sk != none and bezug >= lo and bezug <= hi { maß(Y(bezug)) }
    if da {
      for (i, v) in werte.enumerate() {
        let x = maß(x0 + b * (i + 0.18))
        let w = calc.min(hi, calc.max(lo, v))
        let (oben, unten) = (Y(calc.max(w, null)), Y(calc.min(w, null)))
        if unten - oben > 0.0 { L.push(("r", x, maß(oben), maß(b * 0.64), maß(unten - oben))) }
        let t = if anteil { fest(v, if werte.len() > 8 { 0 } else { 1 }, def.k) }
          else if def.f.at(i).ganz { fest(v, 0, def.k) } else { drei(v, def.k) }
        let gr = passend(g, t, b)
        let mitte = maß(x0 + b * (i + 0.5))
        // Ragt der Wert über die feste Achse, endet der Balken dort mit einem
        // Pfeil; die Zahl darüber nennt den wahren Wert.
        if achse != none {
          if v > hi { L.push(("a", mitte, y0, "o")) } else if v < lo { L.push(("a", mitte, y1, "u")) }
        }
        let ty = if v < 0.0 { unten + gr * 0.75 } else { oben - gr * 0.75 }
        if by != none and calc.abs(by - ty) < gr * 0.6 {
          ty = if v < 0.0 { by + gr * 0.6 } else { by - gr * 0.6 }
        }
        L.push(("t", mitte, maß(ty), "middle", t, "wert", gr))
      }
    }
    if by != none { L.push(("l", x0, by, x1, by, "bezug")) }
    L.push(("l", x0, maß(Y(null)), x1, maß(Y(null)), "achse"))
    if da { L += n-zeile(if def.f.all(f => f.zaehl) { n } else { gut.len() }) }
    else if not papier and not zeig { L += verdeckt() }
    return L
  }

  // Punktwolke.
  let p = if zeig { gut.map(e => (e.z.at(geo.x), e.z.at(geo.y))) } else { () }
  let bereich(achse, werte, ganz) = {
    if achse != none {
      let (lo, hi) = achse
      return (lo: lo, hi: hi, sk: teilung(lo, hi, ganz), fest: true)
    }
    if werte.len() == 0 { return (lo: 0.0, hi: 1.0, sk: none, fest: false) }
    let lo = calc.min(..werte)
    let hi = calc.max(..werte)
    // Die Null gehört dazu, wenn die Gerade durch sie geht oder die Werte nah
    // genug an ihr liegen.
    let nah = geo.fit == "proportional"
    if lo >= 0.0 and (nah or lo <= hi / 2.0) { lo = 0.0 }
    if hi <= 0.0 and (nah or hi >= lo / 2.0) { hi = 0.0 }
    if lo == hi { if lo > 0.0 { lo = 0.0 } else if lo < 0.0 { hi = 0.0 } else { hi = 1.0 } }
    let sk = teilung(lo, hi, ganz)
    (lo: sk.a * sk.st, hi: sk.b * sk.st, sk: sk, fest: false)
  }
  let ax = bereich(geo.ax, p.map(q => q.at(0)), def.f.at(geo.x).ganz)
  let ay = bereich(geo.ay, p.map(q => q.at(1)), def.f.at(geo.y).ganz)
  let X(v) = x0 + (x1 - x0) * (v - ax.lo) / (ax.hi - ax.lo)
  let Y(v) = y1 - (y1 - y0) * (v - ay.lo) / (ay.hi - ay.lo)
  if ax.sk == none {
    for i in range(6) { let x = maß(x0 + (x1 - x0) * i / 5.0); L.push(("l", x, y0, x, y1, "gitter")) }
  } else {
    let alle = striche(ax.sk, ax.lo, ax.hi, ax.fest)
    let b = (x1 - x0) / calc.max(1, alle.len())
    for (v, t) in alle {
      L.push(("l", maß(X(v)), y0, maß(X(v)), y1, "gitter"))
      L.push(("t", maß(X(v)), geo.yt, "middle", t, "achse", passend(klein, t, b)))
    }
  }
  if ay.sk == none {
    for i in range(6) { let y = maß(y1 - (y1 - y0) * i / 5.0); L.push(("l", x0, y, x1, y, "gitter")) }
  } else {
    for (v, t) in striche(ay.sk, ay.lo, ay.hi, ay.fest) {
      L.push(("l", x0, maß(Y(v)), x1, maß(Y(v)), "gitter"))
      L.push(("t", maß(x0 - 6.0), maß(Y(v)), "end", t, "achse", passend(klein, t, x0 - 6.0)))
    }
  }
  let ox = maß(X(calc.min(ax.hi, calc.max(ax.lo, 0.0))))
  let oy = maß(Y(calc.min(ay.hi, calc.max(ay.lo, 0.0))))
  L.push(("l", ox, y0, ox, y1, "achse"))
  L.push(("l", x0, oy, x1, oy, "achse"))
  let gerade = if ansicht.at("gerade", default: false) == true and geo.fit != none and p.len() > 0 {
    ausgleich(p, geo.fit)
  }
  if gerade != none {
    let (m, b) = (gerade.m, gerade.b)
    // Am Zeichenfeld abgeschnitten.
    let (xs, xe) = (ax.lo, ax.hi)
    if m > 0.0 { xs = calc.max(xs, (ay.lo - b) / m); xe = calc.min(xe, (ay.hi - b) / m) }
    else if m < 0.0 { xs = calc.max(xs, (ay.hi - b) / m); xe = calc.min(xe, (ay.lo - b) / m) }
    if xs < xe and (m != 0.0 or b >= ay.lo and b <= ay.hi) {
      L.push(("l", maß(X(xs)), maß(Y(m * xs + b)), maß(X(xe)), maß(Y(m * xe + b)), "gerade"))
    }
  }
  for (x, y) in p {
    // Nur eine feste Achse lässt etwas draußen; sonst wäre es Rundung.
    let fern = if ax.fest and x < ax.lo { "l" } else if ax.fest and x > ax.hi { "r" }
      else if ay.fest and y > ay.hi { "o" } else if ay.fest and y < ay.lo { "u" }
    let px = maß(X(calc.min(ax.hi, calc.max(ax.lo, x))))
    let py = maß(Y(calc.min(ay.hi, calc.max(ay.lo, y))))
    L.push(if fern == none { ("p", px, py) } else { ("a", px, py, fern) })
  }
  if gerade != none {
    let (m, b) = (gerade.m, gerade.b)
    // Ein langer Name sprengt die Gleichung; dann steht der Schlüssel des Feldes.
    let kurz(f) = if f.l.clusters().len() <= 3 or f.l.clusters().len() <= f.n.clusters().len() { f.l } else { f.n }
    let (mt, bt) = (drei(m, def.k), drei(calc.abs(b), def.k))
    let t = kurz(def.f.at(geo.y)) + " = " + (if mt == "0" { drei(b, def.k) } else {
      mt + " · " + kurz(def.f.at(geo.x)) + (if bt == "0" { "" } else { (if b > 0.0 { " + " } else { " − " }) + bt })
    })
    let gr = passend(g, t, x1 - x0 - 12.0)
    // Oben auf der Seite, die die Gerade frei lässt. Ist sie so steil, dass sie
    // auch dort hindurchgeht, unten gegenüber.
    let breit = t.clusters().len() * gr * 0.6 + 12.0
    let v = ay.hi - (ay.hi - ay.lo) * 1.8 * g / (y1 - y0)
    let quer = m != 0.0 and (if m > 0.0 { X((v - b) / m) < x0 + breit } else { X((v - b) / m) > x1 - breit })
    let y = maß(if quer { y1 - g } else { y0 + g })
    L.push(if (m < 0.0) != quer { ("t", maß(x1 - 6.0), y, "end", t, "gleichung", gr) }
           else { ("t", maß(x0 + 6.0), y, "start", t, "gleichung", gr) })
  }
  if p.len() > 0 { L += n-zeile(p.len()) } else if not papier and not zeig { L += verdeckt() }
  L
}
