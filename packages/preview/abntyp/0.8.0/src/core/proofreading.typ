// Sinais e simbolos de revisao conforme ABNT NBR 6025:2002
// Revisao de originais e provas - Sinais convencionais
//
// Os sinais da norma (tabelas 1 e 2) sao desenhos manuscritos; aqui eles sao
// redesenhados em tracos vetoriais, na cor de cada funcao (a norma, 3.2, pede
// cor diferente da do texto). Dos sinais com alternativa, a norma orienta optar
// por um unico sinal em todo o texto.
// Dentro de `review-mode(colunas: 1 | 2, barra: "depois" | "antes")`, toda
// marcacao no texto emite automaticamente o sinal correspondente na margem
// (direita em 1 coluna, 3.4; esquerda/direita em 2 colunas, 3.5), da esquerda
// para a direita com barra vertical uniforme (3.6).

// Configuracao ativa do modo de revisao (controla emissao de sinais na margem;
// `mudo` e contador de profundidade atualizado sem `context` para convergir sempre)
#let _rev-cfg = state("abnt-rev-cfg", (ativo: false, colunas: 1, barra: "depois", mudo: 0))

// Registra sinal para a margem da linha atual quando `review-mode()` esta ativo (3.3)
#let _rev-emitir(sinal, cor: red) = context {
  let cfg = _rev-cfg.get()
  if cfg.ativo and cfg.mudo == 0 {
    [#metadata((sinal: sinal, cor: cor)) <abnt-rev-marca>]
  }
}

// Emite o proprio sinal na margem (quando em `review-mode()`) e o exibe no texto (3.3)
#let _sinal-rev(sinal, cor: red) = {
  _rev-emitir(sinal, cor: cor)
  sinal
}

// === Desenho dos sinais ===

/// Passos de um traco em fracoes de 1em (origem no canto superior esquerdo):
/// ("M", x, y) inicia; ("L", x, y) reta; ("C", x1, y1, x2, y2, x, y) curva; ("Z",) fecha
#let _traco(passos, cor, espessura) = {
  let pt(x, y) = (x * 1em, y * 1em)
  curve(
    stroke: espessura + cor,
    ..passos.map(p => if p.at(0) == "M" {
      curve.move(pt(p.at(1), p.at(2)))
    } else if p.at(0) == "L" {
      curve.line(pt(p.at(1), p.at(2)))
    } else if p.at(0) == "C" {
      curve.cubic(pt(p.at(1), p.at(2)), pt(p.at(3), p.at(4)), pt(p.at(5), p.at(6)))
    } else {
      curve.close()
    }),
  )
}

/// Passos de uma poligonal a partir de pontos (x, y); `fechar` liga o ultimo ao primeiro
#let _poli(..pontos, fechar: false) = {
  let passos = pontos.pos().enumerate().map(((i, p)) => (if i == 0 { "M" } else { "L" }, p.at(0), p.at(1)))
  if fechar { passos + (("Z",),) } else { passos }
}

/// Caixa de 1em de altura com os tracos desenhados dentro dela
#let _sinal(largura, ..tracos, cor: red, espessura: 0.6pt) = box(
  width: largura * 1em,
  height: 1em,
  baseline: 0.15em,
  {
    for t in tracos.pos() {
      place(top + left, _traco(t, cor, espessura))
    }
  },
)

/// Rotulo circulado (codigos tipologicos e "vale", "v.o" da norma)
#let _circulo(cor, corpo) = box(
  stroke: 0.5pt + cor,
  radius: 1em,
  inset: (x: 0.4em),
  outset: (y: 0.15em),
  text(fill: cor, corpo),
)

/// Simbolos de correcao de texto conforme NBR 6025

/// Marca texto para supressao (deletar)
/// Sinal da norma: traco horizontal entre dois tracos verticais (tabela 1, 4.3)
/// Exemplo: #suprimir[texto a remover]
#let suprimir(body) = {
  _rev-emitir(text(fill: red, style: "italic")[x], cor: red)
  text(fill: red, sym.bar.v) + strike(stroke: 0.6pt + red, body) + text(fill: red, sym.bar.v)
}

