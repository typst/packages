// Configuração unificada ABNT para templates
// Combina página, fonte, espaçamento, listas, headings, indentação e rodapé
// em uma única chamada, eliminando duplicação entre templates.

#import "lists.typ": numeracao-enum
#import "spacing.typ": abnt-leading, abnt-top-edge, abnt-bottom-edge
#import "page.typ": abnt-fator-titulo

// Numeração progressiva limitada à seção quinária (NBR 6024:2012 4.1 b).
#let _numeracao-secoes(..nums) = {
  let n = nums.pos()
  if n.len() <= 5 { n.map(str).join(".") }
}

// Indicativo + título; da 2ª linha em diante o título fica sob a primeira letra do
// título (NBR 6024:2012 4.1 c, i; NBR 14724 5.2.2). Sem indicativo, só o título.
// Usa espaço inquebrável (`sym.space.nobreak`) e `justify: false` para alinhamento
// à esquerda sem esticar o espaço e preservando separação na extração de texto do PDF.
#let _abnt-titulo(it, caixa-alta: false) = {
  let corpo = if caixa-alta { upper(it.body) } else { it.body }
  if it.numbering != none {
    context {
      let indicativo = counter(heading).display()
      if indicativo != none and indicativo != "" {
        let largura = measure(indicativo + sym.space.nobreak).width
        par(hanging-indent: largura, justify: false)[#indicativo#sym.space.nobreak#corpo]
      } else {
        par(justify: false, corpo)
      }
    }
  } else { par(justify: false, corpo) }
}

// Um espaço em branco entre título e texto com fator `k` (1,5 na NBR 14724 5.2.2;
// 1 em documentos de espaço simples): passo baseline-to-baseline = 2 × k × 1,15em;
// descontando top-edge 0,7em, em 12pt produz 41,4pt (k=1,5) ou 27,6pt (k=1).
#let _vao(k) = 2 * k * 1.15em - (abnt-top-edge - abnt-bottom-edge)

// O `heading` nativo é `sticky` (não fica sozinho no pé da página), mas as regras abaixo o
// substituem; este bloco devolve a propriedade com `width: 100%` (para centralizar
// títulos sem indicativo na largura útil da página, NBR 6024 4.1 h) e vão calibrado.
#let _titulo-sticky(body, k: 1.5) = text(size: 12pt, block(sticky: true, width: 100%, above: _vao(k), below: _vao(k), body))

