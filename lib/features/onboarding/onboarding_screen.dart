import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/router/app_router.dart';
import '../../core/widgets/payverify_logo.dart';
import '../../shared/providers/app_providers.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});
  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _index = 0;

  Future<void> _complete() async {
    await ref.read(onboardingSeenProvider.notifier).markSeen();
    if (mounted) context.go(AppRoutes.login);
  }

  Future<void> _next() async {
    if (_index == 2) { await _complete(); return; }
    await _pageController.nextPage(duration: const Duration(milliseconds: 320), curve: Curves.easeOutCubic);
  }

  @override
  void dispose() { _pageController.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.of(context).size.height < 760;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(statusBarColor: Color(0xFF087F68), statusBarIconBrightness: Brightness.light, statusBarBrightness: Brightness.dark),
      child: Scaffold(
        backgroundColor: const Color(0xFFF7F9FC),
        body: SafeArea(
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 12, 0),
              child: Row(children: [
                const PayVerifyLogo(iconSize: 28, showWordmark: false),
                const Spacer(),
                TextButton(onPressed: _complete, child: const Text('Skip', style: TextStyle(color: Color(0xFF667085), fontSize: 14, fontWeight: FontWeight.w500))),
              ]),
            ),
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (i) => setState(() => _index = i),
                children: [
                  _Slide1(compact: compact),
                  _SimpleSlide(compact: compact, title: 'Track Your Cashbook', description: 'Verified payments and cash sales are saved automatically into one clear daily cashbook.', icon: Icons.menu_book_rounded),
                  _SimpleSlide(compact: compact, title: 'Grow With Confidence', description: 'See business performance clearly and run your team with secure, role-based control.', icon: Icons.insights_rounded),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Row(mainAxisAlignment: MainAxisAlignment.center, children: List.generate(3, (i) {
                  final active = i == _index;
                  return AnimatedContainer(duration: const Duration(milliseconds: 220), margin: const EdgeInsets.symmetric(horizontal: 4), width: active ? 10 : 8, height: active ? 10 : 8, decoration: BoxDecoration(color: active ? const Color(0xFF087F68) : const Color(0xFFD0D5DD), shape: BoxShape.circle));
                })),
                const SizedBox(height: 18),
                SizedBox(width: double.infinity, height: 54, child: ElevatedButton(
                  onPressed: _next,
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF087F68), foregroundColor: Colors.white, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28))),
                  child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Text(_index == 2 ? 'Get Started' : 'Next', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                    const SizedBox(width: 8),
                    const Icon(Icons.arrow_forward_rounded, size: 20),
                  ]),
                )),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}

class _Slide1 extends StatelessWidget {
  const _Slide1({required this.compact});
  final bool compact;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(24, compact ? 8 : 16, 24, 0),
      child: Column(children: [
        Expanded(
          flex: 56,
          child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 420), child: const _Slide1Illustration())),
        ),
        Expanded(
          flex: 34,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.topCenter,
              child: SizedBox(
                width: 420,
                child: Column(mainAxisAlignment: MainAxisAlignment.start, children: [
                  const SizedBox(height: 8),
                  Text('Verify Every Payment', textAlign: TextAlign.center, style: TextStyle(fontSize: compact ? 30 : 36, height: 1.15, fontWeight: FontWeight.w800, color: const Color(0xFF101828), letterSpacing: -0.5)),
                  const SizedBox(height: 14),
                  const Text('Stop fake payment screenshots. Confirm genuine Telebirr, CBE Birr and bank transfers.', textAlign: TextAlign.center, style: TextStyle(fontSize: 15, height: 1.7, color: Color(0xFF667085))),
                ]),
              ),
            ),
          ),
        ),
      ]),
    );
  }
}

