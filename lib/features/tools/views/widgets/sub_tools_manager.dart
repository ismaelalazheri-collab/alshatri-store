import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/theme/app_colors.dart';
import 'package:building_materials/core/widgets/custom_toast.dart';
import 'package:building_materials/core/widgets/simple_form_field.dart';
import 'package:building_materials/features/tools/data/sub_tool_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class SubToolsManager extends StatefulWidget {
  final List<SubToolModel>? initialSubTools;
  final ValueChanged<List<SubToolModel>> onSubToolsChanged;

  const SubToolsManager({super.key, this.initialSubTools, required this.onSubToolsChanged});

  @override
  State<SubToolsManager> createState() => _SubToolsManagerState();
}

class _SubToolsManagerState extends State<SubToolsManager> {
  late List<SubToolModel> _subTools;
  final Map<String, TextEditingController> _nameControllers = {};
  final Map<String, TextEditingController> _priceControllers = {};
  final Map<String, TextEditingController> _descriptionControllers = {};
  final Map<String, TextEditingController> _quantityControllers = {};

  /// إنشاء ID فريد للفئة الفرعية
  String _generateUniqueId() {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final random = DateTime.now().microsecondsSinceEpoch % 10000;
    return '${timestamp}_$random';
  }

  @override
  void initState() {
    super.initState();
    // نسخ الفئات مع التأكد من أن كل فئة لديها id فريد
    _subTools =
        widget.initialSubTools?.map((st) {
          // إذا كانت الفئة لا تحتوي على id، أنشئ id جديد لها
          if (st.id == null || st.id!.isEmpty) {
            return st.copyWith(id: _generateUniqueId());
          }
          return st.copyWith();
        }).toList() ??
        [];
    _initializeControllers();
  }

  void _initializeControllers() {
    for (var subTool in _subTools) {
      // التأكد من أن كل فئة لديها id
      final id = subTool.id ?? _generateUniqueId();
      // إذا كانت الفئة لا تحتوي على id، قم بتحديثها
      if (subTool.id == null || subTool.id!.isEmpty) {
        final index = _subTools.indexOf(subTool);
        if (index != -1) {
          _subTools[index] = subTool.copyWith(id: id);
        }
      }
      _nameControllers[id] = TextEditingController(text: subTool.name);
      _priceControllers[id] = TextEditingController(text: subTool.price.toString());
      _descriptionControllers[id] = TextEditingController(text: subTool.description);
      _quantityControllers[id] = TextEditingController(text: subTool.quantity.toString());
    }
  }

  void _addSubTool() {
    // إنشاء ID فريد للفئة الجديدة
    final newId = _generateUniqueId();
    final newSubTool = SubToolModel.empty().copyWith(id: newId);
    setState(() {
      _subTools.add(newSubTool);
      _nameControllers[newId] = TextEditingController();
      _priceControllers[newId] = TextEditingController();
      _descriptionControllers[newId] = TextEditingController();
      _quantityControllers[newId] = TextEditingController(text: '0');
    });
    widget.onSubToolsChanged(_subTools);
  }

  void _removeSubTool(String id) {
    setState(() {
      _subTools.removeWhere((st) => st.id == id);
      _nameControllers[id]?.dispose();
      _priceControllers[id]?.dispose();
      _descriptionControllers[id]?.dispose();
      _quantityControllers[id]?.dispose();
      _nameControllers.remove(id);
      _priceControllers.remove(id);
      _descriptionControllers.remove(id);
      _quantityControllers.remove(id);
    });
    widget.onSubToolsChanged(_subTools);
  }

  void _updateSubTool(String id) {
    final index = _subTools.indexWhere((st) => st.id == id);
    if (index == -1) return;

    final name = _nameControllers[id]?.text ?? '';
    final priceStr = _priceControllers[id]?.text ?? '0';
    final description = _descriptionControllers[id]?.text ?? '';
    final quantityStr = _quantityControllers[id]?.text ?? '0';

    if (name.isEmpty) {
      CustomToast.showErrorToast('الرجاء إدخال اسم الصنف');
      return;
    }

    final price = double.tryParse(priceStr) ?? 0.0;
    final quantity = int.tryParse(quantityStr) ?? 0;

    setState(() {
      _subTools[index] = _subTools[index].copyWith(
        name: name,
        price: price,
        description: description,
        quantity: quantity,
      );
    });
    widget.onSubToolsChanged(_subTools);
  }

  @override
  void dispose() {
    for (var controller in _nameControllers.values) {
      controller.dispose();
    }
    for (var controller in _priceControllers.values) {
      controller.dispose();
    }
    for (var controller in _descriptionControllers.values) {
      controller.dispose();
    }
    for (var controller in _quantityControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('الأصناف (اختياري)', style: context.textTheme.titleMedium),
            IconButton(
              icon: const Icon(Icons.add_circle),
              color: context.themeData.primaryColor,
              onPressed: _addSubTool,
              tooltip: 'إضافة صنف',
            ),
          ],
        ),
        SizedBox(height: 10.h),
        if (_subTools.isEmpty)
          Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: context.customColors?.formColor,
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(
                color: context.customColors?.dividerColor ?? Colors.grey.withValues(alpha: 0.2),
              ),
            ),
            child: Center(
              child: Text(
                'لا توجد أصناف. اضغط على + لإضافة',
                style: context.textTheme.bodyMedium?.copyWith(color: Colors.grey),
              ),
            ),
          )
        else
          ...List.generate(_subTools.length, (index) {
            final subTool = _subTools[index];
            final id = subTool.id ?? DateTime.now().millisecondsSinceEpoch.toString();
            return _buildSubToolCard(context, subTool, id, index);
          }),
      ],
    );
  }

  Widget _buildSubToolCard(BuildContext context, SubToolModel subTool, String id, int index) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: context.customColors?.formColor,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: context.customColors?.dividerColor ?? Colors.grey.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('صنف ${index + 1}', style: context.textTheme.titleSmall),
              IconButton(
                icon: const Icon(Icons.delete),
                color: AppColors.errorDeepColor,
                onPressed: () => _removeSubTool(id),
                tooltip: 'حذف',
              ),
            ],
          ),
          SizedBox(height: 8.h),
          SimpleFormField(
            hintText: 'اسم الصنف',
            productController: _nameControllers[id]!,
            onChanged: (_) => _updateSubTool(id),
          ),
          SizedBox(height: 8.h),
          Row(
            children: [
              Expanded(
                child: SimpleFormField(
                  hintText: 'السعر',
                  maxLength: 10000,
                  productController: _priceControllers[id]!,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  onChanged: (_) => _updateSubTool(id),
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: SimpleFormField(
                  hintText: 'الكمية',
                  productController: _quantityControllers[id]!,
                  keyboardType: TextInputType.number,
                  onChanged: (_) => _updateSubTool(id),
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          SimpleFormField(
            hintText: 'الوصف (اختياري)',
            productController: _descriptionControllers[id]!,
            maxLines: 2,
            onChanged: (_) => _updateSubTool(id),
          ),
        ],
      ),
    );
  }
}
