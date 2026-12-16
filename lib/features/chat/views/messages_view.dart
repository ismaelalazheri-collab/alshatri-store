import 'package:building_materials/core/constants/assets_constants.dart';
import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/extensions/string_extension.dart';
import 'package:building_materials/core/helpers/helper_user.dart';
import 'package:building_materials/core/services/services_locator.dart';
import 'package:building_materials/core/widgets/cache_image.dart';
import 'package:building_materials/features/chat/logic/choose_image_helper.dart';
import 'package:building_materials/features/chat/logic/download_image_helper.dart';
import 'package:building_materials/features/home/cubit/home_cubit.dart';
import 'package:chat_bubbles/chat_bubbles.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app.dart';
import '../../../core/services/notifications/notification_service.dart';
import '../data/chat_repository.dart';
import '../data/model/messages_view_parameters.dart';
import '../data/model/product_details_model.dart';
import 'widgets/message_bar.dart';
import 'widgets/product_message.dart';
import 'widgets/url_preview.dart';

class MessagesView extends StatefulWidget {
  final MessagesViewParameters parameters;

  const MessagesView({super.key, required this.parameters});

  @override
  State<MessagesView> createState() => _MessagesViewState();
}

class _MessagesViewState extends State<MessagesView> {
  final _auth = getIt.get<FirebaseAuth>();
  final _chatService = NotificationService();
  final _downloadImageHelper = DownloadImageHelper();
  ChooseImageHelper? chooseImageHelper;
  String token = getIt<UserHelper>().getUserFcmToken();
  TextAlign textAlign = TextAlign.start;
  ValueNotifier<List<ProductDetailsModel>?> productDetailsModel = ValueNotifier(null);

  @override
  void initState() {
    super.initState();

    chooseImageHelper = ChooseImageHelper(
      context: context,
      token: token,
      receivedMToken: widget.parameters.receivedMToken,
      receivedUserID: widget.parameters.receivedUserID,
    );

    WidgetsBinding.instance.addPostFrameCallback((callback) {
      navigatorKey.currentContext!.read<HomeCubit>().updateLastRoomEntered(
        widget.parameters.receivedUserID,
      );
    });
    productDetailsModel.value = widget.parameters.productDetailsModel != null
        ? [widget.parameters.productDetailsModel!]
        : null;
  }

  bool isArabic(String text) {
    bool bidi = Bidi.hasAnyRtl(text);
    return bidi;
  }

