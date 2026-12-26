import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/router/app_router.dart';
import '../../app/theme/app_colors.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/brand_mark.dart';
import '../../shared/providers/app_providers.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _index = 0;

  static const _slides = <_OnboardingSlide>[
    _OnboardingSlide(
      title: 'Verify Every Payment',
      description: 'Stop fake payment screenshots. Confirm genuine Telebirr, CBE Birr and bank transfers.',
      icon: Icons.verified_user_outlined,
      previewTitle: 'Incoming transfer confirmed',
      rows: [
        _PreviewRow(
          label: 'Telebirr · Abebe K.',
          amount: '750.00 ETB',
          status: 'Verified',
        ),
        _PreviewRow(
          label: 'CBE Birr · Hanna T.',
          amount: '1,200.00 ETB',
          status: 'Claimed',
        ),
        _PreviewRow(
          label: 'Awash Bank · Bereket S.',
          amount: '1,850.00 ETB',
          status: 'Verified',
        ),
      ],
    ),
    _OnboardingSlide(
      title: 'Your Business, Under Control',
      description: 'Monitor incoming payments, manage your cashbook and track every transaction.',
      icon: Icons.menu_book_outlined,
      previewTitle: 'Automatic daily cashbook',
      rows: [
        _PreviewRow(
          label: 'Verified transfers',
          amount: '18,450.00 ETB',
          status: 'Auto',
        ),
        _PreviewRow(
          label: 'Manual cash sales',
          amount: '4,200.00 ETB',
          status: 'Cash',
        ),
        _PreviewRow(
          label: 'End-of-day variance',
          amount: '0.00 ETB',
          status: 'Matched',
        ),
      ],
    ),
    _OnboardingSlide(
      title: 'Complete Business Confidence',
      description: 'Give your team the right access while keeping your financial information private.',
      icon: Icons.lock_outline_rounded,
      previewTitle: 'Strict role-based privacy',
      rows: [
        _PreviewRow(
          label: 'Owner account balance',
          amount: 'Hidden on cashier view',
          status: 'Private',
        ),
        _PreviewRow(
          label: 'Approved SMS senders',
          amount: '6 payment channels',
          status: 'Locked',
        ),
        _PreviewRow(
          label: 'Single-claim protection',
          amount: 'Zero duplicate claims',
          status: 'Atomic',
        ),
      ],
    ),
  ];

  bool get _isLast => _index == _slides.length - 1;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _completeToLogin() async {
    await ref.read(onboardingSeenProvider.notifier).markSeen();
    if (mounted) context.go(AppRoutes.login);
  }

  Future<void> _next() async {
    if (_isLast) {
      await _completeToLogin();
      return;
    }
    await _pageController.nextPage(
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? AppColors.darkBackground : AppColors.background;

    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 12, 0),
              child: Row(
                children: [
                  const BrandMark(size: 34),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'PayVerify Ethiopia',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: isDark ? Colors.white : AppColors.navy,
                        letterSpacing: -0.2,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: _completeToLogin,
                    child: Text(
                      'Skip',
                      style: TextStyle(
                        color: isDark
                            ? AppColors.darkTextSecondary
                            : AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _slides.length,
                onPageChanged: (i) => setState(() => _index = i),
                itemBuilder: (context, index) {
                  final slide = _slides[index];
                  return SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 980),
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final wide = constraints.maxWidth >= 760;
                            final visual = _VisualPanel(
                              slide: slide,
                              index: index,
                              total: _slides.length,
                            );
                            final copy = _CopyPanel(
                              slide: slide,
                              index: index,
                              total: _slides.length,
                              isLast: _isLast,
                              onNext: _next,
                              onSignIn: _completeToLogin,
                              onDotTap: (i) => _pageController.animateToPage(
                                i,
                                duration: const Duration(milliseconds: 320),
                                curve: Curves.easeOutCubic,
                              ),
                            );
                            if (wide) {
                              return Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Expanded(child: visual),
                                  const SizedBox(width: 28),
                                  Expanded(child: copy),
                                ],
                              );
                            }
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                visual,
                                const SizedBox(height: 24),
                                copy,
                              ],
                            );
                          },
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VisualPanel extends StatelessWidget {
  const _VisualPanel({
    required this.slide,
    required this.index,
    required this.total,
  });
  final _OnboardingSlide slide;
  final int index;
  final int total;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      key: ValueKey(index),
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, (1 - value) * 10),
            child: child,
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF087F68), Color(0xFF0A6A57)],
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF087F68).withValues(alpha: 0.18),
              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(slide.icon, color: Colors.white, size: 24),
                ),
                const Spacer(),
                Text(
                  '${index + 1} of $total',
                  style: TextStyle(
                    color: const Color(0xFFCCF2E8).withValues(alpha: 0.95),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.10),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    slide.previewTitle,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primaryDark,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...slide.rows.asMap().entries.map((entry) {
                    final row = entry.value;
                    final isLast = entry.key == slide.rows.length - 1;
                    return Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        border: isLast
                            ? null
                            : const Border(
                                bottom: BorderSide(color: AppColors.border),
                              ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.check_circle,
                            size: 18,
                            color: AppColors.success,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              row.label,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: AppColors.navy,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                row.amount,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.navy,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                row.status,
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primaryDark,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Sample preview data · 14-day free trial · Zero setup fee',
              style: TextStyle(
                fontSize: 11,
                color: const Color(0xFFCCF2E8).withValues(alpha: 0.9),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CopyPanel extends StatelessWidget {
  const _CopyPanel({
    required this.slide,
    required this.index,
    required this.total,
    required this.isLast,
    required this.onNext,
    required this.onSignIn,
    required this.onDotTap,
  });

  final _OnboardingSlide slide;
  final int index;
  final int total;
  final bool isLast;
  final VoidCallback onNext;
  final VoidCallback onSignIn;
  final ValueChanged<int> onDotTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return TweenAnimationBuilder<double>(
      key: ValueKey('copy-$index'),
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, (1 - value) * 8),
            child: child,
          ),
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            slide.title,
            style: TextStyle(
              fontSize: 34,
              fontWeight: FontWeight.w800,
              height: 1.15,
              letterSpacing: -0.5,
              color: isDark ? Colors.white : AppColors.navy,
            ),
          ),
          const SizedBox(height: 16),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Text(
              slide.description,
              style: TextStyle(
                fontSize: 16,
                height: 1.6,
                color: isDark
                    ? AppColors.darkTextSecondary
                    : AppColors.textSecondary,
              ),
            ),
          ),
          const SizedBox(height: 28),
          Row(
            children: List.generate(total, (i) {
              final active = i == index;
              return GestureDetector(
                onTap: () => onDotTap(i),
                behavior: HitTestBehavior.opaque,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOut,
                  margin: const EdgeInsets.only(right: 8),
                  height: 8,
                  width: active ? 32 : 8,
                  decoration: BoxDecoration(
                    color: active
                        ? AppColors.primaryDark
                        : (isDark
                              ? const Color(0xFF344054)
                              : const Color(0xFFD0D5DD)),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 28),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SizedBox(
                width: 180,
                child: AppButton(
                  label: isLast ? 'Get Started' : 'Next',
                  onPressed: onNext,
                  trailingIcon: Icons.arrow_forward_rounded,
                  expand: true,
                ),
              ),
              SizedBox(
                width: 140,
                child: AppButton(
                  label: 'Sign In',
                  onPressed: onSignIn,
                  variant: AppButtonVariant.outline,
                  expand: true,
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Text(
              'Verify payments instantly. Protect your business. Manage every transaction with confidence. PayVerify verifies confirmations — it never transfers or holds customer money.',
              style: TextStyle(
                fontSize: 12,
                height: 1.6,
                color: isDark
                    ? AppColors.darkTextSecondary
                    : AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OnboardingSlide {
  const _OnboardingSlide({
    required this.title,
    required this.description,
    required this.icon,
    required this.previewTitle,
    required this.rows,
  });

  final String title;
  final String description;
  final IconData icon;
  final String previewTitle;
  final List<_PreviewRow> rows;
}

class _PreviewRow {
  const _PreviewRow({
    required this.label,
    required this.amount,
    required this.status,
  });
  final String label;
  final String amount;
  final String status;
}
