import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/content_repository.dart';
import '../../../core/services/local_db.dart';
import '../../../core/services/settings_provider.dart';
import '../../../core/services/share_helper.dart';
import '../../../core/theme/salah_colors.dart';
import '../../../shared/widgets/luxury_components.dart';

class HadithLibraryScreen extends ConsumerStatefulWidget {
  final String? initialCollection;
  final String? initialHadithNum;

  const HadithLibraryScreen({
    super.key,
    this.initialCollection,
    this.initialHadithNum,
  });

  @override
  ConsumerState<HadithLibraryScreen> createState() => _HadithLibraryScreenState();
}

class _HadithLibraryScreenState extends ConsumerState<HadithLibraryScreen> {
  late String _collection;
  late String _query;
  bool _showArabic = true;
  int _visibleCount = 40;
  late final TextEditingController _searchCtrl;

  @override
  void initState() {
    super.initState();
    _collection = (widget.initialCollection?.isNotEmpty == true)
        ? widget.initialCollection!
        : 'bukhari';
    _query = (widget.initialHadithNum?.isNotEmpty == true)
        ? widget.initialHadithNum!.trim().toLowerCase()
        : '';
    _searchCtrl = TextEditingController(text: widget.initialHadithNum ?? '');
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  static const _collections = [
    ('bukhari', 'Sahih al-Bukhari', '7,589 • AR/EN/UR/BN'),
    ('muslim', 'Sahih Muslim', '7,563 • AR/EN/UR/BN'),
    ('abudawud', 'Sunan Abu Dawood', '5,274 • AR/EN'),
    ('tirmidhi', 'Jami at-Tirmidhi', '3,998 • AR/EN'),
    ('nasai', 'Sunan an-Nasa\'i', '5,765 • AR/EN'),
    ('ibnmajah', 'Sunan Ibn Majah', '4,343 • AR/EN'),
    ('malik', 'Muwatta Malik', '1,858 • AR/EN'),
    ('nawawi', '40 Nawawi', '42 • AR/EN/BN'),
    ('qudsi', '40 Qudsi', '40 • AR/EN'),
  ];

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(settingsProvider).hadithTranslationLang;

    return Scaffold(
      appBar: AppBar(
        title: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: const Text('Complete Hadith Library')),
        actions: [
          IconButton(
            tooltip: 'Duas from Hadith (with Transliteration)',
            icon: const Icon(Icons.record_voice_over_outlined),
            onPressed: () {
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                builder: (ctx) => DraggableScrollableSheet(
                  expand: false,
                  initialChildSize: 0.72,
                  builder: (ctx, sc) => ListView(
                    controller: sc,
                    padding: const EdgeInsets.all(16),
                    children: const [
                      Text('Hadith Duas with Transliteration', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                      SizedBox(height: 6),
                      Text('Read Arabic effortlessly using English pronunciation helpers:', style: TextStyle(fontSize: 12.5)),
                      SizedBox(height: 12),
                      Card(child: Padding(padding: EdgeInsets.all(12), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                        Text('Sayyidul Istighfar (Bukhari 6306)', style: TextStyle(fontWeight: FontWeight.w700)),
                        ArabicText('ٱللَّٰهُمَّ أَنْتَ رَبِّي لَا إِلَٰهَ إِلَّا أَنْتَ خَلَقْتَنِي وَأَنَا عَبْدُكَ', size: 20),
                        Text('Allahumma Anta Rabbi la ilaha illa Anta, khalaqtani wa ana abduka, wa ana ala ahdika wa wa\'dika mastata\'tu...', style: TextStyle(fontStyle: FontStyle.italic, color: SalahColors.champagneGold)),
                      ]))),
                      SizedBox(height: 8),
                      Card(child: Padding(padding: EdgeInsets.all(12), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                        Text('Dua After Adhan (Bukhari 614)', style: TextStyle(fontWeight: FontWeight.w700)),
                        ArabicText('ٱللَّٰهُمَّ رَبَّ هَٰذِهِ ٱلدَّعْوَةِ ٱلتَّامَّةِ وَٱلصَّلَاةِ ٱلْقَائِمَةِ', size: 20),
                        Text('Allahumma Rabba hadhihid-da\'watit-tammah was-salatil-qa\'imah, ati Muhammadanil-wasilata wal-fadilah...', style: TextStyle(fontStyle: FontStyle.italic, color: SalahColors.champagneGold)),
                      ]))),
                      SizedBox(height: 8),
                      Card(child: Padding(padding: EdgeInsets.all(12), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                        Text('Before Sleeping (Bukhari 6324)', style: TextStyle(fontWeight: FontWeight.w700)),
                        ArabicText('بِٱسْمِكَ ٱللَّٰهُمَّ أَمُوتُ وَأَحْيَا', size: 20),
                        Text('Bismika Allahumma amutu wa ahya — In Your name, O Allah, I die and I live.', style: TextStyle(fontStyle: FontStyle.italic, color: SalahColors.champagneGold)),
                      ]))),
                      SizedBox(height: 8),
                      Card(child: Padding(padding: EdgeInsets.all(12), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                        Text('Entering the Mosque (Muslim 713)', style: TextStyle(fontWeight: FontWeight.w700)),
                        ArabicText('ٱللَّٰهُمَّ ٱفْتَحْ لِي أَبْوَابَ رَحْمَتِكَ', size: 20),
                        Text('Allahumma-ftah li abwaba rahmatik — O Allah, open for me the doors of Your mercy.', style: TextStyle(fontStyle: FontStyle.italic, color: SalahColors.champagneGold)),
                      ]))),
                      SizedBox(height: 8),
                      Card(child: Padding(padding: EdgeInsets.all(12), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                        Text('Anxiety & Grief (Bukhari 6369)', style: TextStyle(fontWeight: FontWeight.w700)),
                        ArabicText('ٱللَّٰهُمَّ إِنِّي أَعُوذُ بِكَ مِنَ ٱلْهَمِّ وَٱلْحَزَنِ', size: 20),
                        Text('Allahumma inni a\'udhu bika minal-hammi wal-hazan, wal-ajzi wal-kasal...', style: TextStyle(fontStyle: FontStyle.italic, color: SalahColors.champagneGold)),
                      ]))),
                    ],
                  ),
                ),
              );
            },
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
                      onSelected: (_) => setState(() {
                        _collection = c.$1;
                        _visibleCount = 40;
                      }),
                    ),
                  )).toList(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (v) => setState(() {
                _query = v.trim().toLowerCase();
                _visibleCount = 40;
              }),
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Search all 36,000+ offline hadiths by # or keyword...',
              ),
            ),
          ),
          Expanded(
            child: FutureBuilder<List<HadithEntry>>(
              future: ContentRepository.instance.getHadiths(_collection),
              builder: (context, snap) {
                if (snap.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text('Error loading $_collection: ${snap.error}', textAlign: TextAlign.center),
                    ),
                  );
                }
                if (!snap.hasData) {
                  return const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 10),
                        Text('Loading complete offline collection...'),
                      ],
                    ),
                  );
                }
                final all = snap.data!;
                final filtered = _query.isEmpty
                    ? all
                    : all.where((h) =>
                        h.num == _query ||
                        h.num.contains(_query) ||
                        h.textFor(lang).toLowerCase().contains(_query) ||
                        (h.en?.toLowerCase().contains(_query) ?? false) ||
                        (h.ar?.contains(_query) ?? false)).toList();
                final shown = filtered.take(_visibleCount).toList();

                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                  itemCount: shown.length + (shown.length < filtered.length ? 2 : 1),
                  itemBuilder: (ctx, i) {
                    if (i == 0) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Text(
                          'Offline Ready: ${all.length} total hadiths • Showing ${shown.length} of ${filtered.length}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      );
                    }
                    if (i == shown.length + 1) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: ElevatedButton(
                          onPressed: () => setState(() => _visibleCount += 50),
                          child: Text('Load More (${filtered.length - shown.length} remaining)'),
                        ),
                      );
                    }
                    final h = shown[i - 1];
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
                                    child: Text(h.gradeLabel, maxLines: 1, overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(fontSize: 11, color: SalahColors.successJade, fontWeight: FontWeight.w600)),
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
                                          SnackBar(content: Text('Bookmarked #${h.num}')),
                                        );
                                      }
                                    },
                                  ),
                                  IconButton(
                                    tooltip: 'Share full Hadith',
                                    visualDensity: VisualDensity.compact,
                                    icon: const Icon(Icons.share_outlined, size: 18, color: SalahColors.champagneGold),
                                    onPressed: () => ShareHelper.shareText(
                                      title: '${_collection.toUpperCase()} #${h.num}',
                                      arabic: h.ar,
                                      body: trans,
                                      source: '${_collection.toUpperCase()} #${h.num} (${h.gradeLabel})',
                                    ),
                                  ),
                                ],
                              ),
                              if (_showArabic && (h.ar?.isNotEmpty == true)) ...[
                                const SizedBox(height: 10),
                                ArabicText(h.ar!, size: 19),
                              ],
                              const SizedBox(height: 10),
                              Directionality(
                                textDirection: lang == 'ur' && h.hasLanguage('ur') ? TextDirection.rtl : TextDirection.ltr,
                                child: Text(trans, style: TextStyle(fontSize: 14.5, height: lang == 'ur' ? 1.95 : 1.55)),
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
