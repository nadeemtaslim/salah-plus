import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/l10n/app_l10n.dart';
import '../../../core/services/content_repository.dart';
import '../../../core/services/settings_provider.dart';
import '../../../core/theme/salah_colors.dart';
import '../../../shared/widgets/luxury_components.dart';

class QuranHomeScreen extends ConsumerStatefulWidget {
  const QuranHomeScreen({super.key});

  @override
  ConsumerState<QuranHomeScreen> createState() => _QuranHomeScreenState();
}

class _QuranHomeScreenState extends ConsumerState<QuranHomeScreen> {
  final _searchCtrl = TextEditingController();
  String _filter = '';
  int _tab = 0; // 0=Surahs, 1=Juz

  static const _juzStartSurah = [
    1, 2, 2, 3, 4, 4, 5, 6, 7, 8, 9, 11, 12, 15, 17, 18, 21, 23, 25, 27,
    29, 33, 36, 39, 41, 46, 51, 58, 67, 78,
  ];

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(settingsProvider);
    final l = AppL10n(s.appLanguage);

    return Scaffold(
      appBar: AppBar(
        title: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(l.tr('nav_quran')),
        ),
        actions: [
          IconButton(
            tooltip: 'Kindle Book Mode',
            icon: const Icon(Icons.auto_stories_rounded, color: SalahColors.champagneGold),
            onPressed: () => context.push('/quran/read/${s.lastSurah}?ayah=${s.lastAyah}&kindle=1'),
          ),
          IconButton(
            tooltip: 'Audio Player',
            icon: const Icon(Icons.headphones_outlined),
            onPressed: () => context.push('/quran-audio'),
          ),
          IconButton(
            tooltip: 'Hifz Memorization',
            icon: const Icon(Icons.psychology_outlined),
            onPressed: () => context.push('/quran-hifz'),
          ),
        ],
      ),
      body: FutureBuilder<List<SurahMeta>>(
        future: ContentRepository.instance.getSurahs(),
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final all = snap.data!;
          final filtered = _filter.isEmpty
              ? all
              : all.where((u) =>
                  u.englishName.toLowerCase().contains(_filter) ||
                  u.englishNameTranslation.toLowerCase().contains(_filter) ||
                  u.nameAr.contains(_filter) ||
                  u.number.toString() == _filter).toList();
          final last = all[(s.lastSurah - 1).clamp(0, 113)];

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
            children: [
              // Last Reading Position Hero Card
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  gradient: const LinearGradient(
                    colors: [Color(0xFF032D24), SalahColors.royalEmerald],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  border: Border.all(color: SalahColors.champagneGold.withValues(alpha: 0.48)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(l.tr('continue_reading'),
                                  style: const TextStyle(color: SalahColors.softGold, fontSize: 12, fontWeight: FontWeight.w600)),
                              const SizedBox(height: 5),
                              Text('${last.number}. ${last.englishName}',
                                  style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
                              Text('Ayah ${s.lastAyah} of ${last.numberOfAyahs} • 6,236 Ayahs Offline',
                                  style: const TextStyle(color: Color(0xCCFAF9F5), fontSize: 12)),
                            ],
                          ),
                        ),
                        ArabicText(last.nameAr.replaceAll('سُورَةُ ', ''), size: 28, color: SalahColors.champagneGold),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton.icon(
                            style: FilledButton.styleFrom(
                              backgroundColor: SalahColors.champagneGold,
                              foregroundColor: SalahColors.deepEmerald,
                              padding: const EdgeInsets.symmetric(vertical: 9),
                            ),
                            onPressed: () => context.push('/quran/read/${s.lastSurah}?ayah=${s.lastAyah}'),
                            icon: const Icon(Icons.menu_book_rounded, size: 17),
                            label: const Text('Read Surah', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: SalahColors.softGold,
                              side: const BorderSide(color: SalahColors.champagneGold),
                              padding: const EdgeInsets.symmetric(vertical: 9),
                            ),
                            onPressed: () => context.push('/quran/read/${s.lastSurah}?ayah=${s.lastAyah}&kindle=1'),
                            icon: const Icon(Icons.auto_stories_rounded, size: 17),
                            label: const Text('Kindle Mode', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Quick Quran Actions
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _pill(context, Icons.auto_stories_outlined, 'Kindle Mode', () => context.push('/quran/read/${s.lastSurah}?ayah=${s.lastAyah}&kindle=1')),
                    _pill(context, Icons.auto_awesome_outlined, 'Surah Stories', () => context.push('/surah-stories')),
                    _pill(context, Icons.menu_book_outlined, 'Tafsir & Taskhir', () => context.push('/tafsir')),
                    _pill(context, Icons.headphones_outlined, '15 Reciters', () => context.push('/quran-audio')),
                    _pill(context, Icons.psychology_outlined, 'Hifz Planner', () => context.push('/quran-hifz')),
                    _pill(context, Icons.school_outlined, 'Arabic Courses', () => context.push('/learn-languages')),
                    _pill(context, Icons.check_circle_outline, 'Khatam Tracker', () => context.push('/tracker')),
                    _pill(context, Icons.bookmark_outline, 'Bookmarks', () => context.push('/bookmarks')),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: _searchCtrl,
                onChanged: (v) => setState(() => _filter = v.trim().toLowerCase()),
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search),
                  hintText: 'Search 114 Surahs by name or number...',
                  suffixIcon: _filter.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _searchCtrl.clear();
                            setState(() => _filter = '');
                          },
                        )
                      : null,
                ),
              ),
              const SizedBox(height: 12),

              SegmentedButton<int>(
                segments: const [
                  ButtonSegment(value: 0, label: Text('114 Surahs'), icon: Icon(Icons.format_list_numbered)),
                  ButtonSegment(value: 1, label: Text('30 Juz'), icon: Icon(Icons.grid_view)),
                ],
                selected: {_tab},
                onSelectionChanged: (v) => setState(() => _tab = v.first),
              ),
              const SizedBox(height: 12),

              if (_tab == 0)
                ...filtered.map((u) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Card(
                        child: ListTile(
                          onTap: () => context.push('/quran/read/${u.number}'),
                          leading: Container(
                            width: 40,
                            height: 40,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: SalahColors.champagneGold.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: SalahColors.champagneGold.withValues(alpha: 0.45)),
                            ),
                            child: Text('${u.number}', style: const TextStyle(fontWeight: FontWeight.w700)),
                          ),
                          title: Text(u.englishName, style: const TextStyle(fontWeight: FontWeight.w700)),
                          subtitle: Text('${u.englishNameTranslation} • ${u.revelationType} • ${u.numberOfAyahs} Ayahs',
                              style: Theme.of(context).textTheme.bodySmall),
                          trailing: ArabicText(u.nameAr.replaceAll('سُورَةُ ', ''), size: 22),
                        ),
                      ),
                    ))
              else
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 1.25,
                  ),
                  itemCount: 30,
                  itemBuilder: (ctx, i) {
                    final surahNum = _juzStartSurah[i];
                    return InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => context.push('/quran/read/$surahNum'),
                      child: Card(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text('Juz ${i + 1}', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                            const SizedBox(height: 2),
                            Text('Surah $surahNum', style: Theme.of(context).textTheme.bodySmall),
                          ],
                        ),
                      ),
                    );
                  },
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _pill(BuildContext context, IconData icon, String label, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ActionChip(
        avatar: Icon(icon, size: 16, color: SalahColors.champagneGold),
        label: Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
        onPressed: onTap,
      ),
    );
  }
}
