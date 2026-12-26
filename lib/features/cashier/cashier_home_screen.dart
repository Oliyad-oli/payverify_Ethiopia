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
import '../../shared/providers/payments_provider.dart';

class CashierHomeScreen extends ConsumerWidget {
  const CashierHomeScreen({super.key, required this.user});
  final AppUser user;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final all = ref.watch(paymentsProvider);
    final scoped = all.where((p) => p.branchId == user.branchId).toList();
    final unclaimed = scoped.where((p) => !p.isClaimed).toList();
    final claimed = scoped.where((p) => p.isClaimed).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Cashier Desk',
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w800,
            color: isDark ? Colors.white : AppColors.navy,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '${user.branchName} · ${user.name}',
          style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 16),
        AppCard(
          padding: const EdgeInsets.all(18),
          color: isDark ? AppColors.darkSurface : AppColors.primaryLight,
          borderColor: isDark ? AppColors.darkBorder : const Color(0xFFBFE8D8),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Ready to claim',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${unclaimed.length}',
                      style: const TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primaryDark,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${claimed.length} claimed today · owner balance hidden',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.verified_user_outlined,
                  color: AppColors.primaryDark,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          height: 48,
          child: OutlinedButton.icon(
            onPressed: () {
              ref.read(paymentsProvider.notifier).simulateIncoming(
                providerLabel: 'Telebirr',
                customerName: 'Walk-in Customer',
                amount: 500,
                branchId: user.branchId,
                branchName: user.branchName,
              );
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Simulated test payment added (TEST)'),
                  backgroundColor: AppColors.primaryDark,
                ),
              );
            },
            icon: const Icon(Icons.add_alert_outlined),
            label: const Text('Simulate test payment'),
          ),
        ),
        const SizedBox(height: 18),
        Text(
          'Incoming verified payments',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: isDark ? Colors.white : AppColors.navy,
          ),
        ),
        const SizedBox(height: 10),
        if (unclaimed.isEmpty)
          const AppCard(
            padding: EdgeInsets.all(8),
            child: EmptyState(
              icon: Icons.check_circle_outline,
              title: 'No unclaimed payments',
              message: 'New verified payments will appear here.',
            ),
          )
        else
          ...unclaimed.map(
            (p) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _CashierPaymentCard(payment: p, user: user),
            ),
          ),
        const SizedBox(height: 10),
        Text(
          'Claimed history',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: isDark ? Colors.white : AppColors.navy,
          ),
        ),
        const SizedBox(height: 10),
        if (claimed.isEmpty)
          const AppCard(
            padding: EdgeInsets.all(14),
            child: Text(
              'No claimed payments yet.',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          )
        else
          ...claimed.map(
            (p) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _ClaimedHistoryTile(payment: p),
            ),
          ),
      ],
    );
  }
}

class _CashierPaymentCard extends ConsumerWidget {
  const _CashierPaymentCard({required this.payment, required this.user});
  final PaymentTransaction payment;
  final AppUser user;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ProviderAvatar(provider: payment.provider.label, size: 48),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      payment.provider.label,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: isDark ? Colors.white : AppColors.navy,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${payment.customerName} · ${AppFormatters.relativeTime(payment.receivedAt)}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const StatusBadge(
                label: 'Verified',
                type: StatusBadgeType.verified,
                icon: Icons.verified_outlined,
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            AppFormatters.etb(payment.amount),
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w800,
              color: isDark ? Colors.white : AppColors.navy,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Ref ${payment.referenceShort} · ${payment.branchName}',
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _showDetails(context, ref, payment, user),
                  child: const Text('Details'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton(
                  onPressed: () => _claim(context, ref, payment, user),
                  child: const Text('Mark as Claimed'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showDetails(
    BuildContext context,
    WidgetRef ref,
    PaymentTransaction p,
    AppUser user,
  ) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Payment details',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 14),
              _row('Amount', AppFormatters.etb(p.amount)),
              _row('Provider', p.provider.label),
              _row('Customer', p.customerName),
              _row('Reference', p.reference),
              _row('Time', AppFormatters.receiptDateTime(p.receivedAt)),
              _row('Branch', p.branchName),
              _row('Status', p.isClaimed ? 'Claimed' : 'Verified / Unclaimed'),
              const SizedBox(height: 14),
              if (!p.isClaimed)
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(ctx);
                      _claim(context, ref, p, user);
                    },
                    child: const Text('Mark as Claimed'),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _row(String k, String v) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(
      children: [
        SizedBox(
          width: 100,
          child: Text(
            k,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
            ),
          ),
        ),
        Expanded(
          child: Text(
            v,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
          ),
        ),
      ],
    ),
  );
  void _claim(
    BuildContext context,
    WidgetRef ref,
    PaymentTransaction p,
    AppUser user,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirm claim'),
        content: Text(
          'Claim ${AppFormatters.etb(p.amount)} from ${p.customerName}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Claim'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    final result = ref
        .read(paymentsProvider.notifier)
        .claimPayment(paymentId: p.id, user: user);
    if (!context.mounted) return;
    if (!result.ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.error ?? 'Already claimed'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Claimed ${AppFormatters.etb(p.amount)} successfully'),
        backgroundColor: AppColors.primaryDark,
      ),
    );
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Receipt shortcut'),
        content: Text(
          'Receipt generation is available in Module 9.\n\n${p.customerName} · ${AppFormatters.etb(p.amount)} · Ref ${p.referenceShort}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}

class _ClaimedHistoryTile extends StatelessWidget {
  const _ClaimedHistoryTile({required this.payment});
  final PaymentTransaction payment;
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          ProviderAvatar(provider: payment.provider.label, size: 40),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  payment.customerName,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: isDark ? Colors.white : AppColors.navy,
                  ),
                ),
                Text(
                  '${payment.provider.label} · Ref ${payment.referenceShort}',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                AppFormatters.etb(payment.amount),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: isDark ? Colors.white : AppColors.navy,
                ),
              ),
              const SizedBox(height: 4),
              const StatusBadge(
                label: 'Claimed',
                type: StatusBadgeType.claimed,
                icon: Icons.check_circle_outline,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
