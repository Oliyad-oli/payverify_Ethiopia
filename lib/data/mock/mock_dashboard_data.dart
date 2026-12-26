import '../../domain/models/branch.dart';
import '../../domain/models/business_profile.dart';
import '../../domain/models/cashbook_entry.dart';
import '../../domain/models/payment.dart';

class MockDashboardData {
  MockDashboardData._();

  static const business = BusinessProfile(
    name: 'Selam Pharmacy',
    type: 'Pharmacy',
    ownerName: 'Oliad Dandena',
    phone: '+251 911 234 567',
    email: 'owner@selampharmacy.et',
    location: 'Shoa Ber Road, Opposite Ras Hotel',
    city: 'Harar',
    enabledProviders: ['Telebirr', 'CBE Birr', 'CBE', 'Awash Bank', 'Dashen Bank', 'Bank of Abyssinia'],
    openingCashBalance: 3500,
    ownerBankBalance: 248650,
    activePlan: 'business',
    trialDaysRemaining: 14,
  );

  static const branches = <Branch>[
    Branch(id: 'br-harar-main', name: 'Harar Main Branch', city: 'Harar', location: 'Shoa Ber Road, Opposite Ras Hotel', managerId: 'st-mgr-1', managerName: 'Tigist Bekele', receivingPhone: '+251 911 452 810', countersCount: 2, dailySalesTarget: 20000, status: 'active'),
    Branch(id: 'br-diredawa', name: 'Dire Dawa Kezira', city: 'Dire Dawa', location: 'Kezira Square, Ground Floor', managerId: 'st-mgr-2', managerName: 'Samuel Girma', receivingPhone: '+251 915 708 324', countersCount: 2, dailySalesTarget: 15000, status: 'active'),
    Branch(id: 'br-haramaya', name: 'Haramaya Town Counter', city: 'Haramaya', location: 'University Gate Junction', managerId: 'st-mgr-3', managerName: 'Fatiya Ahmed', receivingPhone: '+251 922 119 405', countersCount: 1, dailySalesTarget: 9000, status: 'active'),
  ];

