import 'dart:developer';

import 'package:building_materials/core/constants/app_icons.dart';
import 'package:building_materials/core/theme/theme.dart';
import 'package:building_materials/core/widgets/not_found_data.dart';
import 'package:building_materials/features/services/data/models/service_model.dart';
import 'package:building_materials/features/services/presentation/bloc/services_cubit.dart';
import 'package:building_materials/features/services/presentation/views/widgets/service_card.dart';
import 'package:firebase_ui_firestore/firebase_ui_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/theme/app_colors.dart';

class FetchServices extends StatelessWidget {
  const FetchServices({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ServicesCubit, ServicesState>(
      buildWhen: (previous, current) => current is OnServicesFilterChanged,
      builder: (context, state) {
        final cubit = context.read<ServicesCubit>();

        return FirestoreListView<ServiceModel>(
          padding: EdgeInsets.only(top: defaultPadding.h, bottom: defaultPadding.h),
          pageSize: 20,
          query: cubit.getAllServices(),
          emptyBuilder: (context) => NotFoundData(
            error: 'لا يوجد خدمات',
            description: 'أنشئ خدمة جديدة لعرض أعمالك ووسائل التواصل مع العملاء.',
            descriptionPadding: EdgeInsets.symmetric(horizontal: defaultPadding.w),
            customIcon: Icon(AppIcons.noData, color: AppColors.kPrimaryColor, size: 100.w),
          ),
          // _servicesEmptyMessage(context),
          errorBuilder: (context, error, stackTrace) {
            log(error.toString());
            return NotFoundData(error: error.toString());
          },
          itemBuilder: (context, snapshot) {
            final service = snapshot.data();

            return ServiceCard(service: service);
          },
        );
      },
    );
  }
}
