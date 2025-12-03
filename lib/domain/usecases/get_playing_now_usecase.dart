import 'package:dartz/dartz.dart';
import 'package:movie/core/failures.dart';
import 'package:movie/domain/entities/movie_entity.dart';
import 'package:movie/domain/repositories/movie_repository.dart';

class GetNowPlayingMoviesUseCase {
  final MovieRepository repository;

  GetNowPlayingMoviesUseCase(this.repository);

  Future<Either<Failure, List<MovieEntity>>> call({
    int page = 1,
  }) async {
    try {
      final movies = await repository.getNowPlayingMovies(page: page);
      return Right(movies);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}