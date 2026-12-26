import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/app_colors.dart';
import '../../core/formatters/app_formatters.dart';
import '../../core/widgets/app_card.dart';
import '../../data/mock/mock_dashboard_data.dart';
import '../../domain/models/app_user.dart';
import '../../domain/models/payment.dart';
import '../../domain/models/user_role.dart';
import '../../shared/providers/payments_provider.dart';
import '../../shared/providers/cashbook_provider.dart';
import '../../domain/models/cashbook_entry.dart';
import '../reconciliation/reconciliation_screen.dart';

class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({super.key, required this.user});
  final AppUser user;
  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  String _segment = 'Analytics';
  _Range _range = _Range.week;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final user = widget.user;
    if (_segment == 'Reconciliation') {
      return Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Reports',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: isDark ? Colors.white : AppColors.navy,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Business analytics and reconciliation foundation.',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    for (final s in const ['Analytics', 'Reconciliation'])
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(s),
                          selected: _segment == s,
                          onSelected: (_) => setState(() => _segment = s),
                          selectedColor: AppColors.primary,
                          labelStyle: TextStyle(
                            color: _segment == s
                                ? Colors.white
                                : AppColors.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(child: ReconciliationScreen(user: user)),
        ],
      );
    }
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Reports',
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w800,
            color: isDark ? Colors.white : AppColors.navy,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Business analytics and reconciliation foundation.',
          style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            for (final s in const ['Analytics', 'Reconciliation'])
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(s),
                  selected: _segment == s,
                  onSelected: (_) => setState(() => _segment = s),
                  selectedColor: AppColors.primary,
                  labelStyle: TextStyle(
                    color: _segment == s
                        ? Colors.white
                        : AppColors.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 14),
        _AnalyticsBody(
          user: user,
          range: _range,
          onRange: (r) => setState(() => _range = r),
        ),
      ],
    );
  }
}

enum _Range { today, week, month }

class _AnalyticsBody extends ConsumerWidget {
  const _AnalyticsBody({
    required this.user,
    required this.range,
    required this.onRange,
  });
  final AppUser user;
  final _Range range;
  final ValueChanged<_Range> onRange;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final all = ref.watch(paymentsProvider);
    final scoped = user.role == UserRole.owner
        ? all
        : all.where((p) => p.branchId == user.branchId).toList();
    final total = scoped.fold<double>(0, (s, p) => s + p.amount);
    final claimed = scoped
        .where((p) => p.isClaimed)
        .fold<double>(0, (s, p) => s + p.amount);
    final unclaimed = total - claimed;

    final now = DateTime.now();
    bool isToday(DateTime d) =>
        d.year == now.year && d.month == now.month && d.day == now.day;
    final todaysPayments = scoped.where((p) => isToday(p.receivedAt)).toList();
    final cashbook = ref.watch(cashbookProvider);
    final scopedCashbook = user.role == UserRole.owner
        ? cashbook
        : cashbook.where((c) => c.branchId == user.branchId).toList();
    final todaysCash = scopedCashbook
        .where(
          (c) => c.entryType == CashbookEntryType.cashSale && isToday(c.date),
        )
        .fold<double>(0, (s, c) => s + c.amount);
    final todayTelebirr = todaysPayments
        .where((p) => p.provider == PaymentProvider.telebirr)
        .fold<double>(0, (s, p) => s + p.amount);
    final todayCbeBirr = todaysPayments
        .where((p) => p.provider == PaymentProvider.cbeBirr)
        .fold<double>(0, (s, p) => s + p.amount);
    final todayBank = todaysPayments
        .where(
          (p) =>
              p.provider != PaymentProvider.telebirr &&
              p.provider != PaymentProvider.cbeBirr,
        )
        .fold<double>(0, (s, p) => s + p.amount);
    final todayGrand = todayTelebirr + todayCbeBirr + todayBank + todaysCash;