/// Suprimir letras: "x" ou "phi" (a norma pede um unico sinal)
/// - forma: "x" (padrao) ou "fi"
#let suprimir-letras(forma: "x") = _sinal-rev(
  text(fill: red, style: "italic", if forma == "fi" { "φ" } else { "x" }),
)

/// Suprimir espaco: traco vertical entre dois arcos
#let suprimir-espaco() = _sinal-rev(_sinal(
  0.55,
  (("M", 0.06, 0.3), ("C", 0.12, 0.0, 0.43, 0.0, 0.49, 0.3)),
  (("M", 0.06, 0.7), ("C", 0.12, 1.0, 0.43, 1.0, 0.49, 0.7)),
  _poli((0.275, 0.12), (0.275, 0.88)),
))

/// Retirar e unir: "x" entre dois arcos
#let retirar-e-unir() = _sinal-rev(_sinal(
  0.55,
  (("M", 0.06, 0.25), ("C", 0.12, -0.05, 0.43, -0.05, 0.49, 0.25)),
  (("M", 0.06, 0.75), ("C", 0.12, 1.05, 0.43, 1.05, 0.49, 0.75)),
  _poli((0.15, 0.3), (0.4, 0.7)),
  _poli((0.4, 0.3), (0.15, 0.7)),
))

/// Marca texto para insercao
/// Mostra onde inserir novo conteudo (sinal "V", tabela 1)
#let inserir(body) = {
  let v-sinal = _sinal(0.7, _poli((0.05, 0.15), (0.35, 0.9), (0.65, 0.15)), cor: blue)
  _rev-emitir([#v-sinal#text(fill: blue, size: 8pt, body)], cor: blue)
  text(fill: blue)[#v-sinal#body]
}

/// Marca texto para substituicao
/// Parametros:
/// - old: texto original (sera riscado)
/// - new: texto novo (em destaque)
#let replace-text(old, new) = {
  _rev-emitir(text(fill: blue, size: 8pt, new), cor: blue)
  [#strike(old)#text(fill: blue, super[#new])]
}

/// Substituir letra: traco inclinado
#let substituir-letra() = _sinal-rev(_sinal(0.4, _poli((0.1, 0.95), (0.3, 0.05))))

/// Marca texto para transposicao
/// Indica que elementos devem trocar de posicao: o primeiro leva o colchete
/// aberto para cima e o segundo, o aberto para baixo (sinal da tabela 1)
#let transpose(a, b) = {
  let traco = 0.5pt + rgb("#8B4513")
  let sinal-margem = _sinal(
    1.1,
    _poli((0.05, 0.1), (0.05, 0.9), (0.55, 0.9), (0.55, 0.1), (1.05, 0.1), (1.05, 0.9)),
    cor: rgb("#8B4513"),
  )
  _rev-emitir(sinal-margem, cor: rgb("#8B4513"))
  text(fill: rgb("#8B4513"))[#box(stroke: (left: traco, bottom: traco, right: traco), inset: (x: 1.5pt, bottom: 1.5pt), a)#h(0.3em)#box(stroke: (left: traco, top: traco, right: traco), inset: (x: 1.5pt, top: 1.5pt), b)]
}

/// Sinal de margem de transpor letra, palavra ou trecho (tabela 1)
#let transpor-sinal() = _sinal-rev(
  _sinal(
    2.4,
    _poli((0.05, 0.1), (0.05, 0.9), (0.5, 0.9), (0.5, 0.1), (0.95, 0.1), (0.95, 0.9)),
    _poli((1.45, 0.9), (1.45, 0.1), (1.9, 0.1), (1.9, 0.9), (2.35, 0.9), (2.35, 0.0)),
    cor: rgb("#8B4513"),
  ),
  cor: rgb("#8B4513"),
)

/// Transpor linhas: um "2" e um "5" quadrados (tabela 1)
#let transpor-linhas() = _sinal-rev(
  _sinal(
    1.3,
    _poli((0.05, 0.1), (0.5, 0.1), (0.5, 0.5), (0.05, 0.5), (0.05, 0.9), (0.5, 0.9)),
    _poli((1.25, 0.1), (0.8, 0.1), (0.8, 0.5), (1.25, 0.5), (1.25, 0.9), (0.8, 0.9)),
    cor: rgb("#8B4513"),
  ),
  cor: rgb("#8B4513"),
)

