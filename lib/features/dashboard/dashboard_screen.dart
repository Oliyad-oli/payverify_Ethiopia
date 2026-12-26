import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/app_colors.dart';
import '../../core/formatters/app_formatters.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/provider_avatar.dart';
import '../../core/widgets/status_badge.dart';
import '../../data/mock/mock_dashboard_data.dart';
import '../../shared/providers/payments_provider.dart';
import '../../domain/models/app_user.dart';
import '../../domain/models/cashbook_entry.dart';
import '../../domain/models/payment.dart';
import '../../domain/models/user_role.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key, required this.user, this.onNavigate});
  final AppUser user;
  final void Function(String tabId)? onNavigate;

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

enum _Range { today, week, month }

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  _Range _range = _Range.today;
  bool _showBalance = true;

  @override
  Widget build(BuildContext context) {
    final user = widget.user;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final business = MockDashboardData.business;
    final allPayments = ref.watch(paymentsProvider);
    final allCashbook = MockDashboardData.cashbook();
    final branches = MockDashboardData.branches;

    final scopedPayments = user.role == UserRole.owner
        ? allPayments
        : allPayments.where((p) => p.branchId == user.branchId).toList();
    final scopedCashbook = user.role == UserRole.owner
        ? allCashbook
        : allCashbook.where((c) => c.branchId == user.branchId).toList();

    final verifiedTotal = scopedPayments.fold<double>(
      0,
      (s, p) => s + p.amount,
    );
    final cashSales = scopedCashbook
        .where((c) => c.entryType == CashbookEntryType.cashSale)
        .fold<double>(0, (s, c) => s + c.amount);
    final txCount =
        scopedPayments.length +
        scopedCashbook
            .where((c) => c.entryType == CashbookEntryType.cashSale)
            .length;
    final unclaimed = scopedPayments.where((p) => !p.isClaimed).length;

    final telebirr = scopedPayments
        .where((p) => p.provider == PaymentProvider.telebirr)
        .toList();
    final cbeBirr = scopedPayments
        .where((p) => p.provider == PaymentProvider.cbeBirr)
        .toList();
    final bank = scopedPayments
        .where(
          (p) =>
              p.provider != PaymentProvider.telebirr &&
              p.provider != PaymentProvider.cbeBirr,
        )
        .toList();
    double sum(List<PaymentTransaction> l) => l.fold(0, (s, p) => s + p.amount);
    int pct(double v) =>
        verifiedTotal <= 0 ? 0 : ((v / verifiedTotal) * 100).round();

    final methodRows = [
      _MethodRow(
        'Telebirr',
        sum(telebirr),
        telebirr.length,
        pct(sum(telebirr)),
        AppColors.primary,
      ),
      _MethodRow(
        'CBE Birr',
        sum(cbeBirr),
        cbeBirr.length,
        pct(sum(cbeBirr)),
        AppColors.info,
      ),
      _MethodRow(
        'Bank Transfers',
        sum(bank),
        bank.length,
        pct(sum(bank)),
        isDark ? const Color(0xFF98A2B3) : AppColors.navy,
      ),
    ];

    final chartData = switch (_range) {
      _Range.today => MockAnalyticsData.today,
      _Range.week => MockAnalyticsData.week,
      _Range.month => MockAnalyticsData.month,
    };

    final visibleBranches = user.role == UserRole.owner
        ? branches
        : branches.where((b) => b.id == user.branchId).toList();
    final branchSummary = visibleBranches.map((b) {
      final txs = allPayments.where((p) => p.branchId == b.id).toList();
      final total = txs.fold<double>(0, (s, p) => s + p.amount);
      final progress = (total / b.dailySalesTarget).clamp(0.0, 1.0);
      return _BranchSummary(b.name, b.city, total, txs.length, progress);
    }).toList();

    final recent = scopedPayments.take(5).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _GreetingHeader(
          name: user.role == UserRole.owner
              ? 'Owner'
              : user.name.split(' ').first,
          subtitle:
              '${business.name} · ${user.role == UserRole.owner ? business.city : user.branchName} · ${AppFormatters.fullDate(DateTime.now())}',
          isDark: isDark,
        ),
        const SizedBox(height: 16),
        if (user.role == UserRole.owner)
          _OwnerBalanceCard(
            balance: business.ownerBankBalance,
            show: _showBalance,
            onToggle: () => setState(() => _showBalance = !_showBalance),
            plan: business.activePlan,
            trialDays: business.trialDaysRemaining,
          ),
        if (user.role == UserRole.owner) const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, c) {
            final wide = c.maxWidth > 900;
            final cards = [
              _KpiCard(
                label: 'Total Received Today',
                value: AppFormatters.etb(verifiedTotal),
                sub: 'Verified incoming transfers',
                accent: true,
              ),
              _KpiCard(
                label: 'Verified Payments',
                value: '${scopedPayments.length}',
                sub: '$unclaimed awaiting cashier claim',
              ),
              _KpiCard(
                label: 'Cash Sales',
                value: AppFormatters.etb(cashSales),
                sub: 'Manually recorded entries',
              ),
              _KpiCard(
                label: 'Combined Daily Sales',
                value: AppFormatters.etb(verifiedTotal + cashSales),
                sub: '$txCount total transactions',
              ),
            ];
            if (wide) {
              return Row(
                children: [
                  for (int i = 0; i < cards.length; i++)
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(right: i == 3 ? 0 : 12),
                        child: cards[i],
                      ),
                    ),
                ],
              );
            }
            return Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final card in cards)
                  SizedBox(width: (c.maxWidth - 12) / 2, child: card),
              ],
            );
          },
        ),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, c) {
            final wide = c.maxWidth > 980;
            final chart = _ChartCard(
              data: chartData,
              range: _range,
              onRange: (r) => setState(() => _range = r),
              isDark: isDark,
            );
            final methods = _MethodsCard(rows: methodRows, isDark: isDark);
            if (wide) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 7, child: chart),
                  const SizedBox(width: 16),
                  Expanded(flex: 4, child: methods),
                ],
              );
            }
            return Column(
              children: [chart, const SizedBox(height: 16), methods],
            );
          },
        ),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, c) {
            final wide = c.maxWidth > 980;
            final recentCard = _RecentTransactionsCard(
              payments: recent,
              isDark: isDark,
            );
            final branchCard = _BranchPerformanceCard(
              items: branchSummary,
              isDark: isDark,
            );
            if (wide) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 7, child: recentCard),
                  const SizedBox(width: 16),
                  Expanded(flex: 4, child: branchCard),
                ],
              );
            }
            return Column(
              children: [recentCard, const SizedBox(height: 16), branchCard],
            );
          },
        ),
        const SizedBox(height: 16),
        _QuickActionsCard(
          isDark: isDark,
          isOwner: user.role == UserRole.owner,
          onNavigate: widget.onNavigate,
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}

