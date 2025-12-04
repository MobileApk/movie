// lib/data/datasources/movie_remote_data_source.dart
import 'package:dio/dio.dart';
import 'package:movie/data/client/movies_api_service.dart';
import 'package:movie/data/models/movie_model.dart';

abstract class MovieRemoteDataSource {
  Future<Map<String, dynamic>> getTrendingMovies({
    required String apiKey,
    int page,
  });

  Future<Map<String, dynamic>> getNowPlayingMovies({
    required String apiKey,
    int page,
  });

  Future<Map<String, dynamic>> searchMovies({
    required String apiKey,
    required String query,
    int page,
  });

  Future<MovieModel> getMovieDetails({
    required int movieId,
    required String apiKey,
  });
}

class MovieRemoteDataSourceImpl implements MovieRemoteDataSource {
  final MoviesApiService apiService;

  MovieRemoteDataSourceImpl({required this.apiService});

  @override
  Future<Map<String, dynamic>> getTrendingMovies({
    required String apiKey,
    int page = 1,
  }) async {
    try {
      return await apiService.getTrendingMovies(apiKey, 'en-US');
    } on DioException catch (e) {
      throw Exception('Network error: ${e.message}');
    }
  }

  @override
  Future<Map<String, dynamic>> getNowPlayingMovies({
    required String apiKey,
    int page = 1,
  }) async {
    try {
      return await apiService.getNowPlayingMovies(apiKey, 'en-US');
    } on DioException catch (e) {
      throw Exception('Network error: ${e.message}');
    }
  }

  @override
  Future<Map<String, dynamic>> searchMovies({
    required String apiKey,
    required String query,
    int page = 1,
  }) async {
    try {
      return await apiService.searchMovies(apiKey, query, 'en-US');
    } on DioException catch (e) {
      throw Exception('Network error: ${e.message}');
    }
  }

  @override
  Future<MovieModel> getMovieDetails({
    required int movieId,
    required String apiKey,
  }) async {
    try {
      return await apiService.getMovieDetails(movieId, apiKey, 'en-US');
    } on DioException catch (e) {
      throw Exception('Network error: ${e.message}');
    }
  }
}
