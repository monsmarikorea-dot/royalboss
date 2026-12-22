import 'package:material_ui/material_ui.dart';

/// ROYAL 로고: 왕관 표식 + 워드마크. 상단 프레임 바 맨 앞에 붙는다.
class RoyalLogo extends StatelessWidget {
  const RoyalLogo({super.key, this.height = 22, this.color, this.accent});
  final double height;
  final Color? color;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final c = color ?? Theme.of(context).colorScheme.onPrimary;
    final a = accent ?? const Color(0xFFFFD166);
    return Semantics(
      label: 'ROYAL',
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        CustomPaint(size: Size(height * 1.25, height), painter: _CrownPainter(a)),
        SizedBox(width: height * 0.36),
        Text('ROYAL',
            style: TextStyle(
                color: c, fontWeight: FontWeight.w800, letterSpacing: height * 0.16, fontSize: height * 0.78, height: 1.0)),
      ]),
    );
  }
}

class _CrownPainter extends CustomPainter {
  _CrownPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width, h = s.height;
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;
    // 세 봉우리 왕관
    final crown = Path()
      ..moveTo(w * 0.06, h * 0.30)
      ..lineTo(w * 0.30, h * 0.56)
      ..lineTo(w * 0.50, h * 0.12)
      ..lineTo(w * 0.70, h * 0.56)
      ..lineTo(w * 0.94, h * 0.30)
      ..lineTo(w * 0.84, h * 0.78)
      ..lineTo(w * 0.16, h * 0.78)
      ..close();
    canvas.drawPath(crown, p);
    // 받침
    canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.16, h * 0.84, w * 0.68, h * 0.10), Radius.circular(h * 0.05)), p);
    // 봉우리 끝 보석
    for (final x in [0.06, 0.50, 0.94]) {
      canvas.drawCircle(Offset(w * x, h * (x == 0.50 ? 0.10 : 0.28)), h * 0.07, p);
    }
  }

  @override
  bool shouldRepaint(_CrownPainter old) => old.color != color;
}
