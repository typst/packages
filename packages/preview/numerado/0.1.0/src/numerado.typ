// SPDX-License-Identifier: CC0-1.0

#import "numerado-parse.typ": *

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
#let process-format(parsed, cycle: false, ..nums) = {
  let front = ()
  let nums = nums.pos()

  /// Loop while the tail is not empty.
  while nums.len() > 0 {
    (front, nums) = get-head-tail(nums, parsed.pieces.len())

    for (i, n) in front.enumerate() {
      let (prefix, style) = parsed.pieces.at(i)
      prefix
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

    parsed.suffix
  }
}

/// The function for direct numbering.
/// - fmt (str): a string, defining numbering pattern.
/// - styles (dictionary): an optional dictionary with self-defined numbering styles.
///   The format must comply with the output of `parse-style-spec`.
/// - cycle (bool): a flag indicating whether we should use pattern cycling
///   if the length of `nums` is begger than the size of a pattern.
/// - nums (arguments): numbers to format.
/// -> content
#let format(fmt, styles: (:), cycle: false, ..nums) = process-format(
  parse-format-to-styles(fmt, builtin-styles + styles),
  cycle: cycle,
  ..nums,
)

/// The function to use as numbering argument value.
/// - fmt (str): a string, defining numbering pattern.
/// - styles (dictionary): an optional dictionary with self-defined numbering styles.
///   The format must comply with the output of `parse-style-spec`.
/// - cycle (bool): a flag indicating whether we should use pattern cycling
///   if the length of `nums` is begger than the size of a pattern.
/// -> function
#let formatter(fmt, styles: (:), cycle: false) = (..nums) => {
  format(fmt, styles: styles, cycle: cycle, ..nums)
}
