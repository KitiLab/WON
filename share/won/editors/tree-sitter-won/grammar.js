module.exports = grammar({
  name: 'won',

  extras: $ => [/[ \t\r]/, $.comment],

  word: $ => $.identifier,

  rules: {
    source_file: $ => repeat($._item),

    _item: $ => choice(
      $.c_import,
      $.import_statement,
      $.const_declaration,
      $.struct_declaration,
      $.enum_declaration,
      $.trait_declaration,
      $.impl_block,
      $.function_declaration,
      $._statement,
      '\n'
    ),

    comment: $ => token(seq('//', /.*/)),

    c_import: $ => seq(
      '#import',
      choice(
        seq('<', /[^>\n]+/, '>'),
        $.string_literal
      )
    ),

    import_statement: $ => seq(
      'import',
      $.module_path
    ),

    module_path: $ => seq(
      $.identifier,
      repeat(seq('::', $.identifier))
    ),

    visibility: $ => 'pub',

    const_declaration: $ => seq(
      optional($.visibility),
      'const',
      field('name', $.identifier),
      ':',
      field('type', $.type_expression),
      '=',
      field('value', $._expression)
    ),

    struct_declaration: $ => seq(
      optional($.visibility),
      'struct',
      field('name', $.identifier),
      optional($.generic_parameters),
      ':'
    ),

    enum_declaration: $ => seq(
      optional($.visibility),
      'enum',
      field('name', $.identifier),
      optional($.generic_parameters),
      ':'
    ),

    trait_declaration: $ => seq(
      optional($.visibility),
      'trait',
      field('name', $.identifier),
      optional($.generic_parameters),
      ':'
    ),

    impl_block: $ => seq(
      'impl',
      optional(seq(field('trait', $.type_expression), 'for')),
      field('type', $.type_expression),
      ':'
    ),

    function_declaration: $ => seq(
      optional($.visibility),
      'fn',
      field('name', $.identifier),
      optional($.generic_parameters),
      $.parameter_list,
      optional(seq('->', field('return_type', $.type_expression))),
      ':'
    ),

    generic_parameters: $ => seq(
      '[',
      $.identifier,
      repeat(seq(',', $.identifier)),
      optional(','),
      ']'
    ),

    parameter_list: $ => seq(
      '(',
      optional(seq($.parameter, repeat(seq(',', $.parameter)), optional(','))),
      ')'
    ),

    parameter: $ => choice(
      seq(optional(choice('&mut', '&')), 'self'),
      seq(field('name', $.identifier), ':', field('type', $.type_expression))
    ),

    type_expression: $ => seq(
      optional(choice('&mut', '&', '*mut', '*const')),
      $.module_path,
      optional(seq('[', $.type_expression, repeat(seq(',', $.type_expression)), ']'))
    ),

    _statement: $ => choice(
      $.let_statement,
      $.var_statement,
      $.return_statement,
      $.if_statement,
      $.elif_statement,
      $.else_statement,
      $.while_statement,
      $.for_statement,
      $.match_statement,
      $.match_arm,
      $.unsafe_block,
      $.break_statement,
      $.continue_statement,
      $.expression_statement
    ),

    let_statement: $ => seq(
      'let',
      field('name', $.identifier),
      optional(seq(':', field('type', $.type_expression))),
      '=',
      field('value', $._expression)
    ),

    var_statement: $ => seq(
      'var',
      field('name', $.identifier),
      optional(seq(':', field('type', $.type_expression))),
      optional(seq('=', field('value', $._expression)))
    ),

    return_statement: $ => prec.right(seq('return', optional($._expression))),
    if_statement: $ => seq('if', $._expression, ':'),
    elif_statement: $ => seq('elif', $._expression, ':'),
    else_statement: $ => seq('else', ':'),
    while_statement: $ => seq('while', $._expression, ':'),
    for_statement: $ => seq('for', $.identifier, 'in', $._expression, ':'),
    match_statement: $ => seq('match', $._expression, ':'),
    match_arm: $ => prec.right(seq(field('pattern', $._expression), '=>', optional($._expression))),
    unsafe_block: $ => seq('unsafe', ':'),
    break_statement: $ => 'break',
    continue_statement: $ => 'continue',
    expression_statement: $ => $._expression,

    _expression: $ => choice(
      $.binary_expression,
      $.unary_expression,
      $.call_expression,
      $.field_expression,
      $.cast_expression,
      $.parenthesized_expression,
      $.fstring_literal,
      $.string_literal,
      $.number_literal,
      $.boolean_literal,
      $.module_path
    ),

    binary_expression: $ => choice(
      prec.left(1, seq($._expression, choice('or', 'and'), $._expression)),
      prec.left(2, seq($._expression, choice('==', '!=', '<=', '>=', '<', '>'), $._expression)),
      prec.left(3, seq($._expression, choice('|', '^', '&'), $._expression)),
      prec.left(4, seq($._expression, choice('<<', '>>'), $._expression)),
      prec.left(5, seq($._expression, choice('+', '-'), $._expression)),
      prec.left(6, seq($._expression, choice('*', '/', '%'), $._expression)),
      prec.right(0, seq($._expression, '=', $._expression))
    ),

    unary_expression: $ => prec(7, seq(choice('not', '-', '&mut', '&', '*'), $._expression)),
    cast_expression: $ => prec.left(8, seq($._expression, 'as', $.type_expression)),
    call_expression: $ => prec(9, seq($._expression, '(', optional(seq($._expression, repeat(seq(',', $._expression)), optional(','))), ')')),
    field_expression: $ => prec.left(10, seq($._expression, '.', $.identifier)),
    parenthesized_expression: $ => seq('(', $._expression, ')'),

    fstring_literal: $ => token(seq('f"', repeat(choice(/[^"\\\n]/, seq('\\', /./))), '"')),
    string_literal: $ => token(seq('"', repeat(choice(/[^"\\\n]/, seq('\\', /./))), '"')),
    number_literal: $ => token(choice(/0x[0-9a-fA-F_]+/, /[0-9][0-9_]*(\.[0-9_]+)?/)),
    boolean_literal: $ => choice('true', 'false'),
    identifier: $ => /[a-zA-Z_][a-zA-Z0-9_]*/
  }
});
