import 'package:dio/dio.dart';
import 'package:intl/intl.dart';
import 'package:libraryhub/core/network/api_error.dart';
import 'package:libraryhub/features/library/data/datasources/library_api_client.dart';
import 'package:libraryhub/features/library/data/models/library_models.dart';
import 'package:libraryhub/features/library/domain/library_repository.dart';

class LibraryRepositoryImpl implements LibraryRepository {
  final LibraryApiClient apiClient;

  LibraryRepositoryImpl(this.apiClient);

  ApiFailure _failure(DioException error) {
    final response = error.response;
    if (response != null) {
      return ApiFailure.fromResponse(response.statusCode, response.data);
    }

    switch (error.type) {
      case DioExceptionType.connectionTimeout:
        return const ApiFailure(
          message: 'Could not connect to the server before the connection timed out.',
        );
      case DioExceptionType.sendTimeout:
        return const ApiFailure(
          message: 'The request could not be sent before the send timeout.',
        );
      case DioExceptionType.receiveTimeout:
        return const ApiFailure(
          message: 'The server did not respond before the receive timeout.',
        );
      case DioExceptionType.connectionError:
        return const ApiFailure(message: 'Unable to connect to the server.');
      default:
        return const ApiFailure(message: 'Network request failed.');
    }
  }

  Future<T> _request<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on DioException catch (error) {
      throw _failure(error);
    }
  }

  List<Map<String, dynamic>> _mapList(dynamic value) {
    if (value is! List) return const [];
    return value
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  Map<String, dynamic> _mapResponse(dynamic value) {
    if (value is Map) return Map<String, dynamic>.from(value);
    throw const ApiFailure(message: 'The server returned an invalid response.');
  }

  @override
  Future<List<BookModel>> getBooks() => _request(() async {
    final response = _mapResponse(await apiClient.getBooks());
    return _mapList(response['books']).map(BookModel.fromJson).toList();
  });

  @override
  Future<BookModel> getBook(int id) => _request(() async {
    final response = _mapResponse(await apiClient.getBook(id));
    final book = response['book'];
    if (book is! Map) {
      throw const ApiFailure(message: 'The book response was invalid.');
    }
    return BookModel.fromJson(Map<String, dynamic>.from(book));
  });

  @override
  Future<List<CategoryModel>> getCategories() => _request(() async {
    final response = _mapResponse(await apiClient.getCategories());
    return _mapList(response['categories'])
        .map(CategoryModel.fromJson)
        .toList();
  });

  @override
  Future<List<BookModel>> getBooksByCategory(int id) => _request(() async {
    final response = _mapResponse(await apiClient.getCategoryBooks(id));
    return _mapList(response['books']).map(BookModel.fromJson).toList();
  });

  @override
  Future<List<BookModel>> searchBooks(String query) => _request(() async {
    final response = _mapResponse(await apiClient.searchBooks(query));
    return _mapList(response['books']).map(BookModel.fromJson).toList();
  });

  @override
  Future<List<BookModel>> getFavorites() => _request(() async {
    final response = _mapResponse(await apiClient.getFavorites());
    return _mapList(response['favorites']).map(BookModel.fromJson).toList();
  });

  @override
  Future<void> addFavorite(int bookId) => _request(() async {
    await apiClient.addFavorite(bookId);
  });

  @override
  Future<void> removeFavorite(int bookId) => _request(() async {
    await apiClient.removeFavorite(bookId);
  });

  @override
  Future<List<CartBook>> getCart() async {
    try {
      final response = _mapResponse(await apiClient.getCart());
      final cart = response['cart'];
      if (cart is! Map) return const [];
      final data = Map<String, dynamic>.from(cart);
      return _mapList(data['books']).map(CartBook.fromJson).toList();
    } on DioException catch (error) {
      if (error.response?.statusCode == 404) return const [];
      throw _failure(error);
    }
  }

  @override
  Future<void> addCartBook(int bookId, int quantity) => _request(() async {
    await apiClient.addCartBook(bookId, {'quantity': quantity});
  });

  @override
  Future<void> updateCartBook(int bookId, int quantity) => _request(() async {
    await apiClient.updateCartBook(bookId, {'quantity': quantity});
  });

  @override
  Future<void> setReturnDate(int bookId, DateTime date) => _request(() async {
    await apiClient.setReturnDate(bookId, {
      'return_date': DateFormat('yyyy-MM-dd').format(date),
    });
  });

  @override
  Future<void> removeCartBook(int bookId) => _request(() async {
    await apiClient.removeCartBook(bookId);
  });

  @override
  Future<void> clearCart() => _request(() async {
    await apiClient.clearCart();
  });

  @override
  Future<OrderModel> confirmOrder() =>
      _request(() async {
        final response = _mapResponse(await apiClient.confirmOrder({}));
        return OrderModel.fromJson(response);
      });

  @override
  Future<List<OrderModel>> getOrders() => _request(() async {
    final response = _mapResponse(await apiClient.getOrders());
    return _mapList(response['orders']).map(OrderModel.fromJson).toList();
  });

  @override
  Future<UserProfile> getProfile() => _request(() async {
    final response = _mapResponse(await apiClient.getProfile());
    return UserProfile.fromJson(response);
  });

  @override
  Future<ProfileUpdateResult> updateEmail(String email) => _request(() async {
    final response = _mapResponse(
      await apiClient.updateProfile({'email': email.trim()}),
    );
    return ProfileUpdateResult.fromJson(response);
  });

  @override
  Future<List<AppNotification>> getNotifications() => _request(() async {
    final response = _mapResponse(await apiClient.getNotifications(null));
    return _mapList(response['data']).map(AppNotification.fromJson).toList();
  });

  @override
  Future<int> getUnreadNotificationCount() => _request(() async {
    final response = _mapResponse(await apiClient.getUnreadNotificationCount());
    final rawCount = response['unread_count'];
    final count = rawCount is int
        ? rawCount
        : int.tryParse(rawCount?.toString() ?? '');
    if (count == null || count < 0) {
      throw const ApiFailure(
        message: 'The notification count response was invalid.',
      );
    }
    return count;
  });

  @override
  Future<void> markNotificationRead(String id) => _request(() async {
    await apiClient.markNotificationRead(id);
  });

  @override
  Future<void> markAllNotificationsRead() => _request(() async {
    await apiClient.markAllNotificationsRead();
  });

  @override
  Future<Map<String, dynamic>> getWallet() => _request(() async {
    final response = _mapResponse(await apiClient.getWallet());
    return response;
  });

  @override
  Future<Map<String, dynamic>> getWalletTransactions() => _request(() async {
    final response = _mapResponse(await apiClient.getWalletTransactions());
    return response;
  });
}
