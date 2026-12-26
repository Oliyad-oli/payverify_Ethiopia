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

class ReceiptsScreen extends ConsumerStatefulWidget {
  const ReceiptsScreen({super.key, required this.user});
  final AppUser user;
  @override
  ConsumerState<ReceiptsScreen> createState() => _ReceiptsScreenState();
}

class _ReceiptsScreenState extends ConsumerState<ReceiptsScreen> {
  final _search = TextEditingController();
  late bool _onlyClaimed;
  @override
  void initState() {
    super.initState();
    _onlyClaimed = widget.user.role == UserRole.cashier;
  }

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
    final base = user.role == UserRole.owner
        ? all
        : all.where((p) => p.branchId == user.branchId).toList();
    final q = _search.text.trim().toLowerCase();
    final list = base.where((p) {
      if (_onlyClaimed && !p.isClaimed) return false;
      if (q.isEmpty) return true;
      return p.receiptNumber.toLowerCase().contains(q) ||
          p.reference.toLowerCase().contains(q) ||
          p.customerName.toLowerCase().contains(q) ||
          p.provider.label.toLowerCase().contains(q) ||
          (p.claimedByName ?? '').toLowerCase().contains(q);
    }).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          user.role == UserRole.cashier
              ? 'Receipts & Claimed History'
              : 'Receipts',
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w800,
            color: isDark ? Colors.white : AppColors.navy,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Search, preview, share, and print customer receipts (mock).',
          style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _search,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            hintText: 'Search receipt #, ref, customer, cashier...',
            prefixIcon: const Icon(Icons.search_rounded),
            suffixIcon: _search.text.isEmpty
                ? null
                : IconButton(
                    onPressed: () {
                      _search.clear();
                      setState(() {});
                    },
                    icon: const Icon(Icons.close_rounded),
                  ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            ChoiceChip(
              label: const Text('Claimed only'),
              selected: _onlyClaimed,
              onSelected: (_) => setState(() => _onlyClaimed = true),
              selectedColor: AppColors.primary,
              labelStyle: TextStyle(
                color: _onlyClaimed ? Colors.white : AppColors.textSecondary,
              ),
            ),
            const SizedBox(width: 8),
            ChoiceChip(
              label: const Text('All verified'),
              selected: !_onlyClaimed,
              onSelected: (_) => setState(() => _onlyClaimed = false),
              selectedColor: AppColors.primary,
              labelStyle: TextStyle(
                color: !_onlyClaimed ? Colors.white : AppColors.textSecondary,
              ),
            ),
            const Spacer(),
            Text(
              '${list.length}',
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (list.isEmpty)
          const AppCard(
            padding: EdgeInsets.all(8),
            child: EmptyState(
              icon: Icons.receipt_long_outlined,
              title: 'No receipts found',
              message: 'Claimed/verified payments will appear here for receipt preview.',
            ),
          )
        else
          ...list.map(
            (p) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AppCard(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        ProviderAvatar(provider: p.provider.label, size: 42),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                p.receiptNumber,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  color: isDark ? Colors.white : AppColors.navy,
                                ),
                              ),
                              Text(
                                '${p.customerName} · ${p.provider.label}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          AppFormatters.etb(p.amount),
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: isDark ? Colors.white : AppColors.navy,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        StatusBadge(
                          label: p.isClaimed ? 'Claimed' : 'Verified',
                          type: p.isClaimed
                              ? StatusBadgeType.claimed
                              : StatusBadgeType.verified,
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: isDark
                                ? AppColors.darkSurfaceAlt
                                : AppColors.muted,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            AppFormatters.receiptDateTime(p.receivedAt),
                            style: const TextStyle(
                              fontSize: 10,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _openReceipt(context, p),
                            icon: const Icon(
                              Icons.visibility_outlined,
                              size: 18,
                            ),
                            label: const Text('Preview'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () => _shareReceipt(context, p),
                            icon: const Icon(Icons.share_outlined, size: 18),
                            label: const Text('Share'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  void _openReceipt(BuildContext context, PaymentTransaction p) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) {
        final isDark = Theme.of(ctx).brightness == Brightness.dark;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Column(
                      children: [
                        Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            color: AppColors.primaryLight,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Icon(
                            Icons.receipt_long_outlined,
                            color: AppColors.primaryDark,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'PayVerify Ethiopia',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: isDark ? Colors.white : AppColors.navy,
                          ),
                        ),
                        const Text(
                          'Payment Receipt (Mock / 80mm preview)',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Divider(),
                  _row('Receipt No.', p.receiptNumber),
                  _row(
                    'Date/Time',
                    AppFormatters.receiptDateTime(p.receivedAt),
                  ),
                  _row('Branch', p.branchName),
                  _row('Provider', p.provider.label),
                  _row('Customer', p.customerName),
                  _row('Reference', p.reference),
                  _row('Amount', AppFormatters.etb(p.amount)),
                  _row('Status', p.isClaimed ? 'Claimed' : 'Verified'),
                  _row('Claimed by', p.claimedByName ?? '—'),
                  _row(
                    'Claimed at',
                    p.claimedAt == null
                        ? '—'
                        : AppFormatters.receiptDateTime(p.claimedAt!),
                  ),
                  const Divider(),
                  const SizedBox(height: 8),
                  const Text(
                    'Thank you for your business.',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            Navigator.pop(ctx);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Print flow placeholder (Module 9 mock).',
                                ),
                              ),
                            );
                          },
                          icon: const Icon(Icons.print_outlined),
                          label: const Text('Print'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            Navigator.pop(ctx);
                            _shareReceipt(context, p);
                          },
                          icon: const Icon(Icons.share_outlined),
                          label: const Text('Share'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _shareReceipt(BuildContext context, PaymentTransaction p) {
    final text =
        'PayVerify Receipt ${p.receiptNumber}\n${p.customerName} · ${AppFormatters.etb(p.amount)}\n${p.provider.label} · Ref ${p.reference}\n${AppFormatters.receiptDateTime(p.receivedAt)}\nStatus: ${p.isClaimed ? 'Claimed' : 'Verified'}';
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Share receipt (mock)'),
        content: SelectableText(text),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _row(String k, String v) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      children: [
        SizedBox(
          width: 110,
          child: Text(
            k,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        Expanded(
          child: Text(
            v,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    ),
  );
}
