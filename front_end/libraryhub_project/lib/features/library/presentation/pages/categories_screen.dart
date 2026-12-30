import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:libraryhub/core/routing/routes.dart';
import 'package:libraryhub/features/library/presentation/cubit/catalog_cubit.dart';
import 'package:libraryhub/features/library/presentation/widgets/library_components.dart';
import 'package:libraryhub/features/library/presentation/widgets/library_scaffold.dart';
import 'package:material_ui/material_ui.dart';

class CategoriesScreen extends StatefulWidget {
  final CatalogCubit cubit;

  const CategoriesScreen({super.key, required this.cubit});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  @override
  void initState() {
    super.initState();
    widget.cubit.load();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<CatalogCubit>(
      create: (_) => widget.cubit,
      child: LibraryScaffold(
        title: 'navigation.categories',
        selectedRoute: Routes.categoriesScreen,
        body: BlocBuilder<CatalogCubit, CatalogState>(
          builder: (context, state) {
            if (state.loading && state.categories.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state.error != null && state.categories.isEmpty) {
              return LibraryErrorView(
                message: state.error!,
                onRetry: widget.cubit.load,
              );
            }
            if (state.categories.isEmpty) {
              return LibraryEmptyView(
                message: 'home.empty_categories'.tr(),
                icon: Icons.category_outlined,
              );
            }
            return GridView.builder(
              padding: EdgeInsets.all(16.r),
              itemCount: state.categories.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12.w,
                mainAxisSpacing: 12.h,
                childAspectRatio: 1.18,
              ),
              itemBuilder: (context, index) {
                final category = state.categories[index];
                return Card(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20.r),
                    onTap: () => Navigator.of(context).pushNamed(
                      Routes.catalogScreen,
                      arguments: {'categoryId': category.id},
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(16.r),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.category_rounded,
                            size: 38.r,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          SizedBox(height: 12.h),
                          Text(
                            category.name,
                            maxLines: 2,
                            textAlign: TextAlign.center,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
