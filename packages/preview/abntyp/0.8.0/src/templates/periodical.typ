// Template para publicacao periodica tecnica e/ou cientifica
// Conforme ABNT NBR 6021:2015

#import "../core/setup.typ": with-abnt-setup
#import "../core/page.typ": *
#import "../core/fonts.typ": *
#import "../core/spacing.typ": *
#import "../core/dates.typ": *
#import "../core/identifiers.typ": validate-issn, display-issn
#import "../references/abbreviations.typ": *
#import "article.typ": _cabecalho-artigo, _regras-artigo

// Dados do fasciculo, gravados por `periodical()`: a capa, a folha de rosto e a
// legenda os usam quando o parametro nao e informado (como `dados()` no TCC)
#let _per-meta = state("abnt-periodico", (:))
// Intervalo explicito passado a `periodical-title-page(paginas: ...)` (5.7.1.1),
// reaproveitado no rodape do verso da folha de rosto (5.7.1)
#let _per-paginas-rosto = state("abnt-per-paginas-rosto", none)

// Valor explicito ou, na falta, o do fasciculo (deve ser chamado dentro de `context`)
#let _per-resolve(explicito, chave, padrao: none) = if explicito != none {
  explicito
} else {
  _per-meta.get().at(chave, default: padrao)
}

// ISSN conforme NBR 6021:2015 4.1.1 a / 4.3.1.1 b / 5.4 e NBR 10525.
// Valida digito verificador para strings; para texto livre passe conteudo ([em obtencao]).
#let _per-issn(issn) = {
  if issn == none or issn == "" { none }
  else if type(issn) == str {
    assert(
      validate-issn(issn),
      message: "periodical(): ISSN \"" + issn + "\" inválido (NBR 10525: 8 caracteres no formato XXXX-XXXX com dígito verificador correto). Para texto livre passe conteúdo, como [em obtenção].",
    )
    display-issn(issn)
  } else {
    [ISSN #issn]
  }
}

// Validacao de algarismos arabicos para volume e numero (NBR 6021:2015 4.1.1 c, 5.2, 5.3 a).
// Aceita inteiro positivo ou string numerica / acumulada com barra obliqua ("1/3", "13/24" — 5.3 b/c).
#let _per-validar-arabico(valor, nome) = {
  if valor == none { return }
  if type(valor) == int {
    assert(valor >= 1, message: "periodical(): " + nome + " deve ser inteiro positivo em algarismos arábicos (NBR 6021:2015 5.2 / 5.3 a).")
  } else if type(valor) == str {
    let limpo = valor.trim()
    assert(
      limpo.match(regex("^[0-9]+(/[0-9]+)?$")) != none,
      message: "periodical(): " + nome + " \"" + valor + "\" deve ser em algarismos arábicos (ex.: 8 ou \"1/3\"; NBR 6021:2015 5.2 / 5.3).",
    )
  }
}

// Marcas de pagina para suprimir cabecalho/rodape em capas, folha de rosto
// e paginas em branco geradas por `pagebreak(to: "odd" | "even")` em frente-verso.
#let _per-marca-sem-moldura() = [#metadata(none) <abnt-per-sem-moldura>]
#let _per-marca-verso-rosto() = [#metadata(none) <abnt-per-verso-rosto>]
#let _per-verso-rosto() = {
  here().page() in query(<abnt-per-verso-rosto>).map(m => m.location().page())
}
#let _per-sem-moldura() = {
  let atual = here().page()
  let paginas(rotulo) = query(rotulo).map(m => m.location().page())
  // Da 3a capa em diante nada e numerado (5.6.2), mesmo que o conteudo da capa
  // transborde para outra pagina
  let capas = paginas(<abnt-per-terceira-capa>) + paginas(<abnt-per-quarta-capa>)
  atual in paginas(<abnt-per-sem-moldura>) or (capas.len() > 0 and atual >= calc.min(..capas)) or (
    (atual + 1) in paginas(<abnt-per-ini>)
      and atual not in paginas(<abnt-per-fim>)
      and atual not in paginas(<abnt-per-ini>)
  )
}

// Abre pagina fisica impar (impar: true) ou par (impar: false), marcando fim/inicio
// para que a eventual pagina em branco intermediaria fique sem cabecalho nem legenda.
#let _per-abre(impar) = {
  [#metadata(none) <abnt-per-fim>]
  pagebreak(weak: true, to: if impar { "odd" } else { "even" })
  [#metadata(none) <abnt-per-ini>]
}

// Ultima pagina numerada do fasciculo (exclui 3a e 4a capas, NBR 6021:2015 5.6.2).
#let _per-ultima-pagina() = {
  let fins = query(<abnt-per-fim-miolo>)
  if fins.len() > 0 {
    counter(page).at(fins.first().location()).first()
  } else {
    counter(page).final().first()
  }
}

