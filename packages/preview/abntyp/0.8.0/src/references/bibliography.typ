// Integração com sistema de bibliografia do Typst
// Formatação automática ABNT via CSL (NBR 6023:2025 / NBR 10520:2023)

#import "../core/spacing.typ": abnt-leading, abnt-top-edge, abnt-bottom-edge

/// Configura bibliografia ABNT
///
/// Usa o arquivo CSL ABNT incluído no pacote para formatação automática
/// das referências conforme NBR 6023:2025.
///
/// COMO INFORMAR O .bib (importante):
/// Por uma limitação do Typst, um *caminho em string* passado a uma função de
/// pacote é resolvido em relação ao pacote, e não ao SEU documento — então o
/// arquivo ao lado do seu .typ não seria encontrado. A forma correta é passar
/// o conteúdo lido com `read(...)`, que resolve o caminho a partir do seu
/// documento:
/// ```typst
/// #abnt-bibliography(read("referencias.bib"))
/// ```
///
/// Parâmetros:
/// - arquivo: conteúdo do .bib via `read("arquivo.bib")` (recomendado),
///   ou `bytes` via `read(..., encoding: none)`. Uma string simples ainda é
///   aceita como caminho legado, mas resolve relativo ao pacote (desencorajado).
/// - titulo: título da seção (padrão: "REFERÊNCIAS")
/// - completa: se true, mostra todas as entradas; se false, apenas as citadas
/// - itens: (opcional) lista na ordem desejada, misturando chaves do .bib e
///   referências escritas à mão, para quando parte da lista não está no .bib:
///   `itens: (<silva2020>, [BRASIL. Ministério da Educação. ...], <souza2021>)`.
///   As chaves saem formatadas pelo CSL; o conteúdo sai como está. A ordem
///   (alfabética) fica por conta de quem monta a lista.
///
/// Como codificar no .bib (o Typst não lê todos os campos do BibTeX):
/// - capítulo de livro: `inbook` com `booktitle` e `editor` (não `incollection`)
/// - tese/dissertação: `publisher` (não `school`/`institution`) e `type` completo,
///   ex.: `type = {Tese (Doutorado em Física)}`; relatório/norma: `publisher`
/// - trabalho em evento: `booktitle = {Anais}`, `eventtitle`, `venue`,
///   `eventdate`, `publisher` (o CSL põe o evento em maiúsculas e `Anais [...]`)
/// - entidade como autor: caixa mista (`{{Organização Mundial da Saúde}}`)
/// - obra sem autoria: `shorttitle = {Primeira [...]}` para a chamada no texto
/// - mesmo sobrenome e ano: o CSL desambigua por iniciais `(Barbosa, C., 1958)`
///   no Typst 0.14; no 0.15 cai no sufixo `1958a`/`1958b`
/// - artigo com e-localização (NBR 6023:2025, 7.7.6): informe `eid = {e03304}`
///   (o `abnt-bibliography` mapeia `eid` para `type` -> CSL `genre`, preservando
///   zeros à esquerda e saindo sem prefixo após o volume: `v. 52, e03304, 2018.`)
///
/// Limitações conhecidas:
/// - O campo `subtitle` do BibTeX é DESCARTADO pelo Typst: escreva
///   `title = {Título: subtítulo}` (título e subtítulo saem juntos em negrito)
/// - Títulos sem autor: a primeira palavra deve estar em MAIÚSCULAS no .bib
/// - Legislação, jurisprudência, atos administrativos e documentos de cartório:
///   o Typst não tem campos para eles; escreva a referência à mão (NBR 6023, 7.11)
/// - Nomes que começam por letra acentuada vão para depois do Z na ordenação
/// - Obra sem data: a NBR 6023 (8.6.1.3) pede um ano estimado entre colchetes.
///   Informe `date = {1993?}` (sai `[1993?]` na lista e na chamada); só o campo
///   `date` aceita o `?` — `year = {1993?}` perde a interrogação. Sem data alguma,
///   o ABNTyp imprime _[s. d.]_ como marcador visível (forma tradicional, que a
///   6023:2025 não prevê): trate-o como lembrete de completar o .bib
/// - Ano aproximado: `date = {1960~}` sai `[1960?]`; para `[_ca._ 1960]` (_ca._
///   em itálico, Anexo B da NBR 6023:2025), escreva a referência à mão
/// - Mesmo autor e mesmo ano: as letras `a`/`b` seguem a ordem da primeira
///   citação no texto, e a lista acompanha as letras (NBR 10520, 6.1.6). Por isso
///   a lista não desempata pelo título (NBR 6023, 9.1): se quiser a ordem
///   alfabética, cite primeiro a obra cujo título vem antes
/// - Mesmo autor, anos diferentes, na mesma chamada: use
///   `#citar-anos(<souza2001>, <souza2002>)` → `(Souza, 2001, 2002)` (NBR 10520,
///   6.1.7); `@souza2001 @souza2002` gera `(Souza, 2001; Souza, 2002)`
/// - e-localização (`eid`): o mapeamento `eid` → `type` em `@article` é feito
///   por reescrita textual do `.bib` dentro de `abnt-bibliography()` (atua em
///   entradas `@article` iniciadas no começo da linha e não se aplica se
///   `abnt.csl` for chamado diretamente via `bibliography()`)
///   Por ser textual, `, type =` ou `, eid =` escrito DENTRO do valor de outro
///   campo do mesmo `@article` (ex.: numa `note`) também é reescrito
#let abnt-bibliography(arquivo, titulo: "REFERÊNCIAS", completa: false, itens: none) = {
  // Título da seção de referências
  heading(level: 1, numbering: none, titulo)

  // Configuração de parágrafo para referências (NBR 6023, 6.3): espaço simples,
  // alinhadas à margem esquerda (sem recuo e sem justificar) e separadas entre
  // si por uma linha em branco de espaço simples (spacing = passo de duas linhas
  // simples, ou seja, uma linha vazia entre as entradas). Idioma fixado em
  // pt-BR: sem a região o Typst escolhe pt-PT ("Acedido", "(eds..)").
  set text(
    lang: "pt",
    region: "BR",
    top-edge: abnt-top-edge,
    bottom-edge: abnt-bottom-edge,
  )
  set par(
    first-line-indent: 0pt,
    leading: abnt-leading(1),
    spacing: abnt-leading(2),
    justify: false,
  )

  // Resolução da fonte de referências:
  // - bytes  -> conteúdo lido com read(path, encoding: none)
  // - string com conteúdo (de read(path)) -> convertida em bytes
  // - string simples "arquivo.bib" -> caminho legado (relativo a ESTE módulo
  //   do pacote; prefira read(...) para que o caminho seja relativo ao seu .typ)
  if type(arquivo) == str and arquivo.ends-with(".bib") and not arquivo.contains("\n") {
    panic(
      "abnt-bibliography(): use read(\"" + arquivo + "\") em vez do caminho em string. "
        + "Um caminho em string seria resolvido relativo ao pacote, não ao seu documento.",
    )
  }

  // Hayagriva descarta o campo BibLaTeX `eid` (e-localização, NBR 6023:2025, 7.7.6)
  // e remove zeros à esquerda em `pages`/`number` (`e03304` -> `e3304`).
  // Em entradas `@article`, neutraliza eventual `type` preexistente (que o CSL não
  // imprime em artigos) e reescreve `eid =` para `type =` (CSL `genre`, literal).
  let mapear-eid(texto) = {
    if not texto.contains("@") {
      return texto
    }
    let blocos = texto
      .replace(regex("(?mi)^([ \t]*@[a-z]+[ \t]*[{(])"), m => "\u{001E}" + m.text)
      .split("\u{001E}")
    blocos.map(bloco => {
      if bloco.match(regex("(?i)^[\r\n \t]*@article[ \t]*[{(]")) != none {
        bloco
          .replace(
            regex("(?i)(,[ \t\r\n]*)type([ \t]*=)"),
            m => m.captures.at(0) + "x-abntyp-type" + m.captures.at(1),
          )
          .replace(
            regex("(?i)(,[ \t\r\n]*)eid([ \t]*=)"),
            m => m.captures.at(0) + "type" + m.captures.at(1),
          )
      } else {
        bloco
      }
    }).join()
  }

  let fonte = if type(arquivo) == bytes {
    bytes(mapear-eid(str(arquivo)))
  } else if type(arquivo) == str and (arquivo.contains("\n") or arquivo.contains("@")) {
    bytes(mapear-eid(arquivo))
  } else {
    arquivo
  }

  // No Typst 0.14+, sincroniza o conjunto de obras citadas entre o estilo principal
  // e os CSL auxiliares (abnt-frase/sem-par/ano) para que a desambiguação por
  // iniciais (6.1.5) e letras (6.1.6) funcione mesmo ao misturar `@chave` e `#pag()`.
  // Renderizado em `place` com `box(0pt, 0pt)` para não ocupar espaço nem afetar quebras.
  if sys.version >= version(0, 14, 0) {
    context {
      let chaves = query(cite).map(c => c.key).dedup()
      if chaves.len() > 0 {
        place(hide(box(width: 0pt, height: 0pt, clip: true)[
          #for k in chaves {
            cite(k, style: "abnt-frase.csl")
            cite(k, style: "abnt-sem-par.csl")
            cite(k, style: "abnt-ano.csl")
          }
        ]))
      }
    }
  }

  // O CSL ABNT (abnt.csl) é resolvido em relação a este arquivo do pacote
  if itens == none {
    bibliography(fonte, style: "abnt.csl", title: none, full: completa)
  } else {
    // Lista na ordem dada: cada chave vira a referência completa formatada
    // pelo CSL; a bibliografia real fica escondida (só fornece os dados).
    for item in itens {
      if type(item) == label { cite(item, form: "full") } else { item }
      parbreak()
    }
    place(hide(box(width: 0pt, height: 0pt, clip: true, bibliography(
      fonte,
      style: "abnt.csl",
      title: none,
      full: completa,
    ))))
  }
}

