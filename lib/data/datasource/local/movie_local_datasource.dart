import 'package:movie/core/hive_constants.dart';
import 'package:movie/data/datasource/local/hive/implementations/bookmark_box.dart';
import 'package:movie/data/datasource/local/hive/implementations/movie_box.dart';
import 'package:movie/data/datasource/local/hive/models/hive_bookmark_model.dart';
import 'package:movie/data/datasource/local/hive/models/hive_movie_model.dart';
import 'package:movie/domain/entities/movie_entity.dart';

abstract class MovieLocalDataSource {
  Future<void> bookmarkMovie(int movieId);
  Future<void> unbookmarkMovie(int movieId);
  Future<bool> isMovieBookmarked(int movieId);
  Future<List<int>> getBookmarkedMovieIds();
  Future<void> clearBookmarks();

  Future<void> cacheTrendingMovies(List<MovieEntity> movies, {int page = 1});
  Future<List<MovieEntity>?> getCachedTrendingMovies({int page = 1});

  Future<void> cacheNowPlayingMovies(List<MovieEntity> movies, {int page = 1});
  Future<List<MovieEntity>?> getCachedNowPlayingMovies({int page = 1});

  Future<void> cacheSearchResults(
    String query,
    List<MovieEntity> movies, {
    int page = 1,
  });
  Future<List<MovieEntity>?> getCachedSearchResults(
    String query, {
    int page = 1,
  });

  Future<void> cacheMovieDetails(MovieEntity movie);
  Future<MovieEntity?> getCachedMovieDetails(int movieId);

  Future<void> clearAllCache();
  Future<void> clearExpiredCache();
}

class MovieLocalDataSourceImpl implements MovieLocalDataSource {
  @override
  Future<void> bookmarkMovie(int movieId) async {
    final bookmark = HiveBookmarkModel(movieId: movieId);
    await BookmarkBox.instance.put(movieId.toString(), bookmark);
  }

  @override
  Future<void> unbookmarkMovie(int movieId) async {
    await BookmarkBox.instance.delete(movieId.toString());
  }

  @override
  Future<bool> isMovieBookmarked(int movieId) async {
    return BookmarkBox.instance.containsKey(movieId.toString());
  }

  @override
  Future<List<int>> getBookmarkedMovieIds() async {
    return BookmarkBox.instance.values
        .map((bookmark) => bookmark.movieId)
        .toList();
  }

  @override
  Future<void> clearBookmarks() async {
    await BookmarkBox.clear();
  }

  @override
  Future<void> cacheTrendingMovies(List<MovieEntity> movies, {int page = 1}) async {
    await _cacheMovies(
      movies: movies,
      cacheKey: '${HiveConstants.trendingCachePrefix}$page',
      cacheType: 'trending',
      page: page,
    );
  }

  @override
  Future<List<MovieEntity>?> getCachedTrendingMovies({int page = 1}) async {
    return await _getCachedMovies(
      cacheKey: '${HiveConstants.trendingCachePrefix}$page',
      cacheType: 'trending',
      page: page,
    );
  }

  @override
  Future<void> cacheNowPlayingMovies(List<MovieEntity> movies, {int page = 1}) async {
    await _cacheMovies(
      movies: movies,
      cacheKey: '${HiveConstants.nowPlayingCachePrefix}$page',
      cacheType: 'now_playing',
      page: page,
    );
  }

  @override
  Future<List<MovieEntity>?> getCachedNowPlayingMovies({int page = 1}) async {
    return await _getCachedMovies(
      cacheKey: '${HiveConstants.nowPlayingCachePrefix}$page',
      cacheType: 'now_playing',
      page: page,
    );
  }

  @override
  Future<void> cacheSearchResults(String query, List<MovieEntity> movies, {int page = 1}) async {
    await _cacheMovies(
      movies: movies,
      cacheKey: '${HiveConstants.searchCachePrefix}${query.toLowerCase()}_$page',
      cacheType: 'search',
      page: page,
    );
  }

