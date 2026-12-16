part of 'app_settings_cubit.dart';

sealed class AppSettingsState {}

final class AppThemeInitial extends AppSettingsState {}

final class ChangeThemeState extends AppSettingsState {}

final class ChangeLanguageState extends AppSettingsState {}
