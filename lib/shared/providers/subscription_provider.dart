import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/subscription_plan.dart';

class SubscriptionState {
  const SubscriptionState({
    required this.activePlan,
    required this.trialDaysRemaining,
    required this.isTrial,
  });
  final PlanId activePlan;
  final int trialDaysRemaining;
  final bool isTrial;

  SubscriptionState copyWith({PlanId? activePlan, int? trialDaysRemaining, bool? isTrial}) =>
      SubscriptionState(activePlan: activePlan ?? this.activePlan, trialDaysRemaining: trialDaysRemaining ?? this.trialDaysRemaining, isTrial: isTrial ?? this.isTrial);
}

class SubscriptionNotifier extends Notifier<SubscriptionState> {
  @override
  SubscriptionState build() => const SubscriptionState(activePlan: PlanId.business, trialDaysRemaining: 14, isTrial: true);

  void selectPlan(PlanId id) {
    state = state.copyWith(activePlan: id, isTrial: false);
  }

  bool get canExport => state.activePlan == PlanId.business || state.activePlan == PlanId.enterprise;
  bool get canUseMultiBranch => state.activePlan == PlanId.enterprise;
  int get maxBranches => switch (state.activePlan) { PlanId.starter => 1, PlanId.business => 3, PlanId.enterprise => 999 };
  int get maxCashierScreens => switch (state.activePlan) { PlanId.starter => 2, PlanId.business => 999, PlanId.enterprise => 999 };
  int get historyDays => switch (state.activePlan) { PlanId.starter => 30, PlanId.business => 3650, PlanId.enterprise => 3650 };

  String? branchLimitMessage(int currentCount) {
    if (currentCount < maxBranches) return null;
    return 'Your ${SubscriptionPlans.byId(state.activePlan).name} plan allows up to $maxBranches branch${maxBranches == 1 ? '' : 'es'}. Upgrade to add more.';
  }

  String? cashierLimitMessage(int currentCashiers) {
    if (currentCashiers < maxCashierScreens) return null;
    return 'Your ${SubscriptionPlans.byId(state.activePlan).name} plan allows up to $maxCashierScreens cashier screen${maxCashierScreens == 1 ? '' : 's'}. Upgrade for more staff access.';
  }
}

final subscriptionProvider = NotifierProvider<SubscriptionNotifier, SubscriptionState>(SubscriptionNotifier.new);
