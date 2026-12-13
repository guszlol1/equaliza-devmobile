import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/expression.dart';
import '../core/difficulty.dart';
import '../core/level.dart';
import '../core/palette.dart';
import '../core/token.dart';
import '../l10n/l10n_ext.dart';
import '../providers/game_provider.dart';
import '../providers/settings_provider.dart';
import '../services/sound_service.dart';
import '../theme/rpg_theme.dart';
import '../widgets/battle_scene.dart';
import '../widgets/common.dart';
import '../widgets/formula_board.dart';
import '../widgets/operator_keypad.dart';
import '../widgets/sprites.dart';

class GamePage extends ConsumerStatefulWidget {
  const GamePage({super.key});

  @override
  ConsumerState<GamePage> createState() => _GamePageState();
}

class _GamePageState extends ConsumerState<GamePage> {
  final _focus = FocusNode(debugLabel: 'game');

  // atalhos do teclado físico: a tecla escolhe o operador, e o clique no
  // espaço da fórmula o coloca
  static const _keyMap = <String, PaletteItem>{
    '+': PaletteItem.plus,
    '-': PaletteItem.minus,
    '*': PaletteItem.times,
    'x': PaletteItem.times,
    '/': PaletteItem.divide,
    '(': PaletteItem.paren,
    ')': PaletteItem.paren,
    '!': PaletteItem.factorial,
    '^': PaletteItem.power,
    '|': PaletteItem.bar,
    '=': PaletteItem.equals,
    'r': PaletteItem.sqrt,
    'c': PaletteItem.cbrt,
    '[': PaletteItem.floor,
    ']': PaletteItem.floor,
    '{': PaletteItem.ceil,
    '}': PaletteItem.ceil,
  };

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  GameNotifier get _game => ref.read(gameProvider.notifier);

  Future<void> _verify() async {
    final result = await _game.verify();
    if (result == null || !mounted) return;
    final sound = ref.read(soundServiceProvider);
    if (!result.isTrue) {
      sound.play(Sfx.wrong);
      return;
    }
    sound.play(Sfx.correct);
    if (ref.read(gameProvider).saveFailed) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.l10n.saveFailed)));
    }
    // tempo para a animação de vitória antes do próximo número
    await Future<void>.delayed(const Duration(milliseconds: 1900));
    if (mounted) _game.nextNumber();
  }

  Future<void> _skip() async {
    final state = ref.read(gameProvider);
    final number = state.number;
    if (number == null || state.status == RoundStatus.correct) return;
    final solution = _game.solution();
    ref.read(soundServiceProvider).play(Sfx.skip);
    if (solution != null) {
      await showDialog<void>(
        context: context,
        builder: (context) => _SolutionDialog(
          number: number,
          solution: solution,
        ),
      );
    }
    if (mounted) _game.nextNumber();
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.backspace ||
        key == LogicalKeyboardKey.delete) {
      _game.undo();
    } else if (key == LogicalKeyboardKey.escape) {
      _game.arm(null);
    } else if (key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.numpadEnter) {
      _verify();
    } else {
      final item = _keyMap[event.character?.toLowerCase()];
      if (item == null) return KeyEventResult.ignored;
      _game.arm(item);
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final exhausted = ref.watch(gameProvider.select((s) => s.exhausted));

    const scene = RpgWindow(
      padding: EdgeInsets.all(3),
      child: BattleScene(),
    );
    final keypad = OperatorKeypad(onAttack: _verify, onFlee: _skip);

    return Focus(
      focusNode: _focus,
      autofocus: true,
      onKeyEvent: _onKey,
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: _focus.requestFocus,
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth >= 900;
              final battle = Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  scene,
                  const SizedBox(height: 10),
                  const _DialogueWindow(),
                  if (!exhausted) ...[
                    const SizedBox(height: 6),
                    const _DifficultyBadge(),
                    const SizedBox(height: 4),
                    const _FormulaWindow(),
                  ],
                ],
              );
              return SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  wide ? 32 : 12,
                  12,
                  wide ? 32 : 12,
                  // espaço para a curva da barra de navegação
                  32,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: wide ? 1120 : 640,
                      minHeight: constraints.maxHeight - 24,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const _Header(),
                        const SizedBox(height: 12),
                        if (wide)
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(flex: 3, child: battle),
                              if (!exhausted) ...[
                                const SizedBox(width: 20),
                                Expanded(flex: 2, child: keypad),
                              ],
                            ],
                          )
                        else ...[
                          battle,
                          if (!exhausted) ...[
                            const SizedBox(height: 10),
                            keypad,
                          ],
                        ],
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _Header extends ConsumerWidget {
  const _Header();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final level = ref.watch(gameProvider.select((s) => s.level));
    final score = ref.watch(gameProvider.select((s) => s.progress.score));
    final soundOn = ref.watch(settingsProvider.select((s) => s.soundOn));

    final filter = ref.watch(gameProvider.select((s) => s.filter));
    final notifier = ref.read(gameProvider.notifier);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 12,
      runSpacing: 10,
      children: [
        _ChipGroup(
          label: l10n.toolLevel,
          children: [
            for (final l in Level.values)
              Tooltip(
                message:
                    '${l10n.levelDescription(l)}\n${l10n.pointsPerNumber(l.points)}',
                child: ChoiceChip(
                  label: Text(l10n.levelName(l)),
                  selected: l == level,
                  onSelected: (_) => notifier.setLevel(l),
                ),
              ),
          ],
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: soundOn ? l10n.soundTurnOff : l10n.soundTurnOn,
              isSelected: soundOn,
              icon: const Icon(Icons.volume_off_rounded),
              selectedIcon: const Icon(Icons.volume_up_rounded),
              onPressed: () {
                ref.read(settingsProvider.notifier).setSound(!soundOn);
                ref.read(soundServiceProvider).play(Sfx.correct);
              },
            ),
            const SizedBox(width: 4),
            RpgWindow(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SpriteView(coinSprite, pixel: 3),
                  const SizedBox(width: 8),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    transitionBuilder: (child, animation) =>
                        ScaleTransition(scale: animation, child: child),
                    child: Text(
                      l10n.scoreChip(score),
                      key: ValueKey(score),
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
        ),
        const SizedBox(height: 8),
        _ChipGroup(
          label: l10n.numberDifficulty,
          children: [
            ChoiceChip(
              label: Text(l10n.difficultyAny),
              selected: filter == null,
              onSelected: (_) => notifier.setDifficulty(null),
            ),
            for (final d in NumberDifficulty.values)
              ChoiceChip(
                label: Text(l10n.difficultyName(d)),
                selected: filter == d,
                // combinação sem números: o chip fica desativado
                onSelected: comboHasNumbers(level, d)
                    ? (_) => notifier.setDifficulty(d)
                    : null,
              ),
          ],
        ),
      ],
    );
  }
}

