import 'package:building_materials/core/extensions/iterable_extension.dart';
import 'package:building_materials/core/extensions/string_extension.dart';
import 'package:building_materials/core/helpers/helper_user.dart';
import 'package:building_materials/core/utils/search_keywords_builder.dart';
import 'package:building_materials/features/category/data/category_model.dart';
import 'package:building_materials/features/tools/data/tool_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/networking/type_response.dart';
import '../../../core/shared/validate.dart';
import '../data/tool_repository.dart';

part 'tools_state.dart';

enum SortToolTypes {
  defaultType(title: 'الافتراضي'),
  alphabetically(title: 'ترتيب أبجدي'),
  price(title: 'حسب السعر'),
  recentlyAdded(title: 'المضاف مؤخراً');

  final String title;

  const SortToolTypes({required this.title});
}

enum AddTypeEnum { tool, category, company }

class ToolsCubit extends Cubit<ToolsState> {
  ToolsCubit({required this.auth, required this.toolRepository, required this.userHelper})
    : super(ToolsInitial());

  final FirebaseAuth auth;
  List<ToolModel> tools = [];
  List<ToolModel> bestSellerTools = [];
  final UserHelper userHelper;
  final BaseToolRepository toolRepository;

  SortToolTypes sortToolsBy = SortToolTypes.defaultType;
  CategoryModel toolCategory = CategoryModel.empty();
  AddTypeEnum addType = AddTypeEnum.tool;
  late TextEditingController nameToolController;
  late TextEditingController locationController;
  late TextEditingController priceController;
  late TextEditingController costPriceController;

  void addTool(ToolModel tool) async {
    emit(AddToolLoadingState());
    final response = await toolRepository.addTool(tool);
    if (response is Success) {
      emit(AddToolSuccessState());
    } else {
      emit(AddToolErrorState(error: response.failure.validate()));
    }
  }

  Query<Map<String, dynamic>> getAllTools({
    bool allTools = false,
    String? categoryName,
    List<String>? categoryNames,
    String? companyName,
  }) {
    final List<String>? effectiveNames;
    if (allTools) {
      if (categoryNames != null && categoryNames.isNotEmpty) {
        effectiveNames = categoryNames;
      } else if (categoryName != null && categoryName.isNotEmpty) {
        effectiveNames = [categoryName];
      } else {
        effectiveNames = null;
      }
    } else {
      effectiveNames = toolCategory.name.isNotEmpty ? [toolCategory.name] : null;
    }
    return toolRepository.getAllTools(
      ownerId: auth.currentUser?.uid ?? '',
      categoryNames: effectiveNames,
      companyName: companyName,
      sortToolBy: sortToolsBy,
    );
  }

  Future<Response<String, List<ToolModel>>> fetchToolsByCategoryNames(List<String> categoryNames) {
    return toolRepository.fetchToolsByCategoryNames(categoryNames);
  }

  void updateTool(ToolModel tool, List<String>? oldImages) async {
    emit(UpdateToolLoadingState());
    final response = await toolRepository.updateTool(tool: tool, oldImages: oldImages);
    if (response is Success) {
      emit(UpdateToolSuccessState());
    } else {
      emit(UpdateToolErrorState(error: response.failure.validate()));
    }
  }

  Stream<List<ToolModel>> getToolsWithLimit({bool bestSeller = false}) {
    return toolRepository.getToolsWithLimit(
      limit: 6,
      userAccountTypes: userHelper.getAccountType(),
      userId: auth.currentUser?.uid ?? '',
      bestSeller: bestSeller,
    );
  }

  Future<void> updateToolOrder({required String toolId, required int order}) async {
    emit(UpdateToolOrderLoadingState(toolId: toolId));
    final response = await toolRepository.updateToolOrder(toolId: toolId, order: order);
    if (response is Success) {
      // Update the tool in the local list
      final toolIndex = tools.indexWhere((tool) => tool.id == toolId);
      if (toolIndex != -1) {
        tools[toolIndex] = tools[toolIndex].copyWith(order: order);
        // Sort tools by order
        tools.sort((a, b) => a.order.compareTo(b.order));
        emit(OnChangeFilter());
      }
      emit(UpdateToolOrderSuccessState(toolId: toolId));
    } else {
      emit(UpdateToolOrderErrorState(error: response.failure.validate()));
    }
  }

