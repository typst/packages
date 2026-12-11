// Template para Poster Tecnico e Cientifico conforme ABNT NBR 15437:2006
//
// Estrutura (secao 4):
// - 4.1 Titulo (obrigatorio) - parte superior
// - 4.2 Subtitulo (opcional) - diferenciado tipograficamente ou separado por :
// - 4.3 Autor (obrigatorio) - autoria pessoal ou entidade, logo abaixo do titulo
//       (Nota: em trabalhos academicos, pode(m) ser mencionado(s) o(s) orientador(es))
// - 4.4 Informacoes complementares (opcional) - instituicao, local (cidade/estado/pais),
//       endereco postal/eletronico, data e demais informacoes relevantes
// - 4.5 Resumo (opcional) - conforme NBR 6028, ate 100 palavras, seguido das palavras-chave
// - 4.6 Conteudo (obrigatorio) - ideias centrais em texto/tabelas (IBGE)/ilustracoes
// - 4.7 Referencias (opcional) - conforme NBR 6023
//
// Regras gerais (secao 5):
// - 5.1 Suporte: impresso ou meio eletronico
// - 5.2 Dimensoes recomendadas para poster impresso: largura 0,60 m a 0,90 m; altura 0,90 m a 1,20 m
// - 5.3 Projeto grafico de responsabilidade do autor; legivel a pelo menos 1 m de distancia

#import "../elements/abstract.typ": _formatar-palavras-chave, _texto-plano, _exigir-paragrafo-unico
#import "../core/spacing.typ": abnt-leading, abnt-top-edge, abnt-bottom-edge

// ---------------------------------------------------------------------------
// Apoio interno
// ---------------------------------------------------------------------------

// Cor de destaque e tamanho minimo do poster: `poster()` e `academic-poster()` gravam
// aqui e `poster-section`, `poster-highlight`, `poster-figure` e `poster-references` os usam.
#let _poster-cor = state("abnt-poster-cor", rgb("#003366"))
#let _poster-tam-min = state("abnt-poster-tam-min", 20pt)

// Menor tamanho de letra do poster (texto secundario: afiliacao, contato, referencias)
#let _poster-piso(tamanho, minimo: 20pt) = calc.max(minimo, tamanho)

// `none` -> (); lista -> ela mesma; valor único (string, dicionário) -> lista de um item
#let _poster-lista(x) = if x == none { () } else if type(x) == array { x } else { (x,) }

// Nome do autor (texto, ou dicionário com name/nome)
#let _poster-nome(a) = if type(a) == dictionary {
  if "name" in a { a.name } else if "nome" in a { a.nome } else {
    panic("autores: falta a chave \"name\" (ou \"nome\") em " + repr(a))
  }
} else { a }

// Afiliação do autor (dicionário com affiliation/afiliacao) ou none
#let _poster-afiliacao(a) = if type(a) == dictionary {
  a.at("affiliation", default: a.at("afiliacao", default: none))
} else { none }

// Texto preto ou branco, o que contrasta com a cor dada
#let _poster-contraste(cor) = {
  let (r, g, b) = rgb(cor).components(alpha: false)
  let luz = 0.2126 * (r / 100%) + 0.7152 * (g / 100%) + 0.0722 * (b / 100%)
  if luz > 0.6 { black } else { white }
}

// Verifica se o conteudo do poster esta vazio ou contem apenas espacos/quebras (4.6)
#let _poster-conteudo-vazio(x) = {
  if x == none { true }
  else if type(x) == str { x.trim() == "" }
  else if type(x) == content {
    let f = x.func()
    if f in ([ ].func(), linebreak, parbreak, v, h, colbreak, pagebreak) { true }
    else if x.has("text") { x.text.trim() == "" }
    else if x.has("children") { x.children.all(_poster-conteudo-vazio) }
    else { false }
  } else { false }
}