// rótulo seguido de um grupo de chips
class _ChipGroup extends StatelessWidget {
  const _ChipGroup({required this.label, required this.children});

  final String label;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(label, style: Theme.of(context).textTheme.labelLarge),
        ...children,
      ],
    );
  }
}

// avisa a dificuldade do número que está em jogo
class _DifficultyBadge extends ConsumerWidget {
  const _DifficultyBadge();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final difficulty =
        ref.watch(gameProvider.select((s) => s.numberDifficulty));
    if (difficulty == null) return const SizedBox.shrink();
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Chip(
        avatar: const Icon(Icons.speed_rounded, size: 18),
        label: Text(l10n.difficultyBadge(l10n.difficultyName(difficulty))),
        visualDensity: VisualDensity.compact,
      ),
    );
  }
}

// caixa de diálogo com efeito de máquina de escrever
class _DialogueWindow extends ConsumerWidget {
  const _DialogueWindow();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final game = ref.watch(gameProvider);
    final check = game.lastCheck;

    final String text;
    if (game.exhausted) {
      text = game.filter == null ? l10n.allSolved : l10n.noNumbersHere;
    } else {
      text = switch (game.status) {
        RoundStatus.correct => l10n.victory(game.number ?? '', game.level.points),
        RoundStatus.wrong when check?.error != null =>
          l10n.monsterBlocks(l10n.errorText(check!.error!)),
        RoundStatus.wrong => l10n.monsterBlocks(l10n.notEqual(
            formatValue(check?.left ?? 0),
            formatValue(check?.right ?? 0),
          )),
        RoundStatus.editing => l10n.battleIntro(game.number ?? ''),
      };
    }

    return RpgWindow(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: _Typewriter(
          // chave nova a cada tentativa reinicia a animação
          key: ValueKey('$text-${game.attempts}'),
          text: text,
        ),
      ),
    );
  }
}

class _Typewriter extends StatelessWidget {
  const _Typewriter({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.titleMedium?.copyWith(height: 1.5);
    return TweenAnimationBuilder<int>(
      tween: IntTween(begin: 0, end: text.length),
      duration: Duration(milliseconds: (text.length * 22).clamp(200, 1600)),
      builder: (context, visible, _) => Stack(
        children: [
          // texto invisível reserva o tamanho final da caixa
          Opacity(opacity: 0, child: Text(text, style: style)),
          Text(text.substring(0, visible), style: style),
        ],
      ),
    );
  }
}

class _FormulaWindow extends ConsumerWidget {
  const _FormulaWindow();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final tokens = ref.watch(gameProvider.select((s) => s.tokens));
    return RpgWindow(
      padding: const EdgeInsets.fromLTRB(10, 12, 10, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const FormulaBoard(),
          const SizedBox(height: 10),
          Builder(
            builder: (context) {
              final rpg = RpgStyle.of(context);
              return Container(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.25),
                  border: Border(
                    top: BorderSide(
                      color: rpg.windowBorder.withValues(alpha: 0.4),
                      width: 2,
                    ),
                  ),
                ),
                child: Column(
                  children: [
                    Text(
                      l10n.latexPreview,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            color: rpg.windowBorder.withValues(alpha: 0.7),
                          ),
                    ),
                    const SizedBox(height: 6),
                    ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 52),
                      child: Center(
                        child: LatexView(
                          toLatex(tokens),
                          color: rpg.windowBorder,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _SolutionDialog extends StatelessWidget {
  const _SolutionDialog({required this.number, required this.solution});

  final String number;
  final List<Token> solution;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return RpgDialog(
      title: l10n.skipTitle,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(l10n.skipSolution(number), textAlign: TextAlign.center),
          const SizedBox(height: 20),
          Builder(
            builder: (context) => LatexView(
              toLatex(solution),
              fontSize: 28,
              color: RpgStyle.of(context).windowBorder,
            ),
          ),
        ],
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.nextNumber),
        ),
      ],
    );
  }
}
