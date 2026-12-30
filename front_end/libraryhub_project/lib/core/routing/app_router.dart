import 'package:easy_localization/easy_localization.dart';
import 'package:libraryhub/core/routing/routes.dart';
import 'package:material_ui/material_ui.dart';
import 'package:libraryhub/core/di/injection.dart';
import 'package:libraryhub/features/auth/presentation/pages/login_screen.dart';
import 'package:libraryhub/features/auth/presentation/pages/sign_up_screen.dart';
import 'package:libraryhub/features/auth/presentation/pages/otp_verification_screen.dart';
import 'package:libraryhub/features/auth/presentation/pages/customer_home_screen.dart';
import 'package:libraryhub/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:libraryhub/features/auth/presentation/cubit/otp_cubit.dart';
import 'package:libraryhub/features/onboarding/presentation/pages/onboarding_screen.dart';
import 'package:libraryhub/features/onboarding/presentation/cubit/onboarding_cubit.dart';
import 'package:libraryhub/features/library/presentation/cubit/cart_cubit.dart';
import 'package:libraryhub/features/library/presentation/cubit/catalog_cubit.dart';
import 'package:libraryhub/features/library/presentation/cubit/favorites_cubit.dart';
import 'package:libraryhub/features/library/presentation/cubit/notifications_cubit.dart';
import 'package:libraryhub/features/library/presentation/cubit/orders_cubit.dart';
import 'package:libraryhub/features/library/presentation/cubit/profile_cubit.dart';
import 'package:libraryhub/features/library/presentation/pages/book_details_screen.dart';
import 'package:libraryhub/features/library/presentation/pages/cart_screen.dart';
import 'package:libraryhub/features/library/presentation/pages/catalog_screen.dart';
import 'package:libraryhub/features/library/presentation/pages/categories_screen.dart';
import 'package:libraryhub/features/library/presentation/pages/favorites_screen.dart';
import 'package:libraryhub/features/library/presentation/pages/notifications_screen.dart';
import 'package:libraryhub/features/library/presentation/pages/orders_screen.dart';
import 'package:libraryhub/features/library/presentation/pages/profile_screen.dart';
import 'package:libraryhub/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:libraryhub/features/settings/presentation/pages/settings_screen.dart';
import 'package:libraryhub/features/library/presentation/pages/about_library_screen.dart';

class AppRouter {
  Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case Routes.onBoardingScreen:
        return MaterialPageRoute(
          builder: (_) => OnboardingScreen(cubit: getIt<OnboardingCubit>()),
        );
      case Routes.loginScreen:
        return MaterialPageRoute(
          builder: (_) => LoginScreen(cubit: getIt<AuthCubit>()),
        );
      case Routes.signUpScreen:
        return MaterialPageRoute(
          builder: (_) => SignUpScreen(cubit: getIt<AuthCubit>()),
        );
      case Routes.otpScreen:
        final arguments = settings.arguments;
        final String email = arguments is Map
            ? arguments['email']?.toString() ??
                  arguments['phone']?.toString() ??
                  ''
            : '';
        final int resendSeconds = arguments is Map
            ? (arguments['resendSeconds'] is int
                  ? arguments['resendSeconds'] as int
                  : 60)
            : 60;
        final bool deliveryFailed = arguments is Map
            ? arguments['deliveryFailed'] == true
            : false;
        final String? successRoute = arguments is Map
            ? arguments['successRoute']?.toString()
            : null;
        return MaterialPageRoute(
          builder: (_) => OtpVerificationScreen(
            cubit: getIt<OtpCubit>(),
            email: email,
            resendSeconds: resendSeconds,
            deliveryFailed: deliveryFailed,
            successRoute: successRoute,
          ),
        );
      case Routes.customerHomeScreen:
        return MaterialPageRoute(
          builder: (_) => CustomerHomeScreen(
            cubit: getIt<AuthCubit>(),
            catalogCubit: getIt<CatalogCubit>(),
          ),
        );
      case Routes.catalogScreen:
        final arguments = settings.arguments;
        final query = arguments is Map
            ? arguments['query']?.toString() ?? ''
            : '';
        final categoryIdValue = arguments is Map
            ? arguments['categoryId']
            : null;
        final categoryId = categoryIdValue is int
            ? categoryIdValue
            : int.tryParse(categoryIdValue?.toString() ?? '');
        return MaterialPageRoute(
          builder: (_) => CatalogScreen(
            catalogCubit: getIt<CatalogCubit>(),
            favoritesCubit: getIt<FavoritesCubit>(),
            initialQuery: query,
            categoryId: categoryId,
          ),
        );
      case Routes.categoriesScreen:
        return MaterialPageRoute(
          builder: (_) => CategoriesScreen(cubit: getIt<CatalogCubit>()),
        );
      case Routes.bookDetailsScreen:
        final arguments = settings.arguments;
        final id = arguments is int
            ? arguments
            : int.tryParse(arguments?.toString() ?? '');
        if (id == null) {
          return MaterialPageRoute(
            builder: (_) => Scaffold(
              body: Center(child: Text('common.not_available'.tr())),
            ),
          );
        }
        return MaterialPageRoute(
          builder: (_) => BookDetailsScreen(
            bookId: id,
            catalogCubit: getIt<CatalogCubit>(),
            favoritesCubit: getIt<FavoritesCubit>(),
            cartCubit: getIt<CartCubit>(),
          ),
        );
      case Routes.favoritesScreen:
        return MaterialPageRoute(
          builder: (_) => FavoritesScreen(cubit: getIt<FavoritesCubit>()),
        );
      case Routes.cartScreen:
        return MaterialPageRoute(
          builder: (_) => CartScreen(cubit: getIt<CartCubit>()),
        );
      case Routes.ordersScreen:
        return MaterialPageRoute(
          builder: (_) => OrdersScreen(cubit: getIt<OrdersCubit>()),
        );
      case Routes.borrowingHistoryScreen:
        return MaterialPageRoute(
          builder: (_) => OrdersScreen(
            cubit: getIt<OrdersCubit>(),
            titleKey: 'orders.history',
          ),
        );
      case Routes.aboutScreen:
        return MaterialPageRoute(builder: (_) => const AboutLibraryScreen());
      case Routes.profileScreen:
        return MaterialPageRoute(
          builder: (_) => ProfileScreen(cubit: getIt<ProfileCubit>()),
        );
      case Routes.settingsScreen:
        return MaterialPageRoute(
          builder: (_) => SettingsScreen(cubit: getIt<SettingsCubit>()),
        );
      case Routes.notificationsScreen:
        final arguments = settings.arguments;
        return MaterialPageRoute(
          builder: (_) => NotificationsScreen(
            cubit: arguments is NotificationsCubit
                ? arguments
                : getIt<NotificationsCubit>(),
          ),
        );
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(
              child: Text(
                'common.route_not_found'.tr(
                  namedArgs: {'route': settings.name ?? ''},
                ),
              ),
            ),
          ),
        );
    }
  }
}