/// Transpor (para varias palavras consecutivas) — sinal de legenda (tabela 1)
#let transpor-varias-sinal() = {
  let cor = rgb("#8B4513")
  let traco = 0.5pt + cor
  let cel(n, baixo: false) = box(
    stroke: if baixo { (left: traco, bottom: traco, right: traco) } else { (left: traco, top: traco, right: traco) },
    inset: (x: 1.5pt, y: 0.5pt),
    text(size: 7pt, fill: cor, str(n)),
  )
  [#cel(1)#cel(3, baixo: true)#cel(2)#cel(5, baixo: true)#cel(4)]
}

/// Marca varias palavras consecutivas para transposicao com numeracao da ordem certa (tabela 1)
/// Exemplo: `#transpor-palavras((3, [maior]), (2, [um número]), (1, [afeta]))`
#let transpor-palavras(..itens) = {
  let cor = rgb("#8B4513")
  let traco = 0.5pt + cor
  let lista = itens.pos()
  let ordens = lista.map(it => str(it.at(0))).join(" ")
  _rev-emitir(text(size: 8pt, fill: cor, ordens), cor: cor)
  lista.enumerate().map(((i, it)) => {
    let (ordem, trecho) = it
    let baixo = calc.odd(i)
    box(
      stroke: if baixo { (left: traco, bottom: traco, right: traco) } else { (left: traco, top: traco, right: traco) },
      inset: (x: 1.5pt, y: 1pt),
      [#text(size: 7pt, fill: cor, super(str(ordem)))#text(fill: cor, trecho)],
    )
  }).join(h(0.2em))
}

/// Subscrever caractere: degrau elevado (tabela 1)
#let subscrever-caractere() = _sinal-rev(_sinal(
  1.1,
  _poli((0.05, 0.75), (0.35, 0.75), (0.35, 0.25), (0.75, 0.25), (0.75, 0.75), (1.05, 0.75)),
))

/// Sobrescrever caractere: degrau rebaixado (tabela 1)
#let sobrescrever-caractere() = _sinal-rev(_sinal(
  1.1,
  _poli((0.05, 0.25), (0.35, 0.25), (0.35, 0.75), (0.75, 0.75), (0.75, 0.25), (1.05, 0.25)),
))

/// Colocar a palavra ou texto no ponto indicado pela seta (tabela 1)
#let mover-com-seta() = _sinal-rev(_sinal(
  1.1,
  (("M", 0.15, 0.72), ("C", 0.15, 0.52, 0.45, 0.52, 0.45, 0.72), ("C", 0.45, 0.92, 0.15, 0.92, 0.15, 0.72), ("Z",)),
  _poli((0.4, 0.58), (0.95, 0.18)),
  _poli((0.72, 0.18), (0.95, 0.18), (0.85, 0.4)),
))

