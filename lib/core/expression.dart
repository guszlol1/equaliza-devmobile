import 'dart:math' as math;

import 'level.dart';
import 'token.dart';

enum ExprError {
  missingEquals,
  emptySide,
  missingOperator,
  unbalanced,
  syntax,
  divisionByZero,
  nonIntegerDivision,
  invalidFactorial,
  invalidOperation,
  tooLarge,
  operatorNotAllowed,
}

class ExprException implements Exception {
  const ExprException(this.error);
  final ExprError error;

  @override
  String toString() => 'ExprException(${error.name})';
}

class CheckResult {
  const CheckResult.ok(this.left, this.right)
      : error = null,
        isTrue = true;
  const CheckResult.different(this.left, this.right)
      : error = null,
        isTrue = false;
  const CheckResult.invalid(ExprError this.error)
      : left = null,
        right = null,
        isTrue = false;

  final bool isTrue;
  final ExprError? error;
  final double? left;
  final double? right;
}


sealed class Node {
  const Node();

  double eval(Level level);

  String tex();
}

class Num extends Node {
  const Num(this.value);
  final int value;

  @override
  double eval(Level level) => value.toDouble();

  @override
  String tex() => '$value';
}

class Binary extends Node {
  const Binary(this.op, this.left, this.right);
  final TokenType op;
  final Node left;
  final Node right;

  @override
  double eval(Level level) {
    final a = left.eval(level);
    final b = right.eval(level);
    final double r;
    switch (op) {
      case TokenType.plus:
        r = a + b;
      case TokenType.minus:
        r = a - b;
      case TokenType.times:
        r = a * b;
      case TokenType.divide:
        if (b == 0) throw const ExprException(ExprError.divisionByZero);
        r = a / b;
        if (!level.allowsFractionalDivision && !_isInteger(r)) {
          throw const ExprException(ExprError.nonIntegerDivision);
        }
      case TokenType.power:
        r = math.pow(a, b).toDouble();
        if (r.isNaN) throw const ExprException(ExprError.invalidOperation);
      default:
        throw const ExprException(ExprError.syntax);
    }
    return _checked(r);
  }

  @override
  String tex() => switch (op) {
        TokenType.plus => '${left.tex()} + ${right.tex()}',
        TokenType.minus => '${left.tex()} - ${right.tex()}',
        TokenType.times => '${left.tex()} \\times ${right.tex()}',
        // n/m em vez de \frac: fica mais fácil de ligar ao número original
        TokenType.divide => '${left.tex()}/${right.tex()}',
        TokenType.power => '{${left.tex()}}^{${_stripParens(right).tex()}}',
        _ => '',
      };
}

class Negate extends Node {
  const Negate(this.child);
  final Node child;

  @override
  double eval(Level level) => -child.eval(level);

  @override
  String tex() => '-${child.tex()}';
}

class Root extends Node {
  const Root(this.degree, this.child);
  final int degree;
  final Node child;

  @override
  double eval(Level level) {
    final v = child.eval(level);
    if (degree == 2) {
      if (v < 0) throw const ExprException(ExprError.invalidOperation);
      return _snap(math.sqrt(v));
    }
    final r = math.pow(v.abs(), 1 / 3).toDouble();
    return _snap(v < 0 ? -r : r);
  }

  @override
  String tex() {
    final inner = _stripParens(child).tex();
    return degree == 2 ? '\\sqrt{$inner}' : '\\sqrt[3]{$inner}';
  }
}

class Factorial extends Node {
  const Factorial(this.child);
  final Node child;

  @override
  double eval(Level level) {
    final v = child.eval(level);
    if (!_isInteger(v) || v < -0.5) {
      throw const ExprException(ExprError.invalidFactorial);
    }
    final n = v.round();
    if (n > 170) throw const ExprException(ExprError.tooLarge);
    var r = 1.0;
    for (var i = 2; i <= n; i++) {
      r *= i;
    }
    return r;
  }

  @override
  String tex() => '${child.tex()}!';
}

// parênteses, módulo, piso e teto
class Group extends Node {
  const Group(this.open, this.child);
  final TokenType open;
  final Node child;

  @override
  double eval(Level level) {
    final v = child.eval(level);
    return switch (open) {
      TokenType.bar => v.abs(),
      TokenType.floorL => _snap(v).floorToDouble(),
      TokenType.ceilL => _snap(v).ceilToDouble(),
      _ => v,
    };
  }

