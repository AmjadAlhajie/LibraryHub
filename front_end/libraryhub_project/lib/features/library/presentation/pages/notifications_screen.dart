import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:libraryhub/core/routing/routes.dart';
import 'package:libraryhub/core/theme/app_theme.dart';
import 'package:libraryhub/features/library/presentation/cubit/notifications_cubit.dart';
import 'package:libraryhub/features/library/presentation/widgets/library_components.dart';
import 'package:libraryhub/features/library/presentation/widgets/library_scaffold.dart';
import 'package:material_ui/material_ui.dart';

class NotificationsScreen extends StatefulWidget {
  final NotificationsCubit cubit;

  const NotificationsScreen({super.key, required this.cubit});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  Future<void> _markAllRead() async {
    final marked = await widget.cubit.markAllRead();
    if (!mounted || marked) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(widget.cubit.state.error ?? 'common.error'.tr())),
    );
  }

  Future<void> _markRead(String id) async {
    final marked = await widget.cubit.markRead(id);
    if (!mounted || marked) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(widget.cubit.state.error ?? 'common.error'.tr())),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<NotificationsCubit>.value(
      value: widget.cubit,
      child: LibraryScaffold(
        title: 'notifications.title',
        selectedRoute: Routes.notificationsScreen,
        showBottomNavigation: false,
        showNotifications: false,
        notificationsCubit: widget.cubit,
        actions: [
          TextButton(
            onPressed: _markAllRead,
            child: Text('notifications.mark_all_read'.tr()),
          ),
        ],
        body: BlocBuilder<NotificationsCubit, NotificationsState>(
          builder: (context, state) {
            if (state.loading && state.notifications.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state.error != null && state.notifications.isEmpty) {
              return LibraryErrorView(
                message: state.error!,
                onRetry: widget.cubit.load,
              );
            }
            if (state.notifications.isEmpty) {
              return LibraryEmptyView(
                message: 'notifications.empty'.tr(),
                icon: Icons.notifications_none_rounded,
              );
            }
            return RefreshIndicator(
              onRefresh: widget.cubit.load,
              child: ListView.separated(
                padding: EdgeInsets.all(16.r),
                itemCount: state.notifications.length,
                separatorBuilder: (_, _) => SizedBox(height: 10.h),
                itemBuilder: (context, index) {
                  final notification = state.notifications[index];
                  return Card(
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: notification.isRead
                            ? AppColors.cyan.withValues(alpha: 0.1)
                            : AppColors.cyan.withValues(alpha: 0.2),
                        child: Icon(
                          notification.isRead
                              ? Icons.notifications_none_rounded
                              : Icons.notifications_active_outlined,
                          color: AppColors.teal,
                        ),
                      ),
                      title: Text(
                        notification.title,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: notification.isRead
                              ? FontWeight.w500
                              : FontWeight.w800,
                        ),
                      ),
                      subtitle: Text(notification.body),
                      onTap: notification.isRead
                          ? null
                          : () => _markRead(notification.id),
                    ),
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }
}
