enum PlanId { starter, business, enterprise }

class PlanDefinition {
  const PlanDefinition({
    required this.id,
    required this.name,
    required this.monthlyPriceLabel,
    required this.monthlyPriceEtb,
    required this.bestFor,
    required this.features,
    required this.recommended,
    this.priceNote,
  });
  final PlanId id;
  final String name;
  final String monthlyPriceLabel;
  final int? monthlyPriceEtb; // null for quoted
  final String bestFor;
  final List<String> features;
  final bool recommended;
  final String? priceNote;
}

class SubscriptionPlans {
  static const starter = PlanDefinition(
    id: PlanId.starter,
    name: 'Starter',
    monthlyPriceLabel: '350 ETB',
    monthlyPriceEtb: 350,
    bestFor: 'Single-counter shops',
    recommended: false,
    features: [
      '1 receiving phone',
      '2 cashier screens',
      'Telegram alerts',
      '30-day history',
      'Manual cash entry & daily reconciliation',
      'Owner balance hidden from cashiers',
      '14-day free trial · 0 ETB setup fee',
    ],
  );

  static const business = PlanDefinition(
    id: PlanId.business,
    name: 'Business',
    monthlyPriceLabel: '750 ETB',
    monthlyPriceEtb: 750,
    bestFor: 'Busy shops with several staff',
    recommended: true,
    features: [
      'Up to 3 receiving phones',
      'Unlimited cashiers',
      'CSV/PDF export',
      'Multi-bank support',
      'Telegram alerts & summaries',
      'Manual cash entry & daily reconciliation',
      '14-day free trial · 0 ETB setup fee',
    ],
  );

  static const enterprise = PlanDefinition(
    id: PlanId.enterprise,
    name: 'Enterprise / Multi-Branch',
    monthlyPriceLabel: '1,500+ ETB',
    monthlyPriceEtb: 1500,
    priceNote: 'Quoted for number of branches and branding needs',
    bestFor: 'Multi-branch operations',
    recommended: false,
    features: [
      'Unlimited branches',
      'Centralized analytics',
      'Custom receipt branding',
      'Priority support',
      'CSV/PDF export',
      'Telegram alerts & summaries',
      '14-day free trial · 0 ETB setup fee',
    ],
  );

  static const all = [starter, business, enterprise];

  static PlanDefinition byId(PlanId id) => all.firstWhere((p) => p.id == id);
}
