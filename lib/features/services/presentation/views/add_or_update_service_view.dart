import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/helpers/helper_user.dart';
import 'package:building_materials/core/services/services_locator.dart';
import 'package:building_materials/core/widgets/base_app_bar.dart';
import 'package:building_materials/core/widgets/custom_toast.dart';
import 'package:building_materials/features/services/data/models/service_model.dart';
import 'package:building_materials/features/services/presentation/bloc/service_images_cubit.dart';
import 'package:building_materials/features/services/presentation/bloc/services_cubit.dart';
import 'package:building_materials/features/services/presentation/views/widgets/service_bloc_listener.dart';
import 'package:building_materials/features/services/presentation/views/widgets/service_form.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AddOrUpdateServiceView extends StatefulWidget {
  const AddOrUpdateServiceView({super.key, this.service});
  final ServiceModel? service;

  @override
  State<AddOrUpdateServiceView> createState() => _AddOrUpdateServiceViewState();
}

class _AddOrUpdateServiceViewState extends State<AddOrUpdateServiceView> {
  late ServicesCubit _servicesCubit;
  late ServiceImagesCubit _imagesCubit;
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _servicesCubit = context.read<ServicesCubit>();
    _imagesCubit = context.read<ServiceImagesCubit>();
    _servicesCubit.initCreateControllers(service: widget.service);
    if (widget.service != null && widget.service!.images.isNotEmpty) {
      _imagesCubit.seedFromService(widget.service!);
    }
  }

  @override
  void dispose() {
    _servicesCubit.titleController.dispose();
    _servicesCubit.descriptionController.dispose();
    _servicesCubit.phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: BaseAppBar(
        size: Size.fromHeight(kToolbarHeight.h),
        centerTitle: true,
        title: Text(
          widget.service != null ? 'تعديل خدمة' : 'إنشاء خدمة جديدة',
          style: context.textTheme.titleLarge,
        ),
      ),
      body: SafeArea(
        child: ServiceBlocListener(
          child: Form(
            key: _formKey,
            child: ServiceForm(
              imagesCubit: _imagesCubit,
              servicesCubit: _servicesCubit,
              onSubmit: _validateThenSubmit,
              isEditing: widget.service != null,
            ),
          ),
        ),
      ),
    );
  }

  void _validateThenSubmit() {
    if (!_imagesCubit.hasAtLeastOne) {
      CustomToast.showErrorToast('يرجى رفع صورة واحدة على الأقل');
      return;
    }

    final phoneError = _servicesCubit.validatePhone();
    if (phoneError != null) {
      CustomToast.showErrorToast(phoneError);
      return;
    }

    if (_formKey.currentState?.validate() != true) return;

    final uid = getIt.get<FirebaseAuth>().currentUser?.uid ?? '';
    final model = ServiceModel(
      id: widget.service?.id,
      userId: uid,
      username: getIt.get<UserHelper>().getUsername(),
      userImage: getIt.get<UserHelper>().getImageUri(),
      title: _servicesCubit.titleController.text.trim(),
      description: _servicesCubit.descriptionController.text.trim(),
      images: _imagesCubit.resolveImagePathsForSubmit(),
      phoneNumber: _servicesCubit.phoneController.text.trim(),
      workType: _servicesCubit.workTypeNotifier.value,
      createdAt: widget.service?.createdAt ?? DateTime.now(),
      updatedAt: DateTime.now(),
      isActive: widget.service?.isActive ?? true,
    );

    if (widget.service == null) {
      _servicesCubit.addService(model);
    } else {
      _servicesCubit.updateService(model, widget.service!.images);
    }
  }
}

