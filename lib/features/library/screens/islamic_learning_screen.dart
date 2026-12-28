import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/services/share_helper.dart';
import '../../../core/theme/salah_colors.dart';
import '../../../shared/widgets/luxury_components.dart';

/// Complete Illustrated Wudu, Properly Aligned Color-Coded Rakat Grid,
/// 1-to-1 Aligned 6-Posture Salah Guide, and Visual Step-by-Step
/// MUEZZIN (Adhan + Iqamah), IMAM & JAMAAT Guide with Full Duas & Share!
class IslamicLearningScreen extends StatelessWidget {
  const IslamicLearningScreen({super.key});

  static const _wuduCounts = [
    ('1. Wash Both Hands (to wrists)', 'Include between fingers', '3×'),
    ('2. Rinse Mouth (Madmadah)', 'Swish thoroughly & spit', '3×'),
    ('3. Cleanse Nose (Istinshaq)', 'Gently sniff in & blow out', '3×'),
    ('4. Wash Entire Face', 'Hairline to chin, ear to ear', '3×'),
    ('5. Wash Arms (to elbows)', 'Right arm 3×, then Left arm 3×', '3× each'),
    ('6. Wipe Head (Masah)', 'Wet hands front-to-back over hair', '1×'),
    ('7. Wipe Ears', 'Inside with index, behind with thumb', '1×'),
    ('8. Wash Feet (to ankles)', 'Right foot 3×, then Left foot 3×', '3× each'),
  ];

  // (Prayer, SunnatBefore, Farz, SunnatAfter, Nafl1, Witr, Nafl2, Total, isBeforeGhayr)
  static const _rakatRows = [
    ('Fajr', '2', '2', '-', '-', '-', '-', '4', false),
    ('Dhuhr', '4', '4', '2', '2', '-', '-', '12', false),
    ('Asr', '4', '4', '-', '-', '-', '-', '8', true),
    ('Maghrib', '-', '3', '2', '2', '-', '-', '7', false),
    ('Isha', '4', '4', '2', '2', '3', '2', '17', true),
    ('Jummah', '4', '2', '4+2', '2', '-', '-', '14', false),
  ];

