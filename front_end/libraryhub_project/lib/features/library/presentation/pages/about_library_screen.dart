import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:libraryhub/core/theme/app_theme.dart';
import 'package:libraryhub/features/library/presentation/widgets/library_scaffold.dart';
import 'package:material_ui/material_ui.dart';

class AboutLibraryScreen extends StatelessWidget {
  const AboutLibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return LibraryScaffold(
      title: 'settings.about',
      selectedRoute: '/aboutScreen',
      showBottomNavigation: false,
      body: ListView(
        padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 28.h),
        children: [
          Card(
            child: Padding(
              padding: EdgeInsets.all(20.r),
              child: Column(
                children: [
                  Container(
                    width: 112.r,
                    height: 112.r,
                    decoration: BoxDecoration(
                      color: AppColors.cyan.withValues(alpha: 0.14),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.menu_book_rounded,
                      size: 62.r,
                      color: AppColors.teal,
                    ),
                  ),
                  SizedBox(height: 18.h),
                  Text(
                    'app_name'.tr(),
                    style: Theme.of(context).textTheme.headlineSmall
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  SizedBox(height: 14.h),
                  Text(
                    'about.content'.tr(),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyLarge
                        ?.copyWith(height: 1.55),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
