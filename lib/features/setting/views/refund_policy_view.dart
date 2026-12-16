import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constants/default_settings.dart';
import '../../../core/widgets/base_app_bar.dart';

class RefundPolicyView extends StatelessWidget {
  const RefundPolicyView({super.key});

  static const double pagePadding = 16.0;
  static const double sectionSpacing = 24.0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: BaseAppBar(
        size: const Size.fromHeight(kToolbarHeight),
        title: Text('سياسة الإسترجاع', style: context.textTheme.titleLarge),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(pagePadding),
          child: DefaultTextStyle(
            style: context.textTheme.bodyMedium!,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeaderSection(context),
                const SizedBox(height: sectionSpacing),
                _buildPolicySection(
                  context,
                  'الشروط والأحكام',
                  _getTermsAndConditions(),
                ),
                const SizedBox(height: sectionSpacing),
                _buildPolicySection(
                  context,
                  'فترة الإسترجاع',
                  _getReturnPeriod(),
                ),
                const SizedBox(height: sectionSpacing),
                _buildPolicySection(
                  context,
                  'شروط الإسترجاع',
                  _getReturnConditions(),
                ),
                const SizedBox(height: sectionSpacing),
                _buildPolicySection(
                  context,
                  'طريقة الإسترجاع',
                  _getReturnProcess(),
                ),
                const SizedBox(height: sectionSpacing),
                _buildContactSection(context),
                const SizedBox(height: sectionSpacing),
                _buildFooterSection(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'سياسة الإسترجاع والاستبدال',
          style: context.textTheme.titleLarge?.copyWith(
            color: context.themeData.primaryColor,
            fontSize: 24.sp,
          ),
        ),
        SizedBox(height: 8.h),
        Text(
          'نحرص في ${DefaultSettings.companyName} على رضا عملائنا، ولذلك نقدم سياسة إرجاع ومرتجعات واضحة وعادلة.',
          style: context.textTheme.bodyMedium,
        ),
      ],
    );
  }

  Widget _buildPolicySection(
    BuildContext context,
    String title,
    String content,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: context.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 8.h),
        Text(content, style: context.textTheme.bodyMedium),
      ],
    );
  }

  Widget _buildContactSection(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: context.isDark
            ? AppColors.cardDarkBackgroundColor
            : AppColors.grey.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(15.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'للمزيد من المعلومات أو الاستفسارات:',
            style: context.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8.h),
          const Text('الهاتف: ${DefaultSettings.companyPhoneNumber}'),
          SizedBox(height: 4.h),
          const Text('البريد الإلكتروني: ${DefaultSettings.companyEmail}'),
          SizedBox(height: 4.h),
          const Text('الواتساب: ${DefaultSettings.companyWhatsappNumber}'),
        ],
      ),
    );
  }

  Widget _buildFooterSection(BuildContext context) {
    return Center(
      child: Text(
        'شكرًا لثقتكم بنا',
        style: context.textTheme.titleMedium?.copyWith(
          color: AppColors.secondColor,
        ),
      ),
    );
  }

  String _getTermsAndConditions() {
    return '• يمكن للعملاء إرجاع المنتجات خلال الفترة المحددة بموجب هذه السياسة.\n'
        '• يجب أن تكون المنتجات في حالتها الأصلية وغير مستخدمة.\n'
        '• يجب الاحتفاظ بالإيصال أو الفاتورة الأصلية.\n'
        '• المنتجات المخصصة أو المصنوعة حسب الطلب غير قابلة للإرجاع إلا في حالة وجود عيب في الصنع.';
  }

  String _getReturnPeriod() {
    return '• يمكن إرجاع المنتجات خلال 14 يومًا من تاريخ الشراء.\n'
        '• في حالة وجود عيب في المنتج، يمكن الإرجاع خلال 30 يومًا.\n'
        '• يجب التواصل معنا خلال فترة الإرجاع المحددة.';
  }

  String _getReturnConditions() {
    return '• يجب أن تكون المنتجات في حالتها الأصلية مع جميع الملحقات والتغليف.\n'
        '• يجب ألا تكون المنتجات مستخدمة أو تالفة بسبب سوء الاستخدام.\n'
        '• يجب تقديم إثبات الشراء (فاتورة أو إيصال).\n'
        '• المنتجات التالفة أو الناقصة الأجزاء غير قابلة للإرجاع.';
  }

  String _getReturnProcess() {
    return '1. اتصل بنا عبر الهاتف أو البريد الإلكتروني لإبلاغنا برغبتك في الإرجاع.\n'
        '2. سنقوم بفحص طلب الإرجاع والتحقق من شروطه.\n'
        '3. في حالة الموافقة على الإرجاع، سيتم استرجاع المنتج من نفس المكان الذي تم التسليم فيه أو من متجرنا.\n'
        '4. بعد استلام المنتج والتحقق من حالته، سيتم استرداد المبلغ خلال 7-14 يوم عمل.';
  }
}