class _GreetingHeader extends StatelessWidget {
  const _GreetingHeader({
    required this.name,
    required this.subtitle,
    required this.isDark,
  });
  final String name;
  final String subtitle;
  final bool isDark;
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${AppFormatters.timeGreeting()}, $name!',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w800,
            color: isDark ? Colors.white : AppColors.navy,
            letterSpacing: -0.4,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
        ),
      ],
    );
  }
}

class _OwnerBalanceCard extends StatelessWidget {
  const _OwnerBalanceCard({
    required this.balance,
    required this.show,
    required this.onToggle,
    required this.plan,
    required this.trialDays,
  });
  final double balance;
  final bool show;
  final VoidCallback onToggle;
  final String plan;
  final int trialDays;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF087F68), Color(0xFF066754)],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        runSpacing: 14,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Owner's Private Account Balance · Hidden from cashiers",
                style: TextStyle(
                  fontSize: 12,
                  color: Color(0xFFCCF2E8),
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    show ? AppFormatters.etb(balance) : '•••,•••.•• ETB',
                    style: const TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(width: 10),
                  IconButton(
                    onPressed: onToggle,
                    icon: Icon(
                      show
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      color: Colors.white,
                    ),
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.white.withValues(alpha: 0.12),
                    ),
                  ),
                ],
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '${plan[0].toUpperCase()}${plan.substring(1)} · ${trialDays}d trial left',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({
    required this.label,
    required this.value,
    required this.sub,
    this.accent = false,
  });
  final String label;
  final String value;
  final String sub;
  final bool accent;
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: accent
                  ? AppColors.primaryDark
                  : (isDark ? Colors.white : AppColors.navy),
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            sub,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _MethodRow {
  const _MethodRow(this.name, this.amount, this.count, this.share, this.color);
  final String name;
  final double amount;
  final int count;
  final int share;
  final Color color;
}

