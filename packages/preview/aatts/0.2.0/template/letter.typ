// ---- theme
#import "@preview/aatts:0.2.0": letter, scales

// ---- partials
#import "partials/helpers.typ": meta, vspace

#show: letter.theme.style
#set document(
  title: "Letter Subject",
  author: "Author Name",
  date: auto,
)


// ============================================================
// Head
// ============================================================

#let head = (
  sender: [
    #context text(size: scales().font.lg, weight: "bold")[Author Name] \
    #meta[Affiliation · Department]
  ],
  return-address: [Author Name · Street 1 · 12345 City],
  recipient: [
    Recipient Name \
    Organisation \
    Street 2 \
    54321 City
  ],
  info: context grid(
    columns: 2,
    // labels and values share a baseline, also w/ different font weights
    align: bottom,
    column-gutter: scales().space.md,
    row-gutter: scales().space.sm,
    meta[Phone], [+49 123 456789],
    meta[Email], [author\@affiliation.org],
    meta[Date], datetime.today().display("[month repr:long] [day padding:none], [year]"),
  ),
  subject: [Subject of the Letter],
)


// ============================================================
// Body
// ============================================================

#show: letter.layouts.base.with(..head)

Dear Recipient Name,

A formal letter is read in the order of its parts. The letterhead names the sender, the address field shows through the window of the envelope, and the information block on the right holds what the recipient needs for a reply. The subject line states the matter in a few words, without the word "subject" and without a full stop.

The first paragraph names the occasion and the request, so that the recipient knows after one sentence what is expected. The following paragraphs give the reasons, one per paragraph, and the last one says what happens next and by when. Paragraphs are set apart by a blank line and are not indented.

The template follows DIN 5008, form B. The two short marks on the left edge show where to fold the sheet so that the address appears in the window; the longer mark between them shows where to place the punch. Replace this text with your own and keep the letter to one page where you can.

Kind regards

#vspace("xl")

Author Name
