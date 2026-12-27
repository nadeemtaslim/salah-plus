import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/theme/salah_colors.dart';
import '../../../shared/widgets/luxury_components.dart';

/// Complete Illustrated Wudu, Color-Coded Rakat Chart (NO asterisks!),
/// 1-to-1 Aligned 6-Posture Salah Guide (NO robotic TTS audio!),
/// and FULL Step-by-Step MUEZZIN, IMAM & JAMAAT Role Guide!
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

  // Clean Color-Coded Table — NO confusing 4* asterisks!
  // Columns: (Prayer, SunnatBefore, Farz, SunnatAfter, Nafl1, Witr, Nafl2, Total, isBeforeGhayrMuakkadah)
  static const _rakatRows = [
    ('Fajr', '2', '2', '-', '-', '-', '-', '4', false),
    ('Zohr', '4', '4', '2', '2', '-', '-', '12', false),
    ('Asr', '4', '4', '-', '-', '-', '-', '8', true),
    ('Maghrib', '-', '3', '2', '2', '-', '-', '7', false),
    ('Isha', '4', '4', '2', '2', '3', '2', '17', true),
    ('Jumuah', '4', '2', '4+2', '2', '-', '-', '14', false),
  ];

  // EXACT 1-TO-1 MATCH WITH assets/images/salah_postures.jpg (Postures 1..6!)
  static const _postures = [
    (
      'Posture 1 — Takbir-e-Tahrima (Standing & Raising Hands)',
      'Matches Panel 1 in the illustration above: Stand facing Qibla, make intention in your heart, raise hands to earlobes (men) or shoulders (women), then fold hands.',
      [
        ('Takbir', 'ٱللَّٰهُ أَكْبَرُ', 'Allahu Akbar', 'Allah is the Greatest — enter Salah.'),
      ],
    ),
    (
      'Posture 2 — Qiyam (Standing with Hands Folded)',
      'Matches Panel 2 in the illustration above: Keep gaze on the spot of prostration and recite quietly (Imam recites Fatihah & Surah aloud in Fajr, Maghrib & Isha).',
      [
        ('Thana (1st Rakat)', 'سُبْحَانَكَ ٱللَّٰهُمَّ وَبِحَمْدِكَ وَتَبَارَكَ ٱسْمُكَ وَتَعَالَىٰ جَدُّكَ وَلَا إِلَٰهَ غَيْرُكَ', 'Subhanaka Allahumma wa bihamdika, wa tabarakasmuka, wa ta\'ala jadduka, wa la ilaha ghayruk', 'Opening praise read in the first rakat only.'),
        ('Ta\'awwudh & Tasmiyah', 'أَعُوذُ بِٱللَّٰهِ مِنَ ٱلشَّيْطَانِ ٱلرَّجِيمِ • بِسْمِ ٱللَّٰهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ', 'A\'udhu billahi minash-shaytanir-rajim • Bismillahir-Rahmanir-Rahim', 'Read before Al-Fatihah.'),
        ('Al-Fatihah + Surah', 'ٱلْحَمْدُ لِلَّٰهِ رَبِّ ٱلْعَالَمِينَ ... آمِين', 'Al-Fatihah (1:1–7) + any short Surah (e.g., Al-Ikhlas)', 'Required in first 2 rakats of Farz and all rakats of Sunnah/Nafl/Witr.'),
      ],
    ),
    (
      'Posture 3 — Ruku (Bowing) & Rising (Qaumah)',
      'Matches Panel 3 in the illustration above: Bow with back straight and hands firmly gripping knees, pause calmly, then rise straight up before Sujood.',
      [
        ('In Ruku (3×)', 'سُبْحَانَ رَبِّيَ ٱلْعَظِيمِ', 'Subhana Rabbiyal-Azim (3×)', 'Glory be to my Lord, the Most Great.'),
        ('Rising (Qaumah)', 'سَمِعَ ٱللَّٰهُ لِمَنْ حَمِدَهُ • رَبَّنَا وَلَكَ ٱلْحَمْدُ', 'Imam/Alone: Sami\' Allahu liman hamidah • Everyone: Rabbana wa lakal-hamd', 'In Jamaat, follower says "Rabbana wa lakal-hamd" quietly.'),
      ],
    ),
    (
      'Posture 4 — Sujood (Prostration — 2× per Rakat)',
      'Matches Panel 4 in the illustration above: Place forehead, nose, both palms, both knees & toes firmly on the ground (elbows lifted off floor).',
      [
        ('In Sujood (3×)', 'سُبْحَانَ رَبِّيَ ٱلْأَعْلَىٰ', 'Subhana Rabbiyal-A\'la (3×)', 'Glory be to my Lord, the Most High.'),
      ],
    ),
    (
      'Posture 5 — Jalsah & Qa\'dah (Sitting Posture)',
      'Matches Panel 5 in the illustration above: Sit calmly between both Sujoods, and sit in Tashahhud after every 2 rakats and in the final sitting.',
      [
        ('Between 2 Sujoods', 'رَبِّ ٱغْفِرْ لِي', 'Rabbighfir li (2×)', 'O my Lord, forgive me.'),
        ('Tashahhud (At-Tahiyyat)', 'ٱلتَّحِيَّاتُ لِلَّٰهِ وَٱلصَّلَوَاتُ وَٱلطَّيِّبَاتُ ٱلسَّلَامُ عَلَيْكَ أَيُّهَا ٱلنَّبِيُّ وَرَحْمَةُ ٱللَّٰهِ وَبَرَكَاتُهُ ٱلسَّلَامُ عَلَيْنَا وَعَلَىٰ عِبَادِ ٱللَّٰهِ ٱلصَّالِحِينَ أَشْهَدُ أَنْ لَا إِلَٰهَ إِلَّا ٱللَّٰهُ وَأَشْهَدُ أَنَّ مُحَمَّدًا عَبْدُهُ وَرَسُولُهُ', 'At-tahiyyatu lillahi was-salawatu wat-tayyibat...', 'Raise index finger at "Ash-hadu an la ilaha illallah".'),
        ('Durood-e-Ibrahim (Final)', 'ٱللَّٰهُمَّ صَلِّ عَلَىٰ مُحَمَّدٍ وَعَلَىٰ آلِ مُحَمَّدٍ كَمَا صَلَّيْتَ عَلَىٰ إِبْرَاهِيمَ وَعَلَىٰ آلِ إِبْرَاهِيمَ إِنَّكَ حَمِيدٌ مَجِيدٌ', 'Allahumma salli ala Muhammadin... Allahumma baarik ala Muhammadin...', 'Complete both parts of Durood-e-Ibrahim in final sitting.'),
        ('Rabbana Atina (Before Salam)', 'رَبَّنَا آتِنَا فِي ٱلدُّنْيَا حَسَنَةً وَفِي ٱلْآخِرَةِ حَسَنَةً وَقِنَا عَذَابَ ٱلنَّارِ', 'Rabbana atina fid-dunya hasanatanw-wa fil-akhirati hasanatanw-wa qina azaban-naar', 'Quran 2:201 — recited before finishing Salah.'),
      ],
    ),
    (
      'Posture 6 — Salam (Concluding the Prayer)',
      'Matches Panel 6 in the illustration above: Turn your face gently toward your right shoulder, then toward your left shoulder, ending the prayer.',
      [
        ('Right & Left', 'ٱلسَّلَامُ عَلَيْكُمْ وَرَحْمَةُ ٱللَّٰهِ', 'As-salamu alaykum wa rahmatullah', 'Peace and mercy of Allah be upon you.'),
      ],
    ),
  ];

  // FULL MUEZZIN GUIDE: Calling ADHAN & Calling IQAMAH word-for-word!
  static const _adhanLines = [
    ('4×', 'ٱللَّٰهُ أَكْبَرُ', 'Allahu Akbar', 'Allah is the Greatest'),
    ('2×', 'أَشْهَدُ أَنْ لَا إِلَٰهَ إِلَّا ٱللَّٰهُ', 'Ash-hadu an la ilaha illallah', 'I bear witness there is no deity worthy of worship except Allah'),
    ('2×', 'أَشْهَدُ أَنَّ مُحَمَّدًا رَسُولُ ٱللَّٰهِ', 'Ash-hadu anna Muhammadar-Rasulullah', 'I bear witness Muhammad ﷺ is the Messenger of Allah'),
    ('2×', 'حَيَّ عَلَىٰ ٱلصَّلَاةِ', 'Hayya alas-salah (turn head right)', 'Come to prayer'),
    ('2×', 'حَيَّ عَلَىٰ ٱلْفَلَاحِ', 'Hayya alal-falah (turn head left)', 'Come to success'),
    ('2× (Fajr only)', 'ٱلصَّلَاةُ خَيْرٌ مِنَ ٱلنَّوْمِ', 'As-salatu khayrum minan-nawm', 'Prayer is better than sleep (add ONLY in Fajr Adhan)'),
    ('2×', 'ٱللَّٰهُ أَكْبَرُ', 'Allahu Akbar', 'Allah is the Greatest'),
    ('1×', 'لَا إِلَٰهَ إِلَّا ٱللَّٰهُ', 'La ilaha illallah', 'There is no deity worthy of worship except Allah'),
  ];

  static const _essentialDuas = [
    ('Durood Reminder (Sunan an-Nasa\'i 1297)', 'ٱللَّٰهُمَّ صَلِّ عَلَىٰ سَيِّدِنَا مُحَمَّدٍ وَعَلَىٰ آلِ سَيِّدِنَا مُحَمَّدٍ وَبَارِكْ وَسَلِّمْ', 'Allahumma salli ala sayyidina Muhammadin wa ala ali sayyidina Muhammadin wa barik wa sallim', 'Whoever sends one Durood upon me, Allah blesses him ten times, forgives ten sins, and raises him ten stages.'),
    ('Sehri / Fasting Intention (in heart)', 'وَبِصَوْمِ غَدٍ نَّوَيْتُ مِنْ شَهْرِ رَمَضَانَ', 'Wa bisawmi ghadin nawaytu min shahri Ramadan', 'I intend to keep tomorrow\'s fast in the month of Ramadan.'),
    ('Iftar / Breaking Fast Dua', 'ٱللَّٰهُمَّ لَكَ صُمْتُ وَبِكَ آمَنْتُ وَعَلَيْكَ تَوَكَّلْتُ وَعَلَىٰ رِزْقِكَ أَفْطَرْتُ', 'Allahumma laka sumtu wa bika aamantu wa alayka tawakkaltu wa alaa rizqika aftartu', 'O Allah! I fasted for You, believe in You, trust in You, and break my fast with Your sustenance.'),
    ('After Namaz (Individual & Group)', 'أَسْتَغْفِرُ ٱللَّٰهَ (3×) • ٱللَّٰهُمَّ أَنْتَ ٱلسَّلَامُ وَمِنْكَ ٱلسَّلَامُ تَبَارَكْتَ يَا ذَا ٱلْجَلَالِ وَٱلْإِكْرَامِ', 'Astaghfirullah (3×) • Allahumma Antas-Salam wa minkas-salam, tabarakta ya Dhal-Jalali wal-Ikram', 'Followed by Ayat al-Kursi + 33× SubhanAllah, 33× Alhamdulillah, 34× Allahu Akbar.'),
  ];

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Wudu, Namaz & Muezzin'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Wudu & Rakat'),
              Tab(text: '6 Postures'),
              Tab(text: 'Muezzin & Jamaat'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // TAB 1: WUDU + COLOR-CODED RAKAT CHART (ZERO ASTERISKS!)
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Image.asset('assets/images/namaz_mat.jpg', height: 145, width: double.infinity, fit: BoxFit.cover),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () => launchUrl(
                    Uri.parse('https://www.youtube.com/results?search_query=complete+step+by+step+wudu+and+salah+demonstration+video'),
                    mode: LaunchMode.externalApplication,
                  ),
                  icon: const Icon(Icons.ondemand_video_rounded, color: SalahColors.champagneGold),
                  label: const Text('Watch Real Human Wudu & Namaz Video Guide'),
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
                const SizedBox(height: 18),
                const SectionHeader(title: 'Color-Coded Table of Prayer Rakats'),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: const [
                    _LegendChip(color: Color(0xFFD92D20), label: 'Farz'),
                    _LegendChip(color: Color(0xFF16A34A), label: "Sunnat Mu'akkadah"),
                    _LegendChip(color: Color(0xFFD97706), label: "Sunnat Ghayr Mu'akkadah"),
                    _LegendChip(color: Color(0xFF2563EB), label: 'Waajib / Witr'),
                    _LegendChip(color: Color(0xFF6B7280), label: 'Nafl'),
                  ],
                ),
                const SizedBox(height: 8),
                Card(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      columnSpacing: 14,
                      columns: const [
                        DataColumn(label: Text('Prayer', style: TextStyle(fontWeight: FontWeight.w800))),
                        DataColumn(label: Text('Sunnat')),
                        DataColumn(label: Text('Farz')),
                        DataColumn(label: Text('Sunnat')),
                        DataColumn(label: Text('Nafl')),
                        DataColumn(label: Text('Witr')),
                        DataColumn(label: Text('Nafl')),
                        DataColumn(label: Text('Total', style: TextStyle(fontWeight: FontWeight.w800))),
                      ],
                      rows: _rakatRows.map((r) => DataRow(cells: [
                            DataCell(Text(r.$1, style: const TextStyle(fontWeight: FontWeight.w800))),
                            DataCell(_rkCell(r.$2, r.$2 == '-' ? null : (r.$9 ? const Color(0xFFD97706) : const Color(0xFF16A34A)))),
                            DataCell(_rkCell(r.$3, const Color(0xFFD92D20))),
                            DataCell(_rkCell(r.$4, r.$4 == '-' ? null : const Color(0xFF16A34A))),
                            DataCell(_rkCell(r.$5, r.$5 == '-' ? null : const Color(0xFF6B7280))),
                            DataCell(_rkCell(r.$6, r.$6 == '-' ? null : const Color(0xFF2563EB))),
                            DataCell(_rkCell(r.$7, r.$7 == '-' ? null : const Color(0xFF6B7280))),
                            DataCell(Text(r.$8, style: const TextStyle(fontWeight: FontWeight.w900, color: SalahColors.royalEmerald))),
                          ])).toList(),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Tip: Amber (4) in Asr & Isha represents Sunnat Ghayr Mu\'akkadah (recommended, not emphasized like green Mu\'akkadah).',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),

            // TAB 2: 1-TO-1 MATCHED 6 POSTURES & ESSENTIAL DUAS
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const SectionHeader(title: '6 Postures of Salah (Matches Notes Below 1–6)'),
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
                              Text(p.$1, style: const TextStyle(fontWeight: FontWeight.w800, color: SalahColors.champagneGold, fontSize: 15)),
                              const SizedBox(height: 4),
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
                const SizedBox(height: 10),
                const SectionHeader(title: 'Essential Duas (Durood, Fasting & After Namaz)'),
                const SizedBox(height: 8),
                ..._essentialDuas.map((d) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(d.$1, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                              const SizedBox(height: 6),
                              ArabicText(d.$2, size: 20),
                              const SizedBox(height: 4),
                              Text(d.$3, style: const TextStyle(fontStyle: FontStyle.italic, fontSize: 12.5, color: SalahColors.champagneGold)),
                              const SizedBox(height: 4),
                              Text(d.$4, style: const TextStyle(fontSize: 13)),
                            ],
                          ),
                        ),
                      ),
                    )),
              ],
            ),

            // TAB 3: COMPLETE MUEZZIN, IMAM & JAMAAT STEP-BY-STEP GUIDE!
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
                      Text('HOW TO BE A MUEZZIN & LEAD JAMAAT',
                          style: TextStyle(color: SalahColors.champagneGold, fontSize: 11.5, fontWeight: FontWeight.w800, letterSpacing: 1.2)),
                      SizedBox(height: 6),
                      Text(
                        'Complete role-by-role guide: (1) Calling Adhan before prayer, (2) Calling Iqamah right before starting Jamaat, (3) How the Imam stands & leads, and (4) How everyone follows behind the Imam.',
                        style: TextStyle(color: Colors.white, fontSize: 13, height: 1.45),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                const SectionHeader(title: 'Role 1 — Muezzin Calling the ADHAN (Before Prayer)'),
                const SizedBox(height: 6),
                const Text(
                  'Preparation: Perform Wudu, stand facing Qibla, place index fingers gently near ears, and recite loudly, slowly & clearly:',
                  style: TextStyle(fontSize: 12.5),
                ),
                const SizedBox(height: 8),
                ..._adhanLines.map((line) => Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(color: SalahColors.royalEmerald, borderRadius: BorderRadius.circular(99)),
                                  child: Text(line.$1, style: const TextStyle(color: SalahColors.softGold, fontWeight: FontWeight.w800, fontSize: 11)),
                                ),
                                const SizedBox(width: 8),
                                Expanded(child: Text(line.$4, style: Theme.of(context).textTheme.bodySmall)),
                              ],
                            ),
                            const SizedBox(height: 6),
                            ArabicText(line.$2, size: 22),
                            Text(line.$3, style: const TextStyle(fontStyle: FontStyle.italic, color: SalahColors.champagneGold, fontSize: 12.5)),
                          ],
                        ),
                      ),
                    )),

                const SizedBox(height: 14),
                const SectionHeader(title: 'Role 2 — Calling IQAMAH (Right Before Standing)'),
                const SizedBox(height: 8),
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Who says Iqamah? The Muezzin (or one person in the group) stands behind the Imam facing Qibla and calls Iqamah quicker than Adhan. Right after "Hayya alal-falah", add:',
                          style: TextStyle(fontSize: 13, height: 1.5),
                        ),
                        SizedBox(height: 8),
                        ArabicText('قَدْ قَامَتِ ٱلصَّلَاةُ • قَدْ قَامَتِ ٱلصَّلَاةُ', size: 24, textAlign: TextAlign.center, color: SalahColors.champagneGold),
                        SizedBox(height: 4),
                        Text('Qad qamatis-salah (2×) — "Indeed, the prayer is now established!"',
                            textAlign: TextAlign.center, style: TextStyle(fontStyle: FontStyle.italic, fontWeight: FontWeight.w600, fontSize: 13)),
                        SizedBox(height: 6),
                        Text('Then finish with: "Allahu Akbar (2×)" → "La ilaha illallah (1×)". Everyone now stands straight shoulder-to-shoulder.',
                            style: TextStyle(fontSize: 12.5, height: 1.45)),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),
                const SectionHeader(title: 'Role 3 — Leading as Imam (Step-by-Step)'),
                const SizedBox(height: 8),
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(14),
                    child: Text(
                      '1. Choose the Imam: The person with the best Quran recitation & knowledge of Salah rules stands in front.\n'
                      '2. Straighten the Rows: Turn briefly and remind everyone: "Sawwu sufufakum" (Straighten your rows, fill the gaps, shoulders & heels aligned).\n'
                      '3. Face Qibla & Start: Say "Allahu Akbar" ALOUD to begin Takbir-e-Tahrima. Followers then say their own Takbir quietly and stand behind you.\n'
                      '4. Aloud vs Silent Recitation:\n'
                      '   • ALOUD (first 2 rakats): Fajr, Maghrib, Isha, Jumuah & Eid.\n'
                      '   • SILENT (all rakats): Dhuhr & Asr (and remaining rakats of Maghrib/Isha).\n'
                      '5. Transitions Aloud: Say "Allahu Akbar" aloud before every Ruku, Sujood, sitting & standing. Rising from Ruku say "Sami\' Allahu liman hamidah" aloud.\n'
                      '6. End Prayer: Turn head right & left saying "As-salamu alaykum wa rahmatullah" aloud. Turn slightly afterward to lead/invite personal Dua.',
                      style: TextStyle(fontSize: 13.5, height: 1.65),
                    ),
                  ),
                ),

                const SizedBox(height: 16),
                const SectionHeader(title: 'Role 4 — Following Behind the Imam (Muqtadi)'),
                const SizedBox(height: 8),
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(14),
                    child: Text(
                      '• Make intention in your heart to follow the Imam behind you.\n'
                      '• Do NOT move BEFORE the Imam in Ruku, Sujood, rising, or Salam.\n'
                      '• When Imam rises saying "Sami\' Allahu liman hamidah", reply quietly: "Rabbana wa lakal-hamd".\n'
                      '• In Hanafi Jamaat, listen silently while the Imam recites Al-Fatihah & Surah; say "Ameen" quietly after Al-Fatihah.\n'
                      '• Joining Late (Masbooq): Join right away with "Allahu Akbar" in whatever posture the Imam is in. If you caught the Imam in Ruku, that rakat counts! After Imam finishes both Salams, do NOT say Salam — stand up and complete your missed rakats.',
                      style: TextStyle(fontSize: 13.5, height: 1.65),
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

  static Widget _rkCell(String val, Color? bg) {
    if (bg == null) return Text(val);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: bg.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(7),
        border: Border.all(color: bg.withValues(alpha: 0.65)),
      ),
      child: Text(val, style: TextStyle(fontWeight: FontWeight.w800, color: bg)),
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
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(99), border: Border.all(color: color)),
      child: Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 11.5)),
    );
  }
}
