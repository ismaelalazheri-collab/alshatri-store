// import 'package:cached_network_image/cached_network_image.dart';
// import 'package:flutter/material.dart';
// import 'package:building_materials/core/extensions/context_extension.dart';

// import '../theme/app_colors.dart';
// import 'shimmer.dart';

// class CacheImageWidget extends StatelessWidget {
//   const CacheImageWidget({
//     super.key,
//     required this.url,
//     this.height,
//     this.width,
//     this.fit,
//     this.widgetLoading,
//     this.alignment = Alignment.center,
//     this.isCircleShimmer = false,
//     this.shapeCircle = false,
//     this.tagHero,
//     this.loadingBorderAll,
//     this.errorWidget,
//   });
//   final String url;
//   final String? tagHero;
//   final double? height;
//   final double? width;
//   final BoxFit? fit;
//   final bool isCircleShimmer;
//   final Widget? widgetLoading;
//   final Widget? errorWidget;
//   final bool shapeCircle;
//   final double? loadingBorderAll;
//   final Alignment alignment;

//   @override
//   Widget build(BuildContext context) {
//     return LayoutBuilder(
//       builder: (context, constraints) {
//         final size = Size(constraints.maxWidth, constraints.maxHeight);
//         return tagHero != null ? Hero(tag: tagHero!, child: contentBody(size)) : contentBody(size);
//       },
//     );
//   }

//   Widget contentBody(Size size) {
//     return CachedNetworkImage(
//       alignment: alignment,
//       imageUrl: url,
//       height: height,
//       width: width,
//       fit: fit,
//       imageBuilder:
//           shapeCircle
//               ? (context, imageProvider) {
//                 return CircleAvatar(
//                   backgroundColor: Colors.transparent,
//                   foregroundImage: CachedNetworkImageProvider(url),
//                 );
//               }
//               : null,
//       placeholder:
//           (context, url) =>
//               widgetLoading ??
//               CustomShimmer(
//                 borderAll: loadingBorderAll,
//                 height: height ?? size.height,
//                 width: width ?? size.width,
//                 isCircle: isCircleShimmer,
//               ),
//       errorWidget: (context, url, error) {
//         return errorWidget ?? _buildErrorWidget();
//       },
//     );
//   }

//   LayoutBuilder _buildErrorWidget() {
//     return LayoutBuilder(
//       builder: (context, constraints) {
//         if (shapeCircle) {
//           return Container(
//             constraints: BoxConstraints(
//               maxHeight: constraints.maxHeight,
//               maxWidth: constraints.maxWidth,
//             ),
//             child: DecoratedBox(
//               decoration: BoxDecoration(
//                 shape: BoxShape.circle,
//                 color: context.isDark ? AppColors.darkModeBackground : const Color(0xFFD7D7D7),
//               ),
//             ),
//           );
//         } else {
//           return ColoredBox(
//             color: context.isDark ? AppColors.darkModeBackground : const Color(0xFFD7D7D7),
//           );
//         }
//       },
//     );
//   }

//   Function(BuildContext, String) placeholderWidgetFn() {
//     return (_, s) => placeholderWidget();
//   }

//   Widget placeholderWidget() {
//     return Container(color: Colors.grey.withValues(alpha: 0.1));
//   }
// }


import 'package:flutter/material.dart';
import 'package:building_materials/core/extensions/context_extension.dart';

import '../theme/app_colors.dart';
import 'shimmer.dart';

class CacheImageWidget extends StatelessWidget {
  const CacheImageWidget({
    super.key,
    required this.url,
    this.height,
    this.width,
    this.fit,
    this.widgetLoading,
    this.alignment = Alignment.center,
    this.isCircleShimmer = false,
    this.shapeCircle = false,
    this.tagHero,
    this.loadingBorderAll,
    this.errorWidget,
  });

  final String url;
  final String? tagHero;
  final double? height;
  final double? width;
  final BoxFit? fit;
  final bool isCircleShimmer;
  final Widget? widgetLoading;
  final Widget? errorWidget;
  final bool shapeCircle;
  final double? loadingBorderAll;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(
          constraints.maxWidth,
          constraints.maxHeight,
        );

        final content = contentBody(size);

        return tagHero != null
            ? Hero(tag: tagHero!, child: content)
            : content;
      },
    );
  }

  Widget contentBody(Size size) {
    Widget image = Image.network(
      url,
      height: height,
      width: width,
      fit: fit,
      alignment: alignment,

      /// 🔄 Loading (replacement of placeholder)
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;

        return widgetLoading ??
            CustomShimmer(
              borderAll: loadingBorderAll,
              height: height ?? size.height,
              width: width ?? size.width,
              isCircle: isCircleShimmer,
            );
      },

      /// ❌ Error handling (replacement of errorWidget)
      errorBuilder: (context, error, stackTrace) {
        return errorWidget ?? _buildErrorWidget();
      },
    );

    /// ⭕ Circle shape handling
    if (shapeCircle) {
      image = ClipOval(child: image);
    }

    return image;
  }

  LayoutBuilder _buildErrorWidget() {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (shapeCircle) {
          return Container(
            constraints: BoxConstraints(
              maxHeight: constraints.maxHeight,
              maxWidth: constraints.maxWidth,
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: context.isDark
                    ? AppColors.darkModeBackground
                    : const Color(0xFFD7D7D7),
              ),
            ),
          );
        } else {
          return ColoredBox(
            color: context.isDark
                ? AppColors.darkModeBackground
                : const Color(0xFFD7D7D7),
          );
        }
      },
    );
  }

  /// (Optional) fallback simple placeholder
  Function(BuildContext, String) placeholderWidgetFn() {
    return (_, s) => placeholderWidget();
  }

  Widget placeholderWidget() {
    return Container(
      color: Colors.grey.withValues(alpha: 0.1),
    );
  }
}