// Data da edicao para legenda bibliografica (NBR 6021:2015 5.5.2, 5.7.2.4, Anexo A):
// "2014", "jan./mar. 2013", "set. 2014" ou "16 set. 2014".
#let _per-data(dia, mes-inicio, mes-fim, ano) = {
  let partes = ()
  if mes-inicio != none {
    if mes-fim != none {
      partes.push(format-month-range(mes-inicio, mes-fim))
    } else {
      if dia != none { partes.push(str(dia)) }
      partes.push(get-month-abbrev(mes-inicio))
    }
  }
  if ano != none { partes.push(str(ano)) }
  partes.join(" ")
}

// Legenda bibliografica (NBR 6021:2015 5.7.2):
// - formato "abreviado" (5.7.2.3 a): "R. bras. Biol., Cidade, v. 8, n. 2, p. 9-21, maio/ago. 2026."
// - formato "compacto"  (5.7.2.3 b): "R. bras. Biol., Cidade, 8(2):9-21, maio/ago. 2026."
// Omite v. / n. quando ausentes (ex.: periodicidade anual, 5.7.2.5 e/f) e inclui
// suplemento quando informado (5.4).
#let _per-legenda(
  titulo,
  local,
  volume,
  numero,
  paginas,
  data,
  titulo-abreviado: none,
  suplemento: none,
  formato: "abreviado",
) = {
  let tit = if titulo-abreviado != none { titulo-abreviado } else { abbreviate-title(titulo) }
  let partes = (tit,)
  if local != none and local != "" { partes.push(local) }

  if formato == "compacto" and volume != none {
    let desig = if numero != none {
      [#volume\(#numero\)]
    } else {
      [#volume]
    }
    if suplemento != none {
      desig = [#desig, #suplemento]
    }
    if paginas != none {
      partes.push([#desig:#paginas])
    } else {
      partes.push(desig)
    }
  } else {
    if volume != none { partes.push([v. #volume]) }
    if numero != none { partes.push([n. #numero]) }
    if suplemento != none { partes.push([#suplemento]) }
    if paginas != none { partes.push([p. #paginas]) }
  }

  if data != none and data != "" and data != [] { partes.push(data) }
  [#partes.join(", ").]
}

// Marca o inicio de um artigo ou secao (editorial, instrucoes para autores): serve ao
// sumario (titulo, subtitulo, titulo-en, titulos por idioma, autores, pagina) e a legenda (intervalo de
// paginas da secao) e reinicia a numeracao das secoes, que recomeca a cada artigo
#let _per-marca(titulo, subtitulo: none, titulo-en: none, titulos: (:), autores: (), listar: true) = {
  counter(heading).update(0)
  [#metadata((
    titulo: titulo,
    subtitulo: subtitulo,
    titulo-en: titulo-en,
    titulos: titulos,
    autores: autores,
    listar: listar,
  )) <abnt-per-secao>]
}

/// Template principal para fasciculo de periodico
/// Conforme ABNT NBR 6021:2015
///
/// Parametros:
/// - titulo: titulo do periodico
/// - subtitulo: subtitulo (opcional)
/// - titulo-abreviado: titulo abreviado oficial para a legenda bibliografica (5.7.2.1);
///   se `none`, abrevia automaticamente com `abbreviate-title(titulo)`
/// - issn: numero ISSN (validado conforme NBR 10525 quando string)
/// - volume: numero do volume em algarismos arabicos (5.2); para texto livre passe conteudo
/// - numero: numero do fasciculo em algarismos arabicos, ou acumulado ex. "1/3" (5.3);
///   para fasciculos especiais sem numero arabico, passe conteudo (ex.: `numero: [esp.]`)
/// - suplemento: indicacao de suplemento (5.4; exibido na capa, folha de rosto e legenda)
/// - ano: ano de publicacao
/// - mes-inicio: mes inicial (1-12)
/// - mes-fim: mes final (1-12, opcional para periodo)
/// - dia: dia da edicao (opcional; periodicidade inferior a mensal, com um so mes)
/// - local: cidade de publicacao por extenso (5.7.2.2)
/// - editora: editora (informativo: nenhum elemento do template a imprime)
/// - instituicao: instituicao responsavel (impressa na capa, 4.1.1 e)
/// - doi: identificador DOI (informativo; o DOI de cada artigo vai em `periodical-article(doi:)`)
/// - pagina-inicial: numero da pagina em que o fasciculo comeca (padrao: 1). A
///   numeracao e sequencial do primeiro ao ultimo fasciculo do volume (NBR 6021 5.6):
///   informe aqui a pagina seguinte a ultima do fasciculo anterior (em frente-verso, se o
///   fasciculo anterior terminou em pagina impar com verso em branco antes da 3a capa,
///   considere a paridade para que a folha de rosto seguinte abra em numero impar). As
///   capas nao sao numeradas (5.6.2); a folha de rosto leva `pagina-inicial`.
/// - formato-legenda: "abreviado" (padrao, 5.7.2.3 a: `v. 5, n. 6, p. 100-122`) ou
///   "compacto" (5.7.2.3 b: `5(6):100-122`)
/// - frente-verso: se `true`, aplica margens espelhadas (3cm interna / 2cm externa —
///   escolha de projeto grafico do template, NBR 6021:2015 5.1), numero de pagina no
///   canto superior externo (direita nas impares, esquerda nas pares), folha de rosto em
///   pagina impar e quarta capa em pagina par (inserindo 3a capa vazia se omitida)
/// - fonte: fonte a usar
/// - enumeracao: "abnt" (padrao: alineas a), b), c); subalineas com travessao) ou
///   "latex" (1., a), i), A.)
/// - reiniciar-notas: se `true`, reinicia notas de rodape por secao primaria
#let periodical(
  titulo: "",
  subtitulo: none,
  titulo-abreviado: none,
  issn: none,
  volume: none,
  numero: none,
  suplemento: none,
  ano: datetime.today().year(),
  mes-inicio: none,
  mes-fim: none,
  dia: none,
  local: none,
  editora: none,
  instituicao: none,
  doi: none,
  pagina-inicial: 1,
  formato-legenda: "abreviado",
  frente-verso: false,
  fonte: "Times New Roman",
  enumeracao: "abnt",
  reiniciar-notas: false,
  body,
) = {
  _per-validar-arabico(volume, "volume")
  _per-validar-arabico(numero, "numero")
  let _ = _per-issn(issn)

  // Configuracao do documento
  set document(
    title: titulo,
  )

  show: with-abnt-setup.with(
    fonte: fonte,
    level-1-pagebreak: false,
    enumeracao: enumeracao,
    reiniciar-notas: reiniciar-notas,
  )

  // Margens (escolha de projeto grafico do template, NBR 6021:2015 5.1), paginacao em
  // 10pt uniforme (5.6) e legenda bibliografica no rodape em todas as paginas do fasciculo (5.7.1)
  set page(
    margin: if frente-verso {
      (top: 3cm, bottom: 2cm, inside: 3cm, outside: 2cm)
    } else {
      (top: 3cm, bottom: 2cm, left: 3cm, right: 2cm)
    },
    numbering: none,
    header: context {
      if _per-sem-moldura() or _per-verso-rosto() { return }
      let alinhamento = if frente-verso and calc.even(here().page()) { left } else { right }
      align(alinhamento, text(size: 10pt, str(counter(page).get().first())))
    },
    footer: context {
      if _per-sem-moldura() { return }
      let data = _per-data(dia, mes-inicio, mes-fim, ano)

      let paginas = if _per-verso-rosto() {
        // Verso da folha de rosto: legenda do fasciculo como um todo (NBR 6021:2015 5.7.1 + 5.7.1.1)
        let pag-explicito = _per-paginas-rosto.get()
        if pag-explicito != none {
          pag-explicito
        } else {
          let fim = _per-ultima-pagina()
          if fim > pagina-inicial { str(pagina-inicial) + "-" + str(fim) } else { str(pagina-inicial) }
        }
      } else {
        // Intervalo de paginas do artigo ou secao corrente (5.7.1.2 e): da marca que
        // comecou ate esta pagina ate a pagina anterior a da marca seguinte, sempre
        // limitado a ultima pagina numerada do fasciculo (exclui 3a/4a capas e branco
        // intermediario em frente-verso, 5.6.2).
        let atual = counter(page).get().first()
        let ultima = _per-ultima-pagina()
        let inicios = query(<abnt-per-secao>).map(m => counter(page).at(m.location()).first())
        let ate-aqui = inicios.filter(n => n <= atual)
        if ate-aqui.len() > 0 {
          let inicio = ate-aqui.last()
          let seguintes = inicios.filter(n => n > atual)
          let fim = if seguintes.len() > 0 {
            calc.min(ultima, calc.max(inicio, seguintes.first() - 1))
          } else {
            ultima
          }
          if fim > inicio { str(inicio) + "-" + str(fim) } else { str(inicio) }
        } else {
          str(atual)
        }
      }

      set text(size: 10pt)
      set align(left)
      _per-legenda(
        titulo,
        local,
        volume,
        numero,
        paginas,
        data,
        titulo-abreviado: titulo-abreviado,
        suplemento: suplemento,
        formato: formato-legenda,
      )
    },
  )

  counter(page).update(pagina-inicial)

  _per-meta.update((
    titulo: titulo,
    subtitulo: subtitulo,
    titulo-abreviado: titulo-abreviado,
    issn: issn,
    volume: volume,
    numero: numero,
    suplemento: suplemento,
    ano: ano,
    mes-inicio: mes-inicio,
    mes-fim: mes-fim,
    dia: dia,
    local: local,
    instituicao: instituicao,
    pagina-inicial: pagina-inicial,
    formato-legenda: formato-legenda,
    frente-verso: frente-verso,
  ))

  body
}

/// Primeira capa do fasciculo conforme NBR 6021:2015 4.1.1
/// Nao recebe numeracao de paginas (5.6.2).
///
/// Parametros (os que ficarem `none` valem o que foi dado a `periodical()`):
/// - titulo: titulo do periodico por extenso (4.1.1 b)
/// - subtitulo: subtitulo (opcional, 4.1.1 b)
/// - issn: numero ISSN (obrigatorio, canto superior direito, 4.1.1 a)
/// - volume: numero do volume em algarismos arabicos (4.1.1 c, 5.2)
/// - numero: numero do fasciculo em algarismos arabicos (4.1.1 c, 5.3)
/// - ano: ano civil em algarismos arabicos (4.1.1 d, 5.5.1)
/// - mes-inicio: mes inicial (1-12, impresso por extenso, 5.5.1.1)
/// - mes-fim: mes final (1-12, opcional; ligado por barra obliqua, 5.5.1.1)
/// - dia: dia (periodicidade inferior a mensal; data completa conforme NBR 5892, 4.1.1 d / 5.5.1.2)
/// - instituicao: instituicao responsavel (4.1.1 e)
/// - logo: logomarca (opcional, 4.1.1 e)
/// - suplemento: indicacao de suplemento (opcional, 4.1.1 f, 5.4)
#let periodical-cover(
  titulo: none,
  subtitulo: none,
  issn: none,
  volume: none,
  numero: none,
  ano: none,
  dia: none,
  mes-inicio: none,
  mes-fim: none,
  instituicao: none,
  logo: none,
  suplemento: none,
) = {
  _per-validar-arabico(volume, "volume")
  _per-validar-arabico(numero, "numero")
  _per-marca-sem-moldura()

  context {
    let titulo = _per-resolve(titulo, "titulo", padrao: "")
    let subtitulo = _per-resolve(subtitulo, "subtitulo")
    let issn = _per-resolve(issn, "issn")
    let volume = _per-resolve(volume, "volume")
    let numero = _per-resolve(numero, "numero")
    let ano = _per-resolve(ano, "ano")
    let dia = _per-resolve(dia, "dia")
    let mes-inicio = _per-resolve(mes-inicio, "mes-inicio")
    let mes-fim = _per-resolve(mes-fim, "mes-fim")
    let instituicao = _per-resolve(instituicao, "instituicao")
    let suplemento = _per-resolve(suplemento, "suplemento")
    let pag-ini = _per-meta.get().at("pagina-inicial", default: 1)

    // ISSN no canto superior direito (4.1.1 a)
    let issn-fmt = _per-issn(issn)
    if issn-fmt != none {
      place(top + right)[
        #text(size: 10pt, issn-fmt)
      ]
    }

    v(2cm)

    // Logomarca (4.1.1 e)
    if logo != none {
      align(center)[#logo]
      v(1cm)
    }

    // Titulo e subtitulo por extenso (4.1.1 b)
    align(center)[
      #text(weight: "bold", size: 16pt, upper(titulo))
      #if subtitulo != none {
        linebreak()
        text(size: 14pt, subtitulo)
      }
    ]

    v(1fr)

    // Indicacao de suplemento (4.1.1 f, 5.4)
    if suplemento != none {
      align(center)[
        #text(size: 12pt, suplemento)
      ]
      v(1em)
    }

    // Volume, numero e data (4.1.1 c/d, 5.2, 5.3, 5.5.1)
    let blocos = ()
    if volume != none { blocos.push([v. #volume]) }
    if numero != none { blocos.push([n. #numero]) }
    let data-capa = if mes-inicio != none {
      if mes-fim != none {
        [#month-names.at(mes-inicio - 1)/#month-names.at(mes-fim - 1) #ano]
      } else if dia != none {
        [#dia de #month-names.at(mes-inicio - 1) de #ano]
      } else {
        [#month-names.at(mes-inicio - 1) #ano]
      }
    } else if ano != none {
      [#ano]
    } else { none }
    if data-capa != none { blocos.push(data-capa) }

    if blocos.len() > 0 {
      align(center, text(size: 12pt, blocos.join(h(1em))))
    }

    // Instituicao responsavel (4.1.1 e)
    if instituicao != none {
      v(1em)
      align(center, text(size: 12pt, instituicao))
    }

    v(2cm)
    // Capas nao recebem numeracao de paginas (5.6.2): prepara contador para que a
    // proxima pagina (miolo) receba `pagina-inicial`
    counter(page).update(pag-ini - 1)
  }
}

/// Segunda capa do fasciculo (verso da primeira capa)
/// Conforme NBR 6021:2015 4.1.2 (autoridades, conselho editorial, anuncios etc.)
/// Nao recebe numeracao de paginas (5.6.2).
#let periodical-second-cover(conteudo) = {
  pagebreak(weak: true)
  _per-marca-sem-moldura()
  set par(first-line-indent: 0pt)
  conteudo
  context {
    let pag-ini = _per-meta.get().at("pagina-inicial", default: 1)
    counter(page).update(pag-ini - 1)
  }
}

/// Folha de rosto do fasciculo (anverso)
/// Conforme NBR 6021:2015 4.3.1.1 e 5.7.1.1
///
/// Parametros (os que ficarem `none` valem o que foi dado a `periodical()`):
/// - titulo: titulo do periodico por extenso (4.3.1.1 a)
/// - subtitulo: subtitulo (opcional, 4.3.1.1 a)
/// - titulo-abreviado: titulo abreviado para a legenda (opcional, 5.7.2.1)
/// - issn: numero ISSN, colocado logo acima da legenda bibliografica (4.3.1.1 b)
/// - volume: numero do volume
/// - numero: numero do fasciculo
/// - suplemento: indicacao de suplemento (5.4)
/// - paginas: intervalo de paginas do fasciculo (ex: "1-154"); se omitido, e calculado
///   da pagina desta folha ate a ultima pagina numerada do fasciculo (5.7.1.1 e)
/// - ano: ano
/// - mes-inicio: mes inicial
/// - mes-fim: mes final (opcional)
/// - dia: dia da edicao (opcional)
/// - local: cidade de publicacao
/// - formato-legenda: "abreviado" ou "compacto" (5.7.2.3)
#let periodical-title-page(
  titulo: none,
  subtitulo: none,
  titulo-abreviado: none,
  issn: none,
  volume: none,
  numero: none,
  suplemento: none,
  paginas: none,
  ano: none,
  dia: none,
  mes-inicio: none,
  mes-fim: none,
  local: none,
  formato-legenda: none,
) = {
  _per-validar-arabico(volume, "volume")
  _per-validar-arabico(numero, "numero")

  context {
    if _per-meta.get().at("frente-verso", default: false) {
      _per-abre(true)
    } else {
      pagebreak(weak: true)
    }
    let pag-ini = _per-meta.get().at("pagina-inicial", default: 1)
    counter(page).update(pag-ini)
  }

  // Sem cabecalho nem rodape: a legenda completa desta folha ja esta no corpo (5.7.1.1)
  _per-marca-sem-moldura()
  if paginas != none { _per-paginas-rosto.update(paginas) }

  context {
    let titulo = _per-resolve(titulo, "titulo", padrao: "")
    let subtitulo = _per-resolve(subtitulo, "subtitulo")
    let titulo-abreviado = _per-resolve(titulo-abreviado, "titulo-abreviado")
    let issn = _per-resolve(issn, "issn")
    let volume = _per-resolve(volume, "volume")
    let numero = _per-resolve(numero, "numero")
    let suplemento = _per-resolve(suplemento, "suplemento")
    let ano = _per-resolve(ano, "ano")
    let dia = _per-resolve(dia, "dia")
    let mes-inicio = _per-resolve(mes-inicio, "mes-inicio")
    let mes-fim = _per-resolve(mes-fim, "mes-fim")
    let local = _per-resolve(local, "local")
    let formato = _per-resolve(formato-legenda, "formato-legenda", padrao: "abreviado")
    let inicio = counter(page).get().first()
    let fim = _per-ultima-pagina()
    let paginas = if paginas != none { paginas } else if fim > inicio {
      str(inicio) + "-" + str(fim)
    } else {
      str(inicio)
    }

    // Titulo e subtitulo com destaque (4.3.1.1 a)
    align(center)[
      #text(weight: "bold", size: 14pt, upper(titulo))
      #if subtitulo != none {
        linebreak()
        text(size: 12pt, subtitulo)
      }
    ]

    if suplemento != none {
      v(1em)
      align(center, text(size: 11pt, suplemento))
    }

    v(2cm)

    // ISSN colocado logo acima da legenda bibliografica (4.3.1.1 b)
    let issn-fmt = _per-issn(issn)
    if issn-fmt != none {
      align(center)[
        #text(size: 10pt, issn-fmt)
      ]
    }

    v(1cm)

    // Legenda bibliografica completa do fasciculo (4.3.1.1 c, 5.7.1.1)
    align(center)[
      #set par(first-line-indent: 0pt)
      #text(size: 10pt)[
        #_per-legenda(
          titulo,
          local,
          volume,
          numero,
          paginas,
          _per-data(dia, mes-inicio, mes-fim, ano),
          titulo-abreviado: titulo-abreviado,
          suplemento: suplemento,
          formato: formato,
        )
      ]
    ]

    v(1fr)
  }
}

/// Verso da folha de rosto
/// Conforme NBR 6021:2015 4.3.1.2
///
/// Parametros:
/// - ano-copyright: ano do copyright (4.3.1.2.1)
/// - detentor-copyright: detentor dos direitos (4.3.1.2.1)
/// - direitos-reproducao: autorizacao de reproducao (4.3.1.2.2)
/// - outros-formatos: outros suportes disponiveis (4.3.1.2.3)
/// - alteracoes: alteracoes ou irregularidades na edicao da publicacao (4.3.1.2)
/// - catalogacao: dados internacionais de catalogacao-na-publicacao (4.3.1.2.4)
/// - creditos: creditos e corpo editorial (4.3.1.2.5)
/// - outras-informacoes: outras informacoes de carater permanente (4.3.1.2.6)
#let periodical-title-page-verso(
  ano-copyright: none,
  detentor-copyright: none,
  direitos-reproducao: none,
  outros-formatos: none,
  alteracoes: none,
  catalogacao: none,
  creditos: none,
  outras-informacoes: none,
) = {
  pagebreak(weak: true)
  // Sem numero no cabecalho, mas mantem legenda do fasciculo no rodape (5.7.1)
  _per-marca-verso-rosto()
  set text(size: 10pt, top-edge: abnt-top-edge, bottom-edge: abnt-bottom-edge)
  set par(first-line-indent: 0pt, leading: abnt-leading(1), spacing: abnt-leading(1))

  // Copyright (4.3.1.2.1): "© 2001 IBICT"
  if ano-copyright != none and detentor-copyright != none {
    [© #ano-copyright #detentor-copyright]
    v(1em)
  }

  // Autorizacao de reproducao (4.3.1.2.2)
  if direitos-reproducao != none {
    direitos-reproducao
    v(1em)
  }

  // Outros suportes (4.3.1.2.3)
  if outros-formatos != none {
    outros-formatos
    v(1em)
  }

  // Alteracoes ou irregularidades na edicao (4.3.1.2)
  if alteracoes != none {
    alteracoes
    v(1em)
  }

  // Creditos (4.3.1.2.5)
  if creditos != none {
    creditos
    v(1em)
  }

  // Outras informacoes (4.3.1.2.6)
  if outras-informacoes != none {
    outras-informacoes
    v(1em)
  }

  v(1fr)

  // Dados internacionais de catalogacao-na-publicacao (4.3.1.2.4)
  if catalogacao != none {
    align(center)[
      #box(
        width: 12cm,
        stroke: 0.5pt,
        inset: 0.5cm,
      )[
        #catalogacao
      ]
    ]
  }
}

// Rotulo da 3a capa no sumario, por idioma (capas nao recebem numero, 5.6.2)
#let _per-rotulos-terceira-capa = (
  pt: "3ª capa",
  en: "3rd cover",
  es: "3.ª de cubierta",
  fr: "3e de couverture",
)

/// Sumario do fasciculo
/// Conforme NBR 6021:2015 4.3.3 e NBR 6027: uma entrada por artigo (titulo,
/// subtitulo, autores e pagina inicial), mais editorial e instrucoes para autores;
/// secoes internas dos artigos nao entram.
/// Para versao do sumario em lingua estrangeira (4.3.3), chame logo apos o sumario
/// principal com `periodical-toc(titulo: "CONTENTS", idioma: "en")`.
///
/// Titulo de cada entrada no sumario estrangeiro: `titulos.at(idioma)` da secao, se
/// houver; senao `titulo-en` (so para `idioma: "en"`); senao o titulo original.
/// Secoes impressas na 3a capa (instrucoes para autores, 4.5.2) aparecem com o rotulo
/// `rotulo-terceira-capa` em vez de numero (5.6.2); `auto` escolhe pelo idioma
/// (pt, en, es, fr; outros idiomas usam o ingles).
#let periodical-toc(
  titulo: "SUMÁRIO",
  idioma: "pt",
  rotulo-terceira-capa: auto,
) = {
  pagebreak(weak: true)
  if idioma == "pt" {
    [#metadata("pt") <abnt-per-sumario>]
  } else {
    context {
      let antes = query(selector(<abnt-per-sumario>).before(here()))
      assert(
        antes.len() > 0,
        message: "periodical-toc(): a versão do sumário em língua estrangeira deve ser inserida após o sumário na língua do texto (NBR 6021:2015 4.3.3).",
      )
    }
  }
  align(center)[
    #text(weight: "bold", size: 12pt, upper(titulo))
  ]

  v(1.5em)

  // A propria pagina do sumario conta como secao (legenda), mas nao e listada
  _per-marca(titulo, listar: false)

  context {
    set par(first-line-indent: 0pt, justify: false, leading: abnt-leading(1), spacing: abnt-leading(1))
    let rotulo-c3 = if rotulo-terceira-capa != auto { rotulo-terceira-capa } else {
      _per-rotulos-terceira-capa.at(idioma, default: _per-rotulos-terceira-capa.en)
    }
    for m in query(<abnt-per-secao>).filter(m => m.value.listar) {
      let entrada = m.value
      // Depois do fim do miolo (marca gravada pela 3a capa) a secao esta na 3a capa,
      // qualquer que seja a pagina em que comece
      let na-capa = query(selector(<abnt-per-fim-miolo>).before(m.location())).len() > 0
      let pagina = if na-capa { rotulo-c3 } else { counter(page).at(m.location()).first() }
      let autores = if entrada.autores.len() > 0 { entrada.autores.map(a => a.name).join("; ") } else { "" }
      let titulos = entrada.at("titulos", default: (:))
      let texto-titulo = if idioma != "pt" and idioma in titulos {
        titulos.at(idioma)
      } else if idioma == "en" and entrada.titulo-en != none {
        entrada.titulo-en
      } else if entrada.subtitulo != none {
        [#entrada.titulo: #entrada.subtitulo]
      } else {
        entrada.titulo
      }
      link(m.location())[
        #texto-titulo
        #if autores != "" { linebreak(); autores }
        #box(width: 1fr, repeat[.])
        #pagina
      ]
      parbreak()
    }
  }
}

/// Editorial
/// Conforme NBR 6021:2015 4.3.4 (deve preceder os elementos textuais)
#let editorial(
  titulo: "EDITORIAL",
  titulo-en: "EDITORIAL",
  titulos: (es: "EDITORIAL", fr: "ÉDITORIAL"),
  conteudo,
) = {
  pagebreak(weak: true)
  context {
    let artigos-antes = query(selector(<abnt-per-artigo>).before(here()))
    assert(
      artigos-antes.len() == 0,
      message: "editorial(): o editorial deve preceder os elementos textuais (NBR 6021:2015 4.3.4).",
    )
  }
  _per-marca(titulo, titulo-en: titulo-en, titulos: titulos)
  heading(level: 1, numbering: none, titulo)
  conteudo
}

/// Legenda bibliografica completa
/// Conforme NBR 6021:2015 5.7.2
///
/// Parametros:
/// - titulo: titulo do periodico (sera abreviado se `titulo-abreviado` for `none`)
/// - titulo-abreviado: titulo abreviado oficial (opcional, 5.7.2.1)
/// - local: cidade por extenso (5.7.2.2)
/// - volume: numero do volume em algarismos arabicos (5.2)
/// - numero: numero do fasciculo em algarismos arabicos (5.3)
/// - suplemento: indicacao de suplemento (opcional, 5.4)
/// - paginas: paginas (ex: "1-154" para fasciculo, "9-21" para artigo, 5.6.1)
/// - mes-inicio: mes inicial (1-12)
/// - mes-fim: mes final (1-12, opcional)
/// - dia: dia da edicao (opcional; so com um mes)
/// - ano: ano
/// - formato: "abreviado" (5.7.2.3 a) ou "compacto" (5.7.2.3 b)
#let bibliographic-legend(
  titulo: "",
  titulo-abreviado: none,
  local: "",
  volume: none,
  numero: none,
  suplemento: none,
  paginas: none,
  mes-inicio: none,
  mes-fim: none,
  dia: none,
  ano: none,
  formato: "abreviado",
) = {
  _per-validar-arabico(volume, "volume")
  _per-validar-arabico(numero, "numero")
  text(size: 10pt)[
    #_per-legenda(
      titulo,
      local,
      volume,
      numero,
      paginas,
      _per-data(dia, mes-inicio, mes-fim, ano),
      titulo-abreviado: titulo-abreviado,
      suplemento: suplemento,
      formato: formato,
    )
  ]
}

/// Artigo em periodico
/// Conforme NBR 6022:2018 (integrado com NBR 6021:2015 4.4)
///
/// Cada artigo inicia em pagina nova (com `pagebreak(weak: true)`), vira uma entrada
/// do sumario (`periodical-toc()`), reinicia a numeracao das secoes e equacoes e tem
/// a legenda bibliografica com o seu intervalo de paginas.
#let periodical-article(
  titulo: "",
  subtitulo: none,
  titulo-en: none,
  titulos: (:),
  autores: (),
  resumo: none,
  palavras-chave: (),
  resumo-en: none,
  palavras-chave-en: (),
  submissao: none,
  aprovacao: none,
  doi: none,
  body,
) = {
  pagebreak(weak: true)
  [#metadata(none) <abnt-per-artigo>]
  _per-marca(titulo, subtitulo: subtitulo, titulo-en: titulo-en, titulos: titulos, autores: autores)
  counter(math.equation).update(0)

  show: _regras-artigo

  _cabecalho-artigo(
    titulo: titulo,
    subtitulo: subtitulo,
    titulo-en: titulo-en,
    autores: autores,
    resumo: resumo,
    palavras-chave: palavras-chave,
    resumo-en: resumo-en,
    palavras-chave-en: palavras-chave-en,
    submissao: submissao,
    aprovacao: aprovacao,
    doi: doi,
  )

  // Corpo do artigo
  body
}

/// Instrucoes editoriais para autores
/// Conforme NBR 6021:2015 4.5.2 (ultima pagina numerada do fasciculo ou terceira capa)
/// - titulos: titulo por idioma para os sumarios estrangeiros (ex.: `(es: "...")`)
#let author-guidelines(
  titulo: "INSTRUÇÕES PARA AUTORES",
  titulo-en: "AUTHOR GUIDELINES",
  titulos: (es: "INSTRUCCIONES PARA LOS AUTORES", fr: "INSTRUCTIONS AUX AUTEURS"),
  conteudo,
) = {
  // Dentro da 3a capa (4.5.2) as instrucoes seguem na propria capa, sem quebra de pagina
  context {
    if query(selector(<abnt-per-terceira-capa>).before(here())).len() == 0 {
      pagebreak(weak: true)
    }
  }
  _per-marca(titulo, titulo-en: titulo-en, titulos: titulos)
  context {
    assert(
      query(selector(<abnt-per-quarta-capa>).before(here())).len() == 0,
      message: "author-guidelines(): as instruções editoriais para os autores devem ser impressas na última página numerada do fascículo ou na terceira capa, não na quarta capa (NBR 6021:2015 4.5.2).",
    )
    let depois = query(selector(<abnt-per-secao>).after(here()))
    assert(
      depois.len() == 0,
      message: "author-guidelines(): as instruções editoriais para os autores devem ser impressas na última página numerada do fascículo ou na terceira capa (NBR 6021:2015 4.5.2).",
    )
  }
  heading(level: 1, numbering: none, titulo)
  set par(first-line-indent: 0pt)
  conteudo
}

/// Terceira capa do fasciculo
/// Conforme NBR 6021:2015 4.1.3 (objetivos, instrucoes para autores, anuncios)
/// Nao recebe numeracao de paginas nem legenda bibliografica (5.6.2).
#let periodical-third-cover(conteudo) = {
  [#metadata(none) <abnt-per-fim-miolo>]
  context {
    if _per-meta.get().at("frente-verso", default: false) {
      _per-abre(true)
    } else {
      pagebreak(weak: true)
    }
  }
  [#metadata(none) <abnt-per-terceira-capa>]
  _per-marca-sem-moldura()
  set par(first-line-indent: 0pt)
  conteudo
}

/// Quarta capa do fasciculo
/// Conforme NBR 6021:2015 4.1.4 (comentarios, lancamentos, anuncios etc.)
/// Nao recebe numeracao de paginas nem legenda bibliografica (5.6.2).
/// Em frente-verso, se nenhuma terceira capa foi inserida, abre uma terceira capa
/// em branco (pagina impar) antes da quarta capa (pagina par), evitando que a quarta
/// capa caia no verso da ultima folha do miolo (NBR 6021:2015 3.1, 4.1).
#let periodical-back-cover(conteudo) = {
  [#metadata(none) <abnt-per-fim-miolo>]
  context {
    if _per-meta.get().at("frente-verso", default: false) {
      if query(<abnt-per-terceira-capa>).len() == 0 {
        _per-abre(true)
        _per-marca-sem-moldura()
      }
      _per-abre(false)
    } else {
      pagebreak(weak: true)
    }
  }
  [#metadata(none) <abnt-per-quarta-capa>]
  _per-marca-sem-moldura()
  set par(first-line-indent: 0pt)
  conteudo
}

/// Suplemento de periodico
/// Conforme NBR 6021:2015 5.4
///
/// Parametros:
/// - titulo-principal: titulo completo do periodico principal
/// - titulo-suplemento: titulo do suplemento
/// - volume: volume do periodico principal
/// - ano: ano
/// - issn: ISSN do periodico principal
#let supplement-info(
  titulo-principal: "",
  titulo-suplemento: "",
  volume: none,
  ano: none,
  issn: none,
) = {
  _per-validar-arabico(volume, "volume")
  let issn-fmt = _per-issn(issn)
  let partes = ([Suplemento de: #titulo-principal],)
  if volume != none { partes.push([v. #volume]) }
  if ano != none { partes.push([#ano]) }
  text(size: 10pt)[
    #partes.join(", ").
    #if titulo-suplemento != "" { [ #titulo-suplemento] }
    #if issn-fmt != none { [ #issn-fmt] }
  ]
}
