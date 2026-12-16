import 'dart:io';

import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/utils/image/select_image_cubit/select_image_cubit.dart';
import 'package:building_materials/features/company/cubit/company_cubit.dart';
import 'package:building_materials/features/company/data/company_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:uuid/uuid.dart';

import '../../../core/theme/theme.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_toast.dart';
import '../../../core/widgets/select_image.dart';
import '../../../core/widgets/simple_form_field.dart';

class AddOrUpdateCompanyView extends StatefulWidget {
  const AddOrUpdateCompanyView({super.key, this.company});
  final CompanyModel? company;

  @override
  State<AddOrUpdateCompanyView> createState() => _AddOrUpdateCompanyViewState();
}

class _AddOrUpdateCompanyViewState extends State<AddOrUpdateCompanyView> {
  late CompanyCubit _companyCubit;
  late SelectImageCubit _selectImageCubit;
  final GlobalKey<FormState> _formKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    initSetup();
  }

  void initSetup() {
    _companyCubit = BlocProvider.of<CompanyCubit>(context);
    _selectImageCubit = BlocProvider.of<SelectImageCubit>(context);
    _companyCubit.nameCompanyController = TextEditingController(text: widget.company?.name);
    if (widget.company != null) {
      _selectImageCubit.file = File(widget.company!.image);
    }
  }

  @override
  void dispose() {
    _companyCubit.nameCompanyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<CompanyCubit, CompanyState>(
      listenWhen: (previous, current) =>
          current is AddCompanyLoadingState ||
          current is AddCompanySuccessState ||
          current is AddCompanyErrorState ||
          current is UpdateCompanyLoadingState ||
          current is UpdateCompanySuccessState ||
          current is UpdateCompanyErrorState,
      listener: (context, state) {
        if (state is AddCompanyLoadingState || state is UpdateCompanyLoadingState) {
          context.showLoading();
        } else if (state is AddCompanySuccessState || state is UpdateCompanySuccessState) {
          context.hideLoading();
          CustomToast.showDefaultToast(
            widget.company != null ? 'تم تحديث الشركة بنجاح' : 'تم إضافة الشركة بنجاح',
          );
          if (state is AddCompanySuccessState) {
            _companyCubit.nameCompanyController.clear();
            _selectImageCubit.clearImage();
          }
        } else if (state is AddCompanyErrorState || state is UpdateCompanyErrorState) {
          context.hideLoading();
          final errorState = state as dynamic;
          CustomToast.showErrorToast(errorState.error);
        }
      },
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            SelectImage(image: widget.company?.image, titleImage: 'إضافة صورة الشركة'),
            SizedBox(height: defaultPadding.h),
            SimpleFormField(
              hintText: 'أدخل اسم الشركة',
              productController: _companyCubit.nameCompanyController,
              validator: (value) => _companyCubit.validateNameCompany(),
              maxLength: 30,
            ),
            SizedBox(height: defaultPadding.h * 2),
            CustomButton(
              onPressed: () => _validateThenAddOrUpdate(),
              label: widget.company != null ? 'حفظ' : 'إضافة',
            ),
            SizedBox(height: defaultPadding.h),
          ],
        ),
      ),
    );
  }

  void _validateThenAddOrUpdate() {
    if (_selectImageCubit.file == null) {
      CustomToast.showErrorToast('اضف صورة الشركة');
    } else if (_formKey.currentState!.validate()) {
      if (widget.company != null) {
        _updateCompany();
      } else {
        _addCompany();
      }
    }
  }

  void _addCompany() {
    var uuid = const Uuid();
    final ownerId = _companyCubit.auth.currentUser?.uid ?? '';
    CompanyModel newCompany = CompanyModel(
      id: uuid.v1(),
      name: _companyCubit.nameCompanyController.text,
      image: _selectImageCubit.file?.path ?? '',
      ownerId: ownerId,
    );
    _companyCubit.addCompany(newCompany);
  }

  void _updateCompany() {
    final newCompany = CompanyModel(
      id: widget.company?.id ?? '',
      name: _companyCubit.nameCompanyController.text,
      image: _selectImageCubit.file?.path ?? '',
      ownerId: widget.company?.ownerId ?? '',
    );
    _companyCubit.updateCompany(
      newCompany,
      widget.company?.image,
      oldCompanyName: widget.company?.name,
    );
  }
}
