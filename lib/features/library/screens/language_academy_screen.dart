import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/audio_controller.dart';
import '../../../core/theme/salah_colors.dart';
import '../../../shared/widgets/luxury_components.dart';

/// Full Interactive Arabic & Urdu Academy with TAP-TO-HEAR PRONUNCIATION for every letter!
class LanguageAcademyScreen extends ConsumerStatefulWidget {
  const LanguageAcademyScreen({super.key});

  @override
  ConsumerState<LanguageAcademyScreen> createState() => _LanguageAcademyScreenState();
}

class _LanguageAcademyScreenState extends ConsumerState<LanguageAcademyScreen> {
  int _quizIdx = 0;
  int _score = 0;
  String? _picked;

  // (letter, name, sound, joining_forms, makhraj/tip)
  static const _arabicLetters = [
    ('ا', 'Alif', 'aa / a', 'ـا  ا', 'Empty space of mouth — straight tall line'),
    ('ب', 'Ba', 'b', 'ـب  ـبـ  بـ  ب', 'Both lips pressed together (1 dot below)'),
    ('ت', 'Ta', 't (soft)', 'ـت  ـتـ  تـ  ت', 'Tip of tongue behind upper teeth (2 dots above)'),
    ('ث', 'Tha', 'th (like "think")', 'ـث  ـثـ  ثـ  ث', 'Tongue tip touches upper teeth edge (3 dots above)'),
    ('ج', 'Jeem', 'j', 'ـج  ـجـ  جـ  ج', 'Middle of tongue meets palate (1 dot inside)'),
    ('ح', 'Ha', 'deep h', 'ـح  ـحـ  حـ  ح', 'Middle throat whisper (no dot)'),
    ('خ', 'Kha', 'kh (throat)', 'ـخ  ـخـ  خـ  خ', 'Upper throat like soft "kh" (1 dot above)'),
    ('د', 'Dal', 'd (soft)', 'ـد  د', 'Tip of tongue to roots of upper teeth'),
    ('ذ', 'Dhal', 'dh (like "this")', 'ـذ  ذ', 'Tip of tongue gently between teeth (1 dot)'),
    ('ر', 'Ra', 'r', 'ـر  ر', 'Tip of tongue taps upper gum ridge'),
    ('ز', 'Zay', 'z', 'ـز  ز', 'Buzzing "z" sound (1 dot above)'),
    ('س', 'Seen', 's', 'ـس  ـسـ  سـ  س', 'Light "s" whistle (3 teeth, no dots)'),
    ('ش', 'Sheen', 'sh', 'ـش  ـشـ  شـ  ش', 'Middle tongue spreads for "sh" (3 dots)'),
    ('ص', 'Sad', 'heavy S', 'ـص  ـصـ  صـ  ص', 'Full-mouth heavy "S" (back tongue raised)'),
    ('ض', 'Dad', 'heavy D', 'ـض  ـضـ  ضـ  ض', 'Side of tongue presses upper molars'),
    ('ط', 'Ta', 'heavy T', 'ـط  ـطـ  طـ  ط', 'Full-mouth heavy "T"'),
    ('ظ', 'Za', 'heavy Z', 'ـظ  ـظـ  ظـ  ظ', 'Heavy "dh/z" between teeth'),
    ('ع', 'Ayn', 'deep throat a', 'ـع  ـعـ  عـ  ع', 'Deep middle throat squeeze'),
    ('غ', 'Ghayn', 'gh', 'ـغ  ـغـ  غـ  غ', 'Gargling upper throat sound (1 dot)'),
    ('ف', 'Fa', 'f', 'ـف  ـفـ  فـ  ف', 'Upper teeth gently touch lower lip (1 dot)'),
    ('ق', 'Qaf', 'deep K', 'ـق  ـقـ  قـ  ق', 'Back of tongue hits soft palate (2 dots)'),
    ('ك', 'Kaf', 'k', 'ـك  ـكـ  كـ  ك', 'Light "k" forward of Qaf'),
    ('ل', 'Lam', 'l', 'ـل  ـلـ  لـ  ل', 'Edge of tongue meets upper gum'),
    ('م', 'Meem', 'm', 'ـم  ـمـ  مـ  م', 'Both lips close softly with nasal tone'),
    ('ن', 'Noon', 'n', 'ـن  ـنـ  نـ  ن', 'Tongue tip + light nose resonance (1 dot)'),
    ('ه', 'Ha', 'soft h', 'ـه  ـهـ  هـ  ه', 'Bottom throat airy "h"'),
    ('و', 'Waw', 'w / oo', 'ـو  و', 'Rounded lips pushed forward'),
    ('ي', 'Ya', 'y / ee', 'ـي  ـيـ  يـ  ي', 'Middle tongue raised toward palate (2 dots below)'),
  ];

