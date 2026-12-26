// Laufzeit von `model()`. Steht woertlich im `srcdoc` des Rahmens und bekommt
// die Schritte ueber die Bruecke: {typstage:1, reset, jobs:[{s:{…}}]}.
//
// `src/model.typ` setzt davor: FORMEN, DATEN, START, KAMERA, HOEHE, SCHILDER,
// SCHLUESSEL, GRUND, TINTE, SCHRIFT, SAUMBREITE, KLICK und BEWEGUNG, die
// Funktion des Decks, die das Modell bewegt.
//
// Gezeichnet wird auf zwei Leinwaende, unten Ansicht 1, oben Ansicht 0. Ein
// SVG war der erste Weg und in Safari der falsche: ein paar hundert Formen
// baute es bei jedem Folienwechsel und zu Beginn jeder Ueberblendung neu auf.
// Gemessen in Safari 27 an fuenfzehn Folien: 90 bis 390 ms Stillstand je
// Wechsel und 65 bis 95 Bilder je Sekunde als SVG, kein Stillstand und 100
// als Leinwand.
(function () {
"use strict";
var NS = "http://www.w3.org/2000/svg", TAU = Math.PI * 2;
var sin = Math.sin, cos = Math.cos, min = Math.min, max = Math.max, abs = Math.abs;
function neu(n, a, e) {
  var x = document.createElementNS(NS, n);
  for (var k in a) x.setAttribute(k, a[k]);
  if (e) e.appendChild(x);
  return x;
}
function klemm(x, a, b) { return min(b, max(a, x)); }
function weich(p) { p = klemm(p, 0, 1); return p * p * (3 - 2 * p); }
function kopie(o) { return JSON.parse(JSON.stringify(o)); }
var RUHIG = false;
try { RUHIG = matchMedia("(prefers-reduced-motion: reduce)").matches; } catch (e) {}

// ── Aufbau ────────────────────────────────────────────────────────────────
function leinwand() {
  var c = document.body.appendChild(document.createElement("canvas"));
  return { el: c, x: c.getContext("2d") };
}
var unten = leinwand(), oben = leinwand();
// Darueber ein kleines SVG fuer den Saum und die Schilder.
var svg = neu("svg", {}, document.body), defs = neu("defs", {}, svg);
var saum = neu("g", { "pointer-events": "none" }, svg), tafel = neu("g", {}, svg);

// Eine Huelle fasst Formen zusammen: m = Matrix oder null, o = Deckkraft,
// k = Kinder, a = Ansicht.
function huelle(ziel, a) { var h = { m: null, o: 1, k: [], a: a }; ziel.k.push(h); return h; }
var ansicht = [huelle({ k: [] }, 0), huelle({ k: [] }, 1)];

// Verlaeufe gelten im Einheitsquadrat der Form, wie Typst sie rechnet.
var laeufe = {}, muster = document.createElement("canvas").getContext("2d");
function farbe(f) {
  if (f == null || typeof f === "string") return f;
  var k = JSON.stringify(f);
  if (!laeufe[k]) {
    var v;
    if (f.w != null) {
      // Winkel wie in Typst: 0 Grad nach rechts, 90 Grad nach unten.
      var c = cos(f.w * TAU / 360), s = sin(f.w * TAU / 360), l = (abs(c) + abs(s)) / 2;
      v = muster.createLinearGradient(.5 - c * l, .5 - s * l, .5 + c * l, .5 + s * l);
    } else v = muster.createRadialGradient(f.m[0], f.m[1], 0, f.m[0], f.m[1], f.r);
    f.z.forEach(function (z) { v.addColorStop(z[0], z[1]); });
    laeufe[k] = v;
  }
  return laeufe[k];
}

// Eine Form stellen. `vl`: gefuellt mit Verlauf, dann liegt ein zweiter Pfad
// im Einheitsquadrat, und das Zeichnen streckt ihn.
function lege(e, p) {
  var dx = e.d ? e.d[0] : 0, dy = e.d ? e.d[1] : 0, i, n = p.length, x, y;
  e.p = p;
  if (e.st || !e.vl) {
    var q = new Path2D();
    for (i = 0; i < n; i += 2) {
      x = p[i] + dx; y = -(p[i + 1] + dy);
      if (i) q.lineTo(x, y); else q.moveTo(x, y);
    }
    if (e.zu) q.closePath();
    e.pfad = q;
  }
  if (e.vl) {
    var l = 1e9, o = 1e9, r = -1e9, u = -1e9;
    for (i = 0; i < n; i += 2) {
      l = min(l, p[i]); r = max(r, p[i]); o = min(o, -p[i + 1]); u = max(u, -p[i + 1]);
    }
    var b = r - l, h = u - o;
    if (b < 1e-6 || h < 1e-6) { e.kasten = null; return; }
    var v = new Path2D();
    for (i = 0; i < n; i += 2) {
      x = (p[i] - l) / b; y = (-p[i + 1] - o) / h;
      if (i) v.lineTo(x, y); else v.moveTo(x, y);
    }
    v.closePath(); e.einheit = v; e.kasten = [b, h, l + dx, o - dy];
  }
}

// G[name] = { h: Huellen, f: Formen }. Formen gleichen Namens, die im Quelltext
// aufeinander folgen, teilen sich eine Huelle; dazwischen Gezeichnetes bleibt
// dazwischen liegen.
var G = {};
function gruppe(n) { return G[n] || (G[n] = { h: [], f: [] }); }
[0, 1].forEach(function (a) {
  var h = null, name = null, dach = null, hof = ansicht[a];
  FORMEN.forEach(function (t) {
    var liste = t.b.filter(function (b) { return b.a == null || b.a === a; });
    if (!liste.length) return;
    if (t.o !== dach) {
      dach = t.o; hof = ansicht[a]; h = null;
      if (dach) { hof = huelle(ansicht[a], a); gruppe(dach).h.push(hof); }
    }
    if (t.g !== name || !h) {
      h = huelle(hof, a); name = t.g;
      if (name) gruppe(name).h.push(h);
    }
    liste.forEach(function (b) {
      if (b.t != null) { h.k.push({ text: b.t, x: t.p[0], y: -t.p[1], gr: b.gr, fl: b.f }); return; }
      var e = { zu: t.z, d: b.d, fl: farbe(b.f), vl: b.f != null && typeof b.f !== "string",
                st: b.s ? b.s[0] : null, w: b.s ? b.s[1] : 0 };
      lege(e, t.p); h.k.push(e);
      if (name) G[name].f.push(e);
    });
  });
});
var ZWEI = ansicht[1].k.length > 0
  && FORMEN.some(function (t) { return t.b.some(function (b) { return b.a != null; }); });

// ── Zeichnen ──────────────────────────────────────────────────────────────
// Eine durchscheinende Gruppe aus mehreren Formen wird erst fuer sich
// gezeichnet und dann als Ganzes aufgelegt, sonst schienen ihre Formen
// durcheinander hindurch.
var ablage = document.createElement("canvas").getContext("2d");
function viele(h) {
  if (h.n == null) h.n = h.k.reduce(function (s, e) { return s + (e.k ? viele(e) : 1); }, 0);
  return h.n;
}
function zeichne(x, h, alpha) {
  if (h.o < .004) return;
  var a = alpha * h.o;
  if (h.o < .996 && viele(h) > 2 && x !== ablage) {
    var c = ablage.canvas, g = x.canvas;
    if (c.width !== g.width || c.height !== g.height) { c.width = g.width; c.height = g.height; }
    else { ablage.setTransform(1, 0, 0, 1, 0, 0); ablage.clearRect(0, 0, c.width, c.height); }
    ablage.setTransform(x.getTransform()); ablage.lineCap = ablage.lineJoin = "round";
    var o = h.o; h.o = 1; zeichne(ablage, h, 1); h.o = o;
    x.save(); x.setTransform(1, 0, 0, 1, 0, 0); x.globalAlpha = a; x.drawImage(c, 0, 0); x.restore();
    return;
  }
  if (h.m) { x.save(); x.transform(h.m[0], h.m[1], h.m[2], h.m[3], h.m[4], h.m[5]); }
  for (var i = 0; i < h.k.length; i++) {
    var e = h.k[i];
    if (e.k) { zeichne(x, e, a); continue; }
    x.globalAlpha = a;
    if (e.text != null) {
      // In hundert Einheiten gesetzt und verkleinert: Safari rundet kleine
      // Schriftgrade.
      x.save(); x.scale(e.gr / 100, e.gr / 100);
      x.fillStyle = e.fl; x.font = "600 100px " + SCHRIFT; x.textAlign = "center";
      x.fillText(e.text, e.x * 100 / e.gr, e.y * 100 / e.gr + 35); x.restore(); continue;
    }
    if (e.vl) {
      if (e.kasten) {
        x.save(); x.transform(e.kasten[0], 0, 0, e.kasten[1], e.kasten[2], e.kasten[3]);
        x.fillStyle = e.fl; x.fill(e.einheit); x.restore();
      }
    } else if (e.fl) { x.fillStyle = e.fl; x.fill(e.pfad); }
    if (e.st) {
      x.strokeStyle = e.st; x.lineWidth = e.w;
      if (e.art) { x.setLineDash(e.art); x.lineDashOffset = e.versatz; }
      x.stroke(e.pfad);
      if (e.art) x.setLineDash([]);
    }
  }
  if (h.m) x.restore();
}
// Leinwaende in echten Bildschirmpunkten: typstage streckt den Rahmen mit
// `transform`, sein Innenmass bleibt in Folienpunkten. Gedeckelt bei sieben
// Millionen Punkten je Leinwand.
var B = 1, H = 1, punkte = 1;
function feinheit() {
  var k = 1;
  try { k = frameElement.getBoundingClientRect().width / B || 1; } catch (e) {}
  punkte = max(.5, min(k * (devicePixelRatio || 1), Math.sqrt(7e6 / (B * H))));
}
function blatt(l, h, da, fx, fy, q) {
  var s = da ? "" : "none";
  if (l.el.style.display !== s) l.el.style.display = s;
  if (!da) return;
  var b = Math.round(B * punkte), v = Math.round(H * punkte), x = l.x;
  if (l.el.width !== b || l.el.height !== v) { l.el.width = b; l.el.height = v; }
  else { x.setTransform(1, 0, 0, 1, 0, 0); x.clearRect(0, 0, b, v); }
  x.setTransform(q * punkte, 0, 0, q * punkte, fx * punkte, fy * punkte);
  x.lineCap = x.lineJoin = "round";
  zeichne(x, h, 1);
}

// ── Was `motion` in die Hand bekommt ──────────────────────────────────────
// Masse und Winkel wie in der Zeichnung: y nach oben, Winkel im Bogenmass und
// gegen den Uhrzeigersinn. Matrizen [a, b, c, d, e, f] wie ueberall im Web.
function mal(p, q) {
  return [p[0] * q[0] + p[2] * q[1], p[1] * q[0] + p[3] * q[1],
          p[0] * q[2] + p[2] * q[3], p[1] * q[2] + p[3] * q[3],
          p[0] * q[4] + p[2] * q[5] + p[4], p[1] * q[4] + p[3] * q[5] + p[5]];
}
var GEKLAGT = {};
function finde(n) {
  if (G[n]) return G[n];
  if (!GEKLAGT[n]) { GEKLAGT[n] = 1; console.warn("typstage: model has no group named \"" + n + "\"."); }
  return null;
}
var m = {
  run: {}, time: 0, data: DATEN, state: null, reduced: RUHIG,
  has: function (n) { return !!G[n]; },
  // Matrizen
  shift: function (x, y) { return [1, 0, 0, 1, x, y]; },
  scale: function (x, y) { return [x, 0, 0, y == null ? x : y, 0, 0]; },
  skew: function (a) { return [1, 0, Math.tan(a), 1, 0, 0]; },
  rotate: function (a, x, y) {
    var c = cos(a), s = sin(a); x = x || 0; y = y || 0;
    return [c, s, -s, c, x - c * x + s * y, y - s * x - c * y];
  },
  // Gruppen
  place: function (n) {
    var g = finde(n); if (!g) return;
    var t = arguments[1]; for (var i = 2; i < arguments.length; i++) t = mal(t, arguments[i]);
    if (t) t = [t[0], -t[1], -t[2], t[3], t[4], -t[5]];
    g.h.forEach(function (h) { h.m = t || null; });
  },
  move: function (n, x, y) { m.place(n, m.shift(x, y)); },
  turn: function (n, a, x, y) { m.place(n, m.rotate(a, x, y)); },
  fade: function (n, o, a) {
    var g = finde(n);
    if (g) g.h.forEach(function (h) { if (a == null || h.a === a) h.o = klemm(o, 0, 1); });
  },
  outline: function (n, p) { var g = finde(n); if (g) g.f.forEach(function (e) { lege(e, p); }); },
  dash: function (n, art, versatz) {
    var g = finde(n); if (g) g.f.forEach(function (e) { e.art = art; e.versatz = versatz || 0; });
  },
  points: function (n) { var g = finde(n); return g && g.f.length ? g.f[0].p.slice() : []; },
  length: function (n) {
    var g = finde(n); if (!g || !g.f.length) return 0;
    var e = g.f[0], p = e.p, l = 0;
    for (var i = 0; i < p.length - (e.zu ? 0 : 2); i += 2)
      l += Math.hypot(p[(i + 2) % p.length] - p[i], p[(i + 3) % p.length] - p[i + 1]);
    return l;
  },
  // Ein Schild zeigt auf ein bewegtes Teil.
  aim: function (n, x, y) { ZIEL[n] = [x, y]; },
  clamp: klemm, ease: weich
};

// ── Zustand ───────────────────────────────────────────────────────────────
var EIGEN = { camera: 1, view: 1, visible: 1 };   // was das Paket selbst versteht
var Z, hand = null;        // Soll aus den Schritten; hand = angeklickte Ansicht
var kam, sicht, fahrt;     // Ist
var nutz = HOEHE;          // genutzte Hoehe, darunter bleibt der Rahmen leer
var ZIEL = {};
var modell = {};
// Ein Fehler in `motion` haelt nicht das Bild an: gemeldet wird er einmal, und
// nur der eine Haken faellt aus. Kamera und Ansichten laufen weiter.
function tut(n, a, b) {
  if (typeof modell[n] !== "function") return;
  try { modell[n](a, b); }
  catch (e) { modell[n] = null; console.error("typstage: `" + n + "` of a model failed and is switched off: " + (e && e.stack || e)); }
}
function gleich(a, b) { return JSON.stringify(a) === JSON.stringify(b); }
function eigenes(z) { var r = {}; for (var k in z) if (!EIGEN[k]) r[k] = z[k]; return r; }
function setze(ziel, sofort) {
  var alt = Z, vor = sofort && kam ? uebernahme() : null;
  Z = ziel; m.state = Z; hand = null;
  if (vor) {
    // Dasselbe Modell stand eben noch auf der Nachbarfolie: genau dort weiter.
    kam = vor.kam; nutz = vor.nutz; sicht = vor.sicht; m.run = vor.run; m.time = vor.zeit;
    S.forEach(function (e) { e.o = 0; });
    neueFahrt(Z.view, .22);
    if (nutz > HOEHE + 1) platzLassen();
    if (!gleich(vor.z, eigenes(Z))) tut("change", Z, vor.z);
    return;
  }
  if (sofort || !kam) {
    kam = Z.camera.slice(); nutz = HOEHE; sicht = Z.view; fahrt = null; m.run = {}; m.time = 0;
    tut("start", Z); S.forEach(function (e) { e.o = soll(e); });
    return;
  }
  if (!gleich(alt.camera, Z.camera) || sicht !== Z.view || alt.view !== Z.view) neueFahrt(Z.view);
  if (!gleich(eigenes(alt), eigenes(Z))) tut("change", Z, alt);
}

// Jeder laufende Rahmen hinterlegt seinen Stand beim Deck: Bildlage auf dem
// Schirm, Ansicht und Mechanik. Der Rahmen der naechsten Folie holt ihn ab.
var ABLAGE = null;
try { ABLAGE = parent.tsModelle || (parent.tsModelle = {}); } catch (e) {}
function lage() {
  var r = frameElement.getBoundingClientRect(), k = r.width / B;
  var q = min(B / (kam[2] - kam[0]), nutz / (kam[3] - kam[1]));
  return { r: r, k: k, q: q * k, x: r.left + k * (B / 2 - (kam[0] + kam[2]) / 2 * q),
           y: r.top + k * (nutz / 2 + (kam[1] + kam[3]) / 2 * q) };
}
function hinterlege() {
  if (!ABLAGE || !frameElement) return;
  var l = lage();
  ABLAGE[SCHLUESSEL] = { t: Date.now(), q: l.q, x: l.x, y: l.y, b: l.r.width, n: nutz * l.k,
                         sicht: sicht, run: m.run, zeit: m.time, z: eigenes(Z) };
}
function uebernahme() {
  var a = ABLAGE && ABLAGE[SCHLUESSEL];
  if (RUHIG || !a || Date.now() - a.t > 500) return null;
  var r = frameElement.getBoundingClientRect(), k = r.width / B;
  // Von gross nach klein wuerde das Bild am kleinen Rahmen abgeschnitten.
  if (!r.width || a.b > r.width * 1.05) return null;
  var n = min(H, a.n / k), q = a.q / k, tx = (a.x - r.left) / k, ty = (a.y - r.top) / k;
  return { nutz: n, kam: [-tx / q, (ty - n) / q, (B - tx) / q, ty / q], sicht: a.sicht,
           run: kopie(a.run), zeit: a.zeit, z: a.z };
}
// Kommt das Modell von einer Folie, auf der es hoeher stand, reicht es noch
// bis in den Platz darunter. Was dort schon beim Aufruf steht, erscheint erst,
// wenn das Bild Platz gemacht hat.
function platzLassen() {
  var folie = frameElement.closest(".ts-slide"); if (!folie) return;
  folie.querySelectorAll(".ts-el:not(.ts-embed)").forEach(function (e) {
    if (/^1(-|$)/.test(e.dataset.at || ""))
      e.animate([{ opacity: 0 }, { opacity: 0, offset: .72 }, { opacity: 1 }], 1500);
  });
}
// warte: so lange steht die Kamera noch, bis die Folien ueberblendet sind.
function neueFahrt(s, warte) {
  var bewegt = !gleich(kam, Z.camera);
  if (RUHIG) { kam = Z.camera.slice(); nutz = HOEHE; bewegt = false; }
  // Hinein: erst heranfahren, dann ueberblenden. Heraus: beides zugleich.
  fahrt = { n0: nutz, t: -(warte || 0), von: kam.slice(), nach: Z.camera, s0: sicht, s1: s,
            dauer: bewegt ? 1.5 : .01, ab: bewegt && s > sicht ? .45 : 0, blende: 1.3 };
}

// ── Schilder ──────────────────────────────────────────────────────────────
var S = SCHILDER.map(function (s) {
  var g = neu("g", { style: "opacity:0" }, tafel);
  var l = neu("line", { stroke: TINTE, "stroke-width": 1.3 }, g);
  var k = neu("circle", { r: 3, fill: TINTE, stroke: GRUND, "stroke-width": 1 }, g);
  var h = neu("rect", { rx: 3, fill: GRUND }, g);
  var t = neu("text", { x: s.pos[0], y: s.pos[1], dy: ".35em", "text-anchor": "middle",
    "font-size": s.gr, fill: TINTE }, g);
  t.style.fontFamily = SCHRIFT; t.style.fontWeight = "600"; t.textContent = s.text;
  if (!s.ziel) { l.remove(); k.remove(); }
  return { s: s, g: g, l: l, k: k, h: h, t: t, o: 0 };
});
function soll(e) {
  var da = Z.visible === "all" || (Array.isArray(Z.visible) && Z.visible.indexOf(e.s.name) >= 0);
  return da && hand == null && (!fahrt || fahrt.t > fahrt.dauer + .3) ? 1 : 0;
}

// Weicher Saum: herangefahrene Bilder laufen in das Papier aus.
var SAUM = [[0, 0, 1, 0], [1, 0, 0, 0], [0, 0, 0, 1], [0, 1, 0, 0]].map(function (r, i) {
  var v = neu("linearGradient", { id: "saum" + i, x1: r[0], y1: r[1], x2: r[2], y2: r[3] }, defs);
  [[0, 1], [.12, 1], [.5, .6], [1, 0]].forEach(function (z) {
    neu("stop", { offset: z[0], "stop-color": GRUND, "stop-opacity": z[1] }, v); });
  return neu("rect", { fill: "url(#saum" + i + ")" }, saum);
});
var deckel = neu("rect", { fill: GRUND }, saum), saumlage = "";
function saeume() {
  var k = B + "|" + H + "|" + nutz; if (k === saumlage) return; saumlage = k;
  var a = B * .045 * SAUMBREITE, b = nutz * .06 * SAUMBREITE;
  function kasten(el, r) {
    ["x", "y", "width", "height"].forEach(function (n, j) { el.setAttribute(n, r[j]); }); }
  kasten(deckel, [-1, nutz, B + 2, max(0, H - nutz) + 1]);
  [[-1, -1, a, H + 2], [B - a + 1, -1, a, H + 2], [-1, -1, B + 2, b], [-1, nutz - b + 1, B + 2, b]]
    .forEach(function (r, i) { kasten(SAUM[i], r); });
}

// ── Ein Bild ──────────────────────────────────────────────────────────────
function male() {
  var b = innerWidth || 1, h = innerHeight || 1;
  if (b !== B || h !== H) { B = b; H = h; svg.setAttribute("viewBox", "0 0 " + B + " " + H); feinheit(); }
  saeume();
  var q = min(B / (kam[2] - kam[0]), nutz / (kam[3] - kam[1]));
  var mx = (kam[0] + kam[2]) / 2, my = (kam[1] + kam[3]) / 2;
  tut("draw", Z);
  // Ueberblendet wird mit der Deckkraft der oberen Leinwand, das macht die
  // Grafikkarte und kostet kein neues Bild.
  var fx = B / 2 - mx * q, fy = nutz / 2 + my * q;
  blatt(unten, ansicht[1], sicht >= .002, fx, fy, q);
  blatt(oben, ansicht[0], sicht <= .998, fx, fy, q);
  oben.el.style.opacity = (1 - sicht).toFixed(3);
  S.forEach(function (e) {
    e.g.style.opacity = e.o.toFixed(3); e.g.style.display = e.o < .01 ? "none" : "";
    if (e.o < .01) return;
    var v = e.s.pos[1], zi = e.s.ziel ? ZIEL[e.s.name] || e.s.ziel : [0, 0];
    var x = B / 2 + (zi[0] - mx) * q, y = nutz / 2 - (zi[1] - my) * q, hh = e.s.gr * .75;
    e.l.setAttribute("x1", e.s.pos[0]); e.l.setAttribute("y1", v + (v < y ? hh - 1 : 1 - hh));
    e.l.setAttribute("x2", x); e.l.setAttribute("y2", y);
    e.k.setAttribute("cx", x); e.k.setAttribute("cy", y);
    var br = e.t.getComputedTextLength() + 10;
    e.h.setAttribute("x", e.s.pos[0] - br / 2); e.h.setAttribute("y", v - hh);
    e.h.setAttribute("width", br); e.h.setAttribute("height", 2 * hh);
  });
}
function schritt(dt) {
  m.time += dt;
  if (fahrt) {
    fahrt.t += dt;
    var p = weich(fahrt.t / fahrt.dauer), a = fahrt.von, n = fahrt.nach;
    // Breite geometrisch, damit die Fahrt gleichmaessig wirkt.
    var b0 = a[2] - a[0], b1 = n[2] - n[0], b = b0 * Math.pow(b1 / b0, p);
    var k = abs(b1 - b0) > 1e-6 ? (b - b0) / (b1 - b0) : p;
    kam = a.map(function (v, i) { return v + (n[i] - v) * k; });
    nutz = fahrt.n0 + (HOEHE - fahrt.n0) * p;
    sicht = fahrt.s0 + (fahrt.s1 - fahrt.s0) * weich((fahrt.t - fahrt.ab) / fahrt.blende);
    if (fahrt.t >= max(fahrt.dauer, fahrt.ab + fahrt.blende) + .4) {
      kam = n.slice(); nutz = HOEHE; sicht = fahrt.s1; fahrt = null;
    }
  }
  S.forEach(function (e) { e.o += (soll(e) - e.o) * (1 - Math.exp(-dt / .16)); });
  tut("step", dt, Z);
}
var an = false, letzt = 0, ruf = 0, nachlauf = 0;
function takt(j) {
  if (!an) return;
  schritt(klemm((j - letzt) / 1000, 0, .05)); letzt = j; male();
  if (!nachlauf) hinterlege();
  ruf = requestAnimationFrame(takt);
}
function los() { if (an) return; an = true; letzt = performance.now(); ruf = requestAnimationFrame(takt); }
function halt() { an = false; cancelAnimationFrame(ruf); }

// ── Bruecke ───────────────────────────────────────────────────────────────
// Beim Verlassen laeuft das Bild weiter, bis die Folie ausgeblendet ist. Erst
// danach geht es in die Ausgangslage zurueck, sonst spraenge es noch im Blick.
var frisch = true;
addEventListener("message", function (e) {
  var d = e.data; if (!d || d.typstage !== 1) return;
  if (d.mass) { feinheit(); male(); return; }
  if (d.stop) {
    clearTimeout(nachlauf); frisch = true;
    nachlauf = setTimeout(function () {
      nachlauf = 0; halt(); kam = null; setze(kopie(START), true); male();
    }, 750);
    return;
  }
  if (!d.jobs) return;
  var ziel = kopie(d.reset ? START : Z);
  d.jobs.forEach(function (j) { for (var k in j.s) ziel[k] = j.s[k]; });
  if (nachlauf) { clearTimeout(nachlauf); nachlauf = 0; }
  setze(ziel, d.reset && frisch);
  if (d.reset) frisch = false;
  los(); male();
});
// Ein Klick auf das Modell schaltet zwischen den beiden Ansichten um.
if (KLICK && ZWEI) {
  svg.style.cursor = "pointer";
  svg.addEventListener("click", function () {
    var s = (hand != null ? hand : Z.view) > .5 ? 0 : 1;
    neueFahrt(s); hand = s === Z.view ? null : s; los();
  });
}
addEventListener("resize", function () { feinheit(); male(); });
// Fuer Pruefungen: der Stand, und `vor(s)` rechnet s Sekunden ohne Uhr weiter.
window.modell = {
  stand: function () {
    var l = lage();
    return { q: +l.q.toFixed(1), x: Math.round(l.x), y: Math.round(l.y), sicht: +sicht.toFixed(2),
             run: kopie(m.run), schilder: S.map(function (e) { return +e.o.toFixed(2); }) };
  },
  vor: function (s) { halt(); for (var i = 0; i < s * 60; i++) schritt(1 / 60); male(); }
};
try { modell = (BEWEGUNG && BEWEGUNG(m)) || {}; }
catch (e) { console.error("typstage: the motion of a model failed to start: " + e.message); }
setze(kopie(START), true); male();
if (document.fonts && document.fonts.load)
  document.fonts.load("600 16px " + SCHRIFT).then(function () { male(); }, function () {});
// Der Rahmen ist oft schneller fertig als das Deck: melden, bis es zuhoert.
(function melde(n) {
  var da = false; try { da = frameElement.dataset.live === "1"; } catch (e) {}
  if (da || n > 100) return;
  parent.postMessage({ typstage: 1, ready: 1 }, "*"); setTimeout(melde, 120, n + 1);
})(0);
})();
