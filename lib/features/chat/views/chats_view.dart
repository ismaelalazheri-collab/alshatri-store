import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_ui_firestore/firebase_ui_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:building_materials/core/services/services_locator.dart';
import 'package:building_materials/core/widgets/not_found_data.dart';
import 'package:building_materials/core/widgets/not_found_image.dart';
import 'package:building_materials/features/auth/data/models/user_model.dart';
import 'package:building_materials/features/chat/views/widgets/chats_view_app_bar.dart';
import 'package:building_materials/features/chat/views/widgets/loading_users_list_view.dart';

import '../../../core/constants/assets_constants.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/base_app_bar.dart';
import '../cubit/chat_cubit.dart';
import 'widgets/users_list_view.dart';

class ChatsView extends StatefulWidget {
  const ChatsView({super.key});

  @override
  State<ChatsView> createState() => _ChatsViewState();
}

class _ChatsViewState extends State<ChatsView> {
  late ChatCubit _chatCubit;
  @override
  void initState() {
    super.initState();
    _chatCubit = BlocProvider.of<ChatCubit>(context);
    _chatCubit.searchController = TextEditingController();
  }

  @override
  void dispose() {
    _chatCubit.searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _appBar(),
      body: SafeArea(
        top: false,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              top: -25.h,
              bottom: 0,
              right: 0,
              left: 0,
              child: BlocBuilder<ChatCubit, ChatState>(
                buildWhen: (previous, current) => current is OnSearchUser,
                builder: (context, state) {
                  return FirestoreListView<UserModel>(
                    pageSize: 20,
                    padding: EdgeInsets.only(
                      top: defaultPadding.h,
                      bottom: defaultPadding.h,
                    ),
                    scrollDirection: Axis.vertical,
                    emptyBuilder: (context) => _onEmptyChats(),
                    query: BlocProvider.of<ChatCubit>(context).getAllChats(),
                    loadingBuilder: (context) {
                      return ListView.builder(
                        padding: EdgeInsets.only(
                          top: defaultPadding.h,
                          bottom: defaultPadding.h,
                        ),
                        itemCount: 15,
                        itemBuilder: (context, index) => const LoadingUsersListView(),
                      );
                    },
                    errorBuilder: (context, error, stackTrace) {
                      return NotFoundData(error: error.toString());
                    },
                    itemBuilder: (context, snapshot) {
                      if (snapshot.data().id == getIt<FirebaseAuth>().currentUser?.uid) {
                        return const SizedBox.shrink();
                      }
                      return UsersListView(user: snapshot.data());
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  BaseAppBar _appBar() {
    return BaseAppBar(
      customAppBar: const ChatsViewAppBar(),
      size: Size.fromHeight((kToolbarHeight * 2.0).h),
    );
  }

  Widget _onEmptyChats() {
    return NotFoundData(
      descriptionPadding: EdgeInsets.symmetric(horizontal: defaultPadding.w),
      customIcon: NotFoundImage(
        imageUri: 'imageUri',
        customImageBackground: SvgPicture.asset(
          ImagesConstants.chatRound,
          height: 100.w,
          width: 100.w,
        ),
      ),
      error: 'لا توجد أي محادثات سابقة',
      description: 'يمكنك البحث عن مستخدم جديد والتواصل معه من خلال حقل البحث الموجود أعلاه.',
    );
  }
}
