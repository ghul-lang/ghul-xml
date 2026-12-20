# Cloud code review brief

What this repository is, and what to watch for in it. Everything else - what PR
context is available, how to post a review, what makes a finding worth raising,
comment hygiene, PR-description shape, the versioning mechanism - comes from the
review workflow's runtime notes. Don't restate it here: this file is read first,
so a stale copy would silently override the current text.

## What this repo is

`ghul-xml` is a ghūl source library: it reads, changes, searches and writes XML.
A project names this repository in its `ghul-project.json`, and `ghul` compiles
the library's sources into the program. There is no package. A release is a git
tag.

It is written in ghūl throughout, and the same sources run on the llvm, wasm and
dotnet targets. `src/reader.ghul` and `src/doctype.ghul` are the parser, which
gives one event at a time. The tree (`src/document.ghul`, `src/parse.ghul`) and
the reader of large files are both built on it. `src/path.ghul` and
`src/selection.ghul` are the XPath that `select` takes.

## What to watch for here

- **A document is untrusted input.** Nothing in one makes the library open a
  file or use the network: an entity held elsewhere is reported, never fetched.
  What entities expand to stays bounded, in values as well as in text.
- **No recursion over a document.** Elements can be nested hundreds of thousands
  deep, so anything that goes through a tree keeps its own stack.
- **Time stays proportional to size**, for many attributes, many namespaces, long
  text and deep nesting alike.
- **Only well-formed output.** What the writer produces reads back as the same
  tree, and a name or character that couldn't be is refused when it is set.
- **No target's own library.** No `System.*`, and nothing only one target has.
- **`conformance/run.expected`** changes only for the better. The `FAIL` lines in
  it are documents that are wrong in a file the library doesn't read.
- **The README stays true.**

## Versioning

Major means a consumer's existing program stops compiling. Minor means
additions. Patch is a fix that a correct program can't tell apart.
