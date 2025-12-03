import 'package:dartz/dartz.dart';
import 'package:movie/core/failures.dart';
import 'package:movie/domain/entities/movie_entity.dart';
import 'package:movie/domain/repositories/movie_repository.dart';

class GetMovieDetailsUseCase {
  final MovieRepository repository;

  GetMovieDetailsUseCase(this.repository);

  Future<Either<Failure, MovieEntity>> call({
    required int movieId,
  }) async {
    if (movieId <= 0) {
      return Left(InvalidInputFailure('Invalid movie ID'));
    }
    
    try {
      final movie = await repository.getMovieDetails(movieId);
      return Right(movie);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}