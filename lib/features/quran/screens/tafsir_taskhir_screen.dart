import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/services/content_repository.dart';
import '../../../core/services/settings_provider.dart';
import '../../../core/services/share_helper.dart';
import '../../../core/theme/salah_colors.dart';
import '../../../shared/widgets/luxury_components.dart';

class TafsirTaskhirScreen extends ConsumerStatefulWidget {
  final int initialSurah;
  final int initialAyah;
  final String? initialLang;

  const TafsirTaskhirScreen({
    super.key,
    this.initialSurah = 1,
    this.initialAyah = 1,
    this.initialLang,
  });

  @override
  ConsumerState<TafsirTaskhirScreen> createState() => _TafsirTaskhirScreenState();
}

class _TafsirTaskhirScreenState extends ConsumerState<TafsirTaskhirScreen> {
  late int _surah;
  late String _tafsirLang; // en, ar, ur
  final ScrollController _scrollCtrl = ScrollController();

  @override
  void initState() {
    super.initState();
    _surah = widget.initialSurah.clamp(1, 114);
    _tafsirLang = (widget.initialLang == 'ar' || widget.initialLang == 'ur')
        ? widget.initialLang!
        : 'en';
    if (widget.initialAyah > 1) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Future.delayed(const Duration(milliseconds: 350), () {
          if (_scrollCtrl.hasClients) {
            final est = ((widget.initialAyah - 1) * 260.0)
                .clamp(0.0, _scrollCtrl.position.maxScrollExtent);
            _scrollCtrl.animateTo(est, duration: const Duration(milliseconds: 420), curve: Curves.easeOut);
          }
        });
      });
    }
  }

  @override
  void dispose() {
    _scrollCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final qLang = ref.watch(settingsProvider).quranTranslationLang;
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text('Full Tafsir & Tazkir'),
          ),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Tafsir & Intros'),
              Tab(text: 'Taskhir Verses'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // FULL 114-SURAH OFFLINE TAFSIR READER WITH REAL SURAH NAMES & INTROS
            FutureBuilder<List<dynamic>>(
              future: Future.wait([
                ContentRepository.instance.getSurahs(),
                ContentRepository.instance.getSurahIntros(),
              ]),
              builder: (ctx, metaSnap) {
                if (!metaSnap.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final surahs = metaSnap.data![0] as List<SurahMeta>;
                final intros = metaSnap.data![1] as Map<String, String>;
                final curMeta = surahs[(_surah - 1).clamp(0, surahs.length - 1)];
                final curIntro = intros['$_surah'] ?? '';

                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(14, 10, 14, 6),
                      child: Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<int>(
                              value: _surah,
                              isExpanded: true,
                              decoration: const InputDecoration(labelText: 'Select Surah', isDense: true),
                              items: surahs
                                  .map((sm) => DropdownMenuItem(
                                        value: sm.number,
                                        child: Text(
                                          '${sm.number}. ${sm.englishName}',
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ))
                                  .toList(),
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
                              ? 'Al-Mukhtasar Concise Tafsir • ${curMeta.englishName}'
                              : (_tafsirLang == 'ar'
                                  ? 'Tafsir al-Muyassar • ${curMeta.englishName}'
                                  : 'Tazkirul Quran (Urdu) • ${curMeta.englishName}'),
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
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
                            controller: _scrollCtrl,
                            padding: const EdgeInsets.all(14),
                            itemCount: ayahs.length + 1,
                            itemBuilder: (ctx, idx) {
                              if (idx == 0) {
                                return Container(
                                  margin: const EdgeInsets.only(bottom: 12),
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(18),
                                    gradient: const LinearGradient(
                                      colors: [Color(0xFF032D24), SalahColors.royalEmerald],
                                    ),
                                    border: Border.all(color: SalahColors.champagneGold.withValues(alpha: 0.45)),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              '${curMeta.englishName} — ${curMeta.englishNameTranslation}',
                                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16),
                                            ),
                                          ),
                                          ArabicText(curMeta.nameAr.replaceAll('سُورَةُ ', ''), size: 22, color: SalahColors.champagneGold),
                                        ],
                                      ),
                                      Text(
                                        '${curMeta.revelationType} • ${curMeta.numberOfAyahs} Ayahs',
                                        style: const TextStyle(color: SalahColors.softGold, fontSize: 11.5, fontWeight: FontWeight.w600),
                                      ),
                                      if (curIntro.isNotEmpty) ...[
                                        const SizedBox(height: 8),
                                        Text(
                                          curIntro,
                                          style: const TextStyle(color: Color(0xE6FAF9F5), fontSize: 13, height: 1.5),
                                        ),
                                      ],
                                    ],
                                  ),
                                );
                              }
                              final i = idx - 1;
                              final a = ayahs[i];
                              final t = i < tafsirs.length ? tafsirs[i] : '';
                              final isHighlighted = widget.initialSurah == _surah && widget.initialAyah == a.numberInSurah;
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: Card(
                                  color: isHighlighted ? SalahColors.champagneGold.withValues(alpha: 0.14) : null,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(18),
                                    side: BorderSide(
                                      color: isHighlighted ? SalahColors.champagneGold : Theme.of(context).dividerColor,
                                      width: isHighlighted ? 1.8 : 1,
                                    ),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.all(14),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.stretch,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: SourceBadge(label: '${curMeta.englishName} (${curMeta.number}:${a.numberInSurah})'),
                                            ),
                                            IconButton(
                                              tooltip: 'Open in Quran Reader',
                                              visualDensity: VisualDensity.compact,
                                              icon: const Icon(Icons.menu_book_outlined, size: 18),
                                              onPressed: () => context.push('/quran/read/${curMeta.number}?ayah=${a.numberInSurah}'),
                                            ),
                                            IconButton(
                                              tooltip: 'Share Tafsir',
                                              visualDensity: VisualDensity.compact,
                                              icon: const Icon(Icons.share_outlined, size: 18, color: SalahColors.champagneGold),
                                              onPressed: () => ShareHelper.shareText(
                                                title: 'Tafsir — ${curMeta.englishName} (${curMeta.number}:${a.numberInSurah})',
                                                arabic: a.arabic,
                                                body: t,
                                                source: _tafsirLang == 'en'
                                                    ? 'Al-Mukhtasar'
                                                    : (_tafsirLang == 'ar' ? 'Tafsir al-Muyassar' : 'Tazkirul Quran'),
                                              ),
                                            ),
                                          ],
                                        ),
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
                                              fontFamily: _tafsirLang == 'ur'
                                                  ? 'NotoNastaliqUrdu'
                                                  : (_tafsirLang == 'ar' ? 'Amiri' : 'Inter'),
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
                );
              },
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
                                      child: const Text('Open in Reader'),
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
