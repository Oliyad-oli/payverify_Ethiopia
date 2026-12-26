class BusinessProfile {
  const BusinessProfile({
    required this.name,
    required this.type,
    required this.ownerName,
    required this.phone,
    required this.email,
    required this.location,
    required this.city,
    required this.enabledProviders,
    required this.openingCashBalance,
    required this.ownerBankBalance,
    required this.activePlan,
    required this.trialDaysRemaining,
  });

  final String name;
  final String type;
  final String ownerName;
  final String phone;
  final String email;
  final String location;
  final String city;
  final List<String> enabledProviders;
  final double openingCashBalance;
  final double ownerBankBalance;
  final String activePlan;
  final int trialDaysRemaining;
}
