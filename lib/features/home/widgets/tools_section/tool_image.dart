import 'dart:math';

import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/widgets/cache_image.dart';
import 'package:building_materials/features/tools/data/tool_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ToolImage extends StatelessWidget {
  const ToolImage({
    super.key,
    required this.buildingTool,
    required this.tagHero,
    required this.enableHeroAnimation,
  });

  final ToolModel buildingTool;
  final String tagHero;
  final bool enableHeroAnimation;
  @override
  Widget build(BuildContext context) {
    return !enableHeroAnimation
        ? _buildImage(context)
        : Hero(
            tag: tagHero,
            flightShuttleBuilder: (BuildContext context, Animation<double> animation, _, __, ___) {
              final rotationAnimation = Tween<double>(
                begin: pi * 2,
                end: pi,
              ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOut));

              final flipAnimation = Tween<double>(begin: 0, end: pi).animate(
                CurvedAnimation(
                  parent: animation,
                  curve: const Interval(0.3, 1, curve: Curves.easeOut),
                ),
              );

              return Material(
                color: Colors.transparent,
                child: AnimatedBuilder(
                  animation: animation,
                  builder: (context, child) {
                    return Transform(
                      transform: Matrix4.identity()
                        ..setEntry(3, 2, 0.001)
                        ..rotateZ(rotationAnimation.value)
                        ..rotateX(flipAnimation.value),
                      alignment: Alignment.center,
                      child: Transform.flip(
                        flipX: animation.value > 0.5,
                        child: _buildImage(context),
                      ),
                    );
                  },
                ),
              );
            },
            child: Transform.rotate(angle: pi * 2, child: _buildImage(context)),
          );
  }

  Widget _buildImage(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16.r),
      child: CacheImageWidget(
        url: buildingTool.images.first,
        loadingBorderAll: 16.r,
        width: context.width,
        fit: BoxFit.cover,
      ),
    );
  }
}
