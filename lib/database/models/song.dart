import 'package:isar/isar.dart';

part 'song.g.dart';

@Collection()
class Song {
  Id? id;

  @Index()
  String title = '';

  @Index()
  String artist = '';

  @Index()
  String album = '';

  String? genre;
  String filePath = '';
  int duration = 0; // in milliseconds
  int? fileSize;
  int? addedDate;
  int? modifiedDate;
  int? lastPlayedDate;
  int playCount = 0;
  String? albumArtPath;
  String? mimeType;
  bool? hasAlbumArt;
  String? displayName;
  int? dateModified;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Song &&
          runtimeType == other.runtimeType &&
          filePath == other.filePath;

  @override
  int get hashCode => filePath.hashCode;
}
