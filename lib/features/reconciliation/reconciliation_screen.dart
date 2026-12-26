import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/app_colors.dart';
import '../../core/formatters/app_formatters.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/status_badge.dart';
import '../../data/mock/mock_dashboard_data.dart';
import '../../domain/models/app_user.dart';
import '../../domain/models/cashbook_entry.dart';
import '../../domain/models/reconciliation_record.dart';
import '../../domain/models/user_role.dart';
import '../../shared/providers/cashbook_provider.dart';
import '../../shared/providers/payments_provider.dart';
import '../../shared/providers/reconciliation_provider.dart';

class ReconciliationScreen extends ConsumerStatefulWidget {
  const ReconciliationScreen({super.key, required this.user});
  final AppUser user;
  @override
  ConsumerState<ReconciliationScreen> createState() => _ReconciliationScreenState();
}

class _ReconciliationScreenState extends ConsumerState<ReconciliationScreen> {
  late String _branchId;
  final _actualCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  bool _editedActual = false;

  @override
  void initState() {
    super.initState();
    final user = widget.user;
    _branchId = user.role == UserRole.owner ? MockDashboardData.branches.first.id : user.branchId;
  }

  @override
  void dispose() {
    _actualCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final user = widget.user;
    final branches = MockDashboardData.branches;
    final branchName = branches.where((b) => b.id == _branchId).map((b) => b.name).cast<String?>().firstWhere((_) => true, orElse: () => user.branchName) ?? user.branchName;

    final payments = ref.watch(paymentsProvider).where((p) => p.branchId == _branchId).toList();
    final cashbook = ref.watch(cashbookProvider).where((c) => c.branchId == _branchId).toList();
    final history = ref.watch(reconciliationProvider);
    final visibleHistory = user.role == UserRole.owner ? history : history.where((r) => r.branchId == user.branchId).toList();

    final verifiedTransfers = payments.fold<double>(0, (s, p) => s + p.amount);
    final cashSales = cashbook.where((c) => c.entryType == CashbookEntryType.cashSale).fold<double>(0, (s, c) => s + c.amount);
    final expenses = cashbook.where((c) => c.entryType == CashbookEntryType.expense).fold<double>(0, (s, c) => s + c.amount);
    final recordedSales = verifiedTransfers + cashSales;
    final expectedClosing = recordedSales - expenses;

    if (!_editedActual && _actualCtrl.text.isEmpty) {
      _actualCtrl.text = expectedClosing.toStringAsFixed(0);
    }
    final actual = double.tryParse(_actualCtrl.text.trim()) ?? expectedClosing;
    final difference = actual - expectedClosing;
    final status = _actualCtrl.text.trim().isEmpty ? 'pending' : (difference == 0 ? 'matched' : 'discrepancy');

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Daily Reconciliation', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: isDark ? Colors.white : AppColors.navy)),
        const SizedBox(height: 4),
        const Text('Compare recorded sales and verified transfers against actual counted cash.', style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
        const SizedBox(height: 14),
        if (user.role == UserRole.owner)
          AppCard(padding: const EdgeInsets.all(12), child: DropdownButtonFormField<String>(
            // ignore: deprecated_member_use
            value: _branchId,
            decoration: const InputDecoration(labelText: 'Branch'),
            items: [for (final b in branches) DropdownMenuItem(value: b.id, child: Text(b.name))],
            onChanged: (v) { if (v == null) return; setState(() { _branchId = v; _editedActual = false; _actualCtrl.text = ''; }); },
          )),
        if (user.role == UserRole.owner) const SizedBox(height: 12),
        LayoutBuilder(builder: (context, c) {
          final wide = c.maxWidth > 700;
          final cards = [
            _Metric(label: 'Verified Transfers', value: AppFormatters.etb(verifiedTransfers), color: AppColors.primaryDark),
            _Metric(label: 'Cash Sales', value: AppFormatters.etb(cashSales), color: AppColors.info),
            _Metric(label: 'Expenses', value: AppFormatters.etb(expenses), color: AppColors.error),
            _Metric(label: 'Expected Closing', value: AppFormatters.etb(expectedClosing), color: AppColors.navy),
          ];
          if (wide) return Row(children: [for (int i=0;i<cards.length;i++) Expanded(child: Padding(padding: EdgeInsets.only(right: i==3?0:10), child: cards[i]))]);
          return GridView.count(crossAxisCount: 2, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), mainAxisSpacing: 10, crossAxisSpacing: 10, childAspectRatio: 1.45, children: cards);
        }),
        const SizedBox(height: 14),
        AppCard(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Close day', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: isDark ? Colors.white : AppColors.navy)),
          const SizedBox(height: 12),
          TextFormField(
            controller: _actualCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(labelText: 'Actual counted cash / closing (ETB)'),
            onChanged: (_) => setState(() => _editedActual = true),
          ),
          const SizedBox(height: 10),
          TextFormField(controller: _notesCtrl, decoration: const InputDecoration(labelText: 'Notes (optional)'), maxLines: 2),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: _DiffTile(label: 'Difference', value: AppFormatters.etb(difference), color: difference == 0 ? AppColors.success : AppColors.error)),
            const SizedBox(width: 10),
            Expanded(child: Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: isDark ? AppColors.darkSurfaceAlt : AppColors.muted, borderRadius: BorderRadius.circular(12)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Status', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
              const SizedBox(height: 6),
              StatusBadge(label: status == 'matched' ? 'Matched' : status == 'discrepancy' ? 'Discrepancy' : 'Pending', type: status == 'matched' ? StatusBadgeType.matched : status == 'discrepancy' ? StatusBadgeType.discrepancy : StatusBadgeType.pending),
            ]))),
          ]),
          const SizedBox(height: 14),
          SizedBox(width: double.infinity, height: 50, child: ElevatedButton(onPressed: () => _confirm(user, branchName, verifiedTransfers, cashSales, expenses, recordedSales, expectedClosing, actual, difference, status), child: const Text('Complete reconciliation'))),
        ])),
        const SizedBox(height: 18),
        Text('Reconciliation history', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: isDark ? Colors.white : AppColors.navy)),
        const SizedBox(height: 10),
        if (visibleHistory.isEmpty)
          const AppCard(padding: EdgeInsets.all(8), child: EmptyState(icon: Icons.scale_outlined, title: 'No reconciliation records', message: 'Complete a daily reconciliation to see history here.'))
        else
          ...visibleHistory.map((r) => Padding(padding: const EdgeInsets.only(bottom: 10), child: AppCard(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [Expanded(child: Text(r.branchName, style: TextStyle(fontWeight: FontWeight.w700, color: isDark ? Colors.white : AppColors.navy))), StatusBadge(label: r.status == 'matched' ? 'Matched' : r.status == 'discrepancy' ? 'Discrepancy' : 'Pending', type: r.status == 'matched' ? StatusBadgeType.matched : r.status == 'discrepancy' ? StatusBadgeType.discrepancy : StatusBadgeType.pending)]),
            const SizedBox(height: 6),
            Text('${AppFormatters.fullDate(r.date)} · by ${r.completedBy}', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
            const SizedBox(height: 8),
            Text('Recorded ${AppFormatters.etb(r.recordedSales)} · Actual ${AppFormatters.etb(r.actualCashCount)} · Diff ${AppFormatters.etb(r.difference)}', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
            if (r.notes != null && r.notes!.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 6), child: Text('Note: ${r.notes!}', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary))),
          ])))),
      ],
    );
  }

  Future<void> _confirm(AppUser user, String branchName, double verifiedTransfers, double cashSales, double expenses, double recordedSales, double expectedClosing, double actual, double difference, String status) async {
    final ok = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
      title: const Text('Confirm reconciliation'),
      content: Text('Save reconciliation for $branchName?\n\nRecorded: ${AppFormatters.etb(recordedSales)}\nActual: ${AppFormatters.etb(actual)}\nDifference: ${AppFormatters.etb(difference)}'),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')), ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Confirm'))],
    ));
    if (ok != true) return;
    final now = DateTime.now();
    ref.read(reconciliationProvider.notifier).add(ReconciliationRecord(
      id: 'rec-${now.millisecondsSinceEpoch}',
      date: now,
      branchId: _branchId,
      branchName: branchName,
      verifiedTransfers: verifiedTransfers,
      cashSales: cashSales,
      expenses: expenses,
      recordedSales: recordedSales,
      expectedClosing: expectedClosing,
      actualCashCount: actual,
      difference: difference,
      status: status,
      completedBy: user.name,
      completedAt: now,
      notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
    ));
    if (!mounted) return;
    setState(() { _notesCtrl.clear(); _editedActual = false; });
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(status == 'matched' ? 'Reconciliation matched and saved.' : 'Reconciliation saved with variance.'), backgroundColor: status == 'matched' ? AppColors.primaryDark : AppColors.warning));
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.value, required this.color});
  final String label; final String value; final Color color;
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return AppCard(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
      const SizedBox(height: 8),
      Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: isDark ? Colors.white : color)),
    ]));
  }
}

class _DiffTile extends StatelessWidget {
  const _DiffTile({required this.label, required this.value, required this.color});
  final String label; final String value; final Color color;
  @override
  Widget build(BuildContext context) {
    return Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: color.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(12), border: Border.all(color: color.withValues(alpha: 0.2))), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
      const SizedBox(height: 6),
      Text(value, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: color)),
    ]));
  }
}
