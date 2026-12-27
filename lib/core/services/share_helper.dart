import 'package:share_plus/share_plus.dart';

/// Shared helper ensuring every Share button includes the complete text,
/// authentic source reference (when applicable), and clean app attribution.
class ShareHelper {
  ShareHelper._();

  static const String appSignature = '— Shared via SALAH PLUS (By Haji Nadeem Taslim)';

  static String format({
    String? title,
    String? arabic,
    String? transliteration,
    required String body,
    String? source,
  }) {
    final parts = <String>[];
    if (title != null && title.trim().isNotEmpty) parts.add(title.trim());
    if (arabic != null && arabic.trim().isNotEmpty) parts.add(arabic.trim());
    if (transliteration != null && transliteration.trim().isNotEmpty) parts.add(transliteration.trim());
    if (body.trim().isNotEmpty) parts.add(body.trim());
    if (source != null && source.trim().isNotEmpty) parts.add('Reference: ${source.trim()}');
    parts.add(appSignature);
    return parts.join('\n\n');
  }

  static Future<void> shareText({
    String? title,
    String? arabic,
    String? transliteration,
    required String body,
    String? source,
  }) async {
    await Share.share(
      format(
        title: title,
        arabic: arabic,
        transliteration: transliteration,
        body: body,
        source: source,
      ),
      subject: title ?? 'SALAH PLUS',
    );
  }
}
