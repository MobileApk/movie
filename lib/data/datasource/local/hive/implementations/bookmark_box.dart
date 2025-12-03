import 'package:hive/hive.dart';
import 'package:movie/core/hive_constants.dart';
import 'package:movie/data/datasource/local/hive/models/hive_bookmark_model.dart';

class BookmarkBox {
  static late Box<HiveBookmarkModel> _box;

  static Future<void> initialize() async {
    _box = await Hive.openBox<HiveBookmarkModel>(HiveConstants.bookmarksBox);
  }

  static Box<HiveBookmarkModel> get instance => _box;

  static Future<void> close() async {
    await _box.close();
  }

  static Future<void> clear() async {
    await _box.clear();
  }
}