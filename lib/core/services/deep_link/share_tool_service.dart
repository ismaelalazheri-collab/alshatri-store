import 'package:flutter/widgets.dart';
import 'package:share_plus/share_plus.dart';

import '../../constants/default_settings.dart';
import '../../extensions/string_extension.dart';
import '../../../features/tools/data/tool_model.dart';
import 'deep_link_constants.dart';

/// خدمة مركزية لمشاركة الأدوات عبر `share_plus`.
///
/// تبني رابط Universal Link على صيغة:
/// `https://<host>/tool/{toolId}?companyName=...&categoryId=...&categoryName=...`
class ShareToolService {
  const ShareToolService();

  Future<void> shareTool({
    required BuildContext context,
    required ToolModel tool,
  }) async {
    final toolId = tool.id.validate();
    if (toolId.isEmpty) return;

    final url = DeepLinkConstants.buildToolUrl(
      toolId: toolId,
      companyName: tool.companyName,
      categoryId: tool.category.id,
      categoryName: tool.category.name,
    );

    final body = _buildShareText(url: url, toolName: tool.name, companyName: tool.companyName);

    final box = context.findRenderObject() as RenderBox?;
    final origin = box != null && box.attached ? box.localToGlobal(Offset.zero) & box.size : null;

    await Share.share(
      body,
      subject: 'أداة من ${DefaultSettings.appName}',
      sharePositionOrigin: origin,
    );
  }

  String _buildShareText({
    required String url,
    required String toolName,
    required String companyName,
  }) {
    final cn = companyName.trim();
    if (cn.isEmpty) {
      return 'شاهد أداة "$toolName" من ${DefaultSettings.appName}\n\n$url';
    }
    return 'شاهد أداة "$toolName" من $cn عبر ${DefaultSettings.appName}\n\n$url';
  }
}

