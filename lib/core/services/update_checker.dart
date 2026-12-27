import 'dart:convert';
import 'package:http/http.dart' as http;

class UpdateInfo {
  final String latestVersion;
  final String currentVersion;
  final String title;
  final String notes;
  final String downloadUrl;
  final bool hasUpdate;

  const UpdateInfo({
    required this.latestVersion,
    required this.currentVersion,
    required this.title,
    required this.notes,
    required this.downloadUrl,
    required this.hasUpdate,
  });
}

/// Checks Haji Nadeem Taslim's main GitHub repository for update notifications!
/// Supports either:
/// 1. GitHub Releases API: /repos/{owner}/{repo}/releases/latest
/// 2. Direct update.json manifest in main branch: raw.githubusercontent.com/{owner}/{repo}/main/update.json
class AppUpdateService {
  static const String currentVersion = '2.0.0';

  static int _compareSemver(String a, String b) {
    final pa = a.replaceFirst(RegExp(r'^[vV]'), '').split('.').map((e) => int.tryParse(e) ?? 0).toList();
    final pb = b.replaceFirst(RegExp(r'^[vV]'), '').split('.').map((e) => int.tryParse(e) ?? 0).toList();
    for (int i = 0; i < 3; i++) {
      final va = i < pa.length ? pa[i] : 0;
      final vb = i < pb.length ? pb[i] : 0;
      if (va != vb) return va.compareTo(vb);
    }
    return 0;
  }

  static Future<UpdateInfo?> checkForUpdates({
    String owner = 'nadeemtaslim',
    String repo = 'salah-plus',
  }) async {
    // 1. Try update.json on main branch first (works even for simple commits!)
    try {
      final r = await http
          .get(Uri.parse('https://raw.githubusercontent.com/$owner/$repo/main/update.json'))
          .timeout(const Duration(seconds: 6));
      if (r.statusCode == 200) {
        final d = jsonDecode(r.body) as Map<String, dynamic>;
        final ver = (d['version'] ?? currentVersion).toString();
        return UpdateInfo(
          latestVersion: ver,
          currentVersion: currentVersion,
          title: (d['title'] ?? 'Salah Plus Update $ver').toString(),
          notes: (d['notes'] ?? '').toString(),
          downloadUrl: (d['download_url'] ?? 'https://github.com/$owner/$repo').toString(),
          hasUpdate: _compareSemver(ver, currentVersion) > 0,
        );
      }
    } catch (_) {}

    // 2. Fallback to GitHub Releases API
    try {
      final r = await http
          .get(Uri.parse('https://api.github.com/repos/$owner/$repo/releases/latest'))
          .timeout(const Duration(seconds: 6));
      if (r.statusCode == 200) {
        final d = jsonDecode(r.body) as Map<String, dynamic>;
        final tag = (d['tag_name'] ?? currentVersion).toString();
        return UpdateInfo(
          latestVersion: tag,
          currentVersion: currentVersion,
          title: (d['name'] ?? 'Salah Plus $tag').toString(),
          notes: (d['body'] ?? '').toString(),
          downloadUrl: (d['html_url'] ?? 'https://github.com/$owner/$repo').toString(),
          hasUpdate: _compareSemver(tag, currentVersion) > 0,
        );
      }
    } catch (_) {}

    return null;
  }
}