  static const _postures = [
    (
      'Posture 1 — Takbir-e-Tahrima (Raise Hands)',
      'Panel 1 above: Face Qibla, make intention in your heart, raise hands to earlobes (men) / shoulders (women), say Allahu Akbar, then fold hands.',
      [
        ('Takbir', 'ٱللَّٰهُ أَكْبَرُ', 'Allahu Akbar', 'Allah is the Greatest — enter Salah.'),
      ],
    ),
    (
      'Posture 2 — Qiyam (Standing, Hands Folded)',
      'Panel 2 above: Gaze at the spot of prostration. Read quietly (Imam recites Fatihah & Surah aloud in Fajr, Maghrib & Isha).',
      [
        ('Thana (1st Rakat)', 'سُبْحَانَكَ ٱللَّٰهُمَّ وَبِحَمْدِكَ وَتَبَارَكَ ٱسْمُكَ وَتَعَالَىٰ جَدُّكَ وَلَا إِلَٰهَ غَيْرُكَ', "Subhanaka Allahumma wa bihamdika, wa tabarakasmuka, wa ta'ala jadduka, wa la ilaha ghayruk", 'Opening praise read in the first rakat only.'),
        ("Ta'awwudh & Tasmiyah", 'أَعُوذُ بِٱللَّٰهِ مِنَ ٱلشَّيْطَانِ ٱلرَّجِيمِ • بِسْمِ ٱللَّٰهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ', "A'udhu billahi minash-shaytanir-rajim • Bismillahir-Rahmanir-Rahim", 'Read quietly before Al-Fatihah.'),
        ('Al-Fatihah + Surah', 'ٱلْحَمْدُ لِلَّٰهِ رَبِّ ٱلْعَالَمِينَ ... آمِين', 'Al-Fatihah (1:1–7) + any short Surah (e.g., Al-Ikhlas)', 'Required in first 2 rakats of Farz and all rakats of Sunnah/Nafl/Witr.'),
      ],
    ),
    (
      'Posture 3 — Ruku (Bowing) & Rising (Qaumah)',
      'Panel 3 above: Bow with back straight, grip knees firmly, pause calmly, then stand straight up before going down to Sujood.',
      [
        ('In Ruku (3×)', 'سُبْحَانَ رَبِّيَ ٱلْعَظِيمِ', 'Subhana Rabbiyal-Azim (3×)', 'Glory be to my Lord, the Most Great.'),
        ('Rising (Qaumah)', 'سَمِعَ ٱللَّٰهُ لِمَنْ حَمِدَهُ • رَبَّنَا وَلَكَ ٱلْحَمْدُ', "Imam/Alone: Sami' Allahu liman hamidah • Everyone: Rabbana wa lakal-hamd", 'Followers reply "Rabbana wa lakal-hamd" quietly.'),
      ],
    ),
    (
      'Posture 4 — Sujood (Prostration — 2× per Rakat)',
      'Panel 4 above: Place forehead, nose, both palms, both knees & toes firmly on the ground with elbows lifted off the floor.',
      [
        ('In Sujood (3×)', 'سُبْحَانَ رَبِّيَ ٱلْأَعْلَىٰ', "Subhana Rabbiyal-A'la (3×)", 'Glory be to my Lord, the Most High.'),
      ],
    ),
    (
      'Posture 5 — Jalsah & Qa\'dah (Sitting Posture)',
      'Panel 5 above: Sit calmly between the two Sujoods, and sit for Tashahhud after every 2 rakats and in the final sitting.',
      [
        ('Between 2 Sujoods', 'رَبِّ ٱغْفِرْ لِي', 'Rabbighfir li (2×)', 'O my Lord, forgive me.'),
        ('Tashahhud (At-Tahiyyat)', 'ٱلتَّحِيَّاتُ لِلَّٰهِ وَٱلصَّلَوَاتُ وَٱلطَّيِّبَاتُ ٱلسَّلَامُ عَلَيْكَ أَيُّهَا ٱلنَّبِيُّ وَرَحْمَةُ ٱللَّٰهِ وَبَرَكَاتُهُ ٱلسَّلَامُ عَلَيْنَا وَعَلَىٰ عِبَادِ ٱللَّٰهِ ٱلصَّالِحِينَ أَشْهَدُ أَنْ لَا إِلَٰهَ إِلَّا ٱللَّٰهُ وَأَشْهَدُ أَنَّ مُحَمَّدًا عَبْدُهُ وَرَسُولُهُ', 'At-tahiyyatu lillahi was-salawatu wat-tayyibat...', 'Raise index finger gently at "Ash-hadu an la ilaha illallah".'),
        ('Full Durood-e-Ibrahim', 'ٱللَّٰهُمَّ صَلِّ عَلَىٰ مُحَمَّدٍ وَعَلَىٰ آلِ مُحَمَّدٍ كَمَا صَلَّيْتَ عَلَىٰ إِبْرَاهِيمَ وَعَلَىٰ آلِ إِبْرَاهِيمَ إِنَّكَ حَمِيدٌ مَجِيدٌ ۝ ٱللَّٰهُمَّ بَارِكْ عَلَىٰ مُحَمَّدٍ وَعَلَىٰ آلِ مُحَمَّدٍ كَمَا بَارَكْتَ عَلَىٰ إِبْرَاهِيمَ وَعَلَىٰ آلِ إِبْرَاهِيمَ إِنَّكَ حَمِيدٌ مَجِيدٌ', 'Allahumma salli ala Muhammadin wa ala aali Muhammad, kama sallayta ala Ibrahima wa ala aali Ibrahim, innaka Hamidun Majid. Allahumma barik ala Muhammadin wa ala aali Muhammad, kama barakta ala Ibrahima wa ala aali Ibrahim, innaka Hamidun Majid.', 'Complete both parts of Durood-e-Ibrahim in the final sitting.'),
        ('Rabbana Atina (Before Salam)', 'رَبَّنَا آتِنَا فِي ٱلدُّنْيَا حَسَنَةً وَفِي ٱلْآخِرَةِ حَسَنَةً وَقِنَا عَذَابَ ٱلنَّارِ', 'Rabbana atina fid-dunya hasanatan wa fil-akhirati hasanatan wa qina adhaban-nar', 'Quran 2:201 — Our Lord! Grant us good in this world and the Hereafter, and protect us from the Fire.'),
      ],
    ),
    (
      'Posture 6 — Salam (Concluding Salah)',
      'Panel 6 above: Turn head smoothly toward the right shoulder, then left shoulder, concluding the prayer.',
      [
        ('Right & Left', 'ٱلسَّلَامُ عَلَيْكُمْ وَرَحْمَةُ ٱللَّٰهِ', 'As-salamu alaykum wa rahmatullah', 'Peace and mercy of Allah be upon you.'),
      ],
    ),
  ];