// Valida elementos obrigatorios e dimensoes positivas (NBR 15437:2006 4.1, 4.3, 4.6).
// Nota: a secao 5.3 exige legibilidade a 1 m mas nao fixa tamanho minimo em pontos,
// portanto o template nao impoe limite arbitrario a `tamanho-corpo` / `tamanho-titulo`.
#let _poster-validar(funcao, titulo, autores, largura, altura, body) = {
  let titulo-ok = titulo != none and _texto-plano(titulo).trim() != ""
  assert(
    titulo-ok,
    message: funcao + "(): informe o titulo (NBR 15437:2006 4.1: o título é obrigatório).",
  )
  assert(
    autores.len() > 0,
    message: funcao + "(): informe ao menos um autor, pessoal ou entidade (NBR 15437:2006 4.3: o autor é obrigatório).",
  )
  for a in autores {
    let nome = _poster-nome(a)
    let nome-ok = nome != none and _texto-plano(nome).trim() != ""
    assert(
      nome-ok,
      message: funcao + "(): todo autor deve ter nome não vazio (NBR 15437:2006 4.3).",
    )
  }
  assert(
    not _poster-conteudo-vazio(body),
    message: funcao + "(): o conteúdo do pôster é obrigatório (NBR 15437:2006 4.6).",
  )
  assert(
    largura > 0cm and altura > 0cm,
    message: funcao + "(): largura e altura devem ser positivas.",
  )
}

// Configuracao comum de `poster()` e `academic-poster()`: documento, pagina,
// texto, paragrafo, titulos e legendas. Usada como `show: _poster-base.with(...)`.
#let _poster-base(
  titulo,
  autores,
  largura,
  altura,
  fundo,
  fonte,
  tamanho-corpo,
  tamanho-minimo,
  cor-destaque,
  cor-texto,
  body,
) = {
  // Configuracao do documento
  set document(
    title: titulo,
    author: if autores.len() > 0 { autores.map(_poster-nome).join(", ") } else { () },
  )

  // Configuracao de pagina para poster
  set page(
    width: largura,
    height: altura,
    margin: 2cm,
    fill: fundo,
  )

  // Configuracao de fonte
  set text(
    font: fonte,
    size: tamanho-corpo,
    fill: cor-texto,
    lang: "pt",
    region: "BR",
  )

  // Configuracao de paragrafo
  set par(
    leading: 1.2em,
    justify: true,
    first-line-indent: 0pt,
  )

  // Ilustrações e tabelas: identificação em cima, "Figura 1 – Título" (NBR 15437 4.6)
  set figure.caption(position: top, separator: [ – ])

  // Configuracao de headings para poster
  show heading.where(level: 1): it => {
    v(0.5em)
    text(
      weight: "bold",
      size: tamanho-corpo * 1.5,
      fill: cor-destaque,
      upper(it.body),
    )
    v(0.5em)
  }

  show heading.where(level: 2): it => {
    v(0.3em)
    text(
      weight: "bold",
      size: tamanho-corpo * 1.2,
      it.body,
    )
    v(0.3em)
  }

  _poster-cor.update(cor-destaque)
  _poster-tam-min.update(tamanho-minimo)

  body
}

