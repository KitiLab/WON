(comment) @comment
(string_literal) @string
(fstring_literal) @string.special
(number_literal) @number
(boolean_literal) @constant.builtin

["fn" "let" "var" "const" "pub" "struct" "enum" "impl" "import" "as"
 "if" "elif" "else" "while" "for" "in" "match" "return" "break" "continue"
 "and" "or" "not" "unsafe"] @keyword

(function_declaration name: (identifier) @function)
(struct_declaration name: (identifier) @type)
(enum_declaration name: (identifier) @type)
(const_declaration name: (identifier) @constant)
(parameter name: (identifier) @variable.parameter)
(type_expression) @type
