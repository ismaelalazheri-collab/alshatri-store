import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/theme/theme.dart';
import '../../../core/widgets/base_app_bar_clipper.dart';
import '../../../core/widgets/custom_toast.dart';
import '../../../core/widgets/shimmer.dart';
import '../cubit/profile_cubit.dart';
import '../data/profile_model.dart';

class ProfileBlocConsumer extends StatelessWidget {
  const ProfileBlocConsumer({super.key, required this.child});
  final Function(ProfileModel) child;
  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ProfileCubit, ProfileState>(
      listenWhen: (previous, current) => current is GetProfileErrorState,
      buildWhen: (previous, current) =>
          current is GetProfileLoadingState || current is GetProfileSuccessState,
      listener: (context, state) {
        if (state is GetProfileErrorState) {
          CustomToast.showErrorToast(state.error);
        }
      },
      builder: (context, state) {
        if (state is GetProfileSuccessState) {
          return child(state.profile);
        } else {
          return const ProfileLoadingWidget();
        }
      },
    );
  }
}

class ProfileLoadingWidget extends StatelessWidget {
  const ProfileLoadingWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        const Positioned.fill(child: BaseAppBarClipper(child: SizedBox())),
        Positioned(
          width: context.width,
          top: context.padding.top,
          child: Column(
            spacing: 10.h,
            children: [
              DottedBorder(
                borderType: BorderType.Circle,
                strokeWidth: 1.5,
                dashPattern: const [3],
                radius: Radius.circular(15.r),
                color: Colors.white,
                child: CustomShimmer(isCircle: true, height: 150.w, width: 150.w),
              ),
              CustomShimmer(height: 20.h, width: 200.w),
              CustomShimmer(height: 15.h, width: 250.w),
              CustomShimmer(height: 15.h, width: 250.w),
            ],
          ),
        ),
        Positioned(
          top: context.padding.top,
          left: defaultPadding.w,
          child: CustomShimmer(isCircle: true, height: defaultIconSize.w, width: defaultIconSize.w),
        ),
      ],
    );
  }
}
