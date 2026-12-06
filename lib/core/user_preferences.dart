import 'package:shared_preferences/shared_preferences.dart';

class UserPreferences {
  UserPreferences([SharedPreferencesAsync? preferences])
    : _preferences = preferences;

  final SharedPreferencesAsync? _preferences;
  static const _nameKey = 'user_name';

  SharedPreferencesAsync? _resolvePreferences() {
    if (_preferences != null) return _preferences;
    try {
      return SharedPreferencesAsync();
    } on StateError {
      return null;
    }
  }

  Future<String> readName() async =>
      await _resolvePreferences()?.getString(_nameKey) ?? 'Estudiante';

  Future<void> saveName(String name) async {
    await _resolvePreferences()?.setString(_nameKey, name.trim());
  }
}
