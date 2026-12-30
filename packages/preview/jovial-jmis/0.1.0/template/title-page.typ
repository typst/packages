// title-page.typ — title page for the JMIS cover letter.
//
// JMIS asks for the title page in the cover letter, not in the manuscript:
// author names and affiliations, funding sources, contact details for each
// author, the corresponding author, and brief author bios.
// Compile this file separately: typst compile title-page.typ

#import "@preview/jovial-jmis:0.1.0": jmis-title-page

#show: jmis-title-page.with(
  title: [Digital Transformation and Organizational Resilience: A Longitudinal Study of Enterprise Systems Adoption],
  authors: (
    (
      name: [Alice T. Academic],
      affiliation: [Department of Information Systems, Example University],
      address: [123 University Ave., Springfield, ST 00000, USA],
      email: "alice@example.edu",
      phone: [+1 555 010 0000],
      bio: [is an associate professor of information systems at Example University. Her research examines enterprise systems and organizational change.],
    ),
    (
      name: [Bob B. Researcher],
      affiliation: [School of Business, Other University],
      email: "bob@example.org",
      bio: [is an assistant professor at Other University. He studies digital transformation in healthcare.],
    ),
  ),
  corresponding: 0, // index into authors, starting at 0
  funding: [This research was supported by the Example Foundation (grant 0000).],
  acknowledgments: [We thank the participating organizations for their time.],
)

// Anything after the show rule appears at the end of the title page, such as
// the statements on Taylor & Francis's submission checklist.

= Disclosure Statement

The authors report there are no competing interests to declare.

= Declaration of Generative AI Use

The authors report generative AI was not used in their research or preparation of this manuscript.
