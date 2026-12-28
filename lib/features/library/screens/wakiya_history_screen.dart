import 'package:flutter/material.dart';
import '../../../core/services/content_repository.dart';
import '../../../core/services/local_db.dart';
import '../../../core/services/share_helper.dart';
import '../../../core/theme/salah_colors.dart';
import '../../../shared/widgets/luxury_components.dart';

/// Complete 211-Story & Deep-Reading Islamic History Encyclopedia across 9 Shelves
/// (MIT-licensed dataset sourced from SamaOmmy/IQRA, commit 4cc11f4, with attribution).
/// Zero visual depictions of Prophets.
class WakiyaHistoryScreen extends StatefulWidget {
  const WakiyaHistoryScreen({super.key});

  @override
  State<WakiyaHistoryScreen> createState() => _WakiyaHistoryScreenState();
}

class _WakiyaHistoryScreenState extends State<WakiyaHistoryScreen> {
  String _shelf = 'all';
  String _query = '';
  int _visibleCount = 40;

  void _openStoryDetail(
    BuildContext context,
    Map<String, dynamic> story,
    Map<String, dynamic>? deep,
    String shelfTitle,
  ) {
    final title = (story['title'] ?? '').toString();
    final ar = (story['ar'] ?? '').toString();
    final paragraphs = ((story['p'] as List?) ?? const []).map((e) => e.toString()).toList();
    final lesson = (story['l'] ?? '').toString();
    final verseRef = (story['v'] ?? '').toString();
    final src = (story['src'] ?? '').toString();
    final facts = ((deep?['facts'] as List?) ?? const []);
    final sections = ((deep?['s'] as List?) ?? const []);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => SizedBox(
        height: MediaQuery.of(ctx).size.height * 0.90,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(18, 16, 10, 14),
              decoration: const BoxDecoration(
                color: SalahColors.deepEmerald,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          shelfTitle.toUpperCase(),
                          style: const TextStyle(color: SalahColors.champagneGold, fontSize: 10.5, fontWeight: FontWeight.w800, letterSpacing: 1.2),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          title,
                          style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800),
                        ),
                        if (src.isNotEmpty)
                          Text(src, style: const TextStyle(color: SalahColors.softGold, fontSize: 11.5)),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Bookmark Story',
                    color: SalahColors.softGold,
                    icon: const Icon(Icons.bookmark_add_outlined),
                    onPressed: () async {
                      await LocalDb.instance.upsert('bookmarks', {
                        'id': 'story_${story['id']}',
                        'kind': 'story',
                        'ref_id': src.isNotEmpty ? src : shelfTitle,
                        'title': title,
                        'snippet': paragraphs.isNotEmpty ? paragraphs.first : lesson,
                        'created_at': DateTime.now().millisecondsSinceEpoch,
                      });
                      if (ctx.mounted) {
                        ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(content: Text('Bookmarked "$title"')));
                      }
                    },
                  ),
                  IconButton(
                    tooltip: 'Share Story',
                    color: SalahColors.champagneGold,
                    icon: const Icon(Icons.share_outlined),
                    onPressed: () => ShareHelper.shareText(
                      title: title,
                      arabic: ar.isNotEmpty ? ar : null,
                      body: '${paragraphs.join('\n\n')}${lesson.isNotEmpty ? '\n\nLesson: $lesson' : ''}',
                      source: '$shelfTitle • $src',
                    ),
                  ),
                  IconButton(color: Colors.white, icon: const Icon(Icons.close), onPressed: () => Navigator.pop(ctx)),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(18),
                children: [
                  if (ar.isNotEmpty) ...[
                    Center(
                      child: ArabicText(ar, size: 28, color: SalahColors.champagneGold, textAlign: TextAlign.center),
                    ),
                    const SizedBox(height: 12),
                  ],
                  if (facts.isNotEmpty) ...[
                    Card(
                      color: SalahColors.champagneGold.withValues(alpha: 0.10),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('QUICK FACTS', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: SalahColors.champagneGold, letterSpacing: 1.1)),
                            const SizedBox(height: 6),
                            ...facts.map((f) {
                              if (f is List && f.length >= 2) {
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 4),
                                  child: RichText(
                                    text: TextSpan(
                                      style: DefaultTextStyle.of(ctx).style.copyWith(fontSize: 13.5),
                                      children: [
                                        TextSpan(text: '${f[0]}: ', style: const TextStyle(fontWeight: FontWeight.w800)),
                                        TextSpan(text: f[1].toString()),
                                      ],
                                    ),
                                  ),
                                );
                              }
                              return const SizedBox.shrink();
                            }),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                  ],
                  ...paragraphs.map((p) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Text(p, style: const TextStyle(fontSize: 15, height: 1.65)),
                      )),
                  if (sections.isNotEmpty) ...[
                    const Divider(height: 28),
                    const Text('IN-DEPTH READING', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: SalahColors.champagneGold, letterSpacing: 1.3)),
                    const SizedBox(height: 10),
                    ...sections.map((sec) {
                      final sm = (sec as Map).cast<String, dynamic>();
                      final h = (sm['h'] ?? '').toString();
                      final bodyList = ((sm['t'] as List?) ?? const []).map((e) => e.toString()).toList();
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (h.isNotEmpty)
                              Text(h, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, height: 1.35)),
                            const SizedBox(height: 6),
                            ...bodyList.map((bp) => Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: Text(bp, style: const TextStyle(fontSize: 14.5, height: 1.65)),
                                )),
                          ],
                        ),
                      );
                    }),
                  ],
                  if (lesson.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: SalahColors.royalEmerald.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: SalahColors.champagneGold.withValues(alpha: 0.4)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('KEY LESSON', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: SalahColors.champagneGold, letterSpacing: 1.1)),
                          const SizedBox(height: 4),
                          Text(lesson, style: const TextStyle(fontSize: 14, height: 1.55, fontWeight: FontWeight.w600)),
                          if (verseRef.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Text('Reference: $verseRef', style: Theme.of(ctx).textTheme.bodySmall),
                          ],
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>>(
      future: ContentRepository.instance.getStoryLibrary(),
      builder: (context, snap) {
        if (snap.hasError) {
          return Scaffold(
            appBar: AppBar(title: const Text('Islamic Stories')),
            body: Center(child: Text('Error loading stories: ${snap.error}')),
          );
        }
        if (!snap.hasData) {
          return Scaffold(
            appBar: AppBar(title: const Text('Islamic Stories')),
            body: const Center(child: CircularProgressIndicator()),
          );
        }
        final lib = snap.data!;
        final shelves = ((lib['shelves'] as List?) ?? const []).cast<Map<String, dynamic>>();
        final stories = ((lib['stories'] as List?) ?? const []).cast<Map<String, dynamic>>();
        final deepMap = ((lib['deep'] as Map?) ?? const {}).cast<String, dynamic>();
        final shelfTitleMap = {for (final s in shelves) s['id'].toString(): s['title'].toString()};

        final filtered = stories.where((st) {
          final shelfOk = _shelf == 'all' || st['shelf'].toString() == _shelf;
          if (!shelfOk) return false;
          if (_query.isEmpty) return true;
          final hay = '${st['title']} ${st['src']} ${st['l']} ${(st['p'] as List?)?.join(' ') ?? ''}'.toLowerCase();
          return hay.contains(_query) || st['ar'].toString().contains(_query);
        }).toList();

        final shown = filtered.take(_visibleCount).toList();

        return Scaffold(
          appBar: AppBar(
            title: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text('Islamic History (${stories.length} Stories)'),
            ),
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 8, 14, 4),
                child: TextField(
                  onChanged: (v) => setState(() {
                    _query = v.trim().toLowerCase();
                    _visibleCount = 40;
                  }),
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search),
                    hintText: 'Search ${stories.length} stories (Prophets, Seerah, Sahabah)...',
                  ),
                ),
              ),
              SizedBox(
                height: 48,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: ChoiceChip(
                        label: Text('All (${stories.length})', style: const TextStyle(fontSize: 11.5)),
                        selected: _shelf == 'all',
                        onSelected: (_) => setState(() {
                          _shelf = 'all';
                          _visibleCount = 40;
                        }),
                      ),
                    ),
                    ...shelves.map((sh) {
                      final id = sh['id'].toString();
                      final count = stories.where((st) => st['shelf'].toString() == id).length;
                      return Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ChoiceChip(
                          label: Text('${sh['title']} ($count)', style: const TextStyle(fontSize: 11.5)),
                          selected: _shelf == id,
                          onSelected: (_) => setState(() {
                            _shelf = id;
                            _visibleCount = 40;
                          }),
                        ),
                      );
                    }),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(14, 6, 14, 28),
                  itemCount: shown.length + (shown.length < filtered.length ? 2 : 1),
                  itemBuilder: (ctx, i) {
                    if (i == 0) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(
                          'Showing ${shown.length} of ${filtered.length} sourced accounts • Source: SamaOmmy/IQRA (MIT)',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      );
                    }
                    if (i == shown.length + 1) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: ElevatedButton(
                          onPressed: () => setState(() => _visibleCount += 40),
                          child: Text('Load More (${filtered.length - shown.length} remaining)'),
                        ),
                      );
                    }
                    final st = shown[i - 1];
                    final sid = st['id'].toString();
                    final shelfTitle = shelfTitleMap[st['shelf'].toString()] ?? 'History';
                    final paras = ((st['p'] as List?) ?? const []);
                    final snippet = paras.isNotEmpty ? paras.first.toString() : '';
                    final deep = deepMap[sid] is Map ? (deepMap[sid] as Map).cast<String, dynamic>() : null;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Card(
                        child: InkWell(
                          borderRadius: BorderRadius.circular(20),
                          onTap: () => _openStoryDetail(context, st, deep, shelfTitle),
                          child: Padding(
                            padding: const EdgeInsets.all(15),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Icon(Icons.history_edu_outlined, color: SalahColors.champagneGold, size: 20),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        st['title'].toString(),
                                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                                      ),
                                    ),
                                    if ((st['ar'] ?? '').toString().isNotEmpty)
                                      ArabicText(st['ar'].toString(), size: 17, color: SalahColors.champagneGold),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    SourceBadge(label: shelfTitle),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        (st['src'] ?? '').toString(),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: Theme.of(context).textTheme.bodySmall,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(snippet, maxLines: 3, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13.5, height: 1.5)),
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    Text(
                                      deep != null ? 'Read Full Story & Quick Facts →' : 'Read Story →',
                                      style: const TextStyle(color: SalahColors.champagneGold, fontSize: 12, fontWeight: FontWeight.w800),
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
          ),
        );
      },
    );
  }
}
