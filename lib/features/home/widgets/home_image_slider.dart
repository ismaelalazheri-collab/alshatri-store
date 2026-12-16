import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/services/launch_uri.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constants/assets_constants.dart';
import '../../../core/constants/default_settings.dart';
import '../../../core/theme/app_colors.dart';
import '../data/models/home_image_slider_model.dart';

class HomeImageSlider extends StatelessWidget {
  final bool showTitles;

  const HomeImageSlider({super.key, this.showTitles = false});

  @override
  Widget build(BuildContext context) {
    final images = _getSliderImages();
    return _buildCarousel(context, images, isNeverScrollable: showTitles);
  }

  List<HomeImageSliderModel> _getSliderImages() {
    if (showTitles) {
      return [
        HomeImageSliderModel(
          companySliderModel: CompanySliderModel(
            name: 'احصل على عرض أسعار مباشره',
            description: 'يمكنك الآن ارسال قائمة طلباتك بالمواصفات والكميات لفريق المبيعات',
          ),
          image: ImagesConstants.homeSlider3,
          title: '',
          subtitle: '',
          url: 'https://images.unsplash.com/photo-1501854140801-50d01698950b',
          isWhatsapp: true,
        ),
      ];
    }

    return [
      HomeImageSliderModel(
        image: ImagesConstants.homeSlider1,
        title: '',
        subtitle: '',
        url: 'https://images.pexels.com/photos/417074/pexels-photo-417074.jpeg',
        isWhatsapp: true,
      ),
      HomeImageSliderModel(
        companySliderModel: CompanySliderModel(name: '', description: ''),
        image: ImagesConstants.homeSlider2,
        title: '',
        subtitle: '',
        url: 'https://images.pexels.com/photos/1640777/pexels-photo-1640777.jpeg',
        isWhatsapp: false,
      ),
    ];
  }

  Widget _buildCarousel(
    BuildContext context,
    List<HomeImageSliderModel> sliderModel, {
    bool isNeverScrollable = false,
  }) {
    return FractionallySizedBox(
      widthFactor: 1.1,
      child: CarouselSlider.builder(
        options: CarouselOptions(
          initialPage: 0,
          autoPlay: true,
          enlargeCenterPage: isNeverScrollable ? false : true,
          pauseAutoPlayInFiniteScroll: isNeverScrollable ? true : false,
          viewportFraction: 1,
          scrollPhysics: isNeverScrollable ? const NeverScrollableScrollPhysics() : null,
          enlargeFactor: 0,
          autoPlayInterval: const Duration(seconds: 5),
        ),
        itemCount: sliderModel.length,
        itemBuilder: (context, index, realIndex) {
          return _buildSlideItem(context, sliderModel[index]);
        },
      ),
    );
  }

  Widget _buildSlideItem(BuildContext context, HomeImageSliderModel slide) {
    return InkWell(
      onTap: () => _handleSlideTap(slide),
      child: _SlideContent(slide: slide, showTitles: showTitles),
    );
  }

  void _handleSlideTap(HomeImageSliderModel slide) {
    if (slide.isWhatsapp) {
      LaunchUri().launchWhatsApp(slide.url);
    } else {
      LaunchUri().launchMapsWithCoordinates();
    }
  }
}

class _SlideContent extends StatelessWidget {
  final HomeImageSliderModel slide;
  final bool showTitles;

  const _SlideContent({required this.slide, required this.showTitles});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      child: LayoutBuilder(
        builder: (context, constraints) {
          return Stack(
            alignment: Alignment.center,
            children: [
              _buildBackgroundImage(),
              _buildOverlayGradient(),
              if (showTitles) _buildTitleContent(constraints, context),
              _buildActionButton(context),
            ],
          );
        },
      ),
    );
  }

  Widget _buildBackgroundImage() {
    return Positioned.fill(
      child: Image.asset(slide.image, fit: BoxFit.cover, width: 180.w),
      // CacheImageWidget(
      //   url: slide.image,
      //   fit: BoxFit.cover,
      //   width: 180.w,
      //   loadingBorderAll: 0,
      // ),
    );
  }

  Widget _buildOverlayGradient() {
    return Positioned.fill(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.transparent, Colors.black.withValues(alpha: 0.7)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: const [0.1, 0.95],
          ),
        ),
      ),
    );
  }

  Widget _buildTitleContent(BoxConstraints constraints, BuildContext context) {
    final name = slide.companySliderModel?.name ?? '';
    final description = slide.companySliderModel?.description ?? '';

    if (name.isEmpty && description.isEmpty) return const SizedBox();

    return PositionedDirectional(
      bottom: 100.h,
      width: constraints.maxWidth * 0.9,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            if (name.isNotEmpty)
              Text(
                name,
                style: context.textTheme.headlineSmall?.copyWith(
                  color: AppColors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            if (description.isNotEmpty)
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: Text(
                  description,
                  maxLines: 2,
                  textAlign: TextAlign.center,
                  style: context.textTheme.bodyMedium?.copyWith(color: AppColors.white),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton(BuildContext context) {
    final buttonText = showTitles ? 'للتواصل واتساب اضغط هنا' : 'اعرف المزيد';
    final buttonWidth = showTitles ? 300.w : 100.w;
    return showTitles
        ? PositionedDirectional(
            bottom: 15.h,
            width: buttonWidth,
            child: TextButton(
              onPressed: () {
                LaunchUri().launchWhatsApp(DefaultSettings.companyWhatsappNumber);
              },
              style: TextButton.styleFrom(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
                backgroundColor: AppColors.kPrimaryColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(showTitles ? 5.r : 50.r),
                ),
              ),
              child: Text(
                buttonText,
                textAlign: TextAlign.center,
                style: context.textTheme.titleMedium?.copyWith(
                  color: AppColors.white,
                  fontSize: showTitles ? null : 14.sp,
                ),
              ),
            ),
          )
        : PositionedDirectional(
            start: 15.w,
            bottom: 15.h,
            width: buttonWidth,
            child: TextButton(
              onPressed: () {
                LaunchUri().launchWhatsApp(DefaultSettings.companyWhatsappNumber);
              },
              style: TextButton.styleFrom(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
                backgroundColor: AppColors.kPrimaryColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(showTitles ? 5.r : 50.r),
                ),
              ),
              child: Text(
                buttonText,
                textAlign: TextAlign.center,
                style: context.textTheme.titleMedium?.copyWith(
                  color: AppColors.white,
                  fontSize: showTitles ? null : 14.sp,
                ),
              ),
            ),
          );
  }
}
