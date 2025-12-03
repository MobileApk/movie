import 'package:dartz/dartz.dart';
import 'package:movie/core/failures.dart';
import 'package:movie/domain/repositories/movie_repository.dart';

class IsMovieBookmarkedUseCase {
  final MovieRepository repository;

  IsMovieBookmarkedUseCase(this.repository);

  Future<Either<Failure, bool>> call({
    required int movieId,
  }) async {
    if (movieId <= 0) {
      return Left(InvalidInputFailure('Invalid movie ID'));
    }
    
    try {
      final isBookmarked = await repository.isMovieBookmarked(movieId);
      return Right(isBookmarked);
    } catch (e) {
      return Left(LocalStorageFailure(e.toString()));
    }
  }
}