  static const _urduExtraLetters = [
    ('پ', 'Pay', 'p', 'As in Paani (water)'),
    ('ٹ', 'Tay (hard)', 't (ट)', 'Tongue curls up (like "top")'),
    ('چ', 'Chay', 'ch', 'As in Chai (tea)'),
    ('ڈ', 'Dal (hard)', 'd (ड)', 'Tongue curls up (like "door")'),
    ('ڑ', 'Ray (flap)', 'r (ड़)', 'Quick tongue flap'),
    ('ژ', 'Zhay', 'zh', 'Soft "s" in "measure"'),
    ('گ', 'Gaf', 'g', 'As in Gulab (rose)'),
    ('ں', 'Noon Ghunna', 'nasal n', 'Nasal ending without hard "n"'),
    ('ے', 'Badi Ye', 'ay / e', 'As in Mere (my)'),
  ];

  static const _wordLessons = [
    ('بَ + يْ + تٌ = بَيْتٌ', 'Bay-tun', 'A House (Arabic)', 'ar_l02'),
    ('قَ + لَ + مٌ = قَلَمٌ', 'Qa-la-mun', 'A Pen (Arabic)', 'ar_l21'),
    ('كِ + تَ + ا + بٌ = كِتَابٌ', 'Ki-taa-bun', 'A Book (Arabic)', 'ar_l22'),
    ('ک + ت + ا + ب = کتاب', 'Kitaab', 'Book (Urdu)', 'ur_l07'),
    ('پ + ا + ن + ی = پانی', 'Paani', 'Water (Urdu)', 'ur_l01'),
    ('د + ل = دل', 'Dil', 'Heart (Urdu)', 'ar_l08'),
  ];

  static const _quiz = [
    ('Tap the heavy "S" sound in Arabic:', 'ص', ['س', 'ص', 'ش', 'ث']),
    ('Which Urdu letter makes the "P" sound in Paani?', 'پ', ['ب', 'پ', 'ف', 'ت']),
    ('Where does "Ayn (ع)" come from?', 'Middle throat', ['Lips', 'Teeth', 'Middle throat', 'Nose']),
    ('What does Fatha (Zabar ــَـ) sound like?', 'Short "a"', ['Short "a"', 'Short "i"', 'Short "u"', 'Silent']),
    ('How do you read "كِتَابٌ"?', 'Kitaabun (Book)', ['Qalamun (Pen)', 'Kitaabun (Book)', 'Baytun (House)', 'Masjidun']),
  ];

  void _speak(String rawId, String label, String sub) {
    ref.read(audioControllerProvider.notifier).play(
          url: 'raw://$rawId',
          title: label,
          subtitle: sub,
        );
  }

