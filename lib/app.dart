import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'config/l10n/app_localizations.dart';
import 'config/l10n/l10n.dart';
import 'core/constants/default_settings.dart';
import 'core/router/routes_constants.dart';
import 'core/router/routes_manager.dart';
import 'core/services/services_locator.dart';
import 'core/shared/app_settings_cubit/app_settings_cubit.dart';
import 'core/theme/theme.dart';
import 'core/widgets/custom_scroll_behavior.dart';
import 'features/cart/cubit/cart_cubit.dart';
import 'features/home/cubit/home_cubit.dart';

GlobalKey<NavigatorState> navigatorKey = GlobalKey(debugLabel: "Main Navigator");

class BuildingMaterials extends StatelessWidget {
  const BuildingMaterials({super.key});
  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AppSettingsCubit>(create: (BuildContext context) => AppSettingsCubit()),
        BlocProvider<HomeCubit>(create: (BuildContext context) => getIt<HomeCubit>()),
        BlocProvider<CartCubit>(create: (BuildContext context) => getIt<CartCubit>()),
      ],
      child: ScreenUtilInit(
        designSize: context.isTablet ? const Size(481, 890) : const Size(428, 926),
        minTextAdapt: true,
        enableScaleText: () => false,
        splitScreenMode: true,
        builder: (context, child) {
          return BlocBuilder<AppSettingsCubit, AppSettingsState>(
            builder: (context, state) {
              context.read<AppSettingsCubit>().setupTimeAgo(context);
              return MaterialApp(
                title: DefaultSettings.appName,
                theme: lightTheme(),
                darkTheme: darkTheme(),
                navigatorKey: navigatorKey,
                themeAnimationStyle: const AnimationStyle(curve: Curves.fastOutSlowIn),
                supportedLocales: L10n.all,
                localizationsDelegates: const [
                  AppLocalizations.delegate,
                  GlobalMaterialLocalizations.delegate,
                  GlobalCupertinoLocalizations.delegate,
                  GlobalWidgetsLocalizations.delegate,
                ],
                initialRoute: AppRoutesConstants.splashView,
                locale: L10n.all.first,
                onGenerateRoute: AppRouter.onGenerateRoute,
                debugShowCheckedModeBanner: false,
                themeMode: BlocProvider.of<AppSettingsCubit>(context).theme,
                builder: (context, child) => _buildAppBuilder(context, child),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildAppBuilder(BuildContext context, Widget? child) {
    final MediaQueryData data = MediaQuery.of(context);
    SystemUiOverlayStyle systemUiOverlayStyle = context.isDark
        ? darkSystemUiOverlayStyle
        : lightSystemUiOverlayStyle;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: MediaQuery(
        data: data.copyWith(textScaler: const TextScaler.linear(1)),
        child: ScrollConfiguration(
          behavior: CustomScrollBehavior(),
          child: AnnotatedRegion(value: systemUiOverlayStyle, child: child!),
        ),
      ),
    );
  }
}
