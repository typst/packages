// Search for the word 'EDIT' in the files in this template. These should certainly be modified
#import "preamble.typ": *
#show: thesis.style

#set document(date: datum) // Specify for bit-for-bit reproducibility


#(thesis.titlepage)()

// Here we include your preface, go and edit it!
#show: thesis.section.with("preface")
#include "parts/0_preface.typ"

// Here we now enter the *real* document
#show: thesis.section.with("body")
#include "parts/1_introduction.typ"
#include "parts/5_conclusion.typ"
#include "parts/6_sustainability.typ"

// Automatically styled by the template
#bibliography(bib-file)

// The appendix (after bibliography!)
#show: thesis.section.with("annex")
#include "parts/A_annex1.typ"

#todo-outline()
(Remove this once the thesis is ready to be submitted)
