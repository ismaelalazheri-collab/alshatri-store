import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/theme/app_colors.dart';
import 'package:building_materials/core/widgets/base_app_bar.dart';
import 'package:building_materials/features/setting/data/company_pdf_model.dart';
import 'package:building_materials/features/setting/views/pdf_viewer_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constants/app_icons.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/box_decoration.dart';

class CompanyInfoView extends StatelessWidget {
  const CompanyInfoView({super.key});

  @override
  Widget build(BuildContext context) {
    final pdfs = CompanyPdfModel.getCompanyPdfs();

    return Scaffold(
      appBar: BaseAppBar(
        size: const Size.fromHeight(kToolbarHeight),
        title: Text('عن الشركة', style: context.textTheme.titleLarge),
      ),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.all(defaultPadding.w),
          children: [
            Text(
              'مستندات الشركة',
              style: context.textTheme.titleLarge?.copyWith(
                fontSize: 20.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 16.h),
            ...pdfs.map((pdf) => _buildPdfCard(context, pdf)),
          ],
        ),
      ),
    );
  }

  Widget _buildPdfCard(BuildContext context, CompanyPdfModel pdf) {
    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15.r),
        color: context.isDark ? null : context.themeData.cardColor,
        gradient: context.isDark ? AppLinearGradient.newGradient : null,
        border: Border.all(color: AppColors.grey.withValues(alpha: 0.1), width: 1),
        boxShadow: [
          if (context.isDark)
            BoxShadow(color: Colors.black.withValues(alpha: 0.2), blurRadius: 6.0)
          else
            BoxShadow(
              color: AppColors.grey.withValues(alpha: 0.2),
              offset: const Offset(1.1, 1.1),
              blurRadius: 10.0,
            ),
        ],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(15.r),
        onTap: () {
          Navigator.push(context, MaterialPageRoute(builder: (context) => PdfViewerView(pdf: pdf)));
        },
        child: Padding(
          padding: EdgeInsets.all(16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(12.w),
                    decoration: BoxDecoration(
                      color: AppColors.kPrimaryColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                    child: Icon(
                      AppIcons.documentPdfFill,
                      color: AppColors.kPrimaryColor,
                      size: 24.sp,
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          pdf.title,
                          style: context.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          pdf.description,
                          style: context.textTheme.bodySmall?.copyWith(color: AppColors.grey),
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  Icon(AppIcons.back, color: AppColors.grey, size: 20.sp),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
