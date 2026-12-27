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
  String _category = 'All';
  final Map<String, int> _counts = {};

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(settingsProvider);
    final lang = s.duaTranslationLang;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.guidedAzkarMode ? 'Morning & Evening Azkar' : 'Dua & Azkar Encyclopedia'),
      ),
      body: FutureBuilder<List<DuaItem>>(
        future: ContentRepository.instance.getQuranicDuas(),
        builder: (context, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final all = snap.data!;
          final base = widget.guidedAzkarMode
              ? all.where((d) => d.category == 'Protection' || d.recommendedTime.toLowerCase().contains('morning') || d.recommendedTime.toLowerCase().contains('evening') || d.recommendedTime.toLowerCase().contains('salah')).toList()
              : all;
          final cats = ['All', ...{for (final d in base) d.category}];
          final filtered = _category == 'All' ? base : base.where((d) => d.category == _category).toList();

          return Column(
            children: [
              SizedBox(
                height: 50,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  children: cats.map((c) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(c, style: const TextStyle(fontSize: 12)),
                          selected: _category == c,
                          onSelected: (_) => setState(() => _category = c),
                        ),
                      )).toList(),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                  itemCount: filtered.length,
                  itemBuilder: (ctx, i) {
                    final d = filtered[i];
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
                                  Expanded(
                                    child: Text(d.title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15.5)),
                                  ),
                                  SourceBadge(label: d.type),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text('${d.source} • ${d.grade} • ${d.recommendedTime}', style: Theme.of(context).textTheme.bodySmall),
                              const SizedBox(height: 10),
                              ArabicText(d.ar, size: 24),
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
                                      setState(() {
                                        _counts[d.id] = done ? 0 : cur + 1;
                                      });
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
                                    onPressed: () => Share.share('${d.title}\n\n${d.ar}\n\n${d.translationFor(lang)}\n\n— ${d.source} (${d.grade}) via Salah Plus'),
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
