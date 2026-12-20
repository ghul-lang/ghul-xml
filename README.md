# ghul-xml

Reads, searches, changes and writes XML in [ghūl](https://ghul.dev) programs.

The library is written in ghūl, so it doesn't need a system library or a
package. It works on every target: native, WebAssembly (in a browser or under
Node.js) and .NET.

## using it

`ghul-xml` is a source library: the `ghul` command fetches it and compiles it
into your program. Name it in your `ghul-project.json`:

```json
{
    "name": "prices",
    "targets": ["llvm", "wasm"],
    "sources": ["*.ghul"],
    "dependencies": {
        "ghul-runtime": { "version": ">=63.14.1" },
        "ghul-xml": {
            "git": "https://github.com/ghul-lang/ghul-xml",
            "version": ">=0.1.0"
        }
    }
}
```

```ghul
use default
use Xml

let shop = parse("<shop><item price='3'>tea</item><item price='5'>coffee</item></shop>")!

for item in shop.root.elements("item") do
    write_line("{item.text} costs {item.attribute("price")!}")
od
```

[examples/inventory](examples/inventory) is a longer program. To run it, run
`ghul run --target llvm` in that directory.

## reading a document

| function | what it reads |
|----------|---------------|
| `parse(text)` | a `string` |
| `parse(stream)` | an `IO.Stream` |
| `parse_file(path)` | a file |

Each one returns a `Result`, which holds a `Document`, or an `Error` if it fails.
The document's `root` is its outermost element.

A stream or a file can be in UTF-8, UTF-16, ISO-8859-1 or US-ASCII. The library
uses the encoding that the document declares.

The line breaks and spaces between elements are dropped, unless the element that
holds them has other text in it too. To keep them, put
`xml:space="preserve"` on the element in the document.

## elements

| member | what it is |
|--------|------------|
| `name` | the name as it's written, with its prefix |
| `full_name` | the name's `prefix`, its `local` part, and its namespace (`space`) |
| `attribute(name)` | an attribute's value, or null if the element doesn't have it |
| `attributes` | all the attributes |
| `text` | all the text in the element, at any depth |
| `element(name)` | the first element with that name directly in this one, or null |
| `elements(name)` | the elements with that name directly in this one |
| `descendants(name)` | the elements with that name at any depth |
| `nodes` | everything directly in the element: elements, text, comments and instructions |
| `parent` | the element that holds this one, or null |

Call `elements()` or `descendants()` without a name to get every element.

A name matches the name as it's written in the document, so to find `<p:item>`,
ask for `p:item`.

## finding elements with XPath

`select(path)` returns the elements that an
[XPath 1.0](https://www.w3.org/TR/1999/REC-xpath-19991116/) path finds, in
document order:

```ghul
for item in shop.select("//item[@price > 4]")! do
    write_line(item.text)
od
```

On a document, a path starts at the top, so its first name is the root's. On an
element, it starts at that element. A path that starts with `/` always starts at
the top.

`select` only finds elements, so a path that ends in `@price` or `text()` is an
error. To get an attribute, select its element and call `attribute`. You also
can't use variables, the `following`, `preceding` and `namespace` axes, or the
functions `id` and `lang`.

## changing a document

You can change the elements of a document, or make your own:

```ghul
let milk = Element("item")

milk.set_attribute("price", "2")
milk.text = "milk"

shop.root.add(milk)
```

| member | what it does |
|--------|--------------|
| `set_attribute(name, value)` | changes or adds an attribute |
| `remove_attribute(name)` | removes an attribute |
| `text = value` | replaces everything in the element with text |
| `add(element)` | adds an element at the end of this one |
| `add_after(element)` | adds an element after this one, in the same parent |
| `add_text(text)`, `add_comment(text)` | add text or a comment at the end |
| `remove()` | takes the element out of its parent |
| `clear()` | removes everything in the element, but not its attributes |

An element can only be in one place. If you add one that's already in a
document, it moves. To keep the original where it is, add a `copy()`.

`Document(root)` makes a new document. To put an element in a namespace, pass the
namespace as well as the name: `Element("svg", "http://www.w3.org/2000/svg")`.

## writing

To get a document or an element as XML, put it in a string, `"{shop}"`, or
use `$(shop)`. Each element goes on its own line, indented by two spaces. An element
with text in it stays on one line, because adding spaces would change its text.

The result doesn't include an XML declaration. The library adds any namespace
declarations that are missing.

## large files

`parse` holds the whole document in memory. To read a large file one element at
a time, use `elements_in_file(path, name)`, or `elements(stream, name)`:

```ghul
for page in elements_in_file("pages.xml", "page") do
    write_line(page.element("title")!.text)
od
```

These don't return a `Result`. If the file can't be read to the end, reading the
next element throws a `Ghul.ErrorException`.

To handle each tag and piece of text yourself, use a `Reader`, and call `next()`
until it returns null.

## errors

| error | when |
|-------|------|
| `SYNTAX` | the document isn't well-formed; `line` and `column` say where |
| `CANNOT_READ` | the file or the stream can't be read; `cause` is an `IO.Error` |
| `BAD_PATH` | `select` can't use the path |

## documents from other people

You can read a document that you don't trust. The library never opens a file
or a web address that a document names. If a document uses an entity from another
file, `parse` returns an error. `parse` refuses a document whose entities expand
to far more text than the document itself.

The library doesn't validate a document against a DTD or a schema. It reads the
part of a DTD that's inside the document, for its entities and default
attributes.

## tests

Run `ghul test --target llvm` or `ghul test --target wasm` in `tests`.
`conformance/check.sh llvm` downloads the
[W3C conformance suite](https://www.w3.org/XML/Test/) and runs it. It also takes
`wasm` and `dotnet`.
