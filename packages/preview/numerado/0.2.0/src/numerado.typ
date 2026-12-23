// SPDX-License-Identifier: CC0-1.0

#import "numerado-parse.typ": *
#import "numerado-vars.typ": list-depth

/// Read the default styles YAML.
#let builtin-styles = map-dictionary(yaml("styles.yaml"), parse-style-spec)

/// Add standart Typst numbering patterns to the list of styles.
#builtin-styles.insert("1", builtin-styles.decimal)
#builtin-styles.insert("a", builtin-styles.lower-alpha)
#builtin-styles.insert("A", builtin-styles.upper-alpha)
#builtin-styles.insert("i", builtin-styles.lower-roman)
#builtin-styles.insert("I", builtin-styles.upper-roman)
#builtin-styles.insert("い", builtin-styles.hiragana-iroha)
#builtin-styles.insert("イ", builtin-styles.katakana-iroha)
#builtin-styles.insert("א", builtin-styles.hebrew)
#builtin-styles.insert("ㄱ", builtin-styles.korean-consonant)
#builtin-styles.insert("가", builtin-styles.korean-syllable)
#builtin-styles.insert("一", builtin-styles.cjk-decimal)

/// Add standart Typst itemize patterns to the list of styles.
#builtin-styles.insert("*", parse-style-spec((
  system: "symbolic",
  symbols: ("*", "†", "‡", "§", "¶", "‖"),
)))


/// Main function.
/// - parsed (dictionary): a parsed format string.
/// - cycle (bool): a flag indicating whether we should use pattern cycling
///   if the length of `nums` is begger than the size of a pattern.
/// - nums (arguments): numbers to format.
/// -> content
#let process-format(parsed, cycle: false, is-list: false, ..nums) = context {
  let nums = nums.pos()

  if is-list and nums.len() == 1 {
    let depth = list-depth.get()
    let i = if cycle {
      calc.rem(depth - 1, parsed.pieces.len())
    } else {
      calc.min(depth, parsed.pieces.len()) - 1
    }
    let (prefix, style) = parsed.pieces.at(i)
    format-number(style, nums.at(0))
  } else {
    let front = ()
    let first-loop = true

    /// Loop while the tail is not empty.
    while nums.len() > 0 {
      (front, nums) = get-head-tail(nums, parsed.pieces.len())

      for (i, n) in front.enumerate() {
        let (prefix, style) = parsed.pieces.at(i)
        // The first prefix can be too long
        if first-loop { prefix } else { parsed.pieces.last().prefix }
        format-number(style, n)
      }

      if not cycle {
        let (prefix, style) = parsed.pieces.last()
        for n in nums {
          if prefix != "" { prefix } else { parsed.suffix }
          format-number(style, n)
        }
        nums = ()
      }

      first-loop = false
    }
  }

  parsed.suffix
}

/// The function for direct numbering.
/// - fmt (str): a string, defining numbering pattern.
/// - styles (dictionary): an optional dictionary with self-defined numbering styles.
///   The format must comply with the output of `parse-style-spec`.
/// - cycle (bool): a flag indicating whether we should use pattern cycling
///   if the length of `nums` is begger than the size of a pattern.
/// - is-list (bool): a flag indicating whether we should treat `nums`
///   as numbering of a numbered or bulleted list.
/// - nums (arguments): numbers to format.
/// -> content
#let format(fmt, styles: (:), cycle: false, is-list: false, ..nums) = process-format(
  parse-format-to-styles(fmt, builtin-styles + styles),
  cycle: cycle,
  is-list: is-list,
  ..nums,
)

/// The function to use as numbering argument value.
/// - fmt (str): a string, defining numbering pattern.
/// - styles (dictionary): an optional dictionary with self-defined numbering styles.
///   The format must comply with the output of `parse-style-spec`.
/// - cycle (bool): a flag indicating whether we should use pattern cycling
///   if the length of `nums` is begger than the size of a pattern.
/// - is-list (bool): a flag indicating whether we should treat `nums`
///   as numbering of a numbered or bulleted list.
/// -> function
#let formatter(fmt, styles: (:), cycle: false, is-list: false) = (..nums) => {
  format(fmt, styles: styles, cycle: cycle, is-list: is-list, ..nums)
}

/// A wrapper function aimed to update a state controlling for the depth of nested lists.
///
/// Based on the hacky workaround presented in the comment here:
/// https://github.com/typst/typst/issues/4520#issuecomment-2830578744
///
/// - obj (content): a content with `func` being `enum` or `list`.
/// -> content
#let numerado-wrap-it = obj => {
  assert(obj.func() == enum, message: "obj should be enum")
  list-depth.update(d => d + 1)
  obj
  list-depth.update(d => d - 1)
}
