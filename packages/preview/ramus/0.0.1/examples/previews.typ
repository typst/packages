#import "trees.typ": basic, numbered, modal
#set page(width: auto, height: auto, margin: 4pt, fill: none)
#set text(size: 16pt)

#let previews = (basic: basic, numbered: numbered, modal: modal)
#metadata(previews.keys()) <previews>
#previews.at(sys.inputs.at("preview", default: "basic"))