  static List<PaymentTransaction> payments() {
    final now = DateTime.now();
    DateTime mins(int m) => now.subtract(Duration(minutes: m));
    DateTime hrs(num h) => now.subtract(Duration(minutes: (h * 60).round()));

    return [
      PaymentTransaction(id: 'pay-1001', receiptNumber: 'PV-2026-0419', provider: PaymentProvider.telebirr, senderCode: '127', customerName: 'Abebe K.', senderPhoneMasked: '+251 911 ••42', amount: 750, reference: 'CI26122594F2A', referenceShort: '4F2A', receivedAt: mins(1), branchId: 'br-harar-main', branchName: 'Harar Main Branch', claimStatus: ClaimStatus.unclaimed, note: 'Prescription medicines — Counter 1'),
      PaymentTransaction(id: 'pay-1002', receiptNumber: 'PV-2026-0418', provider: PaymentProvider.cbeBirr, senderCode: 'CBEBirr', customerName: 'Hanna T.', senderPhoneMasked: '+251 912 ••81', amount: 1200, reference: 'FT26122589C71', referenceShort: '9C71', receivedAt: mins(4), branchId: 'br-harar-main', branchName: 'Harar Main Branch', claimStatus: ClaimStatus.claimed, claimedById: 'st-cash-1', claimedByName: 'Yonas Tadesse', claimedAt: mins(3)),
      PaymentTransaction(id: 'pay-1003', receiptNumber: 'PV-2026-0417', provider: PaymentProvider.telebirr, senderCode: '127', customerName: 'Dawit M.', senderPhoneMasked: '+251 913 ••19', amount: 320, reference: 'CI26122562B08', referenceShort: '2B08', receivedAt: mins(11), branchId: 'br-harar-main', branchName: 'Harar Main Branch', claimStatus: ClaimStatus.claimed, claimedById: 'st-cash-1', claimedByName: 'Yonas Tadesse', claimedAt: mins(9)),
      PaymentTransaction(id: 'pay-1004', receiptNumber: 'PV-2026-0416', provider: PaymentProvider.cbeBirr, senderCode: 'CBEBirr', customerName: 'Meron A.', senderPhoneMasked: '+251 920 ••67', amount: 2050, reference: 'FT26122577D13', referenceShort: '7D13', receivedAt: mins(24), branchId: 'br-harar-main', branchName: 'Harar Main Branch', claimStatus: ClaimStatus.claimed, claimedById: 'st-cash-2', claimedByName: 'Betelhem Alemu', claimedAt: mins(22)),
      PaymentTransaction(id: 'pay-1005', receiptNumber: 'PV-2026-0415', provider: PaymentProvider.awashBank, senderCode: 'AwashBank', customerName: 'Bereket S.', senderPhoneMasked: '+251 911 ••08', amount: 1850, reference: 'AW2612253K91M', referenceShort: 'K91M', receivedAt: mins(42), branchId: 'br-harar-main', branchName: 'Harar Main Branch', claimStatus: ClaimStatus.unclaimed, note: 'Infant formula & vitamins'),
      PaymentTransaction(id: 'pay-1006', receiptNumber: 'PV-2026-0414', provider: PaymentProvider.telebirr, senderCode: '127', customerName: 'Selamawit D.', senderPhoneMasked: '+251 918 ••53', amount: 480, reference: 'CI2612255H38P', referenceShort: 'H38P', receivedAt: mins(55), branchId: 'br-harar-main', branchName: 'Harar Main Branch', claimStatus: ClaimStatus.claimed, claimedById: 'st-cash-1', claimedByName: 'Yonas Tadesse', claimedAt: mins(52)),
      PaymentTransaction(id: 'pay-1007', receiptNumber: 'PV-2026-0413', provider: PaymentProvider.dashenBank, senderCode: 'DashenBank', customerName: 'Robel G.', senderPhoneMasked: '+251 915 ••90', amount: 2400, reference: 'DS2612254N62V', referenceShort: 'N62V', receivedAt: hrs(1.2), branchId: 'br-harar-main', branchName: 'Harar Main Branch', claimStatus: ClaimStatus.claimed, claimedById: 'st-cash-2', claimedByName: 'Betelhem Alemu', claimedAt: hrs(1.1)),
      PaymentTransaction(id: 'pay-1008', receiptNumber: 'PV-2026-0412', provider: PaymentProvider.cbe, senderCode: 'CBE', customerName: 'Fatuma H.', senderPhoneMasked: '+251 922 ••11', amount: 3100, reference: 'CBE2612258P44Q', referenceShort: 'P44Q', receivedAt: hrs(2.0), branchId: 'br-harar-main', branchName: 'Harar Main Branch', claimStatus: ClaimStatus.claimed, claimedById: 'st-cash-1', claimedByName: 'Yonas Tadesse', claimedAt: hrs(1.9)),
      PaymentTransaction(id: 'pay-1009', receiptNumber: 'PV-2026-0411', provider: PaymentProvider.telebirr, senderCode: '127', customerName: 'Nuru A.', senderPhoneMasked: '+251 910 ••77', amount: 650, reference: 'CI2612251R20L', referenceShort: 'R20L', receivedAt: hrs(2.8), branchId: 'br-harar-main', branchName: 'Harar Main Branch', claimStatus: ClaimStatus.unclaimed),
      PaymentTransaction(id: 'pay-1010', receiptNumber: 'PV-2026-0410', provider: PaymentProvider.cbeBirr, senderCode: 'CBEBirr', customerName: 'Liya M.', senderPhoneMasked: '+251 914 ••35', amount: 980, reference: 'FT2612256S55K', referenceShort: 'S55K', receivedAt: hrs(3.2), branchId: 'br-harar-main', branchName: 'Harar Main Branch', claimStatus: ClaimStatus.claimed, claimedById: 'st-cash-2', claimedByName: 'Betelhem Alemu', claimedAt: hrs(3.1)),
      PaymentTransaction(id: 'pay-1011', receiptNumber: 'PV-2026-0409', provider: PaymentProvider.boa, senderCode: 'BOA', customerName: 'Khalid O.', senderPhoneMasked: '+251 927 ••64', amount: 4200, reference: 'BOA2612259T18Z', referenceShort: 'T18Z', receivedAt: hrs(4.0), branchId: 'br-harar-main', branchName: 'Harar Main Branch', claimStatus: ClaimStatus.claimed, claimedById: 'st-cash-1', claimedByName: 'Yonas Tadesse', claimedAt: hrs(3.8)),
      PaymentTransaction(id: 'pay-1012', receiptNumber: 'PV-2026-0408', provider: PaymentProvider.telebirr, senderCode: '127', customerName: 'Sara B.', senderPhoneMasked: '+251 911 ••22', amount: 470, reference: 'CI2612250U77J', referenceShort: 'U77J', receivedAt: hrs(4.5), branchId: 'br-harar-main', branchName: 'Harar Main Branch', claimStatus: ClaimStatus.claimed, claimedById: 'st-cash-2', claimedByName: 'Betelhem Alemu', claimedAt: hrs(4.4)),
      // Cross-branch
      PaymentTransaction(id: 'pay-2001', receiptNumber: 'PV-2026-0501', provider: PaymentProvider.telebirr, senderCode: '127', customerName: 'Hassan I.', senderPhoneMasked: '+251 915 ••03', amount: 1350, reference: 'CI261225DD101', referenceShort: 'D101', receivedAt: mins(20), branchId: 'br-diredawa', branchName: 'Dire Dawa Kezira', claimStatus: ClaimStatus.claimed, claimedById: 'st-cash-3', claimedByName: 'Kedir Mohammed', claimedAt: mins(18)),
      PaymentTransaction(id: 'pay-2002', receiptNumber: 'PV-2026-0502', provider: PaymentProvider.cbe, senderCode: 'CBE', customerName: 'Mimi R.', senderPhoneMasked: '+251 913 ••56', amount: 2800, reference: 'CBE261225DD102', referenceShort: 'D102', receivedAt: hrs(1.5), branchId: 'br-diredawa', branchName: 'Dire Dawa Kezira', claimStatus: ClaimStatus.unclaimed),
      PaymentTransaction(id: 'pay-3001', receiptNumber: 'PV-2026-0601', provider: PaymentProvider.telebirr, senderCode: '127', customerName: 'Amina J.', senderPhoneMasked: '+251 922 ••88', amount: 560, reference: 'CI261225HR201', referenceShort: 'H201', receivedAt: mins(35), branchId: 'br-haramaya', branchName: 'Haramaya Town Counter', claimStatus: ClaimStatus.claimed, claimedById: 'st-mgr-3', claimedByName: 'Fatiya Ahmed', claimedAt: mins(30)),
    ];
  }

