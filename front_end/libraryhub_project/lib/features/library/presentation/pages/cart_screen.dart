import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:libraryhub/core/routing/routes.dart';
import 'package:libraryhub/core/theme/app_theme.dart';
import 'package:libraryhub/features/library/data/models/library_models.dart';
import 'package:libraryhub/features/library/presentation/cubit/cart_cubit.dart';
import 'package:libraryhub/features/library/presentation/widgets/library_components.dart';
import 'package:libraryhub/features/library/presentation/widgets/library_scaffold.dart';
import 'package:material_ui/material_ui.dart';

class CartScreen extends StatefulWidget {
  final CartCubit cubit;

  const CartScreen({super.key, required this.cubit});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  @override
  void initState() {
    super.initState();
    widget.cubit.load();
  }

  Future<void> _chooseReturnDate(CartBook item) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final firstDate = today.add(const Duration(days: 1));
    final lastDate = today.add(const Duration(days: 30));
    final existing = item.returnDate;
    final initialDate =
        existing != null &&
            !existing.isBefore(firstDate) &&
            !existing.isAfter(lastDate)
        ? existing
        : firstDate;
    final selected = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
    );
    if (selected == null) return;
    final updated = await widget.cubit.setReturnDate(item.book.id, selected);
    if (!mounted) return;
    if (!updated) _showError(widget.cubit.state.error);
  }

  Future<void> _checkout(CartState state) async {
    if (state.items.any((item) => item.returnDate == null)) {
      _showError('cart.return_date_required'.tr());
      return;
    }
    final submitted = await widget.cubit.checkout();
    if (!mounted) return;
    if (!submitted) {
      _showError(widget.cubit.state.error);
      return;
    }
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('cart.order_created'.tr())));
    Navigator.of(context).pushReplacementNamed(Routes.ordersScreen);
  }

  void _showError(String? message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message ?? 'common.error'.tr())));
  }

  Future<void> _changeQuantity(CartBook item, int quantity) async {
    final updated = quantity < 1
        ? await widget.cubit.remove(item.book.id)
        : await widget.cubit.setQuantity(item, quantity);
    if (!updated && mounted) _showError(widget.cubit.state.error);
  }

  Future<void> _removeItem(int bookId) async {
    final removed = await widget.cubit.remove(bookId);
    if (!removed && mounted) _showError(widget.cubit.state.error);
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<CartCubit>(
      create: (_) => widget.cubit,
      child: LibraryScaffold(
        title: 'cart.title',
        selectedRoute: Routes.cartScreen,
        body: BlocBuilder<CartCubit, CartState>(
          builder: (context, state) {
            if (state.loading && state.items.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state.error != null && state.items.isEmpty) {
              return LibraryErrorView(
                message: state.error!,
                onRetry: widget.cubit.load,
              );
            }
            if (state.items.isEmpty) {
              return LibraryEmptyView(
                message: 'cart.empty'.tr(),
                icon: Icons.shopping_bag_outlined,
              );
            }
            return Column(
              children: [
                Expanded(
                  child: ListView.separated(
                    padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 16.h),
                    itemCount: state.items.length,
                    separatorBuilder: (_, _) => SizedBox(height: 12.h),
                    itemBuilder: (context, index) => _CartItemTile(
                      item: state.items[index],
                      onIncrement: () => _changeQuantity(
                        state.items[index],
                        state.items[index].quantity + 1,
                      ),
                      onDecrement: () => _changeQuantity(
                        state.items[index],
                        state.items[index].quantity - 1,
                      ),
                      onRemove: () => _removeItem(state.items[index].book.id),
                      onDate: () => _chooseReturnDate(state.items[index]),
                    ),
                  ),
                ),
                SafeArea(
                  top: false,
                  child: Container(
                    padding: EdgeInsets.fromLTRB(18.w, 14.h, 18.w, 14.h),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(22.r),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.navy.withValues(alpha: 0.08),
                          blurRadius: 16.r,
                          offset: Offset(0, -4.h),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'cart.subtotal'.tr(),
                                style: Theme.of(context).textTheme.titleMedium
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                            ),
                            Text(
                              state.total.toStringAsFixed(2),
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .primary,
                                    fontWeight: FontWeight.w800,
                                  ),
                            ),
                          ],
                        ),
                        SizedBox(height: 4.h),
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(
                            'cart.request_note'.tr(),
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: AppColors.muted),
                          ),
                        ),
                        SizedBox(height: 12.h),
                        FilledButton.icon(
                          onPressed: state.loading
                              ? null
                              : () => _checkout(state),
                          icon: state.loading
                              ? SizedBox(
                                  width: 18.r,
                                  height: 18.r,
                                  child: const CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.send_rounded),
                          label: Text('cart.checkout'.tr()),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _CartItemTile extends StatelessWidget {
  final CartBook item;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final VoidCallback onRemove;
  final VoidCallback onDate;

  const _CartItemTile({
    required this.item,
    required this.onIncrement,
    required this.onDecrement,
    required this.onRemove,
    required this.onDate,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(12.r),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12.r),
              child: SizedBox(
                width: 70.w,
                height: 90.h,
                child: item.book.imageUrl.isEmpty
                    ? const _CartCoverPlaceholder()
                    : Image.network(
                        item.book.imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) =>
                            const _CartCoverPlaceholder(),
                      ),
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.book.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    item.lineTotal.toStringAsFixed(2),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.teal,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: onDate,
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      visualDensity: VisualDensity.compact,
                    ),
                    icon: const Icon(Icons.event_outlined, size: 17),
                    label: Text(
                      item.returnDate == null
                          ? 'cart.select_return_date'.tr()
                          : '${'cart.return_date'.tr()}: ${DateFormat('yyyy-MM-dd').format(item.returnDate!)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Row(
                    children: [
                      IconButton(
                        tooltip: 'cart.remove'.tr(),
                        visualDensity: VisualDensity.compact,
                        onPressed: onRemove,
                        icon: const Icon(Icons.delete_outline_rounded),
                      ),
                      const Spacer(),
                      IconButton(
                        tooltip: 'cart.quantity'.tr(),
                        visualDensity: VisualDensity.compact,
                        onPressed: onDecrement,
                        icon: const Icon(Icons.remove_circle_outline_rounded),
                      ),
                      Text('${item.quantity}'),
                      IconButton(
                        tooltip: 'cart.quantity'.tr(),
                        visualDensity: VisualDensity.compact,
                        onPressed: item.quantity >= item.book.quantity
                            ? null
                            : onIncrement,
                        icon: const Icon(Icons.add_circle_outline_rounded),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CartCoverPlaceholder extends StatelessWidget {
  const _CartCoverPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.cyan.withValues(alpha: 0.12),
      child: const Icon(Icons.menu_book_rounded, color: AppColors.teal),
    );
  }
}
