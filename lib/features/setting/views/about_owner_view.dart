import 'package:building_materials/core/constants/app_icons.dart';
import 'package:building_materials/core/constants/assets_constants.dart';
import 'package:building_materials/core/constants/default_settings.dart';
import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/services/launch_uri.dart';
import 'package:building_materials/core/theme/app_colors.dart';
import 'package:building_materials/core/widgets/base_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AboutOwnerView extends StatelessWidget {
  const AboutOwnerView({super.key});

  static const double _pagePadding = 20.0;
  static const double _sectionSpacing = 24.0;
  static const String _ownerName = 'علي بن سعود بن نور الشاطري المطيري';
  static const String _role1 = 'رئيس مجلس إدارة شركة علي الشاطري التجارية';
  static const String _role2 = 'قطاع الأدوات الكهربائية والإنشائية';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: BaseAppBar(
        size: const Size.fromHeight(kToolbarHeight),
        title: Text(
          'عن المالك',
          style: context.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: AppColors.black,
          ),
        ),
        backgroundColor: AppColors.white,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: _pagePadding),
          child: Column(
            children: [
              SizedBox(height: 24.h),
              _buildProfileHeader(context),
              SizedBox(height: _sectionSpacing.h),
              _buildContactButton(context),
              // SizedBox(height: _sectionSpacing.h),
              // _buildStatsCards(context),
              SizedBox(height: _sectionSpacing.h),
              _buildProfessionalBiography(context),
              SizedBox(height: _sectionSpacing.h),
              _buildAreasOfExpertise(context),
              SizedBox(height: _sectionSpacing.h),
              // _buildCompanySection(context),
              SizedBox(height: _sectionSpacing.h),
              _buildFooter(context),
              SizedBox(height: 32.h),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileHeader(BuildContext context) {
    return Column(
      children: [
        Stack(
          alignment: Alignment.bottomLeft,
          children: [
            Container(
              width: 150.w,
              height: 150.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.kPrimaryColor200.withValues(alpha: 0.6),
                  width: 3,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.grey.withValues(alpha: 0.2),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ClipOval(
                child: Image.asset(
                  ImagesConstants.ownerImage,
                  fit: BoxFit.cover,
                  width: 150.w,
                  height: 150.w,
                ),
              ),
            ),
            Positioned(
              right: 0,
              bottom: 10.h,
              child: Container(
                width: 32.w,
                height: 32.w,
                decoration: BoxDecoration(
                  color: AppColors.kPrimaryColor400,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.verified, color: AppColors.white, size: 20.sp),
              ),
            ),
          ],
        ),
        SizedBox(height: 16.h),
        Text(
          _ownerName,
          textAlign: TextAlign.center,
          style: context.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: AppColors.black,
            fontSize: 20.sp,
          ),
        ),
        SizedBox(height: 8.h),
        Text(
          _role1,
          textAlign: TextAlign.center,
          style: context.textTheme.bodyLarge?.copyWith(
            color: AppColors.kPrimaryColor400,
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: 4.h),
        Text(
          _role2,
          textAlign: TextAlign.center,
          style: context.textTheme.bodyLarge?.copyWith(
            color: AppColors.kPrimaryColor400,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildContactButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: FilledButton.icon(
        onPressed: () => LaunchUri().launchWhatsApp(DefaultSettings.companyWhatsappOwner),
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.kPrimaryColor400,
          foregroundColor: AppColors.white,
          padding: EdgeInsets.symmetric(vertical: 14.h),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
        ),
        icon: Icon(AppIcons.email, color: AppColors.white, size: 22.sp),
        label: Text(
          'تواصل مع المالك',
          style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  Widget _buildProfessionalBiography(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.business_center_outlined, size: 22.sp, color: AppColors.black),
            SizedBox(width: 8.w),
            Text(
              'عن المالك',
              style: context.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.black,
              ),
            ),
          ],
        ),
        SizedBox(height: 12.h),
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            color: AppColors.grey.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(12.r),
          ),
          child: Text(
            'يقود علي المطيري قطاع الأدوات الكهربائية والإنشائية برؤية واضحة والتزام استراتيجي بالجودة والابتكار. '
            'شارك في قيادة مشاريع بنية تحتية كبرى وتطوير حلول متكاملة تلبي احتياجات السوق. '
            'يؤمن ببناء شراكات طويلة الأمد مع العملاء والموردين، مع التركيز على النمو المستدام والتميز في الأداء. '
            'سمعته في السوق الإقليمي مبنية على الثقة والاحترافية والوفاء بالوعود.',
            textAlign: TextAlign.justify,
            style: context.textTheme.bodyMedium?.copyWith(
              color: AppColors.black.withValues(alpha: 0.87),
              height: 1.6,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAreasOfExpertise(BuildContext context) {
    final items = [
      (
        title: 'التطوير الإنشائي',
        description: 'إدارة المشاريع الضخمة والحلول الهندسية',
        icon: Icons.engineering_outlined,
      ),
      (
        title: 'أنظمة الطاقة والكهرباء',
        description: 'توريد وتطوير أحدث التقنيات الكهربائية',
        icon: Icons.bolt_outlined,
      ),
      (
        title: 'التخطيط الاستراتيجي',
        description: 'رسم خرائط الطريق لنمو الشركات والصناعات',
        icon: Icons.timeline_outlined,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'مجالات الخبرة',
          style: context.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: AppColors.black,
          ),
        ),
        SizedBox(height: 12.h),
        ...items.map(
          (e) => Padding(
            padding: EdgeInsets.only(bottom: 12.h),
            child: _buildExpertiseCard(title: e.title, description: e.description, icon: e.icon),
          ),
        ),
      ],
    );
  }

  Widget _buildExpertiseCard({
    required String title,
    required String description,
    required IconData icon,
  }) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.grey.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: AppColors.grey.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.bold,
                    color: AppColors.black,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  description,
                  style: TextStyle(fontSize: 13.sp, color: AppColors.grey),
                ),
              ],
            ),
          ),
          Container(
            width: 48.w,
            height: 48.w,
            decoration: BoxDecoration(
              color: AppColors.kPrimaryColor50,
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Icon(icon, color: AppColors.kPrimaryColor400, size: 26.sp),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter(BuildContext context) {
    return Column(
      children: [
        SizedBox(height: 12.h),
        Text(
          '© 2026 جميع الحقوق محفوظة لعلي المطيري',
          style: TextStyle(fontSize: 12.sp, color: AppColors.grey),
        ),
      ],
    );
  }
}