  @override
  String tex() {
    final inner = child.tex();
    return switch (open) {
      TokenType.bar => '\\left|$inner\\right|',
      TokenType.floorL => '\\left\\lfloor $inner\\right\\rfloor',
      TokenType.ceilL => '\\left\\lceil $inner\\right\\rceil',
      _ => '\\left($inner\\right)',
    };
  }
}

Node _stripParens(Node n) =>
    n is Group && n.open == TokenType.lparen ? n.child : n;

bool _isInteger(double v) => (v - v.roundToDouble()).abs() < 1e-9;

// arredonda erro de ponto flutuante (ex.: ∛27 = 3.0000000000000004)
double _snap(double v) => _isInteger(v) ? v.roundToDouble() : v;

double _checked(double v) {
  if (!v.isFinite || v.abs() > 1e15) {
    throw const ExprException(ExprError.tooLarge);
  }
  return v;
}


// analisador por descida recursiva, cada lado da igualdade:
//     soma     := produto (("+" | "-") produto)*
//     produto  := unario (("*" | "/") unario)*
//     unario   := ("-" | "+" | "√" | "∛") unario | potencia
//     potencia := posfixo ("**" unario)?
//     posfixo  := primario "!"*
//     primario := dígito | (soma) | |soma| | ⌊soma⌋ | ⌈soma⌉
class _Parser {
  _Parser(this.tokens);

  final List<Token> tokens;
  int pos = 0;

  TokenType? get _peek => pos < tokens.length ? tokens[pos].type : null;

  Node parse() {
    if (tokens.isEmpty) throw const ExprException(ExprError.emptySide);
    final node = _sum();
    if (pos < tokens.length) {
      throw ExprException(_errorAt(tokens[pos].type));
    }
    return node;
  }

  ExprError _errorAt(TokenType t) => switch (t) {
        TokenType.digit ||
        TokenType.lparen ||
        TokenType.floorL ||
        TokenType.ceilL ||
        TokenType.sqrt ||
        TokenType.cbrt =>
          ExprError.missingOperator,
        TokenType.rparen ||
        TokenType.floorR ||
        TokenType.ceilR ||
        TokenType.bar =>
          ExprError.unbalanced,
        _ => ExprError.syntax,
      };

  Node _sum() {
    var node = _product();
    while (_peek == TokenType.plus || _peek == TokenType.minus) {
      final op = tokens[pos++].type;
      node = Binary(op, node, _product());
    }
    return node;
  }

  Node _product() {
    var node = _unary();
    while (_peek == TokenType.times || _peek == TokenType.divide) {
      final op = tokens[pos++].type;
      node = Binary(op, node, _unary());
    }
    return node;
  }

  Node _unary() {
    switch (_peek) {
      case TokenType.minus:
        pos++;
        return Negate(_unary());
      case TokenType.plus:
        pos++;
        return _unary();
      case TokenType.sqrt:
        pos++;
        return Root(2, _unary());
      case TokenType.cbrt:
        pos++;
        return Root(3, _unary());
      default:
        return _power();
    }
  }

  Node _power() {
    final base = _postfix();
    if (_peek == TokenType.power) {
      pos++;
      return Binary(TokenType.power, base, _unary());
    }
    return base;
  }

  Node _postfix() {
    var node = _primary();
    while (_peek == TokenType.factorial) {
      pos++;
      node = Factorial(node);
    }
    return node;
  }

  Node _primary() {
    final t = _peek;
    if (t == null) throw const ExprException(ExprError.syntax);
    switch (t) {
      case TokenType.digit:
        return Num(tokens[pos++].digit!);
      case TokenType.lparen:
        return _group(t, TokenType.rparen);
      case TokenType.bar:
        return _group(t, TokenType.bar);
      case TokenType.floorL:
        return _group(t, TokenType.floorR);
      case TokenType.ceilL:
        return _group(t, TokenType.ceilR);
      case TokenType.rparen || TokenType.floorR || TokenType.ceilR:
        throw const ExprException(ExprError.unbalanced);
      default:
        throw const ExprException(ExprError.syntax);
    }
  }

