import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/brand_mark.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/error_state.dart';
import '../../core/widgets/loading_view.dart';
import '../../core/widgets/provider_avatar.dart';
import '../../core/widgets/status_badge.dart';

/// Temporary Module 0 verification screen.
/// Demonstrates the PayVerify design system and foundational widgets.
/// Replaced by the real Splash/Onboarding flow in Module 1.
class FoundationScreen extends StatefulWidget {
  const FoundationScreen({super.key});

  @override
  State<FoundationScreen> createState() => _FoundationScreenState();
}

class _FoundationScreenState extends State<FoundationScreen> {
  bool _loadingDemo = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(
        title: const Text('PayVerify Foundation'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(
              child: Text(
                'Module 0',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isDark
                      ? AppColors.darkTextSecondary
                      : AppColors.textSecondary,
                ),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AppCard(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                const BrandMark(size: 56, showShadow: true),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppConstants.appName,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: isDark ? Colors.white : AppColors.navy,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        AppConstants.tagline,
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          StatusBadge(
                            label: 'Verified',
                            type: StatusBadgeType.verified,
                            icon: Icons.verified_outlined,
                          ),
                          StatusBadge(
                            label: 'Unclaimed',
                            type: StatusBadgeType.unclaimed,
                            icon: Icons.schedule,
                          ),
                          StatusBadge(
                            label: 'Claimed',
                            type: StatusBadgeType.claimed,
                            icon: Icons.check_circle_outline,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _SectionTitle(title: 'Buttons'),
          const SizedBox(height: 10),
          AppCard(
            child: Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                AppButton(
                  label: 'Primary',
                  onPressed: () {},
                  icon: Icons.shield_outlined,
                ),
                AppButton(
                  label: 'Outline',
                  onPressed: () {},
                  variant: AppButtonVariant.outline,
                ),
                AppButton(
                  label: 'Soft',
                  onPressed: () {},
                  variant: AppButtonVariant.soft,
                ),
                AppButton(
                  label: 'Danger',
                  onPressed: () {},
                  variant: AppButtonVariant.danger,
                ),
                AppButton(
                  label: _loadingDemo ? 'Loading' : 'Loading demo',
                  onPressed: () async {
                    setState(() => _loadingDemo = true);
                    await Future<void>.delayed(
                      const Duration(milliseconds: 1200),
                    );
                    if (mounted) setState(() => _loadingDemo = false);
                  },
                  isLoading: _loadingDemo,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _SectionTitle(title: 'Text field'),
          const SizedBox(height: 10),
          const AppCard(
            child: Column(
              children: [
                AppTextField(
                  label: 'Business email',
                  hint: 'owner@business.et',
                  prefixIcon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                ),
                SizedBox(height: 14),
                AppTextField(
                  label: 'Password',
                  hint: 'Enter password',
                  prefixIcon: Icons.lock_outline,
                  obscureText: true,
                  enablePasswordToggle: true,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _SectionTitle(title: 'Payment providers'),
          const SizedBox(height: 10),
          AppCard(
            child: Wrap(
              spacing: 14,
              runSpacing: 14,
              children: const [
                _ProviderTile(name: 'Telebirr'),
                _ProviderTile(name: 'CBE Birr'),
                _ProviderTile(name: 'CBE'),
                _ProviderTile(name: 'Awash Bank'),
                _ProviderTile(name: 'Dashen Bank'),
                _ProviderTile(name: 'Bank of Abyssinia'),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _SectionTitle(title: 'States'),
          const SizedBox(height: 10),
          const AppCard(
            padding: EdgeInsets.zero,
            child: SizedBox(
              height: 140,
              child: LoadingView(message: 'Loading payments...'),
            ),
          ),
          const SizedBox(height: 10),
          AppCard(
            padding: EdgeInsets.zero,
            child: EmptyState(
              icon: Icons.inbox_outlined,
              title: 'No payments yet',
              message:
                  'Verified incoming payments will appear here in real time.',
              actionLabel: 'Refresh',
              onAction: () {},
            ),
          ),
          const SizedBox(height: 10),
          AppCard(
            padding: EdgeInsets.zero,
            child: ErrorState(
              message: 'We could not load this section. Check your connection and try again.',
              onRetry: () {},
            ),
          ),
          const SizedBox(height: 24),
          const Center(
            child: Text(
              'Foundation ready. Module 1 will replace this screen with Splash & Onboarding.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});
  final String title;
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Text(
      title,
      style: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        color: isDark ? Colors.white : AppColors.navy,
      ),
    );
  }
}

class _ProviderTile extends StatelessWidget {
  const _ProviderTile({required this.name});
  final String name;
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SizedBox(
      width: 88,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ProviderAvatar(provider: name, size: 44),
          const SizedBox(height: 8),
          Text(
            name,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: isDark
                  ? AppColors.darkTextSecondary
                  : AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
