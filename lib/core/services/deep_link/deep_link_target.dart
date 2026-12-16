import 'deep_link_constants.dart';

/// الأنواع المدعومة حاليًا للوجهات. أضف عناصر جديدة لاحقًا (مثل profile).
enum DeepLinkType { post, tool, unknown }

/// تمثيل مُحلّل (Parsed) للرابط بعد استخراج المعلومات منه.
/// يُستخدم بعدها لتنفيذ التنقّل المناسب.
class DeepLinkTarget {
  final DeepLinkType type;
  final String? id;
  final String? companyName;
  final String? categoryId;
  final String? categoryName;
  final Uri originalUri;

  const DeepLinkTarget({
    required this.type,
    required this.originalUri,
    this.id,
    this.companyName,
    this.categoryId,
    this.categoryName,
  });

  bool get isValid => type != DeepLinkType.unknown && (id ?? '').isNotEmpty;

  factory DeepLinkTarget.parse(Uri uri) {
    final postId = DeepLinkConstants.extractPostId(uri);
    if (postId != null) {
      return DeepLinkTarget(type: DeepLinkType.post, originalUri: uri, id: postId);
    }

    final toolId = DeepLinkConstants.extractToolId(uri);
    if (toolId != null) {
      final qp = uri.queryParameters;
      return DeepLinkTarget(
        type: DeepLinkType.tool,
        originalUri: uri,
        id: toolId,
        companyName: qp['companyName'],
        categoryId: qp['categoryId'],
        categoryName: qp['categoryName'],
      );
    }
    return DeepLinkTarget(type: DeepLinkType.unknown, originalUri: uri);
  }
}
