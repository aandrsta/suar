import 'package:material_ui/material_ui.dart';

import '../brand.dart';
import '../theme/app_theme.dart';

class GameLogo extends StatelessWidget {
  const GameLogo({super.key});
  @override
  Widget build(BuildContext context) => Semantics(
    label: appName,
    header: true,
    child: const FittedBox(
      fit: BoxFit.scaleDown,
      child: CustomPaint(size: Size(69, 24), painter: _Letters()),
    ),
  );
}

class _Letters extends CustomPainter {
  const _Letters();
  // Five-bit rows, one glyph per column group.
  static const glyphs = [
    [15, 16, 16, 14, 1, 1, 30],
    [17, 17, 17, 17, 17, 17, 14],
    [14, 17, 17, 31, 17, 17, 17],
    [30, 17, 17, 30, 20, 18, 17],
  ];
  @override
  void paint(Canvas canvas, Size size) {
    final brush = Paint()..isAntiAlias = false;
    for (final (i, glyph) in glyphs.indexed) {
      for (final (y, row) in glyph.indexed) {
        for (int x = 0; x < 5; x++) {
          if ((row & (16 >> x)) == 0) continue;
          final cell = Rect.fromLTWH((6 * i + x) * 3.0, 3.0 * y, 3, 3);
          canvas.drawRect(cell.shift(const Offset(0, 3)), brush..color = line);
          canvas.drawRect(cell, brush..color = y < 4 ? paper : gold);
        }
      }
    }
  }

  @override
  bool shouldRepaint(_Letters oldDelegate) => false;
}
