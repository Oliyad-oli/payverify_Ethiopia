import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/router/app_router.dart';
import '../../app/theme/app_colors.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/brand_mark.dart';
import '../../core/widgets/status_badge.dart';
import '../../domain/models/user_role.dart';
import '../../shared/providers/auth_provider.dart';
import '../../shared/providers/notifications_provider.dart';
import '../notifications/notifications_screen.dart';
import '../dashboard/dashboard_screen.dart';
import '../payments/payments_screen.dart';
import '../cashier/cashier_home_screen.dart';
import '../cashbook/cashbook_screen.dart';
import '../reports/reports_screen.dart';
import '../receipts/receipts_screen.dart';
import '../settings/more_screen.dart';
import '../security/security_settings_screen.dart';

class ShellTab {
  const ShellTab(this.id, this.label, this.icon, this.moduleLabel);
  final String id;
  final String label;
  final IconData icon;
  final String moduleLabel;
}

class RoleShellScreen extends ConsumerStatefulWidget {
  const RoleShellScreen({super.key});

  @override
  ConsumerState<RoleShellScreen> createState() => _RoleShellScreenState();
}

class _RoleShellScreenState extends ConsumerState<RoleShellScreen> {
  int _index = 0;

  List<ShellTab> _tabsFor(UserRole role) {
    switch (role) {
      case UserRole.owner:
      case UserRole.manager:
        return const [
          ShellTab('dashboard', 'Home', Icons.home_outlined, 'Module 4'),
          ShellTab('payments', 'Payments', Icons.payments_outlined, 'Module 5'),
          ShellTab(
            'cashbook',
            'Cashbook',
            Icons.menu_book_outlined,
            'Module 7',
          ),
          ShellTab('reports', 'Reports', Icons.bar_chart_outlined, 'Module 10'),
          ShellTab('more', 'More', Icons.grid_view_outlined, 'More'),
        ];
      case UserRole.cashier:
        return const [
          ShellTab(
            'payments',
            'Payments',
            Icons.payments_outlined,
            'Module 5/6',
          ),
          ShellTab(
            'receipts',
            'Receipts',
            Icons.receipt_long_outlined,
            'Module 9',
          ),
          ShellTab('security', 'Security', Icons.shield_outlined, 'Module 15'),
          ShellTab(
            'settings',
            'Settings',
            Icons.settings_outlined,
            'Module 15',
          ),
        ];
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider);
    if (user == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) context.go(AppRoutes.login);
      });
      return const Scaffold(body: SizedBox.shrink());
    }

    final tabs = _tabsFor(user.role);
    if (_index >= tabs.length) _index = 0;
    final tab = tabs[_index];
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final unread = ref
        .watch(notificationsProvider)
        .where((n) => !n.read)
        .length;

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          tab.label,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: isDark ? Colors.white : AppColors.navy,
            letterSpacing: -0.2,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                IconButton(
                  tooltip: 'Notifications',
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => Scaffold(
                        appBar: AppBar(title: const Text('Notifications')),
                        body: NotificationsScreen(user: user),
                      ),
                    ),
                  ),
                  icon: Icon(
                    Icons.notifications_none_rounded,
                    color: isDark ? Colors.white : AppColors.navy,
                  ),
                ),
                if (unread > 0)
                  Positioned(
                    right: 6,
                    top: 6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.error,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: isDark ? AppColors.darkSurface : Colors.white,
                          width: 1.5,
                        ),
                      ),
                      constraints: const BoxConstraints(minWidth: 18),
                      child: Text(
                        '$unread',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
      drawer: _AppDrawer(
        userName: user.name,
        role: user.role,
        email: user.email,
        branchName: user.branchName,
        businessName: 'Selam Pharmacy',
        onLogout: () {
          Navigator.of(context).pop();
          ref.read(authProvider.notifier).signOut();
          context.go(AppRoutes.login);
        },
      ),
      body: tab.id == 'dashboard'
          ? DashboardScreen(
              user: user,
              onNavigate: (id) {
                final i = tabs.indexWhere((t) => t.id == id);
                if (i != -1) setState(() => _index = i);
              },
            )
          : tab.id == 'payments'
          ? (user.role == UserRole.cashier
                ? CashierHomeScreen(user: user)
                : PaymentsScreen(user: user))
          : tab.id == 'cashbook'
          ? CashbookScreen(user: user)
          : tab.id == 'reports'
          ? ReportsScreen(user: user)
          : tab.id == 'receipts'
          ? ReceiptsScreen(user: user)
          : tab.id == 'more'
          ? MoreScreen(user: user)
          : (tab.id == 'security' || tab.id == 'settings')
          ? const SecuritySettingsScreen()
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _RoleBanner(name: user.name, role: user.role),
                const SizedBox(height: 16),
                AppCard(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: isDark
                                  ? AppColors.primaryDark.withValues(
                                      alpha: 0.18,
                                    )
                                  : AppColors.primaryLight,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(tab.icon, color: AppColors.primaryDark),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  tab.label,
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                    color: isDark
                                        ? Colors.white
                                        : AppColors.navy,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${tab.moduleLabel} will be implemented next.',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'This is a role-appropriate shell. Navigation and logout are functional; module content will be added in the scheduled modules.',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                if (tab.id == 'more') _MoreMenu(role: user.role),
                if (tab.id != 'more') _PlaceholderList(tab: tab),
              ],
            ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          for (final t in tabs)
            NavigationDestination(icon: Icon(t.icon), label: t.label),
        ],
      ),
    );
  }
}

