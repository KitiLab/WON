; WON 4.6.A highlights query for Zed
(comment) @comment
(string) @string
(integer) @number
(float) @number

[
  "if"
  "elif"
  "else"
  "while"
  "for"
  "in"
  "return"
  "break"
  "continue"
  "match"
  "import"
  "from"
  "as"
  "and"
  "or"
  "not"
] @keyword

(true) @boolean
(false) @boolean
(identifier) @variable
(call function: (identifier) @function)
(call function: (attribute attribute: (identifier) @function.method))
