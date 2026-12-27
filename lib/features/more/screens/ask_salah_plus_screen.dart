import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/services/content_repository.dart';
import '../../../core/services/settings_provider.dart';
import '../../../core/theme/salah_colors.dart';
import '../../../shared/widgets/luxury_components.dart';
import 'search_screen.dart';

/// Fixed Source-Grounded Ask Salah Plus Assistant.
/// Searches across Complete Quran (6,236 ayahs), Hisnul Muslim + Quranic Duas (290),
/// Hadith Nawawi, and 99 Names — NEVER crashes, NEVER fabricates rulings!
class AskSalahPlusScreen extends ConsumerStatefulWidget {
  const AskSalahPlusScreen({super.key});

  @override
  ConsumerState<AskSalahPlusScreen> createState() => _AskSalahPlusScreenState();
}

class _AskSalahPlusScreenState extends ConsumerState<AskSalahPlusScreen> {
  final _ctrl = TextEditingController();
  bool _loading = false;
  final List<({bool user, String text, String? ref, String? ar, String? route})> _msgs = [
    (
      user: false,
      text: 'Assalamu Alaikum! Ask Salah Plus searches your complete offline library (Quran, Hadith Nawawi, 290 Duas & 99 Names). Try tapping a topic below or typing any question — I only return verified sources with citations and never invent Fatwas.',
      ref: 'Verified Offline Engine',
      ar: null,
      route: null,
    ),
  ];

  static const _quickTopics = ['patience', 'mercy', 'parents', 'forgiveness', 'namaz', 'rizq', 'sleep', 'travel', 'knowledge', 'anxiety'];

  Future<void> _ask(String raw) async {
    final q = raw.trim();
    if (q.isEmpty || _loading) return;
    _ctrl.clear();
    setState(() {
      _loading = true;
      _msgs.add((user: true, text: q, ref: null, ar: null, route: null));
    });

    try {
      final stopWords = {'what', 'does', 'islam', 'say', 'about', 'for', 'the', 'and', 'how', 'with', 'dua', 'please', 'tell', 'me', 'is', 'in', 'to', 'of', 'a', 'an', 'my'};
      final tokens = q
          .toLowerCase()
          .replaceAll(RegExp(r'[^a-z0-9\s]'), ' ')
          .split(RegExp(r'\s+'))
          .where((w) => w.length >= 3 && !stopWords.contains(w))
          .toList();
      final searchTerms = <String>{
        ...SearchSynonyms.expand(q),
        for (final t in tokens) ...SearchSynonyms.expand(t),
      }.where((e) => e.length >= 3).toList();
      if (searchTerms.isEmpty) searchTerms.add(q.toLowerCase());

      final lang = ref.read(settingsProvider).quranTranslationLang;
      final repo = ContentRepository.instance;
      final matches = <({String text, String ref, String? ar, String? route})>[];

      // 1. Duas (290 entries)
      final duas = await repo.getQuranicDuas();
      for (final d in duas) {
        final hay = '${d.title} ${d.category} ${d.en}'.toLowerCase();
        if (searchTerms.any((t) => hay.contains(t))) {
          matches.add((text: '${d.title}\n${d.translationFor(lang)}', ref: d.source, ar: d.ar, route: '/dua'));
          if (matches.length >= 2) break;
        }
      }

      // 2. Hadith Nawawi
      final nawawi = await repo.getHadiths('nawawi');
      for (final h in nawawi) {
        final hay = (h.en ?? '').toLowerCase();
        if (searchTerms.any((t) => hay.contains(t))) {
          matches.add((
            text: (h.textFor(lang)).length > 320 ? '${h.textFor(lang).substring(0, 320)}…' : h.textFor(lang),
            ref: '40 Hadith Nawawi #${h.num}',
            ar: h.ar,
            route: '/hadith',
          ));
          if (matches.length >= 4) break;
        }
      }

      // 3. Quran search across all 6,236 ayahs
      for (final t in searchTerms.take(3)) {
        final qHits = await repo.searchQuran(t, edition: lang, limit: 2);
        for (final qh in qHits) {
          matches.add((
            text: qh.text,
            ref: 'Holy Quran ${qh.surah}:${qh.ayah}',
            ar: qh.arabic,
            route: '/quran/read/${qh.surah}?ayah=${qh.ayah}',
          ));
        }
        if (matches.length >= 5) break;
      }

      if (mounted) {
        setState(() {
          if (matches.isEmpty) {
            _msgs.add((
              user: false,
              text: 'No exact match found offline for "$q". Try one word like "patience", "mercy", "parents", "prayer", or "forgiveness". For personal rulings, please consult a qualified Islamic scholar.',
              ref: 'No fabricated answer',
              ar: null,
              route: null,
            ));
          } else {
            for (final m in matches.take(4)) {
              _msgs.add((user: false, text: m.text, ref: m.ref, ar: m.ar, route: m.route));
            }
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _msgs.add((
              user: false,
              text: 'Search error: $e',
              ref: 'Error',
              ar: null,
              route: null,
            )));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ask Salah Plus')),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            color: SalahColors.champagneGold.withValues(alpha: 0.14),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: const Text(
              'Offline Source-Grounded Engine • Verbatim Quran, Hadith & Duas • Zero hallucinations.',
              style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600),
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              children: _quickTopics.map((t) => Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ActionChip(label: Text(t, style: const TextStyle(fontSize: 11.5)), onPressed: () => _ask(t)),
                  )).toList(),
            ),
          ),
          if (_loading) const LinearProgressIndicator(),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _msgs.length,
              itemBuilder: (ctx, i) {
                final m = _msgs[i];
                return Align(
                  alignment: m.user ? Alignment.centerRight : Alignment.centerLeft,
                  child: InkWell(
                    onTap: m.route != null ? () => context.push(m.route!) : null,
                    child: Container(
                      constraints: const BoxConstraints(maxWidth: 330),
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: m.user ? SalahColors.royalEmerald : Theme.of(context).colorScheme.surface,
                        borderRadius: BorderRadius.circular(18),
                        border: m.user ? null : Border.all(color: Theme.of(context).dividerColor),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (m.ar != null && m.ar!.isNotEmpty) ...[
                            ArabicText(m.ar!.length > 180 ? '${m.ar!.substring(0, 180)}…' : m.ar!, size: 19),
                            const SizedBox(height: 6),
                          ],
                          Text(m.text, style: TextStyle(color: m.user ? Colors.white : null, fontSize: 14, height: 1.5)),
                          if (m.ref != null) ...[
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Flexible(child: SourceBadge(label: m.ref!)),
                                if (m.route != null) ...[
                                  const SizedBox(width: 6),
                                  const Icon(Icons.open_in_new, size: 13, color: SalahColors.champagneGold),
                                ],
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _ctrl,
                      onSubmitted: _ask,
                      decoration: const InputDecoration(hintText: 'Ask a topic (e.g., patience, sleep, parents)...'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    style: IconButton.styleFrom(backgroundColor: SalahColors.royalEmerald),
                    onPressed: () => _ask(_ctrl.text),
                    icon: const Icon(Icons.send_rounded, color: Colors.white),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