    final methodMap = <String, double>{};
    for (final p in scoped) {
      methodMap[p.provider.label] =
          (methodMap[p.provider.label] ?? 0) + p.amount;
    }
    final methodEntries = methodMap.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final chartData = switch (range) {
      _Range.today => MockAnalyticsData.today,
      _Range.week => MockAnalyticsData.week,
      _Range.month => MockAnalyticsData.month,
    };
    final maxY = chartData
        .map((e) => e.total)
        .fold<double>(0, (m, v) => v > m ? v : m);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LayoutBuilder(
          builder: (context, c) {
            final wide = c.maxWidth > 700;
            final cards = [
              _metric(
                'Total verified',
                AppFormatters.etb(total),
                AppColors.primaryDark,
              ),
              _metric('Claimed', AppFormatters.etb(claimed), AppColors.success),
              _metric(
                'Unclaimed',
                AppFormatters.etb(unclaimed),
                AppColors.warning,
              ),
              _metric('Transactions', '${scoped.length}', AppColors.navy),
            ];
            if (wide) {
              return Row(
                children: [
                  for (int i = 0; i < cards.length; i++)
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(right: i == 3 ? 0 : 10),
                        child: cards[i],
                      ),
                    ),
                ],
              );
            }
            return GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 1.5,
              children: cards,
            );
          },
        ),
        const SizedBox(height: 14),
        AppCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Today's Collection Breakdown",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: isDark ? Colors.white : AppColors.navy,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Captured today (${AppFormatters.fullDate(now)})',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 14),
              _breakdownRow('Telebirr', todayTelebirr, AppColors.primary),
              _breakdownRow('CBE Birr', todayCbeBirr, AppColors.info),
              _breakdownRow('Bank Transfer', todayBank, AppColors.navy),
              _breakdownRow('Cash', todaysCash, AppColors.warning),
              const Divider(height: 20),
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Grand Total',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Text(
                    AppFormatters.etb(todayGrand),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primaryDark,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        AppCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Sales trend',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: isDark ? Colors.white : AppColors.navy,
                      ),
                    ),
                  ),
                  for (final r in _Range.values)
                    Padding(
                      padding: const EdgeInsets.only(left: 6),
                      child: ChoiceChip(
                        label: Text(
                          r.name[0].toUpperCase() + r.name.substring(1),
                        ),
                        selected: range == r,
                        onSelected: (_) => onRange(r),
                        selectedColor: AppColors.primary,
                        labelStyle: TextStyle(
                          fontSize: 11,
                          color: range == r
                              ? Colors.white
                              : AppColors.textSecondary,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 220,
                child: BarChart(
                  BarChartData(
                    maxY: maxY * 1.2,
                    gridData: FlGridData(
                      show: true,
                      drawVerticalLine: false,
                      horizontalInterval: maxY <= 0 ? 1 : maxY / 4,
                      getDrawingHorizontalLine: (_) => FlLine(
                        color: isDark
                            ? AppColors.darkBorder
                            : const Color(0xFFEDF2F7),
                        strokeWidth: 1,
                      ),
                    ),
                    borderData: FlBorderData(show: false),
                    titlesData: FlTitlesData(
                      topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 42,
                          getTitlesWidget: (v, _) => Text(
                            v >= 1000
                                ? '${(v / 1000).toStringAsFixed(0)}k'
                                : v.toStringAsFixed(0),
                            style: const TextStyle(
                              fontSize: 10,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (v, _) {
                            final i = v.toInt();
                            if (i < 0 || i >= chartData.length) {
                              return const SizedBox.shrink();
                            }
                            return Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Text(
                                chartData[i].label,
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    barGroups: [
                      for (int i = 0; i < chartData.length; i++)
                        BarChartGroupData(
                          x: i,
                          barRods: [
                            BarChartRodData(
                              toY: chartData[i].total,
                              color: AppColors.primary,
                              width: 18,
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(6),
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        AppCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Payment methods',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: isDark ? Colors.white : AppColors.navy,
                ),
              ),
              const SizedBox(height: 12),
              if (methodEntries.isEmpty)
                const Text(
                  'No payment data yet.',
                  style: TextStyle(color: AppColors.textSecondary),
                )
              else
                ...methodEntries.map((e) {
                  final pct = total <= 0 ? 0.0 : e.value / total;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                e.key,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            Text(
                              AppFormatters.etb(e.value),
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '${(pct * 100).toStringAsFixed(0)}%',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primaryDark,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: LinearProgressIndicator(
                            value: pct,
                            minHeight: 8,
                            backgroundColor: isDark
                                ? AppColors.darkBorder
                                : const Color(0xFFEAF2EF),
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              AppColors.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
            ],
          ),
        ),
      ],
    );
  }

  Widget _metric(String label, String value, Color color) {
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _breakdownRow(String label, double amount, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
            ),
          ),
          Text(
            AppFormatters.etb(amount),
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}
