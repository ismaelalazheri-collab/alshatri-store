import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/router/routes_manager.dart';
import 'package:building_materials/core/theme/app_colors.dart';
import 'package:building_materials/core/widgets/animations/scale_animation.dart';
import 'package:building_materials/features/cart/cubit/cart_cubit.dart';
import 'package:building_materials/features/tools/cubit/tools_cubit.dart';
import 'package:building_materials/features/tools/data/tool_model.dart';
import 'package:building_materials/features/tools/views/tool_details_view.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/services/services_locator.dart';
import '../../../../core/widgets/custom_toast.dart';

class ToolActionButtons extends StatelessWidget {
  final int index;
  final List<ToolModel> tools;

  const ToolActionButtons({super.key, required this.index, required this.tools});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _buildButton(
          onPressed: () {
            final currentUserId = getIt<FirebaseAuth>().currentUser?.uid;
            if (currentUserId != null && tools[index].ownerId == currentUserId) {
              CustomToast.showErrorToast('يبدو انك المالك للمنتج');
              return;
            }
            // Check if tool has subTools - if yes, navigate to details page
            if (tools[index].subTools != null && tools[index].subTools!.isNotEmpty) {
              pushFadeInRoute(
                context,
                pageBuilder: (_, animation, __) => BlocProvider.value(
                  value: context.read<ToolsCubit>(),
                  child: ToolDetailsView(
                    initialIndex: index,
                    pageTransitionAnimation: animation,
                    tools: tools,
                  ),
                ),
              );
            } else {
              // No subTools - add directly to cart
              context.read<CartCubit>().addOrder(tools[index]);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text(
                    'تم إضافة المنتج للسلة بنجاح',
                    textAlign: TextAlign.center,
                  ),
                  backgroundColor: AppColors.successColor,
                  duration: const Duration(seconds: 2),
                ),
              );
            }
          },
          context,
          text: 'إضافة',
          backgroundColor: context.themeData.primaryColor,
          textColor: AppColors.white,
        ),
        SizedBox(width: 10.w),
        _buildButton(
          onPressed: () => pushFadeInRoute(
            context,
            pageBuilder: (_, animation, __) => BlocProvider.value(
              value: context.read<ToolsCubit>(),
              child: ToolDetailsView(
                initialIndex: index,
                pageTransitionAnimation: animation,
                tools: tools,
              ),
            ),
          ),
          context,
          text: 'عرض',
          backgroundColor: Colors.transparent,
          textColor: context.textTheme.bodyMedium?.color,
          border: BorderSide(color: context.customColors!.blackAndWhite!.withValues(alpha: 0.2)),
        ),
      ],
    );
  }

  Widget _buildButton(
    BuildContext context, {
    required String text,
    required Color backgroundColor,
    required Color? textColor,
    required VoidCallback onPressed,
    BorderSide border = BorderSide.none,
  }) {
    return Expanded(
      child: ScaleAnimation(
        child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            shape: StadiumBorder(side: border),
            padding: EdgeInsets.zero,
            maximumSize: Size.fromHeight(52.h),
            minimumSize: Size.fromHeight(52.h),
            backgroundColor: backgroundColor,
            visualDensity: const VisualDensity(horizontal: -4, vertical: -4),
          ),
          child: Padding(
            padding: const EdgeInsets.all(4.0),
            child: Text(text, style: context.textTheme.titleMedium?.copyWith(color: textColor)),
          ),
        ),
      ),
    );
  }
}

class ToolAddToCartButton extends StatelessWidget {
  final ToolModel tool;
  final List<ToolModel>? tools;
  final int? toolIndex;

  const ToolAddToCartButton({super.key, required this.tool, this.tools, this.toolIndex});

  @override
  Widget build(BuildContext context) {
    return _buildButton(
      onPressed: () {
        final currentUserId = getIt<FirebaseAuth>().currentUser?.uid;
        if (currentUserId != null && tool.ownerId == currentUserId) {
          CustomToast.showErrorToast('يبدو انك المالك للمنتج');
          return;
        }
        // Check if tool has subTools - if yes, navigate to details page
        if (tool.subTools != null && tool.subTools!.isNotEmpty) {
          // If we have tools list and index, navigate to details
          if (tools != null && toolIndex != null) {
            pushFadeInRoute(
              context,
              pageBuilder: (_, animation, __) => BlocProvider.value(
                value: context.read<ToolsCubit>(),
                child: ToolDetailsView(
                  initialIndex: toolIndex!,
                  pageTransitionAnimation: animation,
                  tools: tools!,
                ),
              ),
            );
          } else {
            // If we don't have tools list, create a single-item list
            pushFadeInRoute(
              context,
              pageBuilder: (_, animation, __) => BlocProvider.value(
                value: context.read<ToolsCubit>(),
                child: ToolDetailsView(
                  initialIndex: 0,
                  pageTransitionAnimation: animation,
                  tools: [tool],
                ),
              ),
            );
          }
        } else {
          // No subTools - add directly to cart
          context.read<CartCubit>().addOrder(tool);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('تم إضافة المنتج للسلة بنجاح', textAlign: TextAlign.center),
              backgroundColor: AppColors.successColor,
              duration: const Duration(seconds: 2),
            ),
          );
        }
      },
      context,
      text: ' أضف للسلة ',
      backgroundColor: tool.ownerId == getIt<FirebaseAuth>().currentUser?.uid
          ? Colors.grey.shade400
          : context.themeData.primaryColor,
      textColor: tool.ownerId == getIt<FirebaseAuth>().currentUser?.uid
          ? Colors.black
          : AppColors.white,
    );
  }

  Widget _buildButton(
    BuildContext context, {
    required String text,
    required Color backgroundColor,
    required Color? textColor,
    required VoidCallback onPressed,
  }) {
    return ScaleAnimation(
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
          padding: EdgeInsets.zero,
          maximumSize: Size.fromHeight(52.h),
          minimumSize: Size.fromHeight(52.h),
          backgroundColor: backgroundColor,
          visualDensity: const VisualDensity(horizontal: -4, vertical: -4),
        ),
        child: Padding(
          padding: const EdgeInsets.all(4.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.shopping_cart_outlined, size: 20.w, color: AppColors.white),
              SizedBox(width: 10.w),
              Text(text, style: context.textTheme.titleMedium?.copyWith(color: textColor)),
            ],
          ),
        ),
      ),
    );
  }
}
