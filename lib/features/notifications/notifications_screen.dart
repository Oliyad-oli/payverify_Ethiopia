import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/app_colors.dart';
import '../../core/formatters/app_formatters.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/empty_state.dart';
import '../../domain/models/app_notification.dart';
import '../../domain/models/app_user.dart';
import '../../domain/models/user_role.dart';
import '../../shared/providers/notifications_provider.dart';

class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key, required this.user});
  final AppUser user;
  @override
  ConsumerState<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  String _filter = 'All';
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final user = widget.user;
    final all = ref.watch(notificationsProvider);
    final scoped = user.role == UserRole.owner ? all : all.where((n) => n.branchId == null || n.branchId == user.branchId).toList();
    final list = scoped.where((n) {
      if (_filter == 'Unread') return !n.read;
      if (_filter == 'Payments') return n.category == NotificationCategory.paymentReceived || n.category == NotificationCategory.paymentClaimed;
      if (_filter == 'Security') return n.category == NotificationCategory.security;
      return true;
    }).toList();
    final unread = scoped.where((n)=>!n.read).length;

    return ListView(padding: const EdgeInsets.all(16), children: [
      Row(children:[Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
        Text('Notifications', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: isDark ? Colors.white : AppColors.navy)),
        const SizedBox(height:4),
        const Text('Payment alerts, reconciliation updates, and security reminders.', style: TextStyle(fontSize:13, color: AppColors.textSecondary)),
      ])), if (unread>0) TextButton(onPressed: ()=>ref.read(notificationsProvider.notifier).markAllRead(), child: const Text('Mark all read'))]),
      const SizedBox(height: 12),
      SingleChildScrollView(scrollDirection: Axis.horizontal, child: Row(children:[for (final f in const ['All','Unread','Payments','Security']) Padding(padding: const EdgeInsets.only(right:8), child: ChoiceChip(label: Text(f), selected:_filter==f, onSelected:(_)=>setState(()=>_filter=f), selectedColor: AppColors.primary, labelStyle: TextStyle(color:_filter==f?Colors.white:AppColors.textSecondary, fontWeight: FontWeight.w600)))])),
      const SizedBox(height: 12),
      if (list.isEmpty) const AppCard(padding: EdgeInsets.all(8), child: EmptyState(icon: Icons.notifications_none_outlined, title: 'No notifications', message: 'You are all caught up.'))
      else ...list.map((n)=>Padding(padding: const EdgeInsets.only(bottom:10), child: InkWell(onTap: ()=>ref.read(notificationsProvider.notifier).markRead(n.id), borderRadius: BorderRadius.circular(16), child: AppCard(padding: const EdgeInsets.all(14), color: n.read ? null : (isDark ? AppColors.darkSurface : const Color(0xFFF3FBF8)), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children:[
        Container(width:40,height:40,decoration: BoxDecoration(color: _color(n.category).withValues(alpha:0.12), borderRadius: BorderRadius.circular(12)), child: Icon(_icon(n.category), color: _color(n.category), size:20)),
        const SizedBox(width:12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
          Row(children:[Expanded(child: Text(n.title, style: TextStyle(fontSize:14,fontWeight: FontWeight.w700, color: isDark?Colors.white:AppColors.navy))), if(!n.read) Container(width:8,height:8,decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle))]),
          const SizedBox(height:4),
          Text(n.message, style: const TextStyle(fontSize:12, color: AppColors.textSecondary, height:1.4)),
          const SizedBox(height:6),
          Text(AppFormatters.relativeTime(n.createdAt), style: const TextStyle(fontSize:11, color: AppColors.textSecondary)),
        ])),
      ]))))),
    ]);
  }

  IconData _icon(NotificationCategory c) {
    switch (c) { case NotificationCategory.paymentReceived: return Icons.bolt_rounded; case NotificationCategory.paymentClaimed: return Icons.check_circle_outline; case NotificationCategory.reconciliation: return Icons.scale_outlined; case NotificationCategory.branchActivity: return Icons.store_outlined; case NotificationCategory.security: return Icons.shield_outlined; case NotificationCategory.subscription: return Icons.credit_card_outlined; }
  }
  Color _color(NotificationCategory c) {
    switch (c) { case NotificationCategory.paymentReceived: return AppColors.primary; case NotificationCategory.paymentClaimed: return AppColors.success; case NotificationCategory.reconciliation: return AppColors.info; case NotificationCategory.branchActivity: return AppColors.primaryDark; case NotificationCategory.security: return AppColors.warning; case NotificationCategory.subscription: return AppColors.textSecondary; }
  }
}
