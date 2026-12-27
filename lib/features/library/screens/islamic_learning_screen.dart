import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/audio_controller.dart';
import '../../../core/theme/salah_colors.dart';
import '../../../shared/widgets/luxury_components.dart';

/// Complete Illustrated Wudu & Full 5-Time Namaz Tutorial (NO Kids Mode button!)
/// Includes exact Wudu wash counts, Color-Coded Rakat Chart, Audio Walkthrough,
/// Adhan/Iqamah & Group (Jamaat) Prayer Guide, Durood-e-Ibrahim, Durood Reminders,
/// Rabbana Atina, Sehri/Iftar Duas, and Duas After Namaz (Individual & Group)!
class IslamicLearningScreen extends ConsumerWidget {
  const IslamicLearningScreen({super.key});

  static const _wuduCounts = [
    ('1. Intention & Bismillah', 'In heart + say Bismillah', '1×'),
    ('2. Wash Both Hands (to wrists)', 'Include between fingers', '3×'),
    ('3. Rinse Mouth (Madmadah)', 'Swish thoroughly & spit', '3×'),
    ('4. Cleanse Nose (Istinshaq)', 'Gently sniff in & blow out', '3×'),
    ('5. Wash Entire Face', 'Hairline to chin, ear to ear', '3×'),
    ('6. Wash Arms (to elbows)', 'Right arm 3×, then Left arm 3×', '3× each'),
    ('7. Wipe Head & Ears (Masah)', 'Wet hands front-to-back & ears', '1×'),
    ('8. Wash Feet (to ankles)', 'Right foot 3×, then Left foot 3×', '3× each'),
  ];

  // Exact Color-Coded Table matching user reference image!
  static const _rakatRows = [
    ('Fajr', '2', '2', '-', '-', '-', '-', '4'),
    ('Zohr', '4', '4', '2', '2', '-', '-', '12'),
    ('Asr', '4*', '4', '-', '-', '-', '-', '8'),
    ('Maghrib', '-', '3', '2', '2', '-', '-', '7'),
    ('Isha', '4*', '4', '2', '2', '3', '2', '17'),
    ('Jumuah', '4', '2', '4+2', '2', '-', '-', '14'),
  ];