  @override
  void dispose() {
    navigatorKey.currentContext!.read<HomeCubit>().clearLastRoomEntered();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(context),
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: const AssetImage(ImagesConstants.chatBackground),
            opacity: context.isDark ? 0.1 : 1,
            fit: BoxFit.cover,
          ),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 8.w),
          child: Column(
            children: [
              Expanded(child: _buildMessagesList()),
              CustomMessageBar(
                productDetails: productDetailsModel,

                onSend: _sendMessage,
                onShowOptions: _showImageOptions,
              ),
            ],
          ),
        ),
      ),
    );
  }

  AppBar _buildAppBar(BuildContext context) {
    String? imageUri = widget.parameters.receivedUserprofileImage;
    return AppBar(
      leadingWidth: 85.w,
      centerTitle: false,
      surfaceTintColor: Colors.transparent,
      leading: InkWell(
        borderRadius: BorderRadius.circular(50),
        onTap: () => Navigator.pop(context),
        child: Row(
          children: [
            SizedBox(width: 10.w),
            Icon(Icons.arrow_back_ios, size: 25.sp),
            !imageUri.isEmptyOrNull
                ? Hero(
                    tag: imageUri!,
                    child: CacheImageWidget(
                      url: imageUri,
                      isCircleShimmer: true,
                      shapeCircle: true,
                      fit: BoxFit.cover,
                      width: 50.w,
                      height: 50.h,
                    ),
                  )
                : Image.asset(
                    ImagesConstants.profile,
                    height: 50.h,
                    width: 50.w,
                    fit: BoxFit.cover,
                  ),
          ],
        ),
      ),
      toolbarHeight: 70.h,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(widget.parameters.receivedUserName, style: context.textTheme.titleMedium),
          Text(
            widget.parameters.active == "true" ? 'متصل' : 'غير متصل',
            style: TextStyle(fontSize: 13.sp, color: const Color.fromARGB(255, 179, 178, 178)),
          ),
        ],
      ),
    );
  }

  Widget _buildMessagesList() {
    late Stream<QuerySnapshot<Object?>> allMessages = getIt.get<ChatRepository>().getMessages(
      widget.parameters.receivedUserID,
      _auth.currentUser!.uid,
    );

    return StreamBuilder(
      stream: allMessages,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Text(snapshot.error.toString());
        }
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CupertinoActivityIndicator());
        }
        List<DocumentSnapshot> messageDocs = snapshot.data!.docs;

        return ListView.builder(
          reverse: true,
          itemCount: messageDocs.length,
          itemBuilder: (context, index) {
            DocumentSnapshot currentMessage = messageDocs[index];
            DocumentSnapshot? previousMessage = index > 0 ? messageDocs[index - 1] : null;
            DocumentSnapshot? nextMessage = index < messageDocs.length - 1
                ? messageDocs[index + 1]
                : null;

            // Determine if the current message is from a new day
            bool isNewDay =
                nextMessage == null ||
                !_isSameDay(
                  currentMessage['timestamp'].toDate(),
                  nextMessage['timestamp'].toDate(),
                );

            return _buildMessageItem(currentMessage, previousMessage, nextMessage, isNewDay);
          },
        );
      },
    );
  }

  Widget _buildMessageItem(
    DocumentSnapshot snapshot,
    DocumentSnapshot? previousMessage,
    DocumentSnapshot? nextMessage,
    bool isNewDay,
  ) {
    Map<String, dynamic> data = snapshot.data() as Map<String, dynamic>;
    bool isNewSender = nextMessage == null || data['senderID'] != nextMessage['senderID'];
    String message = data['message'];
    return Column(
      children: [
        if (isNewDay)
          DateChip(
            date: data['timestamp'].toDate(),
            dateColor: Colors.grey.shade400,
            color: const Color(0xff273443),
          ),
        if (message.contains(message.isContainsLink) && message.contains('firebasestorage'))
          _buildImagePreviewer(data, isNewSender, message),
        if (message.contains(message.isContainsLink) && !message.contains('firebasestorage'))
          _buildLinkPreviewer(data, message),
        if (!message.contains(message.isContainsLink))
          _buildTextMessage(message, data, isNewSender),
      ],
    );
  }

  BubbleSpecialThree _buildTextMessage(
    String message,
    Map<String, dynamic> data,
    bool isNewSender,
  ) {
    bool isSender = data['senderID'] == getIt.get<FirebaseAuth>().currentUser!.uid;
    final productDetails = data['productDetails'] as List<dynamic>?;
    return BubbleSpecialThree(
      productWidget: productDetails != null
          ? ProductMessage(
              productDetails: productDetails.map((e) => ProductDetailsModel.fromMap(e)).toList(),
              isSender: isSender,
            )
          : null,
      text: message,
      messageTextStyle: context.textTheme.bodyMedium!.copyWith(
        color: isSender ? Colors.white : Colors.white,
      ),
      timeTextStyle: context.textTheme.bodySmall!,
      color: data['senderID'] == _auth.currentUser!.uid
          ? const Color.fromARGB(255, 0, 107, 84)
          : const Color(0xff273443),
      textAlign: isArabic(message) ? TextAlign.right : TextAlign.left,
      sendTime: DateFormat("h:mm a", 'ar').format(data['timestamp'].toDate()),
      tail: isNewSender,
      isSender: data['senderID'] == _auth.currentUser!.uid ? false : true,
    );
  }

  BubbleNormalImage _buildImagePreviewer(
    Map<String, dynamic> data,
    bool isNewSender,
    String message,
  ) {
    return BubbleNormalImage(
      bubbleRadius: 20.r,
      onPressDownload: () async {
        final check = await _downloadImageHelper.checkAndRequestPermissions(skipIfExists: true);
        if (check == false && mounted) {
          _downloadImageHelper.showSettingsDialog(context);
          return;
        }

        await _onPressDownload(message);
      },
      id: data['timestamp'].toDate().toString(),
      isArabicApp: true,
      tail: isNewSender,
      isSender: data['senderID'] == _auth.currentUser!.uid ? true : false,
      color: data['senderID'] == _auth.currentUser!.uid
          ? const Color.fromARGB(255, 0, 107, 84)
          : const Color(0xff273443),
      image: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: MediaQuery.sizeOf(context).width * .5,
          minHeight: MediaQuery.sizeOf(context).width * .5,
        ),
        child: CacheImageWidget(url: message, fit: BoxFit.cover),
      ),
    );
  }

  Future<void> _onPressDownload(String message) async {
    try {
      if (mounted) context.showLoading();
      await _downloadImageHelper.downloadImageFromFirebase(
        FirebaseStorage.instance.refFromURL(message),
        message,
      );
      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      debugPrint(e.toString());
    } finally {
      if (mounted) {
        context.hideLoading();
      }
    }
  }

  Align _buildLinkPreviewer(Map<String, dynamic> data, String message) {
    bool isNewSender = data['senderID'] == _auth.currentUser!.uid ? true : false;
    return Align(
      alignment: data['senderID'] == _auth.currentUser!.uid
          ? Alignment.centerLeft
          : Alignment.centerRight,
      child: Container(
        margin: isNewSender
            ? const EdgeInsets.fromLTRB(7, 7, 17, 7)
            : const EdgeInsets.fromLTRB(17, 7, 7, 7),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.all(Radius.circular(20.r)),
          color: data['senderID'] == _auth.currentUser!.uid
              ? const Color.fromARGB(255, 0, 107, 84)
              : const Color(0xff273443),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.all(Radius.circular(20.r)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              LinkPreviewWidget(
                message: message,
                onLinkPressed: (link) async {
                  await _launchURL(link);
                },
              ),
              SizedBox(height: 3.h),
              _messageDate(data),
            ],
          ),
        ),
      ),
    );
  }

  Container _messageDate(Map<String, dynamic> data) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.0.w, vertical: 10.h),
      child: Text(
        DateFormat("h:mm a", 'ar').format(data['timestamp'].toDate()),
        textAlign: TextAlign.right,
        style: context.textTheme.bodySmall?.copyWith(color: Colors.white, fontSize: 10.sp),
      ),
    );
  }

  void _showImageOptions() {
    if (chooseImageHelper != null) {
      chooseImageHelper?.showImageOptions();
    }
  }

  _sendMessage(message) async {
    await getIt.get<ChatRepository>().sendMessage(
      message: message,
      receiverID: widget.parameters.receivedUserID,
      productDetails: productDetailsModel.value,
    );
    await _chatService.sendPushMessage(
      widget.parameters.receivedMToken,
      token,
      message,
      getIt.get<UserHelper>().getUsername(),
      _auth.currentUser!.uid,
      getIt.get<UserHelper>().getImageUri(),
    );
  }

  bool _isSameDay(DateTime timestamp1, DateTime timestamp2) {
    return timestamp1.year == timestamp2.year &&
        timestamp1.month == timestamp2.month &&
        timestamp1.day == timestamp2.day;
  }

  Future<void> _launchURL(String myUrl) async {
    if (!myUrl.startsWith('http://') && !myUrl.startsWith('https://')) {
      myUrl = 'https://$myUrl';
    }
    final Uri url = Uri.parse(myUrl);
    if (!await launchUrl(url, mode: LaunchMode.inAppBrowserView)) {
      throw Exception('Could not launch $url');
    }
  }
}