// Título e subtítulo: o título leva os dois pontos (se já não terminar com pontuação)
// e o subtítulo vem na linha seguinte, em tamanho menor (NBR 15437:2006 4.2: diferenciado
// tipograficamente ou separado por dois pontos)
#let _poster-titulo(titulo, subtitulo, tamanho, cor) = {
  let sep = if subtitulo == none { none }
    else if _texto-plano(titulo).trim().ends-with(regex("[:?!.]")) { none }
    else { ":" }
  text(weight: "bold", size: tamanho, fill: cor)[#upper(titulo)#sep]
  if subtitulo != none {
    linebreak()
    text(size: tamanho * 0.6)[#subtitulo]
  }
}

// Autores (em negrito, separados por vírgula) e, abaixo, as afiliações: cada
// instituição distinta recebe um número, na ordem em que aparece, e o autor leva
// o número da sua
#let _poster-autores(autores, tam-autor, tam-afiliacao) = {
  if autores.len() == 0 { return }
  let afiliacoes = ()
  for a in autores {
    let af = _poster-afiliacao(a)
    if af != none and af not in afiliacoes { afiliacoes.push(af) }
  }
  text(size: tam-autor)[
    #autores.map(a => {
      text(weight: "bold", _poster-nome(a))
      let af = _poster-afiliacao(a)
      if af != none { super(str(afiliacoes.position(x => x == af) + 1)) }
    }).join[, ]
  ]
  if afiliacoes.len() > 0 {
    linebreak()
    v(0.5cm)
    text(size: tam-afiliacao)[
      #for (i, af) in afiliacoes.enumerate() {
        super(str(i + 1))
        af
        linebreak()
      }
    ]
  }
}

// Cabeçalho (centralizado, sem justificar nem hifenizar): título (4.1), subtítulo (4.2),
// autores (4.3), orientador(es) (4.3 Nota) e informações complementares (4.4: instituição,
// departamento, local, data e contato). Textos secundários não ficam abaixo de 20 pt
// (NBR 15437:2006 5.3: legível a 1 m).
#let _poster-cabecalho(
  titulo,
  subtitulo,
  autores,
  orientador,
  instituicao,
  departamento,
  local,
  data,
  contato,
  tamanho-corpo,
  tamanho-titulo,
  tamanho-minimo,
  cor-destaque,
) = {
  set par(justify: false)
  set text(hyphenate: false)

  _poster-titulo(titulo, subtitulo, tamanho-titulo, cor-destaque)

  v(1cm)

  _poster-autores(autores, tamanho-corpo * 1.3, _poster-piso(tamanho-corpo * 0.9, minimo: tamanho-minimo))

  let orientadores = _poster-lista(orientador)
  if orientadores.len() > 0 {
    linebreak()
    let rotulo = if orientadores.len() > 1 { "Orientadores: " } else { "Orientador: " }
    text(size: tamanho-corpo)[#rotulo#orientadores.join(", ")]
  }

  if instituicao != none {
    v(0.3cm)
    text(size: tamanho-corpo, instituicao)
  }

  if departamento != none {
    linebreak()
    text(size: _poster-piso(tamanho-corpo * 0.9, minimo: tamanho-minimo), departamento)
  }

  let local-data = (local, data).filter(x => x != none)
  if local-data.len() > 0 {
    linebreak()
    text(size: _poster-piso(tamanho-corpo * 0.85, minimo: tamanho-minimo), local-data.join(" — "))
  }

  if contato != none {
    linebreak()
    text(size: _poster-piso(tamanho-corpo * 0.8, minimo: tamanho-minimo), contato)
  }
}

// Resumo em caixa conforme NBR 15437:2006 4.5 e NBR 6028:2021:
// parágrafo único, até 100 palavras, seguido das palavras-chave separadas por "; "
// e finalizadas por ponto.
#let _poster-resumo(texto-resumo, palavras-chave, cor-destaque, tamanho-corpo) = {
  if texto-resumo != none {
    _exigir-paragrafo-unico(texto-resumo, funcao: "poster (resumo)")
    let plano = _texto-plano(texto-resumo).trim()
    let n-palavras = if plano == "" { 0 } else {
      plano.split(regex("\s+")).filter(w => w.match(regex("[\p{L}\p{N}]")) != none).len()
    }
    assert(
      n-palavras <= 100,
      message: "poster(): o resumo deve ter até 100 palavras (NBR 15437:2006 4.5; encontradas " + str(n-palavras) + ").",
    )
    let kw-formatado = _formatar-palavras-chave(palavras-chave)
    assert(
      kw-formatado != none,
      message: "poster(): o resumo deve ser seguido das palavras-chave (NBR 15437:2006 4.5; NBR 6028:2021 4.2).",
    )
    box(
      width: 100%,
      inset: 1em,
      fill: cor-destaque.lighten(90%),
      radius: 5pt,
    )[
      #set text(fill: black)
      #text(weight: "bold", size: tamanho-corpo * 1.1)[RESUMO]
      #linebreak()
      #v(0.3em)
      #texto-resumo
      #v(0.5em)
      #text(weight: "bold")[Palavras-chave: ]#kw-formatado
    ]
    v(1cm)
  }
}

