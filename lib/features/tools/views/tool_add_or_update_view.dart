import 'dart:io';

import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/extensions/iterable_extension.dart';
import 'package:building_materials/core/extensions/string_extension.dart';
import 'package:building_materials/core/theme/theme.dart';
import 'package:building_materials/core/utils/image/select_image_cubit/select_image_cubit.dart';
import 'package:building_materials/features/category/data/category_model.dart';
import 'package:building_materials/features/category/views/add_or_update_category_view.dart';
import 'package:building_materials/features/company/views/add_or_update_company_view.dart';
import 'package:building_materials/features/tools/cubit/tools_cubit.dart';
import 'package:building_materials/features/tools/data/tool_model.dart';
import 'package:building_materials/features/tools/views/widgets/add_type_buttons.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/constants/available_colors.dart';
import '../../../core/services/services_locator.dart';
import '../../../core/widgets/add_tool_images.dart';
import '../../../core/widgets/base_app_bar.dart';
import '../../../core/widgets/choose_company.dart';
import '../../../core/widgets/choose_currency.dart';
import '../../../core/widgets/choose_tool_category.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_toast.dart';
import '../../../core/widgets/simple_form_field.dart';
import '../../category/cubit/category_cubit.dart';
import '../../company/cubit/company_cubit.dart';
import '../../tools/data/sub_tool_model.dart';
import 'widgets/color_selector.dart';
import 'widgets/sub_tools_manager.dart';
import 'widgets/tool_bloc_listener.dart';

class AddOrUpdateToolView extends StatefulWidget {
  const AddOrUpdateToolView({super.key, required this.parameters});
  final AddOrUpdateToolViewParameters parameters;

  @override
  State<AddOrUpdateToolView> createState() => _AddOrUpdateToolViewState();
}

class _AddOrUpdateToolViewState extends State<AddOrUpdateToolView> {
  late ToolsCubit _toolsCubit;
  late SelectImageCubit _selectImageCubit;
  late ValueNotifier<CategoryModel> categoryTypeNotifier;
  late ValueNotifier<String> selectedCompanyName;
  final GlobalKey<FormState> _formKey = GlobalKey();
  late ValueNotifier<CurrencyTypeEnum> currencyTypeNotifier;
  late ValueNotifier<List<String>> selectedColorsNotifier;
  List<SubToolModel> _subTools = [];

  @override
  void initState() {
    super.initState();
    initSetup();
  }

  void initSetup() {
    _toolsCubit = BlocProvider.of<ToolsCubit>(context);
    categoryTypeNotifier = ValueNotifier(CategoryModel.empty());
    _selectImageCubit = BlocProvider.of<SelectImageCubit>(context);
    currencyTypeNotifier = ValueNotifier(CurrencyTypeEnum.sar);
    selectedCompanyName = ValueNotifier<String>(widget.parameters.tool?.companyName ?? '');
    selectedColorsNotifier = ValueNotifier<List<String>>(widget.parameters.tool?.colors ?? []);
    _toolsCubit.nameToolController = TextEditingController(text: widget.parameters.tool?.name);
    _toolsCubit.priceController = TextEditingController(
      text: widget.parameters.tool?.price.toString(),
    );
    _toolsCubit.costPriceController = TextEditingController(
      text: widget.parameters.tool?.costPrice?.toString(),
    );
    _toolsCubit.locationController = TextEditingController(text: widget.parameters.tool?.location);

    if (widget.parameters.tool != null && widget.parameters.imageUrl != null) {
      _selectImageCubit.selectedImages = widget.parameters.imageUrl!
          .map((toElement) => File(toElement))
          .toList();
      currencyTypeNotifier.value = widget.parameters.tool!.currencyType;
      categoryTypeNotifier.value = widget.parameters.tool!.category;
      selectedColorsNotifier.value = widget.parameters.tool!.colors ?? [];
      _subTools = widget.parameters.tool!.subTools?.map((st) => st.copyWith()).toList() ?? [];
    }

    context
        .read<CategoryCubit>()
        .getAllCategoriesWithoutFilter(); // Load all categories including subcategories
    context.read<CompanyCubit>().getAllCompanies();
  }

