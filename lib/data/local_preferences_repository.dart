import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_preferences.dart';

class LocalPreferencesRepository {
  LocalPreferencesRepository({
    SharedPreferencesAsync? preferences,
  }) : _preferences = preferences ?? SharedPreferencesAsync();

  static const _dailyTargetKey = 'daily_target_minutes';
  static const _reminderKey = 'reminder_enabled';

  final SharedPreferencesAsync _preferences;

  Future<UserPreferences> load() async {
    final dailyTarget = await _preferences.getInt(_dailyTargetKey);
    final reminder = await _preferences.getBool(_reminderKey);

    return UserPreferences(
      dailyTargetMinutes:
          dailyTarget ?? UserPreferences.defaults.dailyTargetMinutes,
      reminderEnabled: reminder ?? UserPreferences.defaults.reminderEnabled,
    );
  }

  Future<void> save(UserPreferences value) async {
    await _preferences.setInt(_dailyTargetKey, value.dailyTargetMinutes);
    await _preferences.setBool(_reminderKey, value.reminderEnabled);
  }

  Future<void> clear() async {
    await _preferences.remove(_dailyTargetKey);
    await _preferences.remove(_reminderKey);
  }
}