/// Variacoes da barra de atencao para muitos erros na mesma linha (tabela 1: 1 a 7)
#let barra-atencao(variacao: 1, cor: red) = {
  assert(variacao >= 1 and variacao <= 7, message: "barra-atencao(): variacao deve ser de 1 a 7 (NBR 6025 Tabela 1).")
  if variacao == 1 {
    _sinal(0.4, _poli((0.1, 0.95), (0.3, 0.05)), cor: cor)
  } else if variacao == 2 {
    _sinal(0.5, _poli((0.08, 0.12), (0.38, 0.12), (0.38, 0.92)), cor: cor)
  } else if variacao == 3 {
    _sinal(0.5, _poli((0.42, 0.12), (0.12, 0.12), (0.12, 0.92)), cor: cor)
  } else if variacao == 4 {
    _sinal(0.5, _poli((0.42, 0.12), (0.12, 0.12), (0.12, 0.92)), _poli((0.12, 0.48), (0.38, 0.48)), cor: cor)
  } else if variacao == 5 {
    _sinal(0.55, _poli((0.08, 0.12), (0.48, 0.12)), _poli((0.28, 0.12), (0.28, 0.92)), cor: cor)
  } else if variacao == 6 {
    _sinal(0.55, _poli((0.08, 0.9), (0.48, 0.9)), _poli((0.28, 0.12), (0.28, 0.9)), cor: cor)
  } else {
    _sinal(
      0.5,
      _poli((0.25, 0.3), (0.25, 0.92)),
      (("M", 0.15, 0.18), ("C", 0.15, 0.06, 0.35, 0.06, 0.35, 0.18), ("C", 0.35, 0.3, 0.15, 0.3, 0.15, 0.18), ("Z",)),
      cor: cor,
    )
  }
}

/// Exibe todas as 7 variacoes da barra de atencao (tabela 1)
#let barras-atencao(cor: red) = {
  range(1, 8).map(v => barra-atencao(variacao: v, cor: cor)).join(h(0.2em))
}

/// Indica que o espaco deve ser unido: sinal de "Unir" da norma (tabela 1),
/// um arco em "S"; o de "Suprimir espaco" e outro (`suprimir-espaco`)
#let join-space() = _sinal-rev(_sinal(
  0.95,
  (("M", 0.05, 0.55), ("C", 0.15, -0.05, 0.4, -0.05, 0.5, 0.5), ("C", 0.6, 1.05, 0.85, 1.05, 0.95, 0.4)),
))

/// Indica que deve separar (adicionar espaco)
#let separate() = _sinal-rev(text(fill: red, sym.hash))

/// Referencia ao original - indica salto de trecho (sinal "v.o" circulado)
#let see-original() = {
  _rev-emitir(_circulo(purple)[v.o], cor: purple)
  _circulo(purple)[v.o]
}

/// Indica duvida - revisor deve consultar autor
#let duvida() = {
  _rev-emitir(text(fill: orange, weight: "bold")[?], cor: orange)
  text(fill: orange, weight: "bold", [?])
}

