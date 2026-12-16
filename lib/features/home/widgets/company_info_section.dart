import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/theme/theme.dart';
import 'package:building_materials/features/home/data/models/company_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import '../../../core/constants/app_icons.dart';
import '../../../core/constants/assets_constants.dart';
import '../../../core/constants/default_settings.dart';
import '../../../core/services/launch_uri.dart';
import '../../../core/theme/app_colors.dart';

class CompanyInfoSection extends StatelessWidget {
  const CompanyInfoSection({super.key});

  @override
  Widget build(BuildContext context) {
    final company = CompanyModel.companyModel;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildCompanyName(context, company),
        _buildCompanyDescription(context, company),
        SizedBox(height: defaultPadding.h),
        _buildSocialMediaButtons(context),
      ],
    );
  }

  Widget _buildCompanyName(BuildContext context, CompanyModel company) {
    return Text(
      company.name,
      style: context.textTheme.titleLarge?.copyWith(color: AppColors.kPrimaryColor),
    );
  }

  Widget _buildCompanyDescription(BuildContext context, CompanyModel company) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Text(
        company.description,
        textAlign: TextAlign.center,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: context.textTheme.bodyLarge?.copyWith(color: AppColors.gray800),
      ),
    );
  }

  Widget _buildSocialMediaButtons(BuildContext context) {
    double iconSize = 27.0.w; // Unified icon size

    return Wrap(
      spacing: 5.w,
      runSpacing: 8.h,
      alignment: WrapAlignment.center,
      children: [
        _buildSocialIcon(
          context,
          iconPath: ImagesConstants.tiktok,
          size: 25.w,
          onTap: () => _launchUrl(DefaultSettings.companyTiktokUrl),
        ),
        _buildSocialIcon(
          context,
          iconPath: ImagesConstants.snapchat,
          size: 25.w,
          onTap: () => _launchUrl(DefaultSettings.companySnapchatUrl),
        ),
        _buildSocialIcon(
          context,
          iconPath: ImagesConstants.twitter,
          size: 25.w,
          onTap: () => _launchUrl(DefaultSettings.companyTwitterUrl),
        ),
        _buildSocialIcon(
          context,
          iconPath: ImagesConstants.instagram,
          size: iconSize,
          onTap: () => _launchUrl(DefaultSettings.companyInstagramUrl),
        ),
        _buildActionIcon(
          context,
          icon: AppIcons.call,
          size: iconSize,
          onTap: () => LaunchUri().makePhoneCall(DefaultSettings.companyPhoneNumber),
        ),
        _buildActionIcon(
          context,
          icon: AppIcons.email,
          size: iconSize,
          onTap: () => LaunchUri().launchEmail(),
        ),
      ],
    );
  }

  Widget _buildSocialIcon(
    BuildContext context, {
    required String iconPath,
    required double size,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10.r),
      child: _SocialIconContainer(
        child: SvgPicture.asset(
          iconPath,
          height: size.w,
          width: size.w,
          colorFilter: ColorFilter.mode(context.themeData.primaryColor, BlendMode.srcIn),
        ),
      ),
    );
  }

  Widget _buildActionIcon(
    BuildContext context, {
    required IconData icon,
    required double size,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10.r),
      child: _SocialIconContainer(
        child: Icon(icon, size: size.w, color: context.themeData.primaryColor),
      ),
    );
  }

  Future<void> _launchUrl(String url) async {
    await LaunchUri().customLaunchUrl(Uri.parse(url));
  }
}

class _SocialIconContainer extends StatelessWidget {
  final Widget child;

  const _SocialIconContainer({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(padding: EdgeInsets.all(4.w), child: child);
  }
}
