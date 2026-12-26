import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/services/local_storage_service.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('SharedPreferences must be overridden in main.dart');
});

final localStorageServiceProvider = Provider<LocalStorageService>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return LocalStorageService(prefs);
});

class OnboardingSeenNotifier extends Notifier<bool> {
  @override
  bool build() {
    final storage = ref.watch(localStorageServiceProvider);
    return storage.hasSeenOnboarding;
  }

  Future<void> markSeen() async {
    final storage = ref.read(localStorageServiceProvider);
    await storage.setHasSeenOnboarding(true);
    state = true;
  }

  Future<void> reset() async {
    final storage = ref.read(localStorageServiceProvider);
    await storage.setHasSeenOnboarding(false);
    state = false;
  }
}

final onboardingSeenProvider = NotifierProvider<OnboardingSeenNotifier, bool>(
  OnboardingSeenNotifier.new,
);
