enum PaymentProvider {
  telebirr('Telebirr'),
  cbeBirr('CBE Birr'),
  cbe('CBE'),
  awashBank('Awash Bank'),
  dashenBank('Dashen Bank'),
  boa('Bank of Abyssinia');

  const PaymentProvider(this.label);
  final String label;

  static PaymentProvider fromLabel(String value) {
    return PaymentProvider.values.firstWhere(
      (e) => e.label.toLowerCase() == value.toLowerCase(),
      orElse: () => PaymentProvider.telebirr,
    );
  }
}

enum ClaimStatus { unclaimed, claimed }

class PaymentTransaction {
  const PaymentTransaction({
    required this.id,
    required this.receiptNumber,
    required this.provider,
    required this.senderCode,
    required this.customerName,
    required this.amount,
    required this.reference,
    required this.referenceShort,
    required this.receivedAt,
    required this.branchId,
    required this.branchName,
    required this.claimStatus,
    this.senderPhoneMasked,
    this.claimedById,
    this.claimedByName,
    this.claimedAt,
    this.note,
    this.isSimulatedTest = false,
  });

  final String id;
  final String receiptNumber;
  final PaymentProvider provider;
  final String senderCode;
  final String customerName;
  final String? senderPhoneMasked;
  final double amount;
  final String reference;
  final String referenceShort;
  final DateTime receivedAt;
  final String branchId;
  final String branchName;
  final ClaimStatus claimStatus;
  final String? claimedById;
  final String? claimedByName;
  final DateTime? claimedAt;
  final String? note;
  final bool isSimulatedTest;

  bool get isClaimed => claimStatus == ClaimStatus.claimed;
}
