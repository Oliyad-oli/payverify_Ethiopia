import 'package:material_ui/material_ui.dart';

class PayVerifyLogo extends StatelessWidget {
  const PayVerifyLogo({super.key, this.iconSize = 110, this.showWordmark = true, this.centered = true});
  final double iconSize;
  final bool showWordmark;
  final bool centered;

  @override
  Widget build(BuildContext context) {
    final align = centered ? CrossAxisAlignment.center : CrossAxisAlignment.start;
    final textAlign = centered ? TextAlign.center : TextAlign.left;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: align,
      children: [
        SizedBox(width: iconSize, height: iconSize, child: const CustomPaint(painter: _ShieldLogoPainter())),
        if (showWordmark) ...[
          SizedBox(height: iconSize * 0.16),
          RichText(
            textAlign: textAlign,
            text: TextSpan(
              children: [
                TextSpan(text: 'Pay', style: TextStyle(color: const Color(0xFF101828), fontSize: iconSize * 0.34, fontWeight: FontWeight.w800, letterSpacing: -0.5)),
                TextSpan(text: 'Verify', style: TextStyle(color: const Color(0xFF087F68), fontSize: iconSize * 0.34, fontWeight: FontWeight.w800, letterSpacing: -0.5)),
              ],
            ),
          ),
          SizedBox(height: iconSize * 0.02),
          Text('Ethiopia', style: TextStyle(color: const Color(0xFF101828), fontSize: iconSize * 0.17, fontWeight: FontWeight.w500, letterSpacing: 0.2)),
        ],
      ],
    );
  }
}

class _ShieldLogoPainter extends CustomPainter {
  const _ShieldLogoPainter();
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final shield = Path();
    shield.moveTo(w * 0.5, h * 0.06);
    shield.lineTo(w * 0.12, h * 0.22);
    shield.lineTo(w * 0.12, h * 0.56);
    shield.quadraticBezierTo(w * 0.14, h * 0.82, w * 0.5, h * 0.96);
    shield.quadraticBezierTo(w * 0.86, h * 0.82, w * 0.88, h * 0.56);
    shield.lineTo(w * 0.88, h * 0.22);
    shield.close();

    final shadowPaint = Paint()
      ..color = const Color(0xFF087F68).withValues(alpha: 0.18)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);
    canvas.save();
    canvas.translate(0, 4);
    canvas.drawPath(shield, shadowPaint);
    canvas.restore();

    final fill = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF0A8A72), Color(0xFF087F68), Color(0xFF066654)],
      ).createShader(Offset.zero & size);
    canvas.drawPath(shield, fill);

    final border = Paint()
      ..color = const Color(0xFF0CA789).withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    canvas.drawPath(shield, border);

    // subtle curved white line across lower part
    final curve = Path();
    curve.moveTo(w * 0.28, h * 0.68);
    curve.quadraticBezierTo(w * 0.5, h * 0.60, w * 0.72, h * 0.68);
    canvas.drawPath(curve, Paint()..color = Colors.white.withValues(alpha: 0.28)..style=PaintingStyle.stroke..strokeWidth=w*0.03..strokeCap=StrokeCap.round);

    // checkmark
    final check = Path();
    check.moveTo(w * 0.34, h * 0.48);
    check.lineTo(w * 0.46, h * 0.60);
    check.lineTo(w * 0.68, h * 0.36);
    canvas.drawPath(check, Paint()..color=Colors.white..style=PaintingStyle.stroke..strokeWidth=w*0.065..strokeCap=StrokeCap.round..strokeJoin=StrokeJoin.round);
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