  static List<CashbookEntry> cashbook() {
    final now = DateTime.now();
    final txs = payments();
    final transferEntries = txs.map((p) => CashbookEntry(
      id: 'cb-tx-${p.id}',
      date: p.receivedAt,
      description: '${p.customerName} — Verified transfer',
      methodLabel: p.provider.label,
      reference: '****${p.referenceShort}',
      amount: p.amount,
      entryType: CashbookEntryType.transfer,
      branchId: p.branchId,
      branchName: p.branchName,
      recordedBy: 'Auto-synced',
      sourcePaymentId: p.id,
    ));
    return [
      ...transferEntries,
      CashbookEntry(id: 'cb-cash-1', date: now.subtract(const Duration(minutes: 35)), description: 'Walk-in OTC medicine sales (Counter 1)', methodLabel: 'Cash', reference: 'CASH-0142', amount: 1450, entryType: CashbookEntryType.cashSale, branchId: 'br-harar-main', branchName: 'Harar Main Branch', recordedBy: 'Tigist Bekele'),
      CashbookEntry(id: 'cb-cash-2', date: now.subtract(const Duration(hours: 2, minutes: 12)), description: 'Afternoon counter cash batch', methodLabel: 'Cash', reference: 'CASH-0141', amount: 1650, entryType: CashbookEntryType.cashSale, branchId: 'br-diredawa', branchName: 'Dire Dawa Kezira', recordedBy: 'Samuel Girma'),
      CashbookEntry(id: 'cb-cash-3', date: now.subtract(const Duration(hours: 3, minutes: 30)), description: 'Student health kit cash sales', methodLabel: 'Cash', reference: 'CASH-0140', amount: 1100, entryType: CashbookEntryType.cashSale, branchId: 'br-haramaya', branchName: 'Haramaya Town Counter', recordedBy: 'Fatiya Ahmed'),
      CashbookEntry(id: 'cb-exp-1', date: now.subtract(const Duration(hours: 3)), description: 'Thermal receipt paper rolls (5 pack)', methodLabel: 'Expense', reference: 'EXP-0038', amount: 450, entryType: CashbookEntryType.expense, branchId: 'br-harar-main', branchName: 'Harar Main Branch', recordedBy: 'Tigist Bekele'),
    ];
  }
}

