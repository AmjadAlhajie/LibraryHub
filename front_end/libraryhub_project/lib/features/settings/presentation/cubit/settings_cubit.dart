import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsState {
  final bool returnRemindersEnabled;
  final bool loading;

  const SettingsState({
    this.returnRemindersEnabled = true,
    this.loading = false,
  });
}

class SettingsCubit extends Cubit<SettingsState> {
  static const _remindersKey = 'return_reminders_enabled';

  SettingsCubit() : super(const SettingsState());

  Future<void> restore() async {
    emit(
      SettingsState(
        returnRemindersEnabled: state.returnRemindersEnabled,
        loading: true,
      ),
    );
    final preferences = await SharedPreferences.getInstance();
    emit(
      SettingsState(
        returnRemindersEnabled:
            preferences.getBool(_remindersKey) ?? true,
      ),
    );
  }

  Future<void> setReturnReminders(bool enabled) async {
    final preferences = await SharedPreferences.getInstance();
    final saved = await preferences.setBool(_remindersKey, enabled);
    if (!saved) {
      throw StateError('Unable to persist the reminder preference.');
    }
    emit(SettingsState(returnRemindersEnabled: enabled));
  }
}
