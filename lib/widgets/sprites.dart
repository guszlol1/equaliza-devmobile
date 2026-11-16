import 'package:flutter/material.dart';

// pixel art em mapas de caracteres: cada letra é uma cor e "." é transparente
class Sprite {
  const Sprite(this.rows);

  final List<String> rows;

  int get width => rows.first.length;
  int get height => rows.length;

  // tint troca a cor "M" (corpo do monstro)
  void paint(
    Canvas canvas,
    Offset origin,
    double pixel, {
    Color? tint,
    double opacity = 1,
    bool flip = false,
  }) {
    final paint = Paint()..isAntiAlias = false;
    for (var y = 0; y < rows.length; y++) {
      final row = rows[y];
      for (var x = 0; x < row.length; x++) {
        var color = spritePalette[row[x]];
        if (row[x] == 'M' && tint != null) color = tint;
        if (row[x] == 'm' && tint != null) {
          color = Color.lerp(tint, Colors.black, 0.35);
        }
        if (color == null) continue;
        paint.color = color.withValues(alpha: color.a * opacity);
        final px = flip ? row.length - 1 - x : x;
        canvas.drawRect(
          Rect.fromLTWH(
            origin.dx + px * pixel,
            origin.dy + y * pixel,
            pixel + 0.5,
            pixel + 0.5,
          ),
          paint,
        );
      }
    }
  }
}

const spritePalette = <String, Color>{
  'K': Color(0xFF111111), // contorno
  'W': Color(0xFFFFFFFF),
  'S': Color(0xFFF2C9A0), // pele
  'H': Color(0xFF6B3A1E), // cabelo
  'B': Color(0xFF2747B0), // roupa azul
  'b': Color(0xFF1A2F78),
  'R': Color(0xFFD83A3A), // capa
  'r': Color(0xFF8E2020),
  'Y': Color(0xFFFFD75E), // dourado
  'G': Color(0xFFB9C3CF), // metal
  'g': Color(0xFF6E7A88),
  'M': Color(0xFF5EC26A), // corpo do monstro (recolorível)
  'm': Color(0xFF34803E),
  'P': Color(0xFF8A5A2B), // madeira
};

const heroSprite = Sprite([
  '.....KKKK.....',
  '....KHHHHK....',
  '...KHHHHHHK...',
  '...KHSSSSHK...',
  '...KSKSSKSK...',
  '...KSSSSSSK...',
  '....KSSSSK....',
  '..KKRBBBBRK.G.',
  '.KRRBBYYBBRKG.',
  '.KRRBBBBBBRKG.',
  '.KRKBBBBBBKKG.',
  '..KSKBBBBKSKY.',
  '...KKbbbbKK.Y.',
  '....KbKKbK....',
  '....KbK.KbK...',
  '...KKKK.KKKK..',
]);

const monsterSprites = <Sprite>[
  // gosma
  Sprite([
    '......KKKK......',
    '....KKMMMMKK....',
    '...KMMMMMMMMK...',
    '..KMMWWMMWWMMK..',
    '..KMMWKMMWKMMK..',
    '.KMMMMMMMMMMMMK.',
    '.KMMMMKKKKMMMMK.',
    'KMMMMMMMMMMMMMMK',
    'KmMMMMMMMMMMMMmK',
    'KmmMMMMMMMMMMmmK',
    '.KKKKKKKKKKKKKK.',
  ]),
  // morcego
  Sprite([
    'K..............K',
    'KK....K..K....KK',
    'KMK...KMMK...KMK',
    'KMMK.KMMMMK.KMMK',
    'KMMMKMWMMWMKMMMK',
    'KMMMMMKMMKMMMMMK',
    '.KMmMMMMMMMMmMK.',
    '..KmKMWKKWMKmK..',
    '...K.KMMMMK.K...',
    '......KMMK......',
    '.......KK.......',
  ]),
  // fantasma
  Sprite([
    '.....KKKKKK.....',
    '...KKMMMMMMKK...',
    '..KMMMMMMMMMMK..',
    '.KMMKKMMMMKKMMK.',
    '.KMMKWMMMMKWMMK.',
    '.KMMMMMMMMMMMMK.',
    '.KMMMMMKKMMMMMK.',
    '.KMMMMMMMMMMMMK.',
    '.KmMMMMMMMMMMmK.',
    '.KmMMKMMMMKMMmK.',
    '.KKMK.KMMK.KMKK.',
    '..KK...KK...KK..',
  ]),
];

const coinSprite = Sprite([
  '.KKKK.',
  'KYYYYK',
  'KYWYYK',
  'KYWYYK',
  'KYWYYK',
  'KYYYYK',
  '.KKKK.',
]);

class SpriteView extends StatelessWidget {
  const SpriteView(this.sprite, {super.key, this.pixel = 4, this.tint});

  final Sprite sprite;
  final double pixel;
  final Color? tint;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(sprite.width * pixel, sprite.height * pixel),
      painter: _SpritePainter(sprite, pixel, tint),
    );
  }
}

class _SpritePainter extends CustomPainter {
  _SpritePainter(this.sprite, this.pixel, this.tint);

  final Sprite sprite;
  final double pixel;
  final Color? tint;

  @override
  void paint(Canvas canvas, Size size) =>
      sprite.paint(canvas, Offset.zero, pixel, tint: tint);

  @override
  bool shouldRepaint(_SpritePainter old) =>
      old.sprite != sprite || old.pixel != pixel || old.tint != tint;
}
