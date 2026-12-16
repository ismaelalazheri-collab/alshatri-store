import 'package:flutter/material.dart';

import 'box_decoration.dart';

class CustomShaderMask extends StatelessWidget {
  const CustomShaderMask({super.key, required this.child, this.iconGradient});
  final Widget child;
  final Gradient? iconGradient;
  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback: (Rect bounds) =>
          iconGradient?.createShader(bounds) ?? AppLinearGradient.iconGradient.createShader(bounds),
      child: child,
    );
  }
}
