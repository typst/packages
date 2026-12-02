// The HTML document of the `blog` preset: the core's shell with the show rules of the preset
// and the copy-button script.

#import "@preview/cheq:0.4.0": checklist
#import "@preview/zebraw:0.6.3": zebraw-init
#import "components.typ": mermaid-block
#import "../paths.typ": find-doc-containing, with-smart-refs
#import "../shell.typ": render-core-shell
#import "theme.typ": stylesheet-css, stylesheet-href, theme-color-of, theme-default

/// Minimal event-delegated copy-button handler for `zebraw` code listings.
#let clipboard-script = "document.addEventListener('click', (ev) => {
  const btn = ev.target.closest('.expressive-code .copy-button');
  if (!btn) return;
  const box = btn.closest('.expressive-code');
  if (!box) return;
  const lines = Array.from(box.querySelectorAll('.ec-line .code')).map(el => el.textContent);
  if (navigator.clipboard && lines.length) {
    navigator.clipboard.writeText(lines.join('\\n')).then(() => {
      btn.setAttribute('data-state', 'copied');
      setTimeout(() => btn.setAttribute('data-state', 'idle'), 1600);
    });
  }
});"

// Determine whether `doc-el` contains any `zebraw` code blocks inside `context`.
#let doc-has-code(doc-el) = {
  if doc-el != none {
    query(selector(<blog-has-code>).within(doc-el.location())).len() > 0
  } else {
    query(<blog-has-code>).len() > 0
  }
}

// Inline code too long for a phone, in a box that scrolls there. CSS cannot ask whether a chip
// is too wide, and every chip in a box of its own would change how lines break around it.
// 28 characters fit the column of a 320px screen.
#let long-code(it) = if it.text.clusters().len() > 28 { html.span(class: "code-scroll", it) } else { it }

/// HTML5 document shell for `blog` pages and posts. Takes the arguments of `render-core-shell`.
#let render-html-shell(
  theme-config: theme-default,
  /// CSS of a post whose theme differs from the site's.
  theme-override-css: none,
  stylesheet-paths: auto,
  copy-button: auto,
  doc-path: none,
  extra-head: none,
  ..args,
  body,
) = {
  let in-bundle = doc-path != none
  let eff-sheets = if not in-bundle {
    ()
  } else if stylesheet-paths == auto {
    (stylesheet-href(theme: theme-config),)
  } else {
    stylesheet-paths
  }
  let inline-css = (
    ..if not in-bundle { (stylesheet-css(theme: theme-config),) } else { () },
    ..if theme-override-css != none { (theme-override-css,) } else { () },
  )
  let script = if type(copy-button) == str { copy-button } else { clipboard-script }
  let emit-script = if copy-button == auto or type(copy-button) == str {
    doc-has-code(find-doc-containing(here()))
  } else {
    copy-button == true
  }

  counter("zebraw-html-styles").update(1)
  counter("zebraw-html-clipboard").update(1)

  render-core-shell(
    theme-color: theme-color-of(theme-config),
    include-core-topbar-css: false,
    ..args,
    doc-path: doc-path,
    stylesheet-paths: eff-sheets,
    inline-styles: inline-css,
    extra-head: {
      if emit-script { html.script(script) }
      if extra-head != none { extra-head }
    },
    body-wrapper: inner => {
      show: zebraw-init
      show raw.where(lang: "mermaid"): mermaid-block
      show: checklist
      show raw.where(block: false): long-code
      show: with-smart-refs.with(
        ink: theme-config.text-light,
        muted: theme-config.muted-light,
      )
      inner
    },
    body,
  )
}
