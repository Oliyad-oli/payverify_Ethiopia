import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/app_colors.dart';
import '../../core/formatters/app_formatters.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/empty_state.dart';
import '../../domain/models/app_user.dart';
import '../../domain/models/cashbook_entry.dart';
import '../../shared/providers/cashbook_provider.dart';

class CashbookScreen extends ConsumerStatefulWidget {
  const CashbookScreen({super.key, required this.user});
  final AppUser user;

  @override
  ConsumerState<CashbookScreen> createState() => _CashbookScreenState();
}

class _CashbookScreenState extends ConsumerState<CashbookScreen> {
  String _filter = 'All';

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final user = widget.user;
    final all = ref.watch(cashbookProvider);
    final scoped = user.role.name == 'owner'
        ? all
        : all.where((e) => e.branchId == user.branchId).toList();

    final transferTotal = scoped
        .where((e) => e.entryType == CashbookEntryType.transfer)
        .fold<double>(0, (s, e) => s + e.amount);
    final cashTotal = scoped
        .where((e) => e.entryType == CashbookEntryType.cashSale)
        .fold<double>(0, (s, e) => s + e.amount);
    final expenseTotal = scoped
        .where((e) => e.entryType == CashbookEntryType.expense)
        .fold<double>(0, (s, e) => s + e.amount);
    final net = transferTotal + cashTotal - expenseTotal;

    final filtered = scoped.where((e) {
      switch (_filter) {
        case 'Transfers':
          return e.entryType == CashbookEntryType.transfer;
        case 'Cash sales':
          return e.entryType == CashbookEntryType.cashSale;
        case 'Expenses':
          return e.entryType == CashbookEntryType.expense;
        default:
          return true;
      }
    }).toList();

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openAddEntry(context),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Cashbook',
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color: isDark ? Colors.white : AppColors.navy,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            user.role.name == 'owner'
                ? 'All branches · manual sales + verified transfers'
                : '${user.branchName} · manual sales + verified transfers',
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, c) {
              final wide = c.maxWidth > 700;
              final cards = [
                _SummaryCard(
                  label: 'Transfers',
                  value: AppFormatters.etb(transferTotal),
                  color: AppColors.primaryDark,
                  icon: Icons.swap_horiz_rounded,
                ),
                _SummaryCard(
                  label: 'Cash Sales',
                  value: AppFormatters.etb(cashTotal),
                  color: AppColors.info,
                  icon: Icons.payments_outlined,
                ),
                _SummaryCard(
                  label: 'Expenses',
                  value: AppFormatters.etb(expenseTotal),
                  color: AppColors.error,
                  icon: Icons.remove_circle_outline,
                ),
                _SummaryCard(
                  label: 'Net Total',
                  value: AppFormatters.etb(net),
                  color: AppColors.navy,
                  icon: Icons.account_balance_wallet_outlined,
                ),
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
          const SizedBox(height: 16),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final f in const [
                  'All',
                  'Transfers',
                  'Cash sales',
                  'Expenses',
                ])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(f),
                      selected: _filter == f,
                      onSelected: (_) => setState(() => _filter = f),
                      selectedColor: AppColors.primary,
                      labelStyle: TextStyle(
                        color: _filter == f
                            ? Colors.white
                            : AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                      side: const BorderSide(color: AppColors.border),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (filtered.isEmpty)
            const AppCard(
              padding: EdgeInsets.all(8),
              child: EmptyState(
                icon: Icons.menu_book_outlined,
                title: 'No cashbook entries',
                message: 'Add a manual cash sale or expense to get started.',
              ),
            )
          else
            ...filtered.map(
              (e) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _CashbookTile(entry: e),
              ),
            ),
          const SizedBox(height: 72),
        ],
      ),
    );
  }

  Future<void> _openAddEntry(BuildContext context) async {
    final desc = TextEditingController();
    final amount = TextEditingController();
    final referenceController = TextEditingController();
    CashbookEntryType type = CashbookEntryType.cashSale;
    final formKey = GlobalKey<FormState>();
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModal) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                0,
                20,
                20 + MediaQuery.of(ctx).viewInsets.bottom,
              ),
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Add manual entry',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: ChoiceChip(
                            label: const Text('Cash sale'),
                            selected: type == CashbookEntryType.cashSale,
                            onSelected: (_) => setModal(
                              () => type = CashbookEntryType.cashSale,
                            ),
                            selectedColor: AppColors.primary,
                            labelStyle: TextStyle(
                              color: type == CashbookEntryType.cashSale
                                  ? Colors.white
                                  : AppColors.textSecondary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ChoiceChip(
                            label: const Text('Expense'),
                            selected: type == CashbookEntryType.expense,
                            onSelected: (_) => setModal(
                              () => type = CashbookEntryType.expense,
                            ),
                            selectedColor: AppColors.error,
                            labelStyle: TextStyle(
                              color: type == CashbookEntryType.expense
                                  ? Colors.white
                                  : AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: desc,
                      decoration: const InputDecoration(
                        labelText: 'Description',
                      ),
                      validator: (v) => (v == null || v.trim().length < 3)
                          ? 'Enter a description (min 3 chars).'
                          : null,
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: amount,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Amount (ETB)',
                      ),
                      validator: (v) {
                        final n = double.tryParse((v ?? '').trim());
                        if (n == null || n <= 0) {
                          return 'Enter a valid amount.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: referenceController,
                      decoration: const InputDecoration(
                        labelText: 'Reference (optional)',
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: () {
                          if (formKey.currentState!.validate()) {
                            Navigator.pop(ctx, true);
                          }
                        },
                        child: const Text('Save entry'),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
    if (saved != true) return;
    ref
        .read(cashbookProvider.notifier)
        .addManualEntry(
          description: desc.text,
          amount: double.parse(amount.text.trim()),
          type: type,
          user: widget.user,
          reference: referenceController.text,
        );
    if (!mounted) return;
    ScaffoldMessenger.of(this.context).showSnackBar(
      SnackBar(
        content: Text(
          type == CashbookEntryType.expense
              ? 'Expense added'
              : 'Cash sale added',
        ),
        backgroundColor: AppColors.primaryDark,
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });
  final String label;
  final String value;
  final Color color;
  final IconData icon;
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: color),
              const Spacer(),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: isDark ? Colors.white : AppColors.navy,
            ),
          ),
        ],
      ),
    );
  }
}

class _CashbookTile extends StatelessWidget {
  const _CashbookTile({required this.entry});
  final CashbookEntry entry;
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isExpense = entry.entryType == CashbookEntryType.expense;
    final isTransfer = entry.entryType == CashbookEntryType.transfer;
    final color = isExpense
        ? AppColors.error
        : (isTransfer ? AppColors.primaryDark : AppColors.info);
    final sign = isExpense ? '-' : '+';
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              isExpense
                  ? Icons.remove_circle_outline
                  : (isTransfer
                        ? Icons.verified_outlined
                        : Icons.payments_outlined),
              color: color,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.description,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: isDark ? Colors.white : AppColors.navy,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${entry.methodLabel} · ${entry.reference} · ${AppFormatters.relativeTime(entry.date)}',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
                Text(
                  '${entry.branchName} · ${entry.recordedBy}',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '$sign${AppFormatters.etb(entry.amount)}',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
