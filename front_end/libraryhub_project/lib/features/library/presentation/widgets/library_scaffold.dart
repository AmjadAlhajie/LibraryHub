import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:libraryhub/core/di/injection.dart';
import 'package:libraryhub/core/routing/routes.dart';
import 'package:libraryhub/core/theme/app_theme.dart';
import 'package:libraryhub/core/theme/theme_cubit.dart';
import 'package:libraryhub/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:libraryhub/features/library/presentation/cubit/profile_cubit.dart';
import 'package:libraryhub/features/library/presentation/cubit/notifications_cubit.dart';
import 'package:material_ui/material_ui.dart';

class LibraryScaffold extends StatefulWidget {
  final String title;
  final String selectedRoute;
  final Widget body;
  final List<Widget> actions;
  final bool showBottomNavigation;
  final bool showNotifications;
  final Widget? floatingActionButton;
  final NotificationsCubit? notificationsCubit;

  const LibraryScaffold({
    super.key,
    required this.title,
    required this.selectedRoute,
    required this.body,
    this.actions = const [],
    this.showBottomNavigation = true,
    this.showNotifications = true,
    this.floatingActionButton,
    this.notificationsCubit,
  });

  @override
  State<LibraryScaffold> createState() => _LibraryScaffoldState();
}

class _LibraryScaffoldState extends State<LibraryScaffold> {
  late final ProfileCubit _profileCubit;
  late final NotificationsCubit _notificationsCubit;

  @override
  void initState() {
    super.initState();
    _profileCubit = getIt<ProfileCubit>();
    _notificationsCubit =
        widget.notificationsCubit ?? getIt<NotificationsCubit>();
    _notificationsCubit.load();
    if (_profileCubit.state.profile == null && !_profileCubit.state.loading) {
      _profileCubit.load();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title.tr()),
        actions: [
          ...widget.actions,
          if (widget.showNotifications)
            IconButton(
              tooltip: 'navigation.notifications'.tr(),
              onPressed: () => Navigator.of(context).pushNamed(
                Routes.notificationsScreen,
                arguments: _notificationsCubit,
              ),
              icon: BlocBuilder<NotificationsCubit, NotificationsState>(
                bloc: _notificationsCubit,
                builder: (context, state) {
                  final icon = state.unreadCount > 0
                      ? const Icon(Icons.notifications_active_rounded)
                      : const Icon(Icons.notifications_none_rounded);
                  if (state.unreadCount == 0) return icon;
                  return Badge(
                    label: Text(
                      state.unreadCount > 99
                          ? '99+'
                          : state.unreadCount.toString(),
                    ),
                    child: icon,
                  );
                },
              ),
            ),
        ],
      ),
      drawer: LibraryDrawer(
        selectedRoute: widget.selectedRoute,
        profileCubit: _profileCubit,
      ),
      body: widget.body,
      floatingActionButton: widget.floatingActionButton,
      bottomNavigationBar: widget.showBottomNavigation
          ? LibraryBottomNavigationBar(selectedRoute: widget.selectedRoute)
          : null,
    );
  }
}

class LibraryDrawer extends StatelessWidget {
  final String selectedRoute;
  final ProfileCubit profileCubit;

  const LibraryDrawer({
    super.key,
    required this.selectedRoute,
    required this.profileCubit,
  });

