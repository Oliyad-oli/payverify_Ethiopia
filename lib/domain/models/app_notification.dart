enum NotificationCategory { paymentReceived, paymentClaimed, reconciliation, branchActivity, security, subscription }

class AppNotification {
  const AppNotification({required this.id, required this.category, required this.title, required this.message, required this.createdAt, this.read = false, this.branchId});
  final String id;
  final NotificationCategory category;
  final String title;
  final String message;
  final DateTime createdAt;
  final bool read;
  final String? branchId;
}
