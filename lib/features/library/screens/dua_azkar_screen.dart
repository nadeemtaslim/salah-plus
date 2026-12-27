import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/content_repository.dart';
import '../../../core/services/local_db.dart';
import '../../../core/services/settings_provider.dart';
import '../../../core/services/share_helper.dart';
import '../../../core/theme/salah_colors.dart';
import '../../../shared/widgets/luxury_components.dart';

/// Complete Dua & Azkar Library (300+ verified supplications including Hasbunallahu,
/// Hasbiyallahu, Sayyidul Istighfar, Ayatul Kursi, Dua al-Karb, Ya Hayyu Ya Qayyum, etc.)
/// with Category Filters, Full-Screen Swipeable Card Reader, Counter, Bookmark & Share!
class DuaAzkarScreen extends ConsumerStatefulWidget {
  final bool guidedAzkarMode;
  const DuaAzkarScreen({super.key, this.guidedAzkarMode = false});

  @override
  ConsumerState<DuaAzkarScreen> createState() => _DuaAzkarScreenState();
}

class _DuaAzkarScreenState extends ConsumerState<DuaAzkarScreen> {
  String _query = '';
  String _mood = 'All';
  int _visibleCount = 60;
  final Map<String, int> _counts = {};

  static const _moods = [
    'All',
    'Joy & Distress',
    'Protection',
    'Forgiveness',
    'Morning',
    'Evening',
    'Sleep',
    'Salah',
    'Family & Parents',
    'Wealth & Rizq',
    'Healing',
    'Travel',
    'Knowledge',
  ];

  bool _matchesCategory(DuaItem d, String mood) {
    if (mood == 'All') return true;
    final h = '${d.title} ${d.category} ${d.en} ${d.tr} ${d.source}'.toLowerCase();
    switch (mood) {
      case 'Joy & Distress':
        return h.contains('distress') || h.contains('anxiety') || h.contains('sorrow') || h.contains('grief') || h.contains('fear') || h.contains('hasbunallah') || h.contains('doubt') || h.contains('enemy') || h.contains('joy');
      case 'Family & Parents':
        return h.contains('parent') || h.contains('family') || h.contains('child') || h.contains('spouse') || h.contains('marri');
      case 'Wealth & Rizq':
        return h.contains('debt') || h.contains('rizq') || h.contains('wealth') || h.contains('provision') || h.contains('halal');
      case 'Healing':
        return h.contains('sick') || h.contains('heal') || h.contains('ill') || h.contains('pain');
      case 'Salah':
        return h.contains('prayer') || h.contains('salah') || h.contains('mosque') || h.contains('wudu') || h.contains('ruku') || h.contains('prostrat');
      default:
        return h.contains(mood.toLowerCase());
    }
  }