class _RoleBanner extends StatelessWidget {
  const _RoleBanner({required this.name, required this.role});
  final String name;
  final UserRole role;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          const BrandMark(size: 44),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Welcome, $name',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: isDark ? Colors.white : AppColors.navy,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Selam Pharmacy · Mock Phase A session',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          StatusBadge(
            label: role.label.toUpperCase(),
            type: role == UserRole.cashier
                ? StatusBadgeType.info
                : StatusBadgeType.verified,
            icon: role == UserRole.cashier
                ? Icons.point_of_sale_outlined
                : Icons.verified_user_outlined,
          ),
        ],
      ),
    );
  }
}

class _AppDrawer extends StatelessWidget {
  const _AppDrawer({
    required this.userName,
    required this.role,
    required this.email,
    required this.branchName,
    required this.businessName,
    required this.onLogout,
  });
  final String userName;
  final UserRole role;
  final String email;
  final String branchName;
  final String businessName;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Drawer(
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              color: isDark ? AppColors.darkSurface : AppColors.primaryLight,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const BrandMark(size: 42),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          businessName,
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                            color: isDark ? Colors.white : AppColors.navy,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    userName,
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                      color: isDark ? Colors.white : AppColors.navy,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    email,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      StatusBadge(
                        label: role.label,
                        type: StatusBadgeType.info,
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.store_outlined,
                              size: 14,
                              color: AppColors.primaryDark,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              branchName,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primaryDark,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Active branch: $branchName',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.logout_rounded, color: AppColors.error),
              title: const Text(
                'Log out',
                style: TextStyle(
                  color: AppColors.error,
                  fontWeight: FontWeight.w600,
                ),
              ),
              onTap: onLogout,
            ),
            const Spacer(),
            const Padding(
              padding: EdgeInsets.all(20),
              child: Text(
                'PayVerify Ethiopia · Phase A mock frontend',
                style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MoreMenu extends StatelessWidget {
  const _MoreMenu({required this.role});
  final UserRole role;

  @override
  Widget build(BuildContext context) {
    final items = <(String, String, IconData)>[
      ('Reconciliation', 'Module 8', Icons.fact_check_outlined),
      ('Receipts', 'Module 9', Icons.receipt_long_outlined),
      ('Reports', 'Module 10', Icons.bar_chart_rounded),
      ('Notifications', 'Module 13', Icons.notifications_outlined),
      ('Security', 'Module 15', Icons.shield_outlined),
      ('Settings', 'Module 15', Icons.settings_outlined),
    ];
    if (role == UserRole.owner) {
      items.insert(3, (
        'Branches',
        'Module 11',
        Icons.store_mall_directory_outlined,
      ));
      items.insert(4, ('Staff', 'Module 12', Icons.group_outlined));
      items.insert(6, (
        'Subscription',
        'Module 14',
        Icons.workspace_premium_outlined,
      ));
    }
    if (role == UserRole.manager) {
      items.insert(3, (
        'Staff (view-limited)',
        'Module 12',
        Icons.group_outlined,
      ));
    }

    return AppCard(
      padding: const EdgeInsets.all(8),
      child: Column(
        children: [
          for (final item in items)
            ListTile(
              leading: Icon(item.$3, color: AppColors.primaryDark),
              title: Text(
                item.$1,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
              subtitle: Text(
                item.$2,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
              trailing: const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.textSecondary,
              ),
              onTap: () {},
            ),
        ],
      ),
    );
  }
}

class _PlaceholderList extends StatelessWidget {
  const _PlaceholderList({required this.tab});
  final ShellTab tab;

  @override
  Widget build(BuildContext context) {
    final titles = switch (tab.id) {
      'dashboard' => const [
        'Today\'s summary',
        'Recent activity',
        'Quick actions',
      ],
      'payments' => const [
        'Incoming verified payments',
        'Search & filters',
        'Claim workflow',
      ],
      'cashbook' => const [
        'Verified transfers',
        'Manual cash sales',
        'Daily totals',
      ],
      'receipts' => const ['Receipt history', 'Receipt details', 'Print/share'],
      'security' => const [
        'Security overview',
        'Approved senders',
        'Session info',
      ],
      'settings' => const ['Profile', 'Language & theme', 'Help & support'],
      _ => const ['Coming soon'],
    };
    return Column(
      children: [
        for (final t in titles)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: AppCard(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      t,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const StatusBadge(
                    label: 'Planned',
                    type: StatusBadgeType.info,
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
