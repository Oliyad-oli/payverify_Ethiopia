import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/app_colors.dart';
import '../../core/formatters/app_formatters.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/provider_avatar.dart';
import '../../core/widgets/status_badge.dart';
import '../../domain/models/app_user.dart';
import '../../domain/models/payment.dart';
import '../../domain/models/user_role.dart';
import '../../shared/providers/payments_provider.dart';

enum _Filter { all, unclaimed, claimed, telebirr, cbeBirr, bank }

enum _Sort { newest, oldest, highest, lowest }

class PaymentsScreen extends ConsumerStatefulWidget {
  const PaymentsScreen({super.key, required this.user});
  final AppUser user;

  @override
  ConsumerState<PaymentsScreen> createState() => _PaymentsScreenState();
}

class _PaymentsScreenState extends ConsumerState<PaymentsScreen> {
  final _search = TextEditingController();
  _Filter _filter = _Filter.all;
  _Sort _sort = _Sort.newest;
  bool _refreshing = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final user = widget.user;
    final all = ref.watch(paymentsProvider);
    final scoped = user.role == UserRole.owner
        ? all
        : all.where((p) => p.branchId == user.branchId).toList();

    final q = _search.text.trim().toLowerCase();
    var list = scoped.where((p) {
      if (_filter == _Filter.telebirr && p.provider != PaymentProvider.telebirr) return false;
      if (_filter == _Filter.cbeBirr && p.provider != PaymentProvider.cbeBirr) return false;
      if (_filter == _Filter.bank && (p.provider == PaymentProvider.telebirr || p.provider == PaymentProvider.cbeBirr)) return false;
      if (_filter == _Filter.unclaimed && p.isClaimed) return false;
      if (_filter == _Filter.claimed && !p.isClaimed) return false;
      if (q.isEmpty) return true;
      return p.customerName.toLowerCase().contains(q) ||
          p.provider.label.toLowerCase().contains(q) ||
          p.reference.toLowerCase().contains(q) ||
          p.referenceShort.toLowerCase().contains(q) ||
          p.amount.toStringAsFixed(0).contains(q);
    }).toList();

    list.sort((a, b) {
      switch (_sort) {
        case _Sort.newest:
          return b.receivedAt.compareTo(a.receivedAt);
        case _Sort.oldest:
          return a.receivedAt.compareTo(b.receivedAt);
        case _Sort.highest:
          return b.amount.compareTo(a.amount);
        case _Sort.lowest:
          return a.amount.compareTo(b.amount);
      }
    });

    final unclaimed = scoped.where((p) => !p.isClaimed).length;
    final claimed = scoped.where((p) => p.isClaimed).length;
    final total = scoped.fold<double>(0, (s, p) => s + p.amount);
    final isCashier = user.role == UserRole.cashier;