  @override
  Widget build(BuildContext context) {
    final q = _quiz[_quizIdx % _quiz.length];
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Arabic & Urdu Academy'),
          bottom: const TabBar(
            isScrollable: true,
            tabs: [
              Tab(text: 'Arabic (Tap to Hear)'),
              Tab(text: 'Urdu (Tap to Hear)'),
              Tab(text: 'Build Words'),
              Tab(text: 'Quiz'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // Arabic 28 Letters — TAP ANY CARD TO HEAR!
            ListView.builder(
              padding: const EdgeInsets.all(14),
              itemCount: _arabicLetters.length + 1,
              itemBuilder: (ctx, i) {
                if (i == 0) {
                  return const Padding(
                    padding: EdgeInsets.only(bottom: 10),
                    child: Card(
                      color: SalahColors.deepEmerald,
                      child: Padding(
                        padding: EdgeInsets.all(12),
                        child: Text(
                          'Tap any letter card below to HEAR its real Arabic pronunciation, plus study its joining forms and mouth position (Makhraj).',
                          style: TextStyle(color: Colors.white, fontSize: 13),
                        ),
                      ),
                    ),
                  );
                }
                final idx = i - 1;
                final l = _arabicLetters[idx];
                final rawId = 'ar_l${(idx + 1).toString().padLeft(2, '0')}';
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Card(
                    child: ListTile(
                      onTap: () => _speak(rawId, '${l.$1} — ${l.$2}', 'Sound: ${l.$3}'),
                      leading: SizedBox(
                        width: 48,
                        child: ArabicText(l.$1, size: 34, textAlign: TextAlign.center, color: SalahColors.champagneGold),
                      ),
                      title: Text('${l.$2}  (${l.$3})', style: const TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Text('Forms: ${l.$4}\nTip: ${l.$5}', style: const TextStyle(fontSize: 12)),
                      isThreeLine: true,
                      trailing: const Icon(Icons.volume_up_rounded, color: SalahColors.champagneGold),
                    ),
                  ),
                );
              },
            ),
            // Urdu Extra Letters — TAP ANY CARD TO HEAR!
            ListView(
              padding: const EdgeInsets.all(14),
              children: [
                const Card(
                  color: SalahColors.deepEmerald,
                  child: Padding(
                    padding: EdgeInsets.all(12),
                    child: Text(
                      'Urdu uses all 28 Arabic letters PLUS these 9 extra letters shown in authentic Nastaliq script. Tap any card to HEAR it spoken!',
                      style: TextStyle(color: Colors.white, fontSize: 13),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                ...List.generate(_urduExtraLetters.length, (idx) {
                  final l = _urduExtraLetters[idx];
                  final rawId = 'ur_l${(idx + 1).toString().padLeft(2, '0')}';
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Card(
                      child: ListTile(
                        onTap: () => _speak(rawId, '${l.$1} — ${l.$2}', l.$3),
                        leading: Directionality(
                          textDirection: TextDirection.rtl,
                          child: SizedBox(
                            width: 48,
                            child: Text(l.$1, textAlign: TextAlign.center, style: const TextStyle(fontFamily: 'NotoNastaliqUrdu', fontSize: 30, color: SalahColors.champagneGold)),
                          ),
                        ),
                        title: Text('${l.$2}  (${l.$3})', style: const TextStyle(fontWeight: FontWeight.w700)),
                        subtitle: Text(l.$4),
                        trailing: const Icon(Icons.volume_up_rounded, color: SalahColors.champagneGold),
                      ),
                    ),
                  );
                }),
              ],
            ),
            // Word-Building Step-by-Step
            ListView(
              padding: const EdgeInsets.all(14),
              children: [
                const SectionHeader(title: 'Step-by-Step Word Building'),
                const SizedBox(height: 8),
                ..._wordLessons.map((w) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Card(
                        child: ListTile(
                          onTap: () => _speak(w.$4, w.$2, w.$3),
                          title: ArabicText(w.$1, size: 22, textAlign: TextAlign.right),
                          subtitle: Text('${w.$2} — ${w.$3}', style: const TextStyle(fontWeight: FontWeight.w600)),
                          trailing: const Icon(Icons.volume_up_rounded, color: SalahColors.champagneGold),
                        ),
                      ),
                    )),
                const SizedBox(height: 14),
                const SectionHeader(title: 'Essential Tajweed Rules (Advanced)'),
                const SizedBox(height: 8),
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(14),
                    child: Text(
                      '1. Qalqalah (Echo letters: ق ط ب ج د): Slight bounce when carrying Sukoon.\n'
                      '2. Ghunna (Nasal sound): Hold Noon/Meem with Shaddah (نّ / مّ) for 2 counts through the nose.\n'
                      '3. Madd (Elongation): Stretch ا / و / ي smoothly for 2, 4, or 6 counts.\n'
                      '4. Idgham (Merging): Merge Noon Sakinah into ي ر م ل و ن.',
                      style: TextStyle(height: 1.65, fontSize: 13.5),
                    ),
                  ),
                ),
              ],
            ),
            // Interactive Quiz
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Question ${(_quizIdx % _quiz.length) + 1} / ${_quiz.length}  •  Score: $_score',
                      style: const TextStyle(color: SalahColors.champagneGold, fontWeight: FontWeight.w700), textAlign: TextAlign.center),
                  const SizedBox(height: 12),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Text(q.$1, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700), textAlign: TextAlign.center),
                    ),
                  ),
                  const SizedBox(height: 14),
                  ...q.$3.map((opt) {
                    final selected = _picked == opt;
                    final correct = opt == q.$2;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _picked == null ? null : (correct ? SalahColors.successJade : (selected ? SalahColors.errorRose : null)),
                        ),
                        onPressed: _picked != null ? null : () => setState(() { _picked = opt; if (correct) _score++; }),
                        child: Text(opt, style: const TextStyle(fontSize: 17)),
                      ),
                    );
                  }),
                  if (_picked != null)
                    OutlinedButton(
                      onPressed: () => setState(() { _picked = null; _quizIdx++; }),
                      child: const Text('Next Question'),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