  Node _group(TokenType open, TokenType close) {
    pos++;
    if (_peek == close) throw const ExprException(ExprError.syntax);
    final inner = _sum();
    if (_peek != close) throw const ExprException(ExprError.unbalanced);
    pos++;
    return Group(open, inner);
  }
}


(List<Token>, List<Token>) _split(List<Token> tokens) {
  final i = tokens.indexWhere((t) => t.isEquals);
  if (i < 0) throw const ExprException(ExprError.missingEquals);
  return (tokens.sublist(0, i), tokens.sublist(i + 1));
}

CheckResult checkEquation(List<Token> tokens, Level level) {
  try {
    if (tokens.any((t) => !level.allows(t.type))) {
      throw const ExprException(ExprError.operatorNotAllowed);
    }
    final (l, r) = _split(tokens);
    final left = _Parser(l).parse().eval(level);
    final right = _Parser(r).parse().eval(level);
    final tolerance =
        1e-9 * math.max(1.0, math.max(left.abs(), right.abs()));
    return (left - right).abs() <= tolerance
        ? CheckResult.ok(left, right)
        : CheckResult.different(left, right);
  } on ExprException catch (e) {
    return CheckResult.invalid(e.error);
  }
}

// converte a fórmula em latex; se estiver incompleta, mostra uma prévia
String toLatex(List<Token> tokens) {
  final i = tokens.indexWhere((t) => t.isEquals);
  if (i < 0) return _sideTex(tokens);
  return '${_sideTex(tokens.sublist(0, i))} = '
      '${_sideTex(tokens.sublist(i + 1))}';
}

String _sideTex(List<Token> side) {
  if (side.isEmpty) return '\\square';
  try {
    return _Parser(side).parse().tex();
  } on ExprException {
    return _partialTex(side);
  }
}

// pega o maior trecho válido a partir de cada posição; o resto vai símbolo a símbolo
String _partialTex(List<Token> side) {
  final pieces = <String>[];
  var start = 0;
  while (start < side.length) {
    String? piece;
    var end = side.length;
    for (; end > start; end--) {
      try {
        piece = _Parser(side.sublist(start, end)).parse().tex();
        break;
      } on ExprException {
        continue;
      }
    }
    if (piece == null) {
      pieces.add(_rawTex(side[start]));
      start++;
    } else {
      pieces.add(piece);
      start = end;
    }
  }
  return pieces.join(r' \; ');
}

String _rawTex(Token t) => switch (t.type) {
      TokenType.digit => '${t.digit}',
      TokenType.plus => '+',
      TokenType.minus => '-',
      TokenType.times => '\\times',
      TokenType.divide => '\\div',
      TokenType.lparen => '(',
      TokenType.rparen => ')',
      TokenType.sqrt => '\\sqrt{\\square}',
      TokenType.cbrt => '\\sqrt[3]{\\square}',
      TokenType.factorial => '!',
      TokenType.power => '{}^{\\wedge}',
      TokenType.bar => '|',
      TokenType.floorL => '\\lfloor',
      TokenType.floorR => '\\rfloor',
      TokenType.ceilL => '\\lceil',
      TokenType.ceilR => '\\rceil',
      TokenType.equals => '=',
    };

String formatValue(double v) {
  if (_isInteger(v)) return v.round().toString();
  return v
      .toStringAsFixed(4)
      .replaceFirst(RegExp(r'0+$'), '')
      .replaceFirst(RegExp(r'\.$'), '');
}

// a fórmula como texto para o isExprTrue (emplake_compiler.dart); os dígitos
// ficam separados por espaço para nunca virarem um número de dois algarismos
String toEmplakeString(List<Token> tokens) => [
      for (final t in tokens)
        switch (t.type) {
          TokenType.digit => '${t.digit}',
          TokenType.plus => '+',
          TokenType.minus => '-',
          TokenType.times => '*',
          TokenType.divide => '/',
          TokenType.lparen => '(',
          TokenType.rparen => ')',
          TokenType.sqrt => 'sqrt2',
          TokenType.cbrt => 'sqrt3',
          TokenType.factorial => '!',
          TokenType.power => '**',
          TokenType.equals => '=',
          // o isExprTrue não tem módulo, piso nem teto
          TokenType.bar ||
          TokenType.floorL ||
          TokenType.floorR ||
          TokenType.ceilL ||
          TokenType.ceilR =>
            '?',
        },
    ].join(' ');
