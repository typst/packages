// Template para tese/dissertação/TCC conforme NBR 14724:2024

#import "../core/setup.typ": with-abnt-setup
#import "../core/page.typ": *
#import "../core/fonts.typ": *
#import "../core/spacing.typ": *
#import "../text/headings.typ": *
#import "../elements/cover.typ": *
#import "../elements/title-page.typ": *
#import "../elements/abstract.typ": *
#import "../elements/toc.typ": *
#import "../references/bibliography.typ": *

/// Template de formatação para trabalhos acadêmicos (tese, dissertação, TCC)
///
/// Configura página, fonte, parágrafos, headings e demais elementos visuais
/// conforme NBR 14724:2024. Os metadados do trabalho (título, autor, etc.)
/// devem ser definidos via dados().
///
/// Parâmetros:
/// - fonte: fonte a usar ("Times New Roman" ou "Arial")
/// - quebra-capitulo: se true, cada seção primária (nível 1) começa em nova
///   página (padrão: true, conforme NBR 14724). Use false para fluxo contínuo.
///   (A NBR 14724 4.2.2 não admite "capítulos": `@rótulo` de seção primária
///   produz "Seção N".)
/// - paginacao: numeração de páginas (padrão: "auto")
///   - "auto": NBR 14724 — a contagem começa na folha de rosto (a capa não
///     conta) e o número, em arábico, canto superior direito a 2 cm da borda,
///     só aparece a partir da primeira seção primária numerada (Introdução)
///   - "todas": número visível em todas as páginas a partir da folha de rosto
///   - "nenhuma": não insere numeração (use `#set page(numbering: ...)` você mesmo)
/// - frente-verso: impressão frente-verso (padrão: false). Se true: margens
///   espelhadas (anverso 3/2 cm esq./dir.; verso 2/3 cm), número no canto
///   superior direito em páginas ímpares e superior esquerdo em páginas pares,
///   e seções primárias e elementos pré-textuais (folha de rosto, dedicatória,
///   resumo, sumário…) iniciando em página ímpar; a ficha catalográfica fica no
///   verso da folha de rosto e não entra na contagem (14724 5.1 e 5.3). A
///   paridade é a da página do PDF (a que a impressora usa): página 1 = capa = anverso.
/// - enumeracao: "abnt" (padrão, NBR 6024: alíneas a), b), c); subalíneas com
///   travessão) ou "latex" (1., a), i), A.)
/// - cor-links: cor dos links externos (padrão: none = texto preto sublinhado)
/// - pagina-inicial: número da primeira folha na folha de rosto (padrão: 1; use >1
///   para volumes subsequentes de trabalhos em vários volumes, NBR 14724:2024 5.3)
/// - reiniciar-notas: se `true`, reinicia a numeração das notas de rodapé a cada
///   seção primária numerada (padrão: `false`, NBR 10520:2023 8.1/8.2)
/// - arquivo-bibliografia: caminho para arquivo .bib (opcional)
/// - titulo-bibliografia: título da seção de referências (padrão: "REFERÊNCIAS")
#let normas-abnt(
  fonte: "Times New Roman",
  quebra-capitulo: true,
  paginacao: "auto",
  frente-verso: false,
  pagina-inicial: 1,
  cor-links: none,
  enumeracao: "abnt",
  reiniciar-notas: false,
  arquivo-bibliografia: none,
  titulo-bibliografia: "REFERÊNCIAS",
  body,
) = {
  show: with-abnt-setup.with(
    fonte: fonte,
    level-1-pagebreak: quebra-capitulo,
    level-1-pagebreak-impar: frente-verso,
    cor-links: cor-links,
    enumeracao: enumeracao,
    reiniciar-notas: reiniciar-notas,
  )

  // Frente-verso: margens espelhadas (interna 3 cm, externa 2 cm)
  set page(margin: abnt-margens(frente-verso))

  // Paginação automática (NBR 14724:2024)
  set page(header: abnt-numero-pagina(paginacao: paginacao, frente-verso: frente-verso))

  // Nota: metadados do PDF (title, author) são definidos por dados().
  // Se o usuário não usar dados(), o PDF ficará sem metadados.

  // Frente-verso, página inicial e paginação automática: elementos consultam estes estados
  abnt-frente-verso.update(frente-verso)
  abnt-definir-pagina-inicial(pagina-inicial, frente-verso: frente-verso)
  abnt-paginacao-auto.update(paginacao != "nenhuma")

  // Conteúdo
  body

  // Bibliografia automática (se arquivo .bib fornecido)
  if arquivo-bibliografia != none {
    abnt-bibliography(arquivo-bibliografia, titulo: titulo-bibliografia)
  }
}

// Alias de retrocompatibilidade (0.1.2 usava abntcc)
#let abntcc = normas-abnt

/// Marca início da parte pré-textual (sem numeração visível).
/// Deve ser chamado após a capa, antes da folha de rosto.
/// A contagem inicia na folha de rosto conforme NBR 14724:2024.
#let pretextual() = {
  counter(page).update(1)
  set page(numbering: none)
}

/// Marca início da parte textual (compatibilidade legada).
/// Em `normas-abnt()` a paginação já é automática a partir da primeira seção
/// primária numerada — chamar `#textual()` não é mais necessário e não força
/// quebra de página. Para uso avulso sem `normas-abnt()`, use `#show: textual`.
#let textual(..args) = {
  if args.pos().len() > 0 {
    set page(numbering: "1", number-align: top + right)
    args.pos().first()
  }
}

/// Marca início da parte pós-textual (compatibilidade legada).
/// Em `normas-abnt()` a numeração continua automaticamente sem interrupção.
#let postextual(..args) = {
  if args.pos().len() > 0 {
    set page(numbering: "1", number-align: top + right)
    args.pos().first()
  }
}

/// Página de dedicatória
#let dedicatoria(conteudo) = {
  abre-anverso()
  set page(numbering: none)
  v(1fr)
  align(right)[
    #box(width: 50%)[
      #set par(first-line-indent: 0pt)
      #conteudo
    ]
  ]
  pagebreak()
}

/// Página de agradecimentos
#let agradecimentos(conteudo) = {
  abre-anverso()
  context {
    let k = abnt-fator-titulo.get()
    let vao = 2 * k * 1.15em - (abnt-top-edge - abnt-bottom-edge)
    block(sticky: true, above: 0pt, below: vao, width: 100%, align(center)[
      #text(weight: "bold", size: 12pt, "AGRADECIMENTOS")
    ])
  }
  conteudo
  pagebreak()
}

/// Epígrafe
#let epigrafe(citacao, autor) = {
  abre-anverso()
  set page(numbering: none)
  v(1fr)
  align(right)[
    #box(width: 50%)[
      #set par(first-line-indent: 0pt)
      \u{201C}#citacao\u{201D} \
      (#autor)
    ]
  ]
  pagebreak()
}

// Aliases curtos
#let dedica = dedicatoria
#let agradece = agradecimentos
