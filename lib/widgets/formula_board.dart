import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/token.dart';
import '../l10n/l10n_ext.dart';
import '../providers/game_provider.dart';
import '../theme/rpg_theme.dart';
import 'common.dart';

// fórmula em construção: dígitos fixos, operadores removíveis e cursor entre as peças
class FormulaBoard extends ConsumerStatefulWidget {
  const FormulaBoard({super.key});

  @override
  ConsumerState<FormulaBoard> createState() => _FormulaBoardState();
}

class _FormulaBoardState extends ConsumerState<FormulaBoard>
    with TickerProviderStateMixin {
  late final _caret = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 550),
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
    _caret.dispose();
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

    // no celular as peças ficam menores para caber em uma linha
    final compact = MediaQuery.sizeOf(context).width < 480;
    final game = ref.watch(gameProvider);
    final notifier = ref.read(gameProvider.notifier);
    final tokens = game.tokens;
    final editing = game.status != RoundStatus.correct;
    final operatorCount = tokens.where((t) => t.isOperator).length;

    var operatorIndex = 0;
    final pieces = <Widget>[];
    for (var i = 0; i <= tokens.length; i++) {
      pieces.add(_Gap(
        compact: compact,
        active: editing && game.cursor == i,
        caret: _caret,
        onTap: () => notifier.setCursor(i),
      ));
      if (i == tokens.length) break;
      final token = tokens[i];
      if (token.isOperator) {
        pieces.add(_ReturningOperator(
          animation: _returnOps,
          order: operatorIndex++,
          total: operatorCount,
          child: _OperatorPiece(
            token: token,
            onTap: editing ? () => notifier.removeAt(i) : null,
          ),
        ));
      } else if (token.isEquals) {
        pieces.add(_EqualsPiece(onTap: () => notifier.setCursor(i + 1)));
      } else {
        pieces.add(_DigitPiece(
          compact: compact,
          digit: token.digit!,
          solved: !editing,
          onTap: () => notifier.setCursor(i + 1),
        ));
      }
    }

    return AnimatedBuilder(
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
        child: Wrap(
          key: ValueKey(game.number),
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          runSpacing: 10,
          children: pieces,
        ),
      ),
    );
  }
}

class _Gap extends StatelessWidget {
  const _Gap({
    required this.compact,
    required this.active,
    required this.caret,
    required this.onTap,
  });

  final bool compact;
  final bool active;
  final Animation<double> caret;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final rpg = RpgStyle.of(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: MouseRegion(
        cursor: SystemMouseCursors.text,
        child: SizedBox(
          width: compact ? 10 : 18,
          height: compact ? 56 : 68,
          child: Center(
            child: active
                ? FadeTransition(
                    opacity: caret,
                    child: Container(
                      width: 4,
                      height: compact ? 42 : 52,
                      color: rpg.highlight,
                    ),
                  )
                : Container(
                    width: 4,
                    height: 4,
                    color: rpg.windowBorder.withValues(alpha: 0.35),
                  ),
          ),
        ),
      ),
    );
  }
}

class _DigitPiece extends StatelessWidget {
  const _DigitPiece({
    required this.compact,
    required this.digit,
    required this.solved,
    required this.onTap,
  });

  final bool compact;
  final int digit;
  final bool solved;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final rpg = RpgStyle.of(context);
    final text = Theme.of(context).textTheme;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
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
            style: (compact ? text.headlineMedium : text.displaySmall)
                ?.copyWith(
              fontWeight: FontWeight.w700,
              color: solved ? rpg.outline : rpg.window,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ),
    );
  }
}

class _EqualsPiece extends StatelessWidget {
  const _EqualsPiece({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final rpg = RpgStyle.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: Text(
          '=',
          style: Theme.of(context).textTheme.displaySmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: rpg.windowBorder,
              ),
        ),
      ),
    );
  }
}

class _OperatorPiece extends StatelessWidget {
  const _OperatorPiece({required this.token, required this.onTap});

  final Token token;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final rpg = RpgStyle.of(context);
    final l10n = context.l10n;
    return TweenAnimationBuilder<double>(
      // operador dá um pulo ao entrar
      tween: Tween(begin: 0.4, end: 1),
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutBack,
      builder: (context, scale, child) =>
          Transform.scale(scale: scale, child: child),
      child: Tooltip(
        message: l10n.removeOperator(l10n.operatorName(token.type)),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(3),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            hoverColor: rpg.highlight.withValues(alpha: 0.18),
            child: Container(
              constraints: const BoxConstraints(minWidth: 34, minHeight: 50),
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: OperatorSymbol(token.type, color: rpg.highlight),
              ),
            ),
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