  // Visual Step-by-Step Muezzin Adhan
  static const _adhanSteps = [
    ('1', '4×', 'Face Qibla • Hands near ears', 'ٱللَّٰهُ أَكْبَرُ', 'Allahu Akbar', 'Allah is the Greatest'),
    ('2', '2×', 'Steady clear voice', 'أَشْهَدُ أَنْ لَا إِلَٰهَ إِلَّا ٱللَّٰهُ', 'Ash-hadu an la ilaha illallah', 'I bear witness there is no deity worthy of worship except Allah'),
    ('3', '2×', 'Steady clear voice', 'أَشْهَدُ أَنَّ مُحَمَّدًا رَسُولُ ٱللَّٰهِ', 'Ash-hadu anna Muhammadar-Rasulullah', 'I bear witness Muhammad ﷺ is the Messenger of Allah'),
    ('4', '2×', 'Turn head gently RIGHT', 'حَيَّ عَلَىٰ ٱلصَّلَاةِ', 'Hayya alas-salah', 'Come to prayer'),
    ('5', '2×', 'Turn head gently LEFT', 'حَيَّ عَلَىٰ ٱلْفَلَاحِ', 'Hayya alal-falah', 'Come to success'),
    ('6', '2× (Fajr)', 'Add ONLY in Fajr Adhan', 'ٱلصَّلَاةُ خَيْرٌ مِنَ ٱلنَّوْمِ', 'As-salatu khayrum minan-nawm', 'Prayer is better than sleep'),
    ('7', '2×', 'Face Qibla again', 'ٱللَّٰهُ أَكْبَرُ', 'Allahu Akbar', 'Allah is the Greatest'),
    ('8', '1×', 'Conclude calmly', 'لَا إِلَٰهَ إِلَّا ٱللَّٰهُ', 'La ilaha illallah', 'There is no deity worthy of worship except Allah'),
  ];

