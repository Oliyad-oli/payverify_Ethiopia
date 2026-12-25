import 'package:material_ui/material_ui.dart';


enum StatusBadgeType {
  verified,
  claimed,
  unclaimed,
  matched,
  discrepancy,
  pending,
  active,
  inactive,
  info,
}

class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.label,
    required this.type,
    this.icon,
  });

  final String label;
  final StatusBadgeType type;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colors = _colors(isDark);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: colors.$1,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: colors.$3),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: colors.$2),
            const SizedBox(width: 5),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: colors.$2,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }

  (Color, Color, Color) _colors(bool isDark) {
    // (background, foreground, border)
    switch (type) {
      case StatusBadgeType.verified:
      case StatusBadgeType.claimed:
      case StatusBadgeType.matched:
      case StatusBadgeType.active:
        return (
          isDark ? const Color(0xFF052E1C) : const Color(0xFFECFDF3),
          isDark ? const Color(0xFF6CE9A6) : const Color(0xFF067647),
          isDark ? const Color(0xFF085D3A) : const Color(0xFFABEFC6),
        );
      case StatusBadgeType.unclaimed:
      case StatusBadgeType.pending:
        return (
          isDark ? const Color(0xFF3A2503) : const Color(0xFFFFFAEB),
          isDark ? const Color(0xFFFEC84B) : const Color(0xFFB54708),
          isDark ? const Color(0xFF7A4A0A) : const Color(0xFFFEDF89),
        );
      case StatusBadgeType.discrepancy:
      case StatusBadgeType.inactive:
        return (
          isDark ? const Color(0xFF3A1212) : const Color(0xFFFEF3F2),
          isDark ? const Color(0xFFFDA29B) : const Color(0xFFB42318),
          isDark ? const Color(0xFF7A271A) : const Color(0xFFFECDCA),
        );
      case StatusBadgeType.info:
        return (
          isDark ? const Color(0xFF102544) : const Color(0xFFEFF8FF),
          isDark ? const Color(0xFF84CAFF) : const Color(0xFF175CD3),
          isDark ? const Color(0xFF1849A9) : const Color(0xFFB2DDFF),
        );
    }
  }
}