/// Correcao indevida - manter texto original
/// Equivale ao "stet" em ingles; sinal da norma: "vale" circulado ou traco tracejado
#let keep-original(body) = {
  _rev-emitir(_circulo(green)[vale], cor: green)
  underline(stroke: (dash: "dotted"), body) + text(fill: green, size: 8pt, [ #_circulo(green)[vale]])
}

// === Codigos de correcao tipologica ===
// Na norma o codigo vai circulado na margem

/// Alterar tipologia (fonte)
#let mark-typeface(body) = {
  _rev-emitir(_circulo(gray)[fonte], cor: gray)
  body + text(size: 8pt, [ #_circulo(gray)[fonte]])
}

/// Marca texto para italico
#let mark-italic(body) = {
  _rev-emitir(_circulo(gray)[it.], cor: gray)
  underline(body) + text(size: 8pt, [ #_circulo(gray)[it.]])
}

/// Marca texto para negrito
/// - label: "neg" (padrao) ou "bold" (a norma pede um unico sinal)
#let mark-bold(body, label: "neg") = {
  _rev-emitir(_circulo(gray, label), cor: gray)
  underline(stroke: 2pt, body) + text(size: 8pt, [ #_circulo(gray, label)])
}

/// Marca texto para normal (remover italico/negrito)
/// - label: "red" (padrao) ou "rom" (a norma pede um unico sinal; Tabela 2)
#let mark-normal(body, label: "red") = {
  _rev-emitir(_circulo(gray, label), cor: gray)
  body + text(size: 8pt, [ #_circulo(gray, label)])
}

/// Marca texto para caixa alta (maiúsculas)
#let mark-uppercase(body) = {
  _rev-emitir(_circulo(gray)[CA], cor: gray)
  body + text(size: 8pt, [ #_circulo(gray)[CA]])
}

/// Marca texto para caixa baixa (minúsculas)
#let mark-lowercase(body) = {
  _rev-emitir(_circulo(gray)[Cb], cor: gray)
  body + text(size: 8pt, [ #_circulo(gray)[Cb]])
}

/// Marca texto para caixa alta e baixa
#let mark-titlecase(body) = {
  _rev-emitir(_circulo(gray)[Cab], cor: gray)
  body + text(size: 8pt, [ #_circulo(gray)[Cab]])
}

/// Marca texto para versal-versalete
#let mark-smallcaps(body) = {
  _rev-emitir(_circulo(gray)[Vv], cor: gray)
  body + text(size: 8pt, [ #_circulo(gray)[Vv]])
}

// === Marcacoes de paragrafo ===

/// Indica abertura de novo paragrafo (colchete aberto, tabela 2)
#let new-paragraph() = _sinal-rev(_sinal(0.5, _poli((0.45, 0.1), (0.12, 0.1), (0.12, 0.9), (0.45, 0.9))))

/// Indica centralizacao (par de colchetes, tabela 2)
#let center-text() = _sinal-rev(
  _sinal(
    1.5,
    _poli((0.45, 0.1), (0.12, 0.1), (0.12, 0.9), (0.45, 0.9)),
    _poli((1.05, 0.1), (1.38, 0.1), (1.38, 0.9), (1.05, 0.9)),
    cor: blue,
  ),
  cor: blue,
)

/// Indica alinhamento a esquerda (tabela 2: haste vertical a esquerda com degrau a direita)
#let align-left() = _sinal-rev(
  _sinal(
    0.8,
    _poli((0.15, 0.1), (0.15, 0.9)),
    _poli((0.15, 0.32), (0.68, 0.32), (0.68, 0.68), (0.15, 0.68)),
    cor: blue,
  ),
  cor: blue,
)

/// Indica alinhamento a direita (tabela 2: haste vertical a direita com degrau a esquerda)
#let align-right() = _sinal-rev(
  _sinal(
    0.8,
    _poli((0.65, 0.1), (0.65, 0.9)),
    _poli((0.65, 0.32), (0.12, 0.32), (0.12, 0.68), (0.65, 0.68)),
    cor: blue,
  ),
  cor: blue,
)

/// Recorrer texto: curva que volta, terminada em seta para a esquerda (tabela 2)
#let recorrer-texto() = _sinal-rev(_sinal(
  1.2,
  (("M", 0.05, 0.7), ("C", -0.1, 0.45, 0.2, 0.3, 0.4, 0.55), ("C", 0.6, 0.8, 0.95, 0.75, 1.1, 0.45), ("C", 1.15, 0.3, 1.0, 0.25, 0.8, 0.3)),
  _poli((0.95, 0.12), (0.8, 0.3), (0.95, 0.48)),
))

/// Abrir entrelinha: traco terminado em "<" (tabela 2)
#let abrir-entrelinha() = _sinal-rev(_sinal(
  1.2,
  _poli((0.05, 0.5), (0.85, 0.5)),
  _poli((1.1, 0.2), (0.85, 0.5), (1.1, 0.8)),
))

/// Diminuir entrelinha: seta terminada em "x" (tabela 2)
#let diminuir-entrelinha() = _sinal-rev(_sinal(
  1.3,
  _poli((0.9, 0.5), (0.1, 0.5)),
  _poli((0.3, 0.25), (0.1, 0.5), (0.3, 0.75)),
  _poli((0.95, 0.25), (1.25, 0.75)),
  _poli((1.25, 0.25), (0.95, 0.75)),
))

/// Evitar brancos entre as linhas do texto: dois ziguezagues (tabela 2)
#let evitar-brancos-entre-linhas() = _sinal-rev(_sinal(
  0.7,
  _poli((0.25, 0.0), (0.05, 0.33), (0.3, 0.66), (0.1, 1.0)),
  _poli((0.6, 0.0), (0.4, 0.33), (0.65, 0.66), (0.45, 1.0)),
))

