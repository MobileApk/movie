import 'package:dio/dio.dart';
import 'package:movie/core/api_constants.dart';
import 'package:movie/core/endpoint_constants.dart';
import 'package:movie/data/models/movie_model.dart';
import 'package:retrofit/retrofit.dart';

part 'movies_api_service.g.dart';

@RestApi()
abstract class MoviesApiService {
  factory MoviesApiService(final Dio dio) {
    return _MoviesApiService(dio, baseUrl: ApiConstants.baseUrl);
  }

  @GET(EndpointConstants.trendingMovies)
  Future<Map<String, dynamic>> getTrendingMovies(
    @Query('api_key') String apiKey,
    @Query('language') String language,
  );

  @GET(EndpointConstants.nowPlayingMovies)
  Future<Map<String, dynamic>> getNowPlayingMovies(
    @Query('api_key') String apiKey,
    @Query('language') String language,
  );

  @GET(EndpointConstants.searchMovies)
  Future<Map<String, dynamic>> searchMovies(
    @Query('api_key') String apiKey,
    @Query('query') String query,
    @Query('language') String language,
  );

  @GET(EndpointConstants.movieDetails)
  Future<MovieModel> getMovieDetails(
    @Path('movie_id') int movieId,
    @Query('api_key') String apiKey,
    @Query('language') String language,
  );
}