  void _openCardReader(List<DuaItem> list, int initialIdx, String lang) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => _DuaCardReaderPage(
          duas: list,
          initialIndex: initialIdx,
          lang: lang,
          showTranslit: ref.read(settingsProvider).showTransliteration,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(settingsProvider);
    final lang = s.duaTranslationLang;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.guidedAzkarMode ? 'Morning & Evening Azkar' : 'Complete Dua Library'),
      ),
      body: FutureBuilder<List<DuaItem>>(
        future: ContentRepository.instance.getQuranicDuas(),
        builder: (context, snap) {
          if (snap.hasError) return Center(child: Text('Error loading Duas: ${snap.error}'));
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final all = snap.data!;
          final base = widget.guidedAzkarMode
              ? all.where((d) {
                  final h = '${d.title} ${d.category} ${d.recommendedTime}'.toLowerCase();
                  return h.contains('morning') || h.contains('evening') || h.contains('sleep') || h.contains('protect') || h.contains('prayer');
                }).toList()
              : all;

          final filtered = base.where((d) {
            final hay = '${d.title} ${d.category} ${d.en} ${d.tr} ${d.source}'.toLowerCase();
            final moodOk = _matchesCategory(d, _mood);
            final qOk = _query.isEmpty || hay.contains(_query) || d.ar.contains(_query);
            return moodOk && qOk;
          }).toList();

          final shown = filtered.take(_visibleCount).toList();

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                child: TextField(
                  onChanged: (v) => setState(() {
                    _query = v.trim().toLowerCase();
                    _visibleCount = 60;
                  }),
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search),
                    hintText: 'Search ${all.length} Duas (e.g., Hasbunallah, Distress, Debt)...',
                  ),
                ),
              ),
              SizedBox(
                height: 46,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  children: _moods.map((m) => Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ChoiceChip(
                          label: Text(m, style: const TextStyle(fontSize: 11.5)),
                          selected: _mood == m,
                          onSelected: (_) => setState(() {
                            _mood = m;
                            _visibleCount = 60;
                          }),
                        ),
                      )).toList(),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 32),
                  itemCount: shown.length + (shown.length < filtered.length ? 2 : 1),
                  itemBuilder: (ctx, i) {
                    if (i == 0) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(
                          'Offline Ready: ${filtered.length} matching supplications • Tap any card for full-screen reader',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      );
                    }
                    if (i == shown.length + 1) {
                      return ElevatedButton(
                        onPressed: () => setState(() => _visibleCount += 60),
                        child: Text('Load More (${filtered.length - shown.length} left)'),
                      );
                    }
                    final d = shown[i - 1];
                    final cur = _counts[d.id] ?? 0;
                    final done = cur >= d.repetitions;
                    final trans = d.translationFor(lang);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Card(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                          side: BorderSide(color: done ? SalahColors.successJade : Theme.of(context).dividerColor, width: done ? 1.8 : 1),
                        ),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(20),
                          onTap: () => _openCardReader(filtered, i - 1, lang),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Row(
                                  children: [
                                    Expanded(child: Text(d.title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5))),
                                    const SizedBox(width: 6),
                                    SourceBadge(label: d.type),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text('${d.source} • Repeat ${d.repetitions}×', style: Theme.of(context).textTheme.bodySmall),
                                const SizedBox(height: 10),
                                ArabicText(d.ar, size: 23),
                                if (s.showTransliteration && d.tr.isNotEmpty) ...[
                                  const SizedBox(height: 6),
                                  Text(d.tr, style: TextStyle(fontStyle: FontStyle.italic, fontSize: 13, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.72))),
                                ],
                                const SizedBox(height: 8),
                                Directionality(
                                  textDirection: lang == 'ur' ? TextDirection.rtl : TextDirection.ltr,
                                  child: Text(trans, style: TextStyle(fontSize: 14.5, height: lang == 'ur' ? 2.0 : 1.55)),
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  children: [
                                    ElevatedButton.icon(
                                      onPressed: () {
                                        HapticFeedback.lightImpact();
                                        setState(() => _counts[d.id] = done ? 0 : cur + 1);
                                      },
                                      icon: Icon(done ? Icons.check_circle : Icons.touch_app_outlined, size: 18),
                                      label: Text(done ? 'Done ($cur/${d.repetitions})' : 'Count $cur / ${d.repetitions}'),
                                    ),
                                    const Spacer(),
                                    IconButton(
                                      tooltip: 'Full Card Reader',
                                      icon: const Icon(Icons.fullscreen_rounded),
                                      onPressed: () => _openCardReader(filtered, i - 1, lang),
                                    ),
                                    IconButton(
                                      tooltip: 'Bookmark Dua',
                                      icon: const Icon(Icons.bookmark_add_outlined),
                                      onPressed: () async {
                                        await LocalDb.instance.upsert('bookmarks', {
                                          'id': 'dua_${d.id}',
                                          'kind': 'dua',
                                          'ref_id': d.source,
                                          'title': d.title,
                                          'snippet': d.en,
                                          'created_at': DateTime.now().millisecondsSinceEpoch,
                                        });
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Saved "${d.title}"')));
                                        }
                                      },
                                    ),
                                    IconButton(
                                      tooltip: 'Share Full Dua',
                                      icon: const Icon(Icons.share_outlined, color: SalahColors.champagneGold),
                                      onPressed: () => ShareHelper.shareText(
                                        title: d.title,
                                        arabic: d.ar,
                                        transliteration: d.tr,
                                        body: trans,
                                        source: d.source,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _DuaCardReaderPage extends StatefulWidget {
  final List<DuaItem> duas;
  final int initialIndex;
  final String lang;
  final bool showTranslit;

  const _DuaCardReaderPage({
    required this.duas,
    required this.initialIndex,
    required this.lang,
    required this.showTranslit,
  });

  @override
  State<_DuaCardReaderPage> createState() => _DuaCardReaderPageState();
}

class _DuaCardReaderPageState extends State<_DuaCardReaderPage> {
  late final PageController _ctrl;
  late int _idx;
  final Map<String, bool> _readSet = {};

  @override
  void initState() {
    super.initState();
    _idx = widget.initialIndex;
    _ctrl = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final current = widget.duas[_idx];
    return Scaffold(
      backgroundColor: SalahColors.midnightGreen,
      appBar: AppBar(
        backgroundColor: SalahColors.midnightGreen,
        foregroundColor: Colors.white,
        title: Text(current.title, style: const TextStyle(fontSize: 16)),
        actions: [
          IconButton(
            tooltip: 'Share Full Dua',
            icon: const Icon(Icons.share_outlined, color: SalahColors.champagneGold),
            onPressed: () => ShareHelper.shareText(
              title: current.title,
              arabic: current.ar,
              transliteration: current.tr,
              body: current.translationFor(widget.lang),
              source: current.source,
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(99),
                border: Border.all(color: Colors.white24),
              ),
              child: Text('${_idx + 1} of ${widget.duas.length}', style: const TextStyle(color: Colors.white70, fontSize: 12)),
            ),
          ),
          Expanded(
            child: PageView.builder(
              controller: _ctrl,
              itemCount: widget.duas.length,
              onPageChanged: (v) => setState(() => _idx = v),
              itemBuilder: (ctx, i) {
                final d = widget.duas[i];
                final trans = d.translationFor(widget.lang);
                return Padding(
                  padding: const EdgeInsets.all(16),
                  child: Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0A332B),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: SalahColors.champagneGold.withValues(alpha: 0.35)),
                    ),
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          ArabicText(d.ar, size: 28, color: Colors.white, textAlign: TextAlign.center),
                          if (widget.showTranslit && d.tr.isNotEmpty) ...[
                            const SizedBox(height: 16),
                            Text(
                              d.tr,
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: SalahColors.softGold, fontStyle: FontStyle.italic, fontSize: 15, height: 1.6),
                            ),
                          ],
                          const SizedBox(height: 18),
                          Text(
                            trans,
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.white, fontSize: 16, height: 1.65),
                          ),
                          const SizedBox(height: 18),
                          Text(d.source, style: const TextStyle(color: SalahColors.champagneGold, fontSize: 12.5, fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: SalahColors.champagneGold),
                      ),
                      onPressed: () => ShareHelper.shareText(
                        title: current.title,
                        arabic: current.ar,
                        transliteration: current.tr,
                        body: current.translationFor(widget.lang),
                        source: current.source,
                      ),
                      icon: const Icon(Icons.share_outlined),
                      label: const Text('Share'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _readSet[current.id] == true ? SalahColors.successJade : SalahColors.royalEmerald,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () {
                        HapticFeedback.lightImpact();
                        setState(() => _readSet[current.id] = !(_readSet[current.id] == true));
                      },
                      icon: const Icon(Icons.check),
                      label: Text(_readSet[current.id] == true ? 'Read ✓' : 'Mark Read'),
                    ),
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