/// Evitar sequencia de brancos no final de linha: um ziguezague (tabela 2)
#let evitar-brancos-no-fim-da-linha() = _sinal-rev(_sinal(
  0.35,
  _poli((0.25, 0.0), (0.05, 0.33), (0.3, 0.66), (0.1, 1.0)),
))

/// Evitar palavra ou trecho repetido em linhas seguidas: retangulo (tabela 2)
#let evitar-palavra-repetida() = _sinal-rev(_sinal(
  1.2,
  _poli((0.05, 0.2), (1.15, 0.2), (1.15, 0.8), (0.05, 0.8), fechar: true),
))

/// Descondensar texto: traco com dentes (tabela 2)
#let descondensar() = _sinal-rev(_sinal(
  1.3,
  _poli((0.0, 0.3), (1.25, 0.3)),
  ..range(0, 13).map(i => _poli((0.05 + i * 0.1, 0.3), (0.05 + i * 0.1, 0.85))),
))

// === Comentarios de revisao ===

/// Adiciona comentario de revisao na margem
/// Parametros:
/// - body: texto principal
/// - note: comentario do revisor
#let review-note(body, note) = {
  body + text(fill: red, size: 8pt, super[[#note]])
}

/// Adiciona comentario inline
#let inline-comment(comment) = {
  text(fill: rgb("#666666"), size: 9pt, style: "italic", [[#comment]])
}

// === Marcadores de revisao visual ===
// EXTENSAO do pacote: marcadores de cor sem sinal correspondente na NBR 6025
// (attention, approved, problem, added, removed, modified)

/// Destaca texto que precisa de atencao (extensao do pacote, fora da NBR 6025)
#let attention(body) = {
  highlight(fill: yellow, body)
}

/// Destaca texto aprovado (extensao do pacote, fora da NBR 6025)
#let approved(body) = {
  highlight(fill: rgb("#90EE90"), body)
}

/// Destaca texto com problema (extensao do pacote, fora da NBR 6025)
#let problem(body) = {
  highlight(fill: rgb("#FFB6C1"), body)
}

// === Ambiente de revisao ===

// Renderiza os sinais de revisao na margem da pagina atual conforme NBR 6025 3.3-3.6:
// - 3.4: 1 coluna -> sempre margem direita
// - 3.5: 2 colunas -> esquerda para coluna esquerda, direita para coluna direita
// - 3.6: esquerda para a direita, com barra vertical uniforme (antes ou depois do sinal)
#let _rev-margens(colunas, barra) = context {
  let aqui = here().page()
  let marcas = query(<abnt-rev-marca>).filter(m => m.location().page() == aqui)
  if marcas.len() == 0 { return }

  let meio = page.width / 2
  let m = page.margin
  let m-dir = if type(m) == dictionary { m.at("right", default: 4cm) } else { 4cm }
  let m-esq = if type(m) == dictionary { m.at("left", default: 4cm) } else { 4cm }
  let m-dir = if type(m-dir) == relative { m-dir.length } else { m-dir }
  let m-esq = if type(m-esq) == relative { m-esq.length } else { m-esq }

  // Agrupa marcas por (lado, linha) com tolerancia de 8pt em y, ordenadas por x crescente (3.6)
  let grupos = ()
  for mk in marcas {
    let pos = mk.location().position()
    let lado = if colunas == 2 and pos.x < meio { "esquerda" } else { "direita" }
    let item = (x: pos.x, y: pos.y, sinal: mk.value.sinal, cor: mk.value.cor)
    let idx = grupos.position(g => g.lado == lado and calc.abs(g.y - pos.y) < 8pt)
    if idx != none {
      grupos.at(idx).itens.push(item)
    } else {
      grupos.push((lado: lado, y: pos.y, itens: (item,)))
    }
  }

  for g in grupos {
    let ordenados = g.itens.sorted(key: it => it.x)
    let conteudo = ordenados.enumerate().map(((i, it)) => {
      let b = barra-atencao(variacao: calc.min(i + 1, 7), cor: it.cor)
      if barra == "antes" { [#b#h(0.15em)#it.sinal] } else { [#it.sinal#h(0.15em)#b] }
    }).join(h(0.4em))

    // Mantem todos os sinais da linha em uma unica linha (escala se passar da largura da margem,
    // evitando que o ultimo sinal caia na altura da linha seguinte — NBR 6025 3.3 e 3.6).
    let disp = if g.lado == "direita" { m-dir - 5mm } else { m-esq - 6mm }
    let linha-raw = box(text(size: 8pt, conteudo))
    let larg = measure(linha-raw).width
    let linha-fit = if larg > disp and larg > 0pt {
      let fator = (disp / larg) * 100%
      scale(x: fator, y: fator, reflow: true, linha-raw)
    } else { linha-raw }

    if g.lado == "direita" {
      place(
        top + left,
        dx: page.width - m-dir + 3mm,
        dy: g.y - 0.85em,
        box(width: disp, linha-fit),
      )
    } else {
      place(
        top + left,
        dx: 3mm,
        dy: g.y - 0.85em,
        box(width: disp, align(right, linha-fit)),
      )
    }
  }
}

/// Registra uma marcacao livre na margem (3.3-3.6) dentro de `review-mode()`
#let marcar-margem(sinal, cor: red) = _rev-emitir(sinal, cor: cor)

/// Desativa temporariamente a emissao de sinais na margem dentro de `review-mode()`
/// (util para ilustrar sinais sem gerar marcacoes de correcao, ex.: `review-legend()`).
/// Usa contador de profundidade sem leitura de estado para convergir em qualquer numero de usos.
#let sem-margem(body) = {
  _rev-cfg.update(c => (..c, mudo: c.mudo + 1))
  body
  _rev-cfg.update(c => (..c, mudo: calc.max(0, c.mudo - 1)))
}

/// Aplica estilo de documento em revisao conforme NBR 6025:2002 3.3-3.6
/// Posiciona automaticamente os sinais de correcao na margem direita (1 coluna, 3.4)
/// ou nas duas margens (2 colunas, 3.5), da esquerda para a direita com barra
/// vertical uniforme (3.6).
/// - colunas: 1 (padrao, sinais na margem direita) ou 2 (sinais nas duas margens)
/// - barra: "depois" (padrao: `sinal /`) ou "antes" (`/ sinal`), uniforme em todo o texto
#let review-mode(colunas: 1, barra: "depois", body) = {
  assert(colunas in (1, 2), message: "review-mode(): colunas deve ser 1 ou 2 (NBR 6025:2002 3.4-3.5).")
  assert(barra in ("antes", "depois"), message: "review-mode(): barra deve ser \"antes\" ou \"depois\" (NBR 6025:2002 3.6).")
  set page(
    margin: (
      top: 3cm,
      bottom: 2cm,
      left: if colunas == 2 { 4cm } else { 3cm },
      right: 4cm,
    ),
    foreground: _rev-margens(colunas, barra),
  )
  set par(
    leading: 2em,
  )
  _rev-cfg.update(c => (..c, ativo: true, colunas: colunas, barra: barra))
  if colunas == 2 {
    columns(2, body)
  } else {
    body
  }
  _rev-cfg.update(c => (..c, ativo: false))
}

