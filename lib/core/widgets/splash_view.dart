// import 'package:building_materials/core/constants/default_settings.dart';
// import 'package:building_materials/core/extensions/context_extension.dart';
// import 'package:building_materials/core/widgets/no_internet_view.dart';
// import 'package:building_materials/features/app_version/data/app_version_repository.dart';
// import 'package:building_materials/features/app_version/views/mandatory_update_view.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:internet_connection_checker/internet_connection_checker.dart';
// import 'package:version/version.dart';

// import '../helpers/helper_user.dart';
// import '../networking/type_response.dart';
// import '../router/routes_constants.dart';
// import '../services/services_locator.dart';
// import '../theme/app_colors.dart';

// class SplashView extends StatefulWidget {
//   const SplashView({super.key});

//   @override
//   State<SplashView> createState() => _SplashViewState();
// }

// class _SplashViewState extends State<SplashView> with SingleTickerProviderStateMixin {
//   static const Duration _introDuration = Duration(milliseconds: 600);

//   late final AnimationController _introController;
//   late final Animation<double> _introAnimation;

//   @override
//   void initState() {
//     super.initState();
//     _introController = AnimationController(vsync: this, duration: _introDuration);
//     _introAnimation = CurvedAnimation(parent: _introController, curve: Curves.fastOutSlowIn);
//     // ToolRepositoryImpl(
//     //   fireStore: FirebaseFirestore.instance,
//     //   networkInfo: getIt<NetworkInfo>(),
//     // ).migrateToolsKeywords(force: true);
//     _bootstrap();
//   }

//   @override
//   void dispose() {
//     _introController.dispose();
//     super.dispose();
//   }

//   Future<void> _bootstrap() async {
//     // await Future<void>.delayed(const Duration(milliseconds: 50));
//     if (!mounted) return;
//     _introController.forward();

//     final hasNet = await InternetConnectionChecker.instance.hasConnection;
//     if (!mounted) return;
//     if (!hasNet) {
//       Navigator.pushAndRemoveUntil(
//         context,
//         MaterialPageRoute<void>(builder: (context) => const NoInternetView()),
//         (route) => false,
//       );
//       return;
//     }

//     if (await _checkNewVersion()) return;

//     final String route = await _determineRoute();
//     if (!mounted) return;
//     Navigator.pushNamedAndRemoveUntil(context, route, (route) => false);
//   }

//   /// Check if app has a new mandatory version. Returns `true` if user was
//   /// navigated to the update screen (caller should stop further routing).
//   Future<bool> _checkNewVersion() async {
//     final result = await getIt<BaseAppVersionRepository>().getLatestAppVersion();
//     if (result is! Success<String, String?>) return false;

//     final remote = result.success;
//     if (remote == null || remote.isEmpty) return false;

//     try {
//       final current = Version.parse(DefaultSettings.appVersion);
//       final latest = Version.parse(remote);
//       if (latest > current && mounted) {
//         Navigator.pushAndRemoveUntil(
//           context,
//           MaterialPageRoute<void>(builder: (_) => MandatoryUpdateView(requiredVersion: remote)),
//           (route) => false,
//         );
//         return true;
//       }
//     } catch (e) {
//       logger.e(e);
//     }
//     return false;
//   }

//   Future<String> _determineRoute() async {
//     final UserHelper userHelper = getIt.get<UserHelper>();
//     final User? currentUser = getIt.get<FirebaseAuth>().currentUser;

//     if (userHelper.isUserLoggedIn() && currentUser != null && currentUser.isAnonymous == false) {
//       return AppRoutesConstants.navigationBarView;
//     } else if (!userHelper.isSeenOnboarding()) {
//       return AppRoutesConstants.onboardingView;
//     } else {
//       if (FirebaseAuth.instance.currentUser == null || currentUser?.isAnonymous == false) {
//         if (mounted) {
//           context.showLoading();
//         }
//         await FirebaseAuth.instance.signInAnonymously();
//         if (mounted) {
//           context.hideLoading();
//         }
//         return AppRoutesConstants.navigationBarView;
//       }
//     }
//     return AppRoutesConstants.navigationBarView;
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AppColors.kPrimaryColor,
//       body: Center(
//         child: AnimatedBuilder(
//           animation: _introAnimation,
//           builder: (BuildContext context, Widget? child) {
//             return Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 Opacity(
//                   opacity: _introAnimation.value,
//                   child: SizedBox.fromSize(
//                     size: Size(380.w, 380.h),
//                     child: Column(
//                       children: [
//                         Image.asset(
//                           'assets/images/splash.png',
//                           fit: BoxFit.cover,
//                           height: 250.h,
//                           width: 250.w,
//                         ),
//                         Transform.translate(
//                           offset: Offset(0, -20.h),
//                           child: Column(
//                             children: [
//                               Text(
//                                 'شركة علي الشاطري للتجارة',
//                                 style: TextStyle(
//                                   color: AppColors.white,
//                                   fontSize: 24.sp,
//                                   fontWeight: FontWeight.bold,
//                                 ),
//                               ),

//                               SizedBox(height: 16.h),
//                               Text(
//                                 'مواد بناء - سباكة - كهرباء - عوازل',
//                                 style: TextStyle(
//                                   color: AppColors.white,
//                                   fontSize: 18.sp,
//                                   fontWeight: FontWeight.bold,
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//                 SizedBox(height: 24.h),
//                 ClipRRect(
//                   borderRadius: BorderRadius.circular(2.r),
//                   child: SizedBox(
//                     width: 240.w,
//                     height: 4.h,
//                     child: LinearProgressIndicator(
//                       value: _introAnimation.value,
//                       backgroundColor: AppColors.white.withValues(alpha: 0.22),
//                       color: AppColors.white,
//                       minHeight: 4.h,
//                     ),
//                   ),
//                 ),
//               ],
//             );
//           },
//         ),
//       ),
//     );
//   }
// }

