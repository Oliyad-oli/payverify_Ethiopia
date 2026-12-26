import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/router/app_router.dart';
import '../../app/theme/app_colors.dart';
import '../../core/widgets/app_card.dart';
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
    Widget tile(IconData icon, String title, String subtitle, VoidCallback onTap) => InkWell(onTap:onTap, child: Padding(padding: const EdgeInsets.symmetric(horizontal:16, vertical:14), child: Row(children:[Container(width:42,height:42,decoration: BoxDecoration(color: AppColors.primaryLight,borderRadius: BorderRadius.circular(12)),child: Icon(icon,color: AppColors.primaryDark)), const SizedBox(width:12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[Text(title, style: TextStyle(fontSize:14,fontWeight: FontWeight.w700,color: isDark?Colors.white:AppColors.navy)), const SizedBox(height:2), Text(subtitle, style: const TextStyle(fontSize:12,color: AppColors.textSecondary))])), const Icon(Icons.chevron_right_rounded,color: AppColors.textSecondary)])));
    return ListView(padding: const EdgeInsets.all(16), children: [
      Text('More', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: isDark ? Colors.white : AppColors.navy)),
      const SizedBox(height: 4),
      Text('${user.name} · ${user.role.label}', style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
      const SizedBox(height: 16),
      AppCard(padding: EdgeInsets.zero, child: Column(children:[
        tile(Icons.person_outline_rounded,'Profile','Your account and business info', ()=>Navigator.of(context).push(MaterialPageRoute(builder: (_)=>Scaffold(appBar: AppBar(title: const Text('Profile')), body: ProfileScreen(user:user))))),
        const Divider(height:1),
        tile(Icons.notifications_outlined,'Notifications','Alerts, claims, and security reminders', ()=>Navigator.of(context).push(MaterialPageRoute(builder: (_)=>Scaffold(appBar: AppBar(title: const Text('Notifications')), body: NotificationsScreen(user:user))))),
        const Divider(height:1),
        tile(Icons.receipt_long_outlined,'Receipts','View and share receipt proofs', ()=>Navigator.of(context).push(MaterialPageRoute(builder: (_)=>Scaffold(appBar: AppBar(title: const Text('Receipts')), body: ReceiptsScreen(user:user))))),
        const Divider(height:1),
        tile(Icons.groups_outlined,'Staff & Branches','Manage team and branch locations', ()=>Navigator.of(context).push(MaterialPageRoute(builder: (_)=>Scaffold(appBar: AppBar(title: const Text('Staff & Branches')), body: ManagementScreen(user:user))))),
        const Divider(height:1),
        tile(Icons.credit_card_outlined,'Subscription & Plans','Manage plan and trial checklist', ()=>Navigator.of(context).push(MaterialPageRoute(builder: (_)=>Scaffold(appBar: AppBar(title: const Text('Subscription')), body: const SubscriptionsScreen())))),
        const Divider(height:1),
        tile(Icons.shield_outlined,'Security & Settings','Privacy, trust, and app preferences', ()=>Navigator.of(context).push(MaterialPageRoute(builder: (_)=>Scaffold(appBar: AppBar(title: const Text('Security & Settings')), body: const SecuritySettingsScreen())))),
        const Divider(height:1),
        tile(Icons.logout_rounded,'Logout','Sign out of this device', (){ ref.read(authProvider.notifier).signOut(); context.go(AppRoutes.login); }),
      ])),
    ]);
  }
}
