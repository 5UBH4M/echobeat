import 'package:isar/isar.dart';

part 'playlist.g.dart';

@Collection()
class Playlist {
  Id? id;

  @Index()
  String name = '';

  String? description;
  int createdDate = 0;
  int modifiedDate = 0;
  List<int> songIds = []; // Store song IDs from Song collection

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Playlist && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
