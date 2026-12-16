import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/extensions/string_extension.dart';
import 'package:building_materials/core/theme/app_colors.dart';
import 'package:building_materials/core/widgets/box_decoration.dart';
import 'package:building_materials/core/widgets/cache_image.dart';
import 'package:building_materials/features/auth/data/models/user_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class RegisteredUserTile extends StatelessWidget {
  const RegisteredUserTile({super.key, required this.user});

  final UserModel user;

  bool get _isOnline {
    final v = user.isOnline.toLowerCase();
    return v == 'true' || v == '1';
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.themeData.colorScheme;
    final title = user.name.isNotEmpty ? user.name : (user.email.isNotEmpty ? user.email : 'مستخدم');
    final subtitle = user.email.isNotEmpty && user.name.isNotEmpty ? user.email : null;
    final hasImage =
        user.profileImage != null && user.profileImage!.isNotEmpty && user.profileImage!.startsWith('http');

    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16.r),
        border: AppBorder.border(context),
        color: context.isDark ? null : context.themeData.cardColor,
        gradient: context.isDark ? AppLinearGradient.newGradient : null,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: context.isDark ? 0.25 : 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
        child: Row(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(14.r),
                  child: SizedBox(
                    width: 52.w,
                    height: 52.w,
                    child: hasImage
                        ? CacheImageWidget(
                            url: user.profileImage.validate(),
                            fit: BoxFit.cover,
                            width: 52.w,
                            height: 52.w,
                          )
                        : ColoredBox(
                            color: scheme.primaryContainer.withValues(alpha: 0.35),
                            child: Center(
                              child: Text(
                                _initial(title),
                                style: context.textTheme.titleLarge?.copyWith(
                                  color: scheme.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                  ),
                ),
                if (_isOnline)
                  Positioned(
                    right: -2,
                    bottom: -2,
                    child: Container(
                      width: 14.r,
                      height: 14.r,
                      decoration: BoxDecoration(
                        color: const Color(0xFF22C55E),
                        shape: BoxShape.circle,
                        border: Border.all(color: context.themeData.cardColor, width: 2),
                      ),
                    ),
                  ),
              ],
            ),
            SizedBox(width: 14.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: context.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (subtitle != null) ...[
                    SizedBox(height: 4.h),
                    Text(
                      subtitle,
                      style: context.textTheme.bodySmall?.copyWith(
                        color: context.customColors?.blackAndWhite?.withValues(alpha: 0.55),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  if (user.phoneNumber != null && user.phoneNumber!.isNotEmpty) ...[
                    SizedBox(height: 4.h),
                    Text(
                      user.phoneNumber!,
                      style: context.textTheme.bodySmall?.copyWith(
                        color: AppColors.grey,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
            _AccountTypeChip(accountType: user.accountType),
          ],
        ),
      ),
    );
  }

  String _initial(String text) {
    final t = text.trim();
    if (t.isEmpty) return '?';
    return String.fromCharCode(t.runes.first);
  }
}

class _AccountTypeChip extends StatelessWidget {
  const _AccountTypeChip({required this.accountType});

  final UserAccountTypes accountType;

  @override
  Widget build(BuildContext context) {
    final isManager = accountType == UserAccountTypes.manager;
    final label = accountType == UserAccountTypes.empty ? 'غير مكتمل' : accountType.title;
    final bg = isManager
        ? AppColors.kPrimaryColor.withValues(alpha: 0.12)
        : accountType == UserAccountTypes.empty
            ? AppColors.grey.withValues(alpha: 0.2)
            : context.themeData.colorScheme.secondaryContainer.withValues(alpha: 0.5);
    final fg = isManager
        ? AppColors.kPrimaryColor
        : accountType == UserAccountTypes.empty
            ? AppColors.grey
            : context.themeData.colorScheme.onSecondaryContainer;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Text(
        label,
        style: context.textTheme.labelMedium?.copyWith(
          color: fg,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
