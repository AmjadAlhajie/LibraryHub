import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:libraryhub/core/routing/routes.dart';
import 'package:libraryhub/core/storage/onboarding_storage.dart';
import 'package:libraryhub/features/onboarding/presentation/cubit/onboarding_cubit.dart';
import 'package:libraryhub/features/onboarding/presentation/pages/onboarding_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _DelayedOnboardingStorage extends OnboardingStorage {
  final completion = Completer<void>();

  @override
  Future<bool> isCompleted() async => false;

  @override
  Future<void> setCompleted() => completion.future;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  testWidgets('onboarding fits and navigates to login', (tester) async {
    final sizes = [
      const Size(320, 568),
      const Size(393, 852),
      const Size(768, 1024),
      const Size(320, 568),
    ];
    for (var index = 0; index < sizes.length; index++) {
      final size = sizes[index];
      final delayedStorage = index == 3 ? _DelayedOnboardingStorage() : null;
      final storage = delayedStorage ?? OnboardingStorage();
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      await (await SharedPreferences.getInstance()).clear();
      await tester.binding.setSurfaceSize(size);
      final cubit = OnboardingCubit(storage);

      await tester.pumpWidget(
        EasyLocalization(
          supportedLocales: const [Locale('en'), Locale('ar')],
          startLocale: const Locale('en'),
          path: 'assets/translations',
          fallbackLocale: const Locale('en'),
          child: Builder(
            builder: (context) => ScreenUtilInit(
              designSize: const Size(375, 812),
              minTextAdapt: true,
              child: MaterialApp(
                key: ValueKey('app-${size.width}'),
                locale: context.locale,
                supportedLocales: context.supportedLocales,
                localizationsDelegates: context.localizationDelegates,
                home: OnboardingScreen(cubit: cubit),
                routes: {
                  Routes.loginScreen: (_) => const Scaffold(
                    body: Center(child: Text('LOGIN_DESTINATION')),
                  ),
                },
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('onboarding_get_started')),
        findsOneWidget,
      );
      expect(find.text('Get Started'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.tap(find.byKey(const ValueKey('onboarding_get_started')));
      await tester.pumpAndSettle();

      expect(find.text('LOGIN_DESTINATION'), findsOneWidget);
      if (delayedStorage == null) {
        expect(await OnboardingStorage().isCompleted(), isTrue);
      } else {
        expect(find.byType(CircularProgressIndicator), findsNothing);
        expect(delayedStorage.completion.isCompleted, isFalse);
        delayedStorage.completion.complete();
        await tester.pumpAndSettle();
      }
      expect(tester.takeException(), isNull);

      await cubit.close();
    }

    await tester.binding.setSurfaceSize(null);
  });
}
