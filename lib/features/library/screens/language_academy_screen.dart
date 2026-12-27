import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/services/audio_controller.dart';
import '../../../core/theme/salah_colors.dart';
import '../../../shared/widgets/luxury_components.dart';

/// Free Structured Courses Hub (inspired by user's Academy course screenshots — ZERO paywalls!):
/// Covers Beginner -> Intermediate -> Advanced Quranic Arabic, Tajweed/Fluency & Urdu Nastaliq,
/// with Modules | About | Resources tabs, checkable lesson progress, tap-to-hear letter audio,
/// and a FREE personal completion certificate at >= 80% completion!
class LanguageAcademyScreen extends ConsumerStatefulWidget {
  const LanguageAcademyScreen({super.key});

  @override
  ConsumerState<LanguageAcademyScreen> createState() => _LanguageAcademyScreenState();
}

class _LanguageAcademyScreenState extends ConsumerState<LanguageAcademyScreen> {
  Set<String> _completedLessons = {};
  int _quizIdx = 0;
  int _score = 0;
  String? _picked;

  static const _arabicLetters = [
    ('ا', 'Alif', 'aa / a', 'ـا  ا', 'Empty space of mouth — straight tall line'),
    ('ب', 'Ba', 'b', 'ـب  ـبـ  بـ  ب', 'Both lips pressed together (1 dot below)'),
    ('ت', 'Ta', 't (soft)', 'ـت  ـتـ  تـ  ت', 'Tip of tongue behind upper teeth (2 dots above)'),
    ('ث', 'Tha', 'th (think)', 'ـث  ـثـ  ثـ  ث', 'Tongue tip touches upper teeth edge (3 dots above)'),
    ('ج', 'Jeem', 'j', 'ـج  ـجـ  جـ  ج', 'Middle of tongue meets palate (1 dot inside)'),
    ('ح', 'Ha', 'deep h', 'ـح  ـحـ  حـ  ح', 'Middle throat whisper (no dot)'),
    ('خ', 'Kha', 'kh (throat)', 'ـخ  ـخـ  خـ  خ', 'Upper throat like soft "kh" (1 dot above)'),
    ('د', 'Dal', 'd (soft)', 'ـد  د', 'Tip of tongue to roots of upper teeth'),
    ('ذ', 'Dhal', 'dh (this)', 'ـذ  ذ', 'Tip of tongue gently between teeth (1 dot)'),
    ('ر', 'Ra', 'r', 'ـر  ر', 'Tip of tongue taps upper gum ridge'),
    ('ز', 'Zay', 'z', 'ـز  ز', 'Buzzing "z" sound (1 dot above)'),
    ('س', 'Seen', 's', 'ـس  ـسـ  سـ  س', 'Light "s" whistle (3 teeth, no dots)'),
    ('ش', 'Sheen', 'sh', 'ـش  ـشـ  شـ  ش', 'Middle tongue spreads for "sh" (3 dots)'),
    ('ص', 'Sad', 'heavy S', 'ـص  ـصـ  صـ  ص', 'Full-mouth heavy "S" (back tongue raised)'),
    ('ض', 'Dad', 'heavy D', 'ـض  ـضـ  ضـ  ض', 'Side of tongue presses upper molars'),
    ('ط', 'Ta', 'heavy T', 'ـط  ـطـ  طـ  ط', 'Full-mouth heavy "T"'),
    ('ظ', 'Za', 'heavy Z', 'ـظ  ـظـ  ظـ  ظ', 'Heavy "dh/z" between teeth'),
    ('ع', 'Ayn', 'deep a', 'ـع  ـعـ  عـ  ع', 'Deep middle throat squeeze'),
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

  static const _courses = [
    _CourseData(
      id: 'arabic_foundations',
      title: 'Quranic Arabic: Beginner to Reader',
      level: 'Beginner • 100% Free',
      about: 'Start from zero and learn all 28 Arabic letters, connected forms, short vowels (Harakat), Tanween, Sukoon, Shaddah, and everyday Quranic words.',
      resources: ['Built-in Tap-to-Hear 28 Arabic Letter Sounds', 'Joined Letter Forms & Makharij Tips', 'Short Word Building Practice'],
      modules: [
        ('m1', 'Module 1: Meet the Arabic Alphabet', 'Recognize isolated shapes of Alif to Ya.'),
        ('m2', 'Module 2: Dots & Sound Families', 'Distinguish Ba/Ta/Tha, Jeem/Ha/Kha & Dal/Dhal.'),
        ('m3', 'Module 3: Joining Forms (Start/Mid/End)', 'Learn which 6 letters never connect forward: ا د ذ ر ز و.'),
        ('m4', 'Module 4: Short Vowels (Fatha, Kasra, Damma)', 'Zabar (a), Zer (i), Pesh (u) rhythm practice.'),
        ('m5', 'Module 5: Tanween, Sukoon & Shaddah', 'Double vowels (-an/-in/-un), silent stop & stressed letters.'),
        ('m6', 'Module 6: High-Frequency Quranic Words', 'Read Rabb, Kitab, Bayt, Qalam, Noor, Rahmah & Salah.'),
      ],
    ),
    _CourseData(
      id: 'tajweed_mastery',
      title: 'Recite with Fluency: Complete Tajweed',
      level: 'Intermediate → Advanced • 100% Free',
      about: 'Master essential rules for reciting the Holy Quran clearly and respectfully: Makharij al-Huruf, Sifaat, Noon/Meem Sakinah, Qalqalah, Madd, and Al-Waqf wal-Ibtida.',
      resources: ['Qalqalah Echo Letters Chart', 'Idgham & Ikhfa Quick Guide', 'Quranic Waqf Stop Symbols Key'],
      modules: [
        ('t1', 'Module 1: Makharij al-Huruf (Articulation)', '5 main speech areas: throat, tongue, lips, mouth & nasal cavity.'),
        ('t2', 'Module 2: Sifaat (Heavy vs Light Letters)', '7 elevated heavy letters: خ ص ض غ ط ق ظ (Khussa Daghtin Qiz).'),
        ('t3', 'Module 3: Noon Sakinah & Tanween Rules', 'Izhar, Idgham (ي ر م ل و ن), Iqlab & Ikhfa.'),
        ('t4', 'Module 4: Meem Sakinah & Ghunna', 'Hold نّ / مّ nasal resonance calmly for 2 counts.'),
        ('t5', 'Module 5: Qalqalah & Madd Elongation', 'Echo bounce (ق ط ب ج د) and stretching ا و ي 2/4/6 counts.'),
        ('t6', 'Module 6: Al-Waqf wal-Ibtida (Stops)', 'Meaning of م (must stop), لا (do not stop), ج (allowed), ط (pause).'),
      ],
    ),
    _CourseData(
      id: 'urdu_nastaliq',
      title: 'Urdu Reading & Nastaliq Script',
      level: 'Beginner → Reader • 100% Free',
      about: 'Read Urdu books, Naat collections, and Tafsir effortlessly using authentic bundled Noto Nastaliq Urdu font and the 9 extra Urdu letter sounds.',
      resources: ['Built-in Tap-to-Hear 9 Extra Urdu Letters', 'Do-Chashmi He (ھ) Aspiration Guide', 'Everyday Islamic Urdu Phrases'],
      modules: [
        ('u1', 'Module 1: The 9 Extra Urdu Letters', 'Master پ ٹ چ ڈ ڑ ژ گ ں ے sounds.'),
        ('u2', 'Module 2: Aspired Sounds with Do-Chashmi He', 'Blend بھ پھ تھ ٹھ جھ چھ کھ گھ.'),
        ('u3', 'Module 3: Nastaliq Flowing Baseline', 'Follow diagonal word cascades comfortably.'),
        ('u4', 'Module 4: Reading Common Islamic Phrases', 'Assalamu Alaikum, JazakAllah Khair, InshaAllah, SubhanAllah.'),
      ],
    ),
  ];

  static const _quiz = [
    ('Tap the heavy "S" sound in Arabic:', 'ص', ['س', 'ص', 'ش', 'ث']),
    ('Which Urdu letter makes the "P" sound in Paani?', 'پ', ['ب', 'پ', 'ف', 'ت']),
    ('Where does "Ayn (ع)" come from?', 'Middle throat', ['Lips', 'Teeth', 'Middle throat', 'Nose']),
    ('What does Fatha (Zabar ــَـ) sound like?', 'Short "a"', ['Short "a"', 'Short "i"', 'Short "u"', 'Silent']),
    ('How do you read "كِتَابٌ"?', 'Kitaabun (Book)', ['Qalamun (Pen)', 'Kitaabun (Book)', 'Baytun (House)', 'Masjidun']),
    ('Which letters are Qalqalah (echo letters)?', 'ق ط ب ج د', ['ق ط ب ج د', 'ي ر م ل و ن', 'ا د ذ ر ز و', 'س ص ش ض']),
  ];

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    final sp = await SharedPreferences.getInstance();
    final list = sp.getStringList('academy_completed_lessons') ?? const [];
    if (mounted) setState(() => _completedLessons = list.toSet());
  }

