// Identificadores padrao internacionais conforme normas ABNT
// NBR ISO 2108:2006 - ISBN
// NBR 10525:2005 - ISSN

// ============================================================================
// ISBN - Numero Padrao Internacional de Livro (NBR ISO 2108:2006)
// ============================================================================

/// Calcula digito verificador do ISBN-13 usando modulo 10
///
/// Algoritmo:
/// 1. Multiplicar cada um dos 12 primeiros digitos alternadamente por 1 e 3
/// 2. Somar todos os produtos
/// 3. Dividir a soma por 10 e obter o resto
/// 4. Subtrair o resto de 10 (se resto = 0, digito = 0)
///
/// Parametros:
/// - digits: string com os 12 primeiros digitos do ISBN (sem o digito verificador)
///
/// Retorna: digito verificador (string "0"-"9")
///
/// Exemplo:
/// ```typst
/// #isbn-check-digit("978011000222") // Retorna "4"
/// ```
#let isbn-check-digit(digits) = {
  // Remove caracteres nao numericos
  let clean = digits.replace(regex("[^0-9]"), "")

  if clean.len() < 12 {
    return none
  }

  // Pega apenas os 12 primeiros digitos
  let d = clean.slice(0, 12)

  // Calcula soma ponderada
  let sum = 0
  for i in range(12) {
    let digit = int(d.at(i))
    let weight = if calc.rem(i, 2) == 0 { 1 } else { 3 }
    sum += digit * weight
  }

  // Calcula digito verificador
  let remainder = calc.rem(sum, 10)
  let check = if remainder == 0 { 0 } else { 10 - remainder }

  str(check)
}

/// Valida ISBN-13 (prefixo 978 ou 979 e digito verificador)
/// A NBR ISO 2108 (4.2) exige como primeiro elemento um prefixo especificado pela
/// Agencia Internacional do ISBN: 978 ou 979. Outros codigos EAN-13 sao recusados.
///
/// Parametros:
/// - isbn: ISBN completo (pode incluir hifens)
///
/// Retorna: true se valido, false se invalido
///
/// Exemplo:
/// ```typst
/// #validate-isbn("978-0-11-000222-4") // true
/// #validate-isbn("978-0-11-000222-5") // false
/// ```
// Limpa string de ISBN-13/ISBN-10/ISSN rejeitando caracteres estranhos no meio
// (ex.: letras soltas como "978a85b..."). Aceita prefixo opcional "ISBN"/"ISSN",
// digitos, hifens e espacos.
#let _limpar-isbn13(isbn) = {
  if type(isbn) != str { return none }
  let t = isbn.trim().replace(regex("(?i)^ISBN(?:-13)?\s+"), "")
  if t.match(regex("^[0-9\-\s]+$")) == none { return none }
  let clean = t.replace(regex("[\-\s]"), "")
  if clean.len() == 13 { clean } else { none }
}

#let _limpar-isbn10(isbn) = {
  if type(isbn) != str { return none }
  let t = isbn.trim().replace(regex("(?i)^ISBN(?:-10)?\s+"), "")
  if t.match(regex("^[0-9\-\s]+[0-9Xx]$")) == none { return none }
  let clean = t.replace(regex("[\-\s]"), "")
  if clean.len() == 10 and clean.slice(0, 9).match(regex("^[0-9]{9}$")) != none { clean } else { none }
}

#let _limpar-issn(issn) = {
  if type(issn) != str { return none }
  let t = issn.trim().replace(regex("(?i)^ISSN\s+"), "")
  if t.match(regex("^[0-9\-\s]+[0-9Xx]$")) == none { return none }
  let clean = t.replace(regex("[\-\s]"), "")
  if clean.len() == 8 and clean.slice(0, 7).match(regex("^[0-9]{7}$")) != none { clean } else { none }
}

#let validate-isbn(isbn) = {
  let clean = _limpar-isbn13(isbn)
  if clean == none { return false }

  if clean.slice(0, 3) not in ("978", "979") {
    return false
  }

  let calculated = isbn-check-digit(clean.slice(0, 12))
  let provided = clean.at(12)

  calculated == provided
}

