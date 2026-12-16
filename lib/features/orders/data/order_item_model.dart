import '../../../core/widgets/choose_currency.dart';
import '../../category/data/category_model.dart';
import '../../tools/data/sub_tool_model.dart';

class OrderItemModel {
  final String productId;
  final String productName;
  final String productImage;
  final double price;
  final int quantity;
  final String ownerId;
  final String location;
  final CategoryModel category;
  final CurrencyTypeEnum currencyType;
  final SubToolModel? selectedSubTool;
  final List<String> selectedColors;

  OrderItemModel({
    required this.productId,
    required this.productName,
    required this.productImage,
    required this.price,
    required this.quantity,
    required this.ownerId,
    required this.location,
    required this.category,
    required this.currencyType,
    this.selectedSubTool,
    this.selectedColors = const [],
  });

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'productId': productId,
      'productName': productName,
      'productImage': productImage,
      'price': price,
      'quantity': quantity,
      'ownerId': ownerId,
      'location': location,
      'category': category.toMap(),
      'currencyType': currencyType.name,
      if (selectedSubTool != null) 'selectedSubTool': selectedSubTool!.toMap(),
      if (selectedColors.isNotEmpty) 'selectedColors': selectedColors,
    };
  }

  factory OrderItemModel.fromMap(Map<String, dynamic> map) {
    SubToolModel? selectedSubTool;
    if (map['selectedSubTool'] is Map) {
      final subToolData = Map<String, dynamic>.from(map['selectedSubTool'] as Map);
      selectedSubTool = SubToolModel.fromMap(subToolData);
    }

    final hexColorRegex = RegExp(r'^#?([0-9A-Fa-f]{6}|[0-9A-Fa-f]{8})$');
    final List<String> selectedColors;
    if (map['selectedColors'] is List) {
      selectedColors = (map['selectedColors'] as List<dynamic>)
          .map((e) => e.toString().trim())
          .where((c) => hexColorRegex.hasMatch(c))
          .toList();
    } else if (map['selectedColor'] is String && hexColorRegex.hasMatch((map['selectedColor'] as String).trim())) {
      selectedColors = [(map['selectedColor'] as String).trim()];
    } else {
      selectedColors = <String>[];
    }

    final CategoryModel category;
    if (map['category'] is Map) {
      final catMap = Map<String, dynamic>.from(map['category'] as Map);
      category = CategoryModel(
        id: (catMap['id'] as String?) ?? '',
        name: (catMap['name'] as String?) ?? 'مواد بناء',
        image: (catMap['image'] as String?) ?? '',
        parentCategoryId: catMap['parentCategoryId'] as String?,
        order: (catMap['order'] as num?)?.toInt() ?? 1,
        ownerId: (catMap['ownerId'] as String?) ?? '',
      );
    } else {
      category = CategoryModel(
        id: '',
        name: 'مواد بناء',
        image: '',
        ownerId: '',
      );
    }

    final rawCurrencyType = (map['currencyType'] as String? ?? 'sar').trim();
    final currencyType = CurrencyTypeEnum.values.firstWhere(
      (e) => e.name.toLowerCase() == rawCurrencyType.toLowerCase(),
      orElse: () => CurrencyTypeEnum.sar,
    );

    return OrderItemModel(
      productId: (map['productId'] as String?) ?? (map['toolId'] as String?) ?? '',
      productName: (map['productName'] as String?) ?? (map['name'] as String?) ?? (map['toolName'] as String?) ?? 'منتج',
      productImage: (map['productImage'] as String?) ?? (map['imageUrl'] as String?) ?? '',
      price: ((map['price'] as num?) ?? 0).toDouble(),
      quantity: ((map['quantity'] as num?) ?? 1).toInt(),
      ownerId: (map['ownerId'] as String?) ?? '',
      location: (map['location'] as String?) ?? '',
      category: category,
      currencyType: currencyType,
      selectedSubTool: selectedSubTool,
      selectedColors: selectedColors,
    );
  }
}
