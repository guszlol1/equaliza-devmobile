import 'level.dart';
import 'token.dart';

// procura uma igualdade verdadeira para o número (usado no sorteio e ao pular)
// busca exaustiva nos operadores binários; unários só quando o resultado é exato
class Solver {
  const Solver(this.level);

  final Level level;

  static const int _limit = 10000000;
  static const int _unaryRounds = 2;

  List<Token>? solve(String number) {
    final digits = number.split('').map(int.parse).toList();
    final n = digits.length;
    final memo = <(int, int), Map<_Frac, _Expr>>{};

    Map<_Frac, _Expr> reach(int i, int j) =>
        memo[(i, j)] ??= _reachable(digits, i, j, reach);

    // tenta primeiro o corte no meio, que dá respostas mais simples
    final cuts = [for (var k = 0; k < n - 1; k++) k]
      ..sort((a, b) =>
          ((2 * a + 2 - n).abs()).compareTo((2 * b + 2 - n).abs()));
    for (final k in cuts) {
      final left = reach(0, k);
      final right = reach(k + 1, n - 1);
      _Expr? bestL;
      _Expr? bestR;
      for (final entry in left.entries) {
        final r = right[entry.key];
        if (r == null) continue;
        final size = entry.value.tokens.length + r.tokens.length;
        if (bestL == null ||
            size < bestL.tokens.length + bestR!.tokens.length) {
          bestL = entry.value;
          bestR = r;
        }
      }
      if (bestL != null) {
        return [
          ...bestL.tokens,
          const Token(TokenType.equals),
          ...bestR!.tokens,
        ];
      }
    }
    return null;
  }

  bool isSolvable(String number) => solve(number) != null;

  bool _has(TokenType t) => level.operators.contains(t);

  Map<_Frac, _Expr> _reachable(
    List<int> digits,
    int i,
    int j,
    Map<_Frac, _Expr> Function(int, int) reach,
  ) {
    final out = <_Frac, _Expr>{};
    void add(_Frac? value, _Expr Function() build) {
      if (value == null || out.containsKey(value)) return;
      out[value] = build();
    }

    if (i == j) {
      add(_Frac(digits[i], 1), () => _Expr([Token.digit(digits[i])], true));
    } else {
      for (var k = i; k < j; k++) {
        final left = reach(i, k);
        final right = reach(k + 1, j);
        for (final a in left.entries) {
          for (final b in right.entries) {
            _Expr bin(TokenType op) => _Expr(
                  [...a.value.atom, Token(op), ...b.value.atom],
                  false,
                );
            add(a.key + b.key, () => bin(TokenType.plus));
            add(a.key - b.key, () => bin(TokenType.minus));
            add(a.key * b.key, () => bin(TokenType.times));
            final q = a.key / b.key;
            if (q != null && (level.allowsFractionalDivision || q.isInt)) {
              add(q, () => bin(TokenType.divide));
            }
            if (_has(TokenType.power)) {
              add(a.key.pow(b.key), () => bin(TokenType.power));
            }
          }
        }
      }
    }

    for (var round = 0; round < _unaryRounds; round++) {
      for (final e in out.entries.toList()) {
        final v = e.key;
        final x = e.value;
        if (_has(TokenType.factorial)) {
          add(v.factorial(),
              () => _Expr([...x.atom, const Token(TokenType.factorial)], true));
        }
        if (_has(TokenType.sqrt)) {
          add(v.root(2),
              () => _Expr([const Token(TokenType.sqrt), ...x.atom], false));
        }
        if (_has(TokenType.cbrt)) {
          add(v.root(3),
              () => _Expr([const Token(TokenType.cbrt), ...x.atom], false));
        }
        if (_has(TokenType.floorL) && !v.isInt) {
          add(
            v.floor(),
            () => _Expr([
              const Token(TokenType.floorL),
              ...x.tokens,
              const Token(TokenType.floorR),
            ], true),
          );
          add(
            v.ceil(),
            () => _Expr([
              const Token(TokenType.ceilL),
              ...x.tokens,
              const Token(TokenType.ceilR),
            ], true),
          );
        }
        if (v.n != 0) {
          add(_Frac(-v.n, v.d),
              () => _Expr([const Token(TokenType.minus), ...x.atom], false));
        }
      }
    }
    return out;
  }
}

// expressão parcial: as peças e se pode ser usada sem parênteses
class _Expr {
  _Expr(this.tokens, this.isAtom);

  final List<Token> tokens;
  final bool isAtom;

  List<Token> get atom => isAtom
      ? tokens
      : [
          const Token(TokenType.lparen),
          ...tokens,
          const Token(TokenType.rparen),
        ];
}

// fração exata, para não depender de ponto flutuante
class _Frac {
  _Frac._(this.n, this.d);

  factory _Frac(int n, int d) {
    if (d < 0) {
      n = -n;
      d = -d;
    }
    final g = n.gcd(d);
    return g > 1 ? _Frac._(n ~/ g, d ~/ g) : _Frac._(n, d);
  }

  final int n;
  final int d;

  bool get isInt => d == 1;

  static _Frac? _bounded(int n, int d) {
    final f = _Frac(n, d);
    if (f.n.abs() > Solver._limit || f.d > Solver._limit) return null;
    return f;
  }

  _Frac? operator +(_Frac o) => _bounded(n * o.d + o.n * d, d * o.d);
  _Frac? operator -(_Frac o) => _bounded(n * o.d - o.n * d, d * o.d);
  _Frac? operator *(_Frac o) => _bounded(n * o.n, d * o.d);
  _Frac? operator /(_Frac o) => o.n == 0 ? null : _bounded(n * o.d, d * o.n);

  _Frac? pow(_Frac e) {
    if (!e.isInt || e.n.abs() > 24) return null;
    if (n == 0) return e.n > 0 ? this : null;
    final base = e.n < 0 ? _Frac(d, n) : this;
    _Frac? result = _Frac(1, 1);
    for (var k = 0; k < e.n.abs(); k++) {
      result = result! * base;
      if (result == null) return null;
    }
    return result;
  }

  _Frac? factorial() {
    if (!isInt || n < 0 || n > 10 || n == 1 || n == 2) return null;
    var r = 1;
    for (var k = 2; k <= n; k++) {
      r *= k;
    }
    return _Frac(r, 1);
  }

  _Frac? root(int degree) {
    // raízes de 0 e 1 não mudam o valor; negativos ficam fora
    if (n <= 1) return null;
    final rn = _exactRoot(n, degree);
    final rd = _exactRoot(d, degree);
    if (rn == null || rd == null) return null;
    return _Frac(rn, rd);
  }

  _Frac floor() => _Frac((n / d).floor(), 1);
  _Frac ceil() => _Frac((n / d).ceil(), 1);

  static int? _exactRoot(int v, int degree) {
    var r = 1;
    while (true) {
      var p = 1;
      for (var k = 0; k < degree; k++) {
        p *= r;
      }
      if (p == v) return r;
      if (p > v) return null;
      r++;
    }
  }

  @override
  bool operator ==(Object other) =>
      other is _Frac && other.n == n && other.d == d;

  @override
  int get hashCode => Object.hash(n, d);
}