/// Aplica toda a configuração padrão ABNT ao documento.
///
/// Esta função reúne as regras comuns a todos os templates ABNT:
/// - Página A4 com margens 3cm/2cm
/// - Fonte (Times New Roman ou Arial), 12pt, português
/// - Parágrafos com espaçamento 1,5 e recuo de 1,25cm
/// - Listas com recuo de 2em
/// - Headings de 5 níveis conforme NBR 6024:2012
/// - Exclusão de indentação em headings, figuras, código, outline e termos
/// - Notas de rodapé com filete de 5cm
///
/// Parâmetros:
/// - fonte: família da fonte ("Times New Roman" ou "Arial")
/// - headings-numeracao: numeração dos headings (padrão: "1.1")
/// - level-1-pagebreak: se true, headings de nível 1 causam pagebreak (padrão: true)
/// - level-1-pagebreak-impar: se true, o pagebreak de nível 1 vai para página
///   ímpar (impressão frente-verso, NBR 14724)
/// - cor-links: cor dos links externos (URLs). Padrão `none`: texto preto
///   sublinhado (a NBR 14724 pede texto preto); use por exemplo `blue` para colorir
/// - enumeracao: "abnt" (padrão: alíneas a), b), c); subalíneas com travessão) ou
///   "latex" (1., a), i), A.)
/// - suplemento-nivel1: texto usado em referências cruzadas para headings de nível 1
///   (padrão: "Seção" — correto para TCC e artigos (NBR 14724 4.2.2 não admite
///   capítulos); use "Capítulo" para relatórios e livros)
#let with-abnt-setup(
  fonte: "Times New Roman",
  headings-numeracao: "1.1",
  level-1-pagebreak: true,
  level-1-pagebreak-impar: false,
  cor-links: none,
  enumeracao: "abnt",
  suplemento-nivel1: "Seção",
  fator-titulo: 1.5,
  reiniciar-notas: false,
  body,
) = {
  // Guarda o fator de espaçamento para títulos pré-textuais e sumário
  abnt-fator-titulo.update(fator-titulo)

  // Página A4 com margens ABNT
  set page(
    paper: "a4",
    margin: (
      top: 3cm,
      bottom: 2cm,
      left: 3cm,
      right: 2cm,
    ),
  )

  // Fonte padrão ABNT — com fallbacks para Mac, Windows, Linux e Typst.app.
  // "New Computer Modern" é embutida no compilador Typst e funciona em qualquer ambiente.
  let font-stack = if fonte == "Times New Roman" {
    ("Times New Roman", "Times", "Libertinus Serif", "New Computer Modern")
  } else if fonte == "Arial" {
    ("Arial", "Helvetica", "Liberation Sans", "New Computer Modern")
  } else {
    (fonte,)
  }

  set text(
    font: font-stack,
    size: 12pt,
    lang: "pt",
    region: "BR",
    top-edge: abnt-top-edge,
    bottom-edge: abnt-bottom-edge,
  )

  // Parágrafo com espaçamento 1,5 e recuo de 1,25cm
  set par(
    leading: abnt-leading(1.5),
    spacing: abnt-leading(1.5),
    justify: true,
    first-line-indent: (amount: 1.25cm, all: true),
  )

  // Listas e termos
  set list(indent: 2em, body-indent: 0.5em)
  // Listas numeradas (NBR 6024): alíneas a), b), c) e subalíneas com travessão
  // ("abnt", padrão) ou 1., a), i), A. ("latex"). Outra numeração:
  // #set enum(numbering: "1.", full: false)
  set enum(indent: 2em, body-indent: 0.5em, full: true, numbering: numeracao-enum(enumeracao))
  set terms(indent: 0em, hanging-indent: 2em, separator: [: ])

  // Headings conforme NBR 6024:2012 (numeração limitada até a seção quinária)
  let num-secoes = if headings-numeracao == "1.1" { _numeracao-secoes } else { headings-numeracao }
  set heading(numbering: num-secoes)
  show heading: set heading(supplement: "Seção")
  show heading.where(level: 1): set heading(supplement: suplemento-nivel1)

  // Seção primária (nível 1): MAIÚSCULAS, negrito
  show heading.where(level: 1): it => {
    if level-1-pagebreak {
      if level-1-pagebreak-impar { pagebreak(weak: true, to: "odd") } else { pagebreak(weak: true) }
    }
    if reiniciar-notas and it.numbering != none {
      counter(footnote).update(0)
    }
    // Sem indicativo numérico (referências, apêndices, anexos…): centralizado (14724 5.2.3)
    let titulo = text(weight: "bold", size: 12pt, _abnt-titulo(it, caixa-alta: true))
    _titulo-sticky(if it.numbering == none { align(center, titulo) } else { titulo }, k: fator-titulo)
  }

  // Seção secundária (nível 2): MAIÚSCULAS, regular
  show heading.where(level: 2): it => {
    _titulo-sticky(text(weight: "regular", size: 12pt, _abnt-titulo(it, caixa-alta: true)), k: fator-titulo)
  }

  // Seção terciária (nível 3): Minúsculas, negrito
  show heading.where(level: 3): it => {
    _titulo-sticky(text(weight: "bold", size: 12pt, _abnt-titulo(it, caixa-alta: false)), k: fator-titulo)
  }

  // Seção quaternária (nível 4): Minúsculas, regular
  show heading.where(level: 4): it => {
    _titulo-sticky(text(weight: "regular", size: 12pt, _abnt-titulo(it, caixa-alta: false)), k: fator-titulo)
  }

  // Seção quinária (nível 5): Minúsculas, itálico
  show heading.where(level: 5): it => {
    _titulo-sticky(text(weight: "regular", style: "italic", size: 12pt, _abnt-titulo(it, caixa-alta: false)), k: fator-titulo)
  }

  // Além da quinária (nível > 5): sem numeração progressiva (NBR 6024:2012 4.1 b)
  show heading: it => {
    if it.level > 5 {
      _titulo-sticky(text(weight: "regular", style: "italic", size: 12pt, _abnt-titulo(it, caixa-alta: false)), k: fator-titulo)
    } else { it }
  }

  // Links externos (URLs) visíveis como links: sublinhados, e coloridos se pedido.
  // Referências internas, citações e sumário continuam clicáveis sem estilo.
  show link: it => {
    if type(it.dest) == str {
      if cor-links == none { underline(it) } else { underline(text(fill: cor-links, it)) }
    } else { it }
  }

  // @rótulo para título sem numeração (apendice, anexo, titulo-sem-num) ou nível > 5
  // (cuja numeração retorna none pela NBR 6024:2012 4.1 b): vira link com o suplemento
  // (para títulos sem numeração) ou com o próprio título (evita "Seção " vazio).
  show ref: it => {
    let el = it.element
    if el != none and el.func() == heading {
      if el.numbering == none {
        let texto = if it.supplement != auto { it.supplement }
          else if el.supplement not in (auto, none) { el.supplement }
          else { el.body }
        link(el.location(), texto)
      } else {
        let ind = numbering(el.numbering, ..counter(heading).at(el.location()))
        if ind == none or ind == "" {
          let texto = if it.supplement != auto { it.supplement } else { el.body }
          link(el.location(), texto)
        } else { it }
      }
    } else { it }
  }

  // Parte (ver `parte()` em headings.typ): página própria, "Parte N: Título"
  show figure.where(kind: "parte"): it => {
    if level-1-pagebreak-impar { pagebreak(weak: true, to: "odd") } else { pagebreak(weak: true) }
    v(1fr)
    align(center, text(size: 16pt, weight: "bold", upper(it.supplement + [ ] + it.counter.display("1") + [: ] + it.caption.body)))
    v(1fr)
    pagebreak()
  }

  // Legenda (identificação) sempre acima de ilustrações e tabelas, com travessão
  // e em espaço simples (NBR 14724:2024 5.2, 5.8).
  // Nas ilustrações, o título acompanha a largura do `it.body` sem envolver o `figure`
  // em `layout` (preservando `placement: top / bottom / auto`).
  set figure.caption(position: top, separator: [~— ])
  show figure.caption: set par(
    leading: abnt-leading(1),
    spacing: abnt-leading(1),
    first-line-indent: 0pt,
  )
  show figure: it => {
    if it.kind == "parte" or it.kind == table {
      it
    } else {
      show figure.caption: cap => layout(avail => {
        let medido = measure(width: avail.width, it.body).width
        let largura = if medido > 0pt { calc.min(avail.width, medido) } else { avail.width }
        // Evita título espremido também em `figure(...)` avulsa (fora de `container()`).
        let linhas(w) = {
          let h = measure(block(width: w, cap)).height
          1 + (h - 0.7 * 12pt) / (1.15 * 12pt)
        }
        while linhas(largura) > 3.1 and largura < avail.width {
          largura = calc.min(avail.width, largura + 1cm)
        }
        block(width: largura, align(left, cap))
      })
      it
    }
  }

  // Tabela maior que a página continua na seguinte (IBGE 8.3); o figure não quebra por padrão
  show figure.where(kind: table): set block(breakable: true)

  // Exclusão de indentação em containers que não devem ser indentados
  show heading: set par(first-line-indent: 0pt, justify: false)
  show figure: set par(first-line-indent: 0pt)
  show raw.where(block: true): set par(first-line-indent: 0pt)
  show outline: set par(first-line-indent: 0pt)
  show terms: set par(first-line-indent: 0pt)

  // Notas de rodapé com filete de 5cm, fonte menor uniforme (10pt), espaço simples
  // e sem espaço extra entre notas (NBR 14724:2024 5.1, 5.2, 5.2.1; NBR 10520 cap. 8).
  // Em 10pt com top-edge 0.7em (7pt) e bottom-edge 0pt, gap: 4.5pt produz passo
  // baseline-to-baseline de 11.5pt entre notas consecutivas (= espaço simples exato).
  set footnote.entry(
    separator: line(length: 5cm, stroke: 0.5pt),
    gap: 4.5pt,
  )
  // Da 2ª linha em diante a nota fica sob a primeira letra, destacando o expoente
  show footnote.entry: it => context {
    set text(size: 10pt, top-edge: abnt-top-edge, bottom-edge: abnt-bottom-edge)
    set par(
      leading: abnt-leading(1),
      spacing: abnt-leading(1),
      first-line-indent: 0pt,
    )
    let numero = numbering(it.note.numbering, ..counter(footnote).at(it.note.location()))
    grid(
      columns: (auto, 1fr),
      column-gutter: 0.1em,
      link(it.note.location(), super(numero)),
      it.note.body,
    )
  }

  body
}
