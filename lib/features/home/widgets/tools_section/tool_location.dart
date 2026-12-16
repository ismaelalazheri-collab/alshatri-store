import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:building_materials/core/constants/assets_constants.dart';
import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/theme/theme.dart';

class ToolLocation extends StatelessWidget {
  const ToolLocation({super.key, required this.location});
  final String location;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        SvgPicture.asset(
          ImagesConstants.location,
          height: defaultIconSize.w - 10,
          width: defaultIconSize.w - 10,
          colorFilter: ColorFilter.mode(
            context.textTheme.bodySmall!.color!,
            BlendMode.srcIn,
          ),
        ),
        SizedBox(width: 1.w),
        Expanded(
          child: Text(
            location,
            style: context.textTheme.bodySmall,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
