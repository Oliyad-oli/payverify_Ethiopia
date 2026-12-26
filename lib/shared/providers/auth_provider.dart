import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/mock/mock_users.dart';
import '../../domain/models/app_user.dart';
import '../../domain/models/user_role.dart';

class AuthNotifier extends Notifier<AppUser?> {
  @override
  AppUser? build() => null;

  /// Mock sign-in (Phase A only). No real authentication.
  Future<String?> signIn({
    required String identifier,
    required String password,
    required UserRole role,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 350));

    final trimmed = identifier.trim().toLowerCase();
    final user = MockUsers.byRole[role]!;

    final matchesIdentifier =
        trimmed == user.email.toLowerCase() ||
        trimmed == user.phone.toLowerCase() ||
        trimmed == user.phone.replaceAll(' ', '').toLowerCase();

    if (!matchesIdentifier) {
      return 'Use the demo ${user.role.label.toLowerCase()} account (${user.email} or ${user.phone}).';
    }
    if (password.length < 6) {
      return 'Password must be at least 6 characters.';
    }
    if (password != MockUsers.demoPassword) {
      return 'Incorrect password. Demo password: ${MockUsers.demoPassword}';
    }

    state = user;
    return null;
  }

  void signInDemo(UserRole role) {
    state = MockUsers.byRole[role];
  }

  void signOut() {
    state = null;
  }
}

final authProvider = NotifierProvider<AuthNotifier, AppUser?>(AuthNotifier.new);
