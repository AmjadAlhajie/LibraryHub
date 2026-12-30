import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:libraryhub/core/network/api_constants.dart';
import 'package:libraryhub/features/library/data/datasources/library_api_client.dart';
import 'package:libraryhub/features/library/data/models/library_models.dart';

class _RouteCaptureAdapter implements HttpClientAdapter {
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return ResponseBody.fromString(
      '{}',
      200,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  test(
    'Retrofit composes Laravel API paths for customer library actions',
    () async {
      final dio = Dio(BaseOptions(baseUrl: ApiConstants.baseUrl));
      final adapter = _RouteCaptureAdapter();
      dio.httpClientAdapter = adapter;
      final api = LibraryApiClient(dio);

      await api.getBooks();
      await api.getBook(7);
      await api.getCategories();
      await api.getCategoryBooks(3);
      await api.getFavorites();
      await api.addFavorite(7);
      await api.removeFavorite(7);
      await api.getCart();
      await api.addCartBook(7, {'quantity': 1});
      await api.updateCartBook(7, {'quantity': 2});
      await api.setReturnDate(7, {'return_date': '2026-03-20'});
      await api.removeCartBook(7);
      await api.clearCart();
      await api.confirmOrder({});
      await api.getOrders();
      await api.getProfile();
      await api.updateProfile({'email': 'reader@example.com'});
      await api.getNotifications(null);
      await api.getUnreadNotificationCount();
      await api.markNotificationRead('notification-id');
      await api.markAllNotificationsRead();

      expect(
        adapter.requests.map(
          (request) => '${request.method} ${request.uri.path}',
        ),
        [
          'GET /api/books/all',
          'GET /api/books/7',
          'GET /api/categories',
          'GET /api/categories/3/books',
          'GET /api/favorites',
          'POST /api/favorites/7',
          'DELETE /api/favorites/7',
          'GET /api/cart/',
          'POST /api/cart/7',
          'PUT /api/cart/7',
          'PUT /api/cart/7/return-date',
          'DELETE /api/cart/7',
          'DELETE /api/cart/',
          'POST /api/confirmOrder',
          'GET /api/orders',
          'GET /api/profile',
          'POST /api/profile',
          'GET /api/notifications',
          'GET /api/notifications/unread-count',
          'POST /api/notifications/notification-id/read',
          'POST /api/notifications/read-all',
        ],
      );
      expect(
        adapter.requests.every(
          (request) =>
              request.uri.scheme == 'http' &&
              request.uri.host == '127.0.0.1' &&
              request.uri.port == 8000,
        ),
        isTrue,
      );
      expect(adapter.requests[13].data, {});
      dio.close(force: true);
    },
  );

  test('book and order models parse actual nested API fields', () {
    final book = BookModel.fromJson({
      'id': 7,
      'title': 'A Library Book',
      'author': 'An Author',
      'description': 'Description',
      'image': 'books_photos/cover.png',
      'price': '12.50',
      'quantity': 4,
      'categories': [
        {'id': 3, 'name': 'History'},
      ],
    });
    final order = OrderModel.fromJson({
      'id': 9,
      'borrowing_status': 'preparing',
      'payment_status': 'pending',
      'total_price': 25,
      'books': [
        {
          ...{
            'id': 7,
            'title': 'A Library Book',
            'author': 'An Author',
            'description': 'Description',
            'image': 'books_photos/cover.png',
            'price': 12.5,
            'quantity': 4,
          },
          'pivot': {'quantity': 2, 'return_date': '2026-03-20'},
        },
      ],
    });

    expect(
      book.imageUrl,
      'http://127.0.0.1:8000/storage/books_photos/cover.png',
    );
    expect(book.categories.single.name, 'History');
    expect(order.borrowingStatus, 'preparing');
    expect(order.books.single.quantity, 2);
    expect(order.books.single.returnDate, DateTime(2026, 3, 20));
  });
}
