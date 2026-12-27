import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import '../../../core/services/content_repository.dart';
import '../../../core/services/local_db.dart';
import '../../../core/services/settings_provider.dart';
import '../../../core/theme/salah_colors.dart';
import '../../../shared/widgets/luxury_components.dart';

class DuaAzkarScreen extends ConsumerStatefulWidget {
  final bool guidedAzkarMode;
  const DuaAzkarScreen({super.key, this.guidedAzkarMode = false});

  @override
  ConsumerState<DuaAzkarScreen> createState() => _DuaAzkarScreenState();
}

class _DuaAzkarScreenState extends ConsumerState<DuaAzkarScreen> {
  String _query = '';
  String _mood = 'All';
  int _visibleCount = 40;
  final Map<String, int> _counts = {};

  static const _moods = ['All', 'Morning', 'Evening', 'Sleep', 'Protection', 'Forgiveness', 'Travel', 'Salah', 'Parents', 'Anxiety'];

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(settingsProvider);
    final lang = s.duaTranslationLang;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.guidedAzkarMode ? 'Morning & Evening Azkar' : 'Complete Dua Library (290)'),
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
            final moodOk = _mood == 'All' || hay.contains(_mood.toLowerCase());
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
                    _visibleCount = 40;
                  }),
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    hintText: 'Search all 290 Quranic & Hisnul Muslim Duas...',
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
                            _visibleCount = 40;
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
                        child: Text('Offline Ready: ${filtered.length} matching supplications', style: Theme.of(context).textTheme.bodySmall),
                      );
                    }
                    if (i == shown.length + 1) {
                      return ElevatedButton(
                        onPressed: () => setState(() => _visibleCount += 40),
                        child: Text('Load More (${filtered.length - shown.length} left)'),
                      );
                    }
                    final d = shown[i - 1];
                    final cur = _counts[d.id] ?? 0;
                    final done = cur >= d.repetitions;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Card(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                          side: BorderSide(color: done ? SalahColors.successJade : Theme.of(context).dividerColor, width: done ? 1.8 : 1),
                        ),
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
                                Text(d.tr, style: TextStyle(fontStyle: FontStyle.italic, fontSize: 13, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7))),
                              ],
                              const SizedBox(height: 8),
                              Directionality(
                                textDirection: lang == 'ur' ? TextDirection.rtl : TextDirection.ltr,
                                child: Text(d.translationFor(lang), style: TextStyle(fontSize: 14.5, height: lang == 'ur' ? 2.0 : 1.55)),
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
                                    icon: const Icon(Icons.share_outlined),
                                    onPressed: () => Share.share('${d.title}\n\n${d.ar}\n\n${d.translationFor(lang)}\n\n— ${d.source}'),
                                  ),
                                ],
                              ),
                            ],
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
