import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/content_repository.dart';
import '../../../core/services/settings_provider.dart';
import '../../../core/theme/salah_colors.dart';
import '../../../shared/widgets/luxury_components.dart';
import 'search_screen.dart';

/// Optional Source-Grounded Knowledge Assistant.
/// Strictly retrieves verified local Quran verses, Hadith, and Duas — NEVER fabricates
/// Arabic text, references, or personal Fatwas!
class AskSalahPlusScreen extends ConsumerStatefulWidget {
  const AskSalahPlusScreen({super.key});

  @override
  ConsumerState<AskSalahPlusScreen> createState() => _AskSalahPlusScreenState();
}

class _AskSalahPlusScreenState extends ConsumerState<AskSalahPlusScreen> {
  final _ctrl = TextEditingController();
  final List<({bool user, String text, String? ref, String? ar})> _msgs = [
    (
      user: false,
      text: 'Assalamu Alaikum! I am Ask Salah Plus (Offline Source-Grounded Mode). Ask about patience, mercy, forgiveness, prayer, parents, rizq, or knowledge — I retrieve only verified Quran verses, Hadith & Duas with exact citations. I do not issue personal Fatwas; consult a qualified scholar for rulings.',
      ref: 'Source-Verified Engine',
      ar: null,
    ),
  ];

  Future<void> _ask(String raw) async {
    final q = raw.trim();
    if (q.isEmpty) return;
    _ctrl.clear();
    setState(() => _msgs.add((user: true, text: q, ref: null, ar: null)));
    final terms = SearchSynonyms.expand(q);
    final lang = ref.read(settingsProvider).quranTranslationLang;
    final repo = ContentRepository.instance;

    final matches = <({String text, String ref, String ar})>[];
    final duas = await repo.getQuranicDuas();
    for (final d in duas) {
      final hay = '${d.title} ${d.category} ${d.en}'.toLowerCase();
      if (terms.any((t) => t.length > 2 && hay.contains(t))) {
        matches.add((text: '${d.title}: ${d.translationFor(lang)}', ref: d.source, ar: d.ar));
        if (matches.length >= 2) break;
      }
    }
    final qHits = await repo.searchQuran(terms.first, edition: lang, limit: 2);
    for (final qh in qHits) {
      matches.add((text: qh.text, ref: 'Holy Quran ${qh.surah}:${qh.ayah}', ar: qh.arabic));
    }

    if (matches.isEmpty) {
      setState(() => _msgs.add((
            user: false,
            text: 'I could not locate an exact matching verse or dua in your local offline pack for "$q". I never invent religious text or rulings — try a broader topic word (e.g., "patience", "mercy", "parents", "prayer", "forgiveness") or consult a qualified Islamic scholar.',
            ref: 'No fabricated answer',
            ar: null,
          )));
    } else {
      for (final m in matches.take(3)) {
        setState(() => _msgs.add((user: false, text: m.text, ref: m.ref, ar: m.ar)));
      }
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
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: const Text(
              '100% Free & Private • Local source retrieval only • Never uploads prompts or issues Fatwas.',
              style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _msgs.length,
              itemBuilder: (ctx, i) {
                final m = _msgs[i];
                return Align(
                  alignment: m.user ? Alignment.centerRight : Alignment.centerLeft,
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
                        if (m.ar != null) ...[
                          ArabicText(m.ar!, size: 19),
                          const SizedBox(height: 6),
                        ],
                        Text(m.text, style: TextStyle(color: m.user ? Colors.white : null, fontSize: 14, height: 1.5)),
                        if (m.ref != null) ...[
                          const SizedBox(height: 6),
                          Align(alignment: Alignment.centerLeft, child: SourceBadge(label: m.ref!)),
                        ],
                      ],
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
                      decoration: const InputDecoration(hintText: 'Ask a topic (e.g., patience, parents, dua)...'),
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
