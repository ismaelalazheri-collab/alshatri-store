import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:building_materials/core/constants/error_messages_constants.dart';
import 'package:building_materials/core/extensions/context_extension.dart';

import '../constants/app_icons.dart';
import '../networking/firebase_collections.dart';
import '../networking/network_info.dart';
import '../services/launch_uri.dart';
import '../services/services_locator.dart';
import '../theme/theme.dart';
import 'cache_image.dart';
import 'custom_toast.dart';
import 'icon_button_gradient.dart';
import 'shimmer.dart';

class OwnerDetails extends StatefulWidget {
  const OwnerDetails({
    super.key,
    required this.ownerId,
    this.customOwnerWidget,
    this.customImage,
    this.onLoading,
  });
  final String ownerId;
  final Widget Function(OwnerModel owner)? customOwnerWidget;
  final Widget Function(OwnerModel owner)? customImage;
  final Widget? onLoading;
  @override
  State<OwnerDetails> createState() => _OwnerDetailsState();
}

class _OwnerDetailsState extends State<OwnerDetails> {
  OwnerModel? owner;
  bool shouldGetOwnerData = true;
  Future<OwnerModel> getOwnerDetails() async {
    await Future.delayed(const Duration(seconds: 1));
    final fireStore = getIt.get<FirebaseFirestore>();

    try {
      final owner = await fireStore.collection(FirebaseCollections.users).doc(widget.ownerId).get();
      if (!owner.exists) {
        if (owner.data()?.isEmpty == true) throw 'owner not found';
      }
      return OwnerModel.fromMap(owner.data()!, owner.id);
    } catch (e) {
      if (await getIt.get<NetworkInfo>().isConnected == false) {
        throw ErrorMessages.noInternetError;
      }
      rethrow;
    }
  }

  @override
  void didUpdateWidget(covariant OwnerDetails oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (owner != null && oldWidget.ownerId == owner?.id) {
      shouldGetOwnerData = false;
    } else {
      shouldGetOwnerData = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    return shouldGetOwnerData
        ? FutureBuilder(
            future: getOwnerDetails(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return widget.onLoading ?? _loadingOwnerDetails(context);
              } else if (snapshot.hasError) {
                return Text(snapshot.error.toString());
              } else if (snapshot.hasData) {
                owner = snapshot.data!;
                return widget.customOwnerWidget != null
                    ? widget.customOwnerWidget!(owner!)
                    : _ownerDetails(context, owner!);
              }
              return const SizedBox.shrink();
            },
          )
        : _ownerDetails(context, owner!);
  }

  Row _ownerDetails(BuildContext context, OwnerModel owner) {
    return Row(
      children: [
        widget.customImage != null
            ? widget.customImage!(owner)
            : SizedBox(
                height: 60.h,
                width: 60.w,
                child: AspectRatio(
                  aspectRatio: 16 / 10,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12.r),
                    child: CacheImageWidget(
                      url: owner.profileImage,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
        SizedBox(width: defaultPadding.w),
        Expanded(
          child: Column(
            spacing: 5.h,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(owner.name, style: context.textTheme.titleMedium),
              Text(owner.phoneNumber, style: context.textTheme.bodySmall),
            ],
          ),
        ),
        Flexible(flex: 0, child: IconButtonContacts(phoneNumber: owner.phoneNumber)),
      ],
    );
  }

  Row _loadingOwnerDetails(BuildContext context) {
    Color? backgroundColor = context.isDark ? context.customColors?.formColor : null;

    final loadingCircle = CustomShimmer(
      height: 35.h,
      width: 35.w,
      isCircle: true,
      backgroundColor: backgroundColor,
    );
    return Row(
      children: [
        SizedBox(
          height: 60.h,
          width: 60.w,
          child: AspectRatio(
            aspectRatio: 16 / 10,
            child: CustomShimmer(
              height: double.infinity,
              width: double.infinity,
              backgroundColor: backgroundColor,
            ),
          ),
        ),
        SizedBox(width: defaultPadding.w),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 10.h,
          children: [
            CustomShimmer(
              height: 10.h,
              width: 150.w,
              backgroundColor: backgroundColor,
            ),
            CustomShimmer(
              height: 10.h,
              width: 100.w,
              backgroundColor: backgroundColor,
            ),
          ],
        ),
        const Spacer(),
        Row(children: [loadingCircle, SizedBox(width: defaultPadding.w), loadingCircle]),
      ],
    );
  }
}

class OwnerModel {
  final String name;
  final String email;
  final String phoneNumber;
  final String profileImage;
  final String id;
  OwnerModel({
    required this.name,
    required this.id,
    required this.email,
    required this.phoneNumber,
    required this.profileImage,
  });

  factory OwnerModel.fromMap(Map<String, dynamic> map, String id) {
    return OwnerModel(
      id: id,
      name: map['name'] as String,
      email: map['email'] ?? '',
      phoneNumber: map['phoneNumber'] ?? '',
      profileImage: map['profileImage'] ?? '',
    );
  }
}

class IconButtonContacts extends StatelessWidget {
  const IconButtonContacts({
    super.key,
    required this.phoneNumber,
    this.backgroundColor,
    this.size,
  });
  final String phoneNumber;
  final Size? size;

  final Color? backgroundColor;
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButtonGradient(
          size: size,
          enableLinearGradient: false,
          backgroundColor: backgroundColor ?? context.customColors!.formColor,
          iconColor: context.customColors?.primaryColor,
          icon: AppIcons.callFill,
          onTap: () {
            if (phoneNumber.length < 3) {
              CustomToast.showErrorToast('المالك لم يقم بإضافة رقم هاتفه');
            } else {
              LaunchUri().makePhoneCall(phoneNumber.toString());
            }
          },
        ),
        SizedBox(width: 10.w),
        IconButtonGradient(
          size: size,
          enableLinearGradient: false,
          backgroundColor: backgroundColor ?? context.customColors!.formColor,
          iconColor: context.customColors?.primaryColor,
          icon: AppIcons.messageSMSFill,
          onTap: () {
            if (phoneNumber.length < 3) {
              CustomToast.showErrorToast('المالك لم يقم بإضافة رقم هاتفه');
            } else {
              LaunchUri().sendSMS(phoneNumber.toString());
            }
          },
        ),
      ],
    );
  }
}
