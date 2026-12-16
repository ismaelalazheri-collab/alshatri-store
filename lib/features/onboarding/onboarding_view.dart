import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/theme/theme.dart';
import 'package:building_materials/features/onboarding/on_boarding_data.dart';
import 'package:building_materials/features/onboarding/on_boarding_item.dart';

import '../../core/helpers/helper_user.dart';
import '../../core/router/routes_constants.dart';
import '../../core/services/services_locator.dart';
import '../../core/theme/app_colors.dart';
import 'animated_pages.dart';

class OnboardingView extends StatefulWidget {
  const OnboardingView({super.key});

  @override
  State<OnboardingView> createState() => _OnboardingViewState();
}

class _OnboardingViewState extends State<OnboardingView> {
  late PageController _pageController;
  int _currentIndex = 0;
  double _pageValue = 0.0;

  void _changeIndex(int newIndex) {
    setState(() => _currentIndex = newIndex);
  }

  void _nextPage() async {
    if (_currentIndex < OnBoardingData.onBoardingList.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 800),
        curve: Curves.fastEaseInToSlowEaseOut,
      );
      _changeIndex(_currentIndex + 1);
    } else {
      await _goToNavigationBarView();
    }
  }

  Future<void> _goToNavigationBarView() async {
    Navigator.pushNamedAndRemoveUntil(
        context, AppRoutesConstants.navigationBarView, (route) => false);
    await getIt.get<UserHelper>().saveSeenOnboarding(true);
  }

  @override
  void initState() {
    super.initState();

    _pageController = PageController(
      initialPage: _currentIndex,
    )..addListener(() => setState(() => _pageValue = _pageController.page!));
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: Stack(
        children: <Widget>[
          AnimatedPages(
            pageValue: _pageValue,
            pageController: _pageController,
            pageCount: OnBoardingData.onBoardingList.length,
            onPageChangeCallback: _changeIndex,
            child: (index, _) => OnBoardingItem(item: OnBoardingData.onBoardingList[index]),
          ),
          Positioned(
            bottom: (context.padding.bottom + 32).h,
            left: 0.0,
            right: 0.0,
            child: Column(
              spacing: defaultPadding.h,
              children: [_dotIndicator(_currentIndex), _nextButton()],
            ),
          ),
        ],
      ),
    );
  }

  Widget _nextButton() {
    return InkWell(
      onTap: _nextPage,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 62.0),
        padding: const EdgeInsets.symmetric(vertical: 18.0),
        decoration: BoxDecoration(
          color: AppColors.kPrimaryColor,
          borderRadius: BorderRadius.circular(8.0),
        ),
        alignment: Alignment.center,
        child: Text(
          _currentIndex == OnBoardingData.onBoardingList.length - 1 ? "ابدأ" : "التالي",
          style: context.textTheme.titleLarge?.copyWith(
            color: AppColors.white,
            fontFamily: defaultFontFamilySemiBold,
          ),
        ),
      ),
    );
  }

  Widget _dotIndicator(int index) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: OnBoardingData.onBoardingList
          .asMap()
          .map(
            (localIndex, value) {
              return MapEntry(
                localIndex,
                Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 3,
                    horizontal: 4,
                  ),
                  child: AnimatedContainer(
                    width: localIndex == index ? 20 : 8,
                    height: localIndex == index ? 10 : 8,
                    duration: const Duration(milliseconds: 300),
                    decoration: BoxDecoration(
                      color: localIndex == index
                          ? AppColors.kPrimaryColor
                          : AppColors.kPrimaryColor200,
                      borderRadius: BorderRadius.circular(30.r),
                    ),
                  ),
                ),
              );
            },
          )
          .values
          .toList(),
    );
  }
}
