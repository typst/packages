// Enumeração de listas (alíneas) conforme NBR 6024:2012
//
// Dois esquemas, escolhidos por `enumeracao` em `normas-abnt`:
// - "abnt" (padrão): alíneas `a)`, `b)`, `c)` (com letras dobradas `aa)`, `bb)`...
//   após `z)`, NBR 6024:2012 4.2 c) no primeiro nível; subalíneas com travessão
//   (`—`, NBR 6024:2012 4.3 a) nos níveis seguintes.
// - "latex": `1.`, `a)`, `i)`, `A.` e `A.` repetido do quinto nível em diante,
//   como no `enumerate` do LaTeX (e no Ferrmat).

// Letras minúsculas seguidas de parêntese, dobradas quando esgotado o alfabeto:
// a)..z), aa), bb), ..., zz), aaa)... (NBR 6024:2012 4.2 c).
#let _letra-alinea(k) = {
  let idx = calc.rem(k - 1, 26)
  let rep = calc.quo(k - 1, 26) + 1
  (str.from-unicode(97 + idx) * rep) + ")"
}

/// Função de numeração para `set enum(full: true, numbering: ...)`.
#let numeracao-enum(esquema) = if esquema == "latex" {
  (..n) => {
    let niveis = n.pos()
    let formato = ("1.", "a)", "i)", "A.").at(calc.min(niveis.len(), 4) - 1)
    numbering(formato, niveis.last())
  }
} else if esquema == "abnt" {
  (..n) => {
    let niveis = n.pos()
    if niveis.len() == 1 { _letra-alinea(niveis.first()) } else { [---] }
  }
} else {
  panic("enumeracao: use \"abnt\" ou \"latex\", recebeu " + repr(esquema))
}
