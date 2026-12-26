class Branch {
  const Branch({
    required this.id,
    required this.name,
    required this.city,
    required this.location,
    required this.managerId,
    required this.managerName,
    required this.receivingPhone,
    required this.countersCount,
    required this.dailySalesTarget,
    required this.status,
  });

  final String id;
  final String name;
  final String city;
  final String location;
  final String managerId;
  final String managerName;
  final String receivingPhone;
  final int countersCount;
  final double dailySalesTarget;
  final String status; // active/inactive
}
