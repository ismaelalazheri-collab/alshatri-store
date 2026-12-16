import 'package:building_materials/features/cart/cart_view.dart';
import 'package:building_materials/features/cart/cubit/cart_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import '../../core/constants/assets_constants.dart';
import '../../core/constants/default_settings.dart';
import '../../core/helpers/helper_user.dart';
import '../../core/services/deep_link/deep_link_deferral_coordinator.dart';
import '../../core/services/deep_link/deep_link_router_handler.dart';
import '../../core/services/deep_link/deep_link_service.dart';
import '../../core/services/launch_uri.dart';
import '../../core/services/notifications/device_token_manager.dart';
import '../../core/services/notifications/firebase_messages.dart';
import '../../core/services/services_locator.dart';
import '../../core/theme/app_colors.dart';
import '../auth/data/models/user_model.dart';
import '../category/cubit/category_cubit.dart';
import '../chat/data/chat_repository.dart';
import '../company/cubit/company_cubit.dart';
import '../orders/cubit/orders_cubit.dart';
import '../orders/views/orders_view.dart';
import '../setting/cubit/profile_cubit.dart';
import '../setting/views/setting_view.dart';
import '../tools/cubit/tools_cubit.dart';
import '../tools/views/tools_view.dart';
import 'cubit/home_cubit.dart';
import 'home_view.dart';
import 'widgets/navigation_bar_content.dart';

class NavigationBarView extends StatefulWidget {
  const NavigationBarView({super.key});

  @override
  State<NavigationBarView> createState() => _NavigationBarViewState();
}

class _NavigationBarViewState extends State<NavigationBarView>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late List<Widget> _pages;
  late HomeCubit _homeCubit;
  late FirebaseMessagingService firebaseMessagingService;

  @override
  void initState() {
    super.initState();
    _homeCubit = context.read<HomeCubit>();
    _homeCubit.checkISAdmin(getIt.get<UserHelper>().getAccountType() == UserAccountTypes.manager);

    _pages = [
      BlocProvider(
        create: (context) => getIt<ToolsCubit>(),
        child: BlocProvider(create: (context) => getIt<CategoryCubit>(), child: const HomeView()),
      ),
      MultiBlocProvider(
        providers: [
          BlocProvider(create: (context) => getIt<ToolsCubit>()),
          BlocProvider(create: (context) => getIt<CategoryCubit>()),
          BlocProvider(create: (context) => getIt<CompanyCubit>()),
        ],
        child: const BuildingToolsView(),
      ),
      BlocProvider.value(value: context.read<CartCubit>(), child: const CartView()),
      BlocProvider(create: (context) => getIt<OrdersCubit>(), child: const OrdersView()),

      BlocProvider<ProfileCubit>(
        create: (context) => getIt<ProfileCubit>(),
        child: const SettingView(),
      ),
    ];
    _homeCubit.tabController = TabController(length: _pages.length, vsync: this);
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _setupFirebaseMessaging();
      await _setupDeepLinking();

      if (getIt.get<UserHelper>().isUserLoggedIn()) {
        DeviceTokenManager.refreshDeviceToken();

        DeviceTokenManager.onRefreshDeviceTokenListener();

        await getIt.get<ChatRepository>().updateUserDetails({'isOnline': "true"});
      }
    });
  }

  /// تهيئة استقبال روابط Deep Link / Universal Links.
  /// تُسجَّل بعد بناء الـ Navigator لضمان نجاح أي تنقّل يصل من Cold Start.
  Future<void> _setupDeepLinking() async {
    final service = getIt<DeepLinkService>();
    final routerHandler = getIt<DeepLinkRouterHandler>();
    service.addHandler(routerHandler.handle);
    await service.initialize();
    getIt<DeepLinkDeferralCoordinator>().flushPendingNavigation();
  }

  Future<void> _setupFirebaseMessaging() async {
    firebaseMessagingService = FirebaseMessagingService(
      userHelper: getIt.get<UserHelper>(),
      homeCubit: _homeCubit,
      isMounted: context.mounted,
    );
    await firebaseMessagingService.initialize();
  }

  @override
  void dispose() {
    // _homeCubit.tabController?.dispose();
    WidgetsBinding.instance.removeObserver(this);

    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) async {
    switch (state) {
      case AppLifecycleState.resumed:
        await getIt.get<ChatRepository>().updateUserDetails({'isOnline': "true"});

        break;
      case AppLifecycleState.inactive:
      case AppLifecycleState.detached:
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
        await getIt.get<ChatRepository>().updateUserDetails({'isOnline': "false"});

        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () => _onWillPop(context),
      child: Scaffold(
        extendBody: true,
        extendBodyBehindAppBar: true,
        resizeToAvoidBottomInset: true,
        floatingActionButton: whatsappFloatingActionButton(),
        floatingActionButtonLocation: FloatingActionButtonLocation.startFloat,
        body: BlocBuilder<HomeCubit, HomeState>(
          buildWhen: (previous, current) => current is OnSelectIndexState,
          builder: (context, state) => TabBarView(
            controller: _homeCubit.tabController,
            physics: const NeverScrollableScrollPhysics(),
            children: _pages,
          ),
        ),

        bottomNavigationBar: NavigationBarContent(tabController: _homeCubit.tabController!),
      ),
    );
  }

  FloatingActionButton whatsappFloatingActionButton() {
    return FloatingActionButton(
      backgroundColor: const Color(0xFF25D366),
      onPressed: () => LaunchUri().launchWhatsApp(DefaultSettings.companyWhatsappNumber),
      child: SvgPicture.asset(
        ImagesConstants.whatsapp,
        height: 40.w,
        width: 40.w,
        color: AppColors.white,
      ),
    );
  }

  Future<bool> _onWillPop(BuildContext context) async {
    bool? result = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تأكيد'),
        content: const Text('هل تريد قفل التطبيق أو الخروج؟'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('لا')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('نعم')),
        ],
      ),
    );

    return result ?? false;
  }
}
