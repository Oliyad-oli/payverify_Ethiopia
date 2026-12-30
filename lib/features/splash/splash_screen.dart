import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/router/app_router.dart';
import '../../core/widgets/payverify_logo.dart';
import '../../shared/providers/app_providers.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});
  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> with TickerProviderStateMixin {
  bool _navigated = false;
  Timer? _timer;
  late final AnimationController _intro;
  late final AnimationController _pulse;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;
  late final Animation<double> _pulseAnim;

  @override
  void initState() {
    super.initState();
    _intro = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
    _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600))..repeat(reverse: true);
    _fade = CurvedAnimation(parent: _intro, curve: Curves.easeOut);
    _slide = Tween<Offset>(begin: const Offset(0, 0.04), end: Offset.zero).animate(CurvedAnimation(parent: _intro, curve: Curves.easeOutCubic));
    _pulseAnim = Tween<double>(begin: 0.98, end: 1.03).animate(CurvedAnimation(parent: _pulse, curve: Curves.easeInOut));
    _intro.forward();
    _timer = Timer(const Duration(milliseconds: 2600), _finish);
  }

  void _finish() {
    if (_navigated || !mounted) return;
    _navigated = true;
    final seen = ref.read(onboardingSeenProvider);
    context.go(seen ? AppRoutes.login : AppRoutes.onboarding);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _intro.dispose();
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.of(context).size.height < 740;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(statusBarColor: Color(0xFF0E7C54), statusBarIconBrightness: Brightness.light, statusBarBrightness: Brightness.dark),
      child: Scaffold(
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFFFFFFF), Color(0xFFF6FCFA), Color(0xFFEAF7F2), Color(0xFFD8EFE7)],
              stops: [0.0, 0.35, 0.68, 1.0],
            ),
          ),
          child: Stack(
            children: [
              SafeArea(
                child: Column(
                  children: [
                    Expanded(
                      child: FadeTransition(
                        opacity: _fade,
                        child: SlideTransition(
                          position: _slide,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              ScaleTransition(scale: _pulseAnim, child: PayVerifyLogo(iconSize: compact ? 96 : 118)),
                              const SizedBox(height: 22),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 28),
                                child: RichText(
                                  textAlign: TextAlign.center,
                                  text: const TextSpan(
                                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: Color(0xFF101828), height: 1.25),
                                    children: [
                                      TextSpan(text: 'Know Every Payment Is '),
                                      TextSpan(text: 'Real.', style: TextStyle(color: Color(0xFF0E7C54))),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),
                              SizedBox(width: 120, height: 12, child: CustomPaint(painter: _SwooshPainter())),
                            ],
                          ),
                        ),
                      ),
                    ),
                    SizedBox(
                      height: compact ? 210 : 250,
                      child: Stack(
                        alignment: Alignment.bottomCenter,
                        children: [
                          const Positioned.fill(child: CustomPaint(painter: _CityIllustrationPainter())),
                          Positioned(
                            left: 0, right: 0, bottom: 0,
                            child: Container(
                              height: compact ? 82 : 96,
                              color: const Color(0xFF0E7C54),
                              alignment: Alignment.center,
                              child: const SizedBox(width: 34, height: 34, child: CircularProgressIndicator(strokeWidth: 3, valueColor: AlwaysStoppedAnimation<Color>(Colors.white))),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SwooshPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Path()..moveTo(0, size.height*0.65)..quadraticBezierTo(size.width*0.55, size.height*0.1, size.width, size.height*0.7);
    canvas.drawPath(p, Paint()..color=const Color(0xFF0E7C54)..style=PaintingStyle.stroke..strokeWidth=2.2..strokeCap=StrokeCap.round);
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _CityIllustrationPainter extends CustomPainter {
  const _CityIllustrationPainter();
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width; final h = size.height;
    final hill1 = Path()..moveTo(0,h*0.75)..quadraticBezierTo(w*0.25,h*0.55,w*0.55,h*0.72)..quadraticBezierTo(w*0.8,h*0.82,w,h*0.68)..lineTo(w,h)..lineTo(0,h)..close();
    canvas.drawPath(hill1, Paint()..color=const Color(0xFF9FD9C8));
    final hill2 = Path()..moveTo(0,h*0.86)..quadraticBezierTo(w*0.35,h*0.70,w*0.7,h*0.84)..quadraticBezierTo(w*0.88,h*0.9,w,h*0.82)..lineTo(w,h)..lineTo(0,h)..close();
    canvas.drawPath(hill2, Paint()..color=const Color(0xFF5FB89F));
    void rect(double x,double y,double rw,double rh,{double o=0.55}){ canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x,y,rw,rh), const Radius.circular(2)), Paint()..color=const Color(0xFF2E8F79).withValues(alpha:o)); }
    rect(w*0.05,h*0.45,w*0.08,h*0.35);
    rect(w*0.14,h*0.38,w*0.07,h*0.42,o:0.45);
    rect(w*0.22,h*0.48,w*0.1,h*0.32,o:0.5);
    rect(w*0.33,h*0.42,w*0.06,h*0.38,o:0.42);
    final win = Paint()..color=Colors.white.withValues(alpha:0.35);
    for(double x=w*0.065; x<w*0.12; x+=w*0.02){ for(double y=h*0.48; y<h*0.75; y+=h*0.05){ canvas.drawRect(Rect.fromLTWH(x,y,3,4), win); } }
    final trunkX=w*0.56;
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(trunkX,h*0.62,6,28), const Radius.circular(2)), Paint()..color=const Color(0xFF4E8D74));
    canvas.drawCircle(Offset(trunkX+3,h*0.58),16, Paint()..color=const Color(0xFF2F9B7D).withValues(alpha:0.75));
    canvas.drawCircle(Offset(trunkX-10,h*0.62),12, Paint()..color=const Color(0xFF3FAE8D).withValues(alpha:0.7));
    canvas.drawCircle(Offset(trunkX+14,h*0.63),12, Paint()..color=const Color(0xFF3FAE8D).withValues(alpha:0.7));
    final tx=w*0.78;
    final tower = Path()..moveTo(tx,h*0.78)..lineTo(tx+8,h*0.30)..lineTo(tx+18,h*0.18)..lineTo(tx+28,h*0.30)..lineTo(tx+36,h*0.78)..close();
    canvas.drawPath(tower, Paint()..color=const Color(0xFF2E8F79).withValues(alpha:0.65));
    canvas.drawRect(Rect.fromLTWH(tx+14,h*0.14,8,10), Paint()..color=const Color(0xFF2E8F79).withValues(alpha:0.65));
    canvas.drawCircle(Offset(tx+18,h*0.12),4, Paint()..color=const Color(0xFF2E8F79).withValues(alpha:0.65));
    final line = Paint()..color=Colors.white.withValues(alpha:0.25)..strokeWidth=1;
    canvas.drawLine(Offset(tx+10,h*0.36), Offset(tx+26,h*0.36), line);
    canvas.drawLine(Offset(tx+8,h*0.48), Offset(tx+28,h*0.48), line);
    canvas.drawLine(Offset(tx+6,h*0.60), Offset(tx+30,h*0.60), line);
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
