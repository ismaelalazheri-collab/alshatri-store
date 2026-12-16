import 'package:building_materials/core/constants/default_settings.dart';
import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/features/setting/widgets/terms_and_privacy_titles_and_sub_titles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class PrivacyPolicyWidget extends StatelessWidget {
  const PrivacyPolicyWidget({super.key});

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
              text: 'يلتزم',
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
                      'بحماية خصوصية مستخدميها. توضح سياسة الخصوصية هذه كيفية جمع واستخدام المعلومات الشخصية.',
                  style: context.textTheme.bodyLarge,
                ),
              ],
            ),
          ),
          const TermsAndPrivacyTitlesAndSubTitles(
            title: '1. المعلومات التي نجمعها',
            subtitles: [
              'معلومات الحساب: الاسم، رقم الهاتف، البريد الإلكتروني، صورة الملف الشخصي.',
              'معلومات المنتجات: تفاصيل المنتجات التي يضيفها التجار.',
              'تفاعلات المستخدم: الإعجابات، التعليقات، والبحث عن المنتجات.',
            ],
          ),
          const TermsAndPrivacyTitlesAndSubTitles(
            title: '2. كيفية استخدام المعلومات',
            subtitles: [
              'نستخدم المعلومات لتوفير خدمات التطبيق، مثل تسهيل التواصل بين العملاء والتجار.',
              'نستخدم المعلومات لتحسين تجربة المستخدم وتقديم محتوى مخصص.',
            ],
          ),
          const TermsAndPrivacyTitlesAndSubTitles(
            title: '3. مشاركة المعلومات',
            subtitles: [
              'لا نشارك معلوماتك الشخصية مع أطراف ثالثة دون موافقتك، إلا في الحالات التي يقتضيها القانون.',
              'يمكن مشاركة معلومات المنتجات والعروض مع جميع المستخدمين.',
            ],
          ),
          const TermsAndPrivacyTitlesAndSubTitles(
            title: '4. حماية المعلومات',
            subtitles: [
              'نستخدم تقنيات أمان متقدمة لحماية معلوماتك الشخصية.',
              'ومع ذلك، لا يمكن ضمان أمان كامل للمعلومات المنقولة عبر الإنترنت.',
            ],
          ),
          const TermsAndPrivacyTitlesAndSubTitles(
            title: '5. حقوق المستخدم',
            subtitles: ['يمكنك طلب الوصول إلى معلوماتك الشخصية أو تصحيحها أو حذفها في أي وقت.'],
          ),
          const TermsAndPrivacyTitlesAndSubTitles(
            title: '6. التغييرات على سياسة الخصوصية',
            subtitles: [
              'نحتفظ بالحق في تعديل سياسة الخصوصية في أي وقت. سيتم إعلامك بأي تغييرات جوهرية.',
            ],
          ),
        ],
      ),
    );
  }
}
