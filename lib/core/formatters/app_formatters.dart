import 'package:intl/intl.dart';

class AppFormatters {
  AppFormatters._();

  static String etb(num amount, {bool showDecimals = true}) {
    final formatter = NumberFormat.currency(
      locale: 'en',
      symbol: '',
      decimalDigits: showDecimals ? 2 : 0,
    );
    return '${formatter.format(amount).trim()} ETB';
  }

  static String compactEtb(num amount) {
    if (amount >= 1000000) {
      return '${(amount / 1000000).toStringAsFixed(1)}M ETB';
    }
    if (amount >= 1000) {
      return '${(amount / 1000).toStringAsFixed(amount % 1000 == 0 ? 0 : 1)}K ETB';
    }
    return etb(amount, showDecimals: false);
  }

  static String shortTime(DateTime dt) {
    return DateFormat('h:mm a').format(dt);
  }

  static String fullDate(DateTime dt) {
    return DateFormat('EEE, MMM d, yyyy').format(dt);
  }

  static String receiptDateTime(DateTime dt) {
    return DateFormat('MMM dd, yyyy hh:mm:ss a').format(dt);
  }

  static String relativeTime(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inSeconds < 60) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes} min ago';
    if (diff.inHours < 24) return '${diff.inHours} hr ago';
    return '${diff.inDays}d ago';
  }

  static String timeGreeting([DateTime? now]) {
    final hour = (now ?? DateTime.now()).hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  static String initials(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first.substring(0, 1) + parts.last.substring(0, 1))
        .toUpperCase();
  }

  static String maskPhone(String phone) {
    final cleaned = phone.replaceAll(RegExp(r'\s+'), '');
    if (cleaned.length < 4) return '****';
    return '+251 ••• ••${cleaned.substring(cleaned.length - 4)}';
  }
}
