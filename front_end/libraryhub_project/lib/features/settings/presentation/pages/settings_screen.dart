import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:libraryhub/core/di/injection.dart';
import 'package:libraryhub/core/routing/routes.dart';
import 'package:libraryhub/core/theme/app_theme.dart';
import 'package:libraryhub/core/theme/theme_cubit.dart';
import 'package:libraryhub/features/library/presentation/widgets/library_scaffold.dart';
import 'package:libraryhub/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:material_ui/material_ui.dart';

class SettingsScreen extends StatefulWidget {
  final SettingsCubit cubit;

  const SettingsScreen({super.key, required this.cubit});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  void initState() {
    super.initState();
    widget.cubit.restore();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<SettingsCubit>.value(
      value: widget.cubit,
      child: LibraryScaffold(
        title: 'settings.title',
        selectedRoute: Routes.settingsScreen,
        showBottomNavigation: false,
        body: ListView(
          padding: EdgeInsets.all(16.r),
          children: [
            _SettingsSection(
              title: 'settings.language',
              child: Column(
                children: [
                  _SettingsOption(
                    icon: Icons.language_rounded,
                    title: 'settings.english'.tr(),
                    selected: context.locale.languageCode == 'en',
                    onTap: () => context.setLocale(const Locale('en')),
                  ),
                  _SettingsOption(
                    icon: Icons.translate_rounded,
                    title: 'settings.arabic'.tr(),
                    selected: context.locale.languageCode == 'ar',
                    onTap: () => context.setLocale(const Locale('ar')),
                  ),
                ],
              ),
            ),
            SizedBox(height: 14.h),
            _SettingsSection(
              title: 'settings.appearance',
              child: Column(
                children: [
                  _SettingsOption(
                    icon: Icons.light_mode_outlined,
                    title: 'settings.light'.tr(),
                    selected: getIt<ThemeCubit>().state == ThemeMode.light,
                    onTap: () => getIt<ThemeCubit>().setMode(ThemeMode.light),
                  ),
                  _SettingsOption(
                    icon: Icons.dark_mode_outlined,
                    title: 'settings.dark'.tr(),
                    selected: getIt<ThemeCubit>().state == ThemeMode.dark,
                    onTap: () => getIt<ThemeCubit>().setMode(ThemeMode.dark),
                  ),
                  _SettingsOption(
                    icon: Icons.settings_brightness_outlined,
                    title: 'settings.system'.tr(),
                    selected: getIt<ThemeCubit>().state == ThemeMode.system,
                    onTap: () => getIt<ThemeCubit>().setMode(ThemeMode.system),
                  ),
                ],
              ),
            ),
            SizedBox(height: 14.h),
            _SettingsSection(
              title: 'settings.preferences',
              child: BlocBuilder<SettingsCubit, SettingsState>(
                builder: (context, state) => SwitchListTile(
                  contentPadding: EdgeInsets.symmetric(horizontal: 14.w),
                  secondary: const Icon(Icons.notifications_active_outlined),
                  title: Text('settings.reminders'.tr()),
                  subtitle: Text('settings.reminders_subtitle'.tr()),
                  value: state.returnRemindersEnabled,
                  onChanged: state.loading
                      ? null
                      : widget.cubit.setReturnReminders,
                ),
              ),
            ),
            SizedBox(height: 14.h),
            Card(
              child: ListTile(
                leading: const Icon(Icons.info_outline_rounded),
                title: Text('settings.about'.tr()),
                subtitle: Text('settings.version'.tr()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingsSection extends StatelessWidget {
  final String title;
  final Widget child;

  const _SettingsSection({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsetsDirectional.only(start: 4.w, bottom: 8.h),
          child: Text(
            title.tr(),
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: AppColors.muted,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        Card(child: child),
      ],
    );
  }
}

class _SettingsOption extends StatelessWidget {
  final IconData icon;
  final String title;
  final bool selected;
  final VoidCallback onTap;

  const _SettingsOption({
    required this.icon,
    required this.title,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: selected ? AppColors.teal : null),
      title: Text(title),
      trailing: selected
          ? Icon(Icons.check_circle_rounded, color: AppColors.teal, size: 21.r)
          : null,
      onTap: onTap,
    );
  }
}