/// Valida ISBN-10 (formato antigo)
///
/// Algoritmo modulo 11:
/// 1. Multiplicar cada digito por peso decrescente (10, 9, 8, ..., 2)
/// 2. Somar produtos
/// 3. Resto da divisao por 11 deve ser 0
///
/// Parametros:
/// - isbn: ISBN-10 (pode usar X como digito verificador)
///
/// Retorna: true se valido
#let validate-isbn10(isbn) = {
  let clean = _limpar-isbn10(isbn)
  if clean == none { return false }

  let sum = 0
  for i in range(10) {
    let char = clean.at(i)
    let digit = if char == "X" or char == "x" { 10 } else { int(char) }
    let weight = 10 - i
    sum += digit * weight
  }

  calc.rem(sum, 11) == 0
}

/// Converte ISBN-10 para ISBN-13
///
/// Parametros:
/// - isbn10: ISBN de 10 digitos valido
///
/// Retorna: ISBN-13 como string de 13 digitos, sem hifens (none se invalido)
///
/// Exemplo:
/// ```typst
/// #isbn10-to-isbn13("0-393-04002-X") // "9780393040029"
/// ```
#let isbn10-to-isbn13(isbn10) = {
  if not validate-isbn10(isbn10) {
    return none
  }
  let clean = _limpar-isbn10(isbn10)

  // Pega os 9 primeiros digitos (ignora digito verificador antigo)
  let base = "978" + clean.slice(0, 9)

  // Calcula novo digito verificador
  let check = isbn-check-digit(base)

  // ISBN-13 sem hifens
  base + check
}

/// Formata ISBN com hifens
///
/// Parametros:
/// - isbn: ISBN sem formatacao (13 digitos)
/// - group: codigo do grupo de registro (ex: "85" para Brasil)
/// - registrant-len: tamanho do elemento registrante
/// - publication-len: tamanho do elemento publicacao (padrao: o que sobra dos 9
///   digitos entre o prefixo e o digito verificador; grupo + registrante + publicacao
///   devem somar 9, senao ha erro)
///
/// Retorna: ISBN formatado com hifens
///
/// Nota: a extensao do registrante vem da tabela de intervalos da Agencia do ISBN
/// (NBR ISO 2108, anexo D), que esta funcao nao tem. Com `group`, so separa os
/// elementos nos comprimentos informados; sem `group`, o grupo vem da tabela D.2
/// da NBR ISO 2108 e o registrante usa `registrant-len` (padrao 4).
///
/// Exemplo:
/// ```typst
/// #format-isbn("9788577777778", group: "85", registrant-len: 4, publication-len: 3)
/// // "978-85-7777-777-8"
/// ```
// Comprimento do elemento de grupo de registro pela tabela D.2 da NBR ISO 2108:2006
// (para o prefixo 978; 979 usa 2 digitos para 10-12 ou 1 digito para 8).
#let _isbn-group-len(prefix, after-prefix) = {
  if prefix == "978" {
    let d1 = int(after-prefix.slice(0, 1))
    if d1 <= 5 or d1 == 7 { return 1 }
    let d2 = int(after-prefix.slice(0, 2))
    if d2 == 65 or (d2 >= 80 and d2 <= 94) { return 2 }
    let d3 = int(after-prefix.slice(0, 3))
    if d3 >= 950 and d3 <= 989 { return 3 }
    let d4 = int(after-prefix.slice(0, 4))
    if d4 >= 9900 and d4 <= 9989 { return 4 }
    return 5
  } else {
    let d1 = int(after-prefix.slice(0, 1))
    if d1 == 8 { return 1 } else { return 2 }
  }
}

