import 'package:dartz/dartz.dart';
import 'package:movie/core/failures.dart';
import 'package:movie/domain/entities/movie_entity.dart';
import 'package:movie/domain/repositories/movie_repository.dart';

class SearchMovieUseCase {
  final MovieRepository repository;

  SearchMovieUseCase(this.repository);

  Future<Either<Failure, List<MovieEntity>>> call({
    required String query,
    int page = 1,
  }) async {
    if (query.isEmpty) {
      return Left(InvalidInputFailure('Search query cannot be empty'));
    }
    
    try {
      final movies = await repository.searchMovies(query: query, page: page);
      return Right(movies);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