  @override
  void dispose() {
    categoryTypeNotifier.dispose();
    currencyTypeNotifier.dispose();
    selectedCompanyName.dispose();
    selectedColorsNotifier.dispose();
    _toolsCubit.priceController.dispose();
    _toolsCubit.costPriceController.dispose();
    _toolsCubit.locationController.dispose();
    _toolsCubit.nameToolController.dispose();
    super.dispose();
  }

  int selectedIndex = -1; // -1 means no selection

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: BaseAppBar(
        size: const Size.fromHeight(kToolbarHeight),
        title: BlocBuilder<ToolsCubit, ToolsState>(
          buildWhen: (previous, current) => current is OnChangeAddType,
          builder: (context, state) {
            final cubit = context.read<ToolsCubit>();

            String title = 'إضافة أداة';
            if (cubit.addType == AddTypeEnum.tool) {
              title = widget.parameters.tool != null ? 'تعديل أداة' : 'إضافة أداة';
            } else if (cubit.addType == AddTypeEnum.category) {
              title = widget.parameters.tool != null ? 'تعديل القسم' : 'إضافة قسم';
            } else if (cubit.addType == AddTypeEnum.company) {
              title = 'إضافة شركة';
            }
            return Text(title, style: context.textTheme.titleLarge);
          },
        ),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: defaultPadding.w, vertical: defaultPadding.h),
        child: SingleChildScrollView(
          child: Column(
            children: [
              const AddTypeButtons(),
              SizedBox(height: defaultPadding.h),
              BlocBuilder<ToolsCubit, ToolsState>(
                buildWhen: (previous, current) => current is OnChangeAddType,
                builder: (context, state) {
                  return _buildToolBody();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildToolBody() {
    final cubit = context.read<ToolsCubit>();
    if (cubit.addType == AddTypeEnum.category) {
      return const AddOrUpdateCategoryView();
    } else if (cubit.addType == AddTypeEnum.company) {
      return const AddOrUpdateCompanyView();
    }
    return ToolBlocListener(
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            children: [
              AddToolImages(
                maxWidth: context.width,
                listImages: widget.parameters.imageUrl?.map((images) => XFile(images)).toList(),
              ),
              // SelectImage(image: widget.tool?.image, titleImage: 'إضافة صورة الأداة'),
              SizedBox(height: defaultPadding.h),
              Row(
                spacing: 10.w,
                children: [
                  Expanded(
                    child: SimpleFormField(
                      hintText: 'أدخل اسم الأداة',
                      productController: _toolsCubit.nameToolController,
                      validator: (value) => _toolsCubit.validateNameTool(),
                      maxLength: 30,
                    ),
                  ),
                ],
              ),
              SizedBox(height: defaultPadding.h),
              SizedBox(
                height: 120.h,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  // mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    ChooseCompany(selectedCompanyName: selectedCompanyName),
                    SizedBox(height: defaultPadding.w * 1),
                    ChooseToolCategory(categoryTypeNotifier: categoryTypeNotifier),
                  ],
                ),
              ),
              SizedBox(height: defaultPadding.h),

              Row(
                spacing: 10.w,
                children: [
                  Expanded(
                    child: SimpleFormField(
                      hintText: 'أدخل سعر الأداة',
                      maxLength: 10,
                      productController: _toolsCubit.priceController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      validator: (value) => _toolsCubit.validatePriceTool(),
                    ),
                  ),
                  ChooseCurrency(currencyTypeNotifier: currencyTypeNotifier),
                ],
              ),
              SizedBox(height: defaultPadding.h),
              Row(
                spacing: 10.w,
                children: [
                  Expanded(
                    child: SimpleFormField(
                      hintText: 'أدخل سعر التكلفة',
                      maxLength: 10,
                      productController: _toolsCubit.costPriceController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      validator: (value) => _toolsCubit.validateCostPriceTool(),
                    ),
                  ),
                  ChooseCurrency(currencyTypeNotifier: currencyTypeNotifier),
                ],
              ),
              SimpleFormField(
                padding: const EdgeInsets.all(10),
                textInputAction: TextInputAction.done,
                hintText: 'ادخل وصف عن الأداة',
                productController: _toolsCubit.locationController,
                maxLines: 7,
                validator: (value) => _toolsCubit.validateLocationTool(),
              ),
              SizedBox(height: 10.h),
              ValueListenableBuilder<List<String>>(
                valueListenable: selectedColorsNotifier,
                builder: (context, selectedColors, child) {
                  // عند التعديل، نعرض جميع الألوان المتاحة
                  // عند الإضافة، نعرض جميع الألوان المتاحة أيضاً
                  const availableColors = AvailableColors.allColors;

                  return ColorSelector(
                    colors: availableColors,
                    selectedColors: selectedColors,
                    onColorsChanged: (colors) {
                      selectedColorsNotifier.value = colors;
                    },
                  );
                },
              ),
              SizedBox(height: 10.h),
              SubToolsManager(
                initialSubTools: _subTools,
                onSubToolsChanged: (subTools) {
                  setState(() {
                    _subTools = subTools;
                  });
                },
              ),
              SizedBox(height: defaultPadding.h * 2),
              CustomButton(
                onPressed: _validateThenAddOrUpdate,
                label: widget.parameters.tool != null ? 'حفظ' : 'إضافة',
              ),

              SizedBox(height: defaultPadding.h),
            ],
          ),
        ),
      ),
    );
  }

