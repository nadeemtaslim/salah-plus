import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/content_repository.dart';
import '../../../core/services/local_db.dart';
import '../../../core/services/native_bridge.dart';
import '../../../core/services/settings_provider.dart';
import '../../../core/services/share_helper.dart';
import '../../../core/theme/salah_colors.dart';
import '../../../shared/widgets/luxury_components.dart';

/// Complete Dua & Azkar Library (311 verified Quranic & Hisnul Muslim supplications)
/// featuring an award-winning Category Hub with live counts, instant search,
/// full-screen swipeable dark card reader, tap-to-listen Arabic pronunciation,
/// built-in repetition counter, bookmarking & sharing.
class DuaAzkarScreen extends ConsumerStatefulWidget {
  final bool guidedAzkarMode;
  const DuaAzkarScreen({super.key, this.guidedAzkarMode = false});

  @override
  ConsumerState<DuaAzkarScreen> createState() => _DuaAzkarScreenState();
}

class _DuaAzkarScreenState extends ConsumerState<DuaAzkarScreen> {
  String _query = '';
  String _mood = 'All';
  bool _showHub = true;
  int _visibleCount = 60;
  final Map<String, int> _counts = {};

  @override
  void initState() {
    super.initState();
    _showHub = !widget.guidedAzkarMode;
  }

  static const List<({String label, IconData icon, Color tint})> _categories = [
    (label: 'Joy & Distress', icon: Icons.favorite_outline_rounded, tint: Color(0xFFD6B36A)),
    (label: 'Protection', icon: Icons.shield_outlined, tint: Color(0xFF4ADE80)),
    (label: 'Forgiveness', icon: Icons.water_drop_outlined, tint: Color(0xFF60A5FA)),
    (label: 'Morning', icon: Icons.wb_twilight_rounded, tint: Color(0xFFFBBF24)),
    (label: 'Evening', icon: Icons.nights_stay_outlined, tint: Color(0xFFA78BFA)),
    (label: 'Sleep', icon: Icons.bedtime_outlined, tint: Color(0xFF818CF8)),
    (label: 'Salah', icon: Icons.mosque_outlined, tint: Color(0xFF34D399)),
    (label: 'Family & Parents', icon: Icons.family_restroom_rounded, tint: Color(0xFFF472B6)),
    (label: 'Wealth & Rizq', icon: Icons.savings_outlined, tint: Color(0xFFD6B36A)),
    (label: 'Healing', icon: Icons.healing_outlined, tint: Color(0xFF2DD4BF)),
    (label: 'Travel', icon: Icons.flight_takeoff_rounded, tint: Color(0xFF38BDF8)),
    (label: 'Calamity & Loss', icon: Icons.spa_outlined, tint: Color(0xFFFB923C)),
    (label: 'Knowledge', icon: Icons.menu_book_outlined, tint: Color(0xFFC084FC)),
    (label: 'Quranic Duas', icon: Icons.auto_stories_rounded, tint: Color(0xFFF3E4BE)),
    (label: 'All', icon: Icons.grid_view_rounded, tint: Color(0xFFD6B36A)),
  ];

