import 'package:building_materials/core/services/services_locator.dart';
import 'package:building_materials/features/posts/cubit/posts_cubit.dart';
import 'package:building_materials/features/posts/views/widgets/fetch_posts.dart';
import 'package:building_materials/features/posts/views/widgets/posts_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/widgets/base_app_bar.dart';
import '../../category/cubit/category_cubit.dart';
import 'widgets/post_flitter_by_category_type.dart';

class PostsView extends StatefulWidget {
  const PostsView({super.key});

  @override
  State<PostsView> createState() => _PostsViewState();
}

class _PostsViewState extends State<PostsView> {
  late PostsCubit _postsCubit;
  @override
  void initState() {
    super.initState();
    _postsCubit = BlocProvider.of<PostsCubit>(context);
    _postsCubit.searchController = TextEditingController();
  }

  @override
  void dispose() {
    _postsCubit.searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _appBar(),
      body: SafeArea(
        child: Stack(clipBehavior: Clip.none, children: [_bodyContent()]),
      ),
    );
  }

  Positioned _bodyContent() {
    return Positioned(
      top: -25.h,
      bottom: 0,
      right: 0,
      left: 0,
      child: NestedScrollView(
        body: const FetchPosts(),
        headerSliverBuilder: (context, innerBoxIsScrolled) => [
          SliverPadding(padding: EdgeInsets.only(top: 20.h)),
          _flitterByCategoryType(),
        ],
      ),
    );
  }

  SliverToBoxAdapter _flitterByCategoryType() {
    return SliverToBoxAdapter(
      child: Padding(
        padding: EdgeInsets.only(right: 15.w, left: 15.w),
        child: BlocProvider(
          create: (context) => getIt<CategoryCubit>(),
          child: const PostFlitterByCategoryType(),
        ),
      ),
    );
  }

  BaseAppBar _appBar() {
    return BaseAppBar(
      customAppBar: const PostsAppBar(),
      size: Size.fromHeight((kToolbarHeight * 2.0).h),
    );
  }
}
