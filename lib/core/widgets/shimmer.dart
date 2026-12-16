import 'package:flutter/material.dart';
import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/theme/app_colors.dart';

import '../theme/color_hex.dart';

class CustomShimmer extends StatefulWidget {
  const CustomShimmer({
    super.key,
    this.child,
    this.isCircle = false,
    this.borderAll,
    this.borderRadius,
    this.backgroundColor,
    this.height,
    this.width,
  });
  final Widget? child;
  final bool isCircle;

  final double? borderAll;
  final Color? backgroundColor;
  final BorderRadiusGeometry? borderRadius;
  final double? height;
  final double? width;

  @override
  State<CustomShimmer> createState() => _CustomShimmerState();
}

class _CustomShimmerState extends State<CustomShimmer> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  @override
  void initState() {
    super.initState();
    _animationController = AnimationController.unbounded(vsync: this)
      ..repeat(min: -0.5, max: 1.5, period: const Duration(milliseconds: 1200));
  }

  late final Color darkColor = widget.backgroundColor ?? AppColors.darkModeBackground;

  late final darkShimmerGradient = LinearGradient(
    colors: [
      darkColor.withValues(alpha: 0.99),
      HexColor('#131822'),
      darkColor.withValues(alpha: 0.99),
    ],
    stops: const [0.1, 0.2, 0.4],
    begin: const Alignment(-1.0, -0.3),
    end: const Alignment(1.0, 0.3),
    tileMode: TileMode.clamp,
  );

  late final Color lightColor = widget.backgroundColor ?? const Color(0xFFD7D7D7);
  late final lightShimmerGradient = LinearGradient(
    colors: [
      lightColor.withValues(alpha: 0.99),
      lightColor.withValues(alpha: 0.50),
      lightColor.withValues(alpha: 0.99),
    ],
    stops: const [0.1, 0.3, 0.4],
    begin: const Alignment(-1.0, -0.3),
    end: const Alignment(1.0, 0.3),
    tileMode: TileMode.clamp,
  );
  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animationController,
      builder: (BuildContext context, Widget? child) {
        final animationValue = _animationController.value;
        bool localChild = widget.child == null ? true : false;
        return Container(
          height: localChild ? widget.height : null,
          width: localChild ? widget.width : null,
          decoration: BoxDecoration(
            borderRadius: getRadius(),
            shape: widget.isCircle == true ? BoxShape.circle : BoxShape.rectangle,
            gradient: _getGradient(context, animationValue),
          ),
          child: widget.child,
        );
      },
    );
  }

  LinearGradient _getGradient(BuildContext context, double animationValue) {
    if (context.isDark) {
      return LinearGradient(
        colors: darkShimmerGradient.colors,
        stops: darkShimmerGradient.stops,
        begin: darkShimmerGradient.begin,
        end: darkShimmerGradient.end,
        transform: _SlidingGradientTransform(
          slidePercent: animationValue,
        ),
      );
    }

    return LinearGradient(
      colors: lightShimmerGradient.colors,
      stops: lightShimmerGradient.stops,
      begin: lightShimmerGradient.begin,
      end: lightShimmerGradient.end,
      transform: _SlidingGradientTransform(
        slidePercent: animationValue,
      ),
    );
  }

  BorderRadiusGeometry? getRadius() {
    return widget.isCircle == true
        ? null
        : widget.borderRadius ?? BorderRadius.circular(widget.borderAll ?? 10);
  }
}

class _SlidingGradientTransform extends GradientTransform {
  const _SlidingGradientTransform({required this.slidePercent});
  final double slidePercent;

  @override
  Matrix4? transform(Rect bounds, {TextDirection? textDirection}) {
    return Matrix4.translationValues(bounds.width * slidePercent, 0.0, 0.0);
  }
}
