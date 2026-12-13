import 'dart:math';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/difficulty.dart';
import '../core/expression.dart';
import '../core/level.dart';
import '../core/palette.dart';
import '../core/solver.dart';
import '../core/token.dart';
import 'auth_provider.dart';
import 'progress_repository.dart';
import 'settings_provider.dart';

enum RoundStatus { editing, correct, wrong }

class GameState {
  const GameState({
    required this.level,
    this.filter,
    this.numberDifficulty,
    this.number,
    this.tokens = const [],
    this.armed,
    this.undoDepth = 0,
    this.progress = const UserProgress(),
    this.status = RoundStatus.editing,
    this.lastCheck,
    this.attempts = 0,
    this.exhausted = false,
    this.saveFailed = false,
  });

  final Level level;

  // dificuldade escolhida para o sorteio (null = qualquer)
  final NumberDifficulty? filter;

  // dificuldade do número que está em jogo
  final NumberDifficulty? numberDifficulty;

  final String? number;

  final List<Token> tokens;

  // operador escolhido com um toque, esperando o toque no espaço
  final PaletteItem? armed;

  // quantos passos o desfazer ainda consegue voltar
  final int undoDepth;

  final UserProgress progress;
  final RoundStatus status;
  final CheckResult? lastCheck;

  // conta as verificações (dispara a animação de erro)
  final int attempts;

  final bool exhausted;

  final bool saveFailed;

