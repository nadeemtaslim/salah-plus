import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/services/content_repository.dart';
import '../../../core/services/share_helper.dart';
import '../../../core/theme/salah_colors.dart';
import '../../../shared/widgets/luxury_components.dart';

/// Illustrated "Quranic Surahs" Story Card Deck & Full-Screen Overview Slides
/// (inspired by user's screenshot references — 100% Free Forever, real Surah metadata!).
class SurahStoriesScreen extends StatefulWidget {
  const SurahStoriesScreen({super.key});

  @override
  State<SurahStoriesScreen> createState() => _SurahStoriesScreenState();
}

class _SurahStoriesScreenState extends State<SurahStoriesScreen> {
  String _filter = 'All';

  static const _curatedThemes = <int, ({String summary, String prophets, List<Color> palette})>{
    1: (
      summary: 'The Opening — the heart of every Salah. Praise for Allah, gratitude for mercy, and the timeless plea for the straight path.',
      prophets: 'Universal Prayer',
      palette: [Color(0xFF064E3B), Color(0xFF0D7A5F)],
    ),
    2: (
      summary: 'Al-Baqarah — the longest Surah covering guidance for believers, laws of worship, fasting, charity, Ayat al-Kursi, and the closing prayers of mercy.',
      prophets: 'Adam, Ibrahim, Musa, Dawud',
      palette: [Color(0xFF0D3B66), Color(0xFF1F6E8C)],
    ),
    12: (
      summary: 'Yusuf — hailed as the most beautiful narrative in the Quran: patience through betrayal, prison, forgiveness, and ultimate reunion.',
      prophets: 'Yusuf & Yaqub',
      palette: [Color(0xFF6B3E26), Color(0xFFC07F00)],
    ),
    18: (
      summary: 'Al-Kahf — Friday protection Surah presenting four parables of faith: Youth of the Cave, Two Gardens, Musa & Khidr, and Dhul-Qarnayn.',
      prophets: 'Musa, Khidr, Companions of the Cave',
      palette: [Color(0xFF134E4A), Color(0xFF0F766E)],
    ),
    19: (
      summary: 'Maryam — tender devotion, miraculous births, mercy upon Zakariya, Yahya, Maryam, Isa, and Ibrahim calling his father with love.',
      prophets: 'Zakariya, Yahya, Isa, Ibrahim',
      palette: [Color(0xFF4C1D95), Color(0xFF7E22CE)],
    ),
    36: (
      summary: 'Ya-Sin — the glowing call to reflect on Allah\'s creation, signs in nature, resurrection, and the unwavering mission of mercy.',
      prophets: 'Messengers of the Town',
      palette: [Color(0xFF1E3A5F), Color(0xFF3E6D9C)],
    ),
    38: (
      summary: 'Saad — The Letter "Saad". Calls listeners to remember righteous strength, repentance, and humility through Dawud, Sulayman, and Ayyub.',
      prophets: 'Dawud, Sulayman, Ayyub',
      palette: [Color(0xFF334155), Color(0xFF7C6B50)],
    ),
    39: (
      summary: 'Az-Zumar — The Troops. Sincere devotion exclusively to Allah, hope in His boundless forgiveness (39:53), and the final gathering of souls.',
      prophets: 'Universal Call to Tawbah',
      palette: [Color(0xFF1E1B4B), Color(0xFF4338CA)],
    ),
    40: (
      summary: 'Ghaafir — The Forgiver. Reassures believers with the bravery of the believer from Pharaoh\'s house and Allah\'s promise to answer Duas.',
      prophets: 'Musa & Nuh',
      palette: [Color(0xFF3B0764), Color(0xFF6B21A8)],
    ),
    41: (
      summary: 'Fussilat — Explained in Detail. Reminds humanity that the Quran is a healing and guide, answered with gentle character that turns foes into friends.',
      prophets: 'Message to Humanity',
      palette: [Color(0xFF064E3B), Color(0xFF166534)],
    ),
    43: (
      summary: 'Az-Zukhruf — The Ornaments of Gold. Teaches that fleeting worldly glitter fades while faith, righteousness, and truth endure forever.',
      prophets: 'Ibrahim, Musa, Isa',
      palette: [Color(0xFF78350F), Color(0xFFB45309)],
    ),
    55: (
      summary: 'Ar-Rahman — The Most Merciful. A poetic cadence listing Allah\'s countless blessings across sky, ocean, fruit, and paradise.',
      prophets: 'Blessings of Mercy',
      palette: [Color(0xFF0F172A), Color(0xFF047857)],
    ),
    67: (
      summary: 'Al-Mulk — The Sovereignty. Nightly reflection on the flawless heavens, life and death as a test of goodness, and reliance on Allah.',
      prophets: 'Reflection on Dominion',
      palette: [Color(0xFF111827), Color(0xFF374151)],
    ),
    112: (
      summary: 'Al-Ikhlas — Pure Sincerity. Pure monotheism summarized in four radiant verses declaring Allah\'s absolute Oneness.',
      prophets: 'Essence of Tawheed',
      palette: [Color(0xFF02382D), Color(0xFF065F46)],
    ),
  };

