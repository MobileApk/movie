import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movie/domain/entities/movie_entity.dart';
import 'package:movie/domain/usecases/get_playing_now_usecase.dart';
import 'package:movie/domain/usecases/get_trending_movies_usecase.dart';

part 'movie_state.dart';

class MoviesCubit extends Cubit<MoviesState> {
  final GetTrendingMoviesUseCase getTrendingMoviesUsecase;
  final GetNowPlayingMoviesUseCase getNowPlayingMoviesUsecase;

  MoviesCubit({
    required this.getTrendingMoviesUsecase,
    required this.getNowPlayingMoviesUsecase,
  }) : super(MoviesInitial());

  List<MovieEntity> _trending = [];
  List<MovieEntity> _nowPlaying = [];

  List<MovieEntity> get trending => _trending;
  List<MovieEntity> get nowPlaying => _nowPlaying;

  Future<void> loadTrendingMovies() async {
    emit(TrendingMoviesLoading());
    final result = await getTrendingMoviesUsecase.call();
    result.fold((failure) => emit(MoviesError(failure.message)), (data) {
      _trending = data;
      emit(TrendingMoviesLoaded());
    });
  }

  Future<void> loadNowPlayingMovies() async {
    emit(NowPlayingMoviesLoading());
    final result = await getNowPlayingMoviesUsecase.call();
    result.fold((failure) => emit(MoviesError(failure.message)), (data) {
      _nowPlaying = data;
      emit(NowPlayingMoviesLoaded());
    });
  }

  Future<void> refreshMovies() async {
    loadTrendingMovies();
    loadNowPlayingMovies();
  }
}