class _ChartCard extends StatelessWidget {
  const _ChartCard({
    required this.data,
    required this.range,
    required this.onRange,
    required this.isDark,
  });
  final List<AnalyticsPoint> data;
  final _Range range;
  final ValueChanged<_Range> onRange;
  final bool isDark;
  @override
  Widget build(BuildContext context) {
    final maxY = data
        .map((e) => e.total)
        .fold<double>(0, (a, b) => a > b ? a : b);
    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Payment Activity',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: isDark ? Colors.white : AppColors.navy,
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'Sample payment trends in Ethiopian birr (ETB)',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              _RangeSwitch(range: range, onRange: onRange),
            ],
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 260,
            child: LineChart(
              LineChartData(
                minY: 0,
                maxY: (maxY * 1.2).ceilToDouble(),
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (_) => FlLine(
                    color: isDark ? AppColors.darkBorder : AppColors.border,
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
                        if (i < 0 || i >= data.length) {
                          return const SizedBox.shrink();
                        }
                        return Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            data[i].label,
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
                lineBarsData: [
                  _line(data, (p) => p.total, AppColors.primaryDark),
                  _line(data, (p) => p.telebirr, AppColors.primary),
                  _line(data, (p) => p.cbeBirr, AppColors.info),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          const Wrap(
            spacing: 14,
            runSpacing: 8,
            children: [
              _Legend(color: AppColors.primaryDark, label: 'Total'),
              _Legend(color: AppColors.primary, label: 'Telebirr'),
              _Legend(color: AppColors.info, label: 'CBE Birr'),
            ],
          ),
        ],
      ),
    );
  }

  LineChartBarData _line(
    List<AnalyticsPoint> data,
    double Function(AnalyticsPoint) pick,
    Color color,
  ) {
    return LineChartBarData(
      spots: [
        for (int i = 0; i < data.length; i++)
          FlSpot(i.toDouble(), pick(data[i])),
      ],
      isCurved: true,
      color: color,
      barWidth: 2.5,
      dotData: const FlDotData(show: false),
      belowBarData: BarAreaData(
        show: color == AppColors.primaryDark,
        color: AppColors.primary.withValues(alpha: 0.08),
      ),
    );
  }
}

class _RangeSwitch extends StatelessWidget {
  const _RangeSwitch({required this.range, required this.onRange});
  final _Range range;
  final ValueChanged<_Range> onRange;
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    Widget chip(_Range r, String label) {
      final active = r == range;
      return InkWell(
        onTap: () => onRange(r),
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: active
                ? (isDark ? AppColors.darkSurfaceAlt : Colors.white)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: active ? AppColors.primaryDark : AppColors.textSecondary,
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkBackground : const Color(0xFFF7F9FC),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          chip(_Range.today, 'Today'),
          chip(_Range.week, 'Week'),
          chip(_Range.month, 'Month'),
        ],
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label});
  final Color color;
  final String label;
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
        ),
      ],
    );
  }
}

class _MethodsCard extends StatelessWidget {
  const _MethodsCard({required this.rows, required this.isDark});
  final List<_MethodRow> rows;
  final bool isDark;
  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Payment Methods',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: isDark ? Colors.white : AppColors.navy,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Today\'s verified transfer mix',
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 16),
          for (final row in rows) ...[
            Row(
              children: [
                Expanded(
                  child: Text(
                    row.name,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white : AppColors.navy,
                    ),
                  ),
                ),
                Text(
                  AppFormatters.etb(row.amount),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: isDark ? Colors.white : AppColors.navy,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: row.share / 100,
                minHeight: 7,
                backgroundColor: isDark
                    ? AppColors.darkSurfaceAlt
                    : const Color(0xFFF2F4F7),
                valueColor: AlwaysStoppedAnimation<Color>(row.color),
              ),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Text(
                  '${row.count} payments',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
                const Spacer(),
                Text(
                  '${row.share}%',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
          ],
        ],
      ),
    );
  }
}