class _Slide1Illustration extends StatelessWidget {
  const _Slide1Illustration();
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      final w = c.maxWidth;
      final h = c.maxHeight.clamp(220.0, 360.0);
      return SizedBox(width: w, height: h, child: Stack(clipBehavior: Clip.none, children: [
        Positioned(left: 0, right: 0, top: h*0.08, bottom: h*0.05, child: Container(decoration: BoxDecoration(color: const Color(0xFFE8F7F2).withValues(alpha: 0.55), borderRadius: BorderRadius.circular(180)))),
        // phone
        Positioned(left: w*0.06, top: h*0.10, child: Transform.rotate(angle: -0.12, child: _PhoneCard(width: w*0.42, height: h*0.72))),
        // shield
        Positioned(left: w*0.36, top: h*0.18, child: Container(width: w*0.18, height: w*0.20, decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFFE8F7F2)), child: Center(child: SizedBox(width: w*0.13, height: w*0.15, child: const CustomPaint(painter: _MiniShieldPainter()))))),
        // woman
        Positioned(right: w*0.02, bottom: h*0.02, child: _BusinessWoman(width: w*0.36, height: h*0.78)),
      ]));
    });
  }
}

class _PhoneCard extends StatelessWidget {
  const _PhoneCard({required this.width, required this.height});
  final double width; final double height;
  @override
  Widget build(BuildContext context) {
    return Container(
      width: width, height: height,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(color: const Color(0xFFFDFEFE), borderRadius: BorderRadius.circular(28), border: Border.all(color: const Color(0xFFD7E7E1), width: 2), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha:0.08), blurRadius: 18, offset: const Offset(0,8))]),
      child: Container(
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Container(width: width*0.34, height: width*0.34, decoration: const BoxDecoration(color: Color(0xFF0CA789), shape: BoxShape.circle), child: const Icon(Icons.check_rounded, color: Colors.white, size: 34)),
          const SizedBox(height: 14),
          Container(height: 8, width: width*0.45, decoration: BoxDecoration(color: const Color(0xFFE8F0ED), borderRadius: BorderRadius.circular(99))),
          const SizedBox(height: 8),
          Container(height: 8, width: width*0.32, decoration: BoxDecoration(color: const Color(0xFFE8F0ED), borderRadius: BorderRadius.circular(99))),
        ]),
      ),
    );
  }
}

