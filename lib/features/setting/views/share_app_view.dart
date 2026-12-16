import 'package:building_materials/core/constants/app_icons.dart';
import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/theme/app_colors.dart';
import 'package:building_materials/core/theme/theme.dart';
import 'package:building_materials/core/widgets/animations/scale_animation.dart';
import 'package:building_materials/core/widgets/back_icon_button.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/constants/default_settings.dart';

class ShareAppView extends StatelessWidget {
  const ShareAppView({super.key});

  static String get _storeLink => DefaultSettings.googlePlayStoreUrl;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.themeData.scaffoldBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 28.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _ShareHeroHeader(),
              SizedBox(height: 20.h),
              _WhyShareCard(),
              SizedBox(height: 20.h),
              _QrShareCard(onShare: () => _shareApp(context)),
              SizedBox(height: 20.h),
              _SocialFooter(),
            ],
          ),
        ),
      ),
    );
  }

  void _shareApp(BuildContext context) {
    final String message =
        'تحميل تطبيق ${DefaultSettings.appName} - أفضل منصة لمواد البناء\n\n$_storeLink';
    Share.share(message);
  }
}

class _ShareHeroHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;

    return ClipRRect(
      borderRadius: BorderRadius.circular(16.r),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: AlignmentDirectional.topStart,
            end: AlignmentDirectional.bottomEnd,
            colors: [AppColors.kPrimaryColor, AppColors.kPrimaryColor600],
          ),
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      AppColors.white.withValues(alpha: 0.06),
                      AppColors.black.withValues(alpha: 0.12),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(8.w, 12.h, 8.w, 22.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(
                    alignment: AlignmentDirectional.topStart,
                    child: ScaleAnimation(
                      child: CustomBackIconButton(
                        iconColor: AppColors.white,
                        color: AppColors.white.withValues(alpha: 0.18),
                        enableBorder: false,
                      ),
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    'شارك التطبيق',
                    style: textTheme.headlineLarge?.copyWith(
                      color: AppColors.white,
                      fontSize: 22.sp,
                      fontFamily: defaultFontFamilySemiBold,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    'ساعدنا في نشر التطبيق وشاركه مع أصدقائك وعائلتك',
                    style: textTheme.bodyMedium?.copyWith(
                      color: AppColors.white.withValues(alpha: 0.92),
                      height: 1.45,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WhyShareCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;
    final Color cardBg = context.themeData.cardColor;
    final Color titleColor = context.isDark ? AppColors.white : AppColors.black;
    final Color subtitleColor = context.isDark
        ? AppColors.white.withValues(alpha: 0.72)
        : AppColors.gray800.withValues(alpha: 0.85);

    return Container(
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(14.r),
        border: BorderDirectional(
          start: BorderSide(color: AppColors.thirdColor, width: 4.w),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withValues(alpha: context.isDark ? 0.35 : 0.07),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: EdgeInsets.fromLTRB(16.w, 18.h, 18.w, 18.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'لماذا تشارك التطبيق؟',
            style: textTheme.titleLarge?.copyWith(
              color: titleColor,
              fontFamily: defaultFontFamilySemiBold,
            ),
          ),
          SizedBox(height: 16.h),
          _WhyShareRow(
            icon: FluentIcons.wrench_screwdriver_20_filled,
            title: 'ساعد الآخرين في العثور على أفضل مواد البناء',
            subtitle: 'تسهيل الوصول إلى الجودة الصناعية المضمونة',
            titleColor: titleColor,
            subtitleColor: subtitleColor,
          ),
          SizedBox(height: 14.h),
          _WhyShareRow(
            icon: FluentIcons.people_team_20_filled,
            title: 'كن جزءًا من مجتمع متزايد من العملاء',
            subtitle: 'انضم لآلاف المتخصصين في مجال المقاولات والإنشاء',
            titleColor: titleColor,
            subtitleColor: subtitleColor,
          ),
          SizedBox(height: 14.h),
          _WhyShareRow(
            icon: AppIcons.offers,
            title: 'احصل على أفضل العروض والخدمات',
            subtitle: 'عروض حصرية لمستخدمي التطبيق النشطين',
            titleColor: titleColor,
            subtitleColor: subtitleColor,
          ),
        ],
      ),
    );
  }
}

class _WhyShareRow extends StatelessWidget {
  const _WhyShareRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.titleColor,
    required this.subtitleColor,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color titleColor;
  final Color subtitleColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 44.w,
          height: 44.w,
          decoration: BoxDecoration(
            color: AppColors.kPrimaryColor,
            borderRadius: BorderRadius.circular(10.r),
          ),
          child: Icon(icon, color: AppColors.white, size: 22.sp),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: context.textTheme.titleSmall?.copyWith(
                  color: titleColor,
                  fontFamily: defaultFontFamilySemiBold,
                  fontWeight: FontWeight.w600,
                  height: 1.35,
                ),
              ),
              SizedBox(height: 4.h),
              Text(
                subtitle,
                style: context.textTheme.bodySmall?.copyWith(
                  color: subtitleColor,
                  fontSize: 13.sp,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _QrShareCard extends StatelessWidget {
  const _QrShareCard({required this.onShare});

  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;
    final Color cardBg = context.themeData.cardColor;
    final Color qrBackground = context.isDark
        ? AppColors.white.withValues(alpha: 0.08)
        : AppColors.grey.withValues(alpha: 0.08);
    final Color onCard = context.isDark ? AppColors.white : AppColors.black;

    return Container(
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withValues(alpha: context.isDark ? 0.35 : 0.08),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 22.h),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: qrBackground,
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: QrImageView(
              data: ShareAppView._storeLink,
              version: QrVersions.auto,
              size: 132.w,
              gapless: true,
              backgroundColor: AppColors.white,
              eyeStyle: QrEyeStyle(
                eyeShape: QrEyeShape.square,
                color: AppColors.kPrimaryColor,
              ),
              dataModuleStyle: QrDataModuleStyle(
                dataModuleShape: QrDataModuleShape.square,
                color: AppColors.kPrimaryColor,
              ),
            ),
          ),
          SizedBox(height: 18.h),
          Text(
            'انسخ الرابط أو شاركه مباشرة عبر تطبيقات التواصل الاجتماعي',
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium?.copyWith(color: onCard, height: 1.5),
          ),
          SizedBox(height: 8.h),
          Align(
            alignment: Alignment.center,
            child: TextButton.icon(
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: ShareAppView._storeLink));
                if (context.mounted) {
                  context.showSnackBar('تم نسخ رابط التطبيق');
                }
              },
              icon: Icon(FluentIcons.copy_20_regular, size: 18.sp, color: AppColors.kPrimaryColor),
              label: Text(
                'نسخ الرابط',
                style: textTheme.titleSmall?.copyWith(color: AppColors.kPrimaryColor),
              ),
            ),
          ),
          SizedBox(height: 8.h),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: onShare,
              icon: Icon(AppIcons.share, size: 20.sp, color: AppColors.white),
              label: Text(
                'مشاركة التطبيق',
                style: textTheme.titleMedium?.copyWith(
                  color: AppColors.white,
                  fontFamily: defaultFontFamily,
                  fontWeight: FontWeight.w600,
                ),
              ),
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.symmetric(vertical: 14.h),
                backgroundColor: AppColors.kPrimaryColor,
                foregroundColor: AppColors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SocialFooter extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;
    final Color footerBg = Color.lerp(
      AppColors.kPrimaryColor600,
      AppColors.kPrimaryColor,
      0.25,
    )!;

    return Container(
      decoration: BoxDecoration(
        color: footerBg,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withValues(alpha: 0.2),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: EdgeInsets.fromLTRB(16.w, 18.h, 16.w, 18.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                FluentIcons.shield_checkmark_20_filled,
                color: AppColors.thirdColor,
                size: 22.sp,
              ),
              SizedBox(width: 8.w),
              Text(
                'تابعنا على:',
                style: textTheme.titleLarge?.copyWith(
                  color: AppColors.white,
                  fontFamily: defaultFontFamilySemiBold,
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          Row(
            children: [
              const Expanded(
                child: _SocialTile(
                  label: 'إنستقرام',
                  url: DefaultSettings.companyInstagramUrl,
                ),
              ),
              SizedBox(width: 12.w),
              const Expanded(
                child: _SocialTile(
                  label: 'تيك توك',
                  url: DefaultSettings.companyTiktokUrl,
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Row(
            children: [
              const Expanded(
                child: _SocialTile(
                  label: 'تويتر',
                  url: DefaultSettings.companyTwitterUrl,
                ),
              ),
              SizedBox(width: 12.w),
              const Expanded(
                child: _SocialTile(
                  label: 'سناب شات',
                  url: DefaultSettings.companySnapchatUrl,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SocialTile extends StatelessWidget {
  const _SocialTile({required this.label, required this.url});

  final String label;
  final String url;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(12.r),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () async {
          final Uri uri = Uri.parse(url);
          if (await canLaunchUrl(uri)) {
            await launchUrl(uri, mode: LaunchMode.externalApplication);
          }
        },
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 14.h, horizontal: 10.w),
          child: Center(
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: context.textTheme.titleSmall?.copyWith(
                color: AppColors.thirdColor,
                fontFamily: defaultFontFamilyMedium,
                fontWeight: FontWeight.w600,
              ),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ),
        ),
      ),
    );
  }
}
