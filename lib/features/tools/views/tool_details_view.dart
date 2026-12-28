import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/extensions/string_extension.dart';
import 'package:building_materials/core/helpers/helper_user.dart';
import 'package:building_materials/core/services/services_locator.dart';
import 'package:building_materials/core/theme/theme.dart';
import 'package:building_materials/core/widgets/cache_image.dart';
import 'package:building_materials/features/cart/cubit/cart_cubit.dart';
import 'package:building_materials/features/tools/data/sub_tool_model.dart';
import 'package:building_materials/features/tools/data/tool_model.dart';
import 'package:building_materials/features/tools/views/widgets/color_selector.dart';
import 'package:building_materials/features/tools/views/widgets/page_indicator.dart';
import 'package:building_materials/features/tools/views/widgets/sub_tool_selector.dart';
import 'package:building_materials/features/tools/views/widgets/tool_bloc_listener.dart';
import 'package:building_materials/features/tools/views/widgets/tool_container_detail.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constants/app_icons.dart';
import '../../../core/helpers/get_owner_and_contact.dart';
import '../../../core/router/routes_constants.dart';
import '../../../core/services/deep_link/share_tool_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/is_user_registered.dart';
import '../../../core/widgets/animations/animation_dialog.dart';
import '../../../core/widgets/base_app_bar.dart';
import '../../../core/widgets/custom_toast.dart';
import '../../auth/data/models/user_model.dart';
import '../../chat/data/model/product_details_model.dart';
import '../cubit/tools_cubit.dart';
import 'tool_add_or_update_view.dart';

const double creditCardAspectRatio = 1.56;

class ToolDetailsView extends StatefulWidget {
  const ToolDetailsView({
    required this.initialIndex,
    required this.tools,
    required this.pageTransitionAnimation,
    super.key,
  });
  final List<ToolModel> tools;
  final int initialIndex;
  final Animation<double> pageTransitionAnimation;

  @override
  State<ToolDetailsView> createState() => _ToolDetailsViewState();
}

class _ToolDetailsViewState extends State<ToolDetailsView> {
  late final Animation<Offset> slideAnimation;
  late final PageController pageController;
  late int activeIndex;
  final Map<int, int> _selectedImageIndices = {}; // Map to track selected image index for each tool
  final Map<int, SubToolModel?> _selectedSubTools =
      {}; // Map to track selected SubTool for each tool
  final Map<int, List<String>> _selectedColors = {}; // Map to track selected colors for each tool

