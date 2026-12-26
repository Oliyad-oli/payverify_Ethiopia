import '../../domain/models/app_user.dart';
import '../../domain/models/user_role.dart';

class MockUsers {
  MockUsers._();

  static const owner = AppUser(
    id: 'st-owner',
    name: 'Oliad Dandena',
    phone: '+251 911 234 567',
    email: 'owner@selampharmacy.et',
    role: UserRole.owner,
    branchId: 'br-harar-main',
    branchName: 'All Branches',
  );

  static const manager = AppUser(
    id: 'st-mgr-1',
    name: 'Tigist Bekele',
    phone: '+251 911 452 810',
    email: 'manager@selampharmacy.et',
    role: UserRole.manager,
    branchId: 'br-harar-main',
    branchName: 'Harar Main Branch',
  );

  static const cashier = AppUser(
    id: 'st-cash-1',
    name: 'Yonas Tadesse',
    phone: '+251 913 884 120',
    email: 'cashier@selampharmacy.et',
    role: UserRole.cashier,
    branchId: 'br-harar-main',
    branchName: 'Harar Main Branch',
  );

  static const Map<UserRole, AppUser> byRole = {
    UserRole.owner: owner,
    UserRole.manager: manager,
    UserRole.cashier: cashier,
  };

  /// Mock demo password for all sample accounts (frontend prototype only).
  static const String demoPassword = 'PayVerify2026!';
}
