import 'package:material_ui/material_ui.dart';

class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 40, this.showShadow = false});

  final double size;
  final bool showShadow;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.275),
        boxShadow: showShadow
            ? [
                BoxShadow(
                  color: const Color(0xFF087F68).withValues(alpha: 0.25),
                  blurRadius: size * 0.4,
                  offset: Offset(0, size * 0.12),
                ),
              ]
            : null,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(size * 0.275),
        child: CustomPaint(
          size: Size.square(size),
          painter: _BrandMarkPainter(),
        ),
      ),
    );
  }
}

class _BrandMarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 40.0;

    // Background gradient
    final bgRect = Offset.zero & size;
    final bgPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF0CA789), Color(0xFF087F68)],
      ).createShader(bgRect);
    final rrect = RRect.fromRectAndRadius(bgRect, Radius.circular(11 * s));
    canvas.drawRRect(rrect, bgPaint);

    // Shield
    final shieldPath = Path()
      ..moveTo(20 * s, 7.5 * s)
      ..lineTo(10.5 * s, 11.4 * s)
      ..lineTo(10.5 * s, 19.6 * s)
      ..cubicTo(10.5 * s, 25.5 * s, 14.55 * s, 30.92 * s, 20 * s, 32.5 * s)
      ..cubicTo(25.45 * s, 30.92 * s, 29.5 * s, 25.5 * s, 29.5 * s, 19.6 * s)
      ..lineTo(29.5 * s, 11.4 * s)
      ..close();

    final shieldFill = Paint()
      ..color = Colors.white.withValues(alpha: 0.12)
      ..style = PaintingStyle.fill;
    canvas.drawPath(shieldPath, shieldFill);

    final shieldStroke = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.1 * s
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(shieldPath, shieldStroke);

    // Check mark
    final checkPath = Path()
      ..moveTo(15.6 * s, 20.1 * s)
      ..lineTo(18.65 * s, 23.15 * s)
      ..lineTo(24.8 * s, 16.85 * s);
    final checkPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4 * s
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(checkPath, checkPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