// Conteúdo em colunas. O Typst enche a 1ª coluna até o fim da página antes de
// passar à 2ª; com `equilibrar`, a altura das colunas é a do conteúdo dividida
// pelo número de colunas (medida com `measure`), mais uma folga de 4 linhas, e
// o conteúdo se reparte por igual (as seções partem entre colunas). Se esse
// conteúdo não cabe na página, as colunas seguem o enchimento normal.
#let _poster-colunas(num-colunas, equilibrar, tamanho-corpo, body) = {
  let gutter = 2 * tamanho-corpo
  if num-colunas == 1 or not equilibrar {
    return columns(num-colunas, gutter: gutter, body)
  }
  block(height: 0pt, above: 0pt, below: 0pt)[#metadata(none) <abnt-poster-inicio-corpo>]
  layout(size => {
    let largura = (size.width - (num-colunas - 1) * gutter) / num-colunas
    let h = measure(width: largura, body).height / num-colunas + 4 * 1.2 * tamanho-corpo
    // Desconta o espaco ja ocupado pelo cabecalho e resumo na pagina 1
    let marcas = query(<abnt-poster-inicio-corpo>)
    let restante = if marcas.len() > 0 {
      let loc = marcas.first().location().position()
      if loc.page > 1 { 0pt } else { size.height - (loc.y - 2cm) }
    } else { size.height }
    if h >= restante {
      columns(num-colunas, gutter: gutter, body)
    } else {
      block(width: 100%, height: h, breakable: false, columns(num-colunas, gutter: gutter, body))
    }
  })
}

// Logotipo reduzido, se preciso, para caber em `largura` x `altura` (mantém a proporção)
#let _poster-logo(logo, largura, altura) = layout(_ => {
  let m = measure(logo)
  let k = calc.min(1, largura / m.width, altura / m.height)
  scale(k * 100%, reflow: true, logo)
})