    return LayoutBuilder(builder: (context, constraints) {
      final wide = constraints.maxWidth >= 900;
      final grid = constraints.maxWidth >= 1100;
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _HeaderCard(
            isDark: isDark,
            isCashier: isCashier,
            branchName: user.branchName,
            total: total,
            unclaimed: unclaimed,
            claimed: claimed,
            refreshing: _refreshing,
            onRefresh: _refresh,
            onSimulate: () => _openSimulate(user),
          ),
          const SizedBox(height: 14),
          AppCard(
            padding: const EdgeInsets.all(14),
            child: Column(children: [
              if (wide)
                Row(children: [
                  Expanded(child: _searchField(isDark)),
                  const SizedBox(width: 12),
                  SizedBox(width: 220, child: _sortDropdown(isDark)),
                ])
              else ...[
                _searchField(isDark),
                const SizedBox(height: 10),
                _sortDropdown(isDark),
              ],
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerLeft,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(children: [
                    for (final f in _Filter.values)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(_filterLabel(f)),
                          selected: _filter == f,
                          onSelected: (_) => setState(() => _filter = f),
                          selectedColor: AppColors.primary,
                          labelStyle: TextStyle(color: _filter == f ? Colors.white : (isDark ? AppColors.darkTextSecondary : AppColors.textSecondary), fontWeight: FontWeight.w600, fontSize: 12),
                          side: BorderSide(color: _filter == f ? AppColors.primary : (isDark ? AppColors.darkBorder : AppColors.border)),
                          backgroundColor: isDark ? AppColors.darkSurface : Colors.white,
                        ),
                      ),
                  ]),
                ),
              ),
            ]),
          ),
          const SizedBox(height: 14),
          Row(children: [
            Text('${list.length} payments', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: isDark ? Colors.white : AppColors.navy)),
            const SizedBox(width: 8),
            Text('•', style: TextStyle(color: AppColors.textSecondary)),
            const SizedBox(width: 8),
            Text(isCashier ? 'Cashier view (owner balance hidden)' : 'Role-scoped view', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
          ]),
          const SizedBox(height: 10),
          if (list.isEmpty)
            const AppCard(padding: EdgeInsets.all(8), child: EmptyState(icon: Icons.payments_outlined, title: 'No payments found', message: 'Try a different search/filter or simulate a test transfer.'))
          else if (grid)
            LayoutBuilder(builder: (context, c) {
              final cardW = (c.maxWidth - 12) / 2;
              return Wrap(spacing: 12, runSpacing: 12, children: [
                for (final p in list)
                  SizedBox(width: cardW, child: _PaymentTile(payment: p, isDark: isDark, isCashier: isCashier, onView: () => _openDetails(p), onClaim: p.isClaimed ? null : () => _claim(p))),
              ]);
            })
          else
            ...list.map((p) => Padding(padding: const EdgeInsets.only(bottom: 10), child: _PaymentTile(payment: p, isDark: isDark, isCashier: isCashier, onView: () => _openDetails(p), onClaim: p.isClaimed ? null : () => _claim(p)))),
        ],
      );
    });
  }

  Widget _searchField(bool isDark) {
    return TextField(
      controller: _search,
      onChanged: (_) => setState(() {}),
      decoration: InputDecoration(
        hintText: 'Search customer, reference, amount, provider...',
        prefixIcon: const Icon(Icons.search_rounded),
        suffixIcon: _search.text.isEmpty ? null : IconButton(onPressed: () { _search.clear(); setState(() {}); }, icon: const Icon(Icons.close_rounded)),
        filled: true,
        fillColor: isDark ? AppColors.darkSurface : Colors.white,
      ),
    );
  }

  Widget _sortDropdown(bool isDark) {
    return DropdownButtonFormField<_Sort>(
      initialValue: _sort,
      decoration: InputDecoration(labelText: 'Sort by', filled: true, fillColor: isDark ? AppColors.darkSurface : Colors.white),
      items: const [
        DropdownMenuItem(value: _Sort.newest, child: Text('Newest first')),
        DropdownMenuItem(value: _Sort.oldest, child: Text('Oldest first')),
        DropdownMenuItem(value: _Sort.highest, child: Text('Highest amount')),
        DropdownMenuItem(value: _Sort.lowest, child: Text('Lowest amount')),
      ],
      onChanged: (v) => setState(() => _sort = v ?? _Sort.newest),
    );
  }

  String _filterLabel(_Filter f) {
    switch (f) {
      case _Filter.all: return 'All';
      case _Filter.unclaimed: return 'Unclaimed';
      case _Filter.claimed: return 'Claimed';
      case _Filter.telebirr: return 'Telebirr';
      case _Filter.cbeBirr: return 'CBE Birr';
      case _Filter.bank: return 'Bank';
    }
  }

  Future<void> _refresh() async {
    setState(() => _refreshing = true);
    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;
    setState(() => _refreshing = false);
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Payments refreshed (mock).')));
  }

  Future<void> _openDetails(PaymentTransaction p) async {
    final isCashier = widget.user.role == UserRole.cashier;
    final canClaim = !p.isClaimed;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      builder: (ctx) {
        final isDark = Theme.of(ctx).brightness == Brightness.dark;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: SingleChildScrollView(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  ProviderAvatar(provider: p.provider.label, size: 48),
                  const SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(p.provider.label, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: isDark ? Colors.white : AppColors.navy)),
                    Text(p.isSimulatedTest ? 'SIMULATED TEST transfer' : 'Verified incoming transfer', style: TextStyle(fontSize: 12, color: p.isSimulatedTest ? AppColors.warning : AppColors.textSecondary, fontWeight: FontWeight.w600)),
                  ])),
                  StatusBadge(label: p.isClaimed ? 'Claimed' : 'Unclaimed', type: p.isClaimed ? StatusBadgeType.claimed : StatusBadgeType.unclaimed),
                ]),
                const SizedBox(height: 16),
                Text(AppFormatters.etb(p.amount), style: TextStyle(fontSize: 34, fontWeight: FontWeight.w800, color: isDark ? Colors.white : AppColors.navy, letterSpacing: -0.5)),
                const SizedBox(height: 14),
                _detail('Customer', p.customerName),
                _detail('Reference', p.reference),
                _detail('Reference short', p.referenceShort),
                _detail('Sender code', p.senderCode),
                _detail('Sender', p.senderPhoneMasked ?? '—'),
                _detail('Received', AppFormatters.receiptDateTime(p.receivedAt)),
                _detail('Branch', p.branchName),
                _detail('Verification', p.isSimulatedTest ? 'Simulated test (not real SMS)' : 'Verified'),
                _detail('Claim status', p.isClaimed ? 'Claimed by ${p.claimedByName ?? 'cashier'}' : 'Unclaimed'),
                if (p.claimedAt != null) _detail('Claimed at', AppFormatters.receiptDateTime(p.claimedAt!)),
                if (p.note != null && p.note!.isNotEmpty) _detail('Note', p.note!),
                if (isCashier) const Padding(padding: EdgeInsets.only(top: 8), child: Text('Owner balance is hidden for cashier role.', style: TextStyle(fontSize: 12, color: AppColors.textSecondary))),
                const SizedBox(height: 18),
                if (canClaim)
                  SizedBox(width: double.infinity, height: 52, child: ElevatedButton.icon(onPressed: () { Navigator.pop(ctx); _claim(p); }, icon: const Icon(Icons.check_circle_outline), label: const Text('Mark as Claimed')))
                else
                  Container(width: double.infinity, padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: AppColors.success.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.success.withValues(alpha: 0.25))), child: Text('This payment is already claimed${p.claimedByName == null ? '' : ' by ${p.claimedByName}'}.', style: const TextStyle(color: AppColors.primaryDark, fontWeight: FontWeight.w600))),
              ]),
            ),
          ),
        );
      },
    );
  }

  Widget _detail(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(width: 110, child: Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary))),
        Expanded(child: Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600))),
      ]),
    );
  }

  Future<void> _claim(PaymentTransaction p) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirm claim'),
        content: Text('Mark ${AppFormatters.etb(p.amount)} (${p.customerName}, Ref ${p.referenceShort}) as claimed?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Claim')),
        ],
      ),
    );
    if (confirmed != true) return;
    final result = ref.read(paymentsProvider.notifier).claimPayment(paymentId: p.id, user: widget.user);
    if (!mounted) return;
    if (!result.ok) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result.error ?? 'Payment already claimed'), backgroundColor: AppColors.error));
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Payment claimed: ${AppFormatters.etb(p.amount)}'), backgroundColor: AppColors.primaryDark));
    showDialog<void>(context: context, builder: (ctx) => AlertDialog(title: const Text('Receipt shortcut'), content: Text('Receipt generation will be available in Module 9.\n\n${p.customerName} · ${AppFormatters.etb(p.amount)}\nRef ${p.referenceShort}'), actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('OK'))]));
  }

  Future<void> _openSimulate(AppUser user) async {
    final nameCtrl = TextEditingController();
    final amountCtrl = TextEditingController(text: '500');
    String provider = 'Telebirr';
    final formKey = GlobalKey<FormState>();
    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => StatefulBuilder(builder: (ctx, setModal) {
        return Padding(
          padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.of(ctx).viewInsets.bottom),
          child: Form(key: formKey, child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Simulate incoming transfer', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            const Text('TEST ONLY — creates a local simulated verified transfer.', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(initialValue: provider, decoration: const InputDecoration(labelText: 'Provider'), items: const [DropdownMenuItem(value: 'Telebirr', child: Text('Telebirr')), DropdownMenuItem(value: 'CBE Birr', child: Text('CBE Birr')), DropdownMenuItem(value: 'CBE', child: Text('CBE')), DropdownMenuItem(value: 'Awash Bank', child: Text('Awash Bank')), DropdownMenuItem(value: 'Dashen Bank', child: Text('Dashen Bank')), DropdownMenuItem(value: 'Bank of Abyssinia', child: Text('Bank of Abyssinia'))], onChanged: (v) => setModal(() => provider = v ?? 'Telebirr')),
            const SizedBox(height: 10),
            TextFormField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Customer name'), validator: (v) => (v == null || v.trim().length < 2) ? 'Enter customer name.' : null),
            const SizedBox(height: 10),
            TextFormField(controller: amountCtrl, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Amount (ETB)'), validator: (v) { final n = double.tryParse((v ?? '').trim()); if (n == null || n <= 0) return 'Enter a valid amount.'; return null; }),
            const SizedBox(height: 16),
            SizedBox(width: double.infinity, height: 50, child: ElevatedButton(onPressed: () { if (formKey.currentState!.validate()) Navigator.pop(ctx, true); }, child: const Text('Create simulated transfer'))),
          ])),
        );
      }),
    );
    if (ok != true) return;
    ref.read(paymentsProvider.notifier).simulateIncoming(providerLabel: provider, customerName: nameCtrl.text.trim(), amount: double.parse(amountCtrl.text.trim()), branchId: user.branchId, branchName: user.branchName);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Simulated test transfer added.'), backgroundColor: AppColors.primaryDark));
  }
}

