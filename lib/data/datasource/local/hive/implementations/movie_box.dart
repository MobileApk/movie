// lib/infrastructure/hive/boxes/movie_box.dart
import 'package:hive/hive.dart';
import 'package:movie/core/hive_constants.dart';
import 'package:movie/data/datasource/local/hive/models/hive_movie_model.dart';

class MovieBox {
  static late Box<HiveMovieModel> _box;

  static Future<void> initialize() async {
    _box = await Hive.openBox<HiveMovieModel>(HiveConstants.moviesBox);
  }

  static Box<HiveMovieModel> get instance => _box;

  static Future<void> close() async {
    await _box.close();
  }

  static Future<void> clear() async {
    await _box.clear();
  }

  static Future<void> deleteExpiredCache(Duration maxAge) async {
    final expiredTime = DateTime.now().subtract(maxAge);
    final keysToDelete = <String>[];
    
    for (final entry in _box.toMap().entries) {
      if (entry.value.cachedAt.isBefore(expiredTime)) {
        keysToDelete.add(entry.key);
      }
    }
    
    await _box.deleteAll(keysToDelete);
  }
}