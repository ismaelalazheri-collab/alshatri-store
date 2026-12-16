import 'package:building_materials/core/constants/assets_constants.dart';
import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/extensions/iterable_extension.dart';
import 'package:building_materials/core/extensions/string_extension.dart';
import 'package:building_materials/core/helpers/helper_user.dart';
import 'package:building_materials/core/services/services_locator.dart';
import 'package:building_materials/core/theme/app_colors.dart';
import 'package:building_materials/core/theme/theme.dart';
import 'package:building_materials/core/utils/image/select_image_cubit/select_image_cubit.dart';
import 'package:building_materials/features/posts/cubit/posts_cubit.dart';
import 'package:building_materials/features/posts/views/widgets/post_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/widgets/cache_image.dart';
import '../../../../core/widgets/not_found_data.dart';
import '../../../category/cubit/category_cubit.dart';
import 'post_choose_category.dart';

class PostForm extends StatelessWidget {
  final PostsCubit postsCubit;
  final SelectImageCubit selectImageCubit;
  const PostForm({super.key, required this.postsCubit, required this.selectImageCubit});

  @override
  Widget build(BuildContext context) {
    return Form(
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: defaultPadding.h),
            _buildUserInfo(context),
            _buildTextForm(context),
            PostImage(selectImageCubit: selectImageCubit),
          ],
        ),
      ),
    );
  }

  Widget _buildUserInfo(BuildContext context) {
    final imageUri = getIt.get<UserHelper>().getImageUri();
    return ListTile(
      dense: true,
      isThreeLine: true,
      contentPadding: EdgeInsets.symmetric(horizontal: 10.w),
      leading: imageUri.isEmptyOrNull
          ? Container(
              height: 40.w,
              width: 40.w,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                image: DecorationImage(
                  image: AssetImage(ImagesConstants.profile),
                  fit: BoxFit.cover,
                ),
              ),
            )
          : CacheImageWidget(
              url: getIt.get<UserHelper>().getImageUri(),
              shapeCircle: true,
              isCircleShimmer: true,
              height: 40.w,
              width: 40.w,
              fit: BoxFit.cover,
            ),
      title: Text(
        getIt.get<UserHelper>().getUsername().getFirstAndLastName() ?? '',
        style: Theme.of(context).textTheme.titleMedium,
      ),
      subtitle: BlocBuilder<CategoryCubit, CategoryState>(
        buildWhen: (previous, current) =>
            current is GetCategoryLoadingState ||
            current is GetCategorySuccessState ||
            current is GetCategoryErrorState,
        builder: (context, state) {
          if (state is GetCategorySuccessState) {
            if (!state.categories.isEmptyOrNull &&
                postsCubit.categoryTypeNotifier.value.id.isEmpty) {
              postsCubit.categoryTypeNotifier.value = state.categories.first;
            }
            return UnconstrainedBox(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => BlocProvider.value(
                        value: postsCubit,
                        child: PostChooseCategory(categories: state.categories),
                      ),
                    ),
                  );
                },
                style: TextButton.styleFrom(
                  padding: EdgeInsets.symmetric(horizontal: 7.w),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(defaultBorderRadius.r),
                  ),
                  backgroundColor: AppColors.kPrimaryColor50,
                  alignment: AlignmentDirectional.centerStart,
                  visualDensity: const VisualDensity(horizontal: -4, vertical: -3),
                ),
                icon: ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: 180.w),
                  child: ValueListenableBuilder(
                    valueListenable: postsCubit.categoryTypeNotifier,
                    builder: (context, categoryType, child) {
                      return Text(
                        categoryType.name,
                        style: context.textTheme.titleSmall?.copyWith(
                          color: context.themeData.primaryColor,
                        ),
                      );
                    },
                  ),
                ),

                label: Icon(
                  Icons.keyboard_arrow_down_outlined,
                  color: context.themeData.primaryColor,
                  size: 20.w,
                ),
              ),
            );
          } else if (state is GetCategoryLoadingState) {
            return const Align(
              alignment: Alignment.centerRight,
              child: CircularProgressIndicator.adaptive(),
            );
          } else if (state is GetCategoryErrorState) {
            return NotFoundData(error: state.error);
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  Padding _buildTextForm(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 10.w),
      child: TextFormField(
        validator: (value) => postsCubit.validateDescriptionPost(),
        autocorrect: false,
        focusNode: FocusNode(),
        autofocus: true,
        autofillHints: null,
        textInputAction: TextInputAction.done,
        inputFormatters: null,
        controller: postsCubit.descriptionController,
        textAlign: TextAlign.start,
        maxLines: null,
        textAlignVertical: TextAlignVertical.center,
        cursorColor: context.customColors?.blackAndWhite,
        onChanged: null,
        obscureText: false,
        keyboardType: TextInputType.name,
        onFieldSubmitted: null,
        style: context.textTheme.bodyMedium,
        decoration: InputDecoration(
          contentPadding: EdgeInsets.symmetric(vertical: 13.h),
          counterText: '',
          fillColor: Colors.transparent,
          suffixIconConstraints: null,
          suffixIcon: null,
          prefixIcon: null,
          hintText: 'اكتب مشاركتك هنا...',
          hintStyle: context.textTheme.bodyMedium,
          enabledBorder: const OutlineInputBorder(borderSide: BorderSide.none),
          focusedBorder: const OutlineInputBorder(borderSide: BorderSide.none),
          errorBorder: const OutlineInputBorder(borderSide: BorderSide.none),
          focusedErrorBorder: const OutlineInputBorder(borderSide: BorderSide.none),
        ),
      ),
    );
  }
}