class _HeaderCard extends StatelessWidget {
  const _HeaderCard({required this.isDark, required this.isCashier, required this.branchName, required this.total, required this.unclaimed, required this.claimed, required this.refreshing, required this.onRefresh, required this.onSimulate});
  final bool isDark; final bool isCashier; final String branchName; final double total; final int unclaimed; final int claimed; final bool refreshing; final VoidCallback onRefresh; final VoidCallback onSimulate;
  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(18),
      color: isDark ? AppColors.darkSurface : AppColors.primaryLight,
      borderColor: isDark ? AppColors.darkBorder : const Color(0xFFBFE8D8),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Incoming Payments', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: isDark ? Colors.white : AppColors.navy, letterSpacing: -0.3)),
            const SizedBox(height: 4),
            Text(isCashier ? '$branchName · confirm before handing over goods' : 'Confirm against this verified list, never a screenshot.', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
          ])),
          IconButton(onPressed: refreshing ? null : onRefresh, icon: refreshing ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.refresh_rounded)),
        ]),
        const SizedBox(height: 14),
        Wrap(spacing: 10, runSpacing: 10, children: [
          _metric('Total received', AppFormatters.etb(total), AppColors.primaryDark),
          _metric('Unclaimed', '$unclaimed', AppColors.warning),
          _metric('Claimed', '$claimed', AppColors.success),
        ]),
        const SizedBox(height: 14),
        Align(alignment: Alignment.centerLeft, child: OutlinedButton.icon(onPressed: onSimulate, icon: const Icon(Icons.add_alert_outlined), label: const Text('Simulate test transfer'))),
      ]),
    );
  }
  Widget _metric(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.border)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary, fontWeight: FontWeight.w600)),
        const SizedBox(height: 4),
        Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: color)),
      ]),
    );
  }
}