/// Cria caixa de anotacao na margem
/// Para uso com place() em posicao absoluta
#let margin-note(note) = {
  place(
    right,
    dx: 3.5cm,
    box(
      width: 3cm,
      stroke: 0.5pt + gray,
      inset: 4pt,
      radius: 2pt,
      text(size: 8pt, fill: rgb("#333333"), note),
    ),
  )
}

// === Controle de alteracoes ===
// (extensao do pacote, fora da NBR 6025)

/// Marca texto adicionado (para controle de versoes)
#let added(body) = {
  text(fill: rgb("#006400"), body)
}

/// Marca texto removido (para controle de versoes)
#let removed(body) = {
  text(fill: rgb("#8B0000"), strike(body))
}

/// Marca texto modificado (para controle de versoes)
#let modified(body) = {
  text(fill: rgb("#0000CD"), body)
}

// === Legenda de simbolos ===

/// Gera legenda explicativa dos simbolos de revisao
/// Primeiro os sinais das tabelas 1 e 2 da NBR 6025:2002; no fim, em bloco
/// separado, as extensoes do pacote (marcadores de cor), que nao vem da norma
#let review-legend() = sem-margem({
  set text(size: 10pt)
  set par(first-line-indent: 0pt)

  text(weight: "bold", [Legenda de Símbolos de Revisão (NBR 6025:2002)])

  v(0.5em)

  table(
    columns: (auto, 1fr),
    stroke: 0.5pt,
    inset: 4pt,

    [*Símbolo*], [*Significado*],

    table.cell(colspan: 2)[_Tabela 1 - Códigos de correção de texto_],

    join-space(), [Unir],
    [#suprimir-letras() ou #suprimir-letras(forma: "fi")], [Suprimir letras],
    suprimir[texto], [Suprimir palavras ou trecho],
    suprimir-espaco(), [Suprimir espaço],
    separate(), [Separar letras ou palavras],
    retirar-e-unir(), [Retirar e unir],
    inserir[novo], [Inserir],
    [#transpose[uma][outra] #transpor-sinal()], [Transpor letra, palavra ou trecho],
    transpor-linhas(), [Transpor linhas],
    transpor-varias-sinal(), [Transpor (para várias palavras consecutivas)],
    see-original(), [Salto de trecho (ver original)],
    subscrever-caractere(), [Subscrever caractere],
    sobrescrever-caractere(), [Sobrescrever caractere],
    mover-com-seta(), [Colocar a palavra ou texto no ponto indicado pela seta],
    duvida(), [Há dúvida (revisor deve resolver com o autor)],
    substituir-letra(), [Substituir letra],
    barras-atencao(), [Variações da barra de atenção (para muitos erros na mesma linha)],
    keep-original[texto], [Correção indevida (permanece o texto anterior)],

    table.cell(colspan: 2)[_Tabela 2 - Códigos de correção tipológica e visual_],

    new-paragraph(), [Abrir parágrafo],
    recorrer-texto(), [Recorrer texto],
    center-text(), [Centralizar texto],
    align-left(), [Alinhar texto à esquerda],
    align-right(), [Alinhar texto à direita],
    abrir-entrelinha(), [Abrir entrelinha],
    diminuir-entrelinha(), [Diminuir entrelinha],
    mark-typeface[texto], [Alterar tipologia],
    mark-italic[texto], [Alterar para itálico],
    [#mark-bold[texto] ou #mark-bold(label: "bold")[texto]], [Alterar para negrito],
    [#mark-normal[texto] ou #mark-normal(label: "rom")[texto]], [Alterar para estilo normal ou redondo],
    mark-uppercase[texto], [Usar caixa alta],
    mark-lowercase[texto], [Usar caixa baixa],
    mark-titlecase[texto], [Usar caixa alta e baixa],
    mark-smallcaps[texto], [Usar versal versalete],
    evitar-brancos-entre-linhas(), [Evitar brancos entre as linhas do texto],
    evitar-brancos-no-fim-da-linha(), [Evitar sequência de brancos no final de linha],
    evitar-palavra-repetida(), [Evitar palavra ou trecho repetido em linhas seguidas],
    descondensar(), [Descondensar texto],

    table.cell(colspan: 2)[_Extensões do pacote, fora da NBR 6025_],

    attention[texto], [Atenção necessária],
    approved[texto], [Aprovado],
    problem[texto], [Problema identificado],

    added[texto], [Texto adicionado],
    removed[texto], [Texto removido],
    modified[texto], [Texto modificado],
  )
})
