import 'package:building_materials/core/extensions/iterable_extension.dart';

import '../../features/auth/data/models/user_model.dart';
import '../constants/default_settings.dart';
import '../shared/app_settings_cubit/app_settings_cubit.dart';
import 'helper_shared_preferences.dart';

abstract class BaseHelperUser {
  void saveUserLoggedIn(bool isLoggedIn);
  bool isUserLoggedIn();
  Future<void> removeUserLoggedIn();

  bool isSeenOnboarding();
  Future saveSeenOnboarding(bool isSeen);

  Future saveAppTheme(ThemeType themeType);
  String getAppTheme();

  Future saveAppLanguage(LanguageType languageType);
  String getAppLanguage();

  Future saveUsername(String username);
  String getUsername();

  Future saveImageUri(String imageUri);
  String getImageUri();

  Future saveEmail(String email);
  String getEmail();

  Future cacheUserFcmToken(String fcmToken);
  String getUserFcmToken();

  Future saveAccountType(UserAccountTypes accountType);
  UserAccountTypes getAccountType();

  Future changeNotificationState(bool state);
  bool getNotificationState();

  Future<void> saveChatRoomsCache(Set<String> initializedChatRooms);
  Set<String> getChatRooms();
}

class UserHelper implements BaseHelperUser {
  static const String _keyIsUserLoggedIn = 'IS_USER_LOGGED_IN';
  static const _keyOnBoarding = 'SEEN_ONBOARDING';
  static const _keyAppTheme = 'APP_THEME';
  static const _keyAppLanguage = 'APP_LANGUAGE';
  static const _keyAppUsername = 'Username';
  static const _keyAppImageUri = 'APP_IMAGE_URI';
  static const _keyAppEmail = 'APP_EMAIL';
  static const _keyAppAccountType = 'APP_ACCOUNT_TYPE';
  static const _keyAppNotification = 'APP_NOTIFICATION';
  static const _keyAppChatRooms = 'CHAT_ROOMS';
  static const _keyFcmToken = 'FCM_TOKEN';

  @override
  bool isUserLoggedIn() {
    return HelperSharedPreferences.getBool(_keyIsUserLoggedIn);
  }

  @override
  void saveUserLoggedIn(bool isLoggedIn) async {
    await HelperSharedPreferences.putBool(_keyIsUserLoggedIn, isLoggedIn);
  }

  @override
  bool isSeenOnboarding() {
    return HelperSharedPreferences.getBool(_keyOnBoarding);
  }

  @override
  Future saveSeenOnboarding(bool isSeen) async {
    HelperSharedPreferences.putBool(_keyOnBoarding, isSeen);
  }

  @override
  String getAppTheme() {
    return HelperSharedPreferences.getString(_keyAppTheme, defValue: DefaultSettings.theme);
  }

  @override
  Future<void> removeUserLoggedIn() async {
    await HelperSharedPreferences.remove(_keyIsUserLoggedIn);
  }

  @override
  Future saveAppTheme(ThemeType themeType) async {
    await HelperSharedPreferences.putString(_keyAppTheme, themeType.name);
  }

  @override
  String getAppLanguage() {
    return HelperSharedPreferences.getString(
      _keyAppLanguage,
      defValue: DefaultSettings.languageCode.languageCode,
    );
  }

  @override
  Future saveAppLanguage(LanguageType languageType) async {
    await HelperSharedPreferences.putString(_keyAppLanguage, languageType.name);
  }

  @override
  String getUsername() {
    return HelperSharedPreferences.getString(_keyAppUsername, defValue: '');
  }

  @override
  String getImageUri() {
    return HelperSharedPreferences.getString(_keyAppImageUri);
  }

  @override
  Future saveImageUri(String imageUri) async {
    await HelperSharedPreferences.putString(_keyAppImageUri, imageUri);
  }

  @override
  Future saveUsername(String username) async {
    await HelperSharedPreferences.putString(_keyAppUsername, username);
  }

  @override
  String getEmail() {
    return HelperSharedPreferences.getString(_keyAppEmail);
  }

  @override
  Future saveEmail(String email) async {
    await HelperSharedPreferences.putString(_keyAppEmail, email);
  }

  @override
  Future changeNotificationState(bool state) async {
    await HelperSharedPreferences.putBool(_keyAppNotification, state);
  }

  @override
  bool getNotificationState() {
    return HelperSharedPreferences.getBool(
      _keyAppNotification,
      defValue: DefaultSettings.notificationState,
    );
  }

  @override
  UserAccountTypes getAccountType() {
    final result = HelperSharedPreferences.getString(
      _keyAppAccountType,
      defValue: UserAccountTypes.empty.name,
    );
    return UserAccountTypes.values.byName(result);
  }

  @override
  Future saveAccountType(UserAccountTypes accountType) async {
    await HelperSharedPreferences.putString(_keyAppAccountType, accountType.name);
  }

  @override
  Set<String> getChatRooms() {
    return Set.from(HelperSharedPreferences.getStringList(_keyAppChatRooms));
  }

  @override
  Future<void> saveChatRoomsCache(Set<String> chatRooms) async {
    if (!chatRooms.isEmptyOrNull) {
      await HelperSharedPreferences.putStringList(_keyAppChatRooms, chatRooms.toList());
    }
  }

  @override
  String getUserFcmToken() {
    return HelperSharedPreferences.getString(_keyFcmToken);
  }

  @override
  Future cacheUserFcmToken(String fcmToken) async {
    await HelperSharedPreferences.putString(_keyFcmToken, fcmToken);
  }
}
