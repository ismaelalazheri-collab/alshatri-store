import 'package:building_materials/core/constants/app_icons.dart';
import 'package:building_materials/core/constants/default_settings.dart';
import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/services/launch_uri.dart';
import 'package:building_materials/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ContactSales extends StatelessWidget {
  const ContactSales({super.key});

  @override
  Widget build(BuildContext context) {
    bool isContacted = false;
    return StatefulBuilder(
      builder: (context, setState) {
        return isContacted == true
            ? const SizedBox.shrink()
            : FractionallySizedBox(
                widthFactor: 1.2,
                child: ColoredBox(
                  color: AppColors.kPrimaryColor,
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 40.w, vertical: 10.h),
                    child: InkWell(
                      onTap: () {
                        LaunchUri().launchWhatsApp(DefaultSettings.supportPhoneNumber);
                      },
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'تواصل مع إدارة مبيعات المشاريع (اضغط هنا)',
                            style: context.textTheme.bodyMedium?.copyWith(color: AppColors.white),
                          ),
                          IconButton(
                            onPressed: () {
                              setState(() {
                                isContacted = !isContacted;
                              });
                            },
                            icon: Icon(AppIcons.close, size: 15.w, color: AppColors.white),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
      },
    );
  }
}
