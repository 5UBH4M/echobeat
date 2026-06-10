import 'package:isar/isar.dart';

part 'app_settings.g.dart';

enum ThemeMode { light, dark, system }

@Collection()
class AppSettings {
  Id? id = 0; // Single record

  String themeMode = 'system'; // Store as String
  int? lastScannedDate;
  bool showNotifications = true;
  bool autoRescan = false;
  
  List<String> excludedFolders = [];
  int minSongDurationMs = 0;
  int maxSongDurationMs = 3600000; // Default 1 hour

  AppSettings({
    this.id = 0,
    this.themeMode = 'system',
    this.lastScannedDate,
    this.showNotifications = true,
    this.autoRescan = false,
    this.excludedFolders = const [],
    this.minSongDurationMs = 0,
    this.maxSongDurationMs = 3600000,
  });
}
