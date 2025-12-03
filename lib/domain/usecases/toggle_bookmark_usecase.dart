import 'package:dartz/dartz.dart';
import 'package:movie/core/failures.dart';
import 'package:movie/domain/repositories/movie_repository.dart';

class ToggleBookmarkMovieUseCase {
  final MovieRepository repository;

  ToggleBookmarkMovieUseCase(this.repository);

  Future<Either<Failure, bool>> call({
    required int movieId,
    required bool isCurrentlyBookmarked,
  }) async {
    if (movieId <= 0) {
      return Left(InvalidInputFailure('Invalid movie ID'));
    }
    
    try {
      if (isCurrentlyBookmarked) {
        await repository.unbookmarkMovie(movieId);
      } else {
        await repository.bookmarkMovie(movieId);
      }
      return Right(!isCurrentlyBookmarked);
    } catch (e) {
      return Left(LocalStorageFailure(e.toString()));
    }
  }
}