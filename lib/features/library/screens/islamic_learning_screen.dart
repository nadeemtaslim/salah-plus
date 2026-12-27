import 'package:flutter/material.dart';
import '../../../core/theme/salah_colors.dart';
import '../../../shared/widgets/luxury_components.dart';

/// Illustrated Step-by-Step Wudu & 5-Time Namaz Guide showing EXACT Arabic + Transliteration
/// + Meaning to read in EVERY posture of prayer!
class IslamicLearningScreen extends StatefulWidget {
  const IslamicLearningScreen({super.key});

  @override
  State<IslamicLearningScreen> createState() => _IslamicLearningScreenState();
}

class _IslamicLearningScreenState extends State<IslamicLearningScreen> {
  bool _kidsMode = false;

  static const _namazRecitations = [
    ('1. Takbir-e-Tahrima (Opening)', 'ٱللَّٰهُ أَكْبَرُ', 'Allahu Akbar', 'Allah is the Greatest. (Raise hands to ears/shoulders, then fold.)'),
    ('2. Thana (Opening Praise)', 'سُبْحَانَكَ ٱللَّٰهُمَّ وَبِحَمْدِكَ وَتَبَارَكَ ٱسْمُكَ وَتَعَالَىٰ جَدُّكَ وَلَا إِلَٰهَ غَيْرُكَ', 'Subhanaka Allahumma wa bihamdika, wa tabarakasmuka, wa ta\'ala jadduka, wa la ilaha ghayruk', 'Glory be to You O Allah and praise be to You; blessed is Your Name, exalted is Your Majesty, and there is none worthy of worship besides You.'),
    ('3. Ta\'awwudh & Tasmiyah', 'أَعُوذُ بِٱللَّٰهِ مِنَ ٱلشَّيْطَانِ ٱلرَّجِيمِ • بِسْمِ ٱللَّٰهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ', 'A\'udhu billahi minash-shaytanir-rajim • Bismillahir-Rahmanir-Rahim', 'Before reciting Surah Al-Fatihah (in 1st rakat recite both; in later rakats Bismillah).'),
    ('4. Surah Al-Fatihah + Any Surah', 'ٱلْحَمْدُ لِلَّٰهِ رَبِّ ٱلْعَالَمِينَ ... آمِين', 'Al-Fatihah (Quran 1:1–7) + e.g. Surah Al-Ikhlas in first 2 Fard rakats', 'Recited in every rakat of all 5 prayers (Fajr, Dhuhr, Asr, Maghrib, Isha).'),
    ('5. Ruku (Bowing — 3×)', 'سُبْحَانَ رَبِّيَ ٱلْعَظِيمِ', 'Subhana Rabbiyal-Azim', 'Glory be to my Lord, the Almighty.'),
    ('6. Qaumah (Rising from Ruku)', 'سَمِعَ ٱللَّٰهُ لِمَنْ حَمِدَهُ • رَبَّنَا وَلَكَ ٱلْحَمْدُ', 'Sami\' Allahu liman hamidah • Rabbana wa lakal-hamd', 'Allah hears the one who praises Him • Our Lord, to You belongs all praise.'),
    ('7. Sujood (Prostration — 3×)', 'سُبْحَانَ رَبِّيَ ٱلْأَعْلَىٰ', 'Subhana Rabbiyal-A\'la', 'Glory be to my Lord, the Most High. (Two prostrations per rakat.)'),
    ('8. Jalsah (Sitting Between Sujoods)', 'رَبِّ ٱغْفِرْ لِي', 'Rabbighfir li (×2)', 'My Lord, forgive me.'),
    ('9. Tashahhud (At-Tahiyyat)', 'ٱلتَّحِيَّاتُ لِلَّٰهِ وَٱلصَّلَوَاتُ وَٱلطَّيِّبَاتُ ٱلسَّلَامُ عَلَيْكَ أَيُّهَا ٱلنَّبِيُّ وَرَحْمَةُ ٱللَّٰهِ وَبَرَكَاتُهُ ٱلسَّلَامُ عَلَيْنَا وَعَلَىٰ عِبَادِ ٱللَّٰهِ ٱلصَّالِحِينَ أَشْهَدُ أَنْ لَا إِلَٰهَ إِلَّا ٱللَّٰهُ وَأَشْهَدُ أَنَّ مُحَمَّدًا عَبْدُهُ وَرَسُولُهُ', 'At-tahiyyatu lillahi was-salawatu wat-tayyibat...', 'Read in sitting after every 2nd rakat and in final sitting.'),
    ('10. Durood Ibrahim (Final Sitting)', 'ٱللَّٰهُمَّ صَلِّ عَلَىٰ مُحَمَّدٍ وَعَلَىٰ آلِ مُحَمَّدٍ كَمَا صَلَّيْتَ عَلَىٰ إِبْرَاهِيمَ وَعَلَىٰ آلِ إِبْرَاهِيمَ إِنَّكَ حَمِيدٌ مَجِيدٌ', 'Allahumma salli ala Muhammad wa ala aali Muhammad...', 'Continue with "wa barik ala Muhammad..." as taught in Sahih al-Bukhari 3370.'),
    ('11. Dua Before Salam', 'ٱللَّٰهُمَّ إِنِّي ظَلَمْتُ نَفْسِي ظُلْمًا كَثِيرًا ...', 'Allahumma inni zalamtu nafsi zulman kathira (or Rabbana atina fid-dunya hasanatan...)', 'Any authentic prophetic/Quranic dua before concluding.'),
    ('12. Salam (Turn Right then Left)', 'ٱلسَّلَامُ عَلَيْكُمْ وَرَحْمَةُ ٱللَّٰهِ', 'As-salamu alaykum wa rahmatullah', 'Peace and mercy of Allah be upon you. (Concludes the prayer!)'),
  ];

