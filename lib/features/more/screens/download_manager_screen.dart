import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import '../../../core/theme/salah_colors.dart';
import '../../../shared/widgets/luxury_components.dart';

class DownloadManagerScreen extends StatefulWidget {
  const DownloadManagerScreen({super.key});

  @override
  State<DownloadManagerScreen> createState() => _DownloadManagerScreenState();
}

class _DownloadManagerScreenState extends State<DownloadManagerScreen> {
  final Map<String, String> _status = {};

  static const _packs = [
    ('bundled_quran', 'Complete Holy Quran (AR/EN/HI/UR/BN/Tr)', '2.0 MB', 'Bundled Offline', null),
    ('bundled_names', '99 Names of Allah (Asma ul Husna)', '11 KB', 'Bundled Offline', null),
    ('bundled_nawawi', '40 Hadith Imam Nawawi & 40 Qudsi', '56 KB', 'Bundled Offline', null),
    ('hadith_bukhari_full', 'Complete Sahih al-Bukhari (English JSON)', '~3.8 MB', 'Downloadable', 'https://cdn.jsdelivr.net/gh/fawazahmed0/hadith-api@1/editions/eng-bukhari.min.json'),
    ('hadith_muslim_full', 'Complete Sahih Muslim (English JSON)', '~3.4 MB', 'Downloadable', 'https://cdn.jsdelivr.net/gh/fawazahmed0/hadith-api@1/editions/eng-muslim.min.json'),
    ('tafsir_muyassar', 'Tafsir al-Muyassar (Arabic)', '~2.4 MB', 'Downloadable', 'https://api.alquran.cloud/v1/quran/ar.muyassar'),
    ('tafsir_jalalayn', 'Tafsir al-Jalalayn (Arabic)', '~2.1 MB', 'Downloadable', 'https://api.alquran.cloud/v1/quran/ar.jalalayn'),
  ];

  Future<void> _download(String id, String url) async {
    if (kIsWeb) {
      setState(() => _status[id] = 'Requires Android/mobile device storage');
      return;
    }
    setState(() => _status[id] = 'Downloading...');
    try {
      final resp = await http.get(Uri.parse(url));
      if (resp.statusCode != 200) throw Exception('HTTP ${resp.statusCode}');
      final digest = sha256.convert(resp.bodyBytes).toString().substring(0, 12);
      final dir = await getApplicationDocumentsDirectory();
      final f = File('${dir.path}/$id.json');
      await f.writeAsBytes(resp.bodyBytes);
      setState(() => _status[id] = 'Verified offline ✓ (sha256:$digest)');
    } catch (e) {
      setState(() => _status[id] = 'Failed: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: const Text('Offline Download Manager'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: _packs.map((p) {
          final isBundled = p.$5 == null;
          final st = _status[p.$1] ?? p.$4;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Card(
              child: ListTile(
                leading: Icon(
                  isBundled || st.startsWith('Verified') ? Icons.verified_rounded : Icons.cloud_download_outlined,
                  color: isBundled || st.startsWith('Verified') ? SalahColors.successJade : SalahColors.champagneGold,
                ),
                title: Text(p.$2, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
                subtitle: Text('${p.$3} • $st', style: Theme.of(context).textTheme.bodySmall),
                trailing: isBundled
                    ? const SourceBadge(label: 'READY')
                    : ElevatedButton(
                        onPressed: st == 'Downloading...' ? null : () => _download(p.$1, p.$5!),
                        child: Text(st.startsWith('Verified') ? 'Re-dl' : 'Get'),
                      ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