  GameState copyWith({
    Level? level,
    NumberDifficulty? filter,
    bool clearFilter = false,
    NumberDifficulty? numberDifficulty,
    String? number,
    List<Token>? tokens,
    PaletteItem? armed,
    bool clearArmed = false,
    int? undoDepth,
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
        filter: clearFilter ? null : (filter ?? this.filter),
        numberDifficulty: numberDifficulty ?? this.numberDifficulty,
        number: number ?? this.number,
        tokens: tokens ?? this.tokens,
        armed: clearArmed ? null : (armed ?? this.armed),
        undoDepth: undoDepth ?? this.undoDepth,
        progress: progress ?? this.progress,
        status: status ?? this.status,
        lastCheck: clearCheck ? null : (lastCheck ?? this.lastCheck),
        attempts: attempts ?? this.attempts,
        exhausted: exhausted ?? this.exhausted,
        saveFailed: saveFailed ?? this.saveFailed,
      );

  // posição da ponta de um par que ainda espera a outra ponta
  int? get pendingIndex => pendingPairIndex(tokens);
}

int? pendingPairIndex(List<Token> tokens) {
  final count = <int, int>{};
  for (final t in tokens) {
    final p = t.pair;
    if (p != null) count[p] = (count[p] ?? 0) + 1;
  }
  for (var i = 0; i < tokens.length; i++) {
    final p = tokens[i].pair;
    if (p != null && count[p] == 1) return i;
  }
  return null;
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
  static const _kDifficulty = 'game.difficulty';
  static const _asset = 'assets/data/complexity.txt';
  static const _kNumber = 'game.number';

  final _random = Random();

  // sem a tabela, todo número conta como "dificílimo"; ela é carregada em load()
  NumberComplexity _table = const NumberComplexity({});

  @override
  GameState build() {
    // recomeça quando troca o usuário
    ref.watch(sessionProvider);
    final saved = ref.read(sharedPreferencesProvider).getString(_kLevel);
    final savedDiff =
        ref.read(sharedPreferencesProvider).getString(_kDifficulty);
    return GameState(
      level: Level.values.firstWhere(
        (l) => l.name == saved,
        orElse: () => Level.easy,
      ),
      filter: NumberDifficulty.values
          .where((d) => d.name == savedDiff)
          .firstOrNull,
    );
  }

  Future<void> load() async {
    try {
      _table = NumberComplexity.parse(await rootBundle.loadString(_asset));
    } catch (_) {
      // sem a tabela o jogo continua, só que sem filtrar por dificuldade
    }
    final repo = ref.read(progressRepositoryProvider);
    final progress = await repo?.load() ?? const UserProgress();
    state = state.copyWith(progress: progress);

    final saved = ref.read(sharedPreferencesProvider).getString(_kNumber);
    final canResume = saved != null &&
        RegExp(r'^\d{4}$').hasMatch(saved) &&
        !progress.solvedIn(state.level).contains(saved) &&
        (state.filter == null || _table.difficultyOf(saved) == state.filter);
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

  // escolhe a dificuldade do número (null = qualquer) e sorteia outro
  void setDifficulty(NumberDifficulty? difficulty) {
    if (difficulty == state.filter) return;
    final prefs = ref.read(sharedPreferencesProvider);
    if (difficulty == null) {
      prefs.remove(_kDifficulty);
    } else {
      prefs.setString(_kDifficulty, difficulty.name);
    }
    state = difficulty == null
        ? state.copyWith(clearFilter: true)
        : state.copyWith(filter: difficulty);
    nextNumber();
  }

  // quantas tentativas de solução valem a pena nos "dificílimos", que quase
  // nunca têm solução (evita travar a tela procurando)
  static const _hardestTries = 120;

  // sorteia um número com solução, da dificuldade escolhida, que o usuário
  // ainda não resolveu
  void nextNumber() {
    final solved = state.progress.solvedIn(state.level);
    final solver = Solver(state.level);
    final filter = state.filter;
    final pool = filter == null ? null : _table.numbersOf(filter);
    final size = pool?.length ?? 10000;
    final start = _random.nextInt(size);
    // passo primo: percorre todos os índices uma única vez, em ordem espalhada
    final step = size % 7919 == 0 ? 1 : 7919;
    var tries = 0;
    for (var i = 0; i < size; i++) {
      final index = (start + i * step) % size;
      final candidate =
          pool == null ? index.toString().padLeft(4, '0') : pool[index];
      if (candidate == state.number || solved.contains(candidate)) continue;
      if (filter == NumberDifficulty.hardest && ++tries > _hardestTries) break;
      if (solver.isSolvable(candidate)) {
        _startRound(candidate);
        return;
      }
    }
    state = state.copyWith(exhausted: true);
  }

  void _startRound(String number) {
    ref.read(sharedPreferencesProvider).setString(_kNumber, number);
    _history.clear();
    state = state.copyWith(
      number: number,
      numberDifficulty: _table.difficultyOf(number),
      tokens: initialTokens(number),
      clearArmed: true,
      undoDepth: 0,
      status: RoundStatus.editing,
      clearCheck: true,
      exhausted: false,
    );
  }

  bool get _locked => state.status == RoundStatus.correct;

  // passos anteriores, para o desfazer
  final List<List<Token>> _history = [];
  int _nextPair = 1;

  void _commit(List<Token> tokens) {
    _history.add(state.tokens);
    if (_history.length > 50) _history.removeAt(0);
    state = state.copyWith(
      tokens: tokens,
      clearArmed: true,
      undoDepth: _history.length,
      status: RoundStatus.editing,
      clearCheck: true,
    );
  }

  // escolhe (ou desescolhe) um operador para colocar com o próximo toque
  void arm(PaletteItem? item) {
    if (_locked) return;
    if (item == null || item == state.armed) {
      state = state.copyWith(clearArmed: true);
    } else if (state.level.allows(item.type) || item == PaletteItem.equals) {
      state = state.copyWith(armed: item);
    }
  }

  // coloca o operador no espaço `gap` (0 = antes do primeiro dígito)
  void place(PaletteItem item, int gap) {
    if (_locked) return;
    if (item != PaletteItem.equals && !state.level.allows(item.type)) return;
    final tokens = [...state.tokens];
    var at = gap.clamp(0, tokens.length);

    if (item == PaletteItem.equals) {
      // o "=" é único: colocar de novo só muda ele de lugar
      final old = tokens.indexWhere((t) => t.isEquals);
      if (old >= 0) {
        tokens.removeAt(old);
        if (old < at) at--;
      }
      tokens.insert(at, const Token(TokenType.equals));
    } else if (!item.isPair) {
      tokens.insert(at, Token(item.type));
    } else {
      _placePair(tokens, item, at);
    }
    _commit(tokens);
  }

  // um par entra em duas jogadas: a primeira ponta, depois a outra
  void _placePair(List<Token> tokens, PaletteItem item, int at) {
    final open = item.type;
    final close = item.closeType!;
    final pending = pendingPairIndex(tokens);
    final sameKind = pending != null &&
        (tokens[pending].type == open || tokens[pending].type == close);
    if (pending != null && sameKind) {
      final id = tokens[pending].pair!;
      if (at > pending) {
        tokens.insert(at, Token.paired(close, id));
      } else {
        // fechou antes da ponta que já estava: a nova passa a ser a que abre
        tokens[pending] = Token.paired(close, id);
        tokens.insert(at, Token.paired(open, id));
      }
      return;
    }
    // outro par esquecido pela metade é descartado
    if (pending != null) {
      tokens.removeAt(pending);
      if (pending < at) at--;
    }
    tokens.insert(at, Token.paired(open, _nextPair++));
  }

  // toque num espaço: coloca o operador escolhido ou fecha o par pendente
  void tapGap(int gap) {
    if (_locked) return;
    final armed = state.armed;
    if (armed != null) {
      place(armed, gap);
      return;
    }
    final pending = state.pendingIndex;
    if (pending != null) {
      place(PaletteItem.ofToken(state.tokens[pending].type), gap);
    }
  }

  // arrasta um operador que já está na fórmula para outro espaço
  void moveToken(int from, int gap) {
    if (_locked || from < 0 || from >= state.tokens.length) return;
    final token = state.tokens[from];
    if (token.isDigit || token.pair != null) return;
    var at = gap.clamp(0, state.tokens.length);
    if (at == from || at == from + 1) return;
    final tokens = [...state.tokens]..removeAt(from);
    if (from < at) at--;
    tokens.insert(at, token);
    _commit(tokens);
  }

  // tira o operador; num par, tira as duas pontas
  void removeAt(int index) {
    if (_locked || index < 0 || index >= state.tokens.length) return;
    final token = state.tokens[index];
    if (!token.isOperator) return;
    final tokens = [...state.tokens];
    if (token.pair != null) {
      tokens.removeWhere((t) => t.pair == token.pair);
    } else {
      tokens.removeAt(index);
    }
    _commit(tokens);
  }

  void undo() {
    if (_locked || _history.isEmpty) return;
    state = state.copyWith(
      tokens: _history.removeLast(),
      clearArmed: true,
      undoDepth: _history.length,
      status: RoundStatus.editing,
      clearCheck: true,
    );
  }

  void clear() {
    final number = state.number;
    if (_locked || number == null) return;
    _commit(initialTokens(number));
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
