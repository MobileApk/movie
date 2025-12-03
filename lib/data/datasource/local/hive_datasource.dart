// lib/data/datasources/local/hive/hive_data_source.dart
import 'package:hive/hive.dart';
import 'package:movie/core/hive_constants.dart';
import 'package:movie/data/datasource/local/hive/models/hive_bookmark_model.dart';
import 'package:movie/data/datasource/local/hive/models/hive_movie_model.dart';

class HiveDataSource {
  late Box<HiveMovieModel> _movieBox;
  late Box<HiveBookmarkModel> _bookmarkBox;
  late Box<SearchCache> _searchCacheBox;

  Future<void> init() async {
    _movieBox = await Hive.openBox<HiveMovieModel>(HiveConstants.moviesBox);
    _bookmarkBox = await Hive.openBox<HiveBookmarkModel>(
      HiveConstants.bookmarksBox,
    );
    _searchCacheBox = await Hive.openBox<SearchCache>(
      HiveConstants.searchCacheBox,
    );
  }

  Future<void> close() async {
    await _movieBox.close();
    await _bookmarkBox.close();
    await _searchCacheBox.close();
  }

  Future<void> saveMovie(HiveMovieModel movie) async {
    await _movieBox.put(movie.id, movie);
  }

  Future<HiveMovieModel?> getMovie(int movieId) async {
    return _movieBox.get(movieId);
  }

  Future<void> saveMovies(List<HiveMovieModel> movies) async {
  final moviesMap = <int, HiveMovieModel>{};
  for (final movie in movies) {
    moviesMap[movie.id] = movie;
  }
    await _movieBox.putAll(moviesMap);
  }

  Future<List<HiveMovieModel>> getMovies(List<int> movieIds) async {
    final movies = <HiveMovieModel>[];
    for (final id in movieIds) {
      final movie = _movieBox.get(id);
      if (movie != null) {
        movies.add(movie);
      }
    }
    return movies;
  }

  Future<void> clearExpiredMovies(Duration maxAge) async {
    final expiredTime = DateTime.now().subtract(maxAge);
    final keysToRemove = <int>[];

    for (final entry in _movieBox.toMap().entries) {
      if (entry.value.cachedAt.isBefore(expiredTime)) {
        keysToRemove.add(entry.key);
      }
    }

    await _movieBox.deleteAll(keysToRemove);
  }

  // Bookmark Operations
  Future<void> addBookmark(HiveBookmarkModel bookmark) async {
    await _bookmarkBox.put(bookmark.movieId, bookmark);
  }

  Future<void> removeBookmark(int movieId) async {
    await _bookmarkBox.delete(movieId);
  }

  Future<bool> isMovieBookmarked(int movieId) async {
    return _bookmarkBox.containsKey(movieId);
  }

  Future<List<int>> getBookmarkedMovieIds() async {
    return _bookmarkBox.keys.cast<int>().toList();
  }

  Future<List<HiveBookmarkModel>> getBookmarks() async {
    return _bookmarkBox.values.toList();
  }

  Future<void> clearAllBookmarks() async {
    await _bookmarkBox.clear();
  }

  // Search Cache Operations - Improved without JSON
  Future<void> cacheSearchResults(
    String query,
    int page,
    List<HiveMovieModel> movies,
  ) async {
    final key = '${query.toLowerCase()}_$page';
    final cache = SearchCache(
      query: query,
      page: page,
      movies: movies,
      cachedAt: DateTime.now(),
    );
    await _searchCacheBox.put(key, cache);
  }

  Future<List<HiveMovieModel>?> getCachedSearchResults(
    String query,
    int page,
  ) async {
    final key = '${query.toLowerCase()}_$page';
    final cache = _searchCacheBox.get(key);
    if (cache == null) return null;

    // Check if cache is expired (30 minutes)
    if (DateTime.now().difference(cache.cachedAt) > const Duration(minutes: 30)) {
      await _searchCacheBox.delete(key);
      return null;
    }

    return cache.movies;
  }

  Future<void> clearExpiredSearchCache() async {
    final now = DateTime.now();
    final keysToRemove = <String>[];

    for (final entry in _searchCacheBox.toMap().entries) {
      if (now.difference(entry.value.cachedAt) > const Duration(minutes: 30)) {
        keysToRemove.add(entry.key);
      }
    }

    for (final key in keysToRemove) {
      await _searchCacheBox.delete(key);
    }
  }

  Future<void> clearAllData() async {
    await _movieBox.clear();
    await _bookmarkBox.clear();
    await _searchCacheBox.clear();
  }

  Future<int> getTotalCachedMovies() async {
    return _movieBox.length;
  }

  Future<int> getTotalBookmarks() async {
    return _bookmarkBox.length;
  }
}

class SearchCache {
  final String query;
  final int page;
  final List<HiveMovieModel> movies;
  final DateTime cachedAt;

  SearchCache({
    required this.query,
    required this.page,
    required this.movies,
    required this.cachedAt,
  });
}