import 'package:building_materials/core/constants/default_settings.dart';
import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/widgets/no_internet_view.dart';
import 'package:building_materials/features/app_version/data/app_version_repository.dart';
import 'package:building_materials/features/app_version/views/mandatory_update_view.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';
import 'package:version/version.dart';

import '../helpers/helper_user.dart';
import '../networking/type_response.dart';
import '../router/routes_constants.dart';
import '../services/deep_link/deep_link_deferral_coordinator.dart';
import '../services/services_locator.dart';
import '../theme/app_colors.dart';

class SplashView extends StatefulWidget {
  const SplashView({super.key});

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView> with SingleTickerProviderStateMixin {
  static const Duration _introDuration = Duration(milliseconds: 600);

  late final AnimationController _introController;
  late final Animation<double> _introAnimation;

  @override
  void initState() {
    super.initState();

    _introController = AnimationController(vsync: this, duration: _introDuration);

    _introAnimation = CurvedAnimation(parent: _introController, curve: Curves.fastOutSlowIn);

    _bootstrap();
  }

  @override
  void dispose() {
    _introController.dispose();
    super.dispose();
  }

  Future<void> _bootstrap() async {
    if (!mounted) return;

    _introController.forward();

    /// تشغيل الفحصين بنفس الوقت لتقليل مدة الانتظار
    final hasConnectionFuture = InternetConnectionChecker.instance.hasConnection;

    final checkVersionFuture = _checkNewVersion().timeout(
      const Duration(seconds: 3),
      onTimeout: () => false,
    );

    final results = await Future.wait([hasConnectionFuture, checkVersionFuture]);

    if (!mounted) return;

    final bool hasNet = results[0];
    final bool needsUpdate = results[1];

    /// لا يوجد إنترنت
    if (!hasNet) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute<void>(builder: (context) => const NoInternetView()),
        (route) => false,
      );
      return;
    }

    /// تم التحويل إلى صفحة التحديث الإجباري
    if (needsUpdate) return;

    final String route = await _determineRoute();

    if (!mounted) return;

    getIt<DeepLinkDeferralCoordinator>().markSplashBootstrapComplete();
    Navigator.pushNamedAndRemoveUntil(context, route, (route) => false);

    if (route == AppRoutesConstants.onboardingView) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        getIt<DeepLinkDeferralCoordinator>().flushPendingNavigation();
      });
    }
  }

  /// Check if app has a new mandatory version.
  /// Returns `true` if user was navigated to update screen.
  Future<bool> _checkNewVersion() async {
    try {
      final result = await getIt<BaseAppVersionRepository>().getLatestAppVersion();

      if (result is! Success<String, String?>) {
        return false;
      }

      final remote = result.success;

      if (remote == null || remote.isEmpty) {
        return false;
      }

      final current = Version.parse(DefaultSettings.appVersion);
      final latest = Version.parse(remote);

      if (latest > current && mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute<void>(builder: (_) => MandatoryUpdateView(requiredVersion: remote)),
          (route) => false,
        );

        return true;
      }
    } catch (e) {
      logger.e(e);
    }

    return false;
  }

  Future<String> _determineRoute() async {
    final UserHelper userHelper = getIt.get<UserHelper>();

    final User? currentUser = getIt.get<FirebaseAuth>().currentUser;

    if (userHelper.isUserLoggedIn() && currentUser != null && currentUser.isAnonymous == false) {
      return AppRoutesConstants.navigationBarView;
    } else if (!userHelper.isSeenOnboarding()) {
      return AppRoutesConstants.onboardingView;
    } else {
      if (FirebaseAuth.instance.currentUser == null || currentUser?.isAnonymous == false) {
        if (mounted) {
          context.showLoading();
        }

        await FirebaseAuth.instance.signInAnonymously();

        if (mounted) {
          context.hideLoading();
        }

        return AppRoutesConstants.navigationBarView;
      }
    }

    return AppRoutesConstants.navigationBarView;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.kPrimaryColor,
      body: Center(
        child: AnimatedBuilder(
          animation: _introAnimation,
          builder: (BuildContext context, Widget? child) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Opacity(
                  opacity: _introAnimation.value,
                  child: SizedBox.fromSize(
                    size: Size(380.w, 380.h),
                    child: Column(
                      children: [
                        Image.asset(
                          'assets/images/splash.png',
                          fit: BoxFit.cover,
                          height: 250.h,
                          width: 250.w,
                        ),

                        Transform.translate(
                          offset: Offset(0, -20.h),
                          child: Column(
                            children: [
                              Text(
                                'شركة علي الشاطري للتجارة',
                                style: TextStyle(
                                  color: AppColors.white,
                                  fontSize: 24.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              SizedBox(height: 16.h),

                              Text(
                                'مواد بناء - سباكة - كهرباء - عوازل',
                                style: TextStyle(
                                  color: AppColors.white,
                                  fontSize: 18.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                SizedBox(height: 24.h),

                ClipRRect(
                  borderRadius: BorderRadius.circular(2.r),
                  child: SizedBox(
                    width: 240.w,
                    height: 4.h,
                    child: LinearProgressIndicator(
                      value: _introAnimation.value,
                      backgroundColor: AppColors.white.withValues(alpha: 0.22),
                      color: AppColors.white,
                      minHeight: 4.h,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
