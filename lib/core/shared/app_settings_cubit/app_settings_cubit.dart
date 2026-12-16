/* 
This File Include Setting Application Like [Languages - Theme]
 */
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:timeago/timeago.dart' as timeago;

import '../../constants/default_settings.dart';
import '../../helpers/helper_user.dart';
import '../../services/services_locator.dart';

part 'app_settings_state.dart';

enum ThemeType { light, dark, system }

enum LanguageType { arabic, english }

class AppSettingsCubit extends Cubit<AppSettingsState> {
  AppSettingsCubit() : super(AppThemeInitial());

  String _userTheme = getIt.get<UserHelper>().getAppTheme();
  String get userTheme => _userTheme;

  String _userLanguage = getIt.get<UserHelper>().getAppLanguage();

  String get userLanguage => _userLanguage;

  set userTheme(String value) {
    _userTheme = value;
    emit(ChangeThemeState());
  }

  set userLanguage(String languageCode) {
    _userLanguage = languageCode;
    emit(ChangeLanguageState());
  }

  Locale get locale {
    switch (userLanguage) {
      case 'arabic':
        return const Locale('ar', 'SA');
      case 'english':
        return const Locale('en', 'US');
      default:
        return DefaultSettings.languageCode;
    }
  }

  ThemeMode get theme {
    switch (userTheme) {
      case 'dark':
        return ThemeMode.dark;
      case 'light':
        return ThemeMode.light;
      default:
        return ThemeMode.system;
    }
  }

  void changeTheme(ThemeType themeType) async {
    await getIt.get<UserHelper>().saveAppTheme(themeType);
    userTheme = themeType.name;
  }

  Future<void> changeLanguage({required LanguageType languageType}) async {
    await getIt.get<UserHelper>().saveAppLanguage(languageType);
    userLanguage = languageType.name;
  }

  void setupTimeAgo(BuildContext context) {
    if (locale.isArabic) {
      timeago.setLocaleMessages(locale.languageCode, timeago.ArMessages());
    } else {
      timeago.setLocaleMessages(locale.languageCode, timeago.EnMessages());
    }
  }
}
