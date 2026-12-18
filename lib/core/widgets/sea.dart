import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

// Original pixel scenery on a 144 x 76 grid. No external textures.
class Sea extends StatelessWidget {
  final int chapter;
  final bool lit, reduced, boss;
  final int hits;
  const Sea(
    this.chapter, {
    required this.lit,
    required this.reduced,
    this.boss = false,
    this.hits = 0,
    super.key,
  });
  @override
  Widget build(BuildContext context) => Semantics(
    label: boss
        ? 'Penjaga pulau, $hits perisai pecah'
        : 'Pulau $chapter, suar ${lit ? "menyala" : "padam"}',
    child: ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: AspectRatio(
        aspectRatio: 144 / 76,
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: lit ? 1 : 0),
          duration: reduced || MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 900),
          builder: (_, t, child) =>
              CustomPaint(painter: _Isle(chapter, t, boss, hits)),
        ),
      ),
    ),
  );
}

class _Isle extends CustomPainter {
  final int n, hits;
  final bool boss;
  final double t;
  _Isle(this.n, this.t, this.boss, this.hits);
  static const sky = [
    0xff302b61,
    0xff524385,
    0xff955693,
    0xffde748b,
    0xfffc9b76,
    0xffffbe7c,
  ];
  static const sea = [0xff645899, 0xff3f538b, 0xff244672, 0xff193457];
  static const foliage = [
    0xff60c894,
    0xffef996b,
    0xff6fd5da,
    0xffe8b561,
    0xffb6aeed,
    0xfffb8793,
    0xff5dddb2,
    0xffffd881,
  ];
  @override
  void paint(Canvas canvas, Size size) {
    final brush = Paint()..isAntiAlias = false;
    final s = size.width / 144;
    void box(num x, num y, num w, num h, int c) {
      brush.color = Color(c);
      canvas.drawRect(
        Rect.fromLTRB(
          (x * s).roundToDouble(),
          (y * s).roundToDouble(),
          ((x + w) * s).roundToDouble(),
          ((y + h) * s).roundToDouble(),
        ),
        brush,
      );
    }

    final r = math.Random(97 + n);
    const dark = 0xff191b39,
        light = 0xffffdf9a,
        white = 0xffffefd1,
        red = 0xffdc535e,
        rock = 0xff45375c;
    final leaf = foliage[n - 1];
    for (int i = 0; i < 6; i++) {
      box(0, i * 8, 144, 8, sky[i]);
    }
    for (int i = 0; i < 32; i++) {
      box(r.nextInt(144), r.nextInt(23), 1, 1, white);
    }
    for (int y = -10; y <= 10; y++) {
      final w = math.sqrt(100 - y * y).round();
      box(39 - w, 31 + y, w * 2, 1, y > 4 ? light : white);
    }
    for (int i = 0; i < 9; i++) {
      final x = r.nextInt(145), y = 7 + r.nextInt(28);
      box(x - 12, y, 20, 1, 0xffffb39b);
      box(x - 5, y - 2, 8, 2, 0xffffb39b);
      box(x - 2, y - 3, 4, 1, 0xffffb39b);
    }
    for (int x = 0; x < 144; x++) {
      final h = (4 + 3 * math.cos(x / 6) + 3 * math.sin(x / 11) + r.nextInt(3))
          .round()
          .clamp(1, 14);
      box(x, 48 - h, 1, h, 0xff685081);
    }
    for (int i = 0; i < 4; i++) {
      box(0, 48 + i * 7, 144, 7, sea[i]);
    }
    for (int i = 0; i < 120; i++) {
      final x = r.nextInt(144), y = 48 + r.nextInt(28);
      box(
        x,
        y,
        1 + r.nextInt(7),
        1,
        (x - 37).abs() < 9 ? 0xffffb587 : 0xff537eb0,
      );
    }
    void island(int x, int y, int width) {
      for (int i = 0; i < width; i += 2) {
        final edge = math.min(i, width - i);
        final h = math.min(10, edge) + r.nextInt(5);
        box(x + i, y, 2, h, dark);
        box(x + i, y, 2, h ~/ 2, rock);
        box(x + i, y - 2, 2, 3, 0xff31736c);
        box(x + i, y - 3, 2, 2, leaf);
      }
    }

    island(69, 55, 70);
    island(0, 65, 43);
    void pine(int x, int y, int h) {
      box(x - 1, y - h, 2, h, rock);
      for (int j = 0; j < 3; j++) {
        for (int i = 0; i < 5 + j; i++) {
          box(x - i, y - h + j * 4 + i, 1 + i * 2, 1, 0xff193e53);
          box(x - i, y - h + j * 4 + i, 1 + i, 1, 0xff27706d);
        }
      }
    }

    pine(79, 52, 15);
    pine(123, 52, 22);
    pine(131, 52, 15);
    pine(6, 62, 24);
    pine(15, 62, 17);
    if (!boss) {
      if (t > 0) {
        for (int i = 0; i < 78 * t; i++) {
          box(95 - i, 20 - i ~/ 10, 1, 3 + i ~/ 5, 0x99ffed9c);
        }
      }
      for (int j = 0; j < 28; j++) {
        final w = 6 + j ~/ 7;
        box(100 - w, 25 + j, 2 * w, 1, dark);
        box(101 - w, 25 + j, w * 2 - 2, 1, j ~/ 7 % 2 == 0 ? white : red);
        box(
          99 + w - 4,
          25 + j,
          4,
          1,
          j ~/ 7 % 2 == 0 ? 0xffbe94a1 : 0xff9c3b59,
        );
      }
      box(90, 24, 20, 3, dark);
      box(93, 14, 14, 10, dark);
      box(95, 16, 10, 7, t > 0 ? 0xffffea7c : 0xff53618a);
      box(99, 16, 2, 7, t > 0 ? white : dark);
      for (int i = 0; i < 9; i++) {
        box(99 - i, 6 + i, i * 2 + 2, 1, i < 7 ? red : dark);
      }
      box(99, 3, 2, 5, dark);
      box(97, 44, 5, 9, dark);
      box(98, 31, 3, 4, dark);
    } else {
      for (int i = 0; i < 3 - hits; i++) {
        box(85 + i * 14, 10, 8, 2, light);
      }
      box(86, 23, 35, 24, dark);
      box(88, 24, 31, 17, rock);
      for (final x in [81, 116]) {
        box(x, 17, 6, 12, dark);
        box(x, 34, 10, 14, dark);
        box(x + 1, 35, 8, 8, leaf);
        box(x + 5, 45, 8, 8, dark);
      }
      box(91, 29, 24, 7, dark);
      if (n == 7) {
        box(98, 28, 10, 10, light);
        box(102, 29, 3, 8, dark);
      } else {
        box(94, 31, 6, 3, light);
        box(107, 31, 6, 3, light);
      }
      if (n == 6 || n == 8) {
        box(91, 19, 24, 5, light);
        for (final x in [91, 101, 111]) {
          box(x, 15, 4, 6, light);
        }
        box(102, 20, 3, 3, red);
      }
      if (n == 2 || n == 3 || n == 4 || n == 8) {
        for (int i = 0; i < 12; i++) {
          final width = n == 3 ? 13 - i : 5;
          final dx = n == 4 ? (math.sin(i / 2) * 4).round() : i;
          for (final x in [80 - dx - width, 126 + dx]) {
            box(x, 24 + i, width, 3, dark);
            box(x, 24 + i, width, 1, leaf);
          }
        }
      }
      if (n == 5) {
        box(90, 19, 27, 10, leaf);
        box(101, 26, 4, 12, leaf);
        box(100, 15, 6, 5, red);
      }
      box(100, 40, 6, 4, leaf);
    }
    // The keeper and the returning ship.
    box(25, 47, 10, 15, dark);
    box(23, 48, 14, 5, dark);
    box(27, 45, 6, 3, dark);
    box(28, 51, 7, 4, light);
    box(33, 51, 1, 2, dark);
    box(24, 55, 12, 2, red);
    box(19, 56, 7, 2, red);
    box(29, 58, 3, 4, leaf);
    final ship = 47 + (t * 15).round();
    box(ship, 62, 13, 2, dark);
    box(ship + 2, 64, 9, 1, dark);
    box(ship + 6, 52, 1, 10, dark);
    for (int i = 0; i < 7; i++) {
      box(ship + 5 - i, 54 + i, i + 1, 1, white);
    }
  }

  @override
  bool shouldRepaint(_Isle old) =>
      old.t != t || old.n != n || old.boss != boss || old.hits != hits;
}
