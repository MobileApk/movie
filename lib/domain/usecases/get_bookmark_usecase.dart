import 'package:dartz/dartz.dart';
import 'package:movie/core/failures.dart';
import 'package:movie/domain/entities/movie_entity.dart';
import 'package:movie/domain/repositories/movie_repository.dart';

class GetBookmarkedMoviesUseCase {
  final MovieRepository repository;

  GetBookmarkedMoviesUseCase(this.repository);

  Future<Either<Failure, List<MovieEntity>>> call() async {
    try {
      final movies = await repository.getBookmarkedMovies();
      return Right(movies);
    } catch (e) {
      return Left(LocalStorageFailure(e.toString()));
    }
  }
}