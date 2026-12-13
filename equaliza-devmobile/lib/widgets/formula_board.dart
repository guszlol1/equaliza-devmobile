import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/palette.dart';
import '../core/token.dart';
import '../l10n/l10n_ext.dart';
import '../providers/game_provider.dart';
import '../theme/rpg_theme.dart';
import 'common.dart';
import 'drag_support.dart';

// fórmula em construção: dígitos fixos; os operadores são soltos nos espaços
class FormulaBoard extends ConsumerStatefulWidget {
  const FormulaBoard({super.key});

  @override
  ConsumerState<FormulaBoard> createState() => _FormulaBoardState();
}

class _FormulaBoardState extends ConsumerState<FormulaBoard>
    with TickerProviderStateMixin {
  late final _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  )..repeat(reverse: true);

  late final _shake = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );

  late final _returnOps = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );

  @override
  void dispose() {
    _pulse.dispose();
    _shake.dispose();
    _returnOps.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(gameProvider, (previous, next) {
      if (previous?.attempts != next.attempts) {
        if (next.status == RoundStatus.wrong) _shake.forward(from: 0);
        if (next.status == RoundStatus.correct) _returnOps.forward(from: 0);
      }
      if (previous?.number != next.number) _returnOps.reset();
    });

    // no celular as peças ficam menores para caber melhor
    final compact = MediaQuery.sizeOf(context).width < 480;
    final game = ref.watch(gameProvider);
    final dragging = ref.watch(draggingProvider);
    final tokens = game.tokens;
    final editing = game.status != RoundStatus.correct;
    final pending = game.pendingIndex;
    final operatorCount = tokens.where((t) => t.isOperator).length;
    // os espaços ficam em destaque quando há algo para colocar
    final gapsVisible =
        editing && (dragging || game.armed != null || pending != null);

    var operatorIndex = 0;
    final pieces = <Widget>[];
    for (var i = 0; i <= tokens.length; i++) {
      pieces.add(_Gap(
        index: i,
        compact: compact,
        visible: gapsVisible,
        enabled: editing,
        pulse: _pulse,
      ));
      if (i == tokens.length) break;
      final token = tokens[i];
      if (token.isOperator) {
        pieces.add(_ReturningOperator(
          animation: _returnOps,
          order: operatorIndex++,
          total: operatorCount,
          child: _OperatorPiece(
            index: i,
            token: token,
            compact: compact,
            waiting: pending == i,
            pulse: _pulse,
            editing: editing,
          ),
        ));
      } else if (token.isEquals) {
        pieces.add(_EqualsPiece(index: i, compact: compact, editing: editing));
      } else {
        pieces.add(_DigitPiece(
          compact: compact,
          digit: token.digit!,
          solved: !editing,
        ));
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AnimatedBuilder(
          animation: _shake,
          builder: (context, child) => Transform.translate(
            offset: Offset(
              math.sin(_shake.value * math.pi * 6) * 10 * (1 - _shake.value),
              0,
            ),
            child: child,
          ),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 450),
            switchInCurve: Curves.easeOutBack,
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: ScaleTransition(
                scale: Tween(begin: 0.85, end: 1.0).animate(animation),
                child: child,
              ),
            ),
            // a fórmula é lida da esquerda para a direita, mesmo em árabe e urdu
            child: Directionality(
              key: ValueKey(game.number),
              textDirection: TextDirection.ltr,
              child: Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                runSpacing: 10,
                children: pieces,
              ),
            ),
          ),
        ),
        if (editing) ...[
          const SizedBox(height: 8),
          const _StatusHint(),
        ],
      ],
    );
  }
}

// diz o que fazer agora: arrastar, escolher o espaço ou fechar o par
class _StatusHint extends ConsumerWidget {
  const _StatusHint();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final rpg = RpgStyle.of(context);
    final armed = ref.watch(gameProvider.select((s) => s.armed));
    final pending = ref.watch(gameProvider.select((s) => s.pendingIndex));
    final tokens = ref.watch(gameProvider.select((s) => s.tokens));

