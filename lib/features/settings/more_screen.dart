import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/router/app_router.dart';
import '../../app/theme/app_colors.dart';
import '../../core/widgets/app_card.dart';
import '../../data/mock/mock_dashboard_data.dart';
import '../../domain/models/app_user.dart';
import '../../shared/providers/auth_provider.dart';
import '../receipts/receipts_screen.dart';
import '../staff/management_screen.dart';
import '../notifications/notifications_screen.dart';
import '../security/security_settings_screen.dart';
import '../subscriptions/subscriptions_screen.dart';
import 'profile_screen.dart';

class MoreScreen extends ConsumerWidget {
  const MoreScreen({super.key, required this.user});
  final AppUser user;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final biz = MockDashboardData.business;
    final branchLabel = user.branchName;
    final plan =
        '${biz.activePlan[0].toUpperCase()}${biz.activePlan.substring(1)} plan';

    void open(String title, Widget child) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => Scaffold(
            appBar: AppBar(title: Text(title)),
            body: child,
          ),
        ),
      );
    }

    void comingSoon(String title) {
      showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(title),
          content: const Text(
            'This section will be available in an upcoming update.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('OK'),
            ),
          ],
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'More',
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w800,
            color: isDark ? Colors.white : AppColors.navy,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Settings, tools, and account controls.',
          style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 16),
        _Section(
          title: 'Business & Branch',
          children: [
            _Tile(
              icon: Icons.storefront_outlined,
              title: 'Business & Branch Info',
              subtitle: biz.name,
              badge: branchLabel,
              onTap: () => open('Profile', ProfileScreen(user: user)),
            ),
            _Tile(
              icon: Icons.groups_outlined,
              title: 'Staff Management',
              subtitle: 'Manage team members and roles',
              onTap: () =>
                  open('Staff & Branches', ManagementScreen(user: user)),
            ),
          ],
        ),
        const SizedBox(height: 14),
        _Section(
          title: 'Operations',
          children: [
            _Tile(
              icon: Icons.receipt_long_outlined,
              title: 'Receipts',
              subtitle: 'View and share receipt proofs',
              onTap: () => open('Receipts', ReceiptsScreen(user: user)),
            ),
            _Tile(
              icon: Icons.notifications_outlined,
              title: 'Notifications',
              subtitle: 'Alerts, claims, and reminders',
              onTap: () =>
                  open('Notifications', NotificationsScreen(user: user)),
            ),
          ],
        ),
        const SizedBox(height: 14),
        _Section(
          title: 'Account & Preferences',
          children: [
            _Tile(
              icon: Icons.credit_card_outlined,
              title: 'Subscription Plan',
              subtitle: 'Trial and plan controls',
              badge: plan,
              onTap: () => open('Subscription', const SubscriptionsScreen()),
            ),
            _Tile(
              icon: Icons.shield_outlined,
              title: 'Security',
              subtitle: 'Privacy, trust, and safeguards',
              onTap: () =>
                  open('Security & Settings', const SecuritySettingsScreen()),
            ),
            _Tile(
              icon: Icons.language_outlined,
              title: 'Language & Theme',
              subtitle: 'English · Light/Dark system',
              onTap: () => comingSoon('Language & Theme'),
            ),
            _Tile(
              icon: Icons.help_outline_rounded,
              title: 'Help & Support',
              subtitle: 'FAQs and contact support',
              onTap: () => comingSoon('Help & Support'),
            ),
          ],
        ),
        const SizedBox(height: 18),
        SizedBox(
          width: double.infinity,
          height: 52,
          child: OutlinedButton.icon(
            onPressed: () {
              ref.read(authProvider.notifier).signOut();
              context.go(AppRoutes.login);
            },
            icon: const Icon(Icons.logout_rounded, color: AppColors.error),
            label: const Text(
              'Log out',
              style: TextStyle(
                color: AppColors.error,
                fontWeight: FontWeight.w700,
              ),
            ),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: Color(0xFFFECDCA)),
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});
  final String title;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            title,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: isDark ? Colors.white : AppColors.navy,
            ),
          ),
        ),
        AppCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              for (int i = 0; i < children.length; i++) ...[
                children[i],
                if (i != children.length - 1)
                  const Divider(height: 1, indent: 68),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.badge,
  });
  final IconData icon;
  final String title;
  final String subtitle;
  final String? badge;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.primaryDark.withValues(alpha: 0.18)
                    : AppColors.primaryLight,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: AppColors.primaryDark, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: isDark ? Colors.white : AppColors.navy,
                          ),
                        ),
                      ),
                      if (badge != null)
                        Container(
                          margin: const EdgeInsets.only(left: 8),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primaryLight,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            badge!,
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primaryDark,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}
