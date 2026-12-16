import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/theme/app_colors.dart';
import 'package:building_materials/core/widgets/box_decoration.dart' show AppLinearGradient;
import 'package:building_materials/core/widgets/price_rich_text.dart';
import 'package:building_materials/features/tools/data/sub_tool_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class SubToolSelector extends StatelessWidget {
  final List<SubToolModel> subTools;
  final SubToolModel? selectedSubTool;
  final ValueChanged<SubToolModel?> onSubToolSelected;

  const SubToolSelector({
    super.key,
    required this.subTools,
    this.selectedSubTool,
    required this.onSubToolSelected,
  });

  @override
  Widget build(BuildContext context) {
    if (subTools.isEmpty) {
      return const SizedBox.shrink();
    }

    final scheme = context.themeData.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionHeader(scheme: scheme),
        SizedBox(height: 14.h),
        LayoutBuilder(
          builder: (context, constraints) {
            final cardWidth = constraints.maxWidth;
            return Wrap(
              spacing: 0,
              runSpacing: 12.h,
              children: subTools.map((subTool) {
                final isSelected = selectedSubTool?.id == subTool.id;
                return SizedBox(
                  width: cardWidth,
                  child: _SubToolOptionCard(
                    width: cardWidth,
                    subTool: subTool,
                    isSelected: isSelected,
                    onTap: () => onSubToolSelected(isSelected ? null : subTool),
                  ),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.scheme});

  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: EdgeInsets.all(11.r),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14.r),
            color: scheme.primary.withValues(alpha: context.isDark ? 0.22 : 0.12),
            border: Border.all(color: scheme.primary.withValues(alpha: 0.25)),
          ),
          child: Icon(Icons.layers_outlined, color: scheme.primary, size: 22.sp),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'الفئات الفرعية',
                style: context.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              SizedBox(height: 4.h),
              Text(
                'اختر صنفاً واحداً ليتم احتساب السعر والكمية عند الإضافة للسلة',
                style: context.textTheme.bodySmall?.copyWith(
                  height: 1.35,
                  color: context.customColors?.blackAndWhite?.withValues(alpha: 0.55),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SubToolOptionCard extends StatelessWidget {
  const _SubToolOptionCard({
    required this.width,
    required this.subTool,
    required this.isSelected,
    required this.onTap,
  });

  final double width;
  final SubToolModel subTool;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.themeData.colorScheme;
    final desc = subTool.description.trim();

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16.r),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          width: width,
          padding: EdgeInsets.fromLTRB(14.w, 12.h, 14.w, 12.h),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(
              color: isSelected ? AppColors.kPrimaryColor : scheme.outline.withValues(alpha: 0.35),
              width: isSelected ? 1 : 0.5,
            ),
            color:AppColors.white, 
            
            // isSelected
            //     ? AppColors.kPrimaryColor.withValues(alpha: context.isDark ? 0.18 : 0.08)
            //     : (context.isDark ? null : context.themeData.cardColor),
            gradient: isSelected && context.isDark ? AppLinearGradient.newGradient : null,
            boxShadow: [
              if (!context.isDark)
                BoxShadow(
                  color: Colors.black.withValues(alpha: isSelected ? 0.08 : 0.04),
                  blurRadius: isSelected ? 14 : 8,
                  offset: const Offset(0, 4),
                ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SelectionDot(isSelected: isSelected, scheme: scheme),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          subTool.name,
                          style: context.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            height: 1.25,
                            color: isSelected ? scheme.primary : null,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (desc.isNotEmpty) ...[
                          SizedBox(height: 6.h),
                          Text(
                            desc,
                            style: context.textTheme.bodySmall?.copyWith(
                              height: 1.3,
                              color: context.customColors?.blackAndWhite?.withValues(alpha: 0.55),
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: 10.h),
              Wrap(
                spacing: 8.w,
                runSpacing: 6.h,
                children: [
                  _InfoChip(
                    icon: Icons.payments_outlined,
                    highlighted: isSelected,
                    scheme: scheme,
                    child: PriceRichText(price: subTool.price.toString(), currency: 'ريال'),
                  ),
                  _InfoChip(
                    icon: Icons.inventory_2_outlined,
                    highlighted: isSelected,
                    scheme: scheme,
                    child: Text(
                      subTool.quantity > 0 ? '${subTool.quantity} متوفر' : 'الكمية غير محددة',
                      style: context.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: subTool.quantity > 0
                            ? (isSelected
                                  ? scheme.primary
                                  : scheme.onSurface.withValues(alpha: 0.75))
                            : scheme.onSurface.withValues(alpha: 0.45),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SelectionDot extends StatelessWidget {
  const _SelectionDot({required this.isSelected, required this.scheme});

  final bool isSelected;
  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: 22.r,
      height: 22.r,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: isSelected ? scheme.primary : scheme.outline.withValues(alpha: 0.6),
          width: isSelected ? 0 : 2,
        ),
        color: isSelected ? scheme.primary : Colors.transparent,
      ),
      child: isSelected ? Icon(Icons.check_rounded, size: 14.sp, color: scheme.onPrimary) : null,
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({
    required this.icon,
    required this.child,
    required this.highlighted,
    required this.scheme,
  });

  final IconData icon;
  final Widget child;
  final bool highlighted;
  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 5.h),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10.r),
        color: highlighted
            ? scheme.primary.withValues(alpha: context.isDark ? 0.2 : 0.12)
            : scheme.surfaceContainerHighest.withValues(alpha: context.isDark ? 0.35 : 0.65),
        border: Border.all(
          color: highlighted
              ? scheme.primary.withValues(alpha: 0.35)
              : scheme.outline.withValues(alpha: 0.28),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 15.sp,
            color: highlighted ? scheme.primary : scheme.onSurface.withValues(alpha: 0.55),
          ),
          SizedBox(width: 5.w),
          child,
        ],
      ),
    );
  }
}
