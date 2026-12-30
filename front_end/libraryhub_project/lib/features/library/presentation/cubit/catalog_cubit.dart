import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:libraryhub/core/network/api_error.dart';
import 'package:libraryhub/features/library/data/models/library_models.dart';
import 'package:libraryhub/features/library/domain/library_repository.dart';

class CatalogState {
  final List<BookModel> books;
  final List<CategoryModel> categories;
  final List<BookModel> categoryBooks;
  final BookModel? selectedBook;
  final int? selectedCategoryId;
  final String query;
  final bool loading;
  final String? error;

  const CatalogState({
    this.books = const [],
    this.categories = const [],
    this.categoryBooks = const [],
    this.selectedBook,
    this.selectedCategoryId,
    this.query = '',
    this.loading = false,
    this.error,
  });

  List<BookModel> get visibleBooks {
    final source = selectedCategoryId == null ? books : categoryBooks;
    final term = query.trim().toLowerCase();
    if (term.isEmpty) return source;
    return source
        .where(
          (book) =>
              book.title.toLowerCase().contains(term) ||
              book.author.toLowerCase().contains(term),
        )
        .toList();
  }

  CatalogState copyWith({
    List<BookModel>? books,
    List<CategoryModel>? categories,
    List<BookModel>? categoryBooks,
    BookModel? selectedBook,
    bool clearSelectedBook = false,
    int? selectedCategoryId,
    bool clearCategory = false,
    String? query,
    bool? loading,
    String? error,
    bool clearError = false,
  }) {
    return CatalogState(
      books: books ?? this.books,
      categories: categories ?? this.categories,
      categoryBooks: categoryBooks ?? this.categoryBooks,
      selectedBook: clearSelectedBook
          ? null
          : selectedBook ?? this.selectedBook,
      selectedCategoryId: clearCategory
          ? null
          : selectedCategoryId ?? this.selectedCategoryId,
      query: query ?? this.query,
      loading: loading ?? this.loading,
      error: clearError ? null : error ?? this.error,
    );
  }
}

class CatalogCubit extends Cubit<CatalogState> {
  final LibraryRepository repository;

  CatalogCubit(this.repository) : super(const CatalogState());

  Future<void> load() async {
    final selectedCategoryId = state.selectedCategoryId;
    emit(state.copyWith(loading: true, clearError: true));
    try {
      final books = await repository.getBooks();
      final categories = await repository.getCategories();
      final categoryBooks = selectedCategoryId == null
          ? state.categoryBooks
          : await repository.getBooksByCategory(selectedCategoryId);
      emit(
        state.copyWith(
          books: books,
          categories: categories,
          categoryBooks: categoryBooks,
          loading: false,
        ),
      );
    } on ApiFailure catch (failure) {
      emit(state.copyWith(loading: false, error: failure.message));
    }
  }

  Future<void> loadBook(int id) async {
    emit(
      state.copyWith(loading: true, clearError: true, clearSelectedBook: true),
    );
    try {
      final book = await repository.getBook(id);
      emit(state.copyWith(loading: false, selectedBook: book));
    } on ApiFailure catch (failure) {
      emit(state.copyWith(loading: false, error: failure.message));
    }
  }

  Future<void> selectCategory(int? id) async {
    if (id == null) {
      emit(state.copyWith(clearCategory: true, categoryBooks: const []));
      return;
    }
    emit(
      state.copyWith(loading: true, selectedCategoryId: id, clearError: true),
    );
    try {
      final books = await repository.getBooksByCategory(id);
      emit(state.copyWith(loading: false, categoryBooks: books));
    } on ApiFailure catch (failure) {
      emit(state.copyWith(loading: false, error: failure.message));
    }
  }

  Future<void> search(String query) async {
    emit(state.copyWith(loading: true, query: query, clearError: true));
    try {
      final books = await repository.searchBooks(query);
      emit(
        state.copyWith(books: books, categoryBooks: const [], loading: false),
      );
    } on ApiFailure catch (failure) {
      emit(state.copyWith(loading: false, error: failure.message));
    }
  }

  void updateQuery(String query) {
    emit(state.copyWith(query: query));
  }
}
