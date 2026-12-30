import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:libraryhub/core/routing/routes.dart';
import 'package:libraryhub/features/library/presentation/cubit/favorites_cubit.dart';
import 'package:libraryhub/features/library/presentation/widgets/library_components.dart';
import 'package:libraryhub/features/library/presentation/widgets/library_scaffold.dart';
import 'package:material_ui/material_ui.dart';

class FavoritesScreen extends StatefulWidget {
  final FavoritesCubit cubit;

  const FavoritesScreen({super.key, required this.cubit});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  @override
  void initState() {
    super.initState();
    widget.cubit.load();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<FavoritesCubit>(
      create: (_) => widget.cubit,
      child: LibraryScaffold(
        title: 'favorites.title',
        selectedRoute: Routes.favoritesScreen,
        body: BlocBuilder<FavoritesCubit, FavoritesState>(
          builder: (context, state) {
            if (state.loading && state.books.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state.error != null && state.books.isEmpty) {
              return LibraryErrorView(
                message: state.error!,
                onRetry: widget.cubit.load,
              );
            }
            if (state.books.isEmpty) {
              return LibraryEmptyView(
                message: 'favorites.empty'.tr(),
                icon: Icons.favorite_border_rounded,
              );
            }
            return GridView.builder(
              padding: EdgeInsets.all(16.r),
              itemCount: state.books.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12.w,
                mainAxisSpacing: 12.h,
                childAspectRatio: 0.63,
              ),
              itemBuilder: (context, index) {
                final book = state.books[index];
                return BookCard(
                  book: book,
                  isFavorite: true,
                  onTap: () => Navigator.of(context)
                      .pushNamed(Routes.bookDetailsScreen, arguments: book.id),
                  onFavorite: () async {
                    final removed = await widget.cubit.toggle(book);
                    if (!context.mounted) return;
                    if (!removed) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            widget.cubit.state.error ?? 'common.error'.tr(),
                          ),
                        ),
                      );
                    }
                  },
                );
              },
            );
          },
        ),
      ),
    );
  }
}
