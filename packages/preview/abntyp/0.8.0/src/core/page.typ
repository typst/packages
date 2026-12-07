// Configuração de página conforme NBR 14724:2024
// Formato A4 (21 cm x 29,7 cm)
// Margens: superior e esquerda 3 cm, inferior e direita 2 cm

/// Configuração padrão de página ABNT
/// - papel: formato do papel (default: "a4")
/// - margem-superior: margem superior (default: 3cm)
/// - margem-inferior: margem inferior (default: 2cm)
/// - margem-esquerda: margem esquerda (default: 3cm)
/// - margem-direita: margem direita (default: 2cm)
/// Uso: `#show: abnt-page-setup.with(margem-esquerda: 3cm)` (como todas as
/// funções `abnt-*-setup`, vale só se usada com `show:`)
#let abnt-page-setup(
  papel: "a4",
  margem-superior: 3cm,
  margem-inferior: 2cm,
  margem-esquerda: 3cm,
  margem-direita: 2cm,
  body,
) = {
  set page(
    paper: papel,
    margin: (
      top: margem-superior,
      bottom: margem-inferior,
      left: margem-esquerda,
      right: margem-direita,
    ),
  )
  body
}

/// Aplica configuração de página ABNT ao documento
#let with-abnt-page(body) = {
  set page(
    paper: "a4",
    margin: (
      top: 3cm,
      bottom: 2cm,
      left: 3cm,
      right: 2cm,
    ),
  )
  body
}

// Paginação
// - Elementos pré-textuais: contados mas não numerados (ou algarismos romanos minúsculos)
// - Elementos textuais e pós-textuais: algarismos arábicos, canto superior direito

/// Inicia paginação em algarismos arábicos
/// Usar no início da seção textual (Introdução)
#let start-arabic-numbering(body) = {
  counter(page).update(1)
  set page(numbering: "1")
  body
}

/// Configura paginação no canto superior direito (padrão ABNT)
#let abnt-page-numbering(body) = {
  set page(
    numbering: "1",
    number-align: top + right,
  )
  body
}

/// Paginação pré-textual (romanos minúsculos, opcional)
#let pretextual-numbering(body) = {
  set page(numbering: "i")
  body
}

/// Remove numeração de página (para capa, folha de rosto)
#let no-page-numbering(body) = {
  set page(numbering: none)
  body
}

/// Margens ABNT para impressão frente-verso (interna 3 cm, externa 2 cm) ou
/// somente anverso (esquerda 3 cm, direita 2 cm).
#let abnt-margens(frente-verso) = if frente-verso {
  (top: 3cm, bottom: 2cm, inside: 3cm, outside: 2cm)
} else {
  (top: 3cm, bottom: 2cm, left: 3cm, right: 2cm)
}

/// Página inicial da contagem na folha de rosto (padrão: 1; >1 para volume 2+,
/// NBR 14724:2024 5.3).
#let abnt-pagina-inicial = state("abnt-pagina-inicial", 1)

/// Define `abnt-pagina-inicial`, recusando número par em frente-verso (o anverso de
/// um novo volume é sempre ímpar, pois o verso da última folha do volume anterior conta).
#let abnt-definir-pagina-inicial(pagina-inicial, frente-verso: false) = {
  assert(
    type(pagina-inicial) == int and pagina-inicial >= 1,
    message: "pagina-inicial deve ser um inteiro >= 1",
  )
  if frente-verso and calc.even(pagina-inicial) {
    panic("pagina-inicial (" + str(pagina-inicial) + ") deve ser ímpar em impressão frente-verso: o anverso do novo volume segue o verso (par) da última folha do volume anterior.")
  }
  abnt-pagina-inicial.update(pagina-inicial)
}

/// Fator de espaçamento do documento para títulos e sumário (1.5 em trabalhos
/// acadêmicos; 1 em relatórios/artigos em espaço simples).
#let abnt-fator-titulo = state("abnt-fator-titulo", 1.5)

