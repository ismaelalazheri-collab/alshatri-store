import 'package:building_materials/core/constants/assets_constants.dart';
import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/theme/theme.dart';
import 'package:building_materials/core/widgets/base_app_bar.dart';
import 'package:building_materials/core/widgets/custom_toast.dart';
import 'package:building_materials/features/orders/cubit/admin_orders_cubit.dart';
import 'package:building_materials/features/orders/widgets/admin_order_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AdminOrdersView extends StatelessWidget {
  const AdminOrdersView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<AdminOrdersCubit, AdminOrdersState>(
      listener: (context, state) {
        if (state is AdminOrdersError) {
          CustomToast.showErrorToast(state.message);
        } else if (state is AdminOrdersSuccess) {
          CustomToast.showSuccessToast(state.message);
        }
      },
      child: Scaffold(
        appBar: const BaseAppBar(
          size: Size.fromHeight(kToolbarHeight),
          title: Text('إدارة الطلبات'),
          useCustomBackIconButton: false,
        ),
        body: SafeArea(
          child: BlocBuilder<AdminOrdersCubit, AdminOrdersState>(
            builder: (context, state) {
              if (state is AdminOrdersLoading && state is! AdminOrdersLoaded) {
                return const Center(child: CircularProgressIndicator());
              }

              if (state is AdminOrdersError && state is! AdminOrdersLoaded) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        state.message,
                        style: context.textTheme.titleMedium,
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 16.h),
                      ElevatedButton(
                        onPressed: () => context.read<AdminOrdersCubit>().loadAllOrders(),
                        child: const Text('إعادة المحاولة'),
                      ),
                    ],
                  ),
                );
              }

              if (state is AdminOrdersLoaded) {
                if (state.orders.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset(
                          ImagesConstants.emptyCart,
                          width: 200.w,
                          height: 200.h,
                          color: context.themeData.primaryColor,
                        ),
                        SizedBox(height: defaultPadding.h),
                        Text('لا توجد طلبات', style: context.textTheme.titleLarge),
                        SizedBox(height: 10.h),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 30.w),
                          child: Text(
                            'لم يتم تقديم أي طلبات بعد.',
                            textAlign: TextAlign.center,
                            style: context.textTheme.bodyMedium,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                final showLoadMore = state.hasMore || state.isLoadingMore;
                return ListView.builder(
                  padding: EdgeInsets.all(defaultPadding.w),
                  itemCount: state.orders.length + (showLoadMore ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index == state.orders.length) {
                      if (state.isLoadingMore) {
                        return const Padding(
                          padding: EdgeInsets.symmetric(vertical: 16),
                          child: Center(child: CircularProgressIndicator()),
                        );
                      }
                      return Padding(
                        padding: EdgeInsets.symmetric(vertical: 12.h),
                        child: OutlinedButton(
                          onPressed: () => context.read<AdminOrdersCubit>().loadMoreOrders(),
                          child: const Text('تحميل المزيد'),
                        ),
                      );
                    }
                    return AdminOrderCard(order: state.orders[index]);
                  },
                );
              }

              return const SizedBox.shrink();
            },
          ),
        ),
      ),
    );
  }
}
