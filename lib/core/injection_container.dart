import 'package:get_it/get_it.dart';
import 'package:dio/dio.dart';
import 'package:movie/data/datasource/local/interfaces/hive_initializer.dart';
import 'package:movie/data/datasource/local/movie_local_datasource.dart';
import 'package:movie/domain/usecases/get_bookmark_usecase.dart';
import 'package:movie/domain/usecases/get_movie_detail_usecase.dart';
import 'package:movie/domain/usecases/get_playing_now_usecase.dart';
import 'package:movie/domain/usecases/get_trending_movies_usecase.dart';
import 'package:movie/domain/usecases/is_movie_bookmarked_usecase.dart';
import 'package:movie/domain/usecases/search_movie_usecase.dart';
import 'package:movie/domain/usecases/toggle_bookmark_usecase.dart';

final GetIt sl = GetIt.instance;

void init() async {
  sl.registerLazySingleton<Dio>(() => Dio());

  await HiveInitializer.initialize();

  sl.registerLazySingleton<MovieLocalDataSource>(
    () => MovieLocalDataSourceImpl(),
  );

  // usecases
  sl.registerLazySingleton(() => SearchMovieUseCase(sl()));
  sl.registerLazySingleton(() => GetTrendingMoviesUseCase(sl()));
  sl.registerLazySingleton(() => GetNowPlayingMoviesUseCase(sl()));
  sl.registerLazySingleton(() => GetMovieDetailsUseCase(sl()));
  sl.registerLazySingleton(() => GetBookmarkedMoviesUseCase(sl()));
  sl.registerLazySingleton(() => ToggleBookmarkMovieUseCase(sl()));
  sl.registerLazySingleton(() => IsMovieBookmarkedUseCase(sl()));
}
