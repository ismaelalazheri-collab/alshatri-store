import 'package:building_materials/core/router/routes_constants.dart';
import 'package:building_materials/core/theme/theme.dart';
import 'package:building_materials/core/widgets/empty_widget.dart';
import 'package:building_materials/core/widgets/not_found_data.dart';
import 'package:building_materials/features/home/cubit/home_cubit.dart';
import 'package:building_materials/features/posts/cubit/posts_cubit.dart';
import 'package:building_materials/features/posts/data/post_model.dart';
import 'package:building_materials/features/posts/views/widgets/post_item.dart';
import 'package:building_materials/features/posts/views/widgets/posts_loading.dart';
import 'package:firebase_ui_firestore/firebase_ui_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'post_bloc_listener.dart';

class FetchPosts extends StatelessWidget {
  const FetchPosts({super.key});

  @override
  Widget build(BuildContext context) {
    return PostBlocListener(child: _postListItems(context));
  }

  Widget _postListItems(BuildContext context) {
    return BlocBuilder<PostsCubit, PostsState>(
      buildWhen: (previous, current) => current is OnFilterByCategory,
      builder: (context, state) {
        return FirestoreListView<PostModel>(
          padding: EdgeInsets.only(top: defaultPadding.h, bottom: defaultPadding.h),
          pageSize: 20,
          emptyBuilder: (context) => _onEmpty(context),
          query: BlocProvider.of<PostsCubit>(context).getAllPosts(
            context.read<HomeCubit>().sortPostsTypes == SortPostsTypes.defaultType
                ? null
                : context.read<HomeCubit>().sortPostsTypes,
          ),
          loadingBuilder: (context) {
            return ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: defaultPadding),
              itemCount: 10,
              itemBuilder: (context, index) => const PostsLoading(),
            );
          },
          errorBuilder: (context, error, stackTrace) {
            return NotFoundData(error: error.toString());
          },
          itemBuilder: (context, snapshot) {
            return PostItem(post: snapshot.data());
          },
        );
      },
    );
  }

  EmptyWidget _onEmpty(BuildContext context) {
    return EmptyWidget(
      onPressed: () {
        Navigator.of(context).pushNamed(AppRoutesConstants.addOrUpdatePostView);
      },
      titleButton: 'إضافة عروض',
      titleEmpty: 'لا يوجد عروض',
      descriptionEmpty:
          "أنشئ عروضًا احترافيًا لتسليط الضوء على ميزات وخدماتك، وتعزيز مبيعاتك بشكل فعّال.",
    );
  }
}
