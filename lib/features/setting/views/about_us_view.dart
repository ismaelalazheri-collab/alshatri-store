import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constants/default_settings.dart';
import '../../../core/widgets/base_app_bar.dart';

class AboutUsView extends StatelessWidget {
  const AboutUsView({super.key});

  static const double pagePadding = 16.0;
  static const double sectionSpacing = 24.0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: BaseAppBar(
        size: const Size.fromHeight(kToolbarHeight),
        title: Text('من نحن', style: context.textTheme.titleLarge),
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
                _buildCompanyDescriptionSection(context),
                const SizedBox(height: sectionSpacing),
                _buildCompanyInfoSection(context),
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
          'مرحبًا بكم في ${DefaultSettings.companyName}',
          style: context.textTheme.titleLarge?.copyWith(
            color: context.themeData.primaryColor,
            fontSize: 24.sp,
          ),
        ),
        SizedBox(height: 8.h),
        Text(DefaultSettings.companyDescription, style: context.textTheme.bodyMedium),
      ],
    );
  }

  Widget _buildCompanyDescriptionSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('عن الشركة:', style: context.textTheme.titleLarge),
        SizedBox(height: 8.h),
        const Text(
          'نحن ${DefaultSettings.companyName}، شركة رائدة في مجال تصنيع وتوريد مواد البناء والتشييد. نسعى جاهدين لتوفير أفضل المنتجات والخدمات لعملائنا الكرام، مع الالتزام بأعلى معايير الجودة والموثوقية.',
        ),
        SizedBox(height: 16.h),
        const Text(
          'تأسست شركتنا على مبادئ الصدق والشفافية والالتزام بخدمة عملائنا بأفضل ما لدينا. نقدم مجموعة واسعة من مواد البناء عالية الجودة التي تلبي جميع احتياجات مشاريع البناء والتشييد.',
        ),
      ],
    );
  }

  Widget _buildCompanyInfoSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('معلومات التواصل:', style: context.textTheme.titleLarge),
        SizedBox(height: 8.h),
        _buildInfoRow(context, 'الهاتف:', DefaultSettings.companyPhoneNumber),
        SizedBox(height: 8.h),
        _buildInfoRow(context, 'البريد الإلكتروني:', DefaultSettings.companyEmail),
        SizedBox(height: 8.h),
        _buildInfoRow(context, 'الواتساب:', DefaultSettings.companyWhatsappNumber),
      ],
    );
  }

  Widget _buildInfoRow(BuildContext context, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: context.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold)),
        SizedBox(width: 8.w),
        Expanded(child: Text(value, style: context.textTheme.bodyMedium)),
      ],
    );
  }

  Widget _buildFooterSection(BuildContext context) {
    return Center(
      child: Text(
        'شكرًا لثقتكم بنا',
        style: context.textTheme.titleLarge?.copyWith(color: AppColors.secondColor),
      ),
    );
  }
}
