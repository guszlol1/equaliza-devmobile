import 'token.dart';

enum Level {
  easy(points: 1),
  intermediate(points: 2),
  advanced(points: 3),
  hard(points: 5);

  const Level({required this.points});

  final int points;

  // só o fácil aceita divisão não inteira (ex.: 5/2)
  bool get allowsFractionalDivision => this == Level.easy;

  List<TokenType> get operators => switch (this) {
        Level.easy => const [
            TokenType.plus,
            TokenType.minus,
            TokenType.times,
            TokenType.divide,
            TokenType.lparen,
            TokenType.rparen,
            TokenType.sqrt,
            TokenType.cbrt,
            TokenType.factorial,
            TokenType.power,
            TokenType.bar,
            TokenType.floorL,
            TokenType.floorR,
            TokenType.ceilL,
            TokenType.ceilR,
          ],
        Level.intermediate => const [
            TokenType.plus,
            TokenType.minus,
            TokenType.times,
            TokenType.divide,
            TokenType.lparen,
            TokenType.rparen,
            TokenType.sqrt,
            TokenType.cbrt,
            TokenType.factorial,
            TokenType.power,
            TokenType.bar,
          ],
        Level.advanced => const [
            TokenType.plus,
            TokenType.minus,
            TokenType.times,
            TokenType.divide,
            TokenType.lparen,
            TokenType.rparen,
            TokenType.sqrt,
            TokenType.factorial,
            TokenType.bar,
          ],
        Level.hard => const [
            TokenType.plus,
            TokenType.minus,
            TokenType.times,
            TokenType.divide,
            TokenType.lparen,
            TokenType.rparen,
            TokenType.bar,
          ],
      };

  bool allows(TokenType type) =>
      type == TokenType.digit ||
      type == TokenType.equals ||
      operators.contains(type);
}
