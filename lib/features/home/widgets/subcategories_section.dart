import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/networking/type_response.dart';
import 'package:building_materials/core/router/routes_constants.dart';
import 'package:building_materials/core/services/services_locator.dart';
import 'package:building_materials/core/widgets/box_decoration.dart';
import 'package:building_materials/core/widgets/cache_image.dart';
import 'package:building_materials/features/category/cubit/category_cubit.dart';
import 'package:building_materials/features/category/data/category_model.dart';
import 'package:building_materials/features/category/data/category_repository.dart';
import 'package:building_materials/features/category/views/subcategories_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'show_more_widget.dart';

const int _kMaxMainCategories = 10;

/// ترتيب عرض الأقسام الرئيسية في الصفحة الرئيسية (الأولوية من الأعلى للأسفل).
const List<String> _subcategoriesDisplayOrder = [
  'سباكة',
  'كهرباء',
  'عوازل',
  'مواد إصلاح ومعالجه',
  'قسم اللياسه',
  'مواد مستلزمات مرحلة بناء العظم',
  'مواد ومستلزمات البلاط',
  'جبس بورد واسمنت بورد',
  'دهانات',
  'إيبوكسيات',
];

bool _isAllProductsCategory(CategoryModel c) => c.id == '0' || c.name == 'جميع المنتجات';

/// مطابقة الاسم مع القائمة أو أسماء شائعة (اختلاف إملائي في لوحة التحكم).
int _displayOrderIndexForCategory(CategoryModel c) {
  final name = c.name.trim();
  for (var i = 0; i < _subcategoriesDisplayOrder.length; i++) {
    if (name == _subcategoriesDisplayOrder[i].trim()) return i;
  }
  final n = name.replaceAll(RegExp(r'\s+'), '');
  if (n.contains('جبس') &&
      n.contains('بورد') &&
      (n.contains('اسمنت') || n.contains('إسمنت'))) {
    final jibsIndex = _subcategoriesDisplayOrder.indexOf('جبس بورد واسمنت بورد');
    if (jibsIndex != -1) return jibsIndex;
  }
  if (n.contains('إيبوكس') || n.contains('ايبوكس')) {
    final epoxIndex = _subcategoriesDisplayOrder.indexOf('إيبوكسيات');
    if (epoxIndex != -1) return epoxIndex;
  }
  return _subcategoriesDisplayOrder.length;
}

List<CategoryModel> _orderedMainCategoriesFirst(List<CategoryModel> all) {
  final copy = List<CategoryModel>.from(all);
  copy.sort((a, b) {
    final ia = _displayOrderIndexForCategory(a);
    final ib = _displayOrderIndexForCategory(b);
    final cmp = ia.compareTo(ib);
    if (cmp != 0) return cmp;
    return a.name.compareTo(b.name);
  });
  return copy;
}

class SubcategoriesSection extends StatefulWidget {
  const SubcategoriesSection({super.key});

  @override
  State<SubcategoriesSection> createState() => _SubcategoriesSectionState();
}

class _SubcategoriesSectionState extends State<SubcategoriesSection> {
  final Map<String, List<CategoryModel>> _subcategoriesByMainId = {};
  final Map<String, bool> _loadingByMainId = {};
  final Map<String, String> _errorByMainId = {};
  List<String>? _lastMainCategoryIds;

  late final BaseCategoryRepository _categoryRepository;

  @override
  void initState() {
    super.initState();
    _categoryRepository = getIt<BaseCategoryRepository>();
  }

  bool _isStillLoadingSubcategories(List<CategoryModel> mainCategories) {
    final ordered = _orderedMainCategoriesFirst(mainCategories);
    final ids = ordered.take(_kMaxMainCategories).map((c) => c.id).toList();
    if (ids.isEmpty) return false;
    if (_lastMainCategoryIds == null) return true;
    for (final id in ids) {
      if (_loadingByMainId[id] == true) return true;
    }
    return false;
  }

  Future<void> _loadSubcategoriesForMainCategories(List<CategoryModel> mainCategories) async {
    final ordered = _orderedMainCategoriesFirst(mainCategories);
    final limited = ordered.take(_kMaxMainCategories).toList();
    final ids = limited.map((c) => c.id).toList();
    if (_listEquals(ids, _lastMainCategoryIds)) return;
    _lastMainCategoryIds = ids;

    setState(() {
      for (final id in ids) {
        _loadingByMainId[id] = true;
        _errorByMainId.remove(id);
        _subcategoriesByMainId.remove(id);
      }
    });

    for (final mainCategory in limited) {
      final response = await _categoryRepository.getSubcategories(mainCategory.id);
      if (!mounted) return;
      setState(() {
        _loadingByMainId[mainCategory.id] = false;
        if (response is Success<String, List<CategoryModel>>) {
          _subcategoriesByMainId[mainCategory.id] = response.success;
          _errorByMainId.remove(mainCategory.id);
        } else if (response is Failure<String, List<CategoryModel>>) {
          _errorByMainId[mainCategory.id] = response.failure;
        }
      });
    }
  }

