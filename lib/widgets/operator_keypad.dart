import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/token.dart';
import '../l10n/l10n_ext.dart';
import '../providers/game_provider.dart';
import '../services/sound_service.dart';
import '../theme/rpg_theme.dart';
import 'common.dart';

class OperatorKeypad extends ConsumerStatefulWidget {
  const OperatorKeypad({
    super.key,
    required this.onAttack,
    required this.onFlee,
  });

  final VoidCallback onAttack;

  final VoidCallback onFlee;

  @override
  ConsumerState<OperatorKeypad> createState() => _OperatorKeypadState();
}

class _OperatorKeypadState extends ConsumerState<OperatorKeypad> {
  // último comando fica marcado com o cursor ▶
  TokenType? _last;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final level = ref.watch(gameProvider.select((s) => s.level));
    final locked = ref.watch(
      gameProvider.select(
        (s) => s.status == RoundStatus.correct || s.exhausted,
      ),
    );
    final notifier = ref.read(gameProvider.notifier);

    void tap(VoidCallback action) {
      ref.read(soundServiceProvider).play(Sfx.tap);
      action();
    }

    Widget operatorCommand(TokenType type) => Builder(
      builder: (context) {
        final rpg = RpgStyle.of(context);
        return SizedBox(
          width: 64,
          child: RpgCommand(
            tooltip: l10n.operatorName(type),
            selected: _last == type,
            onTap: locked
                ? null
                : () => tap(() {
                    setState(() => _last = type);
                    notifier.insert(type);
                  }),
            child: OperatorSymbol(
              type,
              color: type == TokenType.equals
                  ? rpg.highlight
                  : rpg.windowBorder,
            ),
          ),
        );
      },
    );

    Widget action(
      IconData icon,
      String label,
      VoidCallback? onTap, {
      String? tooltip,
      bool highlight = false,
    }) => Builder(
      builder: (context) {
        final rpg = RpgStyle.of(context);
        return RpgCommand(
          tooltip: tooltip,
          onTap: onTap,
          selected: highlight,
          color: highlight ? rpg.highlight : null,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 18),
              const SizedBox(width: 6),
              Text(
                label,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: highlight ? rpg.highlight : null,
                ),
              ),
            ],
          ),
        );
      },
    );

    final commands = RpgWindow(
      padding: const EdgeInsets.fromLTRB(8, 10, 8, 10),
      title: l10n.commands,
      child: Wrap(
        spacing: 2,
        runSpacing: 2,
        children: [
          for (final type in level.operators) operatorCommand(type),
          operatorCommand(TokenType.equals),
        ],
      ),
    );

    final actionItems = <Widget>[
      action(
        Icons.flash_on_rounded,
        l10n.attack,
        locked ? null : widget.onAttack,
        tooltip: l10n.attackHint,
        highlight: !locked,
      ),
      action(
        Icons.backspace_outlined,
        l10n.backspaceShort,
        locked ? null : () => tap(notifier.backspace),
        tooltip: l10n.backspace,
      ),
      action(
        Icons.restart_alt_rounded,
        l10n.clearShort,
        locked ? null : () => tap(notifier.clear),
        tooltip: l10n.clear,
      ),
      action(
        Icons.directions_run_rounded,
        l10n.flee,
        locked ? null : widget.onFlee,
        tooltip: l10n.fleeHint,
      ),
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: l10n.cursorLeft,
            onPressed: locked ? null : () => notifier.moveCursor(-1),
            icon: const Icon(Icons.chevron_left_rounded),
          ),
          IconButton(
            tooltip: l10n.cursorRight,
            onPressed: locked ? null : () => notifier.moveCursor(1),
            icon: const Icon(Icons.chevron_right_rounded),
          ),
        ],
      ),
    ];

    Widget actions({required bool horizontal}) => RpgWindow(
      padding: const EdgeInsets.fromLTRB(6, 10, 8, 10),
      child: horizontal
          ? Wrap(
              spacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: actionItems,
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: actionItems,
            ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        // no celular as janelas ficam empilhadas
        if (constraints.maxWidth < 520) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              commands,
              const SizedBox(height: 8),
              actions(horizontal: true),
            ],
          );
        }
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(flex: 3, child: commands),
              const SizedBox(width: 8),
              Expanded(flex: 2, child: actions(horizontal: false)),
            ],
          ),
        );
      },
    );
  }
}