  Future<void> _toggleLesson(String lessonKey) async {
    final next = Set<String>.from(_completedLessons);
    if (!next.add(lessonKey)) next.remove(lessonKey);
    setState(() => _completedLessons = next);
    final sp = await SharedPreferences.getInstance();
    await sp.setStringList('academy_completed_lessons', next.toList());
  }

  void _speak(String rawId, String label, String sub) {
    ref.read(audioControllerProvider.notifier).play(
          url: 'raw://$rawId',
          title: label,
          subtitle: sub,
        );
  }

  double _courseProgress(_CourseData c) {
    if (c.modules.isEmpty) return 0;
    final done = c.modules.where((m) => _completedLessons.contains('${c.id}_${m.$1}')).length;
    return done / c.modules.length;
  }

  void _openCourseDetail(_CourseData c) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setModal) {
          final pct = _courseProgress(c);
          final pctInt = (pct * 100).round();
          return DefaultTabController(
            length: 3,
            child: SizedBox(
              height: MediaQuery.of(ctx).size.height * 0.86,
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: const BoxDecoration(
                      color: SalahColors.deepEmerald,
                      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(c.title, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
                            ),
                            IconButton(color: Colors.white, icon: const Icon(Icons.close), onPressed: () => Navigator.pop(ctx)),
                          ],
                        ),
                        Text(c.level, style: const TextStyle(color: SalahColors.softGold, fontSize: 12.5, fontWeight: FontWeight.w600)),
                        const SizedBox(height: 10),
                        LinearProgressIndicator(
                          value: pct,
                          color: SalahColors.champagneGold,
                          backgroundColor: Colors.white24,
                          minHeight: 8,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Text('$pctInt% completed', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
                            const Spacer(),
                            TextButton.icon(
                              onPressed: pctInt >= 80
                                  ? () => _showCertificate(context, c.title, pctInt)
                                  : null,
                              icon: Icon(Icons.workspace_premium, size: 17, color: pctInt >= 80 ? SalahColors.champagneGold : Colors.white38),
                              label: Text(
                                pctInt >= 80 ? 'View Free Certificate' : 'Certificate at 80%',
                                style: TextStyle(color: pctInt >= 80 ? SalahColors.champagneGold : Colors.white54, fontSize: 12),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const TabBar(tabs: [Tab(text: 'Modules'), Tab(text: 'About'), Tab(text: 'Resources')]),
                  Expanded(
                    child: TabBarView(
                      children: [
                        ListView(
                          padding: const EdgeInsets.all(14),
                          children: c.modules.map((m) {
                            final key = '${c.id}_${m.$1}';
                            final done = _completedLessons.contains(key);
                            return Card(
                              margin: const EdgeInsets.only(bottom: 8),
                              child: CheckboxListTile(
                                value: done,
                                activeColor: SalahColors.royalEmerald,
                                title: Text(m.$2, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                                subtitle: Text(m.$3, style: const TextStyle(fontSize: 12.5)),
                                onChanged: (_) async {
                                  await _toggleLesson(key);
                                  setModal(() {});
                                },
                              ),
                            );
                          }).toList(),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(18),
                          child: Text(c.about, style: const TextStyle(fontSize: 14.5, height: 1.6)),
                        ),
                        ListView(
                          padding: const EdgeInsets.all(16),
                          children: c.resources
                              .map((r) => Card(
                                    margin: const EdgeInsets.only(bottom: 8),
                                    child: ListTile(
                                      leading: const Icon(Icons.check_circle_outline, color: SalahColors.champagneGold),
                                      title: Text(r, style: const TextStyle(fontWeight: FontWeight.w600)),
                                    ),
                                  ))
                              .toList(),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _showCertificate(BuildContext context, String courseTitle, int pct) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: SalahColors.deepEmerald,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: SalahColors.champagneGold, width: 2),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.workspace_premium, size: 54, color: SalahColors.champagneGold),
            const SizedBox(height: 8),
            const Text('CERTIFICATE OF COMPLETION',
                style: TextStyle(color: SalahColors.champagneGold, fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 1.4)),
            const SizedBox(height: 10),
            const Text('Awarded freely by SALAH PLUS Academy', style: TextStyle(color: Colors.white70, fontSize: 12)),
            const SizedBox(height: 8),
            Text(courseTitle, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            Text('Progress Achieved: $pct% • 100% Free Forever', style: const TextStyle(color: SalahColors.softGold, fontSize: 12.5)),
            const SizedBox(height: 6),
            const Text('Reminder: For mastery of Quran recitation, review with a qualified teacher.',
                textAlign: TextAlign.center, style: TextStyle(color: Colors.white54, fontSize: 11)),
          ],
        ),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: SalahColors.champagneGold, foregroundColor: SalahColors.deepEmerald),
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Alhamdulillah'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final q = _quiz[_quizIdx % _quiz.length];
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Arabic, Tajweed & Urdu Courses'),
          bottom: const TabBar(
            isScrollable: true,
            tabs: [
              Tab(text: 'Courses (Free)'),
              Tab(text: 'Arabic Letters'),
              Tab(text: 'Urdu Letters'),
              Tab(text: 'Quiz'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // TAB 1: STRUCTURED FREE COURSES HUB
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
                      Text('SALAH PLUS ACADEMY • FREE FOREVER',
                          style: TextStyle(color: SalahColors.champagneGold, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1.3)),
                      SizedBox(height: 4),
                      Text(
                        'Structured Beginner → Intermediate → Advanced Quranic Arabic, Tajweed & Urdu courses with free local completion certificates (unlock at 80%).',
                        style: TextStyle(color: Colors.white, fontSize: 13, height: 1.45),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                ..._courses.map((c) {
                  final pct = _courseProgress(c);
                  final pctInt = (pct * 100).round();
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () => _openCourseDetail(c),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(child: Text(c.title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16))),
                                const SourceBadge(label: 'FREE'),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(c.level, style: const TextStyle(color: SalahColors.champagneGold, fontSize: 12, fontWeight: FontWeight.w700)),
                            const SizedBox(height: 6),
                            Text(c.about, maxLines: 2, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.bodySmall),
                            const SizedBox(height: 10),
                            LinearProgressIndicator(
                              value: pct,
                              color: SalahColors.royalEmerald,
                              backgroundColor: SalahColors.champagneGold.withValues(alpha: 0.2),
                              minHeight: 7,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                Text('${c.modules.length} Modules • $pctInt% done', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                                const Spacer(),
                                const Text('Open Course →', style: TextStyle(color: SalahColors.champagneGold, fontWeight: FontWeight.w800, fontSize: 12.5)),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ),

            // TAB 2: Arabic 28 Letters — TAP TO HEAR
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
                          'Tap any letter card to hear its short pronunciation sound, and study its connected forms and mouth position (Makhraj).',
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

            // TAB 3: Urdu Extra Letters
            ListView(
              padding: const EdgeInsets.all(14),
              children: [
                const Card(
                  color: SalahColors.deepEmerald,
                  child: Padding(
                    padding: EdgeInsets.all(12),
                    child: Text(
                      'Urdu uses all 28 Arabic letters PLUS these 9 extra letters shown in authentic Nastaliq script. Tap any card to hear it spoken.',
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

            // TAB 4: Interactive Quiz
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

class _CourseData {
  final String id;
  final String title;
  final String level;
  final String about;
  final List<String> resources;
  final List<(String, String, String)> modules;
  const _CourseData({
    required this.id,
    required this.title,
    required this.level,
    required this.about,
    required this.resources,
    required this.modules,
  });
}