/// Configura citações para formato ABNT (OPCIONAL / retrocompatível).
///
/// As citações `@chave` já adotam automaticamente o estilo da bibliografia
/// declarada por `#referencias(...)` (que usa o CSL ABNT). Portanto, NÃO é
/// necessário chamar esta função --- o `@chave` funciona sozinho, bastando
/// haver um `#referencias(...)` no documento. Mantida apenas para que
/// documentos antigos com `#show: configurar-citacoes-abnt` continuem
/// compilando.
///
/// Exemplo (a função é dispensável):
/// ```typst
/// Conforme @silva2023, a formatação é importante.
/// Outros autores concordam @santos2022[p. 45].
///
/// #referencias("referencias.bib")
/// ```
///
/// Formato gerado pelo CSL ABNT (NBR 10520:2023, inicial maiúscula):
/// - No texto: (Silva, 2023)
/// - Com página: (Silva, 2023, p. 45)
/// - Autor na frase: Silva (2023) --- use #cite(<chave>, form: "prose")
/// - Múltiplas obras: (Santos, 2022; Silva, 2023) --- cite @a@b juntos
#let abnt-cite-setup(body) = body

/// Wrapper em português para abnt-cite-setup
///
/// Exemplo:
/// ```typst
/// #show: configurar-citacoes-abnt
/// ```
#let configurar-citacoes-abnt = abnt-cite-setup

/// Bibliografia ABNT simplificada (função wrapper)
///
/// Ideal para uso no final do documento. Informe o .bib com `read(...)` para
/// que o caminho seja resolvido a partir do SEU documento:
/// ```typst
/// #referencias(read("referencias.bib"))
/// ```
///
/// Parâmetros:
/// - arquivo: conteúdo do .bib via `read("arquivo.bib")` (recomendado)
/// - titulo: título da seção (padrão: "REFERÊNCIAS")
/// - completa: se true, mostra todas as entradas; se false, apenas as citadas
/// - itens: (opcional) lista na ordem desejada, misturando chaves do .bib e
///   referências escritas à mão, para quando parte da lista não está no .bib:
///   `itens: (<silva2020>, [BRASIL. Ministério da Educação. ...], <souza2021>)`.
///   As chaves saem formatadas pelo CSL; o conteúdo sai como está. A ordem
///   (alfabética) fica por conta de quem monta a lista.
#let referencias(arquivo, titulo: "REFERÊNCIAS", completa: false, itens: none) = {
  abnt-bibliography(arquivo, titulo: titulo, completa: completa, itens: itens)
}
