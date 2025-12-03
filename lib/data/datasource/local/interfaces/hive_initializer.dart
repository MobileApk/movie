import 'package:hive_flutter/hive_flutter.dart';
import 'package:movie/data/datasource/local/hive/implementations/bookmark_box.dart';
import 'package:movie/data/datasource/local/hive/implementations/movie_box.dart';
import 'package:movie/data/datasource/local/hive/models/hive_bookmark_model.dart';
import 'package:movie/data/datasource/local/hive/models/hive_movie_model.dart';

class HiveInitializer {
  static Future<void> initialize() async {
    await Hive.initFlutter();
    
    Hive.registerAdapter(HiveMovieModelAdapter());
    Hive.registerAdapter(HiveBookmarkModelAdapter());
    
    await MovieBox.initialize();
    await BookmarkBox.initialize();
  }

  static Future<void> dispose() async {
    await MovieBox.close();
    await BookmarkBox.close();
  }
}