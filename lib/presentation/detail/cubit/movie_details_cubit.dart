import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movie/domain/entities/movie_entity.dart';
import 'package:movie/domain/usecases/get_movie_detail_usecase.dart';
import 'package:movie/domain/usecases/toggle_bookmark_usecase.dart';

part 'movie_details_state.dart';

class MovieDetailsCubit extends Cubit<MovieDetailsState> {
  final GetMovieDetailsUseCase getMovieDetailsUseCase;
  final ToggleBookmarkMovieUseCase toggleBookmarkUseCase;

  MovieDetailsCubit({
    required this.getMovieDetailsUseCase,
    required this.toggleBookmarkUseCase,
  }) : super(MovieDetailsInitial());

  MovieEntity? _movie;

  MovieEntity? get movie => _movie;

  void updateMovie(MovieEntity data) {
    _movie = data;
    emit(MovieDetailsLoaded());
  }

  Future<void> getMovieById(int movieId) async {
    emit(MovieDetailsLoading());
    final result = await getMovieDetailsUseCase.call(movieId: movieId);

    result.fold((failure) => emit(MovieDetailsError(failure.message)), (
      movieData,
    ) {
      _movie = movieData;
      emit(MovieDetailsLoaded());
    });
  }

  bool get isBookmarked => _movie?.isBookmarked ?? false;
}
