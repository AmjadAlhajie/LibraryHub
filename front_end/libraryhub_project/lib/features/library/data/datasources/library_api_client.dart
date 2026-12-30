import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

part 'library_api_client.g.dart';

@RestApi()
abstract class LibraryApiClient {
  factory LibraryApiClient(Dio dio, {String baseUrl}) = _LibraryApiClient;

  @GET('/books/all')
  Future<dynamic> getBooks();

  @GET('/books/{id}')
  Future<dynamic> getBook(@Path('id') int id);

  @GET('/books/search')
  Future<dynamic> searchBooks(@Query('q') String query);

  @GET('/categories')
  Future<dynamic> getCategories();

  @GET('/categories/{id}/books')
  Future<dynamic> getCategoryBooks(@Path('id') int id);

  @GET('/favorites')
  Future<dynamic> getFavorites();

  @POST('/favorites/{bookId}')
  Future<dynamic> addFavorite(@Path('bookId') int bookId);

  @DELETE('/favorites/{bookId}')
  Future<dynamic> removeFavorite(@Path('bookId') int bookId);

  @GET('/cart/')
  Future<dynamic> getCart();

  @POST('/cart/{bookId}')
  Future<dynamic> addCartBook(
    @Path('bookId') int bookId,
    @Body() Map<String, dynamic> body,
  );

  @PUT('/cart/{bookId}')
  Future<dynamic> updateCartBook(
    @Path('bookId') int bookId,
    @Body() Map<String, dynamic> body,
  );

  @PUT('/cart/{bookId}/return-date')
  Future<dynamic> setReturnDate(
    @Path('bookId') int bookId,
    @Body() Map<String, dynamic> body,
  );

  @DELETE('/cart/{bookId}')
  Future<dynamic> removeCartBook(@Path('bookId') int bookId);

  @DELETE('/cart/')
  Future<dynamic> clearCart();

  @POST('/confirmOrder')
  Future<dynamic> confirmOrder(@Body() Map<String, dynamic> body);

  @GET('/orders')
  Future<dynamic> getOrders();

  @GET('/profile')
  Future<dynamic> getProfile();

  @POST('/profile')
  Future<dynamic> updateProfile(@Body() Map<String, dynamic> body);

  @GET('/notifications')
  Future<dynamic> getNotifications(@Query('page') int? page);

  @GET('/notifications/unread-count')
  Future<dynamic> getUnreadNotificationCount();

  @POST('/notifications/{id}/read')
  Future<dynamic> markNotificationRead(@Path('id') String id);

  @POST('/notifications/read-all')
  Future<dynamic> markAllNotificationsRead();

  @GET('/wallet')
  Future<dynamic> getWallet();

  @GET('/wallet/transactions')
  Future<dynamic> getWalletTransactions();
}
