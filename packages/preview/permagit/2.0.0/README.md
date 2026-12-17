# Permagit

[Typst] package to read from Git repositories within the *project root*
using [`flate-2`](https://docs.rs/flate2) to decode Git objects.

[Typst]: https://typst.app

<!-- Table of contents maintained by marksman language server code action "Table of Contents" -->

<!--toc:start-->
- [Permagit](#permagit)
- [Installation as local package](#installation-as-local-package)
- [Usage](#usage)
  - [Examples](#examples)
  - [Write multi-pack-index](#write-multi-pack-index)
  - [How to use refs in files under project root](#how-to-use-refs-in-files-under-project-root)
  - [Workaround to access files](#workaround-to-access-files)
<!--toc:end-->

# Installation as local package

```bash
make install
```

The installed version can be imported by prefixing the package name with `@local`.

```typst no-run
#import "@local/permagit:2.0.0" as git
```

# Usage

**Important requirement:** [valid multi-pack-index file.](README.md#write-multi-pack-index)

```typst no-run
#import "@preview/permagit:2.0.0" as git
#let oid(hex) = git.oid.sha1(path => read(".git/" + path, encoding: none), hex)

#let commit = git.read.commit(oid("1fab26395210128ff7296fc08f002243b1e9d313"))
#let tree = git.commit.tree(commit)
                                                                                           
#str(git.read.blob-from-tree(tree, "plugin/src/lib.rs").content)
```

## Examples

[`example.typ`](example.typ)

## Write multi-pack-index

Run the following test to verify multi-pack-index exists

```bash
test -f "$(git rev-parse --git-path objects/pack/multi-pack-index)" \
    && git multi-pack-index verify
```

To prevent core `object.read` and other functions that depend on this internal
implementation from causing a panic, multi-pack-index must exist.

core.multiPackIndex config setting is on by default

```bash
git config set core.multiPackIndex true
```

Before running the following commands, **the Git repository must contain at
least one object.**

Write initial multi-pack-index

```bash
git multi-pack-index write
```

However, `git multi-pack-index write` only works with at least one pack file to
index, so repacking loose objects in pack files may required before writing
multi-pack-index

```bash
git repack -ad
git multi-pack-index write
```

## How to use refs in files under project root

This package cannot read Git refs because Git always prioritizes loose refs
over packed refs and Typst will panic on reading a file that does not exist.
Furthermore, in the case that there is no loose ref and there is a packed ref,
Typst does not provide the necessary feature to check if the loose ref exists
before checking packed refs.

However, refs can be saved in Typst project files:

```bash
git rev-parse master > master
git rev-parse my-tag > my-tag
```

These operations could be included a makefile or other build process.

## Workaround to access files

```typst no-run
#let r(path) = read(".git/" + path, encoding: none)
#let r1(path) = read("sources/another-super-cool-repository.git/" + path, encoding: none)
```

These functions should return `bytes` from reading files in the bare Git
repository using relative paths (relative to the repository).

This can be thought of as "giving local read permission."

Localread is propagated in the return value of `git.oid.sha1` and
`git.oid.sha256` such that localread need only be provided when making a new
object ID.

See also:

- <https://forum.typst.app/t/why-are-paths-always-relative-to-the-current-file/306>
- <https://forum.typst.app/t/how-to-access-files-local-to-caller/2282>
