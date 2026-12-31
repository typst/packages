// Data and style shared by the CV and the cover letter
#let profile = (
  author: (
    firstname: "Emmett",
    lastname: "Brown",
    email: "doc.brown@hillvalley.edu",
    address: [1640 Riverside Drive\ Hill Valley\ California, USA],
    phone: "(555) 121-1955",
    position: ("Inventor", "Theoretical Physicist"),
    // Shown in this order by `social-links()`
    links: (
      website: "https://docbrownlabs.com",
      twitter: "docbrown1955",
      mastodon: "@docbrown@sciences.social",
      linkedin: "emmett-brown-hv",
      // matrix: "",
      // github: "",
      // gitlab: "",
      // researchgate: "",
      // scholar: "",
      // orcid: "",
      // Custom links use the key as label
      "DeLorean Time Machine": (
        icon: "car", // Font Awesome icon name
        url: "https://en.wikipedia.org/wiki/DeLorean_time_machine",
      ),
      "Back to the Future": (
        url: "https://www.backtothefuture.com/",
      ),
    ),
  ),
  profile-picture: image("profile.png"),
  accent-color: rgb("#4682b4"),
  // font-color: rgb("#222222"),
  header-color: rgb("#35414d"),
  // date: auto,
  // heading-font: "Fira Sans",
  // body-font: ("Noto Sans", "Roboto"),
  // body-font-size: 10.5pt,
  // paper-size: "us-letter",
  // layout-overrides: (side-width: 4.3cm, header-padding: 7mm, header-body-gap: 6mm, page-margin-x: 12mm, page-margin-y: 15mm),
  // header-contact: false,
  // footer-note: none,
  // footer: auto,
)