#let format-isbn(isbn, group: none, registrant-len: 4, publication-len: auto) = {
  let clean = isbn.replace(regex("[^0-9]"), "")

  if clean.len() != 13 {
    return isbn
  }

  // Estrutura padrao: Prefixo (3) - Grupo (variavel) - Registrante (variavel) - Publicacao (variavel) - Check (1)
  let prefix = clean.slice(0, 3) // 978 ou 979
  let group-len = if group != none { group.len() } else { _isbn-group-len(prefix, clean.slice(3)) }
  let reg-len = if group != none { registrant-len } else { calc.min(registrant-len, 9 - group-len - 1) }
  let pub-len = if publication-len == auto { 9 - group-len - reg-len } else { publication-len }
  assert(
    group-len + reg-len + pub-len == 9 and pub-len >= 1,
    message: "format-isbn: grupo + registrante + publicacao devem somar 9 digitos (recebido: "
      + str(group-len) + " + " + str(reg-len) + " + " + str(pub-len) + ")",
  )
  let start = 3
  let g = clean.slice(start, start + group-len)
  let r = clean.slice(start + group-len, start + group-len + reg-len)
  let p = clean.slice(start + group-len + reg-len, 12)
  let c = clean.slice(12, 13)

  prefix + "-" + g + "-" + r + "-" + p + "-" + c
}

#let _exigir-isbn(isbn, fn) = {
  assert(
    validate-isbn(isbn) or validate-isbn10(isbn),
    message: fn + "(): ISBN \"" + str(isbn) + "\" inválido (NBR ISO 2108:2006 4.1 / C.4: verifique os dígitos e o dígito verificador).",
  )
}

#let display-isbn(isbn, format: true, product-form: none) = {
  _exigir-isbn(isbn, "display-isbn")
  let clean10 = _limpar-isbn10(isbn)
  let is-isbn10 = clean10 != none
  // Normaliza espacos separadores para hifens (NBR ISO 2108:2006 4.1 exige hifens).
  // Nao inventa hifens quando ausentes, pois a extensao do registrante depende das
  // tabelas da Agencia Internacional do ISBN (ISO 2108 4.4).
  let texto-norm = isbn.trim().replace(regex("(?i)^ISBN(?:-1[03])?\s+"), "").replace(regex("\s+"), "-")
  let partes = texto-norm.split("-")
  let partes-ok = if is-isbn10 {
    partes.len() == 4 and partes.all(p => p.len() >= 1) and partes.last().len() == 1
  } else {
    partes.len() == 5 and partes.all(p => p.len() >= 1) and partes.first().len() == 3 and partes.last().len() == 1
  }
  assert(
    partes-ok,
    message: "display-isbn(): informe o ISBN \"" + str(isbn) + "\" com os hífens oficiais (5 elementos no ISBN-13, ex.: 978-0-393-04002-9; 4 no ISBN-10, ex.: 0-393-04002-X; NBR ISO 2108:2006 4.1 e 4.4).",
  )
  let exibido = if is-isbn10 {
    texto-norm.slice(0, texto-norm.len() - 1) + upper(texto-norm.last())
  } else {
    texto-norm
  }

  let result = if format and is-isbn10 { "ISBN-10 " } else if format { "ISBN " } else { "" }
  result += exibido

  if format and is-isbn10 {
    // Mesmos hifens do ISBN-10, com o prefixo 978 e o novo digito verificador (ISO 2108 F.4.3)
    let isbn13 = isbn10-to-isbn13(isbn)
    result += "; ISBN-13 978-" + exibido.slice(0, exibido.len() - 1) + isbn13.last()
  }

  if product-form != none {
    result += " (" + product-form + ")"
  }

  result
}

/// Cria bloco de ISBN para ficha catalografica
/// Exibe multiplos ISBN quando a publicacao tem diferentes formas
///
/// Parametros:
/// - isbns: lista de tuplas (isbn, forma do produto)
///
/// Exemplo:
/// ```typst
/// #isbn-block((
///   ("978-85-1234-567-3", "brochura"),
///   ("978-85-1234-568-0", "capa dura"),
///   ("978-85-1234-569-7", "e-book"),
/// ))
/// ```
#let isbn-block(isbns) = {
  set par(first-line-indent: 0pt)

  for (isbn, form) in isbns {
    [#display-isbn(isbn, product-form: form) \ ]
  }
}

// ============================================================================
// ISSN - Numero Padrao Internacional para Publicacao Seriada (NBR 10525:2005)
// ============================================================================

