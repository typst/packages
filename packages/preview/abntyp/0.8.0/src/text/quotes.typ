// Citações conforme NBR 10520:2023

#import "../references/citation.typ": _abnt-cite-supplement
#import "../core/spacing.typ": abnt-leading, abnt-top-edge, abnt-bottom-edge

// Remove espaços das pontas em blocos multilinha ([ \n texto \n ]) para evitar “ texto ”
#let _trim-body(body) = {
  if type(body) == content and body.has("children") {
    let filhos = body.children
    while filhos.len() > 0 and filhos.first() == [ ] { filhos = filhos.slice(1) }
    while filhos.len() > 0 and filhos.last() == [ ] { filhos = filhos.slice(0, -1) }
    filhos.join()
  } else {
    body
  }
}

/// Citação direta curta (até 3 linhas)
/// Incorporada ao parágrafo, entre aspas duplas
///
/// Aceita parâmetros posicionais ou nomeados:
///   #citacao-curta("Silva", "2023", "45")[Texto]
///   #citacao-curta(autor: "Silva", ano: "2023")[Texto]
///   #citacao-curta()[Texto]
///
/// Com `.bib`: passe a chave como `autor` (label) para citar de verdade —
/// registra automaticamente na bibliografia e gera link clicável. Autor/ano
/// vêm do `.bib`; use `pagina:` nomeado (não posicional) nesse modo:
///   #citacao-curta(<silva2023>, pagina: "45")[Texto]
#let citacao-curta(
  autor: none,
  ano: none,
  pagina: none,
  volume: none,
  localizacao: none,
  grifo: none,
  traducao: none,
  ..args,
) = {
  let pos = args.pos()
  let body = pos.last()
  let rest = pos.slice(0, -1)
  if autor == none and rest.len() >= 1 { autor = rest.at(0) }
  if ano == none and rest.len() >= 2 { ano = rest.at(1) }
  if pagina == none and rest.len() >= 3 { pagina = rest.at(2) }
  [\u{201C}#_trim-body(body)\u{201D}]
  if type(autor) == label {
    [ ]
    cite(autor, form: "normal", supplement: _abnt-cite-supplement(volume: volume, pagina: pagina, localizacao: localizacao, grifo: grifo, traducao: traducao))
  } else {
    let tem-fonte = (
      autor != none or ano != none or pagina != none
        or volume != none or localizacao != none
        or grifo != none or traducao != none
    )
    if tem-fonte {
      // Sobrenome com apenas a inicial maiúscula (NBR 10520:2023);
      // a CAIXA ALTA da chamada era regra da NBR 10520:2002 (revogada).
      [ (]
      if autor != none { autor }
      if ano != none {
        if autor != none { [, ] }
        [#ano]
      }
      if volume != none { [, v. #volume] }
      if pagina != none { [, p. #pagina] }
      if localizacao != none { [, #localizacao] }
      if traducao != none { [, tradução #traducao] }
      if grifo != none { [, grifo #grifo] }
      [)]
    }
  }
}

/// Citação direta longa (mais de 3 linhas)
/// Recuo de 4 cm da margem esquerda, fonte tamanho 10, espaçamento simples
///
/// Aceita parâmetros posicionais ou nomeados:
///   #citacao-longa("Silva", "2023", "45-46")[Texto longo...]
///   #citacao-longa(autor: "Silva", ano: "2023")[Texto longo...]
///   #citacao-longa()[Texto longo...]
///
/// Com `.bib`: passe a chave como `autor` (label) para citar de verdade —
/// registra automaticamente na bibliografia e gera link clicável. Autor/ano
/// vêm do `.bib`; use `pagina:` nomeado (não posicional) nesse modo:
///   #citacao-longa(<silva2023>, pagina: "45-46")[Texto longo...]
#let citacao-longa(
  autor: none,
  ano: none,
  pagina: none,
  volume: none,
  localizacao: none,
  grifo: none,
  traducao: none,
  ponto: true,
  ..args,
) = {
  let pos = args.pos()
  let body = _trim-body(pos.last())
  let rest = pos.slice(0, -1)
  if autor == none and rest.len() >= 1 { autor = rest.at(0) }
  if ano == none and rest.len() >= 2 { ano = rest.at(1) }
  if pagina == none and rest.len() >= 3 { pagina = rest.at(2) }
  let de-bib = type(autor) == label
  let tem-fonte = (
    autor != none or ano != none or pagina != none
      or volume != none or localizacao != none
      or grifo != none or traducao != none
  )
  v(1em)
  pad(left: 4cm)[
    #set text(size: 10pt, top-edge: abnt-top-edge, bottom-edge: abnt-bottom-edge)
    #set par(
      leading: abnt-leading(1),
      spacing: abnt-leading(1),
      first-line-indent: 0pt,
      justify: true,
    )
    #body
    #if de-bib {
      [ ]
      cite(autor, form: "normal", supplement: _abnt-cite-supplement(volume: volume, pagina: pagina, localizacao: localizacao, grifo: grifo, traducao: traducao))
      if ponto [.]
    } else if tem-fonte {
      // Sobrenome com apenas a inicial maiúscula (NBR 10520:2023).
      [ (]
      if autor != none { autor }
      if ano != none {
        if autor != none { [, ] }
        [#ano]
      }
      if volume != none { [, v. #volume] }
      if pagina != none { [, p. #pagina] }
      if localizacao != none { [, #localizacao] }
      if traducao != none { [, tradução #traducao] }
      if grifo != none { [, grifo #grifo] }
      [)]
      if ponto [.]
    }
  ]
  v(1em)
}

/// Supressão de texto [...]
#let supressao = [[...]]

/// Interpolação de texto [texto]
#let interpolacao(texto) = {
  [\[#texto\]]
}

/// Destaque/ênfase em trecho de citação (aplica itálico ao trecho).
///
/// IMPORTANTE (NBR 10520:2023, 7.1.5): a INDICAÇÃO "grifo nosso" / "grifo
/// próprio" deve aparecer ao FINAL da citação, dentro dos parênteses, após a
/// página — ex.: (Souto, 1916, p. 46, grifo nosso). Por isso o indicador é
/// passado via o parâmetro `grifo:` da função de citação, e estas funções
/// apenas aplicam o itálico ao trecho destacado:
///   #citacao-curta("Souto", 1916, 46, grifo: "nosso")[A #grifo-nosso[clareza]...]
#let grifo-nosso(texto) = emph(texto)

/// Destaque já existente no original (itálico). Ver `grifo-nosso`;
/// a indicação final já é a da norma: `grifo: "nosso"` ou `grifo: "próprio"` na
/// função de citação (a edição de 2023 não tem "grifo do autor"; quando o texto
/// transcrito já vinha destacado, não é preciso indicar o grifo).
#let grifo-do-autor(texto) = emph(texto)

// Aliases curtos
#let ccurta = citacao-curta
#let clonga = citacao-longa
#let interp = interpolacao
#let gnosso = grifo-nosso
#let gautor = grifo-do-autor
