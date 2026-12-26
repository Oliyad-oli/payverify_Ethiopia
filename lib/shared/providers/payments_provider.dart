import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/mock/mock_dashboard_data.dart';
import '../../domain/models/app_user.dart';
import '../../domain/models/payment.dart';

class PaymentsNotifier extends Notifier<List<PaymentTransaction>> {
  @override
  List<PaymentTransaction> build() => MockDashboardData.payments();

  ({bool ok, String? error, PaymentTransaction? updated}) claimPayment({
    required String paymentId,
    required AppUser user,
  }) {
    final idx = state.indexWhere((p) => p.id == paymentId);
    if (idx == -1) {
      return (ok: false, error: 'Payment not found.', updated: null);
    }
    final p = state[idx];
    if (p.isClaimed) {
      return (
        ok: false,
        error:
            'This payment was already claimed by ${p.claimedByName ?? "another cashier"}.',
        updated: null,
      );
    }
    final updated = PaymentTransaction(
      id: p.id,
      receiptNumber: p.receiptNumber,
      provider: p.provider,
      senderCode: p.senderCode,
      customerName: p.customerName,
      senderPhoneMasked: p.senderPhoneMasked,
      amount: p.amount,
      reference: p.reference,
      referenceShort: p.referenceShort,
      receivedAt: p.receivedAt,
      branchId: p.branchId,
      branchName: p.branchName,
      claimStatus: ClaimStatus.claimed,
      claimedById: user.id,
      claimedByName: user.name,
      claimedAt: DateTime.now(),
      note: p.note,
      isSimulatedTest: p.isSimulatedTest,
    );
    final next = [...state];
    next[idx] = updated;
    state = next;
    return (ok: true, error: null, updated: updated);
  }

  PaymentTransaction simulateIncoming({
    required String providerLabel,
    required String customerName,
    required double amount,
    required String branchId,
    required String branchName,
  }) {
    final provider = PaymentProvider.fromLabel(providerLabel);
    final now = DateTime.now();
    final id = 'pay-sim-${now.millisecondsSinceEpoch}';
    final refTail = (now.millisecondsSinceEpoch % 10000).toString().padLeft(
      4,
      '0',
    );
    final ref = 'SIM${now.year}${refTail}DEMO';
    final tx = PaymentTransaction(
      id: id,
      receiptNumber: 'PV-SIM-$refTail',
      provider: provider,
      senderCode: switch (provider) {
        PaymentProvider.telebirr => '127',
        PaymentProvider.cbeBirr => 'CBEBirr',
        PaymentProvider.cbe => 'CBE',
        PaymentProvider.awashBank => 'AwashBank',
        PaymentProvider.dashenBank => 'DashenBank',
        PaymentProvider.boa => 'BOA',
      },
      customerName: customerName,
      amount: amount,
      reference: ref,
      referenceShort: refTail,
      receivedAt: now,
      branchId: branchId,
      branchName: branchName,
      claimStatus: ClaimStatus.unclaimed,
      note: 'Simulated test transfer',
      isSimulatedTest: true,
    );
    state = [tx, ...state];
    return tx;
  }
}

final paymentsProvider =
    NotifierProvider<PaymentsNotifier, List<PaymentTransaction>>(
      PaymentsNotifier.new,
    );