class AnalyticsPoint {
  const AnalyticsPoint({required this.label, required this.telebirr, required this.cbeBirr, required this.bank, required this.total});
  final String label;
  final double telebirr;
  final double cbeBirr;
  final double bank;
  final double total;
}

class MockAnalyticsData {
  MockAnalyticsData._();

  static const today = <AnalyticsPoint>[
    AnalyticsPoint(label: '08:00', telebirr: 620, cbeBirr: 450, bank: 0, total: 1070),
    AnalyticsPoint(label: '10:00', telebirr: 1450, cbeBirr: 960, bank: 2150, total: 4560),
    AnalyticsPoint(label: '12:00', telebirr: 890, cbeBirr: 1200, bank: 3100, total: 5190),
    AnalyticsPoint(label: '14:00', telebirr: 1250, cbeBirr: 850, bank: 2400, total: 4500),
    AnalyticsPoint(label: '16:00', telebirr: 750, cbeBirr: 1200, bank: 1850, total: 3800),
    AnalyticsPoint(label: '18:00', telebirr: 1120, cbeBirr: 980, bank: 1200, total: 3300),
  ];

  static const week = <AnalyticsPoint>[
    AnalyticsPoint(label: 'Mon', telebirr: 5800, cbeBirr: 4900, bank: 6200, total: 16900),
    AnalyticsPoint(label: 'Tue', telebirr: 6400, cbeBirr: 5100, bank: 7100, total: 18600),
    AnalyticsPoint(label: 'Wed', telebirr: 5200, cbeBirr: 4300, bank: 5800, total: 15300),
    AnalyticsPoint(label: 'Thu', telebirr: 7100, cbeBirr: 6200, bank: 8400, total: 21700),
    AnalyticsPoint(label: 'Fri', telebirr: 8900, cbeBirr: 7400, bank: 9600, total: 25900),
    AnalyticsPoint(label: 'Sat', telebirr: 7600, cbeBirr: 6100, bank: 6900, total: 20600),
    AnalyticsPoint(label: 'Sun', telebirr: 4750, cbeBirr: 4210, bank: 9490, total: 18450),
  ];

  static const month = <AnalyticsPoint>[
    AnalyticsPoint(label: 'Wk 1', telebirr: 36400, cbeBirr: 31200, bank: 44800, total: 112400),
    AnalyticsPoint(label: 'Wk 2', telebirr: 41200, cbeBirr: 35600, bank: 49100, total: 125900),
    AnalyticsPoint(label: 'Wk 3', telebirr: 38900, cbeBirr: 33400, bank: 52300, total: 124600),
    AnalyticsPoint(label: 'Wk 4', telebirr: 45750, cbeBirr: 38210, bank: 58490, total: 142450),
  ];
}
