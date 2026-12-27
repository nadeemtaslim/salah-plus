import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/content_repository.dart';
import '../../../core/services/local_db.dart';
import '../../../core/theme/salah_colors.dart';
import '../../../shared/widgets/luxury_components.dart';

class QuranHifzScreen extends ConsumerStatefulWidget {
  const QuranHifzScreen({super.key});

  @override
  ConsumerState<QuranHifzScreen> createState() => _QuranHifzScreenState();
}

class _QuranHifzScreenState extends ConsumerState<QuranHifzScreen> {
  int _surah = 114;
  bool _hideText = true;
  final Set<int> _revealed = {};
  Map<int, Map<String, dynamic>> _progress = {};

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    final rows = await LocalDb.instance.queryAll('hifz_progress');
    if (mounted) {
      setState(() {
        _progress = {for (final r in rows) (r['surah'] as int): r};
      });
    }
  }

  Future<void> _markReviewed(int surah, int totalAyahs) async {
    final prev = _progress[surah];
    final prevDays = (prev?['review_interval_days'] as int?) ?? 1;
    final nextDays = (prevDays * 2).clamp(1, 30);
    await LocalDb.instance.upsert('hifz_progress', {
      'surah': surah,
      'status': 'memorized',
      'memorized_ayahs': totalAyahs,
      'last_reviewed_at': DateTime.now().millisecondsSinceEpoch,
      'review_interval_days': nextDays,
    }, pk: 'surah');
    await _loadProgress();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Surah $surah marked memorized! Next spaced revision in $nextDays day(s).')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Quran Memorization (Hifz)')),
      body: FutureBuilder<List<QuranAyah>>(
        future: ContentRepository.instance.getSurahAyahs(_surah),
        builder: (context, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final ayahs = snap.data!;
          final p = _progress[_surah];

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                color: SalahColors.deepEmerald,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Spaced Repetition Hifz Studio', style: TextStyle(color: SalahColors.champagneGold, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 6),
                      Text(
                        'Surahs memorized locally: ${_progress.length} / 114',
                        style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Honesty note: Automatic AI Tajweed feedback is NOT enabled because general speech models cannot certify Tajweed accuracy. Always review memorization with a qualified Quran teacher.',
                        style: TextStyle(color: Color(0xCCFAF9F5), fontSize: 11.5),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<int>(
                      value: _surah,
                      decoration: const InputDecoration(labelText: 'Practice Surah'),
                      items: [1, 103, 105, 106, 107, 108, 109, 110, 111, 112, 113, 114, 67, 36]
                          .map((n) => DropdownMenuItem(value: n, child: Text('Surah $n')))
                          .toList(),
                      onChanged: (v) => setState(() {
                        _surah = v ?? 114;
                        _revealed.clear();
                      }),
                    ),
                  ),
                  const SizedBox(width: 10),
                  FilterChip(
                    label: Text(_hideText ? 'Hidden' : 'Visible'),
                    selected: _hideText,
                    onSelected: (v) => setState(() {
                      _hideText = v;
                      if (!v) _revealed.clear();
                    }),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ...ayahs.map((a) {
                final words = a.arabic.split(' ');
                final shown = !_hideText || _revealed.contains(a.numberInSurah);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Card(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () => setState(() {
                        if (_revealed.contains(a.numberInSurah)) {
                          _revealed.remove(a.numberInSurah);
                        } else {
                          _revealed.add(a.numberInSurah);
                        }
                      }),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                Text('Ayah ${a.numberInSurah}', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12, color: SalahColors.champagneGold)),
                                const Spacer(),
                                Text(shown ? 'Tap to hide' : 'First word hint • Tap to reveal', style: Theme.of(context).textTheme.bodySmall),
                              ],
                            ),
                            const SizedBox(height: 8),
                            ArabicText(
                              shown ? a.arabic : '${words.first}  •••  •••',
                              size: 24,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: () => _markReviewed(_surah, ayahs.length),
                icon: const Icon(Icons.check_circle_outline),
                label: Text(p == null
                    ? 'Mark Surah $_surah Memorized'
                    : 'Reviewed! Next interval: ${p['review_interval_days']}d'),
              ),
            ],
          );
        },
      ),
    );
  }
}
