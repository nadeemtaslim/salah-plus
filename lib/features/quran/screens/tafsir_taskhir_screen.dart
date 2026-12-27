import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/services/content_repository.dart';
import '../../../core/services/settings_provider.dart';
import '../../../core/theme/salah_colors.dart';
import '../../../shared/widgets/luxury_components.dart';

class TafsirTaskhirScreen extends ConsumerWidget {
  const TafsirTaskhirScreen({super.key});

  static const _tafsirCatalog = [
    ('Tafsir al-Jalalayn', 'Arabic / EN', 'Classical concise exegesis — available via AlQuran Cloud API (ar.jalalayn).'),
    ('Tafsir Ibn Kathir', 'EN / AR / UR / BN', 'Available via licensed Quran Foundation / Download Manager editions.'),
    ('Tafsir as-Sa\'di', 'EN / AR', 'Clear thematic commentary — requires verified edition pack.'),
    ('Tafsir al-Muyassar', 'Arabic', 'King Fahad Quran Complex — available via AlQuran Cloud API (ar.muyassar).'),
    ('Maariful Quran', 'EN / UR / BN', 'Mufti Muhammad Shafi — add authorized edition after publisher permission.'),
    ('Tafheem-ul-Quran', 'UR / EN / HI / BN', 'Authorized publisher permission required before bundling.'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(settingsProvider).quranTranslationLang;
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Tafsir & Taskhir'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Taskhir Verses'),
              Tab(text: 'Tafsir Library'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            FutureBuilder<List<Map<String, dynamic>>>(
              future: ContentRepository.instance.getTaskhirVerses(),
              builder: (context, snap) {
                if (!snap.hasData) return const Center(child: CircularProgressIndicator());
                final items = snap.data!;
                return ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Card(
                      color: SalahColors.champagneGold.withValues(alpha: 0.12),
                      child: const Padding(
                        padding: EdgeInsets.all(14),
                        child: Text(
                          'Verified Quranic topic covering verses about Allah subjecting creation (Sun, Moon, Oceans, Winds, Stars, Earth & Resources) for human reflection and benefit. No unsupported spiritual formulas.',
                          style: TextStyle(fontSize: 13),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...items.map((v) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Card(
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(child: Text(v['topic'].toString(), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15))),
                                      SourceBadge(label: 'Quran ${v['ref']}'),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  ArabicText(v['ar'].toString(), size: 22),
                                  const SizedBox(height: 8),
                                  Text((v[lang] ?? v['en']).toString(), style: const TextStyle(fontSize: 14, height: 1.5)),
                                  const SizedBox(height: 6),
                                  Text(v['note'].toString(), style: Theme.of(context).textTheme.bodySmall),
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: TextButton(
                                      onPressed: () => context.push('/quran/read/${v['surah']}?ayah=${v['ayah']}'),
                                      child: const Text('Read in Surah'),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        )),
                  ],
                );
              },
            ),
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                ..._tafsirCatalog.map((t) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Card(
                        child: ListTile(
                          leading: const Icon(Icons.menu_book_outlined, color: SalahColors.champagneGold),
                          title: Text(t.$1, style: const TextStyle(fontWeight: FontWeight.w700)),
                          subtitle: Text('${t.$2}\n${t.$3}', style: Theme.of(context).textTheme.bodySmall),
                          isThreeLine: true,
                          trailing: TextButton(
                            onPressed: () => context.push('/downloads'),
                            child: const Text('Packs'),
                          ),
                        ),
                      ),
                    )),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
