import '../services_locator.dart';
import 'deep_link_router_handler.dart';
import 'deep_link_target.dart';

/// ينسّق بين فحوصات [SplashView] وتنفيذ روابط الـ deep link.
///
/// أثناء الـ bootstrap يُخزَّن آخر هدف صالح ثم يُنفَّذ بعد انتهاء الـ Splash
/// (عبر [flushPendingNavigation]) حتى لا تُستبدل شاشة التفاصيل بـ
/// `pushNamedAndRemoveUntil` القادم من الـ Splash.
class DeepLinkDeferralCoordinator {
  bool _splashBootstrapComplete = false;
  DeepLinkTarget? _pendingTarget;

  bool get isSplashBootstrapComplete => _splashBootstrapComplete;

  void markSplashBootstrapComplete() {
    _splashBootstrapComplete = true;
  }

  /// استعادة انتظار الـ Splash (مثلاً بعد استبدال مسار تالف بشاشة الـ Splash).
  void markSplashBootstrapIncomplete() {
    _splashBootstrapComplete = false;
  }

  void setPendingTarget(DeepLinkTarget target) {
    if (!target.isValid) return;
    _pendingTarget = target;
  }

  void flushPendingNavigation() {
    final DeepLinkTarget? pending = _pendingTarget;
    if (pending == null) return;
    _pendingTarget = null;
    getIt<DeepLinkRouterHandler>().handle(pending);
  }
}
