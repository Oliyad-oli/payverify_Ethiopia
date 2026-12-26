import 'user_role.dart';

class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.phone,
    required this.email,
    required this.role,
    required this.branchId,
    required this.branchName,
  });

  final String id;
  final String name;
  final String phone;
  final String email;
  final UserRole role;
  final String branchId;
  final String branchName;
}
