import 'package:material_ui/material_ui.dart';

/// 배경 디자인 4종: 단색, 은은한 격자, 점 무늬, 가장자리 강조. 내용 가독성을 해치지 않게 아주 옅게.
class RbBackground extends StatelessWidget {
  const RbBackground({super.key, required this.kind, required this.child});
  final int kind;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme.onSurface;
    if (kind == 0) return child;
    return CustomPaint(painter: _Bg(kind, c), child: child);
  }
}

class _Bg extends CustomPainter {
  _Bg(this.kind, this.c);
  final int kind;
  final Color c;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = c.withValues(alpha: 0.045);
    if (kind == 1) {
      for (double x = 0; x < size.width; x += 32) {
        canvas.drawLine(Offset(x, 0), Offset(x, size.height), p);
      }
      for (double y = 0; y < size.height; y += 32) {
        canvas.drawLine(Offset(0, y), Offset(size.width, y), p);
      }
    } else if (kind == 2) {
      for (double x = 8; x < size.width; x += 20) {
        for (double y = 8; y < size.height; y += 20) {
          canvas.drawCircle(Offset(x, y), 0.9, p..color = c.withValues(alpha: 0.08));
        }
      }
    } else if (kind == 3) {
      final r = Rect.fromLTWH(0, 0, size.width, size.height);
      canvas.drawRect(
          r,
          Paint()
            ..shader = RadialGradient(colors: [c.withValues(alpha: 0), c.withValues(alpha: 0.06)], radius: 1.1).createShader(r));
    }
  }

  @override
  bool shouldRepaint(_Bg o) => o.kind != kind || o.c != c;
}
