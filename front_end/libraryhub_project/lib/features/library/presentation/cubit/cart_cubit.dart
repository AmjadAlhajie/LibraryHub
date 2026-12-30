import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:libraryhub/core/network/api_error.dart';
import 'package:libraryhub/features/library/data/models/library_models.dart';
import 'package:libraryhub/features/library/domain/library_repository.dart';

class CartState {
  final List<CartBook> items;
  final bool loading;
  final String? error;
  final OrderModel? lastOrder;

  const CartState({
    this.items = const [],
    this.loading = false,
    this.error,
    this.lastOrder,
  });

  double get total => items.fold(0, (sum, item) => sum + item.lineTotal);

  CartState copyWith({
    List<CartBook>? items,
    bool? loading,
    String? error,
    bool clearError = false,
    OrderModel? lastOrder,
    bool clearLastOrder = false,
  }) {
    return CartState(
      items: items ?? this.items,
      loading: loading ?? this.loading,
      error: clearError ? null : error ?? this.error,
      lastOrder: clearLastOrder ? null : lastOrder ?? this.lastOrder,
    );
  }
}

class CartCubit extends Cubit<CartState> {
  final LibraryRepository repository;

  CartCubit(this.repository) : super(const CartState());

  Future<void> load() async {
    emit(state.copyWith(loading: true, clearError: true));
    try {
      final items = await repository.getCart();
      emit(state.copyWith(items: items, loading: false));
    } on ApiFailure catch (failure) {
      emit(state.copyWith(loading: false, error: failure.message));
    }
  }

  Future<bool> add(BookModel book, {int quantity = 1}) =>
      _mutate(() => repository.addCartBook(book.id, quantity));

  Future<bool> setQuantity(CartBook item, int quantity) {
    if (quantity < 1 || quantity > item.book.quantity) {
      return Future.value(false);
    }
    return _mutate(() => repository.updateCartBook(item.book.id, quantity));
  }

  Future<bool> setReturnDate(int bookId, DateTime date) =>
      _mutate(() => repository.setReturnDate(bookId, date));

  Future<bool> remove(int bookId) =>
      _mutate(() => repository.removeCartBook(bookId));

  Future<bool> _mutate(Future<void> Function() action) async {
    emit(state.copyWith(loading: true, clearError: true));
    try {
      await action();
      final items = await repository.getCart();
      emit(state.copyWith(items: items, loading: false));
      return true;
    } on ApiFailure catch (failure) {
      emit(state.copyWith(loading: false, error: failure.message));
      return false;
    }
  }

  Future<bool> checkout() async {
    emit(state.copyWith(loading: true, clearError: true, clearLastOrder: true));
    try {
      final order = await repository.confirmOrder();
      emit(state.copyWith(items: const [], lastOrder: order, loading: false));
      return true;
    } on ApiFailure catch (failure) {
      emit(state.copyWith(loading: false, error: failure.message));
      return false;
    }
  }
}