    final String text;
    var emphasis = true;
    if (pending != null) {
      final item = PaletteItem.ofToken(tokens[pending].type);
      text = l10n.pairPending(l10n.paletteName(item));
    } else if (armed != null) {
      text = l10n.armedHint(l10n.paletteName(armed));
    } else {
      text = l10n.editHint;
      emphasis = false;
    }
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 200),
      child: Text(
        text,
        key: ValueKey(text),
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: emphasis
                  ? rpg.highlight
                  : rpg.windowBorder.withValues(alpha: 0.75),
              fontWeight: emphasis ? FontWeight.w700 : null,
            ),
      ),
    );
  }
}

// espaço entre duas peças: aceita operadores soltos ou tocados
class _Gap extends ConsumerWidget {
  const _Gap({
    required this.index,
    required this.compact,
    required this.visible,
    required this.enabled,
    required this.pulse,
  });

  final int index;
  final bool compact;
  final bool visible;
  final bool enabled;
  final Animation<double> pulse;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rpg = RpgStyle.of(context);
    final notifier = ref.read(gameProvider.notifier);
    final width = compact ? 22.0 : 30.0;
    final height = compact ? 56.0 : 68.0;

    return DragTarget<Object>(
      onWillAcceptWithDetails: (details) =>
          enabled && (details.data is PaletteItem || details.data is int),
      onAcceptWithDetails: (details) {
        final data = details.data;
        if (data is PaletteItem) {
          notifier.place(data, index);
        } else if (data is int) {
          notifier.moveToken(data, index);
        }
      },
      builder: (context, candidates, rejected) {
        final hover = candidates.isNotEmpty;
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: enabled ? () => notifier.tapGap(index) : null,
          child: MouseRegion(
            cursor: visible ? SystemMouseCursors.click : MouseCursor.defer,
            child: AnimatedBuilder(
              animation: pulse,
              builder: (context, _) {
                final glow = hover ? 1.0 : 0.45 + 0.35 * pulse.value;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 120),
                  width: width,
                  height: height,
                  alignment: Alignment.center,
                  decoration: visible
                      ? BoxDecoration(
                          color: rpg.highlight
                              .withValues(alpha: hover ? 0.4 : 0.1),
                          border: Border.all(
                            color: rpg.highlight.withValues(alpha: glow),
                            width: hover ? 3 : 2,
                          ),
                          borderRadius: BorderRadius.circular(5),
                        )
                      : null,
                  child: visible
                      ? Icon(
                          Icons.add_rounded,
                          size: 18,
                          color: rpg.highlight.withValues(alpha: glow),
                        )
                      : Container(
                          width: 4,
                          height: 4,
                          color: rpg.windowBorder.withValues(alpha: 0.35),
                        ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}

class _DigitPiece extends StatelessWidget {
  const _DigitPiece({
    required this.compact,
    required this.digit,
    required this.solved,
  });

  final bool compact;
  final int digit;
  final bool solved;

  @override
  Widget build(BuildContext context) {
    final rpg = RpgStyle.of(context);
    final text = Theme.of(context).textTheme;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 350),
      constraints: BoxConstraints(
        minWidth: compact ? 40 : 52,
        minHeight: compact ? 56 : 68,
      ),
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 12,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: solved ? rpg.highlight : rpg.windowBorder,
        borderRadius: BorderRadius.circular(3),
        border: Border.all(color: rpg.outline, width: 2),
      ),
      child: Center(
        widthFactor: 1,
        heightFactor: 1,
        child: Text(
          '$digit',
          style: (compact ? text.headlineMedium : text.displaySmall)?.copyWith(
            fontWeight: FontWeight.w700,
            color: solved ? rpg.outline : rpg.window,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ),
    );
  }
}

// o "=" também pode ser arrastado para outro espaço
class _EqualsPiece extends ConsumerWidget {
  const _EqualsPiece({
    required this.index,
    required this.compact,
    required this.editing,
  });

  final int index;
  final bool compact;
  final bool editing;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rpg = RpgStyle.of(context);
    final l10n = context.l10n;
    final symbol = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      child: Text(
        '=',
        style: Theme.of(context).textTheme.displaySmall?.copyWith(
              fontWeight: FontWeight.w800,
              color: rpg.windowBorder,
            ),
      ),
    );
    return Tooltip(
      message: l10n.opEquals,
      child: DragSource(
        data: index,
        enabled: editing,
        feedback: _Chip(
          compact: compact,
          child: OperatorSymbol(TokenType.equals, color: rpg.highlight),
        ),
        child: symbol,
      ),
    );
  }
}

// moldura das peças de operador
class _Chip extends StatelessWidget {
  const _Chip({required this.compact, required this.child, this.glow = 1});

  final bool compact;
  final Widget child;
  final double glow;

  @override
  Widget build(BuildContext context) {
    final rpg = RpgStyle.of(context);
    return Container(
      constraints: BoxConstraints(
        minWidth: compact ? 34 : 40,
        minHeight: compact ? 46 : 52,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      decoration: BoxDecoration(
        color: rpg.window,
        borderRadius: BorderRadius.circular(5),
        border: Border.all(
          color: rpg.highlight.withValues(alpha: glow),
          width: 2,
        ),
      ),
      child: Center(widthFactor: 1, heightFactor: 1, child: child),
    );
  }
}

class _OperatorPiece extends ConsumerWidget {
  const _OperatorPiece({
    required this.index,
    required this.token,
    required this.compact,
    required this.waiting,
    required this.pulse,
    required this.editing,
  });

  final int index;
  final Token token;
  final bool compact;

  // ponta de um par que ainda espera a outra
  final bool waiting;
  final Animation<double> pulse;
  final bool editing;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rpg = RpgStyle.of(context);
    final l10n = context.l10n;
    final notifier = ref.read(gameProvider.notifier);
    final symbol = OperatorSymbol(token.type, color: rpg.highlight);

    Widget chip = AnimatedBuilder(
      animation: pulse,
      builder: (context, _) => _Chip(
        compact: compact,
        glow: waiting ? 0.4 + 0.6 * pulse.value : 0.9,
        child: symbol,
      ),
    );
    // as pontas de um par saem juntas; só as peças soltas podem ser arrastadas
    if (token.pair == null) {
      chip = DragSource(
        data: index,
        enabled: editing,
        feedback: _Chip(compact: compact, child: symbol),
        child: chip,
      );
    }

    return TweenAnimationBuilder<double>(
      // operador dá um pulo ao entrar
      tween: Tween(begin: 0.4, end: 1),
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutBack,
      builder: (context, scale, child) =>
          Transform.scale(scale: scale, child: child),
      child: Tooltip(
        message: l10n.removeOperator(
          l10n.paletteName(PaletteItem.ofToken(token.type)),
        ),
        child: GestureDetector(
          onTap: editing ? () => notifier.removeAt(index) : null,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 1),
            child: chip,
          ),
        ),
      ),
    );
  }
}

// animação dos operadores voltando ao teclado
class _ReturningOperator extends StatelessWidget {
  const _ReturningOperator({
    required this.animation,
    required this.order,
    required this.total,
    required this.child,
  });

  final Animation<double> animation;
  final int order;
  final int total;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    const hold = 0.35;
    final step = total <= 1 ? 0.0 : 0.3 / (total - 1);
    final start = hold + order * step;
    final curve = CurvedAnimation(
      parent: animation,
      curve: Interval(start, math.min(1, start + 0.35), curve: Curves.easeIn),
    );
    return AnimatedBuilder(
      animation: curve,
      builder: (context, child) => Opacity(
        opacity: 1 - curve.value,
        child: Transform.translate(
          offset: Offset(0, curve.value * 90),
          child: Transform.scale(scale: 1 - 0.5 * curve.value, child: child),
        ),
      ),
      child: child,
    );
  }
}
