// TODO: make a standalone package for on Universe?
// 
// **** Advice for template package authors ****
// Create your own `subfile-default-template` and export both this and:
// `#let subfile = subfile.with(template: subfile-default-template)`.
// Any additional needed parameters for your default template can be passed
// by the user to `subfile.with(arg1: ..., arg2: ...)`.

/// Default subfile template
#let subfile-default-template(
  subfile,
  bibliography: none
) = {
  subfile

  if type(bibliography) == path {
    std.bibliography(bibliography)
  } else {
    bibliography // Assume content or none
  }
}

/// Usage:
/// ```typc
/// // Main file
/// #let subfile = subfile.with(template: body => {
///   [Frontpage]
///   body
///   [Bibliograpy]
/// })
///
/// // In subfiles
/// #show: subfile.with(show_: extra-show-rules-that-I-want-applied)
/// ```
#let subfile(
  /// Same template for each subfile (prefix & postfix basically)
  template: subfile-default-template,
  /// Extra show rule for this specific subfile (previous applied rules in
  /// the parent document that you want to be active here too)
  show_: section => section,
  /// Since 'template' might be fixed by a Typst template package, there is still
  /// a need to pass through some info from the user, like bibliography.
  ..template-args,
  body
) = {
  // TODO: was when ..show-function was an unnamed but optional argument
  //assert(
  //  show-function.len() == 0
  //  or (show-function.len() == 1
  //      and show-function.named().len() == 0
  //      and type(show-function.at(0)) == function),
  //  message: "Expected an optional show function, but got: " + repr(show-function)
  //)
  // And also: show-function.at(0, default: it => it)(body)


  // ASSUMPTION: document title is set in main document but not in the subfiles
  // TODO: should a different mechanism be used? it is a quite ok assumption...
  context if document.title != none {
    body
  } else {
    template(
      ..template-args,
      show_(
        body
      )
    )
  }
}
