import '../../../core/utils/search_keywords_builder.dart';
import '../../../core/widgets/choose_currency.dart';
import '../../category/data/category_model.dart';
import 'sub_tool_model.dart';

class ToolModel {
  final double price;
  final double? costPrice;
  final int quality;
  final String? id;
  final String name;
  final String description;
  final List<String> images;
  final String ownerId;
  final String location;
  final DateTime timestamp;
  final CategoryModel category;
  final int bestSeller;
  final CurrencyTypeEnum currencyType;
  final String companyName;
  final int order;
  final List<SubToolModel>? subTools;
  final List<String>? colors;

  /// كلمات البحث المُولّدة من اسم الأداة لتمكين البحث الجزئي عبر
  /// `arrayContains` في Firestore بدلاً من البحث بالبادئة فقط.
  final List<String> keywords;

  ToolModel({
    this.id,
    required this.price,
    this.costPrice,
    required this.name,
    this.description = '',
    required this.images,
    this.quality = 0,
    this.bestSeller = 0,
    required this.ownerId,
    required this.location,
    required this.category,
    required this.timestamp,
    required this.currencyType,
    this.companyName = '',
    this.order = 1,
    this.subTools,
    this.colors,
    List<String>? keywords,
  }) : keywords = keywords ?? SearchKeywordsBuilder.build(name);
  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'price': price,
      if (costPrice != null) 'costPrice': costPrice,
      'images': images,
      'name': name,
      'description': description,
      'ownerId': ownerId,
      'location': location,
      'bestSeller': bestSeller,
      'category': category.toMap(),
      'timestamp': timestamp.toIso8601String(),
      'currencyType': currencyType.name,
      'companyName': companyName,
      'order': order,
      'keywords': keywords,
      if (subTools != null) 'subTools': subTools!.map((st) => st.toMap()).toList(),
      if (colors != null && colors!.isNotEmpty) 'colors': colors,
    };
  }

  factory ToolModel.fromMap(Map<String, dynamic> map, String id) {
    List<SubToolModel>? subToolsList;
    if (map['subTools'] != null) {
      final subToolsData = map['subTools'] as List<dynamic>;
      subToolsList = subToolsData.map((st) {
        // If subTools are stored as maps with ids, use them; otherwise generate ids
        if (st is Map<String, dynamic>) {
          return SubToolModel.fromMap(st);
        }
        return SubToolModel.fromMap(st as Map<String, dynamic>);
      }).toList();
    }

    final name = map['name'] as String;
    final rawKeywords = map['keywords'];
    final List<String> keywords = rawKeywords is List
        ? rawKeywords.map((k) => k.toString()).toList()
        : SearchKeywordsBuilder.build(name);

    return ToolModel(
      id: id,
      price: (map['price'] is int)
          ? (map['price'] as int).toDouble()
          : (map['price'] as num).toDouble(),
      costPrice: map['costPrice'] != null
          ? ((map['costPrice'] is int)
                ? (map['costPrice'] as int).toDouble()
                : (map['costPrice'] as num).toDouble())
          : null,
      name: name,
      description: map['description'] as String? ?? '',
      images: List<String>.from(map['images'] as List<dynamic>),
      location: map['location'] as String,
      ownerId: map['ownerId'] as String,
      bestSeller: map['bestSeller'] ?? 0,
      timestamp: DateTime.parse(map['timestamp']),
      category: CategoryModel.fromMap(map['category']),
      currencyType: CurrencyTypeEnum.values.byName(map['currencyType']),
      companyName: map['companyName'] as String? ?? '',
      order: map['order'] as int? ?? 1,
      subTools: subToolsList,
      keywords: keywords,
      colors: map['colors'] != null
          ? List<String>.from(map['colors'] as List<dynamic>)
          : (map['color'] != null ? [map['color'] as String] : null), // Backward compatibility
    );
  }
  factory ToolModel.empty() {
    return ToolModel(
      id: 'id',
      price: 0.0,
      name: '',
      images: [],
      location: '',
      ownerId: '',
      bestSeller: 0,
      quality: 0,
      timestamp: DateTime.now(),
      category: CategoryModel.empty(),
      currencyType: CurrencyTypeEnum.yer,
      companyName: '',
      order: 1,
      subTools: null,
    );
  }

  ToolModel copyWith({
    double? price,
    double? costPrice,
    int? quality,
    String? id,
    String? name,
    String? description,
    List<String>? images,
    String? ownerId,
    String? location,
    DateTime? timestamp,
    CategoryModel? category,
    CurrencyTypeEnum? currencyType,
    int? bestSeller,
    String? companyName,
    int? order,
    List<SubToolModel>? subTools,
    List<String>? colors,
    List<String>? keywords,
  }) {
    final newName = name ?? this.name;
    // عند تغيير الاسم نُعيد توليد كلمات البحث تلقائياً، وإلّا نحافظ على الحالية.
    final List<String> resolvedKeywords =
        keywords ??
        (name != null && name != this.name
            ? SearchKeywordsBuilder.build(newName)
            : this.keywords);
    return ToolModel(
      price: price ?? this.price,
      costPrice: costPrice ?? this.costPrice,
      id: id ?? this.id,
      name: newName,
      description: description ?? this.description,
      images: images ?? this.images,
      bestSeller: bestSeller ?? this.bestSeller,
      quality: quality ?? this.quality,
      ownerId: ownerId ?? this.ownerId,
      location: location ?? this.location,
      category: category ?? this.category,
      timestamp: timestamp ?? this.timestamp,
      currencyType: currencyType ?? this.currencyType,
      companyName: companyName ?? this.companyName,
      order: order ?? this.order,
      subTools: subTools ?? this.subTools,
      colors: colors ?? this.colors,
      keywords: resolvedKeywords,
    );
  }
}
