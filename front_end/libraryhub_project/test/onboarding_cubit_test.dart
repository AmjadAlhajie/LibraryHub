import 'package:flutter_test/flutter_test.dart';
import 'package:libraryhub/core/storage/onboarding_storage.dart';
import 'package:libraryhub/features/onboarding/presentation/cubit/onboarding_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FailingOnboardingStorage extends OnboardingStorage {
  @override
  Future<void> setCompleted() async {
    throw Exception('Persistence unavailable.');
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('onboarding completion persists and is restored', () async {
    SharedPreferences.setMockInitialValues({});
    final cubit = OnboardingCubit(OnboardingStorage());

    await cubit.restore();
    expect(cubit.state.completed, isFalse);

    await cubit.complete();
    expect(cubit.state.completed, isTrue);

    final restoredCubit = OnboardingCubit(OnboardingStorage());
    await restoredCubit.restore();
    expect(restoredCubit.state.completed, isTrue);

    await cubit.close();
    await restoredCubit.close();
  });

  test(
    'persistence errors are surfaced without leaving onboarding loading',
    () async {
      final cubit = OnboardingCubit(_FailingOnboardingStorage());

      await cubit.complete();

      expect(cubit.state.completed, isFalse);
      expect(cubit.state.loading, isFalse);
      await cubit.close();
    },
  );
}
