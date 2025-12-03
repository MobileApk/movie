import 'dart:async';

import 'package:movie/core/api_constants.dart';
import 'package:movie/core/network_info.dart';
import 'package:movie/data/datasource/local/movie_local_datasource.dart';
import 'package:movie/data/datasource/remote/movie_remote_datasource.dart';
import 'package:movie/data/models/movie_model.dart';
import 'package:movie/domain/entities/movie_entity.dart';
import 'package:movie/domain/repositories/movie_repository.dart';

class MovieRepositoryImpl implements MovieRepository {
  final MovieRemoteDataSource remoteDataSource;
  final MovieLocalDataSource localDataSource;
  final NetworkInfo networkInfo;

  MovieRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.networkInfo,
  });

  @override
  Future<List<MovieEntity>> getTrendingMovies({int page = 1}) async {
    final isConnected = await networkInfo.isConnected;
    
    if (isConnected) {
      try {
        final response = await remoteDataSource.getTrendingMovies(
          apiKey: ApiConstants.apiKey,
          page: page,
        );
        
        // Convert response to entities
        final movies = await _mapResponseToEntitiesWithBookmarks(response);
        
        await localDataSource.cacheTrendingMovies(movies, page: page);
        
        await _cacheMoviesIndividually(movies);
        
        return movies;
      } catch (e) {
        final cachedMovies = await localDataSource.getCachedTrendingMovies(page: page);
        if (cachedMovies != null && cachedMovies.isNotEmpty) {
          return cachedMovies;
        }
        rethrow;
      }
    } else {
      // Offline mode - get from cache
      final cachedMovies = await localDataSource.getCachedTrendingMovies(page: page);
      if (cachedMovies != null && cachedMovies.isNotEmpty) {
        return cachedMovies;
      }
      throw Exception('No internet connection and no cached trending movies');
    }
  }

  // ==================== NOW PLAYING MOVIES ====================
  @override
  Future<List<MovieEntity>> getNowPlayingMovies({int page = 1}) async {
    final isConnected = await networkInfo.isConnected;
    
    if (isConnected) {
      try {
        // Fetch from API
        final response = await remoteDataSource.getNowPlayingMovies(
          apiKey: ApiConstants.apiKey,
          page: page,
        );
        
        // Convert response to entities
        final movies = await _mapResponseToEntitiesWithBookmarks(response);
        
        // Cache the results
        await localDataSource.cacheNowPlayingMovies(movies, page: page);
        
        // Cache each movie details individually for offline access
        await _cacheMoviesIndividually(movies);
        
        return movies;
      } catch (e) {
        // Fallback to cache
        final cachedMovies = await localDataSource.getCachedNowPlayingMovies(page: page);
        if (cachedMovies != null && cachedMovies.isNotEmpty) {
          return cachedMovies;
        }
        rethrow;
      }
    } else {
      // Offline mode - get from cache
      final cachedMovies = await localDataSource.getCachedNowPlayingMovies(page: page);
      if (cachedMovies != null && cachedMovies.isNotEmpty) {
        return cachedMovies;
      }
      throw Exception('No internet connection and no cached now playing movies');
    }
  }

  // ==================== SEARCH MOVIES ====================
  @override
  Future<List<MovieEntity>> searchMovies({
    required String query,
    int page = 1,
  }) async {
    final isConnected = await networkInfo.isConnected;
    
    if (isConnected) {
      try {
        // Fetch from API
        final response = await remoteDataSource.searchMovies(
          apiKey: ApiConstants.apiKey,
          query: query,
          page: page,
        );
        
        // Convert response to entities
        final movies = await _mapResponseToEntitiesWithBookmarks(response);
        
        // Cache the search results
        await localDataSource.cacheSearchResults(query, movies, page: page);
        
        // Cache each movie details individually for offline access
        await _cacheMoviesIndividually(movies);
        
        return movies;
      } catch (e) {
        // Fallback to cache
        final cachedMovies = await localDataSource.getCachedSearchResults(query, page: page);
        if (cachedMovies != null && cachedMovies.isNotEmpty) {
          return cachedMovies;
        }
        rethrow;
      }
    } else {
      // Offline mode - get from cache
      final cachedMovies = await localDataSource.getCachedSearchResults(query, page: page);
      if (cachedMovies != null && cachedMovies.isNotEmpty) {
        return cachedMovies;
      }
      throw Exception('No internet connection and no cached search results for "$query"');
    }
  }

  // ==================== MOVIE DETAILS ====================
  @override
  Future<MovieEntity> getMovieDetails(int movieId) async {
    final isConnected = await networkInfo.isConnected;
    
    // First, try to get from cache (even if online)
    final cachedMovie = await localDataSource.getCachedMovieDetails(movieId);
    if (cachedMovie != null) {
      // Check bookmark status for cached movie
      final isBookmarked = await localDataSource.isMovieBookmarked(movieId);
      return cachedMovie.copyWith(isBookmarked: isBookmarked);
    }
    
    // If not in cache and we have internet, fetch from API
    if (isConnected) {
      try {
        // Fetch from API
        final movieModel = await remoteDataSource.getMovieDetails(
          movieId: movieId,
          apiKey: ApiConstants.apiKey,
        );
        
        // Convert to entity
        final isBookmarked = await localDataSource.isMovieBookmarked(movieId);
        final movieEntity = _mapModelToEntity(movieModel, isBookmarked);
        
        // Cache the movie details
        await localDataSource.cacheMovieDetails(movieEntity);
        
        return movieEntity;
      } catch (e) {
        // If API fails and we have cached movie from earlier, return it
        if (cachedMovie != null) {
          final isBookmarked = await localDataSource.isMovieBookmarked(movieId);
          return cachedMovie.copyWith(isBookmarked: isBookmarked);
        }
        rethrow;
      }
    } else {
      // No internet and no cache
      throw Exception('No internet connection and movie not cached');
    }
  }

  // ==================== BOOKMARK OPERATIONS ====================
  @override
  Future<void> bookmarkMovie(int movieId) async {
    try {
      await localDataSource.bookmarkMovie(movieId);
    } catch (e) {
      throw Exception('Failed to bookmark movie: $e');
    }
  }

  @override
  Future<void> unbookmarkMovie(int movieId) async {
    try {
      await localDataSource.unbookmarkMovie(movieId);
    } catch (e) {
      throw Exception('Failed to unbookmark movie: $e');
    }
  }

  @override
  Future<bool> isMovieBookmarked(int movieId) async {
    try {
      return await localDataSource.isMovieBookmarked(movieId);
    } catch (e) {
      throw Exception('Failed to check bookmark status: $e');
    }
  }

  @override
  Future<List<MovieEntity>> getBookmarkedMovies() async {
    try {
      // Get bookmarked movie IDs
      final bookmarkedIds = await localDataSource.getBookmarkedMovieIds();
      
      if (bookmarkedIds.isEmpty) {
        return [];
      }
      
      // Try to get movie details from cache first
      final List<MovieEntity> bookmarkedMovies = [];
      
      for (final movieId in bookmarkedIds) {
        try {
          // Try to get from cache
          MovieEntity? movie = await localDataSource.getCachedMovieDetails(movieId);
          
          // If not in cache and online, try to fetch from API
          if (movie == null && await networkInfo.isConnected) {
            try {
              final movieModel = await remoteDataSource.getMovieDetails(
                movieId: movieId,
                apiKey: ApiConstants.apiKey,
              );
              movie = _mapModelToEntity(movieModel, true);
              await localDataSource.cacheMovieDetails(movie);
            } catch (e) {
              // Skip this movie if we can't fetch details
              continue;
            }
          }
          
          if (movie != null) {
            // Mark as bookmarked
            bookmarkedMovies.add(movie.copyWith(isBookmarked: true));
          }
        } catch (e) {
          // Skip this movie if there's an error
          continue;
        }
      }
      
      return bookmarkedMovies;
    } catch (e) {
      throw Exception('Failed to get bookmarked movies: $e');
    }
  }

  // ==================== HELPER METHODS ====================
  
  /// Map API response to MovieEntity list with bookmark status
  Future<List<MovieEntity>> _mapResponseToEntitiesWithBookmarks(
    Map<String, dynamic> response,
  ) async {
    final List<dynamic> results = response['results'] ?? [];
    
    // Process movies in parallel for better performance
    final List<MovieEntity> movies = [];
    
    for (final movieJson in results) {
      try {
        final movieModel = MovieModel.fromJson(movieJson);
        final isBookmarked = await localDataSource.isMovieBookmarked(movieModel.id);
        movies.add(_mapModelToEntity(movieModel, isBookmarked));
      } catch (e) {
        // Skip movies that fail to parse
        continue;
      }
    }
    
    return movies;
  }

  /// Map MovieModel to MovieEntity
  MovieEntity _mapModelToEntity(MovieModel model, bool isBookmarked) {
    return MovieEntity(
      id: model.id,
      title: model.title,
      overview: model.overview,
      posterPath: model.posterPath,
      backdropPath: model.backdropPath,
      releaseDate: model.releaseDate,
      voteAverage: model.voteAverage,
      voteCount: model.voteCount,
      genreIds: model.genreIds,
      isBookmarked: isBookmarked,
    );
  }

  /// Cache each movie individually for offline access
  Future<void> _cacheMoviesIndividually(List<MovieEntity> movies) async {
    // Use Future.wait for parallel caching
    await Future.wait(
      movies.map((movie) async {
        try {
          await localDataSource.cacheMovieDetails(movie);
        } catch (e) {
          // Ignore errors for individual caching
        }
      }),
    );
  }

  /// Clear all cached data
  Future<void> clearAllCache() async {
    try {
      await localDataSource.clearAllCache();
    } catch (e) {
      throw Exception('Failed to clear cache: $e');
    }
  }

  /// Clear expired cache
  Future<void> clearExpiredCache() async {
    try {
      await localDataSource.clearExpiredCache();
    } catch (e) {
      throw Exception('Failed to clear expired cache: $e');
    }
  }

  /// Clear bookmarks
  Future<void> clearBookmarks() async {
    try {
      await localDataSource.clearBookmarks();
    } catch (e) {
      throw Exception('Failed to clear bookmarks: $e');
    }
  }

  /// Check if a movie exists in cache
  Future<bool> isMovieCached(int movieId) async {
    try {
      final cachedMovie = await localDataSource.getCachedMovieDetails(movieId);
      return cachedMovie != null;
    } catch (e) {
      return false;
    }
  }

  /// Get total count of cached movies
  Future<int> getCachedMoviesCount() async {
    try {
      // This would require additional method in local data source
      // For now, return 0 or implement if needed
      return 0;
    } catch (e) {
      return 0;
    }
  }
}