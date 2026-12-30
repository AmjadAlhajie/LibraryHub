import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:libraryhub/core/network/dio_client.dart';
import 'package:libraryhub/core/storage/onboarding_storage.dart';
import 'package:libraryhub/core/storage/secure_token_storage.dart';
import 'package:libraryhub/core/theme/theme_cubit.dart';
import 'package:libraryhub/features/auth/data/datasources/auth_api_client.dart';
import 'package:libraryhub/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:libraryhub/features/auth/domain/auth_repository.dart';
import 'package:libraryhub/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:libraryhub/features/auth/presentation/cubit/otp_cubit.dart';
import 'package:libraryhub/features/onboarding/presentation/cubit/onboarding_cubit.dart';
import 'package:libraryhub/features/library/data/datasources/library_api_client.dart';
import 'package:libraryhub/features/library/data/repositories/library_repository_impl.dart';
import 'package:libraryhub/features/library/domain/library_repository.dart';
import 'package:libraryhub/features/library/presentation/cubit/cart_cubit.dart';
import 'package:libraryhub/features/library/presentation/cubit/catalog_cubit.dart';
import 'package:libraryhub/features/library/presentation/cubit/favorites_cubit.dart';
import 'package:libraryhub/features/library/presentation/cubit/notifications_cubit.dart';
import 'package:libraryhub/features/library/presentation/cubit/orders_cubit.dart';
import 'package:libraryhub/features/library/presentation/cubit/profile_cubit.dart';
import 'package:libraryhub/features/settings/presentation/cubit/settings_cubit.dart';

final getIt = GetIt.instance;

Future<void> configureDependencies() async {
  if (getIt.isRegistered<SecureTokenStorage>() ) {
    return;
  }

  getIt.registerLazySingleton<SecureTokenStorage>(
    SecureTokenStorage.new,
  );
  getIt.registerLazySingleton<OnboardingStorage>(
    OnboardingStorage.new,
  );
  getIt.registerLazySingleton<ThemeCubit>(ThemeCubit.new);
  getIt.registerLazySingleton<Dio>(
    () => DioClient(getIt<SecureTokenStorage>()).dio,
  );
  getIt.registerLazySingleton<AuthApiClient>(
    () => AuthApiClient(getIt<Dio>()),
  );
  getIt.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      apiClient: getIt<AuthApiClient>(),
      secureTokenStorage: getIt<SecureTokenStorage>(),
    ),
  );
  getIt.registerLazySingleton<LibraryApiClient>(
    () => LibraryApiClient(getIt<Dio>()),
  );
  getIt.registerLazySingleton<LibraryRepository>(
    () => LibraryRepositoryImpl(getIt<LibraryApiClient>()),
  );
  getIt.registerFactory<AuthCubit>(
    () => AuthCubit(getIt<AuthRepository>()),
  );
  getIt.registerFactory<OtpCubit>(
    () => OtpCubit(getIt<AuthRepository>()),
  );
  getIt.registerFactory<OnboardingCubit>(
    () => OnboardingCubit(getIt<OnboardingStorage>()),
  );
  getIt.registerFactory<CatalogCubit>(
    () => CatalogCubit(getIt<LibraryRepository>()),
  );
  getIt.registerFactory<FavoritesCubit>(
    () => FavoritesCubit(getIt<LibraryRepository>()),
  );
  getIt.registerFactory<CartCubit>(() => CartCubit(getIt<LibraryRepository>()));
  getIt.registerFactory<OrdersCubit>(
    () => OrdersCubit(getIt<LibraryRepository>()),
  );
  getIt.registerLazySingleton<ProfileCubit>(
    () => ProfileCubit(getIt<LibraryRepository>()),
  );
  getIt.registerFactory<NotificationsCubit>(
    () => NotificationsCubit(getIt<LibraryRepository>()),
  );
  getIt.registerLazySingleton<SettingsCubit>(SettingsCubit.new);
}
