import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constants/default_settings.dart';
import '../../../core/widgets/base_app_bar.dart';

class AboutAppView extends StatelessWidget {
  const AboutAppView({super.key});

  static const double pagePadding = 16.0;
  static const double sectionSpacing = 24.0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: BaseAppBar(
        size: const Size.fromHeight(kToolbarHeight),
        title: Text(AppStrings.appTitle, style: context.textTheme.titleLarge),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(pagePadding),
          child: DefaultTextStyle(
            style: context.textTheme.bodyMedium!,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildWelcomeSection(context),
                const SizedBox(height: sectionSpacing),
                _buildAppDescriptionSection(context),
                const SizedBox(height: sectionSpacing),
                _buildFeaturesSection(context),
                const SizedBox(height: sectionSpacing),
                _buildUsageInstructionsSection(context),
                const SizedBox(height: sectionSpacing),
                _buildFooterSection(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWelcomeSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.welcomeTitle,
          style: context.textTheme.titleLarge?.copyWith(
            color: context.themeData.primaryColor,
            fontSize: 24.sp,
          ),
        ),
        SizedBox(height: 8.h),
        const Text(AppStrings.welcomeSubtitle),
      ],
    );
  }

  Widget _buildAppDescriptionSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(AppStrings.appDescriptionTitle, style: context.textTheme.titleLarge),
        SizedBox(height: 8.h),
        const Text(AppStrings.appDescription),
      ],
    );
  }

  Widget _buildFeaturesSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(AppStrings.featuresTitle, style: context.textTheme.titleLarge),
        SizedBox(height: 8.h),
        Text(AppStrings.formattedFeaturesList),
      ],
    );
  }

  Widget _buildUsageInstructionsSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(AppStrings.usageInstructionsTitle, style: context.textTheme.titleLarge),
        SizedBox(height: 8.h),
        Text(AppStrings.formattedUsageInstructions),
      ],
    );
  }

  Widget _buildFooterSection(BuildContext context) {
    return Center(
      child: Text(
        AppStrings.footerText,
        style: context.textTheme.titleLarge?.copyWith(color: AppColors.secondColor),
      ),
    );
  }
}

class AppStrings {
  // App Title
  static const String appTitle = 'عن التطبيق';

  // Welcome Section
  static const String welcomeTitle = 'مرحبًا بكم في تطبيق ${DefaultSettings.appName}';
  static const String welcomeSubtitle = 'منصة متكاملة لأدوات البناء والتحسين المنزلي';

  // App Description Section
  static const String appDescriptionTitle = 'فكرة التطبيق:';
  static const String appDescription =
      'يُعد تطبيق "أدوات البناء" منصة متكاملة تهدف إلى تسهيل عمليات البحث عن الأدوات والمعدات اللازمة لأعمال البناء والتحسين المنزلي. يتميز التطبيق بتوفير واجهة بسيطة وفعّالة تتيح للمستخدمين تصفح الأدوات والعروض، والتفاعل معها، بالإضافة إلى التواصل المباشر مع مالكي الأدوات.';

  // Features Section
  static const String featuresTitle = 'وظائف التطبيق:';
  static const List<String> featuresList = [
    'تسجيل الدخول: يمكن للمستخدمين تسجيل الدخول باستخدام رقم الهاتف.',
    'اختيار نوع الحساب: يمكن للمستخدم تحديد نوع حسابه كعميل أو مدير.',
    'إدارة الأدوات: يمكن للمديرين إضافة أدوات البناء إلى الأقسام المختلفة.',
    'إدارة العروض: يمكن للمديرين نشر عروض لعرض الأدوات أو الخدمات.',
    'تصفح المحتوى: يمكن للعملاء تصفح الأدوات والعروض.',
    'التواصل مع المالك: يمكن للعملاء التواصل مع مالكي الأدوات عبر واتساب.',
    'فلترة العروض: يمكن فلترة العروض حسب الترتيب الأبجدي، الأكثر إعجابًا، أو الأحدث.',
    'فلترة الأدوات: يمكن فلترة الأدوات حسب الترتيب الأبجدي، السعر، أو الأحدث.',
    'بحث متقدم: يمكن البحث عن الأدوات باستخدام الاسم أو عن العروض باستخدام اسم الناشر.',
    'تفاعل المستخدمين: يمكن للعملاء الإعجاب بالعروض.',
    'إدارة المحتوى: يمكن للمديرين إضافة أو تعديل أو حذف الأدوات والعروض.',
  ];

  // Usage Instructions Section
  static const String usageInstructionsTitle = 'طريقة الاستخدام:';
  static const List<String> usageInstructions = [
    'قم بتسجيل الدخول باستخدام رقم هاتفك.',
    'اختر نوع الحساب (عميل أو مدير).',
    'إذا كنت مديرًا، يمكنك إضافة الأدوات والعروض.',
    'إذا كنت عميلًا، يمكنك تصفح الأدوات والعروض.',
    'استخدم خيارات الفلترة للعثور على ما تبحث عنه بسرعة.',
    'تواصل مع مالكي الأدوات عبر واتساب.',
    'أبدِ إعجابك بالعروض التي تفضلها.',
    'استخدم ميزة البحث للعثور على الأدوات أو العروض.',
  ];

  // Footer Section
  static const String footerText = 'شكرًا لاستخدامكم تطبيق ${DefaultSettings.appName}';

  // Helper Method to Format Lists
  static String formatList(List<String> list) {
    return list
        .asMap()
        .entries
        .map((entry) {
          return '${entry.key + 1}. ${entry.value}';
        })
        .join('\n');
  }

  // Getter for Formatted Features List
  static String get formattedFeaturesList => formatList(featuresList);

  // Getter for Formatted Usage Instructions
  static String get formattedUsageInstructions => formatList(usageInstructions);
}