  @override
  Future<List<MovieEntity>?> getCachedSearchResults(String query, {int page = 1}) async {
    return await _getCachedMovies(
      cacheKey: '${HiveConstants.searchCachePrefix}${query.toLowerCase()}_$page',
      cacheType: 'search',
      page: page,
    );
  }

  @override
  Future<void> cacheMovieDetails(MovieEntity movie) async {
    final hiveMovie = HiveMovieModel(
      id: movie.id,
      title: movie.title,
      overview: movie.overview,
      posterPath: movie.posterPath,
      backdropPath: movie.backdropPath,
      releaseDate: movie.releaseDate,
      voteAverage: movie.voteAverage,
      voteCount: movie.voteCount,
      genreIds: movie.genreIds,
      cacheKey: '${HiveConstants.movieDetailsPrefix}${movie.id}',
      cacheType: 'details',
    );
    
    await MovieBox.instance.put('${HiveConstants.movieDetailsPrefix}${movie.id}', hiveMovie);
  }

  @override
  Future<MovieEntity?> getCachedMovieDetails(int movieId) async {
    final hiveMovie = MovieBox.instance.get('${HiveConstants.movieDetailsPrefix}$movieId');
    
    if (hiveMovie == null || _isCacheExpired(hiveMovie.cachedAt, 'details')) {
      return null;
    }
    
    return _convertToMovieEntity(hiveMovie);
  }

  @override
  Future<void> clearAllCache() async {
    await MovieBox.clear();
  }

  @override
  Future<void> clearExpiredCache() async {
    await MovieBox.deleteExpiredCache(Duration(days: 30));
  }

  Future<void> _cacheMovies({
    required List<MovieEntity> movies,
    required String cacheKey,
    required String cacheType,
    int page = 1,
  }) async {
    for (final movie in movies) {
      final hiveMovie = HiveMovieModel(
        id: movie.id,
        title: movie.title,
        overview: movie.overview,
        posterPath: movie.posterPath,
        backdropPath: movie.backdropPath,
        releaseDate: movie.releaseDate,
        voteAverage: movie.voteAverage,
        voteCount: movie.voteCount,
        genreIds: movie.genreIds,
        cacheKey: cacheKey,
        cacheType: cacheType,
        page: page,
      );
      
      await MovieBox.instance.put('${cacheType}_${movie.id}_$page', hiveMovie);
    }
  }

  Future<List<MovieEntity>?> _getCachedMovies({
    required String cacheKey,
    required String cacheType,
    int page = 1,
  }) async {
    final movies = MovieBox.instance.values
        .where((hiveMovie) =>
            hiveMovie.cacheKey == cacheKey &&
            hiveMovie.cacheType == cacheType &&
            hiveMovie.page == page &&
            !_isCacheExpired(hiveMovie.cachedAt, cacheType))
        .map(_convertToMovieEntity)
        .toList();
    
    return movies.isNotEmpty ? movies : null;
  }

  bool _isCacheExpired(DateTime cachedAt, String cacheType) {
    final Duration cacheDuration = _getCacheDuration(cacheType);
    return DateTime.now().difference(cachedAt) > cacheDuration;
  }

  Duration _getCacheDuration(String cacheType) {
    switch (cacheType) {
      case 'trending':
        return HiveConstants.trendingCacheDuration;
      case 'now_playing':
        return HiveConstants.nowPlayingCacheDuration;
      case 'search':
        return HiveConstants.searchCacheDuration;
      case 'details':
        return HiveConstants.movieDetailsCacheDuration;
      default:
        return Duration(hours: 1);
    }
  }

  MovieEntity _convertToMovieEntity(HiveMovieModel hiveMovie) {
    return MovieEntity(
      id: hiveMovie.id,
      title: hiveMovie.title,
      overview: hiveMovie.overview,
      posterPath: hiveMovie.posterPath,
      backdropPath: hiveMovie.backdropPath,
      releaseDate: hiveMovie.releaseDate,
      voteAverage: hiveMovie.voteAverage,
      voteCount: hiveMovie.voteCount,
      genreIds: hiveMovie.genreIds,
      isBookmarked: false,
    );
  }
}