  // Visual Step-by-Step Iqamah
  static const _iqamahSteps = [
    ('1', '2×', 'Allahu Akbar (faster than Adhan)', 'ٱللَّٰهُ أَكْبَرُ'),
    ('2', '1× (or 2× Hanafi)', 'Ash-hadu an la ilaha illallah', 'أَشْهَدُ أَنْ لَا إِلَٰهَ إِلَّا ٱللَّٰهُ'),
    ('3', '1× (or 2× Hanafi)', 'Ash-hadu anna Muhammadar-Rasulullah', 'أَشْهَدُ أَنَّ مُحَمَّدًا رَسُولُ ٱللَّٰهِ'),
    ('4', '1× (or 2× Hanafi)', 'Hayya alas-salah (turn slightly right)', 'حَيَّ عَلَىٰ ٱلصَّلَاةِ'),
    ('5', '1× (or 2× Hanafi)', 'Hayya alal-falah (turn slightly left)', 'حَيَّ عَلَىٰ ٱلْفَلَاحِ'),
    ('6', '2×', 'Qad qamatis-salah — Prayer is now established!', 'قَدْ قَامَتِ ٱلصَّلَاةُ'),
    ('7', '2×', 'Allahu Akbar', 'ٱللَّٰهُ أَكْبَرُ'),
    ('8', '1×', 'La ilaha illallah', 'لَا إِلَٰهَ إِلَّا ٱللَّٰهُ'),
  ];

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text('Wudu, Namaz & Muezzin')),
          bottom: const TabBar(
            labelPadding: EdgeInsets.symmetric(horizontal: 6),
            tabs: [
              Tab(child: FittedBox(fit: BoxFit.scaleDown, child: Text('Wudu & Rakat', maxLines: 1))),
              Tab(child: FittedBox(fit: BoxFit.scaleDown, child: Text('6 Postures', maxLines: 1))),
              Tab(child: FittedBox(fit: BoxFit.scaleDown, child: Text('Muezzin & Imam', maxLines: 1))),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // TAB 1: WUDU + EDGE-TO-EDGE ALIGNED RAKAT GRID
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Image.asset('assets/images/namaz_mat.jpg', height: 140, width: double.infinity, fit: BoxFit.cover),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () => launchUrl(
                    Uri.parse('https://www.youtube.com/results?search_query=complete+step+by+step+wudu+and+salah+demonstration+video'),
                    mode: LaunchMode.externalApplication,
                  ),
                  icon: const Icon(Icons.ondemand_video_rounded, color: SalahColors.champagneGold),
                  label: const Text('Watch Step-by-Step Wudu & Namaz Video'),
                ),
                const SizedBox(height: 16),
                const SectionHeader(title: 'Step-by-Step Wudu (Exact Counts 1–8)'),
                const SizedBox(height: 8),
                ClipRRect(borderRadius: BorderRadius.circular(18), child: Image.asset('assets/images/wudu_steps.jpg', fit: BoxFit.contain)),
                const SizedBox(height: 10),
                Card(
                  child: Column(
                    children: _wuduCounts.map((w) => ListTile(
                          dense: true,
                          title: Text(w.$1, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
                          subtitle: Text(w.$2, style: const TextStyle(fontSize: 12)),
                          trailing: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(color: SalahColors.royalEmerald, borderRadius: BorderRadius.circular(99)),
                            child: Text(w.$3, style: const TextStyle(color: SalahColors.softGold, fontWeight: FontWeight.w800, fontSize: 12)),
                          ),
                        )).toList(),
                  ),
                ),
                const SizedBox(height: 20),

                // PROPERLY ALIGNED EDGE-TO-EDGE RAKAT CHART (NO HORIZONTAL CUTOFF!)
                SectionHeader(
                  title: 'Daily Prayer Rakats Chart',
                  actionLabel: 'Share',
                  onAction: () {
                    final lines = _rakatRows.map((r) => '${r.$1}: Sunnat(${r.$2}) • Farz(${r.$3}) • Sunnat(${r.$4}) • Nafl(${r.$5}) • Witr(${r.$6}) • Nafl(${r.$7}) = Total ${r.$8}').join('\n');
                    ShareHelper.shareText(title: 'Daily Prayer Rakats Chart', body: lines);
                  },
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: const [
                    _LegendChip(color: Color(0xFFD92D20), label: 'Farz'),
                    _LegendChip(color: Color(0xFF16A34A), label: "Sunnat Mu'akkadah"),
                    _LegendChip(color: Color(0xFFD97706), label: "Ghayr Mu'akkadah"),
                    _LegendChip(color: Color(0xFF2563EB), label: 'Witr (Waajib)'),
                    _LegendChip(color: Color(0xFF6B7280), label: 'Nafl'),
                  ],
                ),
                const SizedBox(height: 10),
                Card(
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: [
                      // Header bar
                      Container(
                        color: SalahColors.deepEmerald,
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
                        child: const Row(
                          children: [
                            Expanded(flex: 22, child: Text('Prayer', style: TextStyle(color: SalahColors.softGold, fontWeight: FontWeight.w800, fontSize: 11))),
                            Expanded(flex: 11, child: Center(child: Text('Sun', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 10.5)))),
                            Expanded(flex: 11, child: Center(child: Text('Farz', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 10.5)))),
                            Expanded(flex: 13, child: Center(child: Text('Sun', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 10.5)))),
                            Expanded(flex: 10, child: Center(child: Text('Nafl', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 10.5)))),
                            Expanded(flex: 10, child: Center(child: Text('Witr', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 10.5)))),
                            Expanded(flex: 10, child: Center(child: Text('Nafl', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 10.5)))),
                            Expanded(flex: 13, child: Center(child: Text('Total', style: TextStyle(color: SalahColors.champagneGold, fontWeight: FontWeight.w800, fontSize: 10.5)))),
                          ],
                        ),
                      ),
                      ...List.generate(_rakatRows.length, (i) {
                        final r = _rakatRows[i];
                        final isEven = i.isEven;
                        return Container(
                          color: isEven ? Colors.transparent : SalahColors.champagneGold.withValues(alpha: 0.05),
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 9),
                          child: Row(
                            children: [
                              Expanded(flex: 22, child: Text(r.$1, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5))),
                              Expanded(flex: 11, child: Center(child: _pill(r.$2, r.$2 == '-' ? null : (r.$9 ? const Color(0xFFD97706) : const Color(0xFF16A34A))))),
                              Expanded(flex: 11, child: Center(child: _pill(r.$3, const Color(0xFFD92D20)))),
                              Expanded(flex: 13, child: Center(child: _pill(r.$4, r.$4 == '-' ? null : const Color(0xFF16A34A)))),
                              Expanded(flex: 10, child: Center(child: _pill(r.$5, r.$5 == '-' ? null : const Color(0xFF6B7280)))),
                              Expanded(flex: 10, child: Center(child: _pill(r.$6, r.$6 == '-' ? null : const Color(0xFF2563EB)))),
                              Expanded(flex: 10, child: Center(child: _pill(r.$7, r.$7 == '-' ? null : const Color(0xFF6B7280)))),
                              Expanded(
                                flex: 13,
                                child: Center(
                                  child: Text(r.$8, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13, color: SalahColors.champagneGold)),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Amber (4) in Asr & Isha denotes Sunnat Ghayr Mu\'akkadah (recommended, not emphasized like green Mu\'akkadah).',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),

            // TAB 2: 1-TO-1 MATCHED 6 POSTURES
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const SectionHeader(title: '6 Postures of Salah (Matches Notes 1–6)'),
                const SizedBox(height: 8),
                ClipRRect(borderRadius: BorderRadius.circular(18), child: Image.asset('assets/images/salah_postures.jpg', fit: BoxFit.contain)),
                const SizedBox(height: 14),
                ..._postures.map((p) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Card(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                          side: BorderSide(color: SalahColors.champagneGold.withValues(alpha: 0.4)),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                children: [
                                  Expanded(child: Text(p.$1, style: const TextStyle(fontWeight: FontWeight.w800, color: SalahColors.champagneGold, fontSize: 14.5))),
                                  IconButton(
                                    visualDensity: VisualDensity.compact,
                                    icon: const Icon(Icons.share_outlined, size: 18, color: SalahColors.champagneGold),
                                    onPressed: () {
                                      final body = p.$3.map((r) => '${r.$1}\n${r.$2}\n${r.$3}\n${r.$4}').join('\n\n');
                                      ShareHelper.shareText(title: p.$1, body: '${p.$2}\n\n$body');
                                    },
                                  ),
                                ],
                              ),
                              Text(p.$2, style: Theme.of(context).textTheme.bodySmall),
                              const Divider(height: 16),
                              ...p.$3.map((rec) => Padding(
                                    padding: const EdgeInsets.only(bottom: 10),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.stretch,
                                      children: [
                                        Text(rec.$1, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                                        const SizedBox(height: 4),
                                        ArabicText(rec.$2, size: 20),
                                        const SizedBox(height: 3),
                                        Text(rec.$3, style: const TextStyle(fontStyle: FontStyle.italic, fontSize: 12.5, color: SalahColors.champagneGold)),
                                        Text(rec.$4, style: Theme.of(context).textTheme.bodySmall),
                                      ],
                                    ),
                                  )),
                            ],
                          ),
                        ),
                      ),
                    )),
              ],
            ),

            // TAB 3: VISUAL STEP-BY-STEP MUEZZIN, IQAMAH, IMAM & FULL DUAS
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    gradient: const LinearGradient(colors: [SalahColors.deepEmerald, SalahColors.royalEmerald]),
                    border: Border.all(color: SalahColors.champagneGold.withValues(alpha: 0.5)),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('STEP-BY-STEP MUEZZIN & IMAM GUIDE',
                          style: TextStyle(color: SalahColors.champagneGold, fontSize: 11.5, fontWeight: FontWeight.w800, letterSpacing: 1.2)),
                      SizedBox(height: 6),
                      Text(
                        'Exact visual sequence: (1) Calling Adhan, (2) Dua After Adhan, (3) Calling Iqamah, (4) Leading as Imam, (5) Following as Muqtadi, and (6) Full Closing Imam Dua.',
                        style: TextStyle(color: Colors.white, fontSize: 13, height: 1.48),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                SectionHeader(
                  title: 'Step 1 — Muezzin Calling the ADHAN',
                  actionLabel: 'Share',
                  onAction: () => ShareHelper.shareText(
                    title: 'Complete Adhan (Muezzin Guide)',
                    body: _adhanSteps.map((s) => '${s.$1}. [${s.$2}] ${s.$4}\n${s.$5} — ${s.$6} (${s.$3})').join('\n\n'),
                  ),
                ),
                const SizedBox(height: 8),
                ..._adhanSteps.map((step) => Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CircleAvatar(
                              radius: 15,
                              backgroundColor: SalahColors.deepEmerald,
                              child: Text(step.$1, style: const TextStyle(color: SalahColors.softGold, fontWeight: FontWeight.w800, fontSize: 12)),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                        decoration: BoxDecoration(color: SalahColors.champagneGold.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(99)),
                                        child: Text(step.$2, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 10.5, color: SalahColors.champagneGold)),
                                      ),
                                      const SizedBox(width: 6),
                                      Expanded(child: Text(step.$3, style: Theme.of(context).textTheme.bodySmall)),
                                    ],
                                  ),
                                  const SizedBox(height: 5),
                                  ArabicText(step.$4, size: 22),
                                  Text('${step.$5} — ${step.$6}', style: const TextStyle(fontStyle: FontStyle.italic, fontSize: 12.5)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    )),

                const SizedBox(height: 12),
                const SectionHeader(title: 'Step 2 — Dua After Adhan (Everyone)'),
                const SizedBox(height: 8),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const ArabicText(
                          'ٱللَّٰهُمَّ رَبَّ هَٰذِهِ ٱلدَّعْوَةِ ٱلتَّامَّةِ وَٱلصَّلَاةِ ٱلْقَائِمَةِ آتِ مُحَمَّدًا ٱلْوَسِيلَةَ وَٱلْفَضِيلَةَ وَٱبْعَثْهُ مَقَامًا مَحْمُودًا ٱلَّذِي وَعَدْتَهُ',
                          size: 21,
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          "Allahumma Rabba hadhihid-da'watit-tammah was-salatil-qa'imah, ati Muhammadanil-wasilata wal-fadilah, wab'ath-hu maqamam-mahmudanilladhi wa'adtah.",
                          style: TextStyle(fontStyle: FontStyle.italic, color: SalahColors.champagneGold, fontSize: 13),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'O Allah, Lord of this perfect call and established prayer, grant Muhammad ﷺ Al-Wasilah and excellence, and raise him to the praised station You promised him. (Sahih al-Bukhari 614)',
                          style: TextStyle(fontSize: 12.8, height: 1.5),
                        ),
                        Align(
                          alignment: Alignment.centerRight,
                          child: IconButton(
                            icon: const Icon(Icons.share_outlined, size: 19, color: SalahColors.champagneGold),
                            onPressed: () => ShareHelper.shareText(
                              title: 'Dua After Adhan',
                              arabic: 'ٱللَّٰهُمَّ رَبَّ هَٰذِهِ ٱلدَّعْوَةِ ٱلتَّامَّةِ وَٱلصَّلَاةِ ٱلْقَائِمَةِ آتِ مُحَمَّدًا ٱلْوَسِيلَةَ وَٱلْفَضِيلَةَ وَٱبْعَثْهُ مَقَامًا مَحْمُودًا ٱلَّذِي وَعَدْتَهُ',
                              transliteration: "Allahumma Rabba hadhihid-da'watit-tammah was-salatil-qa'imah, ati Muhammadanil-wasilata wal-fadilah, wab'ath-hu maqamam-mahmudanilladhi wa'adtah.",
                              body: 'O Allah, Lord of this perfect call and established prayer, grant Muhammad ﷺ Al-Wasilah and excellence, and raise him to the praised station You promised him.',
                              source: 'Sahih al-Bukhari 614',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),
                SectionHeader(
                  title: 'Step 3 — Calling IQAMAH (Right Behind Imam)',
                  actionLabel: 'Share',
                  onAction: () => ShareHelper.shareText(
                    title: 'Complete Iqamah (Step by Step)',
                    body: _iqamahSteps.map((s) => '${s.$1}. [${s.$2}] ${s.$4}\n${s.$3}').join('\n\n'),
                  ),
                ),
                const SizedBox(height: 8),
                ..._iqamahSteps.map((q) => Card(
                      margin: const EdgeInsets.only(bottom: 6),
                      child: ListTile(
                        leading: CircleAvatar(
                          radius: 14,
                          backgroundColor: SalahColors.royalEmerald,
                          child: Text(q.$1, style: const TextStyle(color: SalahColors.softGold, fontWeight: FontWeight.w800, fontSize: 11.5)),
                        ),
                        title: ArabicText(q.$4, size: 19),
                        subtitle: Text('${q.$2} — ${q.$3}', style: const TextStyle(fontSize: 12)),
                      ),
                    )),

                const SizedBox(height: 16),
                const SectionHeader(title: 'Step 4 — Leading as IMAM & Following as MUQTADI'),
                const SizedBox(height: 8),
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(14),
                    child: Text(
                      'IMAM (Leader in Front):\n'
                      '1. Face briefly toward the rows and say: "Sawwu sufufakum" (Straighten your rows, shoulders & heels aligned).\n'
                      '2. Face Qibla and begin ALOUD with "Allahu Akbar".\n'
                      '3. Recite Al-Fatihah & Surah ALOUD in Fajr, Maghrib & Isha (first 2 rakats), Jummah & Eid; SILENT in Dhuhr & Asr.\n'
                      '4. Say "Allahu Akbar" aloud on every movement, and "Sami\' Allahu liman hamidah" aloud rising from Ruku.\n'
                      '5. End with "As-salamu alaykum wa rahmatullah" right then left.\n\n'
                      'MUQTADI (Followers Behind Imam):\n'
                      '• Never precede the Imam in Ruku, Sujood, rising, or Salam.\n'
                      '• Reply quietly "Rabbana wa lakal-hamd" when rising from Ruku.\n'
                      '• Say "Ameen" quietly after the Imam finishes Al-Fatihah.\n'
                      '• Masbooq (Late Joiner): Join immediately with Takbir; after Imam finishes both Salams, stand up and finish your missed rakats.',
                      style: TextStyle(fontSize: 13.5, height: 1.6),
                    ),
                  ),
                ),

                const SizedBox(height: 16),
                const SectionHeader(title: 'Step 5 — Full Imam Post-Salah Congregation Dua'),
                const SizedBox(height: 8),
                Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                    side: BorderSide(color: SalahColors.champagneGold.withValues(alpha: 0.6)),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(15),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const ArabicText(
                          'أَسْتَغْفِرُ ٱللَّٰهَ (٣×)\nٱللَّٰهُمَّ أَنْتَ ٱلسَّلَامُ وَمِنْكَ ٱلسَّلَامُ تَبَارَكْتَ يَا ذَا ٱلْجَلَالِ وَٱلْإِكْرَامِ\nٱللَّٰهُمَّ أَعِنِّي عَلَىٰ ذِكْرِكَ وَشُكْرِكَ وَحُسْنِ عِبَادَتِكَ\nرَبَّنَا آتِنَا فِي ٱلدُّنْيَا حَسَنَةً وَفِي ٱلْآخِرَةِ حَسَنَةً وَقِنَا عَذَابَ ٱلنَّارِ\nسُبْحَانَ رَبِّكَ رَبِّ ٱلْعِزَّةِ عَمَّا يَصِفُونَ وَسَلَامٌ عَلَىٰ ٱلْمُرْسَلِينَ وَٱلْحَمْدُ لِلَّٰهِ رَبِّ ٱلْعَالَمِينَ',
                          size: 20,
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          "Astaghfirullah (3×). Allahumma Antas-Salam wa minkas-salam, tabarakta ya Dhal-Jalali wal-Ikram. Allahumma a'inni ala dhikrika wa shukrika wa husni ibadatik. Rabbana atina fid-dunya hasanatan wa fil-akhirati hasanatan wa qina adhaban-nar. Subhana Rabbika Rabbil-izzati amma yasifun, wa salamun alal-mursalin, wal-hamdu lillahi Rabbil-alamin.",
                          style: TextStyle(fontStyle: FontStyle.italic, color: SalahColors.champagneGold, fontSize: 12.8, height: 1.55),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'O Allah, You are Peace and from You comes peace; blessed are You, O Possessor of Majesty and Honor. Help us remember You, thank You, and worship You well. Grant us good in this world and the Hereafter, and protect us from the Fire. Glory be to Your Lord, the Lord of Honor, above what they describe; peace be upon the Messengers; and all praise is due to Allah, Lord of the worlds.',
                          style: TextStyle(fontSize: 13, height: 1.5),
                        ),
                        const SizedBox(height: 6),
                        Align(
                          alignment: Alignment.centerRight,
                          child: OutlinedButton.icon(
                            icon: const Icon(Icons.share_outlined, size: 17, color: SalahColors.champagneGold),
                            label: const Text('Share Full Imam Dua'),
                            onPressed: () => ShareHelper.shareText(
                              title: 'Full Imam Post-Salah Dua',
                              arabic: 'أَسْتَغْفِرُ ٱللَّٰهَ (٣×) • ٱللَّٰهُمَّ أَنْتَ ٱلسَّلَامُ وَمِنْكَ ٱلسَّلَامُ تَبَارَكْتَ يَا ذَا ٱلْجَلَالِ وَٱلْإِكْرَامِ • ٱللَّٰهُمَّ أَعِنِّي عَلَىٰ ذِكْرِكَ وَشُكْرِكَ وَحُسْنِ عِبَادَتِكَ • رَبَّنَا آتِنَا فِي ٱلدُّنْيَا حَسَنَةً وَفِي ٱلْآخِرَةِ حَسَنَةً وَقِنَا عَذَابَ ٱلنَّارِ',
                              transliteration: "Astaghfirullah (3x). Allahumma Antas-Salam wa minkas-salam, tabarakta ya Dhal-Jalali wal-Ikram. Allahumma a'inni ala dhikrika wa shukrika wa husni ibadatik. Rabbana atina fid-dunya hasanatan wa fil-akhirati hasanatan wa qina adhaban-nar.",
                              body: 'Complete authentic post-Salah congregation supplication (Sahih Muslim 591, Abu Dawud 1522, Quran 2:201 & 37:180-182).',
                              source: 'Sahih Muslim 591 • Quran 2:201',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static Widget _pill(String val, Color? bg) {
    if (bg == null) {
      return const Text('–', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.w600, fontSize: 12));
    }
    return Container(
      constraints: const BoxConstraints(minWidth: 24),
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
      decoration: BoxDecoration(
        color: bg.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: bg.withValues(alpha: 0.7), width: 1),
      ),
      child: Text(
        val,
        textAlign: TextAlign.center,
        style: TextStyle(fontWeight: FontWeight.w800, color: bg, fontSize: 11.5),
      ),
    );
  }
}

class _LegendChip extends StatelessWidget {
  final Color color;
  final String label;
  const _LegendChip({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(99), border: Border.all(color: color)),
      child: Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 11)),
    );
  }
}
