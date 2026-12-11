// Resumo e Abstract conforme NBR 6028:2021

#import "../core/metadata.typ"
#import "../core/spacing.typ": abnt-leading, abnt-top-edge, abnt-bottom-edge
#import "../core/page.typ": abre-anverso, abnt-fator-titulo

// Extrai texto plano de string ou content (ex.: [_Aedes aegypti_.]) preservando espaços
// e quebras de linha entre trechos formatados. Ignora `footnote` para que pontuação
// dentro de nota não suprima o ponto final das palavras-chave nem infle contagem de palavras.
#let _texto-plano(x) = {
  if type(x) == str { x }
  else if type(x) == content {
    if x.func() == footnote { "" }
    else if x.func() in ([ ].func(), linebreak, parbreak) { " " }
    else if x.has("text") { x.text }
    else if x.has("body") { _texto-plano(x.body) }
    else if x.has("child") { _texto-plano(x.child) }
    else if x.has("children") { x.children.map(_texto-plano).join() }
    else { "" }
  } else { "" }
}

// Formata palavras-chave separadas por "; " e finalizadas por "." sem duplicar o ponto
// final mesmo quando o último item é content formatado (NBR 6028:2021 4.1.7).
#let _formatar-palavras-chave(palavras) = {
  let kw-list = (palavras,).flatten()
  if kw-list.len() == 0 { return none }
  let ultimo = _texto-plano(kw-list.last()).trim()
  let final = if ultimo.ends-with(".") { "" } else { "." }
  [#kw-list.join("; ")#final]
}

// Parágrafo único, sem enumeração de tópicos (NBR 6028:2021 4.1.2, requisito "deve").
// Devolve o motivo da violação ou `none`. Quebras e espaços nas pontas são tolerados;
// notas de rodapé não são inspecionadas (podem ter parágrafos próprios).
#let _violacao-paragrafo-unico(x) = {
  if type(x) != content { return none }
  let f = x.func()
  if f == footnote { return none }
  if f in (enum.item, list.item, terms.item, enum, list, terms) { return "enumeração de tópicos (lista)" }
  if f == parbreak { return "mais de um parágrafo (linha em branco no meio do texto)" }
  if x.has("children") {
    let cs = x.children
    let _ponta(c) = type(c) == content and c.func() in (parbreak, [ ].func())
    while cs.len() > 0 and _ponta(cs.first()) { cs = cs.slice(1) }
    while cs.len() > 0 and _ponta(cs.last()) { cs = cs.slice(0, -1) }
    for c in cs {
      let r = _violacao-paragrafo-unico(c)
      if r != none { return r }
    }
    return none
  }
  if x.has("child") { return _violacao-paragrafo-unico(x.child) }
  if x.has("body") and type(x.body) == content { return _violacao-paragrafo-unico(x.body) }
  none
}

// Interrompe a compilação se o resumo violar a NBR 6028:2021 4.1.2.
#let _exigir-paragrafo-unico(conteudo, funcao: "resumo") = {
  let motivo = _violacao-paragrafo-unico(conteudo)
  if motivo != none {
    panic(funcao + ": a NBR 6028:2021 4.1.2 exige que o resumo seja um parágrafo único, sem enumeração de tópicos; encontrado: " + motivo + ". Reescreva o texto como um só parágrafo corrido.")
  }
}

