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
  const Token(this.type, [this.digit]);

  const Token.digit(int value) : this(TokenType.digit, value);

  final TokenType type;
  final int? digit;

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
