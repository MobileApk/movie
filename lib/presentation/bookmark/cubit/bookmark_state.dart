part of 'bookmark_cubit.dart';

sealed class BookmarksState extends Equatable {
  const BookmarksState();

  @override
  List<Object?> get props => [];
}

final class BookmarksInitial extends BookmarksState {}

class BookmarksLoading extends BookmarksState {}

class BookmarksLoaded extends BookmarksState {
  const BookmarksLoaded();
}

class BookmarksError extends BookmarksState {
  final String message;

  const BookmarksError(this.message);

  @override
  List<Object?> get props => [message];
}
