part of 'movie_cubit.dart';

sealed class MoviesState extends Equatable {
  @override
  List<Object?> get props => [];
}

final class MoviesInitial extends MoviesState {}

final class TrendingMoviesLoading extends MoviesState {}

final class NowPlayingMoviesLoading extends MoviesState {}

class TrendingMoviesLoaded extends MoviesState {}

class NowPlayingMoviesLoaded extends MoviesState {}

class MoviesError extends MoviesState {
  final String message;

  MoviesError(this.message);

  @override
  List<Object?> get props => [message];
}
