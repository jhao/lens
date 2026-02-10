import 'package:hive/hive.dart';

import '../../domain/repositories/settings_repository.dart';

class HiveSettingsRepository implements SettingsRepository {
  static const _boxName = 'settings';

  Future<Box> _openBox() async {
    return Hive.openBox(_boxName);
  }

  @override
  Future<Map<String, dynamic>> fetchSettings() async {
    final box = await _openBox();
    return Map<String, dynamic>.from(box.get('values', defaultValue: <String, dynamic>{}));
  }

  @override
  Future<void> saveSettings(Map<String, dynamic> settings) async {
    final box = await _openBox();
    await box.put('values', settings);
  }

  @override
  Future<void> clearAll() async {
    final box = await _openBox();
    await box.clear();
  }
}
