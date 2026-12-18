#import "@preview/modern-cv:0.11.0": *

// Uncomment the following line to use a custom language file
// #let lang = toml("custom_lang.toml")

#show: coverletter.with(
  author: (
    firstname: "John",
    lastname: "Smith",
    credentials: "PhD",
    email: "js@gmail.com",
    phone: "(+1) 111-111-1111",
    github: "ptsouchlos",
    linkedin: "John Smith",
    address: "111 Example St. Apt. 111, Example City, EX 11111",
    website: "https://www.github.com/ptsouchlos",
    positions: (
      "Software Engineer",
      "Full Stack Developer",
    ),
    signature: image("assets/signature.png", format: "png", width: 150pt),
  ),
  profile-picture: image("assets/profile.png"),
  // change this to match the language available in 'lang.toml'
  language: "en",
  font: "Times New Roman",
  // Remove the following line to show the footer
  // Or set the value to `true`
  show-footer: false,
  // this defaults to false
  show-address-icon: true,
  // set this to `none` to show the default or remove it completely
  closing: [],
  // see typst "page" documentation for more options
  paper-size: "us-gov-legal",
  description: "Cover letter of John",
  keywords: "Software",
  // See above for how to use a custom language file
  // lang_data: lang,
)

#hiring-entity-info(
  entity-info: (
    target: "Company Recruitement Team",
    name: "Google, Inc.",
    street-address: "1600 AMPHITHEATRE PARKWAY",
    city: "MOUNTAIN VIEW, CA 94043",
  ),
)

#letter-heading(
  job-position: "Software Engineer",
  addressee: "Sir or Madame",
  // See above for how to use a custom language file
  // lang_data: lang,
)

= About Me
#lorem(80)

= Why Google?
#lorem(90)

= Why Me?
#lorem(100)
