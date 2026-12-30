import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:libraryhub/core/di/injection.dart';
import 'package:libraryhub/core/routing/routes.dart';
import 'package:libraryhub/core/theme/app_theme.dart';
import 'package:libraryhub/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:libraryhub/features/library/presentation/cubit/catalog_cubit.dart';
import 'package:libraryhub/features/library/presentation/cubit/profile_cubit.dart';
import 'package:libraryhub/features/library/presentation/widgets/library_components.dart';
import 'package:libraryhub/features/library/presentation/widgets/library_scaffold.dart';
import 'package:material_ui/material_ui.dart';

class CustomerHomeScreen extends StatefulWidget {
  final AuthCubit cubit;
  final CatalogCubit catalogCubit;

  const CustomerHomeScreen({
    super.key,
    required this.cubit,
    required this.catalogCubit,
  });

  @override
  State<CustomerHomeScreen> createState() => _CustomerHomeScreenState();
}

class _CustomerHomeScreenState extends State<CustomerHomeScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    widget.catalogCubit.load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openSearch() {
    Navigator.of(context).pushNamed(
      Routes.catalogScreen,
      arguments: {'query': _searchController.text.trim()},
    );
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthCubit>(create: (_) => widget.cubit),
        BlocProvider<CatalogCubit>(create: (_) => widget.catalogCubit),
      ],
      child: BlocListener<AuthCubit, AuthState>(
        listener: (context, state) {
          if (state is Unauthenticated) {
            Navigator.of(context)
                .pushNamedAndRemoveUntil(Routes.loginScreen, (_) => false);
          }
        },
        child: LibraryScaffold(
          title: 'app_name',
          selectedRoute: Routes.customerHomeScreen,
          actions: [
            IconButton(
              tooltip: 'navigation.profile'.tr(),
              onPressed: () =>
                  Navigator.of(context).pushNamed(Routes.profileScreen),
              icon: const Icon(Icons.person_outline_rounded),
            ),
          ],
          body: BlocBuilder<CatalogCubit, CatalogState>(
            builder: (context, state) {
              if (state.loading && state.books.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }
              if (state.error != null && state.books.isEmpty) {
                return LibraryErrorView(
                  message: state.error!,
                  onRetry: widget.catalogCubit.load,
                );
              }
              return RefreshIndicator(
                onRefresh: widget.catalogCubit.load,
                child: ListView(
                  padding: EdgeInsets.fromLTRB(18.w, 12.h, 18.w, 28.h),
                  children: [
                    BlocBuilder<ProfileCubit, ProfileState>(
                      bloc: getIt<ProfileCubit>(),
                      builder: (context, profileState) {
                        final name = profileState.profile?.name;
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${'home.hello'.tr()}, ${name?.isNotEmpty == true ? name : 'navigation.profile'.tr()}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.titleLarge
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                            SizedBox(height: 3.h),
                            Text(
                              'home.welcome'.tr(),
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(color: AppColors.muted),
                            ),
                          ],
                        );
                      },
                    ),
                    SizedBox(height: 18.h),
                    TextField(
                      controller: _searchController,
                      textInputAction: TextInputAction.search,
                      onSubmitted: (_) => _openSearch(),
                      decoration: InputDecoration(
                        hintText: 'home.search_hint'.tr(),
                        prefixIcon: const Icon(Icons.search_rounded),
                        suffixIcon: IconButton(
                          tooltip: 'catalog.title'.tr(),
                          onPressed: _openSearch,
                          icon: const Icon(Icons.arrow_forward_rounded),
                        ),
                      ),
                    ),
                    SizedBox(height: 18.h),
                    _WelcomeBanner(
                      onTap: () =>
                          Navigator.of(context).pushNamed(Routes.catalogScreen),
                    ),
                    SizedBox(height: 22.h),
                    SectionHeader(
                      title: 'home.categories'.tr(),
                      actionLabel: 'common.see_all'.tr(),
                      onAction: () =>
                          Navigator.of(context)
                              .pushNamed(Routes.categoriesScreen),
                    ),
                    if (state.categories.isEmpty)
                      Padding(
                        padding: EdgeInsets.only(bottom: 12.h),
                        child: Text(
                          'home.empty_categories'.tr(),
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(color: AppColors.muted),
                        ),
                      )
                    else
                      SizedBox(
                        height: 42.h,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: state.categories.length,
                          separatorBuilder: (_, _) => SizedBox(width: 8.w),
                          itemBuilder: (context, index) {
                            final category = state.categories[index];
                            return ActionChip(
                              avatar: const Icon(
                                Icons.category_outlined,
                                size: 17,
                              ),
                              label: Text(category.name),
                              onPressed: () => Navigator.of(context).pushNamed(
                                Routes.catalogScreen,
                                arguments: {'categoryId': category.id},
                              ),
                            );
                          },
                        ),
                      ),
                    SizedBox(height: 20.h),
                    SectionHeader(
                      title: 'home.available_books'.tr(),
                      actionLabel: 'common.see_all'.tr(),
                      onAction: () =>
                          Navigator.of(context).pushNamed(Routes.catalogScreen),
                    ),
                    if (state.books.isEmpty)
                      SizedBox(
                        height: 170.h,
                        child: LibraryEmptyView(
                          message: 'home.empty_books'.tr(),
                        ),
                      )
                    else
                      SizedBox(
                        height: 280.h,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: state.books.length,
                          separatorBuilder: (_, _) => SizedBox(width: 12.w),
                          itemBuilder: (context, index) {
                            final book = state.books[index];
                            return SizedBox(
                              width: 155.w,
                              child: BookCard(
                                book: book,
                                onTap: () => Navigator.of(context).pushNamed(
                                  Routes.bookDetailsScreen,
                                  arguments: book.id,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _WelcomeBanner extends StatelessWidget {
  final VoidCallback onTap;

  const _WelcomeBanner({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.navy,
      borderRadius: BorderRadius.circular(24.r),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.fromLTRB(20.w, 20.h, 14.w, 18.h),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [AppColors.navy, AppColors.teal],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'home.banner_title'.tr(),
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: AppColors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 5.h),
                    Text(
                      'home.banner_subtitle'.tr(),
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.white.withValues(alpha: 0.8),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.auto_stories_rounded,
                size: 65.r,
                color: AppColors.cyan.withValues(alpha: 0.9),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
