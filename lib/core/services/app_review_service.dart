import 'package:flutter/foundation.dart';
import 'package:in_app_review/in_app_review.dart';

import '../helpers/helper_shared_preferences.dart';

/// خدمة طلب تقييم التطبيق من المستخدم بعد الأحداث الإيجابية (مثلاً: إتمام طلب).
///
/// تعتمد على مكتبة [in_app_review] لعرض نافذة التقييم الأصلية في النظام،
/// وتستخدم [HelperSharedPreferences] لمنع تكرار الطلب بشكل مزعج للمستخدم.
class AppReviewService {
  AppReviewService({InAppReview? inAppReview})
      : _inAppReview = inAppReview ?? InAppReview.instance;

  final InAppReview _inAppReview;

  /// معرّف التطبيق على متجر آبل، يُستخدم كنسخة احتياطية لفتح صفحة المتجر
  /// إن لم تكن نافذة التقييم متاحة على الجهاز.
  static const String _appleAppId = '6758062056';

  static const String _lastRequestedAtKey = 'app_review_last_requested_at_ms';

  /// أقل فترة بين كل طلب تقييم وآخر، احترامًا لتجربة المستخدم
  /// وتوافقًا مع سياسة آبل (لن تظهر النافذة أكثر من 3 مرات في السنة على iOS).
  static const Duration _minimumCooldown = Duration(days: 60);

  bool _shownInThisSession = false;

  /// يطلب من النظام عرض نافذة تقييم التطبيق بعد إتمام الطلب بنجاح.
  ///
  /// - يتم العرض مرة واحدة فقط في كل جلسة تشغيل للتطبيق.
  /// - يحترم فترة [_minimumCooldown] بين كل طلب وآخر.
  /// - يستخدم نافذة التقييم الأصلية إن كانت متاحة، وإلا يفتح صفحة المتجر.
  Future<void> requestReviewAfterOrder() async {
    if (_shownInThisSession) return;
    if (!_isCooldownElapsed()) return;

    _shownInThisSession = true;

    try {
      if (await _inAppReview.isAvailable()) {
        await _inAppReview.requestReview();
      } else {
        await _inAppReview.openStoreListing(appStoreId: _appleAppId);
      }
      await _markRequestedNow();
    } catch (e) {
      _shownInThisSession = false;
      debugPrint('AppReviewService: failed to request review: $e');
    }
  }

  bool _isCooldownElapsed() {
    final lastMillis = HelperSharedPreferences.getInt(_lastRequestedAtKey);
    if (lastMillis == 0) return true;

    final last = DateTime.fromMillisecondsSinceEpoch(lastMillis);
    return DateTime.now().difference(last) >= _minimumCooldown;
  }

  Future<void> _markRequestedNow() async {
    await HelperSharedPreferences.putInt(
      _lastRequestedAtKey,
      DateTime.now().millisecondsSinceEpoch,
    );
  }
}
