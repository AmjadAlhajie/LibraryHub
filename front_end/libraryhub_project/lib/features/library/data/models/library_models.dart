import 'package:libraryhub/core/network/api_constants.dart';

int _asInt(dynamic value) {
  if (value is int) return value;
  return int.tryParse(value?.toString() ?? '') ?? 0;
}

double _asDouble(dynamic value) {
  if (value is num) return value.toDouble();
  return double.tryParse(value?.toString() ?? '') ?? 0;
}

String? _asNullableString(dynamic value) {
  final text = value?.toString();
  return text == null || text.isEmpty ? null : text;
}

String storageImageUrl(String? path) {
  if (path == null || path.isEmpty) return '';
  final uri = Uri.tryParse(path);
  if (uri != null && uri.hasScheme) return path;
  final cleanPath = path.startsWith('/') ? path.substring(1) : path;
  final storagePath = cleanPath.startsWith('storage/')
      ? cleanPath
      : 'storage/$cleanPath';
  final base = Uri.parse(ApiConstants.baseUrl);
  return base.replace(path: '/$storagePath').toString();
}

class CategoryModel {
  final int id;
  final String name;

  const CategoryModel({required this.id, required this.name});

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: _asInt(json['id']),
      name: json['name']?.toString() ?? '',
    );
  }
}

class BookModel {
  final int id;
  final String title;
  final String author;
  final String description;
  final String? image;
  final double price;
  final int quantity;
  final List<CategoryModel> categories;

  const BookModel({
    required this.id,
    required this.title,
    required this.author,
    required this.description,
    required this.price,
    required this.quantity,
    this.image,
    this.categories = const [],
  });

  String get imageUrl => storageImageUrl(image);

  factory BookModel.fromJson(Map<String, dynamic> json) {
    final categoriesJson = json['categories'];
    return BookModel(
      id: _asInt(json['id']),
      title: json['title']?.toString() ?? '',
      author: json['author']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      image: _asNullableString(json['image']),
      price: _asDouble(json['price']),
      quantity: _asInt(json['quantity']),
      categories: categoriesJson is List
          ? categoriesJson
                .whereType<Map>()
                .map(
                  (item) =>
                      CategoryModel.fromJson(Map<String, dynamic>.from(item)),
                )
                .toList()
          : const [],
    );
  }
}

class CartBook {
  final BookModel book;
  final int quantity;
  final DateTime? returnDate;

  const CartBook({required this.book, required this.quantity, this.returnDate});

  factory CartBook.fromJson(Map<String, dynamic> json) {
    final pivot = json['pivot'] is Map
        ? Map<String, dynamic>.from(json['pivot'] as Map)
        : <String, dynamic>{};
    return CartBook(
      book: BookModel.fromJson(json),
      quantity: _asInt(pivot['quantity']),
      returnDate: DateTime.tryParse(pivot['return_date']?.toString() ?? ''),
    );
  }

  double get lineTotal => book.price * quantity;
}

class OrderModel {
  final int id;
  final String borrowingStatus;
  final String paymentStatus;
  final double totalPrice;
  final DateTime? createdAt;
  final List<CartBook> books;

  const OrderModel({
    required this.id,
    required this.borrowingStatus,
    required this.paymentStatus,
    required this.totalPrice,
    required this.books,
    this.createdAt,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    final booksJson = json['books'];
    return OrderModel(
      id: _asInt(json['id']),
      borrowingStatus: json['borrowing_status']?.toString() ?? 'preparing',
      paymentStatus: json['payment_status']?.toString() ?? 'pending',
      totalPrice: _asDouble(json['total_price']),
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? ''),
      books: booksJson is List
          ? booksJson
                .whereType<Map>()
                .map(
                  (item) => CartBook.fromJson(Map<String, dynamic>.from(item)),
                )
                .toList()
          : const [],
    );
  }
}

class UserProfile {
  final String name;
  final String phone;
  final String? email;
  final String? image;

  const UserProfile({
    required this.name,
    required this.phone,
    this.email,
    this.image,
  });

  String get imageUrl => storageImageUrl(image);

  UserProfile copyWith({
    String? name,
    String? phone,
    String? email,
    String? image,
  }) {
    return UserProfile(
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      image: image ?? this.image,
    );
  }

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    final profileValue = json['profile'];
    final data = <String, dynamic>{
      ...json,
      if (profileValue is Map) ...Map<String, dynamic>.from(profileValue),
    };
    return UserProfile(
      name: data['name']?.toString() ?? '',
      phone: data['phone']?.toString() ?? '',
      email: _asNullableString(data['email']),
      image: _asNullableString(data['image']),
    );
  }
}

class ProfileVerification {
  final String email;
  final String status;
  final int? resendSeconds;

  const ProfileVerification({
    required this.email,
    required this.status,
    this.resendSeconds,
  });

  factory ProfileVerification.fromJson(Map<String, dynamic> json) {
    return ProfileVerification(
      email: json['email']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      resendSeconds: json['resend_available_in_seconds'] is int
          ? json['resend_available_in_seconds'] as int
          : null,
    );
  }
}

class ProfileUpdateResult {
  final UserProfile profile;
  final ProfileVerification? verification;

  const ProfileUpdateResult({required this.profile, this.verification});

  factory ProfileUpdateResult.fromJson(Map<String, dynamic> json) {
    final verification = json['verification'];
    return ProfileUpdateResult(
      profile: UserProfile.fromJson(json),
      verification: verification is Map
          ? ProfileVerification.fromJson(
              Map<String, dynamic>.from(verification),
            )
          : null,
    );
  }
}

class AppNotification {
  final String id;
  final String title;
  final String body;
  final String? readAt;

  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    this.readAt,
  });

  bool get isRead => readAt != null;

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    final payload = json['data'] is Map
        ? Map<String, dynamic>.from(json['data'] as Map)
        : <String, dynamic>{};
    return AppNotification(
      id: json['id']?.toString() ?? '',
      title: payload['title']?.toString() ?? '',
      body: payload['body']?.toString() ?? '',
      readAt: _asNullableString(json['read_at']),
    );
  }
}
