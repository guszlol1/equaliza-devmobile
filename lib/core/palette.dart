import 'level.dart';
import 'token.dart';

// peças da bandeja de operadores; os pares ( ) | | ⌊ ⌋ ⌈ ⌉ são uma peça só
enum PaletteItem {
  plus(TokenType.plus),
  minus(TokenType.minus),
  times(TokenType.times),
  divide(TokenType.divide),
  paren(TokenType.lparen, TokenType.rparen),
  sqrt(TokenType.sqrt),
  cbrt(TokenType.cbrt),
  factorial(TokenType.factorial),
  power(TokenType.power),
  bar(TokenType.bar, TokenType.bar),
  floor(TokenType.floorL, TokenType.floorR),
  ceil(TokenType.ceilL, TokenType.ceilR),
  equals(TokenType.equals);

  const PaletteItem(this.type, [this.closeType]);

  // peça simples, ou a que abre quando é um par
  final TokenType type;

  // a peça que fecha, só nos pares
  final TokenType? closeType;

  bool get isPair => closeType != null;

  // a peça da bandeja a que um token pertence
  static PaletteItem ofToken(TokenType type) {
    for (final item in values) {
      if (item.type == type || item.closeType == type) return item;
    }
    return PaletteItem.equals;
  }

  // peças que o nível permite, na ordem de exibição
  static List<PaletteItem> forLevel(Level level) => [
        for (final item in values)
          if (item == PaletteItem.equals || level.allows(item.type)) item,
      ];
}
