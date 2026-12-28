import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/services/content_repository.dart';
import '../../../core/services/settings_provider.dart';
import '../../../shared/widgets/luxury_components.dart';

/// Unified offline search across Quran (6,236 ayahs), Hadith, Duas & 99 Names
/// with South Asian transliteration synonym expansion.
class SearchSynonyms {
  static const Map<String, List<String>> groups = {
    'salah': ['salah', 'salat', 'namaz', 'prayer'],
    'adhan': ['adhan', 'azan', 'azaan', 'call to prayer'],
    'wudu': ['wudu', 'wuzu', 'ablution'],
    'fajr': ['fajr', 'fajar', 'dawn'],
    'dhuhr': ['dhuhr', 'zuhr', 'zohar', 'noon'],
    'jamaat': ['jamaat', 'jamat', 'iqamah', 'congregation'],
    'dua': ['dua', 'duaa', 'supplication', 'pray'],
    'rizq': ['rizq', 'rizk', 'provision', 'sustenance'],
  };

  static List<String> expand(String raw) {
    final q = raw.trim().toLowerCase();
    if (q.isEmpty) return [];
    final out = <String>{q};
    for (final list in groups.values) {
      if (list.any((w) => q.contains(w) || w == q)) {
        out.addAll(list);
      }
    }
    return out.toList();
  }
}

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _ctrl = TextEditingController();
  bool _searching = false;
  List<({String kind, String title, String snippet, String? ar, String? route})> _results = [];

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _runSearch(String query) async {
    final terms = SearchSynonyms.expand(query);
    if (terms.isEmpty) return;
    setState(() => _searching = true);
    final lang = ref.read(settingsProvider).quranTranslationLang;
    final repo = ContentRepository.instance;
    final hits = <({String kind, String title, String snippet, String? ar, String? route})>[];

    // 1. Duas
    final duas = await repo.getQuranicDuas();
    for (final d in duas) {
      final hay = '${d.title} ${d.category} ${d.en} ${d.source} ${d.tr}'.toLowerCase();
      if (terms.any((t) => hay.contains(t))) {
        hits.add((kind: 'DUA', title: d.title, snippet: d.translationFor(lang), ar: d.ar, route: '/dua'));
      }
    }

    // 2. 99 Names
    final names = await repo.getAsmaUlHusna();
    for (final n in names) {
      final m = ((n['en'] as Map?)?['meaning'] ?? '').toString();
      final hay = '${n['transliteration']} $m ${n['name']}'.toLowerCase();
      if (terms.any((t) => hay.contains(t))) {
        hits.add((kind: 'NAME', title: '${n['transliteration']} (#${n['number']})', snippet: m, ar: n['name'].toString(), route: '/names99'));
      }
    }

    // 3. Hadith (Nawawi + Bukhari starter)
    for (final col in ['nawawi', 'bukhari']) {
      final list = await repo.getHadiths(col);
      for (final h in list) {
        final hay = '${h.en ?? ''} ${h.num}'.toLowerCase();
        if (terms.any((t) => hay.contains(t))) {
          hits.add((kind: col.toUpperCase(), title: '${col.toUpperCase()} #${h.num}', snippet: h.textFor(lang), ar: h.ar, route: '/hadith'));
          if (hits.length > 45) break;
        }
      }
    }

    // 4. Quran (search first primary term across all 6,236 ayahs!)
    final qHits = await repo.searchQuran(terms.first, edition: lang, limit: 25);
    for (final q in qHits) {
      hits.add((kind: 'QURAN', title: 'Holy Quran ${q.surah}:${q.ayah}', snippet: q.text, ar: q.arabic, route: '/quran/read/${q.surah}?ayah=${q.ayah}'));
    }

    if (mounted) {
      setState(() {
        _results = hits;
        _searching = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: const Text('Unified Islamic Search'))),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _ctrl,
                    onSubmitted: _runSearch,
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.search),
                      hintText: 'Try: Namaz, Rizq, Mercy, Forgiveness, Azan...',
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(onPressed: () => _runSearch(_ctrl.text), child: const Text('Go')),
              ],
            ),
          ),
          if (_searching) const LinearProgressIndicator(),
          Expanded(
            child: _results.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        'Searches offline across 6,236 Quran ayahs, Bukhari/Nawawi Hadith, Quranic Duas & 99 Names — with South Asian spelling aliases (Salah/Namaz, Adhan/Azan, Wudu/Wuzu, Dhuhr/Zuhr, Rizq/Rizk).',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                    itemCount: _results.length,
                    itemBuilder: (ctx, i) {
                      final r = _results[i];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Card(
                          child: ListTile(
                            onTap: r.route != null ? () => context.push(r.route!) : null,
                            title: Row(
                              children: [
                                SourceBadge(label: r.kind),
                                const SizedBox(width: 8),
                                Expanded(child: Text(r.title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5))),
                              ],
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                if (r.ar != null && r.ar!.isNotEmpty) ...[
                                  const SizedBox(height: 6),
                                  ArabicText(r.ar!.length > 120 ? '${r.ar!.substring(0, 120)}...' : r.ar!, size: 18),
                                ],
                                const SizedBox(height: 4),
                                Text(r.snippet, maxLines: 3, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13)),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