  List<Color> _paletteFor(SurahMeta s) {
    final curated = _curatedThemes[s.number];
    if (curated != null) return curated.palette;
    const fallbacks = [
      [Color(0xFF064E3B), Color(0xFF115E59)],
      [Color(0xFF1E3A5F), Color(0xFF2C5282)],
      [Color(0xFF4A2511), Color(0xFF8C5319)],
      [Color(0xFF312E81), Color(0xFF4F46E5)],
      [Color(0xFF334155), Color(0xFF0F766E)],
    ];
    return fallbacks[s.number % fallbacks.length];
  }

  void _openStoryViewer(BuildContext context, List<SurahMeta> list, int initialIdx) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => _SurahStorySlidePage(
          surahs: list,
          initialIndex: initialIdx,
          paletteFor: _paletteFor,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: const Text('Quranic Surahs & Stories'))),
      body: FutureBuilder<List<SurahMeta>>(
        future: ContentRepository.instance.getSurahs(),
        builder: (context, snap) {
          if (snap.hasError) return Center(child: Text('Error: ${snap.error}'));
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final all = snap.data!;
          final filtered = _filter == 'Featured'
              ? all.where((s) => _curatedThemes.containsKey(s.number)).toList()
              : _filter == 'Meccan'
                  ? all.where((s) => s.revelationType.toLowerCase().contains('mecc')).toList()
                  : _filter == 'Medinan'
                      ? all.where((s) => s.revelationType.toLowerCase().contains('medin')).toList()
                      : all;

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
            children: [
              const Text(
                'Explore every Surah through calm story cards, revelation context, and quick jump-to-read access.',
                style: TextStyle(fontSize: 13, height: 1.45),
              ),
              const SizedBox(height: 10),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: ['Featured', 'All', 'Meccan', 'Medinan']
                      .map((f) => Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(f),
                              selected: _filter == f,
                              onSelected: (_) => setState(() => _filter = f),
                            ),
                          ))
                      .toList(),
                ),
              ),
              const SizedBox(height: 12),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.78,
                ),
                itemCount: filtered.length,
                itemBuilder: (ctx, idx) {
                  final s = filtered[idx];
                  final pal = _paletteFor(s);
                  final curated = _curatedThemes[s.number];
                  return InkWell(
                    borderRadius: BorderRadius.circular(22),
                    onTap: () => _openStoryViewer(context, filtered, idx),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(22),
                        gradient: LinearGradient(
                          colors: pal,
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        border: Border.all(
                          color: curated != null
                              ? SalahColors.champagneGold.withValues(alpha: 0.8)
                              : Colors.white24,
                          width: curated != null ? 1.4 : 1,
                        ),
                      ),
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: CustomPaint(
                              painter: IslamicPatternPainter(
                                color: Colors.white.withValues(alpha: 0.06),
                                step: 34,
                              ),
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: Colors.black.withValues(alpha: 0.35),
                                      borderRadius: BorderRadius.circular(99),
                                    ),
                                    child: Text(
                                      'SURAH ${s.number}',
                                      style: const TextStyle(color: SalahColors.softGold, fontSize: 10, fontWeight: FontWeight.w800),
                                    ),
                                  ),
                                  const Spacer(),
                                  Text(
                                    '${s.numberOfAyahs}v',
                                    style: const TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.w600),
                                  ),
                                ],
                              ),
                              const Spacer(),
                              Center(
                                child: ArabicText(
                                  s.nameAr.replaceAll('سُورَةُ ', ''),
                                  size: 28,
                                  color: SalahColors.softGold,
                                  textAlign: TextAlign.center,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                s.englishName,
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                s.englishNameTranslation,
                                style: const TextStyle(color: Colors.white70, fontSize: 11.5),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  Text(s.revelationType, style: const TextStyle(color: SalahColors.champagneGold, fontSize: 10.5, fontWeight: FontWeight.w700)),
                                  const Spacer(),
                                  const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 16),
                                ],
                              ),
                            ],
                          ),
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
}