  Future<List<ToolModel>> searchToolsByName(String name) async {
    final query = SearchKeywordsBuilder.normalizeQuery(name);
    if (query.isEmpty) return tools;

    if (!tools.isEmptyOrNull) {
      final responseLocally = tools.where((tool) {
        // مطابقة عبر keywords (تحوي الاسم الكامل المُطبَّع وكل كلمة منه)،
        // مع fallback على contains على الاسم لأي عنصر لم تُولَّد له keywords بعد.
        final keywordsMatch = tool.keywords.any((k) => k.contains(query));
        if (keywordsMatch) return true;
        return tool.name.toLowerCase().contains(query);
      }).toList();
      if (!responseLocally.isEmptyOrNull) return responseLocally;
    }
    Response<String, List<ToolModel>>? response = await toolRepository.searchToolsByName(name);

    if (response is Success) {
      return response.success ?? [];
    } else {
      return [];
    }
  }

  /// تشغيل دالة الهجرة لمرّة واحدة لإضافة حقل `keywords` لكل المستندات
  /// الموجودة مسبقاً في مجموعة `buildingTools`.
  ///
  /// [force] = true يُجبر إعادة بناء الـ keywords حتى للمستندات التي تملكه.
  /// تُعيد عدد المستندات التي تم تحديثها.
  Future<Response<String, int>> migrateToolsKeywords({bool force = false}) {
    return toolRepository.migrateToolsKeywords(force: force);
  }

  void deleteTool({required List<String> toolImage, required String toolId}) async {
    emit(DeleteToolLoadingState());
    final response = await toolRepository.deleteTool(toolImage: toolImage, toolId: toolId);
    if (response is Success) {
      emit(DeleteToolSuccessState());
    } else {
      emit(DeleteToolErrorState(error: response.failure.validate()));
    }
  }

  void changeFilter(SortToolTypes value) {
    sortToolsBy = value;
    emit(OnChangeFilter());
  }

  void changeAddType(AddTypeEnum value) {
    addType = value;
    emit(OnChangeAddType());
  }

  void changeCategoryType(CategoryModel value) {
    toolCategory = value;
  }

  void updateToolBestSeller({required String toolId, required int bestSeller}) async {
    emit(UpdateBestSellerLoadingState(toolId: toolId));
    final response = await toolRepository.updateToolBestSeller(
      toolId: toolId,
      bestSeller: bestSeller,
    );
    if (response is Success) {
      emit(UpdateBestSellerSuccessState());
    } else {
      emit(UpdateBestSellerErrorState(error: response.failure.validate()));
    }
  }

  String? validateNameTool() {
    return InputValidation.validationTextField(
      controller: nameToolController,
      error: 'يجب إدخال اسم الأداة.',
      lengthMinError: 'يجب إدخال ٣ أحرف كحد أدنى.',
      lengthMaxError: "يجب إدخال ٣٠ حرف كحد أقصى.",
      main: 3,
      max: 30,
    );
  }

  String? validateLocationTool() {
    return InputValidation.validationTextField(
      controller: locationController,
      error: 'يجب إدخال موقع الأداة.',
      lengthMinError: 'يجب إدخال ٣ أحرف كحد أدنى.',
      lengthMaxError: "يجب إدخال ٢٠٠٠ حرف كحد أقصى.",
      main: 3,
      max: 2000,
    );
  }

  String? validatePriceTool() {
    if (!priceController.text.isEmptyOrNull) {
      final priceValue = double.tryParse(priceController.text);
      if (priceValue == null) {
        return 'يرجى إدخال سعر صحيح.';
      }
      if (priceValue < 0.01) {
        return 'الحد الأدنى للسعر هو 0.01.';
      }
    }

    return InputValidation.validationTextField(
      controller: priceController,
      error: 'يجب إدخال سعر الأداة.',
      lengthMinError: "يجب إدخال ٢ أرقام كحد أدنى.",
      lengthMaxError: "يجب إدخال ١٠ أرقام كحد أقصى.",
      main: 2,
      max: 10,
    );
  }

  String? validateCostPriceTool() {
    // سعر التكلفة اختياري، نتحقق منه فقط إذا تم إدخاله
    if (costPriceController.text.isEmptyOrNull) {
      return null; // الحقل اختياري، لا يوجد خطأ
    }

    final costPriceValue = double.tryParse(costPriceController.text);
    if (costPriceValue == null) {
      return 'يرجى إدخال سعر تكلفة صحيح.';
    }
    if (costPriceValue < 0.01) {
      return 'الحد الأدنى لسعر التكلفة هو 0.01.';
    }

    // التحقق من طول النص
    if (costPriceController.text.length < 2) {
      return "يجب إدخال ٢ أرقام كحد أدنى.";
    }
    if (costPriceController.text.length > 10) {
      return "يجب إدخال ١٠ أرقام كحد أقصى.";
    }

    return null;
  }

  @override
  Future<void> close() {
    tools.clear();
    return super.close();
  }
}
