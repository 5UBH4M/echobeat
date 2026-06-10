import 'package:isar/isar.dart';

part 'favorite.g.dart';

@Collection()
class Favorite {
  Id? id;

  @Index()
  int songId = 0;

  int addedDate = 0;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Favorite &&
          runtimeType == other.runtimeType &&
          songId == other.songId;

  @override
  int get hashCode => songId.hashCode;
}
