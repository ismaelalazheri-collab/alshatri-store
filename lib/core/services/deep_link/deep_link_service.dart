import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter/foundation.dart';

import '../services_locator.dart';
import 'deep_link_target.dart';

/// تعريف نوع المُعالج (Handler) الذي يتلقى الوجهات المُحلّلة.
typedef DeepLinkHandler = void Function(DeepLinkTarget target);

/// خدمة Deep Linking مركزية تعتمد على [AppLinks]:
/// * تستقبل الرابط الذي فتح التطبيق من حالة الإغلاق (cold start).
/// * تستقبل الروابط أثناء عمل التطبيق (background / foreground).
/// * تُحلّل الرابط وتمرّره لكل المستمعين المسجّلين.
///
/// الخدمة مصمّمة لتكون reusable وقابلة للتوسّع لأنواع روابط أخرى مستقبلًا.
class DeepLinkService {
  DeepLinkService({AppLinks? appLinks}) : _appLinks = appLinks ?? AppLinks();

  final AppLinks _appLinks;
  final List<DeepLinkHandler> _handlers = <DeepLinkHandler>[];

  StreamSubscription<Uri>? _linkStreamSubscription;

  /// آخر وجهة استُلمت قبل تسجيل أي مستمع — تُسلَّم تلقائيًا عند أول تسجيل.
  DeepLinkTarget? _pendingTarget;

  bool _initialized = false;

  static const Duration _dispatchDebounce = Duration(milliseconds: 900);
  String? _lastDispatchedUriStr;
  DateTime? _lastDispatchTime;

  /// يهيّئ الاستماع للروابط (cold start + stream).
  /// آمن للاستدعاء أكثر من مرة.
  Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;

    try {
      final Uri? initialUri = await _appLinks.getInitialLink();
      if (initialUri != null) {
        _dispatch(DeepLinkTarget.parse(initialUri));
      }
    } catch (e) {
      logger.e('DeepLinkService.initialUri error: $e');
    }

    _linkStreamSubscription = _appLinks.uriLinkStream.listen(
      (Uri uri) => _dispatch(DeepLinkTarget.parse(uri)),
      onError: (Object error) => logger.e('DeepLinkService.uriLinkStream error: $error'),
      cancelOnError: false,
    );
  }

  /// تسجيل مستمع لاستلام الروابط المُحلّلة.
  /// يُسلَّم لكل مستمع جديد آخر هدف معلّق (إن وُجد) لتفادي تفويت الرابط
  /// إذا وصل قبل بناء الواجهة.
  void addHandler(DeepLinkHandler handler) {
    if (_handlers.contains(handler)) return;
    _handlers.add(handler);
    final pending = _pendingTarget;
    if (pending != null) {
      _pendingTarget = null;
      try {
        handler(pending);
      } catch (e) {
        logger.e('DeepLinkService handler error: $e');
      }
    }
  }

  void removeHandler(DeepLinkHandler handler) {
    _handlers.remove(handler);
  }

  /// محاكاة استلام رابط (للاختبار من داخل الكود أو Debug فقط).
  @visibleForTesting
  void debugInject(Uri uri) => _dispatch(DeepLinkTarget.parse(uri));

  void _dispatch(DeepLinkTarget target) {
    if (!target.isValid) return;

    final String u = target.originalUri.toString();
    final DateTime now = DateTime.now();
    if (_lastDispatchedUriStr == u &&
        _lastDispatchTime != null &&
        now.difference(_lastDispatchTime!) < _dispatchDebounce) {
      return;
    }
    _lastDispatchedUriStr = u;
    _lastDispatchTime = now;

    if (_handlers.isEmpty) {
      _pendingTarget = target;
      return;
    }
    for (final handler in List<DeepLinkHandler>.from(_handlers)) {
      try {
        handler(target);
      } catch (e) {
        logger.e('DeepLinkService dispatch error: $e');
      }
    }
  }

  Future<void> dispose() async {
    await _linkStreamSubscription?.cancel();
    _linkStreamSubscription = null;
    _handlers.clear();
    _pendingTarget = null;
    _initialized = false;
  }
}