  bool _listEquals(List<String>? a, List<String>? b) {
    if (a == null && b == null) return true;
    if (a == null || b == null || a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CategoryCubit, CategoryState>(
      buildWhen: (previous, current) =>
          current is GetCategoryLoadingState ||
          current is GetCategorySuccessState ||
          current is GetCategoryErrorState,
      builder: (context, state) {
        if (state is GetCategoryLoadingState) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('الأقسام الفرعية', style: context.textTheme.titleLarge),
              SizedBox(height: 15.h),
              SizedBox(
                height: 180.h,
                child: const Center(child: CircularProgressIndicator.adaptive()),
              ),
            ],
          );
        }
        if (state is GetCategoryErrorState) {
          return const SizedBox.shrink();
        }
        if (state is GetCategorySuccessState) {
          final withoutAllProducts = state.categories
              .where((c) => !_isAllProductsCategory(c))
              .toList();

          if (withoutAllProducts.isEmpty) return const SizedBox.shrink();

          WidgetsBinding.instance.addPostFrameCallback((_) {
            _loadSubcategoriesForMainCategories(withoutAllProducts);
          });

          if (_isStillLoadingSubcategories(withoutAllProducts)) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('الأقسام الفرعية', style: context.textTheme.titleLarge),
                SizedBox(height: 15.h),
                SizedBox(
                  height: 180.h,
                  child: const Center(child: CircularProgressIndicator.adaptive()),
                ),
              ],
            );
          }

          final mainCategories =
              _orderedMainCategoriesFirst(withoutAllProducts).take(_kMaxMainCategories).toList();
          final mainCategoryNames = _subcategoriesDisplayOrder.map((s) => s.trim()).toSet();

          final rows = <Widget>[];
          for (final mainCategory in mainCategories) {
            final subs = _subcategoriesByMainId[mainCategory.id];
            if (subs == null) continue;
            // لا نعرض أقساماً رئيسية كأقسام فرعية تحت قسم آخر (مثلاً كهرباء وقسم اللياسه تحت مواد ومستلزمات البلاط)
            final filteredSubs = subs
                .where((sub) => !mainCategoryNames.contains(sub.name.trim()))
                .toList();
            final showEmptyMain =
                subs.isEmpty && _errorByMainId[mainCategory.id] == null;
            if (filteredSubs.isNotEmpty || showEmptyMain) {
              rows.add(
                _MainCategoryRow(
                  mainCategory: mainCategory,
                  subcategories: filteredSubs.isNotEmpty ? filteredSubs : subs,
                  error: _errorByMainId[mainCategory.id],
                  onViewAll: () => _navigateToSubcategories(mainCategory),
                  onSubcategoryTap: (sub) => _navigateToAllTools(sub.name),
                ),
              );
              rows.add(SizedBox(height: 20.h));
            }
          }
          if (rows.isEmpty) return const SizedBox.shrink();

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('الأقسام الفرعية', style: context.textTheme.titleLarge),
              SizedBox(height: 15.h),
              ...rows,
            ],
          );
        }
        return const SizedBox.shrink();
      },
    );
  }

  void _navigateToSubcategories(CategoryModel mainCategory) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => SubcategoriesView(parentCategory: mainCategory)),
    );
  }

  void _navigateToAllTools(String? categoryName) {
    Navigator.pushNamed(context, AppRoutesConstants.allToolsView, arguments: categoryName);
  }
}

/// صف قسم رئيسي: اسم القسم (يمين) + عرض الكل (يسار)، ثم ListView أفقي بالأقسام الفرعية
class _MainCategoryRow extends StatelessWidget {
  const _MainCategoryRow({
    required this.mainCategory,
    required this.subcategories,
    this.error,
    required this.onViewAll,
    required this.onSubcategoryTap,
  });

  final CategoryModel mainCategory;
  final List<CategoryModel> subcategories;
  final String? error;
  final VoidCallback onViewAll;
  final void Function(CategoryModel) onSubcategoryTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                mainCategory.name,
                style: context.textTheme.titleMedium?.copyWith(
                  // color: context.customColors?.primaryColor,
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            ShowMoreWidget(title: '', onTap: onViewAll, isAdmin: false, subtitle: 'عرض الكل'),
          ],
        ),
        SizedBox(height: 12.h),
        _buildSubcategoriesList(context),
      ],
    );
  }

  Widget _buildSubcategoriesList(BuildContext context) {
    if (error != null && error!.isNotEmpty) {
      return SizedBox(
        height: 44.h,
        child: Align(
          alignment: Alignment.centerRight,
          child: Text(
            'تعذر تحميل الأقسام الفرعية',
            style: context.textTheme.bodySmall?.copyWith(color: Colors.grey),
          ),
        ),
      );
    }
    if (subcategories.isEmpty) {
      return SizedBox(
        height: 100.h,
        child: Align(
          alignment: Alignment.centerRight,
          child: Text(
            'لا توجد أقسام فرعية حالياً',
            style: context.textTheme.bodyMedium?.copyWith(color: Colors.grey),
          ),
        ),
      );
    }
    return SizedBox(
      height: 180.h,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: subcategories.length,
        padding: EdgeInsets.symmetric(horizontal: 4.w),
        separatorBuilder: (_, __) => SizedBox(width: 12.w),
        itemBuilder: (context, index) {
          final sub = subcategories[index];
          return SizedBox(
            width: 140.w,
            child: _SubcategoryCard(subcategory: sub, onTap: () => onSubcategoryTap(sub)),
          );
        },
      ),
    );
  }
}

const double _kSubcategoryImageHeight = 110;

class _SubcategoryCard extends StatelessWidget {
  const _SubcategoryCard({required this.subcategory, required this.onTap});

  final CategoryModel subcategory;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 180.h,
        clipBehavior: Clip.hardEdge,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16.r),
          border: AppBorder.border(context),
          color: context.isDark ? null : context.themeData.cardColor,
          gradient: context.isDark ? AppLinearGradient.newGradient : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: _kSubcategoryImageHeight.h,
              width: double.infinity,
              child: CacheImageWidget(url: subcategory.image, fit: BoxFit.cover),
            ),
            const Spacer(),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 8.h),
              child: Text(
                subcategory.name,
                style: context.textTheme.titleMedium,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
