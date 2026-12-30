import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:libraryhub/core/routing/routes.dart';
import 'package:libraryhub/core/theme/app_theme.dart';
import 'package:libraryhub/features/library/data/models/library_models.dart';
import 'package:libraryhub/features/library/presentation/cubit/cart_cubit.dart';
import 'package:libraryhub/features/library/presentation/cubit/catalog_cubit.dart';
import 'package:libraryhub/features/library/presentation/cubit/favorites_cubit.dart';
import 'package:libraryhub/features/library/presentation/widgets/library_components.dart';
import 'package:libraryhub/features/library/presentation/widgets/library_scaffold.dart';
import 'package:material_ui/material_ui.dart';

class BookDetailsScreen extends StatefulWidget {
  final int bookId;
  final CatalogCubit catalogCubit;
  final FavoritesCubit favoritesCubit;
  final CartCubit cartCubit;

  const BookDetailsScreen({
    super.key,
    required this.bookId,
    required this.catalogCubit,
    required this.favoritesCubit,
    required this.cartCubit,
  });

  @override
  State<BookDetailsScreen> createState() => _BookDetailsScreenState();
}

class _BookDetailsScreenState extends State<BookDetailsScreen> {
  @override
  void initState() {
    super.initState();
    widget.catalogCubit.loadBook(widget.bookId);
    widget.favoritesCubit.load();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<CatalogCubit>(create: (_) => widget.catalogCubit),
        BlocProvider<FavoritesCubit>(create: (_) => widget.favoritesCubit),
        BlocProvider<CartCubit>(create: (_) => widget.cartCubit),
      ],
      child: LibraryScaffold(
        title: 'book.details',
        selectedRoute: Routes.catalogScreen,
        showBottomNavigation: false,
        body: BlocBuilder<CatalogCubit, CatalogState>(
          builder: (context, state) {
            if (state.loading && state.selectedBook == null) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state.error != null && state.selectedBook == null) {
              return LibraryErrorView(
                message: state.error!,
                onRetry: () => widget.catalogCubit.loadBook(widget.bookId),
              );
            }
            final book = state.selectedBook;
            if (book == null) {
              return LibraryEmptyView(message: 'common.not_available'.tr());
            }
            return _BookDetailsContent(
              book: book,
              favoritesCubit: widget.favoritesCubit,
              cartCubit: widget.cartCubit,
            );
          },
        ),
      ),
    );
  }
}

class _BookDetailsContent extends StatelessWidget {
  final BookModel book;
  final FavoritesCubit favoritesCubit;
  final CartCubit cartCubit;

  const _BookDetailsContent({
    required this.book,
    required this.favoritesCubit,
    required this.cartCubit,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 24.h),
            children: [
              Center(
                child: Container(
                  height: 270.h,
                  width: 205.w,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20.r),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.navy.withValues(alpha: 0.12),
                        blurRadius: 18.r,
                        offset: Offset(0, 8.h),
                      ),
                    ],
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: book.imageUrl.isEmpty
                      ? const _LargeBookPlaceholder()
                      : Image.network(
                          book.imageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) =>
                              const _LargeBookPlaceholder(),
                        ),
                ),
              ),
              SizedBox(height: 22.h),
              Text(
                book.title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              SizedBox(height: 6.h),
              Text(
                '${'book.author'.tr()}: ${book.author}',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge
                    ?.copyWith(color: AppColors.muted),
              ),
              SizedBox(height: 18.h),
              Card(
                child: Padding(
                  padding: EdgeInsets.all(16.r),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _InfoRow(
                        label: 'book.price'.tr(),
                        value: book.price.toStringAsFixed(2),
                      ),
                      SizedBox(height: 12.h),
                      _InfoRow(
                        label: 'book.available'.tr(),
                        value: book.quantity > 0
                            ? 'book.copies'.tr(
                                namedArgs: {'count': '${book.quantity}'},
                              )
                            : 'book.unavailable'.tr(),
                        valueColor: book.quantity > 0
                            ? AppColors.success
                            : AppColors.error,
                      ),
                      if (book.categories.isNotEmpty) ...[
                        SizedBox(height: 14.h),
                        Text(
                          'book.category'.tr(),
                          style: Theme.of(context).textTheme.labelLarge
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        SizedBox(height: 6.h),
                        Wrap(
                          spacing: 7.w,
                          runSpacing: 4.h,
                          children: book.categories
                              .map((item) => Chip(label: Text(item.name)))
                              .toList(),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              SizedBox(height: 18.h),
              Text(
                'book.description'.tr(),
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              SizedBox(height: 6.h),
              Text(
                book.description.isEmpty
                    ? 'common.not_available'.tr()
                    : book.description,
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(height: 1.55),
              ),
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 12.h),
            child: Row(
              children: [
                BlocBuilder<FavoritesCubit, FavoritesState>(
                  builder: (context, state) {
                    final favorite = state.books.any(
                      (item) => item.id == book.id,
                    );
                    return IconButton.filledTonal(
                      tooltip: favorite
                          ? 'book.remove_from_favorites'.tr()
                          : 'book.add_to_favorites'.tr(),
                      onPressed: () async {
                        final saved = await favoritesCubit.toggle(book);
                        if (!context.mounted) return;
                        if (!saved) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                favoritesCubit.state.error ??
                                    'common.error'.tr(),
                              ),
                            ),
                          );
                        }
                      },
                      icon: Icon(
                        favorite
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        color: favorite ? AppColors.error : null,
                      ),
                    );
                  },
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: book.quantity < 1
                        ? null
                        : () async {
                            final added = await cartCubit.add(book);
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  added
                                      ? 'book.added_to_cart'.tr()
                                      : cartCubit.state.error ??
                                            'common.error'.tr(),
                                ),
                              ),
                            );
                          },
                    icon: const Icon(Icons.add_shopping_cart_rounded),
                    label: Text('book.add_to_cart'.tr()),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _InfoRow({required this.label, required this.value, this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: AppColors.muted),
          ),
        ),
        SizedBox(width: 10.w),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: valueColor, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}

class _LargeBookPlaceholder extends StatelessWidget {
  const _LargeBookPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.cyan.withValues(alpha: 0.14),
      child: Icon(Icons.menu_book_rounded, size: 78.r, color: AppColors.teal),
    );
  }
}
