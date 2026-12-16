import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/extensions/context_extension.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/back_icon_button.dart';
import '../../../core/widgets/not_found_data.dart';
import '../cubit/posts_cubit.dart';
import 'widgets/post_item.dart';
import 'widgets/posts_loading.dart';

/// شاشة تفاصيل منشور تُفتح عبر:
/// 1) زر «مشاركة» داخل التطبيق (تنقّل عادي)
/// 2) Deep Link: `https://yourapp.com/post/{postId}`
///
/// تستقبل [postId] فقط ثم تجلب المنشور بالكامل من المصدر (Firestore).
class PostDetailsView extends StatefulWidget {
  const PostDetailsView({super.key, required this.postId});

  final String postId;

  @override
  State<PostDetailsView> createState() => _PostDetailsViewState();
}

class _PostDetailsViewState extends State<PostDetailsView> {
  @override
  void initState() {
    super.initState();
    final postsCubit = context.read<PostsCubit>();
    postsCubit.searchController = TextEditingController();
    postsCubit.getPost(widget.postId);
  }

  @override
  void dispose() {
    context.read<PostsCubit>().searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.themeData.scaffoldBackgroundColor,
      appBar: AppBar(
        leading: const CustomBackIconButton(),
        backgroundColor: context.themeData.scaffoldBackgroundColor,
        elevation: 0,
        title: Text(
          'تفاصيل العرض',
          style: context.textTheme.titleLarge?.copyWith(
            color: context.isDark ? AppColors.white : AppColors.black,
            fontFamily: defaultFontFamilySemiBold,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: BlocBuilder<PostsCubit, PostsState>(
          buildWhen: (_, state) =>
              state is GetPostLoadingState ||
              state is GetPostSuccessState ||
              state is GetPostErrorState,
          builder: (context, state) {
            if (state is GetPostLoadingState) {
              return const _LoadingState();
            }
            if (state is GetPostErrorState) {
              return _ErrorState(
                message: state.error,
                onRetry: () => context.read<PostsCubit>().getPost(widget.postId),
              );
            }
            if (state is GetPostSuccessState) {
              return SingleChildScrollView(
                child: Padding(
                  padding: EdgeInsets.only(top: 8.h, bottom: 16.h),
                  child: PostItem(post: state.post, showDividerAfterLastPost: false),
                ),
              );
            }
            return const _LoadingState();
          },
        ),
      ),
    );
  }
}

class _LoadingState extends StatelessWidget {
  const _LoadingState();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.only(top: 8.h),
        child: const PostsLoading(),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            NotFoundData(
              radius: 100.r,
              error: 'تعذّر فتح المنشور',
              description: message,
            ),
            SizedBox(height: 16.h),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh, color: AppColors.white),
              label: Text(
                'إعادة المحاولة',
                style: context.textTheme.titleSmall?.copyWith(color: AppColors.white),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.kPrimaryColor,
                padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
