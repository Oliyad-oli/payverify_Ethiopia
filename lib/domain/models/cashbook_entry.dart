enum CashbookEntryType { transfer, cashSale, expense }

class CashbookEntry {
  const CashbookEntry({
    required this.id,
    required this.date,
    required this.description,
    required this.methodLabel,
    required this.reference,
    required this.amount,
    required this.entryType,
    required this.branchId,
    required this.branchName,
    required this.recordedBy,
    this.sourcePaymentId,
  });

  final String id;
  final DateTime date;
  final String description;
  final String methodLabel;
  final String reference;
  final double amount;
  final CashbookEntryType entryType;
  final String branchId;
  final String branchName;
  final String recordedBy;
  final String? sourcePaymentId;
}
