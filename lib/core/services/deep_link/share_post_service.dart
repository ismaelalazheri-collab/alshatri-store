import 'package:flutter/widgets.dart';
import 'package:share_plus/share_plus.dart';

import '../../constants/default_settings.dart';
import 'deep_link_constants.dart';

/// خدمة مركزية لمشاركة المنشورات (وأي محتوى مستقبلًا) عبر `share_plus`.
///
/// تنشئ نص رسالة عربية لطيفة + رابط Universal Link، مع دعم تحديد موقع
/// واجهة المشاركة على iPad (يتطلبه `share_plus`).
class SharePostService {
  const SharePostService();

  /// مشاركة منشور باستخدام معرّفه. يتولّى:
  /// 1) بناء الرابط: `https://yourapp.com/post/{postId}`
  /// 2) تجهيز رسالة عربية تحتوي مقتطفًا من الوصف (اختياري).
  /// 3) عرض ورقة المشاركة الأصلية للنظام.
  Future<void> sharePost({
    required BuildContext context,
    required String postId,
    String? description,
  }) async {
    final url = DeepLinkConstants.buildPostUrl(postId);
    final body = _buildShareText(url: url, description: description);

    final box = context.findRenderObject() as RenderBox?;
    final origin = box != null && box.attached
        ? box.localToGlobal(Offset.zero) & box.size
        : null;

    await Share.share(
      body,
      subject: 'منشور من ${DefaultSettings.appName}',
      sharePositionOrigin: origin,
    );
  }

  String _buildShareText({required String url, String? description}) {
    final snippet = (description ?? '').trim();
    if (snippet.isEmpty) {
      return 'شاهد هذا المنشور من ${DefaultSettings.appName}\n\n$url';
    }
    final trimmed = snippet.length > 140 ? '${snippet.substring(0, 140)}…' : snippet;
    return '$trimmed\n\nشاهد التفاصيل في تطبيق ${DefaultSettings.appName}\n$url';
  }
}
