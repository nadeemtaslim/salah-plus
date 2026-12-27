import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/services/content_repository.dart';
import '../../../core/services/settings_provider.dart';
import '../../../core/theme/salah_colors.dart';
import '../../../shared/widgets/luxury_components.dart';

class TafsirTaskhirScreen extends ConsumerStatefulWidget {
  const TafsirTaskhirScreen({super.key});

  @override
  ConsumerState<TafsirTaskhirScreen> createState() => _TafsirTaskhirScreenState();
}

class _TafsirTaskhirScreenState extends ConsumerState<TafsirTaskhirScreen> {
  int _surah = 1;
  String _tafsirLang = 'en'; // en, ar, ur

  @override
  Widget build(BuildContext context) {
    final qLang = ref.watch(settingsProvider).quranTranslationLang;
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Full Tafsir & Taskhir'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Full Quran Tafsir'),
              Tab(text: 'Taskhir Verses'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // FULL 114-SURAH OFFLINE TAFSIR READER
            Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 10, 14, 6),
                  child: Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<int>(
                          value: _surah,
                          decoration: const InputDecoration(labelText: 'Surah (1–114)', isDense: true),
                          items: List.generate(114, (i) => DropdownMenuItem(value: i + 1, child: Text('Surah ${i + 1}'))),
                          onChanged: (v) => setState(() => _surah = v ?? 1),
                        ),
                      ),
                      const SizedBox(width: 8),
                      SegmentedButton<String>(
                        segments: const [
                          ButtonSegment(value: 'en', label: Text('EN')),
                          ButtonSegment(value: 'ar', label: Text('AR')),
                          ButtonSegment(value: 'ur', label: Text('UR')),
                        ],
                        selected: {_tafsirLang},
                        onSelectionChanged: (v) => setState(() => _tafsirLang = v.first),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      _tafsirLang == 'en'
                          ? 'Offline: Al-Mukhtasar Concise Tafsir (114 Surahs)'
                          : (_tafsirLang == 'ar'
                              ? 'Offline: Tafsir al-Muyassar — King Fahad Complex (114 Surahs)'
                              : 'Offline: Tazkirul Quran — Urdu (114 Surahs)'),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ),
                Expanded(
                  child: FutureBuilder<List<dynamic>>(
                    future: Future.wait([
                      ContentRepository.instance.getSurahAyahs(_surah),
                      ContentRepository.instance.getSurahTafsir(_tafsirLang, _surah),
                    ]),
                    builder: (ctx, snap) {
                      if (snap.hasError) {
                        return Center(child: Text('Tafsir error: ${snap.error}'));
                      }
                      if (!snap.hasData) return const Center(child: CircularProgressIndicator());
                      final ayahs = snap.data![0] as List<QuranAyah>;
                      final tafsirs = snap.data![1] as List<String>;
                      return ListView.builder(
                        padding: const EdgeInsets.all(14),
                        itemCount: ayahs.length,
                        itemBuilder: (ctx, i) {
                          final a = ayahs[i];
                          final t = i < tafsirs.length ? tafsirs[i] : '';
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Card(
                              child: Padding(
                                padding: const EdgeInsets.all(14),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    SourceBadge(label: 'Surah $_surah : Ayah ${a.numberInSurah}'),
                                    const SizedBox(height: 8),
                                    ArabicText(a.arabic, size: 21),
                                    const Divider(height: 16),
                                    Directionality(
                                      textDirection: (_tafsirLang == 'ar' || _tafsirLang == 'ur')
                                          ? TextDirection.rtl
                                          : TextDirection.ltr,
                                      child: Text(
                                        t,
                                        style: TextStyle(
                                          fontSize: 14,
                                          height: _tafsirLang == 'ur' ? 2.0 : 1.55,
                                          fontFamily: _tafsirLang == 'ur' ? 'NotoNastaliqUrdu' : (_tafsirLang == 'ar' ? 'Amiri' : 'Inter'),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),

            // TASKHIR VERSES
            FutureBuilder<List<Map<String, dynamic>>>(
              future: ContentRepository.instance.getTaskhirVerses(),
              builder: (context, snap) {
                if (snap.hasError) return Center(child: Text('Error: ${snap.error}'));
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
                          'Verified Quranic Taskhir verses covering creation subjected for human benefit (Sun, Moon, Oceans, Winds, Stars, Earth & Resources).',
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
                                  Text((v[qLang] ?? v['en']).toString(), style: const TextStyle(fontSize: 14, height: 1.5)),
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
          ],
        ),
      ),
    );
  }
}
