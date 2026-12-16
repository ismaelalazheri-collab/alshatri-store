import 'dart:async';

import 'package:building_materials/features/onboarding/onboarding_view.dart';
import 'package:building_materials/features/posts/cubit/posts_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../features/auth/blocs/auth_cubit/auth_cubit.dart';
import '../../features/auth/blocs/user_cubit/user_cubit.dart';
import '../../features/auth/views/forget_password_view.dart';
import '../../features/auth/views/sign_in_view.dart';
import '../../features/auth/views/sign_up_view.dart';
import '../../features/auth/views/user_info_view.dart';
import '../../features/category/cubit/category_cubit.dart';
import '../../features/chat/data/model/messages_view_parameters.dart';
import '../../features/chat/views/messages_view.dart';
import '../../features/company/cubit/company_cubit.dart';
import '../../features/home/navigation_bar_view.dart';
import '../../features/orders/cubit/admin_orders_cubit.dart';
import '../../features/orders/cubit/orders_cubit.dart';
import '../../features/orders/views/admin_orders_view.dart';
import '../../features/orders/views/orders_view.dart';
import '../../features/posts/data/post_model.dart';
import '../../features/posts/views/add_or_update_post_view.dart';
import '../../features/posts/views/post_details_view.dart';
import '../../features/posts/views/posts_view.dart';
import '../../features/services/data/models/service_model.dart';
import '../../features/services/presentation/bloc/service_images_cubit.dart';
import '../../features/services/presentation/bloc/services_cubit.dart';
import '../../features/services/presentation/views/add_or_update_service_view.dart';
import '../../features/services/presentation/views/services_view.dart';
import '../../features/setting/cubit/profile_cubit.dart';
import '../../features/setting/cubit/registered_users_cubit.dart';
import '../../features/setting/data/profile_model.dart';
import '../../features/setting/views/about_app_view.dart';
import '../../features/setting/views/about_owner_view.dart';
import '../../features/setting/views/about_us_view.dart';
import '../../features/setting/views/company_info_view.dart';
import '../../features/setting/views/edit_profile_view.dart';
import '../../features/setting/views/order_management_view.dart';
import '../../features/setting/views/refund_policy_view.dart';
import '../../features/setting/views/registered_users_view.dart';
import '../../features/setting/views/share_app_view.dart';
import '../../features/tools/cubit/tools_cubit.dart';
import '../../features/tools/views/all_tools_view.dart';
import '../../features/tools/views/manage_best_sellers_view.dart';
import '../../features/tools/views/tool_add_or_update_view.dart';
import '../../features/tools/views/tool_deep_link_view.dart';
import '../services/deep_link/deep_link_constants.dart';
import '../services/deep_link/deep_link_deferral_coordinator.dart';
import '../services/deep_link/deep_link_router_handler.dart';
import '../services/deep_link/deep_link_target.dart';
import '../services/services_locator.dart';
import '../theme/app_colors.dart';
import '../theme/theme.dart';
import '../utils/image/select_image_cubit/select_image_cubit.dart';
import '../widgets/splash_view.dart';
import 'routes_constants.dart';

class AppRouter {
  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    final deepLinkRoute = _tryBuildDeepLinkRoute(settings);
    if (deepLinkRoute != null) return deepLinkRoute;

