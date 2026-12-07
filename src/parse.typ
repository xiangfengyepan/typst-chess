// Turns the document body into a list of move tokens.

#let _space = [ ].func()
#let _results = ("1-0", "0-1", "1/2-1/2", "½-½", "*")

/// Plain text of a body: text kept, every structural element becomes a space.
#let to-plain(it) = {
  if it == none { return "" }
  if type(it) == str { return it }
  let f = it.func()
  if f == text { return it.text }
  if f == _space or f == linebreak or f == parbreak { return " " }
  if f == smartquote { return "'" }
  if it.has("children") { return it.children.map(to-plain).fold("", (a, b) => a + b) }
  if it.has("body") { return " " + to-plain(it.body) + " " }
  if it.has("text") { return it.text }
  ""
}

/// Move tokens in order: move numbers, {comments} and results removed.
#let tokens(body) = {
  let s = to-plain(body).replace(regex("\{[^}]*\}"), " ")
  s
    .split(regex("\s+"))
    .map(t => t.replace(regex("^\d+(\.|…)+"), ""))
    .filter(t => t != "" and t not in _results and t.match(regex("^[.…]+$")) == none)
}