  static const _rakahChart = [
    ('Fajr', '2 Sunnah', '2 Fard', '—', '—'),
    ('Dhuhr', '4 Sunnah', '4 Fard', '2 Sunnah', '2 Nafl'),
    ('Asr', '4 Sunnah (opt)', '4 Fard', '—', '—'),
    ('Maghrib', '—', '3 Fard', '2 Sunnah', '2 Nafl'),
    ('Isha', '4 Sunnah (opt)', '4 Fard', '2 Sunnah + 3 Witr', '2 Nafl'),
    ('Jummah', '4 Sunnah', '2 Fard (Cong.)', '4 Sunnah', '2 Nafl'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_kidsMode ? "Children's Corner" : 'Illustrated Wudu & Namaz'),
        actions: [
          FilterChip(
            label: Text(_kidsMode ? 'Kids ON' : 'Kids Mode', style: const TextStyle(fontSize: 11)),
            selected: _kidsMode,
            onSelected: (v) => setState(() => _kidsMode = v),
          ),
          const SizedBox(width: 10),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Image.asset('assets/images/namaz_mat.jpg', height: 150, width: double.infinity, fit: BoxFit.cover),
          ),
          const SizedBox(height: 16),
          const SectionHeader(title: 'Illustrated 8 Steps of Wudu'),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: Image.asset('assets/images/wudu_steps.jpg', fit: BoxFit.contain),
          ),
          const SizedBox(height: 18),
          const SectionHeader(title: 'Illustrated 6 Postures of Salah (Namaz)'),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: Image.asset('assets/images/salah_postures.jpg', fit: BoxFit.contain),
          ),
          const SizedBox(height: 18),
          const SectionHeader(title: 'What to Read in Every Step (All 5 Prayers)'),
          const SizedBox(height: 8),
          ..._namazRecitations.map((r) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(r.$1, style: TextStyle(fontWeight: FontWeight.w800, color: SalahColors.champagneGold, fontSize: _kidsMode ? 16.5 : 14.5)),
                        const SizedBox(height: 6),
                        ArabicText(r.$2, size: _kidsMode ? 24 : 21),
                        const SizedBox(height: 4),
                        Text(r.$3, style: TextStyle(fontStyle: FontStyle.italic, fontSize: _kidsMode ? 14 : 12.5)),
                        const SizedBox(height: 4),
                        Text(r.$4, style: Theme.of(context).textTheme.bodySmall),
                      ],
                    ),
                  ),
                ),
              )),
          const SizedBox(height: 14),
          const SectionHeader(title: "Daily 5-Time Rak'ah Chart"),
          const SizedBox(height: 8),
          Card(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columns: const [
                  DataColumn(label: Text('Prayer')),
                  DataColumn(label: Text('Before')),
                  DataColumn(label: Text('Fard')),
                  DataColumn(label: Text('After')),
                  DataColumn(label: Text('Nafl')),
                ],
                rows: _rakahChart
                    .map((r) => DataRow(cells: [
                          DataCell(Text(r.$1, style: const TextStyle(fontWeight: FontWeight.w700))),
                          DataCell(Text(r.$2)),
                          DataCell(Text(r.$3, style: const TextStyle(fontWeight: FontWeight.w700))),
                          DataCell(Text(r.$4)),
                          DataCell(Text(r.$5)),
                        ]))
                    .toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
