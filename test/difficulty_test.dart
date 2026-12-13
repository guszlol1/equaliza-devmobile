import 'dart:io';

import 'package:equaliza/core/difficulty.dart';
import 'package:equaliza/core/level.dart';
import 'package:equaliza/core/solver.dart';
import 'package:equaliza/providers/auth_provider.dart';
import 'package:equaliza/providers/game_provider.dart';
import 'package:equaliza/providers/progress_repository.dart';
import 'package:equaliza/providers/settings_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

NumberComplexity _table() => NumberComplexity.parse(
      File('assets/data/complexity.txt').readAsStringSync(),
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('faixas de complexidade viram níveis de dificuldade', () {
    NumberDifficulty d(int? c) => NumberDifficulty.fromComplexity(c);
    expect(d(1), NumberDifficulty.easy);
    expect(d(6), NumberDifficulty.easy);
    expect(d(7), NumberDifficulty.intermediate);
    expect(d(11), NumberDifficulty.intermediate);
    expect(d(12), NumberDifficulty.hard);
    expect(d(15), NumberDifficulty.hard);
    expect(d(16), NumberDifficulty.veryHard);
    expect(d(17), NumberDifficulty.veryHard);
    expect(d(null), NumberDifficulty.hardest);
  });

  test('o asset tem os 9676 números e as contagens do enunciado', () {
    final table = _table();
    expect(table.length, 9676);
    final counts = <int, int>{};
    for (var i = 0; i < 10000; i++) {
      final c = table.complexityOf(i.toString().padLeft(4, '0'));
      if (c != null) counts[c] = (counts[c] ?? 0) + 1;
    }
    expect(counts, {
      2: 2014, 3: 1438, 4: 1104, 5: 1214, 6: 1602, 7: 655, 8: 547, //
      9: 552, 10: 184, 11: 80, 12: 159, 13: 66, 14: 7, 15: 28, 16: 18, 17: 8,
    });
    // exemplos do enunciado
    expect(table.complexityOf('7565'), 12);
    expect(table.complexityOf('7566'), 2);
    expect(table.complexityOf('7567'), 7);
    expect(table.numbersOf(NumberDifficulty.hardest).length, 324);
    expect(table.numbersOf(NumberDifficulty.veryHard).length, 26);
  });

  test('o sorteio respeita a dificuldade escolhida', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      authServiceProvider.overrideWithValue(DemoAuthService()),
      progressRepositoryProvider
          .overrideWith((ref) => MemoryProgressRepository()),
    ]);
    addTearDown(container.dispose);
    final game = container.read(gameProvider.notifier);
    await game.load();
    final table = _table();
    for (final d in [
      NumberDifficulty.easy,
      NumberDifficulty.intermediate,
      NumberDifficulty.hard,
      NumberDifficulty.veryHard,
    ]) {
      game.setDifficulty(d);
      final s = container.read(gameProvider);
      expect(s.exhausted, isFalse, reason: d.name);
      expect(table.difficultyOf(s.number!), d);
      expect(s.numberDifficulty, d);
    }
    game.setDifficulty(null);
    expect(container.read(gameProvider).filter, isNull);
    expect(prefs.getString('game.difficulty'), isNull);
  });

  test('combinações sem números: nenhum dificílimo se resolve só com + - * /', () {
    final table = _table();
    const solver = Solver(Level.hard);
    for (final d in [
      NumberDifficulty.hard,
      NumberDifficulty.veryHard,
      NumberDifficulty.hardest,
    ]) {
      expect(comboHasNumbers(Level.hard, d), isFalse);
      expect(table.numbersOf(d).where(solver.isSolvable), isEmpty,
          reason: d.name);
    }
    expect(comboHasNumbers(Level.hard, NumberDifficulty.intermediate), isTrue);
    expect(comboHasNumbers(Level.easy, NumberDifficulty.hardest), isTrue);
  });
}
