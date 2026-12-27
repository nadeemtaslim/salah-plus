import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import '../../../core/services/content_repository.dart';
import '../../../core/services/local_db.dart';
import '../../../core/services/settings_provider.dart';
import '../../../core/theme/salah_colors.dart';
import '../../../shared/widgets/luxury_components.dart';

class HadithLibraryScreen extends ConsumerStatefulWidget {
  const HadithLibraryScreen({super.key});

  @override
  ConsumerState<HadithLibraryScreen> createState() => _HadithLibraryScreenState();
}

class _HadithLibraryScreenState extends ConsumerState<HadithLibraryScreen> {
  String _collection = 'bukhari';
  String _query = '';
  bool _showArabic = true;

  static const _collections = [
    ('bukhari', 'Sahih al-Bukhari', 'First 60 offline • AR/EN/UR/BN'),
    ('muslim', 'Sahih Muslim', 'First 60 offline • AR/EN/UR/BN'),
    ('nawawi', '40 Hadith Nawawi', 'Complete 42 offline • AR/EN/BN'),
    ('qudsi', '40 Hadith Qudsi', 'Complete 40 offline • AR/EN'),
  ];

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(settingsProvider).hadithTranslationLang;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Hadith Library'),
        actions: [
          IconButton(
            tooltip: 'Download Full Collections',
            icon: const Icon(Icons.download_outlined),
            onPressed: () => context.push('/downloads'),
          ),
          IconButton(
            tooltip: 'Toggle Arabic',
            icon: Icon(_showArabic ? Icons.translate : Icons.text_fields),
            onPressed: () => setState(() => _showArabic = !_showArabic),
          ),
        ],
      ),
      body: Column(
        children: [
          SizedBox(
            height: 52,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              children: _collections.map((c) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(c.$2, style: const TextStyle(fontSize: 12)),
                      selected: _collection == c.$1,
                      onSelected: (_) => setState(() => _collection = c.$1),
                    ),
                  )).toList(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: TextField(
              onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Search by hadith number or keyword...',
              ),
            ),
          ),
          if (lang == 'hi')
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: SourceBadge(
                label: 'Verified Hindi Hadith pack unavailable — showing English + Arabic (no fabrication).',
                warning: true,
              ),
            ),
          Expanded(
            child: FutureBuilder<List<HadithEntry>>(
              future: ContentRepository.instance.getHadiths(_collection),
              builder: (context, snap) {
                if (!snap.hasData) return const Center(child: CircularProgressIndicator());
                final items = snap.data!.where((h) {
                  if (_query.isEmpty) return true;
                  return h.num.contains(_query) ||
                      h.textFor(lang).toLowerCase().contains(_query) ||
                      (h.en?.toLowerCase().contains(_query) ?? false) ||
                      (h.ar?.contains(_query) ?? false);
                }).toList();

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: items.length,
                  itemBuilder: (ctx, i) {
                    final h = items[i];
                    final trans = h.textFor(lang);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                children: [
                                  SourceBadge(label: '${_collection.toUpperCase()} #${h.num}'),
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Text(
                                      h.gradeLabel,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(fontSize: 11, color: SalahColors.successJade, fontWeight: FontWeight.w600),
                                    ),
                                  ),
                                  IconButton(
                                    visualDensity: VisualDensity.compact,
                                    icon: const Icon(Icons.bookmark_add_outlined, size: 18),
                                    onPressed: () async {
                                      await LocalDb.instance.upsert('bookmarks', {
                                        'id': 'hadith_${_collection}_${h.num}',
                                        'kind': 'hadith',
                                        'ref_id': '$_collection:${h.num}',
                                        'title': '${_collection.toUpperCase()} #${h.num}',
                                        'snippet': trans.length > 140 ? '${trans.substring(0, 140)}...' : trans,
                                        'created_at': DateTime.now().millisecondsSinceEpoch,
                                      });
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(content: Text('Bookmarked ${_collection.toUpperCase()} #${h.num}')),
                                        );
                                      }
                                    },
                                  ),
                                  IconButton(
                                    visualDensity: VisualDensity.compact,
                                    icon: const Icon(Icons.share_outlined, size: 18),
                                    onPressed: () => Share.share('${h.ar ?? ''}\n\n$trans\n\n— ${_collection.toUpperCase()} #${h.num} (${h.gradeLabel}) via Salah Plus'),
                                  ),
                                ],
                              ),
                              if (_showArabic && (h.ar?.isNotEmpty == true)) ...[
                                const SizedBox(height: 10),
                                ArabicText(h.ar!, size: 20),
                              ],
                              const SizedBox(height: 10),
                              Directionality(
                                textDirection: lang == 'ur' && h.hasLanguage('ur') ? TextDirection.rtl : TextDirection.ltr,
                                child: Text(
                                  trans,
                                  style: TextStyle(
                                    fontSize: 14.5,
                                    height: lang == 'ur' ? 1.95 : 1.55,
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
    );
  }
}
