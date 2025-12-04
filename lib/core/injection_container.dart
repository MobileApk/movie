import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/io.dart';
import 'package:get_it/get_it.dart';
import 'package:dio/dio.dart';
import 'package:movie/core/api_constants.dart';
import 'package:movie/core/custom_log_interceptor.dart';
import 'package:movie/core/network_info.dart';
import 'package:movie/data/client/movies_api_service.dart';
import 'package:movie/data/datasource/local/interfaces/hive_initializer.dart';
import 'package:movie/data/datasource/local/movie_local_datasource.dart';
import 'package:movie/data/datasource/remote/movie_remote_datasource.dart';
import 'package:movie/data/repositories/movie_repository_impl.dart';
import 'package:movie/domain/repositories/movie_repository.dart';
import 'package:movie/domain/usecases/get_bookmark_usecase.dart';
import 'package:movie/domain/usecases/get_movie_detail_usecase.dart';
import 'package:movie/domain/usecases/get_playing_now_usecase.dart';
import 'package:movie/domain/usecases/get_trending_movies_usecase.dart';
import 'package:movie/domain/usecases/is_movie_bookmarked_usecase.dart';
import 'package:movie/domain/usecases/search_movie_usecase.dart';
import 'package:movie/domain/usecases/toggle_bookmark_usecase.dart';
import 'package:movie/presentation/bookmark/cubit/bookmark_cubit.dart';
import 'package:movie/presentation/detail/cubit/movie_details_cubit.dart';
import 'package:movie/presentation/home/cubit/movie_cubit.dart';
import 'package:movie/presentation/search/cubit/search_cubit.dart';

final GetIt sl = GetIt.instance;

Future<void> init() async {
  final dio = Dio(
    BaseOptions(
      baseUrl: ApiConstants.baseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization': 'Bearer ${ApiConstants.tmdbToken}',
      },
    ),
  );

      dio.httpClientAdapter = IOHttpClientAdapter(
      createHttpClient: () {
        final client = HttpClient();
        client.badCertificateCallback = (X509Certificate cert, String host, int port) => true;
        return client;
      },
    );

  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) {
        options.queryParameters['api_key'] = ApiConstants.apiKey;
        return handler.next(options);
      },
      onError: (error, handler) {
        return handler.next(error);
      },
    ),
  );

  dio.interceptors.add(CustomLogInterceptor());
  sl.registerLazySingleton<Dio>(() => dio);
  sl.registerLazySingleton<Connectivity>(() => Connectivity());
  sl.registerLazySingleton<NetworkInfo>(() => NetworkInfoImpl(sl()));

  await HiveInitializer.initialize();

  sl.registerLazySingleton<MovieLocalDataSource>(
    () => MovieLocalDataSourceImpl(),
  );
  sl.registerLazySingleton<MovieRemoteDataSource>(
    () => MovieRemoteDataSourceImpl(apiService: sl()),
  );
  sl.registerLazySingleton<MoviesApiService>(() => MoviesApiService(sl()));

  sl.registerLazySingleton<MovieRepository>(
    () => MovieRepositoryImpl(
      remoteDataSource: sl(),
      localDataSource: sl(),
      networkInfo: sl(),
    ),
  );

  // usecases
  sl.registerLazySingleton(() => SearchMovieUseCase(sl()));
  sl.registerLazySingleton(() => GetTrendingMoviesUseCase(sl()));
  sl.registerLazySingleton(() => GetNowPlayingMoviesUseCase(sl()));
  sl.registerLazySingleton(() => GetMovieDetailsUseCase(sl()));
  sl.registerLazySingleton(() => GetBookmarkedMoviesUseCase(sl()));
  sl.registerLazySingleton(() => ToggleBookmarkMovieUseCase(sl()));
  sl.registerLazySingleton(() => IsMovieBookmarkedUseCase(sl()));

  // cubits
  sl.registerFactory(
    () => MoviesCubit(
      getTrendingMoviesUsecase: sl(),
      getNowPlayingMoviesUsecase: sl(),
    ),
  );
  sl.registerFactory(() => SearchCubit(searchMoviesUsecase: sl()));
  sl.registerFactory(
    () => BookmarksCubit(
      getBookmarkedMoviesUsecase: sl(),
      toggleBookmarkUsecase: sl(),
    ),
  );
  sl.registerFactory(
    () => MovieDetailsCubit(
      getMovieDetailsUseCase: sl(),
      toggleBookmarkUseCase: sl(),
    ),
  );
}
