import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/theme/app_colors.dart';
import 'package:building_materials/core/theme/theme.dart';
import 'package:building_materials/core/widgets/custom_text_form_field.dart';
import 'package:building_materials/features/services/data/models/work_type.dart';
import 'package:building_materials/features/services/presentation/bloc/service_images_cubit.dart';
import 'package:building_materials/features/services/presentation/bloc/services_cubit.dart';
import 'package:building_materials/features/services/presentation/views/widgets/service_images_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ServiceForm extends StatelessWidget {
  const ServiceForm({
    super.key,
    required this.imagesCubit,
    required this.servicesCubit,
    required this.onSubmit,
    required this.isEditing,
  });

  final ServiceImagesCubit imagesCubit;
  final ServicesCubit servicesCubit;
  final VoidCallback onSubmit;
  final bool isEditing;

  static final _fieldFill = AppColors.background;
  static final _fieldRadius = BorderRadius.circular(10.r);

  @override
  Widget build(BuildContext context) {
    final borderSide = BorderSide(color: AppColors.grey.withValues(alpha: 0.12), width: 1);
    final outlineBorder = OutlineInputBorder(borderRadius: _fieldRadius, borderSide: borderSide);
    final focusedBorder = OutlineInputBorder(
      borderRadius: _fieldRadius,
      borderSide: BorderSide(color: AppColors.kPrimaryColor400, width: 1.2),
    );

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(defaultPadding.w, 12.h, defaultPadding.w, 16.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _ServiceFormBanner(),
                SizedBox(height: 16.h),
                Container(
                  padding: EdgeInsets.all(16.w),
                  decoration: BoxDecoration(
                    color: context.themeData.cardColor,
                    borderRadius: BorderRadius.circular(16.r),
                    border: Border.all(color: AppColors.grey.withValues(alpha: 0.08)),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.cardShadow.withValues(alpha: 0.12),
                        blurRadius: 16.r,
                        offset: Offset(0, 6.h),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const _FieldLabel('اسم الخدمة'),
                      SizedBox(height: 8.h),
                      CustomTextFormField(
                        controller: servicesCubit.titleController,
                        maxLength: 100,
                        hintText: 'مثلاً: صيانة أنظمة التبريد',
                        fillColor: _fieldFill,
                        borderRadius: _fieldRadius,
                        enabledBorder: outlineBorder,
                        keyboardType: TextInputType.text,
                        textInputAction: TextInputAction.next,
                        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
                        validator: (_) => servicesCubit.validateTitle(),
                      ),
                      SizedBox(height: 16.h),
                      const _FieldLabel('نوع العمل'),
                      SizedBox(height: 8.h),
                      ValueListenableBuilder<WorkType>(
                        valueListenable: servicesCubit.workTypeNotifier,
                        builder: (context, value, _) {
                          return DropdownButtonFormField<WorkType>(
                            key: ValueKey(value),
                            initialValue: value,
                            isExpanded: true,
                            dropdownColor: context.themeData.cardColor,
                            borderRadius: BorderRadius.circular(12.r),
                            icon: Icon(
                              Icons.keyboard_arrow_down_rounded,
                              color: AppColors.kPrimaryColor500,
                              size: 22.w,
                            ),
                            decoration: InputDecoration(
                              filled: true,
                              fillColor: _fieldFill,
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 14.w,
                                vertical: 14.h,
                              ),
                              enabledBorder: outlineBorder,
                              focusedBorder: focusedBorder,
                              errorBorder: outlineBorder.copyWith(
                                borderSide: BorderSide(color: AppColors.errorDeepColor, width: 1),
                              ),
                            ),
                            hint: Text(
                              'اختر التخصص...',
                              style: context.textTheme.bodyMedium?.copyWith(
                                color: AppColors.grey.withValues(alpha: 0.55),
                              ),
                            ),
                            items: WorkType.values
                                .map(
                                  (type) => DropdownMenuItem(
                                    value: type,
                                    child: Text(type.titleAr, style: context.textTheme.bodyMedium),
                                  ),
                                )
                                .toList(),
                            onChanged: (newValue) {
                              if (newValue == null) return;
                              servicesCubit.workTypeNotifier.value = newValue;
                            },
                          );
                        },
                      ),
                      SizedBox(height: 16.h),
                      const _FieldLabel('رقم الهاتف'),
                      SizedBox(height: 8.h),
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              alignment: Alignment.center,
                              constraints: BoxConstraints(minWidth: 58.w),
                              margin: EdgeInsets.only(right: 10.w),
                              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 13.h),
                              decoration: BoxDecoration(
                                color: _fieldFill,
                                borderRadius: _fieldRadius,
                                border: Border.all(
                                  color: AppColors.grey.withValues(alpha: 0.12),
                                  width: 1,
                                ),
                              ),
                              child: Text(
                                '+966',
                                style: context.textTheme.bodyMedium?.copyWith(
                                  color: AppColors.black.withValues(alpha: 0.85),
                                ),
                              ),
                            ),
                            Expanded(
                              child: CustomTextFormField(
                                controller: servicesCubit.phoneController,
                                hintText: '05XXXXXXXX',
                                fillColor: _fieldFill,
                                borderRadius: _fieldRadius,
                                enabledBorder: outlineBorder,
                                keyboardType: TextInputType.number,
                                textInputAction: TextInputAction.next,
                                padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                  LengthLimitingTextInputFormatter(10),
                                ],
                                validator: (_) => servicesCubit.validatePhone(),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 16.h),
                      const _FieldLabel('وصف الخدمة'),
                      SizedBox(height: 8.h),
                      CustomTextFormField(
                        controller: servicesCubit.descriptionController,
                        hintText: 'اشرح بالتفصيل ما الذي يميز خدمتك عن البقية...',
                        fillColor: _fieldFill,
                        borderRadius: _fieldRadius,
                        enabledBorder: outlineBorder,
                        keyboardType: TextInputType.multiline,
                        textInputAction: TextInputAction.newline,
                        maxLines: 6,
                        textAlignVertical: TextAlignVertical.top,
                        padding: EdgeInsets.fromLTRB(14.w, 14.h, 14.w, 14.h),
                        validator: (_) => servicesCubit.validateDescription(),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 18.h),
                ServiceImagesPicker(cubit: imagesCubit),
                SizedBox(height: 16.h),
                const _TermsNotice(),
                SizedBox(height: 100.h),
              ],
            ),
          ),
        ),
        SafeArea(
          top: false,
          minimum: EdgeInsets.fromLTRB(defaultPadding.w, 8.h, defaultPadding.w, 12.h),
          child: BlocBuilder<ServicesCubit, ServicesState>(
            bloc: servicesCubit,
            buildWhen: (previous, current) =>
                current is AddServiceLoadingState ||
                current is AddServiceSuccessState ||
                current is AddServiceErrorState ||
                current is UpdateServiceLoadingState ||
                current is UpdateServiceSuccessState ||
                current is UpdateServiceErrorState,
            builder: (context, state) {
              final isLoading =
                  state is AddServiceLoadingState || state is UpdateServiceLoadingState;

              return SizedBox(
                width: double.infinity,
                height: 52.h,
                child: ElevatedButton(
                  onPressed: isLoading ? null : onSubmit,
                  style: ElevatedButton.styleFrom(
                    elevation: 0,
                    backgroundColor: AppColors.kPrimaryColor600,
                    foregroundColor: AppColors.white,
                    disabledBackgroundColor: AppColors.kPrimaryColor600.withValues(alpha: 0.65),
                    disabledForegroundColor: AppColors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14.r)),
                  ),
                  child: isLoading
                      ? SizedBox(
                          width: 24.w,
                          height: 24.w,
                          child: const CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: AppColors.white,
                          ),
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: EdgeInsets.all(4.r),
                              decoration: const BoxDecoration(
                                color: AppColors.white,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(Icons.check, size: 16.w, color: AppColors.kPrimaryColor600),
                            ),
                            SizedBox(width: 10.w),
                            Text(
                              isEditing ? 'حفظ التعديلات' : 'حفظ ونشر الخدمة',
                              style: context.textTheme.titleSmall?.copyWith(
                                color: AppColors.white,
                                fontFamily: defaultFontFamilyMedium,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerRight,
      child: Text(
        text,
        style: context.textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w600,
          color: AppColors.black.withValues(alpha: 0.85),
        ),
      ),
    );
  }
}

class _ServiceFormBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16.r),
      child: Container(
        height: 132.h,
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: [
              AppColors.kPrimaryColor500,
              AppColors.kPrimaryColor400,
              AppColors.kPrimaryColor300.withValues(alpha: 0.9),
            ],
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              left: -20.w,
              bottom: -16.h,
              child: Icon(
                Icons.tablet_mac_rounded,
                size: 110.w,
                color: AppColors.white.withValues(alpha: 0.12),
              ),
            ),
            Positioned(
              right: 16.w,
              left: 16.w,
              bottom: 18.h,
              child: Text(
                'ابدأ رحلتك المهنية، صمّم حضورك الرقمي',
                textAlign: TextAlign.right,
                style: context.textTheme.titleMedium?.copyWith(
                  color: AppColors.white,
                  fontWeight: FontWeight.w600,
                  height: 1.35,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TermsNotice extends StatelessWidget {
  const _TermsNotice();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
      decoration: BoxDecoration(
        color: AppColors.kPrimaryColor50,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColors.kPrimaryColor200.withValues(alpha: 0.6), width: 1),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline_rounded, color: AppColors.kPrimaryColor500, size: 22.w),
          SizedBox(width: 10.w),
          Expanded(
            child: Text(
              'بمجرد النقر على حفظ، أنت توافق على شروط وأحكام المنصة الخاصة بجودة الخدمات المهنية.',
              textAlign: TextAlign.right,
              style: context.textTheme.bodySmall?.copyWith(
                color: AppColors.kPrimaryColor500,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
