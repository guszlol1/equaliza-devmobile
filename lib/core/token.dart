enum TokenType {
  digit,
  plus,
  minus,
  times,
  divide,
  lparen,
  rparen,
  sqrt,
  cbrt,
  factorial,
  power,
  bar,
  floorL,
  floorR,
  ceilL,
  ceilR,
  equals,
}

class Token {
  const Token(this.type, [this.digit, this.pair]);

  const Token.digit(int value) : this(TokenType.digit, value);

  // peça de um par ( ) | | ⌊ ⌋ ⌈ ⌉: as duas pontas têm o mesmo número
  const Token.paired(TokenType type, int pair) : this(type, null, pair);

  final TokenType type;
  final int? digit;

  // só as peças criadas pela interface têm par; não entra na igualdade
  final int? pair;

  bool get isDigit => type == TokenType.digit;
  bool get isEquals => type == TokenType.equals;

  bool get isOperator => !isDigit && !isEquals;

  String get symbol => switch (type) {
        TokenType.digit => '$digit',
        TokenType.plus => '+',
        TokenType.minus => '−',
        TokenType.times => '×',
        TokenType.divide => '÷',
        TokenType.lparen => '(',
        TokenType.rparen => ')',
        TokenType.sqrt => '√',
        TokenType.cbrt => '∛',
        TokenType.factorial => '!',
        TokenType.power => '**',
        TokenType.bar => '|',
        TokenType.floorL => '⌊',
        TokenType.floorR => '⌋',
        TokenType.ceilL => '⌈',
        TokenType.ceilR => '⌉',
        TokenType.equals => '=',
      };

  @override
  bool operator ==(Object other) =>
      other is Token && other.type == type && other.digit == digit;

  @override
  int get hashCode => Object.hash(type, digit);

  @override
  String toString() => symbol;
}