/// Calcula digito verificador do ISSN usando modulo 11
///
/// Algoritmo:
/// 1. Tomar os 7 primeiros digitos
/// 2. Aplicar peso constante (8 a 2)
/// 3. Multiplicar e somar
/// 4. Dividir por 11 (modulo)
/// 5. Subtrair resto de 11
/// 6. Se resultado = 10, digito = X
///
/// Parametros:
/// - digits: string com os 7 primeiros digitos do ISSN
///
/// Retorna: digito verificador (string "0"-"9" ou "X")
///
/// Exemplo:
/// ```typst
/// #issn-check-digit("0317847") // Retorna "1"
/// ```
#let issn-check-digit(digits) = {
  // Remove caracteres nao numericos
  let clean = digits.replace(regex("[^0-9]"), "")

  if clean.len() < 7 {
    return none
  }

  // Pega apenas os 7 primeiros digitos
  let d = clean.slice(0, 7)

  // Calcula soma ponderada
  let sum = 0
  for i in range(7) {
    let digit = int(d.at(i))
    let weight = 8 - i  // Pesos: 8, 7, 6, 5, 4, 3, 2
    sum += digit * weight
  }

  // Calcula digito verificador
  let remainder = calc.rem(sum, 11)
  let check = if remainder == 0 { 0 } else { 11 - remainder }

  if check == 10 {
    "X"
  } else {
    str(check)
  }
}

/// Valida ISSN (verifica digito verificador)
///
/// Parametros:
/// - issn: ISSN completo no formato XXXX-XXXX
///
/// Retorna: true se valido, false se invalido
///
/// Exemplo:
/// ```typst
/// #validate-issn("0317-8471") // true
/// #validate-issn("1050-124X") // true
/// #validate-issn("0317-8472") // false
/// ```
#let validate-issn(issn) = {
  let clean = _limpar-issn(issn)
  if clean == none { return false }

  let calculated = issn-check-digit(clean.slice(0, 7))
  let provided = upper(clean.at(7))

  upper(calculated) == provided
}

#let _exigir-issn(issn, fn) = {
  assert(
    validate-issn(issn),
    message: fn + "(): ISSN \"" + str(issn) + "\" inválido (NBR 10525:2005 4 / 6.1: 8 caracteres XXXX-XXXX com dígito verificador correto).",
  )
}

/// Formata ISSN com hifen
///
/// Parametros:
/// - issn: ISSN sem formatacao (8 caracteres)
///
/// Retorna: ISSN no formato XXXX-XXXX (o X do digito verificador em maiuscula)
///
/// Exemplo:
/// ```typst
/// #format-issn("03178471") // "0317-8471"
/// ```
#let format-issn(issn) = {
  let clean = _limpar-issn(issn)
  if clean == none {
    return issn
  }

  upper(clean.slice(0, 4) + "-" + clean.slice(4, 8))
}

/// Exibe ISSN formatado conforme NBR 10525:2005
///
/// Parametros:
/// - issn: numero ISSN (com ou sem hifen; validado conforme NBR 10525)
/// - format: se true, exibe "ISSN" antes do numero
///
/// Exemplo:
/// ```typst
/// #display-issn("0317-8471")
/// // ISSN 0317-8471
/// ```
#let display-issn(issn, format: true) = {
  _exigir-issn(issn, "display-issn")
  let formatted = format-issn(issn)
  if format {
    "ISSN " + formatted
  } else {
    formatted
  }
}

/// Gera meta tag HTML para ISSN online
/// Conforme NBR 10525:2005 secao 6.6
///
/// Parametros:
/// - issn: numero ISSN (validado conforme NBR 10525)
///
/// Retorna: string com meta tag HTML
///
/// Exemplo:
/// ```typst
/// #issn-meta-tag("0317-8471")
/// // <META SCHEME="ISSN" NAME="identifier" CONTENT="0317-8471">
/// ```
#let issn-meta-tag(issn) = {
  _exigir-issn(issn, "issn-meta-tag")
  let formatted = format-issn(issn)
  "<META SCHEME=\"ISSN\" NAME=\"identifier\" CONTENT=\"" + formatted + "\">"
}

