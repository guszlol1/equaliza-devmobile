import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/level.dart';
import '../providers/game_provider.dart';
import '../theme/rpg_theme.dart';
import 'sprites.dart';

// cena de batalha: herói contra o monstro do número
// animações: parado (respira), acerto (herói ataca), erro (monstro ataca), novo monstro
class BattleScene extends ConsumerStatefulWidget {
  const BattleScene({super.key});

  @override
  ConsumerState<BattleScene> createState() => _BattleSceneState();
}

class _BattleSceneState extends ConsumerState<BattleScene>
    with TickerProviderStateMixin {
  late final _idle = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..repeat();
  late final _attack = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  );
  late final _hurt = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 650),
  );
  late final _appear = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 600),
    value: 1,
  );

  @override
  void dispose() {
    _idle.dispose();
    _attack.dispose();
    _hurt.dispose();
    _appear.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(gameProvider, (previous, next) {
      if (previous?.attempts != next.attempts) {
        if (next.status == RoundStatus.correct) _attack.forward(from: 0);
        if (next.status == RoundStatus.wrong) _hurt.forward(from: 0);
      }
      if (previous?.number != next.number) {
        _attack.reset();
        _appear.forward(from: 0);
      }
    });

    final number = ref.watch(gameProvider.select((s) => s.number)) ?? '';
    final level = ref.watch(gameProvider.select((s) => s.level));
    final rpg = RpgStyle.of(context);
    final textStyle = Theme.of(context).textTheme.titleMedium!;

    return LayoutBuilder(
      builder: (context, constraints) {
        // em celulares baixos a cena diminui para sobrar espaço para a fórmula
        final shortScreen = MediaQuery.sizeOf(context).height < 700;
        final height = constraints.maxWidth >= 600
            ? 200.0
            : (shortScreen ? 120.0 : 160.0);
        return ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: SizedBox(
            width: double.infinity,
            height: height,
            child: CustomPaint(
              painter: _BattlePainter(
                repaint: Listenable.merge([_idle, _attack, _hurt, _appear]),
                idle: _idle,
                attack: _attack,
                hurt: _hurt,
                appear: _appear,
                number: number,
                level: level,
                sky: Color.lerp(rpg.window, Colors.black, 0.45)!,
                textStyle: textStyle,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _BattlePainter extends CustomPainter {
  _BattlePainter({
    required Listenable repaint,
    required this.idle,
    required this.attack,
    required this.hurt,
    required this.appear,
    required this.number,
    required this.level,
    required this.sky,
    required this.textStyle,
  }) : super(repaint: repaint);

  final Animation<double> idle;
  final Animation<double> attack;
  final Animation<double> hurt;
  final Animation<double> appear;
  final String number;
  final Level level;
  final Color sky;
  final TextStyle textStyle;

  // progresso de 0 a 1 de t dentro do trecho [a, b]
  static double _seg(double t, double a, double b) =>
      ((t - a) / (b - a)).clamp(0.0, 1.0);

  @override
  void paint(Canvas canvas, Size size) {
    final p = size.height / 40; // tamanho de um "pixel" da cena
    final a = attack.value;
    final h = hurt.value;

    // tremor quando o herói é atingido
    final shake = h > 0 && h < 1 ? math.sin(h * math.pi * 10) * p * (1 - h) : 0;
    canvas.save();
    canvas.translate(shake.toDouble(), 0);

    _paintBackground(canvas, size, p);

    // monstro
    final value = int.tryParse(number) ?? 0;
    final sprite = monsterSprites[value % monsterSprites.length];
    final tint = HSLColor.fromAHSL(1, (value * 37 % 360).toDouble(), 0.55, 0.55)
        .toColor();
    final mp = p * (1.6 + level.index * 0.2);
    final bob = (math.sin(idle.value * math.pi * 2) > 0 ? 1 : 0) * p;
    final lunge = math.sin(_seg(h, 0, 0.45) * math.pi) * size.width * 0.18;
    final fade = 1 - _seg(a, 0.6, 1.0);
    final appearT = Curves.easeOutBack.transform(appear.value);
    final blink = a > 0.3 && a < 0.6 && (a * 20).floor().isEven;
    final mx = size.width * 0.18 + lunge;
    final my = size.height * 0.72 - sprite.height * mp - bob +
        _seg(a, 0.6, 1.0) * p * 6;
    canvas.save();
    final center = Offset(mx + sprite.width * mp / 2, my + sprite.height * mp);
    canvas.translate(center.dx, center.dy);
    canvas.scale(appearT.clamp(0.0, 1.2));
    canvas.translate(-center.dx, -center.dy);
    if (!blink) {
      sprite.paint(canvas, Offset(mx, my), mp, tint: tint, opacity: fade);
    }
    canvas.restore();

    if (fade > 0) {
      _paintLabel(canvas, number, Offset(mx + sprite.width * mp / 2, my - p),
          size, opacity: fade);
      final hp = 1 - _seg(a, 0.35, 0.65);
      final barW = sprite.width * mp;
      final barRect = Rect.fromLTWH(mx, size.height * 0.78, barW, p * 1.6);
      canvas.drawRect(barRect.inflate(p * 0.4),
          Paint()..color = Colors.black.withValues(alpha: fade));
      canvas.drawRect(
        Rect.fromLTWH(barRect.left, barRect.top, barW * hp, barRect.height),
        Paint()
          ..color = Color.lerp(const Color(0xFFD83A3A),
                  const Color(0xFF5EC26A), hp)!
              .withValues(alpha: fade),
      );
    }

    // herói
    final hpx = p * 1.8;
    final dash = math.sin(_seg(a, 0, 0.4) * math.pi) * size.width * 0.25;
    final heroBob = (math.sin(idle.value * math.pi * 2 + 1.5) > 0 ? 1 : 0) * p;
    final hx = size.width * 0.72 - dash;
    final hy = size.height * 0.74 - heroSprite.height * hpx - heroBob;
    final hit = h > 0.25 && h < 0.75 && (h * 16).floor().isEven;
    heroSprite.paint(
      canvas,
      Offset(hx, hy),
      hpx,
      opacity: hit ? 0.35 : 1,
    );

    final spark = _seg(a, 0.25, 0.45);
    if (spark > 0 && spark < 1) {
      final sparkCenter = Offset(mx + sprite.width * mp * 0.8,
          size.height * 0.72 - sprite.height * mp * 0.6);
      final paint = Paint()..color = const Color(0xFFFFD75E);
      for (var i = 0; i < 8; i++) {
        final angle = i * math.pi / 4;
        final r = spark * p * 8;
        canvas.drawRect(
          Rect.fromCenter(
            center: sparkCenter + Offset(math.cos(angle), math.sin(angle)) * r,
            width: p * 1.4,
            height: p * 1.4,
          ),
          paint,
        );
      }
    }

    canvas.restore();

    if (h > 0.2 && h < 0.5) {
      canvas.drawRect(
        Offset.zero & size,
        Paint()..color = const Color(0x55D83A3A),
      );
    }
  }

  void _paintBackground(Canvas canvas, Size size, double p) {
    final horizon = size.height * 0.5;
    final stripe = p * 2;
    final paint = Paint();
    for (var y = 0.0; y < size.height; y += stripe) {
      final even = (y / stripe).floor().isEven;
      if (y < horizon) {
        paint.color = even ? sky : Color.lerp(sky, Colors.black, 0.12)!;
      } else {
        paint.color = even ? const Color(0xFF3F8F4A) : const Color(0xFF378342);
      }
      canvas.drawRect(Rect.fromLTWH(-p * 4, y, size.width + p * 8, stripe),
          paint);
    }
    final star = Paint()..color = Colors.white.withValues(alpha: 0.7);
    final rnd = math.Random(7);
    for (var i = 0; i < 18; i++) {
      canvas.drawRect(
        Rect.fromLTWH(rnd.nextDouble() * size.width,
            rnd.nextDouble() * (horizon - p * 2), p * 0.6, p * 0.6),
        star,
      );
    }
    final hill = Paint()..color = Color.lerp(sky, Colors.black, 0.3)!;
    for (var i = 0; i < 6; i++) {
      final w = size.width * 0.32 - i * p * 4;
      canvas.drawRect(
        Rect.fromLTWH(size.width * 0.55 + i * p * 2, horizon - (i + 1) * p * 1.5,
            w, (i + 1) * p * 1.5),
        hill,
      );
    }
  }

  void _paintLabel(Canvas canvas, String text, Offset bottomCenter, Size size,
      {double opacity = 1}) {
    final style = textStyle.copyWith(
      fontSize: (size.height / 11).clamp(12.0, 20.0),
      fontWeight: FontWeight.w700,
      letterSpacing: 2,
    );
    final outline = TextPainter(
      text: TextSpan(
        text: text,
        style: style.copyWith(
          foreground: Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 4
            ..color = Colors.black.withValues(alpha: opacity),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final fill = TextPainter(
      text: TextSpan(
        text: text,
        style: style.copyWith(color: Colors.white.withValues(alpha: opacity)),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final offset = bottomCenter - Offset(fill.width / 2, fill.height);
    outline.paint(canvas, offset);
    fill.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(_BattlePainter old) =>
      old.number != number ||
      old.level != level ||
      old.sky != sky ||
      old.textStyle != textStyle;
}
