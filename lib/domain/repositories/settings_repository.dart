abstract class SettingsRepository {
  Future<Map<String, dynamic>> fetchSettings();
  Future<void> saveSettings(Map<String, dynamic> settings);
  Future<void> clearAll();
}