class _MiniShieldPainter extends CustomPainter {
  const _MiniShieldPainter();
  @override
  void paint(Canvas canvas, Size size) {
    final w=size.width,h=size.height;
    final shield = Path()..moveTo(w*0.5,h*0.06)..lineTo(w*0.12,h*0.22)..lineTo(w*0.12,h*0.56)..quadraticBezierTo(w*0.14,h*0.82,w*0.5,h*0.96)..quadraticBezierTo(w*0.86,h*0.82,w*0.88,h*0.56)..lineTo(w*0.88,h*0.22)..close();
    canvas.drawPath(shield, Paint()..color=const Color(0xFF087F68));
    final check = Path()..moveTo(w*0.34,h*0.48)..lineTo(w*0.46,h*0.60)..lineTo(w*0.68,h*0.36);
    canvas.drawPath(check, Paint()..color=Colors.white..style=PaintingStyle.stroke..strokeWidth=w*0.08..strokeCap=StrokeCap.round..strokeJoin=StrokeJoin.round);
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _BusinessWoman extends StatelessWidget {
  const _BusinessWoman({required this.width, required this.height});
  final double width; final double height;
  @override
  Widget build(BuildContext context) {
    return SizedBox(width: width, height: height, child: CustomPaint(painter: const _WomanPainter()));
  }
}

class _WomanPainter extends CustomPainter {
  const _WomanPainter();
  @override
  void paint(Canvas canvas, Size size) {
    final w=size.width,h=size.height;
    // hair
    canvas.drawOval(Rect.fromLTWH(w*0.28,h*0.04,w*0.44,h*0.28), Paint()..color=const Color(0xFF2B1E16));
    // face
    canvas.drawOval(Rect.fromLTWH(w*0.33,h*0.10,w*0.34,h*0.22), Paint()..color=const Color(0xFFB07A5A));
    // smile
    final smile = Path()..moveTo(w*0.43,h*0.25)..quadraticBezierTo(w*0.5,h*0.29,w*0.57,h*0.25);
    canvas.drawPath(smile, Paint()..color=const Color(0xFF6B3F2E)..style=PaintingStyle.stroke..strokeWidth=2..strokeCap=StrokeCap.round);
    // eyes
    canvas.drawCircle(Offset(w*0.44,h*0.20),2.2, Paint()..color=const Color(0xFF2B1E16));
    canvas.drawCircle(Offset(w*0.56,h*0.20),2.2, Paint()..color=const Color(0xFF2B1E16));
    // body/apron
    final apron = Path()..moveTo(w*0.24,h*0.38)..quadraticBezierTo(w*0.5,h*0.32,w*0.76,h*0.38)..lineTo(w*0.82,h*0.92)..quadraticBezierTo(w*0.5,h*0.98,w*0.18,h*0.92)..close();
    canvas.drawPath(apron, Paint()..color=const Color(0xFF1F6A57));
    // shirt
    final shirt = Path()..moveTo(w*0.30,h*0.38)..quadraticBezierTo(w*0.5,h*0.46,w*0.70,h*0.38)..lineTo(w*0.72,h*0.56)..quadraticBezierTo(w*0.5,h*0.60,w*0.28,h*0.56)..close();
    canvas.drawPath(shirt, Paint()..color=const Color(0xFFE07A5F));
    // arm holding phone
    final arm = Path()..moveTo(w*0.68,h*0.48)..quadraticBezierTo(w*0.90,h*0.54,w*0.82,h*0.72);
    canvas.drawPath(arm, Paint()..color=const Color(0xFFE07A5F)..style=PaintingStyle.stroke..strokeWidth=14..strokeCap=StrokeCap.round);
    // hand
    canvas.drawCircle(Offset(w*0.80,h*0.72),7, Paint()..color=const Color(0xFFB07A5A));
    // small phone
    final phone = RRect.fromRectAndRadius(Rect.fromLTWH(w*0.72,h*0.58,w*0.16,h*0.22), const Radius.circular(6));
    canvas.drawRRect(phone, Paint()..color=const Color(0xFF101828));
    canvas.drawRRect(phone.deflate(2), Paint()..color=const Color(0xFFE8F7F2));
    canvas.drawCircle(Offset(w*0.80,h*0.68),6, Paint()..color=const Color(0xFF0CA789));
    canvas.drawPath(Path()..moveTo(w*0.775,h*0.68)..lineTo(w*0.795,h*0.70)..lineTo(w*0.825,h*0.66), Paint()..color=Colors.white..style=PaintingStyle.stroke..strokeWidth=1.6..strokeCap=StrokeCap.round);
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _SimpleSlide extends StatelessWidget {
  const _SimpleSlide({required this.compact, required this.title, required this.description, required this.icon});
  final bool compact; final String title; final String description; final IconData icon;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(24, compact?8:16, 24, 0),
      child: Column(children: [
        Expanded(flex: 56, child: Center(child: Container(width: double.infinity, constraints: const BoxConstraints(maxWidth: 420), decoration: BoxDecoration(color: const Color(0xFFE8F7F2).withValues(alpha:0.6), borderRadius: BorderRadius.circular(24)), child: Center(child: Container(width: 120, height: 120, decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle), child: Icon(icon, size: 56, color: const Color(0xFF087F68))))))),
        Expanded(flex: 34, child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 420), child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.topCenter, child: SizedBox(width: 420, child: Column(children:[
          const SizedBox(height:8),
          Text(title, textAlign: TextAlign.center, style: TextStyle(fontSize: compact?30:36, height:1.15, fontWeight: FontWeight.w800, color: const Color(0xFF101828))),
          const SizedBox(height:14),
          Text(description, textAlign: TextAlign.center, style: const TextStyle(fontSize:15,height:1.7,color: Color(0xFF667085))),
        ]))))),
      ]),
    );
  }
}
