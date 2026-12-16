import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/features/tools/cubit/tools_cubit.dart';
import 'package:building_materials/features/tools/views/widgets/tool_search_suggestions.dart';

class ToolSearchFromField extends StatefulWidget {
  static const double _maxWidth = 400.0;
  static const double _defaultIconSize = 24.0;
  static const double _defaultBorderRadius = 8.0;

  final SearchController searchController;
  final String hintText;
  final IconData icon;
  final ToolsCubit toolsCubit;
  const ToolSearchFromField({
    super.key,
    required this.searchController,
    required this.toolsCubit,
    this.hintText = 'البحث عن إداة',
    this.icon = Icons.search,
  });

  @override
  State<ToolSearchFromField> createState() => _ToolSearchFromFieldState();
}

class _ToolSearchFromFieldState extends State<ToolSearchFromField> {
  @override
  void initState() {
    super.initState();
    SystemChannels.textInput.invokeMethod('TextInput.hide'); // hide keyboard
    FocusManager.instance.primaryFocus?.unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.themeData;
    final textTheme = context.textTheme;

    return KeyboardListener(
      autofocus: true,
      focusNode: FocusNode(),
      child: SearchAnchor.bar(
        searchController: widget.searchController,
        barOverlayColor: const WidgetStatePropertyAll(
          Colors.transparent,
        ),
        barBackgroundColor: WidgetStatePropertyAll(theme.cardColor),
        viewBackgroundColor: theme.cardColor,
        barPadding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(horizontal: 7.5),
        ),
        barElevation: const WidgetStatePropertyAll(0),
        textInputAction: TextInputAction.done,
        barLeading: _buildIcon(widget.icon, textTheme),
        barTextStyle: WidgetStateProperty.all(textTheme.bodyMedium),
        barHintText: widget.hintText,
        barHintStyle: WidgetStateProperty.all(textTheme.bodyMedium),
        constraints: BoxConstraints(
          maxWidth: ToolSearchFromField._maxWidth.w,
          minHeight: 50.h,
        ),
        viewLeading: _buildIcon(widget.icon, textTheme),
        viewHeaderTextStyle: textTheme.bodyMedium,
        viewHintText: widget.hintText,
        viewHeaderHintStyle: textTheme.bodyMedium,
        viewHeaderHeight: 50.h,
        viewShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(
            ToolSearchFromField._defaultBorderRadius.r,
          ),
        ),
        barShape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(
              ToolSearchFromField._defaultBorderRadius.r,
            ),
          ),
        ),
        viewConstraints: BoxConstraints(
          maxWidth: ToolSearchFromField._maxWidth.w,
          maxHeight: 300.h,
        ),
        viewElevation: 100.h,
        dividerColor: context.customColors?.dividerColor,
        isFullScreen: false,
        suggestionsBuilder: (
          BuildContext customContext,
          SearchController controller,
        ) {
          return ToolSearchSuggestions.buildSuggestions(
            context: context,
            customContext: customContext,
            controller: controller,
            textTheme: textTheme,
            toolsCubit: widget.toolsCubit,
          );
        },
      ),
    );
  }

  Widget _buildIcon(IconData icon, TextTheme textTheme) {
    return Icon(
      icon,
      color: textTheme.bodySmall?.color,
      size: ToolSearchFromField._defaultIconSize + 5.w,
    );
  }
}
