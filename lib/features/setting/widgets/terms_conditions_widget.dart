import 'package:building_materials/core/constants/default_settings.dart';
import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/features/setting/widgets/terms_and_privacy_titles_and_sub_titles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class TermsConditionsWidget extends StatelessWidget {
  const TermsConditionsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 10.h,
        children: [
          RichText(
            textAlign: TextAlign.start,
            text: TextSpan(
              text: 'مرحبًا بكم في تطبيق',
              style: context.textTheme.bodyLarge,
              children: [
                WidgetSpan(child: SizedBox(width: 5.w)),
                TextSpan(
                  text: DefaultSettings.appName,
                  style: context.textTheme.bodyLarge?.copyWith(
                    color: context.themeData.primaryColor,
                    fontSize: 18.sp,
                  ),
                ),
                WidgetSpan(child: SizedBox(width: 5.w)),
                TextSpan(
                  text:
                      'يرجى قراءة شروط الخدمة هذه بعناية قبل استخدام التطبيق. باستخدامك للتطبيق، فإنك توافق على الالتزام بهذه الشروط والأحكام. إذا لم توافق على هذه الشروط، يرجى عدم استخدام التطبيق.',
                  style: context.textTheme.bodyLarge,
                ),
              ],
            ),
          ),
          const TermsAndPrivacyTitlesAndSubTitles(
            isTermsPage: true,
            title: '1. وصف الخدمة',
            subtitles: [
              'يربط تطبيق ${DefaultSettings.appName} بين العملاء والتجار لتسهيل عملية بيع وشراء أدوات البناء.',
              'يمكن للتجار إضافة منتجاتهم وتعديلها أو حذفها، كما يمكنهم نشر عروض لعرض منتجاتهم وميزاتها.',
              'يمكن للعملاء تصفح المنتجات، والبحث عنها، والفرز حسب السعر أو القسم، والتفاعل مع العروض، والتواصل مع التجار.',
            ],
          ),
          const TermsAndPrivacyTitlesAndSubTitles(
            isTermsPage: true,
            title: '2. إنشاء الحساب',
            subtitles: [
              'يجب على المستخدمين إنشاء حساب للاستفادة من خدمات التطبيق.',
              'يجب تقديم معلومات دقيقة وصحيحة عند إنشاء الحساب.',
              'أنت مسؤول عن الحفاظ على سرية معلومات حسابك وكلمة المرور.',
            ],
          ),
          const TermsAndPrivacyTitlesAndSubTitles(
            isTermsPage: true,
            title: '3. مسؤوليات المالك (التاجر)',
            subtitles: [
              'يتحمل المالك المسؤولية الكاملة عن دقة المعلومات المقدمة حول المنتجات والأسعار.',
              'يجب على المالك الالتزام بالقوانين المحلية والدولية فيما يتعلق بالبيع والتسويق.',
              'يحق للتطبيق حذف أو تعديل أي منتج أو عروض ينتهك سياسات التطبيق.',
            ],
          ),
          const TermsAndPrivacyTitlesAndSubTitles(
            isTermsPage: true,
            title: '4. مسؤوليات العميل',
            subtitles: [
              'يجب على العميل استخدام التطبيق لأغراض شرعية فقط.',
              'يحظر على العميل استخدام التطبيق لنشر محتوى مسيء أو غير قانوني.',
            ],
          ),
          const TermsAndPrivacyTitlesAndSubTitles(
            isTermsPage: true,
            title: '5. التعديلات والإيقاف',
            subtitles: [
              'يحق لإدارة التطبيق تعديل شروط الخدمة في أي وقت دون إشعار مسبق.',
              'يحق للتطبيق إيقاف أو تعليق الحسابات التي تنتهك هذه الشروط.',
            ],
          ),
          const TermsAndPrivacyTitlesAndSubTitles(
            isTermsPage: true,
            title: '6. المسؤولية القانونية',
            subtitles: [
              'التطبيق غير مسؤول عن أي خسائر أو أضرار ناتجة عن استخدام التطبيق أو التعامل مع التجار.',
              'التطبيق لا يضمن دقة المعلومات المقدمة من قبل التجار.',
            ],
          ),
        ],
      ),
    );
  }
}