class _SurahStorySlidePage extends StatelessWidget {
  final List<SurahMeta> surahs;
  final int initialIndex;
  final List<Color> Function(SurahMeta) paletteFor;

  const _SurahStorySlidePage({
    required this.surahs,
    required this.initialIndex,
    required this.paletteFor,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: PageView.builder(
        controller: PageController(initialPage: initialIndex),
        itemCount: surahs.length,
        itemBuilder: (ctx, i) {
          final s = surahs[i];
          final pal = paletteFor(s);
          final curated = _SurahStoriesScreenState._curatedThemes[s.number];
          return Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [pal[0], pal[1], Colors.black],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: IslamicPatternPainter(
                      color: SalahColors.champagneGold.withValues(alpha: 0.08),
                      step: 48,
                    ),
                  ),
                ),
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            IconButton(
                              color: Colors.white,
                              icon: const Icon(Icons.close_rounded, size: 28),
                              onPressed: () => Navigator.pop(ctx),
                            ),
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                              decoration: BoxDecoration(
                                color: Colors.black38,
                                borderRadius: BorderRadius.circular(99),
                                border: Border.all(color: SalahColors.champagneGold.withValues(alpha: 0.6)),
                              ),
                              child: Text(
                                '${s.revelationType} • ${s.numberOfAyahs} Ayahs',
                                style: const TextStyle(color: SalahColors.softGold, fontSize: 12, fontWeight: FontWeight.w700),
                              ),
                            ),
                            IconButton(
                              color: SalahColors.champagneGold,
                              tooltip: 'Share Surah Summary',
                              icon: const Icon(Icons.share_outlined),
                              onPressed: () => ShareHelper.shareText(
                                title: 'Surah ${s.number}: ${s.englishName} (${s.englishNameTranslation})',
                                arabic: s.nameAr,
                                body: curated?.summary ??
                                    'Surah ${s.englishName} ("${s.englishNameTranslation}") — revealed in ${s.revelationType == 'Meccan' ? 'Makkah' : 'Madinah'}, ${s.numberOfAyahs} Ayahs.',
                                source: 'Holy Quran — Surah ${s.number}',
                              ),
                            ),
                          ],
                        ),
                        const Spacer(),
                        Container(
                          width: 112,
                          height: 112,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withValues(alpha: 0.08),
                            border: Border.all(color: SalahColors.champagneGold.withValues(alpha: 0.7), width: 1.8),
                          ),
                          child: Text(
                            '${s.number}',
                            style: const TextStyle(color: SalahColors.softGold, fontSize: 36, fontWeight: FontWeight.w900),
                          ),
                        ),
                        const SizedBox(height: 18),
                        ArabicText(
                          s.nameAr.replaceAll('سُورَةُ ', ''),
                          size: 48,
                          color: SalahColors.champagneGold,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          s.englishName,
                          style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w900, letterSpacing: 0.5),
                          textAlign: TextAlign.center,
                        ),
                        Text(
                          '"${s.englishNameTranslation}"',
                          style: const TextStyle(color: SalahColors.softGold, fontSize: 16, fontStyle: FontStyle.italic),
                        ),
                        const SizedBox(height: 20),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.36),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: Colors.white12),
                          ),
                          child: Column(
                            children: [
                              Text(
                                curated?.summary ??
                                    'Surah ${s.englishName} ("${s.englishNameTranslation}") was revealed in ${s.revelationType == 'Meccan' ? 'Makkah' : 'Madinah'} and contains ${s.numberOfAyahs} verses of divine guidance, mercy, and remembrance. Open it below to read the unmodified Uthmani Arabic alongside 4 translations, transliteration, and Tafsir.',
                                style: const TextStyle(color: Colors.white, fontSize: 14.5, height: 1.6),
                                textAlign: TextAlign.center,
                              ),
                              if (curated != null) ...[
                                const SizedBox(height: 10),
                                Text(
                                  'Themes / Figures: ${curated.prophets}',
                                  style: const TextStyle(color: SalahColors.champagneGold, fontSize: 12.5, fontWeight: FontWeight.w700),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ],
                          ),
                        ),
                        const Spacer(),
                        const Text('Swipe left or right for next Surah', style: TextStyle(color: Colors.white54, fontSize: 11.5)),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: SalahColors.champagneGold,
                              foregroundColor: SalahColors.deepEmerald,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                            onPressed: () {
                              Navigator.pop(ctx);
                              context.push('/quran/read/${s.number}');
                            },
                            icon: const Icon(Icons.menu_book_rounded),
                            label: Text(
                              'Read Surah ${s.englishName} Now',
                              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
