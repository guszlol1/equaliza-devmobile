import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/palette.dart';
import '../l10n/l10n_ext.dart';
import '../providers/game_provider.dart';
import '../services/sound_service.dart';
import '../theme/rpg_theme.dart';
import 'common.dart';
import 'drag_support.dart';

// bandeja de operadores: arraste para um espaço da fórmula, ou toque no
// operador e depois no espaço. Soltar uma peça da fórmula aqui a remove.
class OperatorKeypad extends ConsumerWidget {
  const OperatorKeypad({
    super.key,
    required this.onAttack,
    required this.onFlee,
  });

  final VoidCallback onAttack;

  final VoidCallback onFlee;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final level = ref.watch(gameProvider.select((s) => s.level));
    final armed = ref.watch(gameProvider.select((s) => s.armed));
    final undoDepth = ref.watch(gameProvider.select((s) => s.undoDepth));
    final locked = ref.watch(
      gameProvider.select(
        (s) => s.status == RoundStatus.correct || s.exhausted,
      ),
    );
    final notifier = ref.read(gameProvider.notifier);
    final sound = ref.read(soundServiceProvider);

    final tray = Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final item in PaletteItem.forLevel(level))
          _PaletteChip(
            item: item,
            selected: armed == item,
            enabled: !locked,
            onTap: () {
              sound.play(Sfx.tap);
              notifier.arm(item);
            },
          ),
      ],
    );

    final buttons = Wrap(
      spacing: 8,
      runSpacing: 8,
      alignment: WrapAlignment.start,
      children: [
        FilledButton.icon(
          onPressed: locked ? null : onAttack,
          icon: const Icon(Icons.check_rounded),
          label: Text(l10n.verify),
        ),
        OutlinedButton.icon(
          onPressed: locked || undoDepth == 0
              ? null
              : () {
                  sound.play(Sfx.tap);
                  notifier.undo();
                },
          icon: const Icon(Icons.undo_rounded),
          label: Text(l10n.undo),
        ),
        OutlinedButton.icon(
          onPressed: locked
              ? null
              : () {
                  sound.play(Sfx.tap);
                  notifier.clear();
                },
          icon: const Icon(Icons.restart_alt_rounded),
          label: Text(l10n.clear),
        ),
        OutlinedButton.icon(
          onPressed: locked ? null : onFlee,
          icon: const Icon(Icons.skip_next_rounded),
          label: Text(l10n.skip),
        ),
      ],
    );

    // soltar aqui uma peça que está na fórmula tira ela de lá
    return DragTarget<Object>(
      onWillAcceptWithDetails: (details) => details.data is int,
      onAcceptWithDetails: (details) {
        final data = details.data;
        if (data is int) notifier.removeAt(data);
      },
      builder: (context, candidates, rejected) {
        final hover = candidates.isNotEmpty;
        final rpg = RpgStyle.of(context);
        return RpgWindow(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 14),
          title: l10n.commands,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: hover ? rpg.highlight.withValues(alpha: 0.2) : null,
                  borderRadius: BorderRadius.circular(6),
                  border: hover
                      ? Border.all(color: rpg.highlight, width: 2)
                      : Border.all(color: Colors.transparent, width: 2),
                ),
                child: hover
                    ? Padding(
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        child: Center(
                          child: Text(
                            l10n.dropToRemove,
                            textAlign: TextAlign.center,
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(color: rpg.highlight),
                          ),
                        ),
                      )
                    : tray,
              ),
              const SizedBox(height: 14),
              buttons,
            ],
          ),
        );
      },
    );
  }
}

class _PaletteChip extends StatelessWidget {
  const _PaletteChip({
    required this.item,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final PaletteItem item;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final rpg = RpgStyle.of(context);
    final name = context.l10n.paletteName(item);
    final color =
        item == PaletteItem.equals ? rpg.highlight : rpg.windowBorder;

    Widget face({required bool lifted}) => Container(
          constraints: const BoxConstraints(minWidth: 56, minHeight: 52),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          decoration: BoxDecoration(
            color: lifted || selected
                ? rpg.highlight.withValues(alpha: 0.22)
                : rpg.window,
            borderRadius: BorderRadius.circular(5),
            border: Border.all(
              color: lifted || selected ? rpg.highlight : rpg.windowBorder,
              width: 2,
            ),
          ),
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: PaletteSymbol(item, color: color),
          ),
        );

    return Opacity(
      opacity: enabled ? 1 : 0.4,
      child: Tooltip(
        message: name,
        child: Semantics(
          button: true,
          selected: selected,
          label: name,
          child: DragSource(
            data: item,
            enabled: enabled,
            feedback: face(lifted: true),
            child: Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(5),
              child: InkWell(
                borderRadius: BorderRadius.circular(5),
                onTap: enabled ? onTap : null,
                child: face(lifted: false),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
