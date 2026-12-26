import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/reconciliation_record.dart';

class ReconciliationNotifier extends Notifier<List<ReconciliationRecord>> {
  @override
  List<ReconciliationRecord> build() => const [];

  void add(ReconciliationRecord record) {
    state = [record, ...state];
  }
}

final reconciliationProvider =
    NotifierProvider<ReconciliationNotifier, List<ReconciliationRecord>>(
  ReconciliationNotifier.new,
);
