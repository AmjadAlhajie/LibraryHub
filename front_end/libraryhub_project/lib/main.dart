import 'package:libraryhub/core/routing/app_router.dart';
import 'package:libraryhub/libby_hup.dart';
import 'package:material_ui/material_ui.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:libraryhub/core/di/injection.dart';
import 'package:libraryhub/core/theme/theme_cubit.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  await configureDependencies();
  await getIt<ThemeCubit>().restore();

  runApp(
    EasyLocalization(
      supportedLocales: const [
        Locale('en'),
        Locale('ar'),
      ],
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      child: LibbyHup(appRouter: AppRouter()),
    ),
  );
}
