import 'package:equaliza/core/emplake_compiler.dart' as emplake;
import 'package:equaliza/core/expression.dart';
import 'package:equaliza/core/level.dart';
import 'package:equaliza/core/solver.dart';
import 'package:equaliza/core/token.dart';
import 'package:flutter_test/flutter_test.dart';

List<Token> t(String s) {
  const map = {
    '+': TokenType.plus,
    '-': TokenType.minus,
    '*': TokenType.times,
    '/': TokenType.divide,
    '(': TokenType.lparen,
    ')': TokenType.rparen,
    'r': TokenType.sqrt,
    'c': TokenType.cbrt,
    '!': TokenType.factorial,
    '^': TokenType.power,
    '|': TokenType.bar,
    '[': TokenType.floorL,
    ']': TokenType.floorR,
    '{': TokenType.ceilL,
    '}': TokenType.ceilR,
    '=': TokenType.equals,
  };
  return [
    for (final c in s.replaceAll(' ', '').split(''))
      map.containsKey(c) ? Token(map[c]!) : Token.digit(int.parse(c)),
  ];
}

void main() {
  group('checkEquation', () {
    test('aceita igualdades verdadeiras', () {
      expect(checkEquation(t('r(8+1) = 3^1'), Level.easy).isTrue, isTrue);
      expect(checkEquation(t('(5-2)! = 6*1'), Level.advanced).isTrue, isTrue);
      expect(checkEquation(t('-(2-5) = 3*1'), Level.hard).isTrue, isTrue);
      expect(checkEquation(t('|2-5| = 3*1'), Level.hard).isTrue, isTrue);
      expect(checkEquation(t('c8 = 2*1'), Level.intermediate).isTrue, isTrue);
      expect(checkEquation(t('[5/2] = 2*1'), Level.easy).isTrue, isTrue);
      expect(checkEquation(t('{5/2} = 3*1'), Level.easy).isTrue, isTrue);
      expect(checkEquation(t('2^3^1 = 8'), Level.easy).isTrue, isTrue);
      expect(checkEquation(t('-2^2 = -4'), Level.easy).isTrue, isTrue);
    });

    test('informa os valores quando os lados diferem', () {
      final r = checkEquation(t('1+2 = 3+4'), Level.hard);
      expect(r.isTrue, isFalse);
      expect(r.error, isNull);
      expect(r.left, 3);
      expect(r.right, 7);
    });

    test('só o nível fácil aceita divisão não inteira', () {
      expect(checkEquation(t('5/2 = 5/2'), Level.easy).isTrue, isTrue);
      expect(
        checkEquation(t('5/2 = 5/2'), Level.intermediate).error,
        ExprError.nonIntegerDivision,
      );
      expect(checkEquation(t('6/2 = 3*1'), Level.hard).isTrue, isTrue);
    });

    test('recusa operadores fora do nível', () {
      expect(
        checkEquation(t('r9 = 3*1'), Level.hard).error,
        ExprError.operatorNotAllowed,
      );
      expect(
        checkEquation(t('c8 = 2*1'), Level.advanced).error,
        ExprError.operatorNotAllowed,
      );
    });

    test('detecta fórmulas mal formadas', () {
      ExprError? err(String s) => checkEquation(t(s), Level.easy).error;
      expect(err('12 = 3*4'), ExprError.missingOperator);
      expect(err('1+2 3+4'), ExprError.missingEquals);
      expect(err('= 1+2+3+4'), ExprError.emptySide);
      expect(err('(1+2 = 3*1'), ExprError.unbalanced);
      expect(err('1+2) = 3*1'), ExprError.unbalanced);
      expect(err('1+ = 2*3*4'), ExprError.syntax);
      expect(err('1/0 = 2*3'), ExprError.divisionByZero);
      expect(err('(1/2)! = 3*4'), ExprError.invalidFactorial);
      expect(err('r(1-3) = 2*4'), ExprError.invalidOperation);
    });
  });

  group('toLatex', () {
    test('gera LaTeX da fórmula completa', () {
      expect(toLatex(t('r(8+1) = 3^1')), r'\sqrt{8 + 1} = {3}^{1}');
      expect(toLatex(t('(5-2)! = 6*1')),
          r'\left(5 - 2\right)! = 6 \times 1');
      expect(toLatex(t('c8 = 4/2')), r'\sqrt[3]{8} = 4/2');
      expect(toLatex(t('[5/2] = |2|*1')),
          r'\left\lfloor 5/2\right\rfloor = \left|2\right| \times 1');
    });

    test('divisão aparece como n/m, mantendo os parênteses do jogador', () {
      expect(toLatex(t('(5-2)/3 = 1*1')),
          r'\left(5 - 2\right)/3 = 1 \times 1');
      expect(toLatex(t('8/(4/2) = 2*2')),
          r'8/\left(4/2\right) = 2 \times 2');
      expect(toLatex(t('1+6/3 = 3')), r'1 + 6/3 = 3');
    });

    test('mostra uma prévia mesmo com a fórmula incompleta', () {
      expect(toLatex(t('1+ = 2')), r'1 \; + = 2');
      expect(toLatex(t('12 = 34')), r'1 \; 2 = 3 \; 4');
      expect(toLatex(t('r01 = 75')), r'\sqrt{0} \; 1 = 7 \; 5');
      expect(toLatex(t('2*3 4 =')), r'2 \times 3 \; 4 = \square');
    });
  });

  group('verificação cruzada com isExprTrue (emplake-expressions)', () {
    test('toEmplakeString separa os dígitos e traduz os operadores', () {
      expect(toEmplakeString(t('r(8+1) = 3^1')), 'sqrt2 ( 8 + 1 ) = 3 ** 1');
      expect(toEmplakeString(t('c8 = 4/2')), 'sqrt3 8 = 4 / 2');
      expect(toEmplakeString(t('(5-2)! = 6*1')), '( 5 - 2 ) ! = 6 * 1');
    });

    test('isExprTrue aceita as mesmas igualdades simples', () {
      for (final (formula, level) in [
        ('r(8+1) = 3^1', Level.easy),
        ('(5-2)! = 6*1', Level.advanced),
        ('-(2-5) = 3*1', Level.hard),
        ('c8 = 2*1', Level.intermediate),
      ]) {
        final tokens = t(formula);
        expect(checkEquation(tokens, level).isTrue, isTrue, reason: formula);
        expect(emplake.isExprTrue(toEmplakeString(tokens)), isTrue,
            reason: formula);
      }
      expect(emplake.isExprTrue(toEmplakeString(t('1+2 = 3+4'))), isFalse);
    });

    test('no nível difícil as duas verificações concordam nas soluções', () {
      const unsupported = {
        TokenType.bar,
        TokenType.floorL,
        TokenType.floorR,
        TokenType.ceilL,
        TokenType.ceilR,
      };
      final solver = Solver(Level.hard);
      var compared = 0;
      final differences = <String>[];
      for (var n = 0; n < 10000; n += 13) {
        final number = n.toString().padLeft(4, '0');
        final solution = solver.solve(number);
        if (solution == null) continue;
        // o isExprTrue não tem módulo, piso nem teto
        if (solution.any((tk) => unsupported.contains(tk.type))) continue;
        compared++;
        final mine = checkEquation(solution, Level.hard).isTrue;
        final theirs = emplake.isExprTrue(toEmplakeString(solution));
        if (mine != theirs) {
          differences.add('$number: ${solution.join(' ')}');
        }
      }
      // ignore: avoid_print
      print('comparadas $compared soluções, ${differences.length} diferenças');
      expect(compared, greaterThan(50));
      expect(differences, isEmpty, reason: differences.take(5).join('\n'));
    });
  });

  group('Solver', () {
    test('toda solução encontrada é uma igualdade válida no nível', () {
      for (final level in Level.values) {
        final solver = Solver(level);
        var solvable = 0;
        for (var n = 0; n < 10000; n += 7) {
          final number = n.toString().padLeft(4, '0');
          final solution = solver.solve(number);
          if (solution == null) continue;
          solvable++;
          final digits = solution.where((t) => t.isDigit).join();
          expect(digits, number, reason: 'ordem dos dígitos em $number');
          final check = checkEquation(solution, level);
          expect(check.isTrue, isTrue,
              reason: '$level $number: ${solution.join(' ')}');
        }
        // ignore: avoid_print
        print('${level.name}: $solvable de 1429 números com solução');
        expect(solvable, greaterThan(500));
      }
    });

    test('resolve exemplos conhecidos', () {
      expect(Solver(Level.hard).isSolvable('1236'), isTrue); // 1+2+3 = 6
      expect(Solver(Level.advanced).isSolvable('5261'), isTrue);
      expect(Solver(Level.easy).isSolvable('8131'), isTrue);
    });
  });
}
