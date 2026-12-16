import 'package:flutter/widgets.dart';

import '../../../app.dart';
import '../../router/routes_constants.dart';
import '../services_locator.dart';
import 'deep_link_deferral_coordinator.dart';
import 'deep_link_target.dart';

/// يحوّل [DeepLinkTarget] إلى تنقّل فعلي داخل التطبيق باستخدام [navigatorKey].
///
/// الفوائد:
/// * يتعامل مع الـ cold start حتى قبل اكتمال بناء أي شاشة (يُؤجّل التنقّل
///   لأقرب فريم بعد توفّر `BuildContext`).
/// * يتحقّق من تكرار الفتح لنفس الرابط (idempotent) لتجنّب فتح صفحات
///   متعدّدة لنفس المنشور.
class DeepLinkRouterHandler {
  String? _lastHandledKey;

  /// Android يمرّر الرابط عبر النظام و`app_links` تقريبًا معًا — نمنع دفعات متكررة لنفس الـ URI.
  static const Duration _duplicateUriDebounce = Duration(milliseconds: 900);
  String? _lastDebouncedUri;
  DateTime? _lastDebounceTime;

  /// عدد مسارات [AppRouter] الوسيطة `/_os_deep_link_gate` المفتوحة (طبقة دفع النظام).
  static int _osGateRouteDepth = 0;

  static void beginOsGateRoute() {
    _osGateRouteDepth++;
  }

  static void endOsGateRoute() {
    if (_osGateRouteDepth > 0) {
      _osGateRouteDepth--;
    }
  }

  @visibleForTesting
  static void debugResetOsGateDepthForTest() {
    _osGateRouteDepth = 0;
  }

  /// تعليم الهدف كـ "تم التعامل معه" لمنع التكرار (مثلاً لو Flutter دفع route
  /// من الـ OS وفي نفس الوقت وصل نفس الرابط عبر `app_links`).
  void markHandled(DeepLinkTarget target) {
    if (!target.isValid) return;
    _lastHandledKey = '${target.type.name}:${target.id}';
  }

  /// يستدعى من [DeepLinkService] عند توفّر هدف جديد.
  void handle(DeepLinkTarget target) {
    if (!target.isValid) {
      logger.w('DeepLinkRouterHandler: ignored invalid target ${target.originalUri}');
      return;
    }

    final DeepLinkDeferralCoordinator deferral = getIt<DeepLinkDeferralCoordinator>();
    if (!deferral.isSplashBootstrapComplete) {
      deferral.setPendingTarget(target);
      return;
    }

    final String uriStr = target.originalUri.toString();
    final DateTime now = DateTime.now();
    if (_lastDebouncedUri == uriStr &&
        _lastDebounceTime != null &&
        now.difference(_lastDebounceTime!) < _duplicateUriDebounce) {
      return;
    }
    _lastDebouncedUri = uriStr;
    _lastDebounceTime = now;

    final key = '${target.type.name}:${target.id}';
    if (key == _lastHandledKey) return;
    _lastHandledKey = key;

    WidgetsBinding.instance.addPostFrameCallback((_) => _navigate(target));
  }

  void _navigate(DeepLinkTarget target) {
    final NavigatorState? state = navigatorKey.currentState;
    if (state == null) {
      // لم يكتمل بناء الـ Navigator بعد، أعد المحاولة بعد فريم.
      WidgetsBinding.instance.addPostFrameCallback((_) => _navigate(target));
      return;
    }

    while (_osGateRouteDepth > 0 && state.canPop()) {
      state.pop();
    }
    if (_osGateRouteDepth > 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _navigate(target));
      return;
    }

    switch (target.type) {
      case DeepLinkType.post:
        state.pushNamed(AppRoutesConstants.postDetailsView, arguments: target.id);
        break;
      case DeepLinkType.tool:
        state.pushNamed(AppRoutesConstants.toolDeepLinkView, arguments: target.id);
        break;
      case DeepLinkType.unknown:
        break;
    }
  }
}