class _RecentTransactionsCard extends StatelessWidget {
  const _RecentTransactionsCard({required this.payments, required this.isDark});
  final List<PaymentTransaction> payments;
  final bool isDark;
  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Recent Transactions',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: isDark ? Colors.white : AppColors.navy,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Latest verified incoming payments',
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 14),
          for (final p in payments)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  ProviderAvatar(provider: p.provider.label, size: 40),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          p.customerName,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: isDark ? Colors.white : AppColors.navy,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${p.provider.label} · ${AppFormatters.shortTime(p.receivedAt)} · Ref ${p.referenceShort}',
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        AppFormatters.etb(p.amount),
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: isDark ? Colors.white : AppColors.navy,
                        ),
                      ),
                      const SizedBox(height: 4),
                      StatusBadge(
                        label: p.isClaimed ? 'Claimed' : 'Unclaimed',
                        type: p.isClaimed
                            ? StatusBadgeType.claimed
                            : StatusBadgeType.unclaimed,
                        icon: p.isClaimed
                            ? Icons.check_circle_outline
                            : Icons.schedule,
                      ),
                    ],
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _BranchSummary {
  const _BranchSummary(
    this.name,
    this.city,
    this.total,
    this.txCount,
    this.progress,
  );
  final String name;
  final String city;
  final double total;
  final int txCount;
  final double progress;
}

class _BranchPerformanceCard extends StatelessWidget {
  const _BranchPerformanceCard({required this.items, required this.isDark});
  final List<_BranchSummary> items;
  final bool isDark;
  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Branch Performance',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: isDark ? Colors.white : AppColors.navy,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Today\'s verified totals vs daily target',
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 16),
          for (final b in items) ...[
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        b.name,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: isDark ? Colors.white : AppColors.navy,
                        ),
                      ),
                      Text(
                        '${b.city} · ${b.txCount} payments',
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  AppFormatters.etb(b.total),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: isDark ? Colors.white : AppColors.navy,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: b.progress,
                minHeight: 7,
                backgroundColor: isDark
                    ? AppColors.darkSurfaceAlt
                    : const Color(0xFFF2F4F7),
                valueColor: const AlwaysStoppedAnimation<Color>(
                  AppColors.primary,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${(b.progress * 100).round()}% of daily target',
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 14),
          ],
        ],
      ),
    );
  }
}

class _QuickActionsCard extends StatelessWidget {
  const _QuickActionsCard({
    required this.isDark,
    required this.isOwner,
    this.onNavigate,
  });
  final bool isDark;
  final bool isOwner;
  final void Function(String tabId)? onNavigate;
  @override
  Widget build(BuildContext context) {
    final actions = [
      (
        'Live Payments',
        Icons.payments_outlined,
        'Review incoming transfers',
        'payments',
      ),
      (
        'Add Cash Entry',
        Icons.add_circle_outline,
        'Record manual cash sale',
        'cashbook',
      ),
      (
        'View Reports',
        Icons.bar_chart_outlined,
        'See analytics and reconciliation',
        'reports',
      ),
      ('Receipts', Icons.receipt_long_outlined, 'View issued receipts', 'more'),
    ];
    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Quick Actions',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: isDark ? Colors.white : AppColors.navy,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Common tasks for your role.',
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final a in actions)
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: onNavigate == null ? null : () => onNavigate!(a.$4),
                    child: Ink(
                      width: 220,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.darkSurfaceAlt
                            : const Color(0xFFF9FAFB),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isDark
                              ? AppColors.darkBorder
                              : AppColors.border,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(a.$2, color: AppColors.primaryDark, size: 20),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  a.$1,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: isDark
                                        ? Colors.white
                                        : AppColors.navy,
                                  ),
                                ),
                                Text(
                                  a.$3,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.chevron_right_rounded,
                            size: 18,
                            color: AppColors.textSecondary,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
