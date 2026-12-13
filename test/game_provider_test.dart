import 'package:equaliza/core/level.dart';
import 'package:equaliza/core/palette.dart';
import 'package:equaliza/core/token.dart';
import 'package:equaliza/providers/auth_provider.dart';
import 'package:equaliza/providers/game_provider.dart';
import 'package:equaliza/providers/progress_repository.dart';
import 'package:equaliza/providers/settings_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<(ProviderContainer, GameNotifier)> _start() async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final container = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      authServiceProvider.overrideWithValue(DemoAuthService()),
      progressRepositoryProvider
          .overrideWith((ref) => MemoryProgressRepository()),
    ],
  );
  addTearDown(container.dispose);
  final notifier = container.read(gameProvider.notifier);
  await notifier.load();
  // começa sempre da fórmula inicial: d d = d d
  notifier.clear();
  return (container, notifier);
}

void main() {
  test('a fórmula inicial tem os quatro dígitos e o igual no meio', () async {
    final (container, _) = await _start();
    final tokens = container.read(gameProvider).tokens;
    expect(tokens.length, 5);
    expect(tokens[2].isEquals, isTrue);
    expect(tokens.where((t) => t.isDigit).length, 4);
  });

  test('soltar um operador num espaço o coloca ali', () async {
    final (container, game) = await _start();
    game.place(PaletteItem.plus, 1);
    final tokens = container.read(gameProvider).tokens;
    expect(tokens.length, 6);
    expect(tokens[1].type, TokenType.plus);
    expect(tokens[0].isDigit && tokens[2].isDigit, isTrue);
  });

  test('tocar no operador e depois no espaço também funciona', () async {
    final (container, game) = await _start();
    game.arm(PaletteItem.times);
    expect(container.read(gameProvider).armed, PaletteItem.times);
    game.tapGap(3);
    final state = container.read(gameProvider);
    expect(state.armed, isNull);
    expect(state.tokens[3].type, TokenType.times);
  });

  test('um par é colocado em duas jogadas e sai junto', () async {
    final (container, game) = await _start();
    game.place(PaletteItem.paren, 0);
    var state = container.read(gameProvider);
    expect(state.pendingIndex, 0);
    // o toque seguinte, sem operador escolhido, fecha o par
    game.tapGap(2);
    state = container.read(gameProvider);
    expect(state.pendingIndex, isNull);
    expect(state.tokens[0].type, TokenType.lparen);
    expect(state.tokens[2].type, TokenType.rparen);
    expect(state.tokens[0].pair, state.tokens[2].pair);

    game.removeAt(0);
    expect(container.read(gameProvider).tokens.length, 5);
  });

  test('fechar o par antes da primeira ponta troca as pontas', () async {
    final (container, game) = await _start();
    game.place(PaletteItem.bar, 3);
    game.place(PaletteItem.bar, 1);
    final state = container.read(gameProvider);
    expect(state.pendingIndex, isNull);
    final bars = [
      for (final (i, t) in state.tokens.indexed)
        if (t.type == TokenType.bar) i,
    ];
    expect(bars, [1, 4]);
  });

  test('o igual é único e pode ser movido', () async {
    final (container, game) = await _start();
    game.place(PaletteItem.equals, 0);
    final tokens = container.read(gameProvider).tokens;
    expect(tokens.where((t) => t.isEquals).length, 1);
    expect(tokens.first.isEquals, isTrue);
  });

  test('mover um operador já colocado e desfazer', () async {
    final (container, game) = await _start();
    game.place(PaletteItem.minus, 1);
    game.moveToken(1, 5);
    var tokens = container.read(gameProvider).tokens;
    expect(tokens[1].isDigit, isTrue);
    expect(tokens.where((t) => t.type == TokenType.minus).length, 1);
    game.undo();
    tokens = container.read(gameProvider).tokens;
    expect(tokens[1].type, TokenType.minus);
  });

  test('operadores fora do nível são recusados', () async {
    final (container, game) = await _start();
    game.setLevel(Level.hard);
    final before = container.read(gameProvider).tokens.length;
    // no nível difícil não existe ∛
    game.place(PaletteItem.cbrt, 1);
    expect(container.read(gameProvider).tokens.length, before);
    game.place(PaletteItem.divide, 1);
    expect(container.read(gameProvider).tokens.length, before + 1);
  });
}
