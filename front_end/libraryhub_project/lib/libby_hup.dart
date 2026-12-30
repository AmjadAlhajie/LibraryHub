import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:libraryhub/core/routing/app_router.dart';
import 'package:libraryhub/core/routing/routes.dart';
import 'package:libraryhub/core/di/injection.dart';
import 'package:libraryhub/core/theme/theme_cubit.dart';
import 'package:material_ui/material_ui.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:libraryhub/core/theme/app_theme.dart';

class LibbyHup extends StatelessWidget {
  final AppRouter appRouter;
  const LibbyHup({super.key,required this.appRouter});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeCubit, ThemeMode>(
      bloc: getIt<ThemeCubit>(),
      builder: (context, themeMode) => ScreenUtilInit(
        designSize: const Size(375, 812),
        minTextAdapt: true,
        child: MaterialApp(
          title: 'LibraryHub',
          theme: buildAppTheme(),
          darkTheme: buildAppTheme(brightness: Brightness.dark),
          themeMode: themeMode,
          debugShowCheckedModeBanner: false,
          locale: context.locale,
          supportedLocales: context.supportedLocales,
          localizationsDelegates: [
            ...context.localizationDelegates,
            GlobalMaterialLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          initialRoute: Routes.onBoardingScreen,
          onGenerateRoute: appRouter.onGenerateRoute,
        ),
      ),
    );
  }
}
