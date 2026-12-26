class ReconciliationRecord {
  const ReconciliationRecord({
    required this.id,
    required this.date,
    required this.branchId,
    required this.branchName,
    required this.verifiedTransfers,
    required this.cashSales,
    required this.expenses,
    required this.recordedSales,
    required this.expectedClosing,
    required this.actualCashCount,
    required this.difference,
    required this.status,
    required this.completedBy,
    required this.completedAt,
    this.notes,
  });

  final String id;
  final DateTime date;
  final String branchId;
  final String branchName;
  final double verifiedTransfers;
  final double cashSales;
  final double expenses;
  final double recordedSales;
  final double expectedClosing;
  final double actualCashCount;
  final double difference;
  final String status; // matched | discrepancy | pending
  final String completedBy;
  final DateTime completedAt;
  final String? notes;
}
