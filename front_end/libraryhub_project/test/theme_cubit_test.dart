import 'package:flutter_test/flutter_test.dart';
import 'package:libraryhub/core/theme/theme_cubit.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('theme preference is restored and persisted', () async {
    SharedPreferences.setMockInitialValues({});
    final cubit = ThemeCubit();
    await cubit.restore();
    expect(cubit.state, ThemeMode.light);

    await cubit.setMode(ThemeMode.dark);
    expect(cubit.state, ThemeMode.dark);
    await cubit.close();

    final restoredCubit = ThemeCubit();
    await restoredCubit.restore();
    expect(restoredCubit.state, ThemeMode.dark);
    await restoredCubit.close();
  });
}