/// Cria página de resumo conforme ABNT (NBR 6028:2021)
/// - titulo: "RESUMO" ou "ABSTRACT" (sempre exibido em caixa alta e negrito, NBR 6024 4.1 h)
/// - conteudo: texto do resumo em parágrafo único, sem enumeração de tópicos (4.1.2;
///   a compilação é interrompida se houver linha em branco no meio ou lista) (150–500 palavras para trabalhos
///   acadêmicos e relatórios; 100–250 para artigos; 50–100 para demais documentos — 4.1.8)
/// - palavras-chave: lista de palavras-chave; saem separadas por ponto e vírgula
///   e finalizadas por ponto (NBR 6028:2021 4.1.7)
/// - rotulo-palavras-chave: "Palavras-chave" ou "Keywords"
/// - referencia: referência bibliográfica opcional logo abaixo do título (NBR 6028:2021
///   4.1.5 e 4.1.6; obrigatória quando o resumo não estiver contido no documento)
#let abstract-page(
  titulo: "RESUMO",
  conteudo: none,
  palavras-chave: (),
  rotulo-palavras-chave: "Palavras-chave",
  referencia: none,
  idioma: none,
) = {
  _exigir-paragrafo-unico(conteudo, funcao: "resumo")
  abre-anverso()

  context {
    let k = abnt-fator-titulo.get()
    let vao = 2 * k * 1.15em - (abnt-top-edge - abnt-bottom-edge)

    // Título centralizado, negrito, caixa alta (NBR 6024:2012 4.1 h)
    block(sticky: true, above: 0pt, below: vao, width: 100%, align(center)[
      #text(weight: "bold", size: 12pt, upper(titulo))
    ])

    // Referência logo após o título (NBR 6028:2021 4.1.5, 4.1.6)
    if referencia != none {
      block(above: 0pt, below: vao, width: 100%)[
        #set par(
          leading: abnt-leading(1),
          spacing: abnt-leading(1),
          first-line-indent: 0pt,
          justify: false,
        )
        #referencia
      ]
    }

    // Idioma do resumo estrangeiro para hifenização correta (evita regra do português em inglês)
    set text(lang: idioma) if idioma != none

    // Texto do resumo: parágrafo único seguindo o padrão gráfico do documento (NBR 6028:2021 3.2, 4.1.2)
    set par(
      leading: abnt-leading(k),
      spacing: abnt-leading(k),
      first-line-indent: 0pt,
      justify: true,
    )

    conteudo

    // Palavras-chave (NBR 6028:2021 4.1.7)
    let kw-formatado = _formatar-palavras-chave(palavras-chave)
    if kw-formatado != none {
      block(above: vao, below: 0pt, width: 100%)[
        #set par(first-line-indent: 0pt)
        *#rotulo-palavras-chave:* #kw-formatado
      ]
    }
  }

  pagebreak()
}

/// Resumo em português (NBR 6028:2021 4.1)
#let resumo(conteudo, palavras-chave: none, referencia: none) = {
  context {
    let kw = metadata._resolve(palavras-chave, "palavras-chave", fallback: ())
    abstract-page(
      titulo: "RESUMO",
      conteudo: conteudo,
      palavras-chave: kw,
      rotulo-palavras-chave: "Palavras-chave",
      referencia: referencia,
    )
  }
}

/// Abstract em inglês (NBR 6028:2021 4.1)
#let resumo-en(conteudo, palavras-chave: none, referencia: none) = {
  context {
    let kw = metadata._resolve(palavras-chave, "palavras-chave-en", fallback: ())
    abstract-page(
      titulo: "ABSTRACT",
      conteudo: conteudo,
      palavras-chave: kw,
      rotulo-palavras-chave: "Keywords",
      referencia: referencia,
      idioma: "en",
    )
  }
}

/// Resumo em língua estrangeira (genérico, NBR 6028:2021 4.1)
#let foreign-abstract(
  titulo: "ABSTRACT",
  conteudo: none,
  palavras-chave: (),
  rotulo-palavras-chave: "Keywords",
  referencia: none,
  idioma: none,
) = {
  abstract-page(
    titulo: titulo,
    conteudo: conteudo,
    palavras-chave: palavras-chave,
    rotulo-palavras-chave: rotulo-palavras-chave,
    referencia: referencia,
    idioma: idioma,
  )
}

/// Resenha conforme NBR 6028:2021 4.2
/// - conteudo: texto conciso sem enumeração de tópicos (sem limite de palavras, 4.2.2)
/// - referencia: referência do documento ou objeto analisado (obrigatória quando
///   publicada separadamente, 4.2.4)
/// - autor: nome do autor da resenha (outrem que não o autor da obra, 4.2.3)
/// - titulo: título da seção (padrão "RESENHA")
#let resenha(
  conteudo,
  referencia: none,
  autor: none,
  titulo: "RESENHA",
) = {
  context {
    let k = abnt-fator-titulo.get()
    let vao = 2 * k * 1.15em - (abnt-top-edge - abnt-bottom-edge)

    block(sticky: true, above: 0pt, below: vao, width: 100%, align(center)[
      #text(weight: "bold", size: 12pt, upper(titulo))
    ])

    if referencia != none {
      block(above: 0pt, below: vao, width: 100%)[
        #set par(
          leading: abnt-leading(1),
          spacing: abnt-leading(1),
          first-line-indent: 0pt,
          justify: false,
        )
        #referencia
      ]
    }

    set par(
      leading: abnt-leading(k),
      spacing: abnt-leading(k),
      justify: true,
    )

    conteudo

    if autor != none {
      block(above: vao, below: 0pt, width: 100%, align(right, autor))
    }
  }
}

/// Recensão (análise crítica, descritiva e/ou comparativa) conforme NBR 6028:2021 4.2
#let recensao(
  conteudo,
  referencia: none,
  autor: none,
  titulo: "RECENSÃO",
) = resenha(conteudo, referencia: referencia, autor: autor, titulo: titulo)
