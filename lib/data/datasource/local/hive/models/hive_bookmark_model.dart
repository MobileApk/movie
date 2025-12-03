import 'package:hive/hive.dart';
import 'package:movie/core/hive_constants.dart';

part 'hive_bookmark_model.g.dart';

@HiveType(typeId: HiveConstants.bookmarkTypeId)
class HiveBookmarkModel {
  @HiveField(0)
  final int movieId;
  
  @HiveField(1)
  final DateTime bookmarkedAt;
  
  @HiveField(2)
  final String? note;

  HiveBookmarkModel({
    required this.movieId,
    DateTime? bookmarkedAt,
    this.note,
  }) : bookmarkedAt = bookmarkedAt ?? DateTime.now();
}