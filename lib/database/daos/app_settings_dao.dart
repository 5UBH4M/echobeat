import 'package:isar/isar.dart';
import '../models/app_settings.dart';

class AppSettingsDao {
  final Isar isar;

  AppSettingsDao(this.isar);

  Future<AppSettings> getSettings() async {
    var settings = await isar.appSettings.get(0);
    if (settings == null) {
      final newSettings = AppSettings(id: 0);
      await isar.writeTxn(() => isar.appSettings.put(newSettings));
      return newSettings;
    }
    return settings;
  }

  Future<void> updateThemeMode(String themeMode) async {
    final settings = await getSettings();
    settings.themeMode = themeMode;
    await isar.writeTxn(() => isar.appSettings.put(settings));
  }

  Future<void> updateLastScannedDate(int date) async {
    final settings = await getSettings();
    settings.lastScannedDate = date;
    await isar.writeTxn(() => isar.appSettings.put(settings));
  }

  Future<void> updateShowNotifications(bool value) async {
    final settings = await getSettings();
    settings.showNotifications = value;
    await isar.writeTxn(() => isar.appSettings.put(settings));
  }

  Future<void> updateAutoRescan(bool value) async {
    final settings = await getSettings();
    settings.autoRescan = value;
    await isar.writeTxn(() => isar.appSettings.put(settings));
  }

  Future<String> getThemeMode() async {
    final settings = await getSettings();
    return settings.themeMode;
  }

  Future<void> updateExcludedFolders(List<String> folders) async {
    final settings = await getSettings();
    settings.excludedFolders = folders;
    await isar.writeTxn(() => isar.appSettings.put(settings));
  }

  Future<void> updateDurationFilter(int minMs, int maxMs) async {
    final settings = await getSettings();
    settings.minSongDurationMs = minMs;
    settings.maxSongDurationMs = maxMs;
    await isar.writeTxn(() => isar.appSettings.put(settings));
  }
}