    switch (settings.name) {
      case AppRoutesConstants.splashView:
        return const SplashView().withAnimation;

      case AppRoutesConstants.onboardingView:
        return const OnboardingView().withAnimation;

      case AppRoutesConstants.signInView:
        return BlocProvider<AuthCubit>(
          create: (BuildContext context) => getIt<AuthCubit>(),
          child: const SignInView(),
        ).withAnimation;

      case AppRoutesConstants.signUpView:
        return BlocProvider<AuthCubit>(
          create: (BuildContext context) => getIt<AuthCubit>(),
          child: SignUpView(comingFromHome: settings.arguments as bool?),
        ).withAnimation;

      case AppRoutesConstants.userInfoView:
        return BlocProvider<UserCubit>(
          create: (BuildContext context) => getIt<UserCubit>(),
          child: const UserInfoView(),
        ).withAnimation;

      case AppRoutesConstants.forgotPasswordView:
        return BlocProvider<AuthCubit>(
          create: (BuildContext context) => getIt<AuthCubit>(),
          child: ForgotPasswordView(comingFromSignInView: settings.arguments as bool),
        ).withAnimation;

      case AppRoutesConstants.messagesView:
        final arguments = settings.arguments;
        if (arguments is MessagesViewParameters) {
          return MessagesView(
            parameters: settings.arguments as MessagesViewParameters,
          ).withAnimation;
        }
      case AppRoutesConstants.addOrUpdateToolView:
        return MultiBlocProvider(
          providers: [
            BlocProvider<SelectImageCubit>(create: (BuildContext context) => SelectImageCubit()),
            BlocProvider<ToolsCubit>(create: (BuildContext context) => getIt<ToolsCubit>()),
            BlocProvider<CategoryCubit>(create: (BuildContext context) => getIt<CategoryCubit>()),
            BlocProvider<CompanyCubit>(create: (BuildContext context) => getIt<CompanyCubit>()),
          ],
          child: AddOrUpdateToolView(
            parameters: settings.arguments as AddOrUpdateToolViewParameters,
          ),
        ).withAnimation;

      case AppRoutesConstants.addOrUpdatePostView:
        return MultiBlocProvider(
          providers: [
            BlocProvider<SelectImageCubit>(create: (BuildContext context) => SelectImageCubit()),
            BlocProvider<PostsCubit>(create: (BuildContext context) => getIt<PostsCubit>()),
            BlocProvider<CategoryCubit>(create: (BuildContext context) => getIt<CategoryCubit>()),
          ],
          child: AddOrUpdatePostView(post: settings.arguments as PostModel?),
        ).withAnimation;

      case AppRoutesConstants.allToolsView:
        final allToolsArgs = settings.arguments;
        if (allToolsArgs is List<String>) {
          return BlocProvider<ToolsCubit>(
            create: (BuildContext context) => getIt<ToolsCubit>(),
            child: AllToolsView(categoryNames: allToolsArgs),
          ).withAnimation;
        }
        return BlocProvider<ToolsCubit>(
          create: (BuildContext context) => getIt<ToolsCubit>(),
          child: AllToolsView(categoryName: allToolsArgs as String?),
        ).withAnimation;

      case AppRoutesConstants.navigationBarView:
        return BlocProvider<AuthCubit>(
          create: (BuildContext context) => getIt<AuthCubit>(),
          child: const NavigationBarView(),
        ).withAnimation;

      case AppRoutesConstants.editProfileView:
        return MultiBlocProvider(
          providers: [
            BlocProvider<UserCubit>(create: (BuildContext context) => getIt<UserCubit>()),
            BlocProvider<SelectImageCubit>(create: (BuildContext context) => SelectImageCubit()),
            BlocProvider<ProfileCubit>(create: (BuildContext context) => getIt<ProfileCubit>()),
          ],
          child: EditProfileView(profile: settings.arguments as ProfileModel),
        ).withAnimation;
      case AppRoutesConstants.aboutAppView:
        return const AboutAppView().withAnimation;
      case AppRoutesConstants.postsView:
        return BlocProvider<PostsCubit>(
          create: (BuildContext context) => getIt<PostsCubit>(),
          child: const PostsView(),
        ).withAnimation;
      case AppRoutesConstants.postDetailsView:
        final postId = settings.arguments;
        if (postId is! String || postId.isEmpty) return unknownRouteScreen();
        return BlocProvider<PostsCubit>(
          create: (BuildContext context) => getIt<PostsCubit>(),
          child: PostDetailsView(postId: postId),
        ).withAnimation;
      case AppRoutesConstants.toolDeepLinkView:
        final Object? toolArg = settings.arguments;
        final String? toolId = toolArg is String ? toolArg : null;
        if (toolId == null || toolId.isEmpty) return unknownRouteScreen();
        return PageRouteBuilder<void>(
          settings: RouteSettings(
            name: AppRoutesConstants.toolDeepLinkView,
            arguments: toolId,
          ),
          pageBuilder:
              (BuildContext context, Animation<double> animation, Animation<double> secondary) {
                return ToolDeepLinkView(toolId: toolId, pageTransitionAnimation: animation);
              },
          transitionDuration: const Duration(milliseconds: 800),
          reverseTransitionDuration: const Duration(milliseconds: 800),
          transitionsBuilder: (BuildContext context, Animation<double> animation, _, Widget child) {
            return FadeTransition(
              opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
              child: child,
            );
          },
        );
      case AppRoutesConstants.servicesView:
        return BlocProvider<ServicesCubit>(
          create: (BuildContext context) => getIt<ServicesCubit>(),
          child: const ServicesView(),
        ).withAnimation;
      case AppRoutesConstants.addOrUpdateServiceView:
        return MultiBlocProvider(
          providers: [
            BlocProvider<ServiceImagesCubit>(create: (_) => ServiceImagesCubit()),
            BlocProvider<ServicesCubit>(create: (_) => getIt<ServicesCubit>()),
          ],
          child: AddOrUpdateServiceView(service: settings.arguments as ServiceModel?),
        ).withAnimation;

      case AppRoutesConstants.ordersView:
        return BlocProvider<OrdersCubit>(
          create: (BuildContext context) => getIt<OrdersCubit>(),
          child: const OrdersView(),
        ).withAnimation;
      case AppRoutesConstants.adminOrdersView:
        return BlocProvider<AdminOrdersCubit>(
          create: (BuildContext context) => getIt<AdminOrdersCubit>(),
          child: const AdminOrdersView(),
        ).withAnimation;
      case AppRoutesConstants.aboutUsView:
        return const AboutUsView().withAnimation;
      case AppRoutesConstants.shareAppView:
        return const ShareAppView().withAnimation;
      case AppRoutesConstants.refundPolicyView:
        return const RefundPolicyView().withAnimation;
      case AppRoutesConstants.aboutOwnerView:
        return const AboutOwnerView().withAnimation;
      case AppRoutesConstants.companyInfoView:
        return const CompanyInfoView().withAnimation;
      case AppRoutesConstants.manageBestSellersView:
        return BlocProvider<ToolsCubit>(
          create: (BuildContext context) => getIt<ToolsCubit>(),
          child: const ManageBestSellersView(),
        ).withAnimation;
      case AppRoutesConstants.orderManagementView:
        return MultiBlocProvider(
          providers: [
            BlocProvider<CategoryCubit>(create: (BuildContext context) => getIt<CategoryCubit>()),
            BlocProvider<ToolsCubit>(create: (BuildContext context) => getIt<ToolsCubit>()),
            BlocProvider<CompanyCubit>(create: (BuildContext context) => getIt<CompanyCubit>()),
            BlocProvider<ServicesCubit>(create: (BuildContext context) => getIt<ServicesCubit>()),
          ],
          child: const OrderManagementView(),
        ).withAnimation;
      case AppRoutesConstants.registeredUsersView:
        return BlocProvider<RegisteredUsersCubit>(
          create: (BuildContext context) => getIt<RegisteredUsersCubit>(),
          child: const RegisteredUsersView(),
        ).withAnimation;

      default:
        return unknownRouteScreen();
    }
    return null;
  }

  static Route<dynamic>? _tryBuildDeepLinkRoute(RouteSettings settings) {
    final raw = (settings.name ?? '').trim();
    if (raw.isEmpty) return null;

    Uri? uri;
    try {
      if (raw.startsWith('http://') || raw.startsWith('https://') || raw.contains('://')) {
        uri = Uri.parse(raw);
      } else if (raw.startsWith('/')) {
        // Flutter قد يرسل المسار كـ route name فقط: `/post/{id}`
        // نعيد بناؤه كرابط تطبيق صحيح حتى يمر بنفس منطق الـ parsing.
        uri = Uri.parse('${DeepLinkConstants.baseUrl}$raw');
      } else {
        // أحيانًا يصل بدون `/`
        uri = Uri.parse('${DeepLinkConstants.baseUrl}/$raw');
      }
    } catch (_) {
      return null;
    }

    final DeepLinkTarget target = DeepLinkTarget.parse(uri);
    if (!target.isValid) return null;

    final DeepLinkDeferralCoordinator deferral = getIt<DeepLinkDeferralCoordinator>();
    if (!deferral.isSplashBootstrapComplete) {
      deferral.setPendingTarget(target);
      return _buildDeepLinkDeferralAbsorberRoute();
    }

    /// Android يدفع غالبًا مسارًا عبر النظام ثم يعيد نفس الرابط عبر `app_links`.
    /// لا نُنشئ هنا صفحة التفاصيل — نزيل طبقة النظام ثم نترك [DeepLinkRouterHandler]
    /// يدفع مسارًا داخليًا واحدًا (يزيل الازدواجية مع الرجوع).
    return _buildOsDeepLinkGateRoute(target);
  }

  static Route<dynamic> _buildOsDeepLinkGateRoute(DeepLinkTarget target) {
    return PageRouteBuilder<void>(
      settings: RouteSettings(name: '_os_deep_link_gate', arguments: target),
      opaque: true,
      barrierDismissible: false,
      transitionDuration: Duration.zero,
      reverseTransitionDuration: Duration.zero,
      pageBuilder:
          (
            BuildContext context,
            Animation<double> animation,
            Animation<double> secondaryAnimation,
          ) {
            return _OsDeepLinkGatePage(target: target);
          },
    );
  }

  static Route<dynamic> _buildDeepLinkDeferralAbsorberRoute() {
    return PageRouteBuilder<void>(
      settings: const RouteSettings(name: '_deep_link_deferral_absorber'),
      opaque: true,
      barrierDismissible: false,
      transitionDuration: Duration.zero,
      reverseTransitionDuration: Duration.zero,
      pageBuilder:
          (
            BuildContext context,
            Animation<double> animation,
            Animation<double> secondaryAnimation,
          ) {
            return const _DeepLinkDeferralPopPlaceholder();
          },
    );
  }

  static Route<dynamic> unknownRouteScreen() {
    return MaterialPageRoute(
      builder: (_) => Scaffold(
        appBar: AppBar(
          title: Text(
            'مسار غير معروف',
            style: TextStyle(
              fontSize: 15.sp,
              color: AppColors.black.withValues(alpha: 0.7),
              fontFamily: defaultFontFamily,
              fontWeight: FontWeight.w300,
              overflow: TextOverflow.ellipsis,
              //
            ),
          ),
        ),
        body: Center(
          child: Text(
            'من فضلك تاكد من صحة المسار الذي تريد الذهاب إليه',
            style: TextStyle(
              fontSize: 15.sp,
              color: AppColors.black,
              fontFamily: defaultFontFamily,
              fontWeight: FontWeight.bold,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ),
    );
  }
}

/// يزيل مسار الـ push القادم من Android ثم يطلق نفس التنقّل الداخلي مرة واحدة.
class _OsDeepLinkGatePage extends StatefulWidget {
  const _OsDeepLinkGatePage({required this.target});

  final DeepLinkTarget target;

  @override
  State<_OsDeepLinkGatePage> createState() => _OsDeepLinkGatePageState();
}

class _OsDeepLinkGatePageState extends State<_OsDeepLinkGatePage> {
  @override
  void initState() {
    super.initState();
    DeepLinkRouterHandler.beginOsGateRoute();
    scheduleMicrotask(() {
      if (!mounted) return;
      final NavigatorState nav = Navigator.of(context);
      if (!nav.canPop()) {
        final DeepLinkDeferralCoordinator deferral = getIt<DeepLinkDeferralCoordinator>();
        deferral.markSplashBootstrapIncomplete();
        deferral.setPendingTarget(widget.target);
        nav.pushReplacementNamed(AppRoutesConstants.splashView);
        return;
      }
      getIt<DeepLinkRouterHandler>().handle(widget.target);
    });
  }

  @override
  void dispose() {
    DeepLinkRouterHandler.endOsGateRoute();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.kPrimaryColor,
      child: const SizedBox.expand(),
    );
  }
}

class _DeepLinkDeferralPopPlaceholder extends StatefulWidget {
  const _DeepLinkDeferralPopPlaceholder();

  @override
  State<_DeepLinkDeferralPopPlaceholder> createState() => _DeepLinkDeferralPopPlaceholderState();
}

class _DeepLinkDeferralPopPlaceholderState extends State<_DeepLinkDeferralPopPlaceholder> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final NavigatorState nav = Navigator.of(context);
      if (nav.canPop()) {
        nav.pop();
      } else {
        nav.pushReplacementNamed(AppRoutesConstants.splashView);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(color: AppColors.kPrimaryColor, child: const SizedBox.expand());
  }
}

extension AnimationPageRouter on Widget {
  MaterialPageRoute get withAnimation {
    return MaterialPageRoute(builder: (context) => this);
  }

  Future<dynamic> pushFadeInRoute(BuildContext context, {required RoutePageBuilder pageBuilder}) {
    return Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: pageBuilder,
        transitionDuration: const Duration(milliseconds: 800),
        reverseTransitionDuration: const Duration(milliseconds: 800),
        transitionsBuilder: (BuildContext context, Animation<double> animation, _, Widget child) {
          return FadeTransition(
            opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
            child: child,
          );
        },
      ),
    );
  }
}
