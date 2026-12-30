import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:libraryhub/core/routing/routes.dart';
import 'package:libraryhub/features/library/presentation/cubit/catalog_cubit.dart';
import 'package:libraryhub/features/library/presentation/cubit/favorites_cubit.dart';
import 'package:libraryhub/features/library/presentation/widgets/library_components.dart';
import 'package:libraryhub/features/library/presentation/widgets/library_scaffold.dart';
import 'package:material_ui/material_ui.dart';

class CatalogScreen extends StatefulWidget {
  final CatalogCubit catalogCubit;
  final FavoritesCubit favoritesCubit;
  final String initialQuery;
  final int? categoryId;

  const CatalogScreen({
    super.key,
    required this.catalogCubit,
    required this.favoritesCubit,
    this.initialQuery = '',
    this.categoryId,
  });

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: widget.initialQuery);
    widget.catalogCubit.updateQuery(widget.initialQuery);
    final initialLoad = widget.initialQuery.trim().isEmpty
        ? widget.catalogCubit.load()
        : widget.catalogCubit.search(widget.initialQuery);
    initialLoad.then((_) {
      if (widget.categoryId != null) {
        widget.catalogCubit.selectCategory(widget.categoryId);
      }
    });
    widget.favoritesCubit.load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<CatalogCubit>(create: (_) => widget.catalogCubit),
        BlocProvider<FavoritesCubit>(create: (_) => widget.favoritesCubit),
      ],
      child: LibraryScaffold(
        title: 'catalog.title',
        selectedRoute: Routes.catalogScreen,
        body: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 8.h),
              child: TextField(
                controller: _searchController,
                textInputAction: TextInputAction.search,
                onChanged: widget.catalogCubit.updateQuery,
                onSubmitted: widget.catalogCubit.search,
                decoration: InputDecoration(
                  hintText: 'catalog.search_hint'.tr(),
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: IconButton(
                    tooltip: 'common.cancel'.tr(),
                    onPressed: () {
                      _searchController.clear();
                      widget.catalogCubit.updateQuery('');
                    },
                    icon: const Icon(Icons.close_rounded),
                  ),
                ),
              ),
            ),
            SizedBox(
              height: 45.h,
              child: BlocBuilder<CatalogCubit, CatalogState>(
                builder: (context, state) => ListView(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  scrollDirection: Axis.horizontal,
                  children: [
                    Padding(
                      padding: EdgeInsetsDirectional.only(end: 7.w),
                      child: ChoiceChip(
                        label: Text('catalog.all_categories'.tr()),
                        selected: state.selectedCategoryId == null,
                        onSelected: (_) =>
                            widget.catalogCubit.selectCategory(null),
                      ),
                    ),
                    for (final category in state.categories)
                      Padding(
                        padding: EdgeInsetsDirectional.only(end: 7.w),
                        child: ChoiceChip(
                          label: Text(category.name),
                          selected: state.selectedCategoryId == category.id,
                          onSelected: (_) =>
                              widget.catalogCubit.selectCategory(category.id),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 8.h),
            Expanded(
              child: BlocBuilder<CatalogCubit, CatalogState>(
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
                  final books = state.visibleBooks;
                  if (books.isEmpty) {
                    return LibraryEmptyView(
                      message: 'catalog.empty'.tr(),
                      icon: Icons.search_off_rounded,
                    );
                  }
                  return BlocBuilder<FavoritesCubit, FavoritesState>(
                    builder: (context, favoriteState) => GridView.builder(
                      padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 20.h),
                      itemCount: books.length,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 12.w,
                        mainAxisSpacing: 12.h,
                        childAspectRatio: 0.63,
                      ),
                      itemBuilder: (context, index) {
                        final book = books[index];
                        final isFavorite = favoriteState.books.any(
                          (favorite) => favorite.id == book.id,
                        );
                        return BookCard(
                          book: book,
                          isFavorite: isFavorite,
                          onTap: () => Navigator.of(context).pushNamed(
                            Routes.bookDetailsScreen,
                            arguments: book.id,
                          ),
                          onFavorite: () async {
                            final saved = await widget.favoritesCubit.toggle(
                              book,
                            );
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  saved
                                      ? (isFavorite
                                            ? 'book.removed_from_favorites'.tr()
                                            : 'book.added_to_favorites'.tr())
                                      : widget.favoritesCubit.state.error ??
                                            'common.error'.tr(),
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