  static const _namazSteps = [
    ('1. Takbir-e-Tahrima', 'ٱللَّٰهُ أَكْبَرُ', 'Allahu Akbar', 'Raise hands to ears (men) / shoulders (women), then fold hands.'),
    ('2. Thana (Opening Praise)', 'سُبْحَانَكَ ٱللَّٰهُمَّ وَبِحَمْدِكَ وَتَبَارَكَ ٱسْمُكَ وَتَعَالَىٰ جَدُّكَ وَلَا إِلَٰهَ غَيْرُكَ', 'Subhanaka Allahumma wa bihamdika, wa tabarakasmuka, wa ta\'ala jadduka, wa la ilaha ghayruk', 'Read quietly in the first rakat only.'),
    ('3. Ta\'awwudh & Tasmiyah', 'أَعُوذُ بِٱللَّٰهِ مِنَ ٱلشَّيْطَانِ ٱلرَّجِيمِ • بِسْمِ ٱللَّٰهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ', 'A\'udhu billahi minash-shaytanir-rajim • Bismillahir-Rahmanir-Rahim', 'Read quietly before Al-Fatihah.'),
    ('4. Surah Al-Fatihah + Surah', 'ٱلْحَمْدُ لِلَّٰهِ رَبِّ ٱلْعَالَمِينَ ... آمِين', 'Al-Fatihah (1:1–7) + any short Surah (e.g., Al-Ikhlas)', 'Required in first 2 rakats of Fard and all rakats of Sunnah/Nafl/Witr.'),
    ('5. Ruku (Bowing — 3×)', 'سُبْحَانَ رَبِّيَ ٱلْعَظِيمِ', 'Subhana Rabbiyal-Azim (3×)', 'Back straight, hands firmly on knees.'),
    ('6. Qaumah (Standing)', 'سَمِعَ ٱللَّٰهُ لِمَنْ حَمِدَهُ • رَبَّنَا وَلَكَ ٱلْحَمْدُ', 'Imam/Alone: Sami\' Allahu liman hamidah • Everyone: Rabbana wa lakal-hamd', 'In Jamaat, follower says "Rabbana wa lakal-hamd".'),
    ('7. Sujood (Prostration — 3×)', 'سُبْحَانَ رَبِّيَ ٱلْأَعْلَىٰ', 'Subhana Rabbiyal-A\'la (3×)', 'Forehead, nose, palms, knees & toes touching ground (2× per rakat).'),
    ('8. Jalsah (Between Sujoods)', 'رَبِّ ٱغْفِرْ لِي', 'Rabbighfir li (2×)', 'Pause calmly between both prostrations.'),
    ('9. Tashahhud (At-Tahiyyat)', 'ٱلتَّحِيَّاتُ لِلَّٰهِ وَٱلصَّلَوَاتُ وَٱلطَّيِّبَاتُ ٱلسَّلَامُ عَلَيْكَ أَيُّهَا ٱلنَّبِيُّ وَرَحْمَةُ ٱللَّٰهِ وَبَرَكَاتُهُ ٱلسَّلَامُ عَلَيْنَا وَعَلَىٰ عِبَادِ ٱللَّٰهِ ٱلصَّالِحِينَ أَشْهَدُ أَنْ لَا إِلَٰهَ إِلَّا ٱللَّٰهُ وَأَشْهَدُ أَنَّ مُحَمَّدًا عَبْدُهُ وَرَسُولُهُ', 'At-tahiyyatu lillahi was-salawatu wat-tayyibat...', 'Raise index finger softly at "Ash-hadu an la ilaha illallah".'),
    ('10. Durood-e-Ibrahim', 'ٱللَّٰهُمَّ صَلِّ عَلَىٰ مُحَمَّدٍ وَعَلَىٰ آلِ مُحَمَّدٍ كَمَا صَلَّيْتَ عَلَىٰ إِبْرَاهِيمَ وَعَلَىٰ آلِ إِبْرَاهِيمَ إِنَّكَ حَمِيدٌ مَجِيدٌ ۝ ٱللَّٰهُمَّ بَارِكْ عَلَىٰ مُحَمَّدٍ وَعَلَىٰ آلِ مُحَمَّدٍ كَمَا بَارَكْتَ عَلَىٰ إِبْرَاهِيمَ وَعَلَىٰ آلِ إِبْرَاهِيمَ إِنَّكَ حَمِيدٌ مَجِيدٌ', 'Allahumma salli ala Muhammadinw wa ala aali Muhammad; kamaa sallayta ala Ibraheema wa ala aali Ibraheem, innaka Hameedun Majeed. Allahumma baarik ala Muhammadinw wa ala aali Muhammad; kamaa baarakta ala Ibraheema wa ala aali Ibraheem, innaka Hameedun Majeed.', 'Recited in final sitting of every prayer.'),
    ('11. Rabbana Atina (Before Salam)', 'رَبَّنَا آتِنَا فِي ٱلدُّنْيَا حَسَنَةً وَفِي ٱلْآخِرَةِ حَسَنَةً وَقِنَا عَذَابَ ٱلنَّارِ', 'Rabbana atina fid-dunya hasanatanw-wa fil-akhirati hasanatanw-wa qina azaban-naar', 'Quran 2:201 — Our Lord! Give us good in this world and the Hereafter, and save us from the Fire.'),
    ('12. Salam (Conclude)', 'ٱلسَّلَامُ عَلَيْكُمْ وَرَحْمَةُ ٱللَّٰهِ', 'As-salamu alaykum wa rahmatullah', 'Turn head right then left to complete Salah.'),
  ];