  void _validateThenAddOrUpdate() {
    if (categoryTypeNotifier.value.id.isEmptyOrNull) {
      CustomToast.showErrorToast('من فضلك قم بختيار القسم');
    } else if (_selectImageCubit.selectedImages.isEmptyOrNull == true) {
      CustomToast.showErrorToast('اضف صورة الأداة');
    } else if (_formKey.currentState!.validate()) {
      widget.parameters.tool != null ? _updateTool() : _addTool();
    }
  }

  void _addTool() {
    final newFashion = ToolModel(
      timestamp: DateTime.now(),
      category: categoryTypeNotifier.value,
      currencyType: currencyTypeNotifier.value,
      name: _toolsCubit.nameToolController.text,
      price: double.parse(_toolsCubit.priceController.text),
      costPrice: _toolsCubit.costPriceController.text.isNotEmpty
          ? double.parse(_toolsCubit.costPriceController.text)
          : null,
      images: _selectImageCubit.selectedImages.map((toElement) => toElement.path).toList(),
      location: _toolsCubit.locationController.text,
      ownerId: getIt.get<FirebaseAuth>().currentUser?.uid ?? '',
      companyName: selectedCompanyName.value,
      subTools: _subTools.isEmpty ? null : _subTools,
      colors: selectedColorsNotifier.value.isEmpty ? null : selectedColorsNotifier.value,
    );

    _toolsCubit.addTool(newFashion);
  }

  void _updateTool() {
    final newFashion = ToolModel(
      id: widget.parameters.tool?.id,
      timestamp: widget.parameters.tool!.timestamp,
      category: categoryTypeNotifier.value,
      currencyType: currencyTypeNotifier.value,
      name: _toolsCubit.nameToolController.text,
      images: _selectImageCubit.selectedImages.map((toElement) => toElement.path).toList(),
      location: _toolsCubit.locationController.text,
      price: double.parse(_toolsCubit.priceController.text),
      costPrice: _toolsCubit.costPriceController.text.isNotEmpty
          ? double.parse(_toolsCubit.costPriceController.text)
          : null,
      ownerId: getIt.get<FirebaseAuth>().currentUser?.uid ?? '',
      companyName: selectedCompanyName.value,
      subTools: _subTools.isEmpty ? null : _subTools,
      colors: selectedColorsNotifier.value.isEmpty ? null : selectedColorsNotifier.value,
    );

    _toolsCubit.updateTool(newFashion, widget.parameters.tool?.images);
  }
}

class AddOrUpdateToolViewParameters {
  final ToolModel? tool;
  final List<String>? imageUrl;

  AddOrUpdateToolViewParameters({required this.tool, required this.imageUrl});
}