  static const _destinations = <_DrawerDestination>[
    _DrawerDestination(
      Routes.customerHomeScreen,
      'navigation.home',
      Icons.home_outlined,
    ),
    _DrawerDestination(
      Routes.catalogScreen,
      'navigation.browse',
      Icons.menu_book_outlined,
    ),
    _DrawerDestination(
      Routes.categoriesScreen,
      'navigation.categories',
      Icons.category_outlined,
    ),
    _DrawerDestination(
      Routes.favoritesScreen,
      'navigation.favorites',
      Icons.favorite_border_rounded,
    ),
    _DrawerDestination(
      Routes.cartScreen,
      'navigation.cart',
      Icons.shopping_bag_outlined,
    ),
    _DrawerDestination(
      Routes.ordersScreen,
      'navigation.orders',
      Icons.receipt_long_outlined,
    ),
    _DrawerDestination(
      Routes.borrowingHistoryScreen,
      'navigation.history',
      Icons.history_rounded,
    ),
    _DrawerDestination(
      Routes.profileScreen,
      'navigation.profile',
      Icons.person_outline_rounded,
    ),
    _DrawerDestination(
      Routes.settingsScreen,
      'navigation.settings',
      Icons.settings_outlined,
    ),
    _DrawerDestination(
      Routes.aboutScreen,
      'navigation.about',
      Icons.info_outline_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Drawer(
      width: 310.w,
      child: SafeArea(
        child: Column(
          children: [
            BlocBuilder<ProfileCubit, ProfileState>(
              bloc: profileCubit,
              builder: (context, state) {
                final profile = state.profile;
                return Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () {
                      Navigator.of(context).pop();
                      if (selectedRoute != Routes.profileScreen) {
                        Navigator.of(context)
                            .pushReplacementNamed(Routes.profileScreen);
                      }
                    },
                    child: Container(
                      width: double.infinity,
                      padding: EdgeInsets.fromLTRB(20.w, 24.h, 20.w, 20.h),
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [AppColors.navy, AppColors.teal],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CircleAvatar(
                            radius: 32.r,
                            backgroundColor: AppColors.white.withValues(
                              alpha: 0.18,
                            ),
                            child:
                                profile != null && profile.imageUrl.isNotEmpty
                                ? ClipOval(
                                    child: Image.network(
                                      profile.imageUrl,
                                      width: 64.r,
                                      height: 64.r,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, _, _) => Icon(
                                        Icons.person_rounded,
                                        size: 34.r,
                                        color: AppColors.white,
                                      ),
                                    ),
                                  )
                                : Icon(
                                    Icons.person_rounded,
                                    size: 34.r,
                                    color: AppColors.white,
                                  ),
                          ),
                          SizedBox(height: 12.h),
                          Text(
                            profile?.name.isNotEmpty == true
                                ? profile!.name
                                : 'navigation.profile'.tr(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: AppColors.white,
                              fontSize: 18.sp,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SizedBox(height: 3.h),
                          Text(
                            profile?.email?.isNotEmpty == true
                                ? profile!.email!
                                : profile?.phone ?? '',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: AppColors.white.withValues(alpha: 0.8),
                              fontSize: 12.sp,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
            Expanded(
              child: ListView(
                padding: EdgeInsets.symmetric(vertical: 8.h),
                children: [
                  for (final destination in _destinations)
                    _DrawerItem(
                      destination: destination,
                      selected: destination.route == selectedRoute,
                      onTap: () {
                        Navigator.of(context).pop();
                        if (destination.route != selectedRoute) {
                          Navigator.of(context)
                              .pushReplacementNamed(destination.route);
                        }
                      },
                    ),
                  Divider(
                    height: 18.h,
                    indent: 18.w,
                    endIndent: 18.w,
                    color: theme.dividerColor,
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 20.w,
                      vertical: 6.h,
                    ),
                    child: Text(
                      'settings.language'.tr(),
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: AppColors.muted,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    child: Wrap(
                      spacing: 8.w,
                      children: [
                        _PreferenceChip(
                          label: 'settings.english'.tr(),
                          selected: context.locale.languageCode == 'en',
                          onSelected: () =>
                              context.setLocale(const Locale('en')),
                        ),
                        _PreferenceChip(
                          label: 'settings.arabic'.tr(),
                          selected: context.locale.languageCode == 'ar',
                          onSelected: () =>
                              context.setLocale(const Locale('ar')),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.fromLTRB(20.w, 18.h, 20.w, 6.h),
                    child: Text(
                      'settings.theme'.tr(),
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: AppColors.muted,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    child: Wrap(
                      spacing: 8.w,
                      children: [
                        _PreferenceChip(
                          label: 'settings.light'.tr(),
                          selected:
                              getIt<ThemeCubit>().state == ThemeMode.light,
                          onSelected: () =>
                              getIt<ThemeCubit>().setMode(ThemeMode.light),
                        ),
                        _PreferenceChip(
                          label: 'settings.dark'.tr(),
                          selected: getIt<ThemeCubit>().state == ThemeMode.dark,
                          onSelected: () =>
                              getIt<ThemeCubit>().setMode(ThemeMode.dark),
                        ),
                      ],
                    ),
                  ),
                  ListTile(
                    leading: const Icon(Icons.logout_rounded),
                    title: Text('common.logout'.tr()),
                    onTap: () => _confirmLogout(context),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('common.logout_title'.tr()),
        content: Text('common.logout_message'.tr()),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text('common.cancel'.tr()),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text('common.logout'.tr()),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    await getIt<AuthCubit>().logout();
    if (!context.mounted) return;
    Navigator.of(context)
        .pushNamedAndRemoveUntil(Routes.loginScreen, (_) => false);
  }
}

class _DrawerDestination {
  final String route;
  final String labelKey;
  final IconData icon;

  const _DrawerDestination(this.route, this.labelKey, this.icon);
}

class _DrawerItem extends StatelessWidget {
  final _DrawerDestination destination;
  final bool selected;
  final VoidCallback onTap;

  const _DrawerItem({
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 2.h),
      child: ListTile(
        selected: selected,
        selectedColor: AppColors.teal,
        selectedTileColor: AppColors.cyan.withValues(alpha: 0.1),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14.r),
        ),
        leading: Icon(destination.icon),
        title: Text(destination.labelKey.tr()),
        onTap: onTap,
      ),
    );
  }
}

class _PreferenceChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onSelected;

  const _PreferenceChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      avatar: selected ? const Icon(Icons.check_rounded, size: 16) : null,
      label: Text(label),
      onPressed: onSelected,
    );
  }
}

class LibraryBottomNavigationBar extends StatelessWidget {
  final String selectedRoute;

  const LibraryBottomNavigationBar({super.key, required this.selectedRoute});

  static const _routes = [
    Routes.customerHomeScreen,
    Routes.catalogScreen,
    Routes.favoritesScreen,
    Routes.cartScreen,
  ];
  static const _labels = [
    'navigation.home',
    'navigation.browse',
    'navigation.favorites',
    'navigation.cart',
  ];
  static const _icons = [
    Icons.home_outlined,
    Icons.menu_book_outlined,
    Icons.favorite_border_rounded,
    Icons.shopping_bag_outlined,
  ];

  @override
  Widget build(BuildContext context) {
    final index = _routes.indexOf(selectedRoute);
    return NavigationBar(
      selectedIndex: index < 0 ? 0 : index,
      onDestinationSelected: (destination) {
        final route = _routes[destination];
        if (route != selectedRoute) {
          Navigator.of(context).pushReplacementNamed(route);
        }
      },
      destinations: List.generate(
        _routes.length,
        (index) => NavigationDestination(
          icon: Icon(_icons[index]),
          label: _labels[index].tr(),
        ),
      ),
    );
  }
}
