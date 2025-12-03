import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movie/domain/entities/movie_entity.dart';
import 'package:movie/domain/usecases/get_bookmark_usecase.dart';
import 'package:movie/domain/usecases/toggle_bookmark_usecase.dart';

part 'bookmark_state.dart';

class BookmarksCubit extends Cubit<BookmarksState> {
  final GetBookmarkedMoviesUseCase getBookmarkedMoviesUsecase;
  final ToggleBookmarkMovieUseCase toggleBookmarkUsecase;

  BookmarksCubit({
    required this.getBookmarkedMoviesUsecase,
    required this.toggleBookmarkUsecase,
  }) : super(BookmarksInitial());

  final List<MovieEntity> _movies = [];

  List<MovieEntity> get movies => _movies;

  Future<void> loadBookmarks() async {
    emit(BookmarksLoading());
    final result = await getBookmarkedMoviesUsecase.call();
    result.fold((failure) => emit(BookmarksError(failure.message)), (data) {
      _movies.addAll(data);
      emit(BookmarksLoaded());
    });
  }

  Future<void> removeBookmark(int movieId) async {
    final currentState = state;
    if (currentState is! BookmarksLoaded) return;

    final movieToRemove = movies.firstWhere(
      (movie) => movie.id == movieId,
      orElse: () => MovieEntity(
        id: -1,
        title: '',
        overview: '',
        voteAverage: 0,
        voteCount: 0,
      ),
    );

    if (movieToRemove.id == -1) return;

    final result = await toggleBookmarkUsecase.call(
      movieId: movieId,
      isCurrentlyBookmarked: true,
    );

    result.fold((failure) => emit(BookmarksError(failure.message)), (
      newStatus,
    ) {
      if (!newStatus) {
        _movies.removeWhere((movie) => movie.id == movieId);
        emit(BookmarksLoaded());
      }
    });
  }

  Future<void> toggleBookmarkStatus(int movieId, bool currentStatus) async {
    final result = await toggleBookmarkUsecase(
      movieId: movieId,
      isCurrentlyBookmarked: currentStatus,
    );

    result.fold((failure) => emit(BookmarksError(failure.message)), (
      newStatus,
    ) async {
      if (newStatus) {
        await loadBookmarks();
      } else {
        await removeBookmark(movieId);
      }
    });
  }

  void refresh() => loadBookmarks();

  bool isMovieBookmarked(int movieId) {
    return _movies.any((movie) => movie.id == movieId);
  }

  void clearBookmarks() async {
    emit(BookmarksLoading());

    final moviesToRemove = List<MovieEntity>.from(_movies);

    bool hasError = false;

    for (final movie in moviesToRemove) {
      final result = await toggleBookmarkUsecase(
        movieId: movie.id,
        isCurrentlyBookmarked: true,
      );

      result.fold((failure) {
        emit(BookmarksError(failure.message));
        hasError = true;
      }, (_) {});

      if (hasError) return;
    }

    _movies.clear();
    emit(BookmarksLoaded());
  }
}
