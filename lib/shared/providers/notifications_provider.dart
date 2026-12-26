import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/app_notification.dart';

class NotificationsNotifier extends Notifier<List<AppNotification>> {
  @override
  List<AppNotification> build() {
    final now = DateTime.now();
    return [
      AppNotification(id:'n1', category: NotificationCategory.paymentReceived, title:'New payment verified', message:'Telebirr payment of 750 ETB from Abebe K. (Harar Main Branch).', createdAt: now.subtract(const Duration(minutes:2)), branchId:'br-harar-main'),
      AppNotification(id:'n2', category: NotificationCategory.paymentClaimed, title:'Payment claimed', message:'CBE Birr 1,200 ETB claimed by Yonas Tadesse.', createdAt: now.subtract(const Duration(minutes:5)), read:true, branchId:'br-harar-main'),
      AppNotification(id:'n3', category: NotificationCategory.reconciliation, title:'Reconciliation reminder', message:'Daily reconciliation is pending for Harar Main Branch.', createdAt: now.subtract(const Duration(hours:1)), branchId:'br-harar-main'),
      AppNotification(id:'n4', category: NotificationCategory.security, title:'Security tip', message:'Never confirm payment from a customer screenshot. Use verified list only.', createdAt: now.subtract(const Duration(hours:3))),
      AppNotification(id:'n5', category: NotificationCategory.branchActivity, title:'Branch activity', message:'Dire Dawa Kezira recorded a new verified transfer (2,800 ETB).', createdAt: now.subtract(const Duration(hours:4)), branchId:'br-diredawa'),
      AppNotification(id:'n6', category: NotificationCategory.subscription, title:'Trial reminder', message:'Your Business plan trial has 14 days remaining.', createdAt: now.subtract(const Duration(days:1))),
    ];
  }

  void markRead(String id) {
    state = [for (final n in state) if (n.id==id) AppNotification(id:n.id, category:n.category, title:n.title, message:n.message, createdAt:n.createdAt, read:true, branchId:n.branchId) else n];
  }
  void markAllRead() {
    state = [for (final n in state) AppNotification(id:n.id, category:n.category, title:n.title, message:n.message, createdAt:n.createdAt, read:true, branchId:n.branchId)];
  }
}

final notificationsProvider = NotifierProvider<NotificationsNotifier, List<AppNotification>>(NotificationsNotifier.new);
