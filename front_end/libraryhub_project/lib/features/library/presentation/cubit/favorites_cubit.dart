import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:libraryhub/core/network/api_error.dart';
import 'package:libraryhub/features/library/data/models/library_models.dart';
import 'package:libraryhub/features/library/domain/library_repository.dart';

class FavoritesState {
  final List<BookModel> books;
  final bool loading;
  final String? error;

  const FavoritesState({
    this.books = const [],
    this.loading = false,
    this.error,
  });

  FavoritesState copyWith({
    List<BookModel>? books,
    bool? loading,
    String? error,
    bool clearError = false,
  }) {
    return FavoritesState(
      books: books ?? this.books,
      loading: loading ?? this.loading,
      error: clearError ? null : error ?? this.error,
    );
  }
}

class FavoritesCubit extends Cubit<FavoritesState> {
  final LibraryRepository repository;

  FavoritesCubit(this.repository) : super(const FavoritesState());

  Future<void> load() async {
    emit(state.copyWith(loading: true, clearError: true));
    try {
      final books = await repository.getFavorites();
      emit(state.copyWith(books: books, loading: false));
    } on ApiFailure catch (failure) {
      emit(state.copyWith(loading: false, error: failure.message));
    }
  }

  Future<bool> toggle(BookModel book) async {
    final alreadySaved = state.books.any((item) => item.id == book.id);
    try {
      if (alreadySaved) {
        await repository.removeFavorite(book.id);
      } else {
        await repository.addFavorite(book.id);
      }
      await load();
      return state.error == null;
    } on ApiFailure catch (failure) {
      emit(state.copyWith(error: failure.message));
      return false;
    }
  }
}
