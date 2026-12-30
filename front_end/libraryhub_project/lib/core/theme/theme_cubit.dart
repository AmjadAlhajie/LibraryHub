import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeCubit extends Cubit<ThemeMode> {
  static const _preferenceKey = 'app_theme_mode';

  ThemeCubit() : super(ThemeMode.light);

  Future<void> restore() async {
    final preferences = await SharedPreferences.getInstance();
    final savedMode = preferences.getString(_preferenceKey);
    final mode = ThemeMode.values.where((item) => item.name == savedMode);
    emit(mode.isEmpty ? ThemeMode.light : mode.first);
  }

  Future<void> setMode(ThemeMode mode) async {
    final preferences = await SharedPreferences.getInstance();
    final saved = await preferences.setString(_preferenceKey, mode.name);
    if (!saved) {
      throw StateError('Unable to persist the selected theme.');
    }
    emit(mode);
  }
}
