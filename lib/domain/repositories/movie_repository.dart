import 'package:movie/domain/entities/movie_entity.dart';

abstract class MovieRepository {
  Future<List<MovieEntity>> searchMovies({required String query, int page});

  Future<List<MovieEntity>> getTrendingMovies({int page});

  Future<List<MovieEntity>> getNowPlayingMovies({int page});

  Future<MovieEntity> getMovieDetails(int movieId);

  Future<List<MovieEntity>> getBookmarkedMovies();

  Future<void> bookmarkMovie(int movieId);

  Future<void> unbookmarkMovie(int movieId);

  Future<bool> isMovieBookmarked(int movieId);
}