/// Template principal para Poster Cientifico conforme NBR 15437:2006
///
/// O pôster é UMA folha: o conteúdo que passar da altura vira uma segunda página,
/// sem aviso (ajuste `tamanho-corpo`, `num-colunas` ou o texto).
///
/// Parametros:
/// - titulo: titulo do poster (obrigatorio; NBR 15437 4.1). Sai em maiúsculas,
///   centralizado, sem justificar nem hifenizar
/// - subtitulo: subtitulo (opcional); vai na linha seguinte ao título, que leva
///   os dois pontos
/// - autores: lista de autores (obrigatorios pela NBR 15437 4.3); cada um é um
///   texto ou um dicionário `(name: "...", affiliation: "...")`. Um autor só
///   pode ser passado sem lista. As afiliações saem numeradas por instituição
///   distinta
/// - instituicao: instituicao principal (4.4)
/// - local: cidade, estado e/ou pais (opcional, 4.4)
/// - data: data de apresentacao ou elaboracao (opcional, 4.4)
/// - contato: informacoes de contato (endereco postal e/ou eletronico, 4.4)
/// - texto-resumo: resumo em paragrafo unico com ate 100 palavras (NBR 15437:2006 4.5,
///   NBR 6028:2021); exige `palavras-chave`
/// - palavras-chave: palavras-chave (lista ou um texto so); saem separadas por
///   "; " e finalizadas por ponto
/// - num-colunas: numero de colunas para o conteudo (padrao: 3)
/// - equilibrar-colunas: se true (padrao), reparte o conteudo por igual entre as
///   colunas; com false, a 1ª coluna enche ate o fim da pagina (use `colbreak()`
///   para escolher onde a coluna muda)
/// - largura: largura do poster (padrao: 90cm; a NBR 15437:2006 5.2 recomenda de
///   0,60 m a 0,90 m para poster impresso; em meio eletronico, 5.1, e livre)
/// - altura: altura do poster (padrao: 120cm; a NBR 15437:2006 5.2 recomenda de
///   0,90 m a 1,20 m para poster impresso; em meio eletronico, 5.1, e livre)
/// - fonte: fonte a usar
/// - tamanho-titulo: tamanho da fonte do titulo (padrao: 72pt)
/// - tamanho-corpo: tamanho da fonte do corpo (padrao: 24pt; para poster impresso,
///   recomenda-se >= 20pt para legibilidade a 1 m, NBR 15437:2006 5.3)
/// - tamanho-minimo: piso para textos secundarios — afiliacao, contato, fonte e
///   referencias (padrao: 20pt; reduza em posteres eletronicos de tela menor)
/// - fundo: cor de fundo (opcional)
/// - cor-texto: cor do texto corrido (padrao: preto); com fundo escuro use um tom
///   claro. A caixa do resumo e `poster-highlight` tem fundo claro e texto preto
/// - cor-destaque: cor de destaque (opcional); `poster-section` e `poster-highlight`
///   a herdam
#let poster(
  titulo: "",
  subtitulo: none,
  autores: (),
  instituicao: none,
  local: none,
  data: none,
  contato: none,
  texto-resumo: none,
  palavras-chave: (),
  num-colunas: 3,
  equilibrar-colunas: true,
  largura: 90cm,
  altura: 120cm,
  fonte: "Arial",
  tamanho-titulo: 72pt,
  tamanho-corpo: 24pt,
  tamanho-minimo: 20pt,
  fundo: white,
  cor-texto: black,
  cor-destaque: rgb("#003366"),
  body,
) = {
  let autores = _poster-lista(autores)
  let palavras-chave = _poster-lista(palavras-chave).flatten()
  _poster-validar("poster", titulo, autores, largura, altura, body)

  show: _poster-base.with(
    titulo, autores, largura, altura, fundo, fonte, tamanho-corpo, tamanho-minimo, cor-destaque, cor-texto,
  )

  // Cabecalho do poster (titulo, autores, instituicao, local, data, contato)
  align(center, _poster-cabecalho(
    titulo, subtitulo, autores, none, instituicao, none, local, data, contato,
    tamanho-corpo, tamanho-titulo, tamanho-minimo, cor-destaque,
  ))

  v(1cm)

  // Linha divisoria
  line(length: 100%, stroke: 2pt + cor-destaque)

  v(1cm)

  // Resumo (se fornecido)
  _poster-resumo(texto-resumo, palavras-chave, cor-destaque, tamanho-corpo)

  // Conteudo em colunas
  _poster-colunas(num-colunas, equilibrar-colunas, tamanho-corpo, body)
}

/// Secao de poster com caixa colorida
/// - titulo: título da seção (letras brancas ou pretas, conforme a cor)
/// - cor-destaque: cor da caixa; sem ela, vale a de `poster()` ou
///   `academic-poster()`
#let poster-section(
  titulo: none,
  cor-destaque: auto,
  body,
) = context {
  let cor = if cor-destaque == auto { _poster-cor.get() } else { cor-destaque }
  block(
    width: 100%,
    inset: 1em,
    stroke: 2pt + cor,
    radius: 5pt,
  )[
    #if titulo != none {
      align(center)[
        #box(
          fill: cor,
          inset: 0.5em,
          radius: 3pt,
        )[
          #text(weight: "bold", fill: _poster-contraste(cor), upper(titulo))
        ]
      ]
      v(0.5em)
    }
    #body
  ]
  v(1em)
}

