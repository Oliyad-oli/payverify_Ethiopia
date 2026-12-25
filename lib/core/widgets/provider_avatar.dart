import 'package:material_ui/material_ui.dart';

class ProviderAvatar extends StatelessWidget {
  const ProviderAvatar({super.key, required this.provider, this.size = 44});

  final String provider;
  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = _themeFor(provider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: isDark ? theme.darkBg : theme.bg,
        borderRadius: BorderRadius.circular(size * 0.28),
      ),
      alignment: Alignment.center,
      child: Text(
        theme.abbr,
        style: TextStyle(
          fontSize: size * 0.28,
          fontWeight: FontWeight.w800,
          color: isDark ? theme.darkFg : theme.fg,
          letterSpacing: -0.2,
        ),
      ),
    );
  }

  static _ProviderTheme _themeFor(String provider) {
    switch (provider.toLowerCase()) {
      case 'telebirr':
        return const _ProviderTheme(
          'TB',
          Color(0xFFE6F7F3),
          Color(0xFF087F68),
          Color(0x40087F68),
          Color(0xFF6CE9A6),
        );
      case 'cbe birr':
        return const _ProviderTheme(
          'CB',
          Color(0xFFEFF8FF),
          Color(0xFF175CD3),
          Color(0x332E90FA),
          Color(0xFF84CAFF),
        );
      case 'cbe':
        return const _ProviderTheme(
          'CBE',
          Color(0xFFF2F4F7),
          Color(0xFF101828),
          Color(0x99344054),
          Color(0xFFF2F4F7),
        );
      case 'awash bank':
        return const _ProviderTheme(
          'AW',
          Color(0xFFFFFAEB),
          Color(0xFFB54708),
          Color(0x33F79009),
          Color(0xFFFEC84B),
        );
      case 'dashen bank':
        return const _ProviderTheme(
          'DS',
          Color(0xFFEEF4FF),
          Color(0xFF1D2939),
          Color(0x403538CD),
          Color(0xFFC7D7FE),
        );
      case 'bank of abyssinia':
        return const _ProviderTheme(
          'BOA',
          Color(0xFFFEF6EE),
          Color(0xFF93370D),
          Color(0x33F79009),
          Color(0xFFFDB022),
        );
      default:
        return _ProviderTheme(
          provider.isEmpty
              ? '?'
              : provider
                    .substring(0, provider.length >= 2 ? 2 : 1)
                    .toUpperCase(),
          const Color(0xFFF2F4F7),
          const Color(0xFF344054),
          const Color(0xFF344054),
          const Color(0xFFD0D5DD),
        );
    }
  }
}

class _ProviderTheme {
  const _ProviderTheme(this.abbr, this.bg, this.fg, this.darkBg, this.darkFg);
  final String abbr;
  final Color bg;
  final Color fg;
  final Color darkBg;
  final Color darkFg;
}