/// Número de página automático (NBR 14724 / NBR 10719).
/// Retorna conteúdo para usar em `header:` ou `footer:`.
/// - paginacao: "auto" (visível a partir da primeira seção primária numerada),
///   "todas" (desde a folha de rosto) ou "nenhuma"
/// - frente-verso: número alterna direita/esquerda (ímpar/par)
/// - centro: número centralizado (em vez de direita/esquerda)
///
/// A contagem começa na folha de rosto, marcada com o label <abnt-folha-rosto>
/// (ver `marcar-folha-rosto`); sem ela, começa na página 1.
/// - apos-sumario: (livro, NBR 6029) número visível só após o sumário,
///   marcado com <abnt-fim-sumario>, incluindo prefácio sem indicativo de seção
#let abnt-numero-pagina(paginacao: "auto", frente-verso: false, centro: false, apos-sumario: false) = {
  if paginacao == "nenhuma" { return auto }
  context {
    let atual = here().position().page
    let rosto = query(<abnt-folha-rosto>)
    let inicio = if rosto.len() > 0 { rosto.first().location().position().page } else { 1 }
    let textuais = query(heading.where(level: 1)).filter(h => h.numbering != none)
    let fim-sumario = query(<abnt-fim-sumario>)
    let primeira = if paginacao == "todas" { inicio } else if apos-sumario and fim-sumario.len() > 0 {
      fim-sumario.last().location().position().page + 1
    } else if textuais.len() > 0 {
      textuais.first().location().position().page
    } else { none }
    // Verso da folha de rosto (ficha catalográfica) e páginas/intervalos marcados como
    // não numerados (ex.: errata de uma ou mais páginas) não recebem número (14724 5.3, 4.2.1.2)
    let nao-numeradas = (query(<abnt-ficha>) + query(<abnt-nao-numerada>)).map(m => m.location().position().page)
    let inis = query(<abnt-nao-numerada-ini>).map(m => m.location().position().page)
    let fims = query(<abnt-nao-numerada-fim>).map(m => m.location().position().page + if m.func() == metadata { m.value } else { 0 })
    let em-faixa = inis.zip(fims).any(((a, b)) => atual >= a and atual <= b)
    if primeira != none and atual >= primeira and atual >= inicio and atual not in nao-numeradas and not em-faixa {
      let lado = if centro { center } else if frente-verso and calc.even(atual) { left } else { right }
      // Na folha de rosto (`atual == inicio`), o cabeçalho é avaliado antes de
      // `marcar-folha-rosto()` atualizar `counter(page)`: usar `abnt-pagina-inicial`.
      let num = if atual == inicio and rosto.len() > 0 {
        abnt-pagina-inicial.get()
      } else {
        counter(page).get().first()
      }
      align(lado, text(size: 10pt, str(num)))
    }
  }
}

/// Marca a folha de rosto: a contagem de páginas passa a valer `abnt-pagina-inicial`
/// (padrão 1) aqui. Com `primeiro: true` (livro: falsa folha de rosto e folha de
/// rosto), só a primeira chamada do documento reinicia a contagem.
#let marcar-folha-rosto(primeiro: false) = [
  #box(width: 0pt, height: 0pt) <abnt-folha-rosto>
  #if primeiro {
    context {
      let marcas = query(<abnt-folha-rosto>)
      if marcas.first().location().position().page == here().position().page {
        counter(page).update(abnt-pagina-inicial.get())
      }
    }
  } else {
    context counter(page).update(abnt-pagina-inicial.get())
  }
]

/// Impressão frente-verso, ligada por `normas-abnt(frente-verso: true)`.
#let abnt-frente-verso = state("abnt-frente-verso", false)

/// Indica se o cabeçalho automático de paginação (`abnt-numero-pagina`) está ativo.
#let abnt-paginacao-auto = state("abnt-paginacao-auto", false)

/// Abre o elemento pré-textual no anverso: em frente-verso, avança para a próxima
/// página ímpar (14724 5.1; 6027 4.1 b), deixando em branco o verso anterior. Sem
/// frente-verso não faz nada.
#let abre-anverso() = context {
  if abnt-frente-verso.get() { pagebreak(weak: true, to: "odd") }
}

/// Marca o verso da folha de rosto (ficha catalográfica): a página não pode ser
/// contada nem numerada (NBR 14724:2024 5.3). A folha seguinte continua a
/// numeração a partir da folha de rosto, tanto em anverso quanto em frente-verso.
#let marcar-ficha() = [
  #box(width: 0pt, height: 0pt) <abnt-ficha>
  #counter(page).update(n => n - 1)
]

/// Quebra de página (equivale a `pagebreak()`, com `para` em português).
/// - fraco: se true, só quebra se a página atual não estiver vazia
/// - para: "impar" ou "par" para avançar até a próxima página ímpar/par
///   (útil na impressão frente-verso)
#let quebra-pagina(fraco: false, para: none) = {
  if para == none {
    pagebreak(weak: fraco)
  } else {
    assert(
      para in ("impar", "par"),
      message: "quebra-pagina: 'para' deve ser \"impar\" ou \"par\"",
    )
    pagebreak(weak: fraco, to: if para == "impar" { "odd" } else { "even" })
  }
}