/// Caixa de destaque para poster (fundo claro, texto preto)
/// - cor-destaque: cor do fundo; sem ela, vale a de `poster()` ou `academic-poster()`
#let poster-highlight(
  cor-destaque: auto,
  body,
) = context {
  let cor = if cor-destaque == auto { _poster-cor.get() } else { cor-destaque }
  block(
    width: 100%,
    inset: 1em,
    fill: cor.lighten(90%),
    radius: 5pt,
  )[
    #set text(fill: black)
    #body
  ]
  v(0.5em)
}

/// Figura ou tabela para poster
/// Identificação em cima ("Figura 1 – Título" ou "Tabela 1 – Título", pelo tipo
/// do conteúdo) e fonte embaixo. Para tabela, use traços só horizontais
/// (IBGE; NBR 15437 4.6): `table(stroke: none, table.hline(), ..., table.hline())`.
/// - legenda: título da ilustração (ou tabela)
/// - origem: fonte, obrigatória pela norma (`Fonte: ...`)
#let poster-figure(
  body,
  legenda: none,
  origem: none,
) = {
  figure(body, caption: legenda)
  if origem != none {
    context align(left, text(size: _poster-piso(0.8 * text.size, minimo: _poster-tam-min.get()))[Fonte: #origem])
  }
  v(0.5em)
}

/// Referencias para poster conforme NBR 15437:2006 4.7 e NBR 6023 6.3
/// Alinhadas à esquerda, espaço simples, sem recuo e sem justificar, separadas
/// entre si por uma linha em branco de espaço simples, respeitando `tamanho-minimo`.
#let poster-references(itens) = context {
  let corpo = text.size
  let tam-ref = _poster-piso(0.8 * corpo, minimo: _poster-tam-min.get())
  block(sticky: true, below: 0.4em, text(weight: "bold", size: 1.2em)[REFERÊNCIAS])

  set text(
    size: tam-ref,
    hyphenate: false,
    top-edge: abnt-top-edge,
    bottom-edge: abnt-bottom-edge,
  )
  set par(
    first-line-indent: 0pt,
    justify: false,
    leading: abnt-leading(1),
    spacing: abnt-leading(2),
  )

  for item in itens {
    item
    parbreak()
  }
}

/// Template de poster academico (com orientador, departamento e logotipos)
///
/// Vale o que está dito em `poster()` (título e subtítulo, autores com
/// afiliações numeradas por instituição, tamanhos mínimos, colunas equilibradas,
/// `cor-texto`, `cor-destaque` herdada pelas seções). Além disso:
/// - orientador: nome do orientador (sai abaixo dos autores)
/// - departamento: departamento ou unidade (abaixo da instituição)
/// - logo: logotipo à esquerda do título, um `image(...)`; é reduzido, se preciso,
///   a `largura-logo` x `altura-logo`, mantendo a proporção. Sozinho, deixa à
///   direita um vão do mesmo tamanho, para o título ficar centralizado
/// - logo-direita: segundo logotipo (outra instituição ou agência), à direita
/// - largura-logo, altura-logo: tamanho máximo de cada logotipo (padrão 10 x 6 cm)
/// Sem logotipo, o cabeçalho é igual ao de `poster()`.
#let academic-poster(
  titulo: "",
  subtitulo: none,
  autores: (),
  orientador: none,
  instituicao: none,
  departamento: none,
  local: none,
  data: none,
  contato: none,
  texto-resumo: none,
  palavras-chave: (),
  num-colunas: 3,
  equilibrar-colunas: true,
  largura: 90cm,
  altura: 120cm,
  fonte: "Arial",
  tamanho-titulo: 72pt,
  tamanho-corpo: 24pt,
  tamanho-minimo: 20pt,
  fundo: white,
  cor-texto: black,
  cor-destaque: rgb("#003366"),
  logo: none,
  logo-direita: none,
  largura-logo: 10cm,
  altura-logo: 6cm,
  body,
) = {
  let autores = _poster-lista(autores)
  let palavras-chave = _poster-lista(palavras-chave).flatten()
  _poster-validar("academic-poster", titulo, autores, largura, altura, body)

  show: _poster-base.with(
    titulo, autores, largura, altura, fundo, fonte, tamanho-corpo, tamanho-minimo, cor-destaque, cor-texto,
  )

  // Cabecalho com logotipos
  let cabecalho = _poster-cabecalho(
    titulo, subtitulo, autores, orientador, instituicao, departamento, local, data, contato,
    tamanho-corpo, tamanho-titulo, tamanho-minimo, cor-destaque,
  )
  if logo == none and logo-direita == none {
    align(center, cabecalho)
  } else {
    let esquerda = if logo != none { _poster-logo(logo, largura-logo, altura-logo) }
    let direita = if logo-direita != none {
      _poster-logo(logo-direita, largura-logo, altura-logo)
    } else if esquerda != none {
      hide(esquerda)
    }
    grid(
      columns: (auto, 1fr, auto),
      gutter: 1cm,
      align: horizon,
      esquerda, align(center, cabecalho), direita,
    )
  }

  v(1cm)
  line(length: 100%, stroke: 2pt + cor-destaque)
  v(1cm)

  // Resumo
  _poster-resumo(texto-resumo, palavras-chave, cor-destaque, tamanho-corpo)

  // Conteudo
  _poster-colunas(num-colunas, equilibrar-colunas, tamanho-corpo, body)
}

