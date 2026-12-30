import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:libraryhub/core/routing/routes.dart';
import 'package:libraryhub/core/theme/app_theme.dart';
import 'package:libraryhub/features/library/data/models/library_models.dart';
import 'package:libraryhub/features/library/presentation/cubit/orders_cubit.dart';
import 'package:libraryhub/features/library/presentation/widgets/library_components.dart';
import 'package:libraryhub/features/library/presentation/widgets/library_scaffold.dart';
import 'package:material_ui/material_ui.dart';

class OrdersScreen extends StatefulWidget {
  final OrdersCubit cubit;
  final String titleKey;

  const OrdersScreen({
    super.key,
    required this.cubit,
    this.titleKey = 'orders.title',
  });

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  @override
  void initState() {
    super.initState();
    widget.cubit.load();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<OrdersCubit>(
      create: (_) => widget.cubit,
      child: LibraryScaffold(
        title: widget.titleKey,
        selectedRoute: Routes.ordersScreen,
        body: BlocBuilder<OrdersCubit, OrdersState>(
          builder: (context, state) {
            if (state.loading && state.orders.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state.error != null && state.orders.isEmpty) {
              return LibraryErrorView(
                message: state.error!,
                onRetry: widget.cubit.load,
              );
            }
            if (state.orders.isEmpty) {
              return LibraryEmptyView(
                message: 'orders.empty'.tr(),
                icon: Icons.receipt_long_outlined,
              );
            }
            return RefreshIndicator(
              onRefresh: widget.cubit.load,
              child: ListView.separated(
                padding: EdgeInsets.all(16.r),
                itemCount: state.orders.length,
                separatorBuilder: (_, _) => SizedBox(height: 12.h),
                itemBuilder: (context, index) =>
                    _OrderCard(order: state.orders[index]),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  final OrderModel order;

  const _OrderCard({required this.order});

  String _borrowingLabel(String status) => switch (status) {
    'preparing' => 'orders.preparing'.tr(),
    'sent' => 'orders.sent'.tr(),
    'received' => 'orders.received'.tr(),
    _ => status,
  };

  String _paymentLabel(String status) => switch (status) {
    'pending' => 'orders.pending'.tr(),
    'paid' => 'orders.paid'.tr(),
    _ => status,
  };

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16.r),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'orders.order'.tr(namedArgs: {'id': '${order.id}'}),
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                ),
                Text(
                  'orders.total'.tr(),
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: AppColors.muted),
                ),
                SizedBox(width: 6.w),
                Text(
                  order.totalPrice.toStringAsFixed(2),
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: AppColors.teal,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            SizedBox(height: 10.h),
            Wrap(
              spacing: 8.w,
              runSpacing: 6.h,
              children: [
                _StatusPill(
                  label: _borrowingLabel(order.borrowingStatus),
                  icon: Icons.local_shipping_outlined,
                ),
                _StatusPill(
                  label:
                      '${'orders.payment'.tr()}: ${_paymentLabel(order.paymentStatus)}',
                  icon: Icons.payments_outlined,
                ),
              ],
            ),
            if (order.books.isNotEmpty) ...[
              Divider(height: 22.h),
              for (final item in order.books)
                Padding(
                  padding: EdgeInsets.only(bottom: 8.h),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.book.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      SizedBox(width: 8.w),
                      Text('× ${item.quantity}'),
                      if (item.returnDate != null) ...[
                        SizedBox(width: 8.w),
                        Text(
                          DateFormat('yyyy-MM-dd').format(item.returnDate!),
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: AppColors.muted),
                        ),
                      ],
                    ],
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  final String label;
  final IconData icon;

  const _StatusPill({required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: AppColors.cyan.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(30.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15.r, color: AppColors.teal),
          SizedBox(width: 5.w),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall
                ?.copyWith(color: AppColors.teal, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}