  bool _matchesCategory(DuaItem d, String mood) {
    if (mood == 'All') return true;
    final h = '${d.title} ${d.category} ${d.en} ${d.tr} ${d.source} ${d.type}'.toLowerCase();
    switch (mood) {
      case 'Joy & Distress':
        return h.contains('distress') ||
            h.contains('anxiety') ||
            h.contains('sorrow') ||
            h.contains('grief') ||
            h.contains('fear') ||
            h.contains('hasbunallah') ||
            h.contains('takilni') ||
            h.contains('akfinihim') ||
            h.contains('sahla') ||
            h.contains('doubt') ||
            h.contains('enemy') ||
            h.contains('joy');
      case 'Family & Parents':
        return h.contains('parent') || h.contains('family') || h.contains('child') || h.contains('spouse') || h.contains('marri');
      case 'Wealth & Rizq':
        return h.contains('debt') || h.contains('rizq') || h.contains('wealth') || h.contains('provision') || h.contains('halal');
      case 'Healing':
        return h.contains('sick') || h.contains('heal') || h.contains('ill') || h.contains('pain');
      case 'Salah':
        return h.contains('prayer') || h.contains('salah') || h.contains('mosque') || h.contains('wudu') || h.contains('ruku') || h.contains('prostrat') || h.contains('istikhara');
      case 'Calamity & Loss':
        return h.contains('calamity') || h.contains('afflict') || h.contains('musibat') || h.contains('loss') || h.contains('grave') || h.contains('condolence') || h.contains('funeral');
      case 'Quranic Duas':
        return d.type.toLowerCase().contains('quran');
      case 'Forgiveness':
        return h.contains('forgiv') || h.contains('istighfar') || h.contains('afuww') || h.contains('repent') || h.contains('tawb');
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
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(widget.guidedAzkarMode ? 'Morning & Evening Azkar' : 'Dua & Azkar Library'),
        ),
        actions: [
          if (!widget.guidedAzkarMode)
            IconButton(
              tooltip: _showHub ? 'Show All List' : 'Category Hub',
              icon: Icon(_showHub ? Icons.view_list_rounded : Icons.grid_view_rounded, color: SalahColors.champagneGold),
              onPressed: () => setState(() => _showHub = !_showHub),
            ),
        ],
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

          final showingHub = _showHub && _query.isEmpty && !widget.guidedAzkarMode;

          if (showingHub) {
            return CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 6),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(22),
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [Color(0xFF032D24), SalahColors.royalEmerald],
                            ),
                            border: Border.all(color: SalahColors.champagneGold.withValues(alpha: 0.48)),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'HISNUL MUSLIM & QURAN',
                                      style: TextStyle(color: SalahColors.champagneGold, fontSize: 10.5, fontWeight: FontWeight.w800, letterSpacing: 1.2),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${all.length} Authentic Duas',
                                      style: const TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.w800),
                                    ),
                                    const SizedBox(height: 4),
                                    const Text(
                                      'Arabic • Transliteration • 4 Translations • Swipeable Cards',
                                      style: TextStyle(color: Color(0xCCFAF9F5), fontSize: 12),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              FilledButton.icon(
                                style: FilledButton.styleFrom(
                                  backgroundColor: SalahColors.champagneGold,
                                  foregroundColor: SalahColors.deepEmerald,
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                ),
                                onPressed: () => _openCardReader(all, 0, lang),
                                icon: const Icon(Icons.play_arrow_rounded, size: 18),
                                label: const Text('Read', style: TextStyle(fontWeight: FontWeight.w800)),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          onChanged: (v) => setState(() {
                            _query = v.trim().toLowerCase();
                            _showHub = false;
                            _visibleCount = 60;
                          }),
                          decoration: InputDecoration(
                            prefixIcon: const Icon(Icons.search),
                            hintText: 'Search ${all.length} Duas (Hasbunallah, Istikhara, Debt)...',
                          ),
                        ),
                        const SizedBox(height: 12),
                        const SectionHeader(title: 'Browse by Category'),
                        const SizedBox(height: 8),
                      ],
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                  sliver: SliverGrid(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      childAspectRatio: 1.52,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (ctx, idx) {
                        final cat = _categories[idx];
                        final count = all.where((d) => _matchesCategory(d, cat.label)).length;
                        return InkWell(
                          borderRadius: BorderRadius.circular(20),
                          onTap: () => setState(() {
                            _mood = cat.label;
                            _showHub = false;
                            _visibleCount = 60;
                          }),
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20),
                              color: isDark ? const Color(0xFF0E231D) : Colors.white,
                              border: Border.all(
                                color: isDark ? cat.tint.withValues(alpha: 0.32) : SalahColors.champagneGold.withValues(alpha: 0.28),
                              ),
                              boxShadow: isDark
                                  ? null
                                  : [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8, offset: const Offset(0, 3))],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: cat.tint.withValues(alpha: 0.16),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Icon(cat.icon, size: 20, color: isDark ? cat.tint : SalahColors.royalEmerald),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                      decoration: BoxDecoration(
                                        color: SalahColors.champagneGold.withValues(alpha: 0.16),
                                        borderRadius: BorderRadius.circular(99),
                                      ),
                                      child: Text(
                                        '$count',
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w800,
                                          color: isDark ? SalahColors.softGold : SalahColors.deepEmerald,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                Text(
                                  cat.label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                      childCount: _categories.length,
                    ),
                  ),
                ),
              ],
            );
          }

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
                    hintText: 'Search ${all.length} Duas (Hasbunallah, Istikhara, Debt)...',
                  ),
                ),
              ),
              SizedBox(
                height: 46,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  children: _categories
                      .map((c) => Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: ChoiceChip(
                              label: Text(c.label, style: const TextStyle(fontSize: 11.5)),
                              selected: _mood == c.label,
                              onSelected: (_) => setState(() {
                                _mood = c.label;
                                _visibleCount = 60;
                              }),
                            ),
                          ))
                      .toList(),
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
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${filtered.length} supplications in $_mood',
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
                              ),
                            ),
                            if (filtered.isNotEmpty)
                              TextButton.icon(
                                style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
                                onPressed: () => _openCardReader(filtered, 0, lang),
                                icon: const Icon(Icons.fullscreen_rounded, size: 16),
                                label: const Text('Card View', style: TextStyle(fontSize: 12)),
                              ),
                          ],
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
                                      style: ElevatedButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                      ),
                                      onPressed: () {
                                        HapticFeedback.lightImpact();
                                        setState(() => _counts[d.id] = done ? 0 : cur + 1);
                                      },
                                      icon: Icon(done ? Icons.check_circle : Icons.touch_app_outlined, size: 17),
                                      label: Text(done ? 'Done ($cur/${d.repetitions})' : '$cur / ${d.repetitions}', style: const TextStyle(fontSize: 12.5)),
                                    ),
                                    const Spacer(),
                                    IconButton(
                                      tooltip: 'Pronounce Arabic',
                                      visualDensity: VisualDensity.compact,
                                      icon: const Icon(Icons.volume_up_outlined, size: 20, color: SalahColors.champagneGold),
                                      onPressed: () => NativeBridge.speakText(text: d.ar, lang: 'ar'),
                                    ),
                                    IconButton(
                                      tooltip: 'Bookmark Dua',
                                      visualDensity: VisualDensity.compact,
                                      icon: const Icon(Icons.bookmark_add_outlined, size: 20),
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
                                      visualDensity: VisualDensity.compact,
                                      icon: const Icon(Icons.share_outlined, size: 20, color: SalahColors.champagneGold),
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
        title: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(current.title, style: const TextStyle(fontSize: 16)),
        ),
        actions: [
          IconButton(
            tooltip: 'Listen Arabic',
            icon: const Icon(Icons.volume_up_rounded, color: SalahColors.softGold),
            onPressed: () => NativeBridge.speakText(text: current.ar, lang: 'ar'),
          ),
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
