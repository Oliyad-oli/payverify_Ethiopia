import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/mock/mock_dashboard_data.dart';
import '../../domain/models/app_user.dart';
import '../../domain/models/cashbook_entry.dart';

class CashbookNotifier extends Notifier<List<CashbookEntry>> {
  @override
  List<CashbookEntry> build() {
    final items = MockDashboardData.cashbook();
    items.sort((a, b) => b.date.compareTo(a.date));
    return items;
  }

  void addManualEntry({
    required String description,
    required double amount,
    required CashbookEntryType type,
    required AppUser user,
    String? reference,
  }) {
    final now = DateTime.now();
    final prefix = type == CashbookEntryType.expense ? 'EXP' : 'CASH';
    final entry = CashbookEntry(
      id: 'cb-manual-${now.millisecondsSinceEpoch}',
      date: now,
      description: description.trim(),
      methodLabel: type == CashbookEntryType.expense ? 'Expense' : 'Cash',
      reference: (reference == null || reference.trim().isEmpty)
          ? '$prefix-${now.millisecondsSinceEpoch % 100000}'
          : reference.trim(),
      amount: amount,
      entryType: type,
      branchId: user.branchId,
      branchName: user.branchName,
      recordedBy: user.name,
    );
    state = [entry, ...state]..sort((a, b) => b.date.compareTo(a.date));
  }
}

final cashbookProvider =
    NotifierProvider<CashbookNotifier, List<CashbookEntry>>(
      CashbookNotifier.new,
    );
