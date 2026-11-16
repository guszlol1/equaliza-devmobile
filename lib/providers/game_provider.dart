import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/expression.dart';
import '../core/level.dart';
import '../core/solver.dart';
import '../core/token.dart';
import 'auth_provider.dart';
import 'progress_repository.dart';
import 'settings_provider.dart';

enum RoundStatus { editing, correct, wrong }

class GameState {
  const GameState({
    required this.level,
    this.number,
    this.tokens = const [],
    this.cursor = 0,
    this.progress = const UserProgress(),
    this.status = RoundStatus.editing,
    this.lastCheck,
    this.attempts = 0,
    this.exhausted = false,
    this.saveFailed = false,
  });

  final Level level;

  final String? number;

  final List<Token> tokens;

  // os operadores entram antes de tokens[cursor]
  final int cursor;

  final UserProgress progress;
  final RoundStatus status;
  final CheckResult? lastCheck;

  // conta as verificações (dispara a animação de erro)
  final int attempts;

  final bool exhausted;

  final bool saveFailed;

  GameState copyWith({
    Level? level,
    String? number,
    List<Token>? tokens,
    int? cursor,
    UserProgress? progress,
    RoundStatus? status,
    CheckResult? lastCheck,
    bool clearCheck = false,
    int? attempts,
    bool? exhausted,
    bool? saveFailed,
  }) =>
      GameState(
        level: level ?? this.level,
        number: number ?? this.number,
        tokens: tokens ?? this.tokens,
        cursor: cursor ?? this.cursor,
        progress: progress ?? this.progress,
        status: status ?? this.status,
        lastCheck: clearCheck ? null : (lastCheck ?? this.lastCheck),
        attempts: attempts ?? this.attempts,
        exhausted: exhausted ?? this.exhausted,
        saveFailed: saveFailed ?? this.saveFailed,
      );
}

// peças iniciais: os 4 dígitos com o "=" no meio
List<Token> initialTokens(String number) {
  final digits = [for (final c in number.split('')) Token.digit(int.parse(c))];
  return [
    ...digits.take(2),
    const Token(TokenType.equals),
    ...digits.skip(2),
  ];
}

class GameNotifier extends Notifier<GameState> {
  static const _kLevel = 'game.level';
  static const _kNumber = 'game.number';

  final _random = Random();

  @override
  GameState build() {
    // recomeça quando troca o usuário
    ref.watch(currentUserProvider.select((u) => u?.uid));
    final saved = ref.read(sharedPreferencesProvider).getString(_kLevel);
    return GameState(
      level: Level.values.firstWhere(
        (l) => l.name == saved,
        orElse: () => Level.easy,
      ),
    );
  }

  Future<void> load() async {
    final repo = ref.read(progressRepositoryProvider);
    final progress = await repo?.load() ?? const UserProgress();
    state = state.copyWith(progress: progress);

    final saved = ref.read(sharedPreferencesProvider).getString(_kNumber);
    final canResume = saved != null &&
        RegExp(r'^\d{4}$').hasMatch(saved) &&
        !progress.solvedIn(state.level).contains(saved);
    if (canResume) {
      _startRound(saved);
    } else {
      nextNumber();
    }
  }

  void setLevel(Level level) {
    if (level == state.level) return;
    ref.read(sharedPreferencesProvider).setString(_kLevel, level.name);
    state = state.copyWith(level: level);
    nextNumber();
  }

  // sorteia um número com solução que o usuário ainda não resolveu
  void nextNumber() {
    final solved = state.progress.solvedIn(state.level);
    final solver = Solver(state.level);
    final start = _random.nextInt(10000);
    for (var i = 0; i < 10000; i++) {
      final candidate = ((start + i * 7919) % 10000).toString().padLeft(4, '0');
      if (candidate == state.number || solved.contains(candidate)) continue;
      if (solver.isSolvable(candidate)) {
        _startRound(candidate);
        return;
      }
    }
    state = state.copyWith(exhausted: true);
  }

  void _startRound(String number) {
    ref.read(sharedPreferencesProvider).setString(_kNumber, number);
    state = state.copyWith(
      number: number,
      tokens: initialTokens(number),
      cursor: 0,
      status: RoundStatus.editing,
      clearCheck: true,
      exhausted: false,
    );
  }

  bool get _locked => state.status == RoundStatus.correct;

  void _edit(List<Token> tokens, int cursor) {
    state = state.copyWith(
      tokens: tokens,
      cursor: cursor.clamp(0, tokens.length),
      status: RoundStatus.editing,
      clearCheck: true,
    );
  }

  // o "=" é único: inserir de novo só muda ele de lugar
  void insert(TokenType type) {
    if (_locked || type == TokenType.digit || !state.level.allows(type)) {
      return;
    }
    final tokens = [...state.tokens];
    var cursor = state.cursor;
    if (type == TokenType.equals) {
      final old = tokens.indexWhere((t) => t.isEquals);
      if (old >= 0) {
        tokens.removeAt(old);
        if (old < cursor) cursor--;
      }
    }
    tokens.insert(cursor, Token(type));
    _edit(tokens, cursor + 1);
  }

  void removeAt(int index) {
    if (_locked || index < 0 || index >= state.tokens.length) return;
    if (!state.tokens[index].isOperator) return;
    final tokens = [...state.tokens]..removeAt(index);
    _edit(tokens, index < state.cursor ? state.cursor - 1 : state.cursor);
  }

  // apaga o operador antes do cursor; dígitos só são pulados
  void backspace() {
    if (_locked || state.cursor == 0) return;
    final before = state.cursor - 1;
    if (state.tokens[before].isOperator) {
      removeAt(before);
    } else {
      setCursor(before);
    }
  }

  void setCursor(int cursor) {
    if (_locked) return;
    state = state.copyWith(cursor: cursor.clamp(0, state.tokens.length));
  }

  void moveCursor(int delta) => setCursor(state.cursor + delta);

  void clear() {
    final number = state.number;
    if (_locked || number == null) return;
    _edit(initialTokens(number), 0);
  }

  Future<CheckResult?> verify() async {
    final number = state.number;
    if (_locked || number == null) return null;
    final result = checkEquation(state.tokens, state.level);
    if (!result.isTrue) {
      state = state.copyWith(
        status: RoundStatus.wrong,
        lastCheck: result,
        attempts: state.attempts + 1,
      );
      return result;
    }
    final level = state.level;
    state = state.copyWith(
      status: RoundStatus.correct,
      lastCheck: result,
      attempts: state.attempts + 1,
      progress: state.progress.withSolved(level, number),
    );
    try {
      await ref.read(progressRepositoryProvider)?.markSolved(level, number);
      state = state.copyWith(saveFailed: false);
    } catch (_) {
      state = state.copyWith(saveFailed: true);
    }
    return result;
  }

  List<Token>? solution() {
    final number = state.number;
    return number == null ? null : Solver(state.level).solve(number);
  }
}

final gameProvider =
    NotifierProvider<GameNotifier, GameState>(GameNotifier.new);
