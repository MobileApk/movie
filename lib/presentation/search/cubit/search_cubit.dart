import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movie/domain/entities/movie_entity.dart';
import 'package:movie/domain/usecases/search_movie_usecase.dart';

part 'search_state.dart';

class SearchCubit extends Cubit<SearchState> {
  final SearchMovieUseCase searchMoviesUsecase;

  SearchCubit({required this.searchMoviesUsecase}) : super(SearchInitial());

  void searchQueryChanged(String query) async {
    emit(SearchLoading());
    final result = await searchMoviesUsecase.call(query: query);

    result.fold((failure) => emit(SearchError(failure.message)), (data) {
      emit(SearchLoaded(movies: data, query: query));
    });
  }
}
