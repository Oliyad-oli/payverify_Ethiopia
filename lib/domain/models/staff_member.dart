import 'user_role.dart';

class StaffMember {
  const StaffMember({
    required this.id,
    required this.fullName,
    required this.phone,
    required this.email,
    required this.role,
    required this.branchId,
    required this.branchName,
    required this.status,
    this.claimedCount = 0,
    this.lastActive,
  });

  final String id;
  final String fullName;
  final String phone;
  final String email;
  final UserRole role;
  final String branchId;
  final String branchName;
  final String status; // active/inactive
  final int claimedCount;
  final DateTime? lastActive;
}
