import 'dart:convert';
import 'package:http/http.dart' as http;

class UpdateInfo {
  final String latestVersion;
  final String currentVersion;
  final String title;
  final String notes;
  final String downloadUrl;
  final String apkUrl;
  final bool hasUpdate;

  const UpdateInfo({
    required this.latestVersion,
    required this.currentVersion,
    required this.title,
    required this.notes,
    required this.downloadUrl,
    this.apkUrl = '',
    required this.hasUpdate,
  });

  bool get hasDirectApk => apkUrl.toLowerCase().endsWith('.apk');
}

/// Checks Haji Nadeem Taslim's main GitHub repository for update notifications
/// and resolves the direct `.apk` URL for one-tap in-app download & install!
class AppUpdateService {
  static const String currentVersion = '6.2.0';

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
    // 1. Try update.json manifest first
    try {
      final r = await http
          .get(Uri.parse('https://raw.githubusercontent.com/$owner/$repo/main/update.json'))
          .timeout(const Duration(seconds: 6));
      if (r.statusCode == 200) {
        final d = jsonDecode(r.body) as Map<String, dynamic>;
        final latest = (d['version'] ?? currentVersion).toString();
        final apk = (d['apk_url_arm64'] ?? d['apk_url'] ?? '').toString();
        final fallbackUrl = (d['download_url'] ?? 'https://github.com/$owner/$repo/releases/latest').toString();
        return UpdateInfo(
          latestVersion: latest,
          currentVersion: currentVersion,
          title: (d['title'] ?? 'Salah Plus Update').toString(),
          notes: (d['notes'] ?? '').toString(),
          downloadUrl: apk.isNotEmpty ? apk : fallbackUrl,
          apkUrl: apk.isNotEmpty ? apk : (fallbackUrl.toLowerCase().endsWith('.apk') ? fallbackUrl : ''),
          hasUpdate: _compareSemver(latest, currentVersion) > 0,
        );
      }
    } catch (_) {}

    // 2. Fallback: GitHub Releases API (auto-picks arm64 APK asset!)
    try {
      final r = await http
          .get(
            Uri.parse('https://api.github.com/repos/$owner/$repo/releases/latest'),
            headers: const {'Accept': 'application/vnd.github+json'},
          )
          .timeout(const Duration(seconds: 6));
      if (r.statusCode == 200) {
        final d = jsonDecode(r.body) as Map<String, dynamic>;
        final latest = (d['tag_name'] ?? currentVersion).toString().replaceFirst(RegExp(r'^[vV]'), '');
        final assets = (d['assets'] as List?) ?? const [];
        String apkUrl = '';
        for (final a in assets) {
          final dl = (a['browser_download_url'] ?? '').toString();
          if (dl.toLowerCase().contains('arm64') && dl.toLowerCase().endsWith('.apk')) {
            apkUrl = dl;
            break;
          }
          if (apkUrl.isEmpty && dl.toLowerCase().endsWith('.apk')) {
            apkUrl = dl;
          }
        }
        return UpdateInfo(
          latestVersion: latest,
          currentVersion: currentVersion,
          title: (d['name'] ?? 'Salah Plus $latest').toString(),
          notes: (d['body'] ?? '').toString(),
          downloadUrl: apkUrl.isNotEmpty ? apkUrl : (d['html_url'] ?? 'https://github.com/$owner/$repo').toString(),
          apkUrl: apkUrl,
          hasUpdate: _compareSemver(latest, currentVersion) > 0,
        );
      }
    } catch (_) {}
    return null;
  }
}
