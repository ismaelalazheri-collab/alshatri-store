import 'dart:io';

import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/utils/image/select_image_cubit/select_image_cubit.dart';
import 'package:building_materials/features/category/cubit/category_cubit.dart';
import 'package:building_materials/features/category/data/category_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:uuid/uuid.dart';

import '../../../core/networking/type_response.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/box_decoration.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_toast.dart';
import '../../../core/widgets/select_image.dart';
import '../../../core/widgets/simple_form_field.dart';

class AddOrUpdateCategoryView extends StatefulWidget {
  const AddOrUpdateCategoryView({super.key, this.tool});
  final CategoryModel? tool;
  @override
  State<AddOrUpdateCategoryView> createState() => _AddOrUpdateCategoryViewState();
}

class _AddOrUpdateCategoryViewState extends State<AddOrUpdateCategoryView> {
  late CategoryCubit _categoryCubit;
  late SelectImageCubit _selectImageCubit;
  final GlobalKey<FormState> _formKey = GlobalKey();
  CategoryModel? _selectedParentCategory;
  List<CategoryModel> _mainCategories = [];

  @override
  void initState() {
    super.initState();
    initSetup();
  }

  void initSetup() {
    _categoryCubit = BlocProvider.of<CategoryCubit>(context);
    _selectImageCubit = BlocProvider.of<SelectImageCubit>(context);
    _categoryCubit.nameCategoryController = TextEditingController(text: widget.tool?.name);
    if (widget.tool != null) {
      // Network URLs must not be wrapped in File — SelectImage shows them via [image] when [file] is null.
      final existing = widget.tool!.image;
      if (existing.isNotEmpty && !existing.startsWith('https')) {
        _selectImageCubit.file = File(existing);
      }
      // Load parent category if exists
      if (widget.tool!.parentCategoryId != null && widget.tool!.parentCategoryId!.isNotEmpty) {
        _loadParentCategory();
      }
    }
    // Load main categories for dropdown
    _loadMainCategories();
  }

  Future<void> _loadParentCategory() async {
    if (widget.tool?.parentCategoryId != null) {
      final parentCategory = await _categoryCubit.getCategoryById(widget.tool!.parentCategoryId!);
      if (parentCategory != null) {
        setState(() {
          _selectedParentCategory = parentCategory;
        });
      }
    }
  }

  Future<void> _loadMainCategories() async {
    final response = await _categoryCubit.categoryRepository.getAllCategory();
    if (response is Success) {
      setState(() {
        _mainCategories = response.success ?? [];
        // Remove current category from list if updating
        if (widget.tool != null) {
          _mainCategories.removeWhere((cat) => cat.id == widget.tool!.id);
        }
      });
    }
  }

  @override
  void dispose() {
    _categoryCubit.nameCategoryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<CategoryCubit, CategoryState>(
      listenWhen: (previous, current) =>
          current is AddCategoryLoadingState ||
          current is AddCategorySuccessState ||
          current is AddCategoryErrorState ||
          current is UpdateCategoryLoadingState ||
          current is UpdateCategorySuccessState ||
          current is UpdateCategoryErrorState,
      listener: (context, state) {
        if (state is AddCategoryLoadingState || state is UpdateCategoryLoadingState) {
          context.showLoading();
        } else if (state is AddCategorySuccessState) {
          context.hideLoading();
          CustomToast.showDefaultToast('تم إضافة القسم بنجاح');
          _categoryCubit.nameCategoryController.clear();
          _selectImageCubit.clearImage();
        } else if (state is UpdateCategorySuccessState) {
          context.hideLoading();
          CustomToast.showDefaultToast('تم تحديث القسم بنجاح');
        } else if (state is AddCategoryErrorState || state is UpdateCategoryErrorState) {
          context.hideLoading();
          final errorState = state as dynamic;
          CustomToast.showErrorToast(errorState.error);
        }
      },
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            SelectImage(image: widget.tool?.image, titleImage: 'إضافة صورة القسم'),
            SizedBox(height: defaultPadding.h),

            SimpleFormField(
              hintText: 'أدخل اسم القسم',
              productController: _categoryCubit.nameCategoryController,
              validator: (value) => _categoryCubit.validateNameCategory(),
              maxLength: 30,
            ),
            SizedBox(height: defaultPadding.h),

            // Parent Category Dropdown
            _buildParentCategoryDropdown(),

            SizedBox(height: defaultPadding.h * 2),
            CustomButton(
              onPressed: () => _validateThenAddOrUpdate(),
              label: widget.tool != null ? 'حفظ' : 'إضافة',
            ),
            SizedBox(height: defaultPadding.h),
          ],
        ),
      ),
    );
  }

  void _validateThenAddOrUpdate() {
    final hasImage =
        _selectImageCubit.file != null ||
        (widget.tool != null && widget.tool!.image.isNotEmpty);
    if (!hasImage) {
      CustomToast.showErrorToast('اضف صورة القسم');
    } else if (_formKey.currentState!.validate()) {
      if (widget.tool != null) {
        _updateCategory();
      } else {
        _addCategory();
      }
    }
  }

  Widget _buildParentCategoryDropdown() {
    return Container(
      height: 50.h,
      decoration: BoxDecoration(
        color: context.customColors?.formColor,
        border: AppBorder.border(context),
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: DropdownButton<CategoryModel?>(
        value: _selectedParentCategory,
        hint: Text('اختر القسم الرئيسي (اختياري)', style: context.textTheme.bodyMedium),
        borderRadius: BorderRadius.circular(8.r),
        underline: const SizedBox.shrink(),
        isExpanded: true,
        padding: EdgeInsets.symmetric(horizontal: 15.w),
        dropdownColor: context.customColors?.backgroundTextField,
        icon: const Icon(Icons.keyboard_arrow_down, size: 20),
        items: [
          // Option to make it a main category (no parent)
          DropdownMenuItem<CategoryModel?>(
            value: null,
            child: Text(
              'قسم رئيسي (بدون قسم رئيسي)',
              style: context.textTheme.bodyMedium?.copyWith(fontSize: 13.sp),
            ),
          ),
          // Main categories options
          ..._mainCategories.map<DropdownMenuItem<CategoryModel?>>((CategoryModel category) {
            return DropdownMenuItem<CategoryModel?>(
              value: category,
              child: Text(
                category.name,
                style: context.textTheme.bodyMedium?.copyWith(fontSize: 13.sp),
                overflow: TextOverflow.ellipsis,
              ),
            );
          }),
        ],
        onChanged: (CategoryModel? newValue) {
          setState(() {
            _selectedParentCategory = newValue;
          });
        },
      ),
    );
  }

  void _addCategory() {
    var uuid = const Uuid();
    final ownerId = _categoryCubit.auth.currentUser?.uid ?? '';

    CategoryModel newCategory = CategoryModel(
      id: uuid.v1(),
      name: _categoryCubit.nameCategoryController.text,
      image: _selectImageCubit.file?.path ?? '',
      parentCategoryId: _selectedParentCategory?.id,
      ownerId: ownerId,
    );
    _categoryCubit.addCategory(newCategory);
  }

  void _updateCategory() {
    final newCategory = CategoryModel(
      id: widget.tool?.id ?? '',
      name: _categoryCubit.nameCategoryController.text,
      image: _selectImageCubit.file?.path ?? widget.tool?.image ?? '',
      parentCategoryId: _selectedParentCategory?.id,
      ownerId: widget.tool?.ownerId ?? '',
    );

    _categoryCubit.updateCategory(
      newCategory,
      widget.tool?.image,
      oldCategoryName: widget.tool?.name,
    );
  }
}
