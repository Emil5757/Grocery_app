import 'package:flutter/widgets.dart';
import 'package:share_plus/share_plus.dart';

/// Wraps `share_plus`: opens the phone's own share sheet (WhatsApp,
/// Messages, Mail, Copy...) like other apps do. On web it uses the
/// browser's share dialog where available.
abstract final class ShareUtil {
  /// `false` when the platform could not show a share sheet.
  static Future<bool> shareText(BuildContext context, String text, {String? subject}) async {
    // iPad needs to know where the sheet points from.
    final box = context.findRenderObject() as RenderBox?;
    final origin = box != null && box.hasSize ? box.localToGlobal(Offset.zero) & box.size : null;
    try {
      final result = await SharePlus.instance.share(
        ShareParams(text: text, subject: subject, sharePositionOrigin: origin),
      );
      return result.status != ShareResultStatus.unavailable;
    } catch (_) {
      return false;
    }
  }
}
