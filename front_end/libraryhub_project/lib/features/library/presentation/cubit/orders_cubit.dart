import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:libraryhub/core/network/api_error.dart';
import 'package:libraryhub/features/library/data/models/library_models.dart';
import 'package:libraryhub/features/library/domain/library_repository.dart';

class OrdersState {
  final List<OrderModel> orders;
  final bool loading;
  final String? error;

  const OrdersState({this.orders = const [], this.loading = false, this.error});
}

class OrdersCubit extends Cubit<OrdersState> {
  final LibraryRepository repository;

  OrdersCubit(this.repository) : super(const OrdersState());

  Future<void> load() async {
    emit(OrdersState(orders: state.orders, loading: true));
    try {
      emit(OrdersState(orders: await repository.getOrders()));
    } on ApiFailure catch (failure) {
      emit(OrdersState(orders: state.orders, error: failure.message));
    }
  }
}
