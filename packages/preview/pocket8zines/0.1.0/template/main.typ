#import "@preview/pocket8zines:0.1.0": template

// Set up combined page.
#set page(
  margin: 10mm,
  flipped: true,
)

#show: template(
  // pdf: path("main.pdf"),
)

// Set up individual pages.
#set page(
  margin: 5mm,
)

// 1. Write your document content here as you normally would.
// 2. Compile to `main.pdf`. (If you're on the Typst app, you'll have to upload the PDF to the project files every time.)
// 3. Uncomment `pdf: path("main.pdf")` above.
// 4. Compile again to `main.pdf`.
// 5. Your laid out zine is on the first page of the PDF.

// You can keep making edits. Just remember to compile to PDF twice after any edits.
// Once to render a PDF with your updated pages and again to render a PDF with the laid out zine.
