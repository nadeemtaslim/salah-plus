import 'package:flutter/material.dart';
import '../../../core/theme/salah_colors.dart';
import '../../../shared/widgets/luxury_components.dart';

/// Beginner-to-Advanced Arabic & Urdu Reading / Speaking Academy.
class LanguageAcademyScreen extends StatefulWidget {
  const LanguageAcademyScreen({super.key});

  @override
  State<LanguageAcademyScreen> createState() => _LanguageAcademyScreenState();
}

class _LanguageAcademyScreenState extends State<LanguageAcademyScreen> {
  int _quizIdx = 0;
  int _score = 0;
  String? _picked;

  static const _arabicLetters = [
    ('ا', 'Alif', 'aa / a'), ('ب', 'Ba', 'b'), ('ت', 'Ta', 't'), ('ث', 'Tha', 'th (soft)'),
    ('ج', 'Jeem', 'j'), ('ح', 'Ha', 'deep h'), ('خ', 'Kha', 'kh (throat)'), ('د', 'Dal', 'd'),
    ('ذ', 'Dhal', 'dh (like "the")'), ('ر', 'Ra', 'r'), ('ز', 'Zay', 'z'), ('س', 'Seen', 's'),
    ('ش', 'Sheen', 'sh'), ('ص', 'Sad', 'heavy s'), ('ض', 'Dad', 'heavy d'), ('ط', 'Ta', 'heavy t'),
    ('ظ', 'Za', 'heavy z'), ('ع', 'Ayn', 'deep throat a'), ('غ', 'Ghayn', 'gh'), ('ف', 'Fa', 'f'),
    ('ق', 'Qaf', 'deep k'), ('ك', 'Kaf', 'k'), ('ل', 'Lam', 'l'), ('م', 'Meem', 'm'),
    ('ن', 'Noon', 'n'), ('ه', 'Ha', 'soft h'), ('و', 'Waw', 'w / oo'), ('ي', 'Ya', 'y / ee'),
  ];

  static const _urduExtraLetters = [
    ('پ', 'Pay', 'p'), ('ٹ', 'Tay (retroflex)', 't (ट)'), ('چ', 'Chay', 'ch (च)'),
    ('ڈ', 'Dal (retroflex)', 'd (ड)'), ('ڑ', 'Ray (flap)', 'r (ड़)'), ('ژ', 'Zhay', 'zh'),
    ('گ', 'Gaf', 'g (ग)'), ('ں', 'Noon Ghunna', 'nasal n'), ('ے', 'Badi Ye', 'ay / e'),
  ];

  static const _harakaat = [
    ('بَ', 'Fatha (Zabar)', 'short "a" sound — ba'),
    ('بِ', 'Kasra (Zair)', 'short "i" sound — bi'),
    ('بُ', 'Damma (Pesh)', 'short "u" sound — bu'),
    ('بً / بٍ / بٌ', 'Tanween', 'double vowel "an / in / un"'),
    ('بْ', 'Sukoon (Jazm)', 'stops the letter with no vowel'),
    ('بّ', 'Shaddah (Tashdeed)', 'doubled/stressed consonant'),
  ];

  static const _phrases = [
    ('Assalamu Alaikum', 'ٱلسَّلَامُ عَلَيْكُمْ', 'السلام علیکم', 'Peace be upon you'),
    ('JazakAllahu Khayran', 'جَزَاكَ ٱللَّهُ خَيْرًا', 'جزاک اللہ خیراً', 'May Allah reward you with goodness'),
    ('Alhamdulillah', 'ٱلْحَمْدُ لِلَّهِ', 'الحمد للہ', 'All praise belongs to Allah'),
    ('Kaifa Haluka?', 'كَيْفَ حَالُكَ؟', 'آپ کیسے ہیں؟', 'How are you?'),
    ('Ana bi-khayr', 'أَنَا بِخَيْرٍ', 'میں ٹھیک ہوں', 'I am fine'),
    ('Shukran / Shukriya', 'شُكْرًا', 'شکریہ', 'Thank you'),
    ('In sha Allah', 'إِنْ شَاءَ ٱللَّهُ', 'ان شاء اللہ', 'If Allah wills'),
    ('Masha Allah', 'مَا شَاءَ ٱللَّهُ', 'ما شاء اللہ', 'Allah has willed it'),
  ];

