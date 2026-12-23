#import "tools.typ": check-type
#import "check-theme.typ": check-theme

#let check-book(theme, title, subtitle, authors, date, lang, custom-i18n, columns, title-page, toc) = {
  check-theme(theme)
  check-type("title", title, (str, content), with-none: true)
  check-type("subtitle", subtitle, (str, content), with-none: true)
  check-type("authors", authors, (array, str, content))
  check-type("date", date, (datetime, str, content), with-none: true)
  check-type("lang", lang, (str,), with-none: true)
  check-type("custom-i18n", custom-i18n, (dictionary,), with-none: true)
  check-type("columns", columns, (int,))
  assert(columns in (1, 2, 3), message: "`columns` must be 1, 2 or 3, received: " + str(columns))
  check-type("title-page", title-page, (bool,))
  check-type("toc", toc, (bool,))
}
