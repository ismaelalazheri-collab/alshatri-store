import 'package:building_materials/core/constants/assets_constants.dart';
import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/theme/theme.dart';
import 'package:building_materials/core/widgets/base_app_bar.dart';
import 'package:building_materials/features/orders/cubit/orders_cubit.dart';
import 'package:building_materials/features/orders/widgets/order_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

class OrdersView extends StatelessWidget {
  const OrdersView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const BaseAppBar(
        size: Size.fromHeight(kToolbarHeight),
        title: Text('طلباتي'),
        useCustomBackIconButton: false,
      ),
      body: SafeArea(
        child: BlocBuilder<OrdersCubit, OrdersState>(
          builder: (context, state) {
            if (state is OrdersLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state is OrdersError) {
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
                      onPressed: () => context.read<OrdersCubit>().loadUserOrders(),
                      child: const Text('إعادة المحاولة'),
                    ),
                  ],
                ),
              );
            }

            // Handle cancelling state - show orders with loading overlay
            if (state is OrdersCancelling) {
              if (state.orders.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }

              return Stack(
                children: [
                  ListView.builder(
                    padding: EdgeInsets.all(defaultPadding.w),
                    itemCount: state.orders.length,
                    itemBuilder: (context, index) {
                      return OrderCard(order: state.orders[index], showCustomerDetails: true);
                    },
                  ),
                  // Show loading overlay
                  Container(
                    color: Colors.black.withValues(alpha: 0.3),
                    child: const Center(child: CircularProgressIndicator()),
                  ),
                ],
              );
            }

            if (state is OrdersLoaded) {
              if (state.orders.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SvgPicture.asset(
                        ImagesConstants.emptyOrders,
                        width: 150.w,
                        height: 150.h,
                        color: context.themeData.primaryColor,
                      ),
                      SizedBox(height: defaultPadding.h),
                      Text('لا توجد طلبات', style: context.textTheme.titleLarge),
                      SizedBox(height: 10.h),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 30.w),
                        child: Text(
                          'لم تقم بأي طلبات بعد. استكشف المنتجات المتوفرة وابدأ التسوق!',
                          textAlign: TextAlign.center,
                          style: context.textTheme.bodyMedium,
                        ),
                      ),
                    ],
                  ),
                );
              }

              return ListView.builder(
                padding: EdgeInsets.all(defaultPadding.w),
                itemCount: state.orders.length,
                itemBuilder: (context, index) {
                  return OrderCard(order: state.orders[index], showCustomerDetails: true);
                },
              );
            }

            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}