  static const _quiz = [
    ('Which letter makes a heavy "S" sound?', 'ص', ['س', 'ص', 'ش', 'ث']),
    ('What does Fatha (Zabar ــَـ) sound like?', 'Short "a"', ['Short "a"', 'Short "i"', 'Short "u"', 'Silent']),
    ('Which extra letter exists in Urdu for "P"?', 'پ', ['ب', 'پ', 'ف', 'ت']),
    ('What does Shaddah (ــّـ) do to a letter?', 'Doubles it', ['Silences it', 'Doubles it', 'Stretches it 6 counts', 'Deletes it']),
    ('How do you say "How are you?" in Arabic?', 'Kaifa Haluka?', ['Kaifa Haluka?', 'Shukran', 'Ma\'a Salama', 'Na\'am']),
  ];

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
              Tab(text: 'Arabic (28)'),
              Tab(text: 'Urdu (Nastaliq)'),
              Tab(text: 'Vowels & Phrases'),
              Tab(text: 'Quiz'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // Arabic Alphabet
            GridView.builder(
              padding: const EdgeInsets.all(14),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3, mainAxisSpacing: 8, crossAxisSpacing: 8, childAspectRatio: 0.98,
              ),
              itemCount: _arabicLetters.length,
              itemBuilder: (ctx, i) {
                final l = _arabicLetters[i];
                return Card(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ArabicText(l.$1, size: 34, textAlign: TextAlign.center, color: SalahColors.champagneGold),
                      Text(l.$2, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5)),
                      Text(l.$3, style: Theme.of(context).textTheme.bodySmall, textAlign: TextAlign.center),
                    ],
                  ),
                );
              },
            ),
            // Urdu Letters & Tips
            ListView(
              padding: const EdgeInsets.all(14),
              children: [
                const Card(
                  color: SalahColors.deepEmerald,
                  child: Padding(
                    padding: EdgeInsets.all(14),
                    child: Text(
                      'Urdu uses all 28 Arabic letters PLUS extra Persian/South Asian sounds shown below in authentic Noto Nastaliq Urdu font. Read right-to-left!',
                      style: TextStyle(color: Colors.white, fontSize: 13),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3, mainAxisSpacing: 8, crossAxisSpacing: 8, childAspectRatio: 0.95,
                  ),
                  itemCount: _urduExtraLetters.length,
                  itemBuilder: (ctx, i) {
                    final l = _urduExtraLetters[i];
                    return Card(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Directionality(
                            textDirection: TextDirection.rtl,
                            child: Text(l.$1, style: const TextStyle(fontFamily: 'NotoNastaliqUrdu', fontSize: 30, color: SalahColors.champagneGold)),
                          ),
                          Text(l.$2, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 11.5), textAlign: TextAlign.center),
                          Text(l.$3, style: Theme.of(context).textTheme.bodySmall, textAlign: TextAlign.center),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 12),
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(14),
                    child: Text(
                      'Beginner → Advanced Path:\n'
                      '1. Master all 28 Arabic + 9 Urdu extra letters.\n'
                      '2. Learn Harakaat (Zabar, Zair, Pesh, Jazm, Tashdeed).\n'
                      '3. Practice joining 2–3 letter words (e.g., ک + ت + ا + ب = کتاب).\n'
                      '4. Read daily Surahs in Quran Reader with Transliteration.\n'
                      '5. Advance to Tajweed rules (Idgham, Ikhfa, Qalqalah, Madd).',
                      style: TextStyle(height: 1.6, fontSize: 13.5),
                    ),
                  ),
                ),
              ],
            ),
            // Harakaat & Everyday Phrases
            ListView(
              padding: const EdgeInsets.all(14),
              children: [
                const SectionHeader(title: 'Harakaat (Vowel Marks)'),
                const SizedBox(height: 8),
                ..._harakaat.map((h) => Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: SizedBox(width: 56, child: ArabicText(h.$1, size: 22, textAlign: TextAlign.center, color: SalahColors.champagneGold)),
                        title: Text(h.$2, style: const TextStyle(fontWeight: FontWeight.w700)),
                        subtitle: Text(h.$3),
                      ),
                    )),
                const SizedBox(height: 14),
                const SectionHeader(title: 'Everyday Arabic & Urdu Phrases'),
                const SizedBox(height: 8),
                ..._phrases.map((p) => Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text('${p.$1} — ${p.$4}', style: const TextStyle(fontWeight: FontWeight.w700)),
                            const SizedBox(height: 4),
                            ArabicText(p.$2, size: 20),
                            Directionality(
                              textDirection: TextDirection.rtl,
                              child: Text(p.$3, style: const TextStyle(fontFamily: 'NotoNastaliqUrdu', fontSize: 17, color: SalahColors.champagneGold)),
                            ),
                          ],
                        ),
                      ),
                    )),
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
                          backgroundColor: _picked == null
                              ? null
                              : (correct ? SalahColors.successJade : (selected ? SalahColors.errorRose : null)),
                        ),
                        onPressed: _picked != null
                            ? null
                            : () => setState(() {
                                  _picked = opt;
                                  if (correct) _score++;
                                }),
                        child: Text(opt, style: const TextStyle(fontSize: 17)),
                      ),
                    );
                  }),
                  const SizedBox(height: 10),
                  if (_picked != null)
                    OutlinedButton(
                      onPressed: () => setState(() {
                        _picked = null;
                        _quizIdx++;
                      }),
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