/// Cria bloco de ISSN para ficha catalografica ou capa
///
/// Parametros:
/// - issn: numero ISSN principal (validado conforme NBR 10525)
/// - title-key: titulo-chave (opcional)
/// - support: suporte (impresso, online, CD-ROM)
///
/// Exemplo:
/// ```typst
/// #issn-block(
///   "0100-1965",
///   title-key: "Ciencia da Informacao (Brasilia. Online)",
///   support: "online"
/// )
/// ```
#let issn-block(issn, title-key: none, support: none) = {
  _exigir-issn(issn, "issn-block")
  set par(first-line-indent: 0pt)

  [ISSN #format-issn(issn)]

  if support != none {
    [ (#support)]
  }
  [ \ ]

  if title-key != none {
    text(size: 10pt, style: "italic")[Título-chave: #title-key \ ]
  }
}

/// Exibe multiplos ISSN relacionados
/// Para publicacoes em diferentes suportes
///
/// Parametros:
/// - issns: lista de tuplas (issn, suporte)
///
/// Exemplo:
/// ```typst
/// #issn-multiple((
///   ("0100-1965", "impresso"),
///   ("1518-8353", "online"),
/// ))
/// ```
#let issn-multiple(issns) = {
  set par(first-line-indent: 0pt)

  for (issn, support) in issns {
    _exigir-issn(issn, "issn-multiple")
    [ISSN #format-issn(issn) (#support) \ ]
  }
}

// ============================================================================
// Funcoes de conveniencia para referencias bibliograficas
// ============================================================================

/// Adiciona ISBN a referencia de livro
/// Conforme NBR 6023 e NBR ISO 2108
#let ref-isbn(isbn) = {
  [#display-isbn(isbn).]
}

/// Adiciona ISSN a referencia de periodico
/// Conforme NBR 6023 e NBR 10525
#let ref-issn(issn) = {
  [#display-issn(issn).]
}

// ============================================================================
// Validacao e utilitarios
// ============================================================================

/// Verifica se string contem ISBN ou ISSN valido
///
/// Parametros:
/// - text: texto a verificar
///
/// Retorna: dicionario com tipo ("isbn", "issn" ou none) e valor
#let detect-identifier(text) = {
  let clean = text.replace(regex("[^0-9Xx]"), "")

  if clean.len() == 13 and validate-isbn(clean) {
    (type: "isbn-13", value: clean, valid: true)
  } else if clean.len() == 10 and validate-isbn10(clean) {
    (type: "isbn-10", value: clean, valid: true)
  } else if clean.len() == 8 and validate-issn(clean) {
    (type: "issn", value: clean, valid: true)
  } else {
    (type: none, value: clean, valid: false)
  }
}

/// Grupos de registro ISBN conhecidos do prefixo 978
/// Os nomes vem da Agencia Internacional do ISBN: o anexo D da NBR ISO 2108 so traz
/// as faixas de grupos (0-5, 6, 7, 80-94, 950-989...), nao os paises.
#let isbn-groups = (
  "0": "Países de língua inglesa",
  "1": "Países de língua inglesa",
  "2": "Países de língua francesa",
  "3": "Países de língua alemã",
  "4": "Japão",
  "5": "Rússia (ex-URSS)",
  "7": "China",
  "65": "Brasil",
  "85": "Brasil",
  "972": "Portugal",
  "989": "Portugal",
)

/// Grupos de registro ISBN conhecidos do prefixo 979 (o grupo muda com o prefixo:
/// 979-10 e a Franca, enquanto 978-10 nao e)
#let isbn-groups-979 = (
  "8": "Estados Unidos",
  "10": "França",
  "11": "Coreia do Sul",
  "12": "Itália",
)

/// Identifica pais/regiao pelo grupo de registro do ISBN (prefixo 978 ou 979)
#let isbn-country(isbn) = {
  let clean = isbn.replace(regex("[^0-9]"), "")

  if clean.len() < 5 {
    return none
  }

  // Cada prefixo tem a sua tabela de grupos
  let groups = if clean.slice(0, 3) == "978" {
    isbn-groups
  } else if clean.slice(0, 3) == "979" {
    isbn-groups-979
  } else {
    return none
  }

  // Tenta identificar grupo (pode ter 1-5 digitos apos o prefixo)
  let after-prefix = clean.slice(3)  // Pula 978/979

  // Tenta grupos de tamanhos diferentes
  for len in (3, 2, 1) {
    if after-prefix.len() >= len {
      let group = after-prefix.slice(0, len)
      if group in groups {
        return groups.at(group)
      }
    }
  }

  none
}