  @override
  void initState() {
    super.initState();
    pageController = PageController(initialPage: widget.initialIndex, viewportFraction: 0.85);
    activeIndex = widget.initialIndex;
    // Initialize selected image index for all tools to 0
    for (int i = 0; i < widget.tools.length; i++) {
      _selectedImageIndices[i] = 0;
    }
    slideAnimation = Tween<Offset>(
      begin: const Offset(0, 1.5),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: widget.pageTransitionAnimation, curve: Curves.easeOut));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: BaseAppBar(
        size: const Size.fromHeight(kToolbarHeight),
        title: Text(widget.tools[activeIndex].name, style: context.textTheme.titleLarge),
        actions: [
          IconButton(
            tooltip: 'مشاركة',
            onPressed: () async {
              await const ShareToolService().shareTool(
                context: context,
                tool: widget.tools[activeIndex],
              );
            },
            icon: const Icon(Icons.share),
          ),
        ],
      ),
      body: ToolBlocListener(
        shouldBackToHomeView: true,
        child: Column(
          children: [
            _buildHeader(context),
            SizedBox(height: defaultPadding.h),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: defaultPadding.w),
                child: SlideTransition(
                  position: slideAnimation,
                  child: _buildToolBodyContent(widget.tools[activeIndex]),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Column(
      children: [
        SizedBox(height: defaultPadding.h),
        _buildCardsPageView(context),
        SlideTransition(
          position: slideAnimation,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: defaultPadding.w),
            child: Column(
              children: [
                PageIndicator(
                  length: widget.tools.length,
                  activeIndex: activeIndex,
                  activeColor: activeIndex > 14
                      ? AppColors.primaries.last
                      : AppColors.primaries[activeIndex],
                ),

                Row(
                  children: [
                    if (!_isAdmin(widget.tools[activeIndex].ownerId)) ...[
                      Expanded(
                        child: _buildAddToCartButton(
                          widget.tools[activeIndex],
                          _selectedSubTools[activeIndex],
                        ),
                      ),
                    ],

                    SizedBox(width: 20.h),
                    _isAdmin(widget.tools[activeIndex].ownerId)
                        ? Expanded(child: _buildDeleteAndUpdateButtons())
                        : Expanded(child: _buildContactButton(context)),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  bool _isAdmin(String ownerToolId) {
    return getIt.get<UserHelper>().getAccountType() == UserAccountTypes.manager &&
        getIt.get<FirebaseAuth>().currentUser?.uid == ownerToolId;
  }

  Widget _buildContactButton(BuildContext context) {
    return ElevatedButton(
      onPressed: () => IsUserRegistered(
        context: context,
        onTap: () => ChattingWithOwnerProduct(
          productDetailsModel: [
            ProductDetailsModel(
              productName: widget.tools[activeIndex].name,
              productPrice: widget.tools[activeIndex].price.toString(),
              productImage: widget.tools[activeIndex].images.first,
              productType: widget.tools[activeIndex].category.name,
              currency: widget.tools[activeIndex].currencyType.name,
              location: widget.tools[activeIndex].location,
            ),
          ],
          userId: widget.tools[activeIndex].ownerId,
          context: context,
        ).chattingWithOwner(),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: context.themeData.primaryColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(defaultBorderRadius.r)),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 15.0.h),
        child: Row(
          spacing: 5.w,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('تواصل', style: context.textTheme.titleLarge?.copyWith(color: AppColors.white)),
            Icon(
              Icons.keyboard_double_arrow_left_sharp,
              size: defaultIconSize.w,
              color: AppColors.white,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCardsPageView(BuildContext context) {
    final cardWidth = context.width - 16 * 2;
    return Column(
      children: [
        SizedBox(
          height: cardWidth / creditCardAspectRatio,
          child: PageView.builder(
            controller: pageController,
            itemCount: widget.tools.length,
            onPageChanged: (index) {
              setState(() {
                activeIndex = index;
                // Initialize selected image index if not exists
                if (!_selectedImageIndices.containsKey(index)) {
                  _selectedImageIndices[index] = 0;
                }
              });
            },
            itemBuilder: (context, index) {
              final tool = widget.tools[index];
              final selectedImageIndex = _selectedImageIndices[index] ?? 0;
              final selectedImageUrl = tool.images.isNotEmpty
                  ? tool.images[selectedImageIndex.clamp(0, tool.images.length - 1)]
                  : '';

              return AnimatedScale(
                scale: index == activeIndex ? 1 : 0.85,
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
                child: HeroMode(
                  enabled: index == activeIndex,
                  child: AspectRatio(
                    aspectRatio: 16 / 12,
                    child: _buildMainImage(context, selectedImageUrl, tool, index),
                  ),
                ),
              );
            },
          ),
        ),
        // Thumbnail gallery
        if (widget.tools[activeIndex].images.length > 1)
          _buildThumbnailGallery(context, widget.tools[activeIndex], activeIndex),
      ],
    );
  }

  Widget _buildMainImage(BuildContext context, String imageUrl, ToolModel tool, int toolIndex) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16.r),
      child: Hero(
        tag: 'image_${tool.id}',
        child: CacheImageWidget(
          url: imageUrl,
          loadingBorderAll: 16.r,
          width: context.width,
          fit: BoxFit.cover,
        ),
      ),
    );
  }

  Widget _buildThumbnailGallery(BuildContext context, ToolModel tool, int toolIndex) {
    final selectedImageIndex = _selectedImageIndices[toolIndex] ?? 0;

    return Container(
      height: 50.w,
      margin: EdgeInsets.only(top: 10.h),
      padding: EdgeInsets.symmetric(horizontal: defaultPadding.w),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: tool.images.length,
        itemBuilder: (context, index) {
          final isSelected = index == selectedImageIndex;
          return GestureDetector(
            onTap: () {
              setState(() {
                _selectedImageIndices[toolIndex] = index;
              });
            },
            child: Container(
              width: 50.w,
              height: 50.w,
              margin: EdgeInsets.symmetric(horizontal: 5.w),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(
                  color: isSelected ? context.themeData.primaryColor : Colors.transparent,
                  width: isSelected ? 2 : 0,
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10.r),
                child: CacheImageWidget(
                  url: tool.images[index],
                  width: 50.w,
                  height: 50.w,
                  fit: BoxFit.cover,
                  loadingBorderAll: 12.r,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildDeleteAndUpdateButtons() {
    return Row(
      children: [
        _buildActionButton('تعديل', AppIcons.editCircle, () {
          Navigator.pushNamed(
            context,
            AppRoutesConstants.addOrUpdateToolView,
            arguments: AddOrUpdateToolViewParameters(
              tool: widget.tools[activeIndex],
              imageUrl: widget.tools[activeIndex].images,
            ),
          );
        }, false),
        SizedBox(width: 10.w),
        _buildActionButton('حذف', AppIcons.delete, () {
          context.awesomeDialog(
            context: context,
            dialogType: CustomDialogType.question,
            color: AppColors.errorDeepColor,
            btnOkText: 'حذف',
            title: 'حذف الأداة',
            description: 'هل تريد حذف الأداة؟',
            btnOkOnPress: () => context.read<ToolsCubit>().deleteTool(
              toolId: widget.tools[activeIndex].id.validate(),
              toolImage: widget.tools[activeIndex].images,
            ),
          );
        }, true),
      ],
    );
  }

  Widget _buildActionButton(String label, IconData icon, VoidCallback onTap, bool isDeleteButton) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(5),
          height: 55.w,
          decoration: BoxDecoration(
            color: isDeleteButton ? AppColors.errorDeepColor : AppColors.secondColor,
            borderRadius: BorderRadius.circular(12.r),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildIconContainer(icon, isDeleteButton),
              SizedBox(width: 20.w),
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    label,
                    style: context.textTheme.bodyLarge?.copyWith(color: AppColors.white),
                  ),
                ),
              ),
              SizedBox(width: defaultPadding.w),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIconContainer(IconData icon, bool isDeleteButton) {
    return Container(
      width: 50.h,
      decoration: BoxDecoration(
        color: isDeleteButton ? AppColors.errorColor : AppColors.secondColor50,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icon, size: defaultIconSize.w - 2, color: AppColors.white),
    );
  }

  Widget _buildToolBodyContent(ToolModel buildingTool) {
    final selectedSubTool = _selectedSubTools[activeIndex];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (buildingTool.subTools != null && buildingTool.subTools!.isNotEmpty) ...[
          SizedBox(height: 20.h),
          SubToolSelector(
            subTools: buildingTool.subTools!,
            selectedSubTool: selectedSubTool,
            onSubToolSelected: (subTool) {
              setState(() {
                _selectedSubTools[activeIndex] = subTool;
              });
            },
          ),
        ],
        SizedBox(height: 30.h),

        Text('تفاصيل الأداة', style: context.textTheme.titleLarge),
        Text(buildingTool.location),
        SizedBox(height: 15.h),
        if (buildingTool.description.trim().isNotEmpty) ...[
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(defaultPadding.w),
            decoration: BoxDecoration(
              color: context.themeData.cardColor,
              borderRadius: BorderRadius.circular(defaultBorderRadius.r),
              border: Border.all(color: context.themeData.dividerColor),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('وصف المنتج', style: context.textTheme.titleMedium),
                SizedBox(height: 8.h),
                SelectableText(
                  buildingTool.description.trim(),
                  style: context.textTheme.bodyMedium?.copyWith(height: 1.7),
                ),
              ],
            ),
          ),
          SizedBox(height: 15.h),
        ],

        // Color selector if colors are available
        if (buildingTool.colors != null && buildingTool.colors!.isNotEmpty) ...[
          SizedBox(height: 20.h),
          ColorSelector(
            colors: buildingTool.colors!,
            selectedColors: _selectedColors[activeIndex] ?? [],
            onColorsChanged: (selectedColors) {
              setState(() {
                _selectedColors[activeIndex] = selectedColors;
              });
            },
          ),
          SizedBox(height: 20.h),
        ],

        ContainerToolDetail(buildingTool),

        SizedBox(height: context.padding.bottom),
      ],
    );
  }

  Widget _buildAddToCartButton(ToolModel tool, SubToolModel? selectedSubTool) {
    return BlocBuilder<CartCubit, CartState>(
      builder: (context, state) {
        return ElevatedButton(
          onPressed: () {
            final currentUserId = getIt.get<FirebaseAuth>().currentUser?.uid;
            if (currentUserId != null && tool.ownerId == currentUserId) {
              CustomToast.showErrorToast('يبدو انك المالك للمنتج');
              return;
            }
            // Check if SubTool selection is required
            if (tool.subTools != null && tool.subTools!.isNotEmpty && selectedSubTool == null) {
              CustomToast.showErrorToast('الرجاء اختيار صنف أولاً');
              return;
            }
            final selectedColors = _selectedColors[activeIndex] ?? [];
            context.read<CartCubit>().addOrder(
              tool,
              selectedSubTool: selectedSubTool,
              selectedColors: selectedColors,
            );
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text('تم إضافة المنتج للسلة بنجاح', textAlign: TextAlign.center),
                backgroundColor: AppColors.successColor,
                duration: const Duration(seconds: 2),
              ),
            );
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: context.themeData.primaryColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(defaultBorderRadius.r),
            ),
            // minimumSize: Size(double.infinity, 50.h),
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 15.0.h),
            child: Row(
              spacing: 5.w,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'أضف للسلة',
                  style: context.textTheme.titleLarge?.copyWith(color: AppColors.white),
                ),
                Icon(Icons.shopping_cart, size: defaultIconSize.w, color: AppColors.white),
              ],
            ),
          ),
        );
      },
    );
  }
}
