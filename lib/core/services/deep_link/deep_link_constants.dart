import '../../constants/default_settings.dart';

/// مسارات وصيغ روابط المشاركة (Deep Links / Universal Links / App Links).
///
/// كل المسارات يتم بناؤها وتفسيرها هنا فقط لضمان مصدر واحد للحقيقة
/// (Single Source of Truth) وسهولة إضافة روابط لاحقًا (post / profile / ...).
class DeepLinkConstants {
  const DeepLinkConstants._();

  /// نطاق الروابط (Universal / App Links). مثال: `shatiri-app.com`.
  static const String host = DefaultSettings.shareLinksHost;

  /// الرابط الأساسي. مثال: `https://shatiri-app.com`.
  static const String baseUrl = DefaultSettings.shareLinksBaseUrl;

  /// اسم مخطط مخصص (Custom Scheme) كاحتياط لو فشل الـ Universal Link.
  /// مثال: `shatiri://post/abc123`.
  static const String customScheme = 'shatiri';

  // -------- Path Segments --------
  static const String _postSegment = 'post';
  static const String _toolSegment = 'tool';

  /// مسار المنشور: `/post/{postId}`.
  static String postPath(String postId) => '/$_postSegment/$postId';

  /// مسار الأداة: `/tool/{toolId}`.
  static String toolPath(String toolId) => '/$_toolSegment/$toolId';

  /// رابط المشاركة الكامل لمنشور.
  /// مثال: `https://shatiri-app.com/post/abc123`.
  static String buildPostUrl(String postId) => '$baseUrl${postPath(postId)}';

  /// رابط المشاركة الكامل لأداة.
  /// مثال: `https://shatiri-app.com/tool/abc123?companyName=...&categoryId=...`.
  static String buildToolUrl({
    required String toolId,
    String? companyName,
    String? categoryId,
    String? categoryName,
  }) {
    final uri = Uri.parse('$baseUrl${toolPath(toolId)}').replace(
      queryParameters: <String, String>{
        if (companyName != null && companyName.trim().isNotEmpty) 'companyName': companyName.trim(),
        if (categoryId != null && categoryId.trim().isNotEmpty) 'categoryId': categoryId.trim(),
        if (categoryName != null && categoryName.trim().isNotEmpty) 'categoryName': categoryName.trim(),
      },
    );
    return uri.toString();
  }

  /// رابط المخطط المخصص لمنشور (احتياطي).
  /// مثال: `shatiri://post/abc123`.
  static String buildPostCustomSchemeUrl(String postId) =>
      '$customScheme:/${postPath(postId)}';

  /// رابط المخطط المخصص لأداة (احتياطي).
  /// مثال: `shatiri://tool/abc123`.
  static String buildToolCustomSchemeUrl(String toolId) =>
      '$customScheme:/${toolPath(toolId)}';

  /// تحقّق أن الرابط ينتمي لتطبيقنا.
  static bool isAppLink(Uri uri) {
    final isHttp = uri.scheme == 'https' || uri.scheme == 'http';
    if (isHttp && (uri.host == host || uri.host == 'www.$host' || uri.host == 'shatiri-sa.web.app' || uri.host == 'alshatiri-store-2026.web.app')) return true;
    if (uri.scheme == customScheme) return true;
    return false;
  }

  /// استخراج postId من الرابط إن كان مسار منشور صالح.
  /// يعيد null إذا لم يكن الرابط لمنشور.
  static String? extractPostId(Uri uri) {
    if (!isAppLink(uri)) return null;
    final segments = uri.pathSegments.where((s) => s.isNotEmpty).toList();
    if (segments.length >= 2 && segments.first == _postSegment) {
      final postId = segments[1].trim();
      if (postId.isEmpty) return null;
      return postId;
    }
    return null;
  }

  /// استخراج toolId من الرابط إن كان مسار أداة صالح.
  /// يعيد null إذا لم يكن الرابط لأداة.
  static String? extractToolId(Uri uri) {
    if (!isAppLink(uri)) return null;
    final segments = uri.pathSegments.where((s) => s.isNotEmpty).toList();
    if (segments.length >= 2 && segments.first == _toolSegment) {
      final toolId = segments[1].trim();
      if (toolId.isEmpty) return null;
      return toolId;
    }
    return null;
  }
}