/// Cria um poster A0 (padrao para congressos), 84,1 x 118,9 cm
/// Só repassa os parâmetros listados; para outros (fundo, tamanhos, orientador,
/// logotipo) use `poster()` ou `academic-poster()` com `largura` e `altura`.
#let poster-a0(
  titulo: "",
  subtitulo: none,
  autores: (),
  instituicao: none,
  contato: none,
  texto-resumo: none,
  palavras-chave: (),
  num-colunas: 3,
  fonte: "Arial",
  cor-destaque: rgb("#003366"),
  body,
) = {
  poster(
    titulo: titulo,
    subtitulo: subtitulo,
    autores: autores,
    instituicao: instituicao,
    contato: contato,
    texto-resumo: texto-resumo,
    palavras-chave: palavras-chave,
    num-colunas: num-colunas,
    largura: 84.1cm,   // A0 width
    altura: 118.9cm, // A0 height
    fonte: fonte,
    tamanho-titulo: 72pt,
    tamanho-corpo: 24pt,
    cor-destaque: cor-destaque,
    body,
  )
}

/// Cria um poster de 60 x 90 cm (o menor formato da NBR 15437 5.2)
/// O A1 da ISO (59,4 x 84,1 cm) fica abaixo do mínimo da norma (largura de 0,60 m
/// e altura de 0,90 m), então este formato usa 60 x 90 cm. Só repassa os
/// parâmetros listados; para outros use `poster()` com `largura: 60cm`, `altura: 90cm`.
#let poster-a1(
  titulo: "",
  subtitulo: none,
  autores: (),
  instituicao: none,
  contato: none,
  texto-resumo: none,
  palavras-chave: (),
  num-colunas: 2,
  fonte: "Arial",
  cor-destaque: rgb("#003366"),
  body,
) = {
  poster(
    titulo: titulo,
    subtitulo: subtitulo,
    autores: autores,
    instituicao: instituicao,
    contato: contato,
    texto-resumo: texto-resumo,
    palavras-chave: palavras-chave,
    num-colunas: num-colunas,
    largura: 60cm,
    altura: 90cm,
    fonte: fonte,
    tamanho-titulo: 56pt,
    tamanho-corpo: 22pt,
    cor-destaque: cor-destaque,
    body,
  )
}
