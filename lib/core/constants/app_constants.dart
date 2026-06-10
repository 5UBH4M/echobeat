class AppConstants {
  static const String appName = 'EchoBeat';
  static const String appVersion = '1.0.0';

  // Pagination
  static const int pageSize = 20;

  // Animation durations
  static const Duration shortAnimationDuration = Duration(milliseconds: 200);
  static const Duration mediumAnimationDuration = Duration(milliseconds: 300);
  static const Duration longAnimationDuration = Duration(milliseconds: 500);

  // Audio service
  static const String audioServiceChannelId = 'com.echobeat.audio_service';
  static const String audioServiceChannelName = 'EchoBeat Audio Service';

  // Database
  static const String isarDbName = 'echobeat';

  // Permissions
  static const List<String> audioExtensions = [
    '.mp3',
    '.m4a',
    '.aac',
    '.wav',
    '.flac',
    '.ogg',
    '.opus',
    '.wma',
    '.aiff',
    '.alac',
  ];

  // UI
  static const double defaultBorderRadius = 16.0;
  static const double smallBorderRadius = 8.0;
  static const double largeBorderRadius = 24.0;
}