class _PaymentTile extends StatelessWidget {
  const _PaymentTile({required this.payment, required this.isDark, required this.isCashier, required this.onView, required this.onClaim});
  final PaymentTransaction payment; final bool isDark; final bool isCashier; final VoidCallback onView; final VoidCallback? onClaim;
  @override
  Widget build(BuildContext context) {
    final p = payment;
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          ProviderAvatar(provider: p.provider.label, size: 46),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text(p.customerName, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: isDark ? Colors.white : AppColors.navy))),
              const SizedBox(width: 8),
              Text(AppFormatters.etb(p.amount), style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: isDark ? Colors.white : AppColors.navy)),
            ]),
            const SizedBox(height: 2),
            Text('${p.provider.label} · Ref ${p.referenceShort} · ${AppFormatters.relativeTime(p.receivedAt)}', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
          ])),
        ]),
        const SizedBox(height: 10),
        Wrap(spacing: 8, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
          const StatusBadge(label: 'Verified', type: StatusBadgeType.verified, icon: Icons.verified_outlined),
          StatusBadge(label: p.isClaimed ? 'Claimed' : 'Unclaimed', type: p.isClaimed ? StatusBadgeType.claimed : StatusBadgeType.unclaimed, icon: p.isClaimed ? Icons.check_circle_outline : Icons.schedule_rounded),
          if (p.isSimulatedTest) const StatusBadge(label: 'TEST', type: StatusBadgeType.pending, icon: Icons.science_outlined),
          Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5), decoration: BoxDecoration(color: isDark ? AppColors.darkSurfaceAlt : AppColors.muted, borderRadius: BorderRadius.circular(999)), child: Text(p.branchName, style: const TextStyle(fontSize: 10, color: AppColors.textSecondary, fontWeight: FontWeight.w600))),
        ]),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: OutlinedButton(onPressed: onView, child: const Text('Details'))),
          const SizedBox(width: 10),
          Expanded(child: ElevatedButton(onPressed: onClaim, child: Text(p.isClaimed ? 'Claimed' : 'Claim'))),
        ]),
        if (isCashier) const Padding(padding: EdgeInsets.only(top: 8), child: Text('Owner balance hidden', style: TextStyle(fontSize: 11, color: AppColors.textSecondary))),
      ]),
    );
  }
}
