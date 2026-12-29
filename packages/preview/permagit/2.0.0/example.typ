#import "@preview/permagit:2.0.0" as git

#outline()

#let oid(hex) = git.oid.sha1(path => read(".git/" + path, encoding: none), hex)

#let commit-after-use-packfiles = git.read.commit(
    oid("1fab26395210128ff7296fc08f002243b1e9d313"),
)
#let commit-before-use-packfiles = git.commit.parent(commit-after-use-packfiles)

= Commit

== Headers and message

#let title-case(text) = (
    text
        .split(" ")
        .map(word => upper(word.at(0)) + lower(word.slice(1)))
        .join(" ")
)

#raw({
    for header in ("author", "committer") {
        (
            title-case(header)
                + ": "
                + git.commit.header(commit-after-use-packfiles, header)
                + "\n"
        )
    }
    "\n    " + git.commit.message(commit-after-use-packfiles) + "\n"
})

#assert(
    git.commit.author(commit-after-use-packfiles)
        == git.commit.header(commit-after-use-packfiles, "author"),
)

#assert(
    git.commit.committer(commit-after-use-packfiles)
        == git.commit.header(commit-after-use-packfiles, "committer"),
)

#for (i, parent) in git.commit.parents(commit-after-use-packfiles).enumerate() {
    assert(
        git.commit.parents(commit-after-use-packfiles).at(i)
            == git.commit.parent(commit-after-use-packfiles, nth: i),
    )
}

#assert(
    git.commit.tree(commit-after-use-packfiles)
        == git.read.tree(oid(git.commit.header(
            commit-after-use-packfiles,
            "tree",
        ))),
)

= Tree

== List

#let root = git.commit.tree(commit-after-use-packfiles)

*List (default, non-recursive)*

#raw(git.tree.list(root))

*List recursive*

#raw({
    git.tree.list(root, depth: int.max).split("\n").slice(0, 10).join("\n")
    "\n..."
})

*List subtree*

#raw(git.tree.list(git.read.tree-from-tree(root, "plugin"), depth: int.max))

== Entries

*Custom format entries*

#for entry in git.tree.entries(root, depth: 2) {
    let str-path = entry.path.map(component => str(component)).join("/")
    if entry.type == "tree" {
        text(raw(str-path), fill: blue)
    } else if entry.mode.slice(-3) == bytes("755") {
        text(raw(str-path), fill: green)
    } else {
        raw(str-path)
    }
    linebreak()
}

= Read

== Blob from tree

#let after-readme = git.read.blob-from-tree(
    git.commit.tree(commit-after-use-packfiles),
    "README.md",
)
#let before-readme = git.read.blob-from-tree(
    git.commit.tree(commit-before-use-packfiles),
    "README.md",
)

// blobs should be manually decoded (str decodes utf8)
#raw(str(after-readme.content), lang: "markdown")

= Diff

== Tree

#git.diff.tree(
    git.commit.tree(commit-before-use-packfiles),
    git.commit.tree(commit-after-use-packfiles),
)

== Blob

#raw(
    git.diff.blob(before-readme, after-readme, algorithm: "histogram"),
    lang: "diff",
)

= Example: include a snippet from a particular commit

#let raw-snippet(s, start, end, ..kwargs) = raw(
    s.split("\n").slice(start, end).join("\n"),
    ..kwargs,
)

#raw-snippet(
    str(
        git
            .read
            .blob-from-tree(
                git.commit.tree(git.read.commit(
                    oid(
                        "7c31205a6a52e602c101c14a94dc89b78da5c138",
                    ),
                )),
                "Makefile",
            )
            .content,
    ),
    5,
    8,
    lang: "makefile",
)

= Example: Read all blobs in a tree recursively

(next page)

#import "@local/infer:0.1.0" as infer

// https://sitandr.github.io/typst-examples-book/book/typstonomicon/try_catch.html
#let maybe-raw(o, path, lang: none) = context {
    let label = label(path.map(component => str(component)).join("/"))
    let first-time = query((context {}).func()).len() == 0
    if first-time or query(label).len() > 0 {
        return [#raw(str(o), lang: lang)#label]
    }
    return rect(width: 50%, height: 5em, fill: luma(235), stroke: 1pt)[
        #set align(center + horizon)
        Raw blob not decoded
    ]
}

#let format-size(size) = {
    let units = ("B", "KiB", "MiB", "GiB", "TiB")
    let value = float(size)
    let unit = 0

    while value >= 1024 and unit < units.len() - 1 {
        value /= 1024
        unit += 1
    }

    let digits = if value >= 100 { 0 } else if value >= 10 { 1 } else { 2 }

    return str(calc.round(value, digits: digits)) + " " + units.at(unit)
}

#let root = git.commit.tree(git.read.commit(
    oid(
        "7c31205a6a52e602c101c14a94dc89b78da5c138",
    ),
))

#{
    let str-path

    for entry in git.tree.entries(root, depth: int.max) {
        pagebreak(weak: true)

        str-path = entry.path.map(component => str(component)).join("/")

        heading(
            [Blob: #raw(str-path)],
            level: 2,
        )

        if entry.type != "blob" { panic(entry.type) }
        let o = git.read.blob-from-tree(root, entry.path).content
        let (size, infer) = (o.len(), infer.infer(blob: o, path: str-path))
        line(length: 100%)
        (format-size(size), ..infer.values())
            .filter(item => item != none)
            .join(" | ")
        line(length: 100%)

        maybe-raw(o, entry.path, lang: infer.extension)
    }
}