  static const _essentialDuas = [
    ('Durood Reminder (Sunan an-Nasa\'i 1297)', 'ٱللَّٰهُمَّ صَلِّ عَلَىٰ سَيِّدِنَا مُحَمَّدٍ وَعَلَىٰ آلِ سَيِّدِنَا مُحَمَّدٍ وَبَارِكْ وَسَلِّمْ', 'Allahumma salli ala sayyidina Muhammadin wa ala ali sayyidina Muhammadin wa barik wa sallim', 'Whoever sends one Durood upon me, Allah blesses him ten times, forgives ten sins, and raises him ten stages.'),
    ('Sehri / Fasting Intention (in heart)', 'وَبِصَوْمِ غَدٍ نَّوَيْتُ مِنْ شَهْرِ رَمَضَانَ', 'Wa bisawmi ghadin nawaytu min shahri Ramadan', 'I intend to keep tomorrow\'s fast in the month of Ramadan.'),
    ('Iftar / Breaking Fast Dua', 'ٱللَّٰهُمَّ لَكَ صُمْتُ وَبِكَ آمَنْتُ وَعَلَيْكَ تَوَكَّلْتُ وَعَلَىٰ رِزْقِكَ أَفْطَرْتُ', 'Allahumma laka sumtu wa bika aamantu wa alayka tawakkaltu wa alaa rizqika aftartu', 'O Allah! I fasted for You, believe in You, trust in You, and break my fast with Your sustenance.'),
    ('After Namaz (Individual & Group)', 'أَسْتَغْفِرُ ٱللَّٰهَ (3×) • ٱللَّٰهُمَّ أَنْتَ ٱلسَّلَامُ وَمِنْكَ ٱلسَّلَامُ تَبَارَكْتَ يَا ذَا ٱلْجَلَالِ وَٱلْإِكْرَامِ', 'Astaghfirullah (3×) • Allahumma Antas-Salam wa minkas-salam, tabarakta ya Dhal-Jalali wal-Ikram', 'Followed by Ayat al-Kursi + 33× SubhanAllah, 33× Alhamdulillah, 34× Allahu Akbar.'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final audioCtrl = ref.read(audioControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Complete Wudu & Namaz Guide')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Image.asset('assets/images/namaz_mat.jpg', height: 150, width: double.infinity, fit: BoxFit.cover),
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: () => audioCtrl.play(
              url: 'raw://namaz_walkthrough',
              title: 'Full Wudu & Namaz Audio Guide',
              subtitle: 'Step-by-step narrated lesson',
            ),
            icon: const Icon(Icons.play_circle_fill_rounded),
            label: const Text('PLAY FULL WUDU-TO-SALAM AUDIO GUIDE'),
          ),
          const SizedBox(height: 16),

          // Wudu Infographic + Exact Wash Counts
          const SectionHeader(title: 'Step-by-Step Wudu (With Exact Counts)'),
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

          // COLOR-CODED RAKAT CHART (matching user's reference table!)
          const SectionHeader(title: 'Color-Coded Table of Prayer Rakats'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: const [
              _LegendChip(color: Color(0xFFD92D20), label: 'Farz'),
              _LegendChip(color: Color(0xFF16A34A), label: 'Sunnat Mu\'akkadah'),
              _LegendChip(color: Color(0xFF2563EB), label: 'Waajib / Witr'),
            ],
          ),
          const SizedBox(height: 8),
          Card(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columnSpacing: 16,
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
                      DataCell(_rkCell(r.$2, r.$2.endsWith('*') ? null : const Color(0xFF16A34A))),
                      DataCell(_rkCell(r.$3, const Color(0xFFD92D20))),
                      DataCell(_rkCell(r.$4, r.$4 == '-' ? null : const Color(0xFF16A34A))),
                      DataCell(Text(r.$5)),
                      DataCell(_rkCell(r.$6, r.$6 == '-' ? null : const Color(0xFF2563EB))),
                      DataCell(Text(r.$7)),
                      DataCell(Text(r.$8, style: const TextStyle(fontWeight: FontWeight.w900, color: SalahColors.royalEmerald))),
                    ])).toList(),
              ),
            ),
          ),
          const SizedBox(height: 18),

          // Adhan, Iqamah & Praying in Group (Jamaat)
          const SectionHeader(title: 'Praying in Group (Jamaat) & Starting with Iqamah'),
          const SizedBox(height: 8),
          const Card(
            child: Padding(
              padding: EdgeInsets.all(14),
              child: Text(
                '• Before Group Prayer: The Muezzin calls Adhan, then Iqamah immediately before standing ("Qad qamatis-salah" 2×).\n'
                '• Straight Rows: Stand shoulder-to-shoulder, feet aligned with Imam in front.\n'
                '• Following the Imam: Do NOT precede the Imam in Ruku, Sujood, or Salam. Listen silently when Imam recites aloud (Fajr, Maghrib, Isha); say "Ameen" after Al-Fatihah.\n'
                '• Rising from Ruku: Imam says "Sami\' Allahu liman hamidah"; followers reply "Rabbana wa lakal-hamd".\n'
                '• Joining Late (Masbooq): Join immediately saying Allahu Akbar; after Imam finishes Salam, stand up and complete missed rakats.',
                style: TextStyle(height: 1.6, fontSize: 13.5),
              ),
            ),
          ),
          const SizedBox(height: 18),

          const SectionHeader(title: 'Illustrated 6 Postures of Salah (Namaz)'),
          const SizedBox(height: 8),
          ClipRRect(borderRadius: BorderRadius.circular(18), child: Image.asset('assets/images/salah_postures.jpg', fit: BoxFit.contain)),
          const SizedBox(height: 18),

          const SectionHeader(title: 'What to Read in Every Step (All 5 Prayers)'),
          const SizedBox(height: 8),
          ..._namazSteps.map((r) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(r.$1, style: const TextStyle(fontWeight: FontWeight.w800, color: SalahColors.champagneGold, fontSize: 14.5)),
                        const SizedBox(height: 6),
                        ArabicText(r.$2, size: 21),
                        const SizedBox(height: 4),
                        Text(r.$3, style: const TextStyle(fontStyle: FontStyle.italic, fontSize: 12.5)),
                        const SizedBox(height: 4),
                        Text(r.$4, style: Theme.of(context).textTheme.bodySmall),
                      ],
                    ),
                  ),
                ),
              )),
          const SizedBox(height: 16),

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
                        ArabicText(d.$2, size: 21),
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
    );
  }

  static Widget _rkCell(String val, Color? bg) {
    if (bg == null) return Text(val);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: bg.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(6), border: Border.all(color: bg.withValues(alpha: 0.5))),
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
