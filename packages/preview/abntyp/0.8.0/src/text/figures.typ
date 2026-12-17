// Figuras, quadros, tabelas e ilustrações conforme NBR 14724:2024 e IBGE

#import "../core/spacing.typ": abnt-leading, abnt-top-edge, abnt-bottom-edge

/// Configuração de figuras conforme ABNT
/// - Legenda na parte superior: tipo, número, traço, título
/// - Fonte na parte inferior
/// - Centralizadas
#let abnt-figure-setup(body) = {
  show figure: it => {
    set align(center)
    it
  }

  show figure.caption: it => {
    set text(size: 10pt)
    it
  }
  body
}

/// Container genérico para elementos com título, numeração e fonte (ABNT).
/// É a única forma de criar um `figure()` no ABNTyp.
/// O `suplemento` é inferido automaticamente a partir do `tipo`:
/// - `"imagem"` → "Figura" (padrão)
/// - `"tabela"` → "Tabela"
/// - `"quadro"` → "Quadro"
///
/// A fonte é obrigatória (NBR 14724 5.8; IBGE 4.2), inclusive em produção própria
/// (`fonte: [Elaborado pelo autor (2026).]`): sem `fonte:` (ou `origem:`) o container
/// aborta com uma mensagem. Para não imprimir fonte, passe `fonte: none` de propósito.
///
/// Uso:
/// ```typst
/// #container(legenda: "Meu título", origem: "O autor")[
///   #imagem(read("foto.png", encoding: none))
/// ]
/// ```
#let container(
  body,
  titulo: none,
  legenda: none,
  fonte: auto,
  origem: none,
  explicacao: none,
  nota: none,
  tipo: "imagem",
  suplemento: auto,
  posicao: "aqui",
  largura-titulo: auto,
  ..args,
) = {
  // `titulo` é o termo da NBR 14724:2024 5.8 (acima); `legenda` continua aceito por compatibilidade.
  let legenda = if titulo != none { titulo } else { legenda }
  // `fonte` é o nome preferido (como no LaTeX); `origem` continua aceito.
  let origem = if fonte != auto and fonte != none { fonte } else { origem }
  assert(
    fonte != auto or origem != none,
    message: "container(): informe a fonte (NBR 14724 5.8: obrigatória, mesmo em produção própria), "
      + "por exemplo `fonte: [Elaborado pelo autor (2026).]`. Para não imprimir fonte, passe `fonte: none`.",
  )

  // Posição: "aqui" (fixa, como [H] no LaTeX), "topo", "fundo" ou "auto" (flutuante)
  let placement = if posicao == "aqui" { none }
    else if posicao == "topo" { top }
    else if posicao == "fundo" { bottom }
    else if posicao == "auto" { auto }
    else { posicao }

  // Traduz strings em português para os tipos nativos do Typst.
  // Backward-compat: aceita também os tipos nativos `image` e `table`
  // (usados antes da renomeação para "imagem"/"tabela"), de modo que
  // código existente com `tipo: image` ou `tipo: table` continue funcionando.
  let resolved-kind = if tipo == "imagem" or tipo == image { image }
    else if tipo == "tabela" or tipo == table { table }
    else { tipo }

  let supp = if suplemento != auto { suplemento }
    else if resolved-kind == image { "Figura" }
    else if resolved-kind == table { "Tabela" }
    else if resolved-kind == "quadro" { "Quadro" }
    else { "Figura" }

  // Fonte, legenda explicativa (5.8) e nota ficam DENTRO do figure: o container
  // devolve um único `figure`, e assim `<label>` logo após o `#container(...)` e
  // `@label` funcionam. Tudo em espaço simples (5.2) e acompanhando as margens
  // da ilustração (5.8).
  let rodape-bloco(largura) = {
    if origem != none {
      block(width: largura, above: 0.6em, below: 0pt, align(left)[
        #set text(size: 10pt, top-edge: abnt-top-edge, bottom-edge: abnt-bottom-edge)
        #set par(leading: abnt-leading(1), spacing: abnt-leading(1), first-line-indent: 0pt)
        Fonte: #origem
      ])
    }
    if explicacao != none {
      block(width: largura, above: 0.4em, below: 0pt, align(left)[
        #set text(size: 10pt, top-edge: abnt-top-edge, bottom-edge: abnt-bottom-edge)
        #set par(leading: abnt-leading(1), spacing: abnt-leading(1), first-line-indent: 0pt)
        #explicacao
      ])
    }
    if nota != none {
      block(width: largura, above: 0.4em, below: 0pt, align(left)[
        #set text(size: 10pt, top-edge: abnt-top-edge, bottom-edge: abnt-bottom-edge)
        #set par(leading: abnt-leading(1), spacing: abnt-leading(1), first-line-indent: 0pt)
        Nota: #nota
      ])
    }
  }

  figure(
    if resolved-kind == table {
      // Tabelas podem quebrar entre páginas (IBGE 8.3): evitar `layout` que bloqueia quebra.
      body
      rodape-bloco(100%)
    } else {
      layout(avail => {
        let medido = measure(width: avail.width, body).width
        let largura = if largura-titulo != auto {
          calc.min(avail.width, largura-titulo)
        } else if medido > 0pt {
          calc.min(avail.width, medido)
        } else {
          avail.width
        }
        // Em ilustrações muito estreitas, alarga apenas o necessário para o título
        // não ultrapassar 3 linhas (evita colunas ilegíveis sem alargar figuras normais).
        if largura-titulo == auto and legenda != none {
          let amostra = text(size: 12pt, top-edge: abnt-top-edge, bottom-edge: abnt-bottom-edge, [#supp 00 — #legenda])
          let linhas(w) = {
            let h = measure(block(width: w, {
              set par(leading: abnt-leading(1), spacing: abnt-leading(1), first-line-indent: 0pt)
              amostra
            })).height
            1 + (h - 0.7 * 12pt) / (1.15 * 12pt)
          }
          while linhas(largura) > 3.1 and largura < avail.width {
            largura = calc.min(avail.width, largura + 1cm)
          }
        }
        body
        rodape-bloco(largura)
      })
    },
    caption: if legenda != none { figure.caption(position: top, legenda) },
    kind: resolved-kind,
    supplement: supp,
    ..if "placement" not in args.named() { (placement: placement) },
    ..args,
  )
}

/// Wrapper para `image()` em português.
///
/// Parâmetros nomeados:
/// - largura: largura (auto, relativa ou fração)
/// - altura: altura (auto, relativa ou fração)
/// - ajuste: modo de ajuste ("cobrir", "conter", "esticar")
/// - alternativo: texto alternativo para acessibilidade
/// - pagina: página do PDF a extrair (auto = primeira)
/// - formato: formato da imagem (auto ou string)
/// - escala: escala de renderização (auto ou string)
/// - icc: perfil de cor ICC (auto, string ou bytes)
/// - ..outros: parâmetros adicionais repassados a `image()`
///
/// O arquivo deve ser passado com `read(..., encoding: none)`: um caminho em
/// string seria resolvido relativo ao pacote, não ao seu documento.
///
/// Uso (dentro de um `container`):
/// ```typst
/// #container(legenda: "Logo", origem: "O autor")[
///   #imagem(read("logo.png", encoding: none), largura: 80%)
/// ]
/// ```
#let imagem(
  caminho,
  largura: auto,
  altura: auto,
  ajuste: "cobrir",
  alternativo: none,
  pagina: auto,
  formato: auto,
  escala: auto,
  icc: auto,
  ..outros,
) = {
  if type(caminho) == str {
    panic(
      "imagem(): use imagem(read(\"" + caminho + "\", encoding: none), ...). "
        + "Um caminho em string seria resolvido relativo ao pacote, não ao seu documento.",
    )
  }

  // Traduz valores de ajuste para o Typst
  let resolved-fit = if ajuste == "cobrir" { "cover" }
    else if ajuste == "conter" { "contain" }
    else if ajuste == "esticar" { "stretch" }
    else { ajuste }

  image(
    caminho,
    width: largura,
    height: altura,
    fit: resolved-fit,
    alt: alternativo,
    ..if pagina != auto { (page: pagina) },
    format: formato,
    scaling: escala,
    icc: icc,
    ..outros,
  )
}

/// Quadro: tabela textual com bordas fechadas (conforme IBGE).
/// Aceita os mesmos parâmetros de `table()`.
///
/// Uso (dentro de um `container`):
/// ```typst
/// #container(legenda: "Glossário", tipo: "quadro", origem: "O autor")[
///   #quadro(columns: 2,
///     [*Termo*], [*Definição*],
///     [Algoritmo], [Sequência finita de instruções],
///   )
/// ]
/// ```
#let quadro(..args) = {
  table(..args)
}

/// Fonte da figura (para usar avulso abaixo de um elemento)
#let fonte(conteudo) = {
  align(left)[
    #set text(size: 10pt, top-edge: abnt-top-edge, bottom-edge: abnt-bottom-edge)
    #set par(leading: abnt-leading(1), spacing: abnt-leading(1), first-line-indent: 0pt)
    Fonte: #conteudo
  ]
}

/// Nota da figura (para usar avulso abaixo de um elemento)
#let nota-figura(conteudo) = {
  align(left)[
    #set text(size: 10pt, top-edge: abnt-top-edge, bottom-edge: abnt-bottom-edge)
    #set par(leading: abnt-leading(1), spacing: abnt-leading(1), first-line-indent: 0pt)
    Nota: #conteudo
  ]
}
