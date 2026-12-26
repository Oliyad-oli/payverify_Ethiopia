import 'package:shared_preferences/shared_preferences.dart';

class LocalStorageService {
  LocalStorageService(this._prefs);

  final SharedPreferences _prefs;

  static const String _hasSeenOnboardingKey = 'has_seen_onboarding';
  static const String _themeModeKey = 'theme_mode';
  static const String _registrationDraftKey = 'registration_draft';

  bool get hasSeenOnboarding => _prefs.getBool(_hasSeenOnboardingKey) ?? false;

  Future<void> setHasSeenOnboarding(bool value) async {
    await _prefs.setBool(_hasSeenOnboardingKey, value);
  }

  String? get themeMode => _prefs.getString(_themeModeKey);

  Future<void> setThemeMode(String value) async {
    await _prefs.setString(_themeModeKey, value);
  }

  String? getRegistrationDraft() => _prefs.getString(_registrationDraftKey);

  Future<void> saveRegistrationDraft(String json) async {
    await _prefs.setString(_registrationDraftKey, json);
  }

  Future<void> clearRegistrationDraft() async {
    await _prefs.remove(_registrationDraftKey);
  }
}
