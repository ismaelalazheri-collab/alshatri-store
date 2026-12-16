import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/router/routes_constants.dart';
import 'package:building_materials/core/utils/is_user_registered.dart';
import 'package:building_materials/features/services/presentation/bloc/services_cubit.dart';
import 'package:building_materials/features/services/presentation/views/widgets/fetch_services.dart';
import 'package:building_materials/features/services/presentation/views/widgets/services_filters.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/widgets/back_icon_button.dart';

class ServicesView extends StatefulWidget {
  const ServicesView({super.key});

  @override
  State<ServicesView> createState() => _ServicesViewState();
}

class _ServicesViewState extends State<ServicesView> {
  late ServicesCubit _servicesCubit;

  @override
  void initState() {
    super.initState();
    _servicesCubit = context.read<ServicesCubit>();
    _servicesCubit.initSearchController();
  }

  @override
  void dispose() {
    _servicesCubit.searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: _AddServiceFab(),
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) => _buildHeader(context),
        body: const FetchServices(),
      ),
    );
  }

  List<Widget> _buildHeader(BuildContext context) {
    return [
      SliverAppBar(
        title: Text('الخدمات', style: context.textTheme.titleLarge),
        titleSpacing: 0,
        centerTitle: true,
        pinned: true,
        leading: CustomBackIconButton(onPressed: () => Navigator.of(context).pop()),
        floating: false,
        snap: false,
        elevation: 0,
        backgroundColor: context.themeData.scaffoldBackgroundColor,
      ),
      SliverPadding(padding: EdgeInsets.only(top: 10.h)),
      SliverToBoxAdapter(child: _ServicesAppBar(servicesCubit: _servicesCubit)),
      SliverPadding(padding: EdgeInsets.only(top: 10.h)),

      SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 15.w),
          child: const ServicesFilters(),
        ),
      ),
    ];
  }
}

class _ServicesAppBar extends StatelessWidget {
  const _ServicesAppBar({required this.servicesCubit});
  final ServicesCubit servicesCubit;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(height: 10.h),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 15.w),
          child: TextField(
            controller: servicesCubit.searchController,
            textInputAction: TextInputAction.search,
            onSubmitted: (_) => servicesCubit.setState(),
            decoration: InputDecoration(
              hintText: 'ابحث عن خدمة...',
              isDense: true,
              filled: true,
              fillColor: context.themeData.cardColor,
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: BorderSide(
                  color: context.customColors!.blackAndWhite!.withValues(alpha: 0.1),
                  width: 1,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: BorderSide(color: context.themeData.primaryColor, width: 1.5),
              ),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r)),
            ),
          ),
        ),
      ],
    );
  }
}

class _AddServiceFab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return FloatingActionButton.extended(
      onPressed: () {
        IsUserRegistered(
          context: context,
          onTap: () => Navigator.of(context).pushNamed(AppRoutesConstants.addOrUpdateServiceView),
        );
      },
      backgroundColor: context.themeData.primaryColor,
      label: const Text('إضافة خدمة جديدة'),
    );
  }
}
