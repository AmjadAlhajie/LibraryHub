import 'package:libraryhub/features/library/data/models/library_models.dart';

abstract class LibraryRepository {
  Future<List<BookModel>> getBooks();
  Future<BookModel> getBook(int id);
  Future<List<CategoryModel>> getCategories();
  Future<List<BookModel>> getBooksByCategory(int id);
  Future<List<BookModel>> searchBooks(String query);
  Future<List<BookModel>> getFavorites();
  Future<void> addFavorite(int bookId);
  Future<void> removeFavorite(int bookId);
  Future<List<CartBook>> getCart();
  Future<void> addCartBook(int bookId, int quantity);
  Future<void> updateCartBook(int bookId, int quantity);
  Future<void> setReturnDate(int bookId, DateTime date);
  Future<void> removeCartBook(int bookId);
  Future<void> clearCart();
  Future<OrderModel> confirmOrder();
  Future<List<OrderModel>> getOrders();
  Future<UserProfile> getProfile();
  Future<ProfileUpdateResult> updateEmail(String email);
  Future<List<AppNotification>> getNotifications();
  Future<int> getUnreadNotificationCount();
  Future<void> markNotificationRead(String id);
  Future<void> markAllNotificationsRead();
  Future<Map<String, dynamic>> getWallet();
  Future<Map<String, dynamic>> getWalletTransactions();
}
