import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/router/app_router.dart';
import '../../app/theme/app_colors.dart';
import '../../core/widgets/app_card.dart';
import '../../data/mock/mock_dashboard_data.dart';
import '../../domain/models/app_user.dart';
import '../../shared/providers/auth_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key, required this.user});
  final AppUser user;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final biz = MockDashboardData.business;
    return ListView(padding: const EdgeInsets.all(16), children: [
      Center(child: CircleAvatar(radius: 38, backgroundColor: AppColors.primaryLight, child: Text(user.name.isNotEmpty ? user.name[0].toUpperCase() : 'U', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: AppColors.primaryDark)))),
      const SizedBox(height: 12),
      Center(child: Text(user.name, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: isDark ? Colors.white : AppColors.navy))),
      const SizedBox(height: 4),
      Center(child: Text('${user.role.label} · ${user.branchName}', style: const TextStyle(fontSize: 13, color: AppColors.textSecondary))),
      const SizedBox(height: 16),
      AppCard(padding: const EdgeInsets.all(16), child: Column(children:[
        _row('Business', biz.name), const Divider(height:20),
        _row('Phone', user.phone), const Divider(height:20),
        _row('Email', user.email), const Divider(height:20),
        _row('City', biz.city), const Divider(height:20),
        _row('Plan', biz.activePlan),
      ])),
      const SizedBox(height: 16),
      OutlinedButton.icon(onPressed: () { ref.read(authProvider.notifier).signOut(); context.go(AppRoutes.login); }, icon: const Icon(Icons.logout_rounded), label: const Text('Log out')),
    ]);
  }
  Widget _row(String k, String v) => Row(children:[SizedBox(width:90, child: Text(k, style: const TextStyle(fontSize:12,color: AppColors.textSecondary))), Expanded(child: Text(v, style: const TextStyle(fontSize:13,fontWeight: FontWeight.w600)))]);
}
