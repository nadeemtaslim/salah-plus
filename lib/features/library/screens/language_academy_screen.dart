import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/services/audio_controller.dart';
import '../../../core/services/content_repository.dart';
import '../../../core/services/native_bridge.dart';
import '../../../core/services/share_helper.dart';
import '../../../core/theme/salah_colors.dart';
import '../../../shared/widgets/luxury_components.dart';
import 'academy_widgets.dart';

/// Complete Offline-First Islamic Language Academy (By Haji Nadeem Taslim)
/// Covers: Personalised Onboarding & 50-min Plan, 4-Level Noorani Qaida (20 lessons + 28 letters + Tracing),
/// Hafs 'an 'Asim Tajweed (12 lessons), Quranic Arabic (96 root-tagged words),
/// MSA + Saudi + Gulf + Hajj & Umrah Phrasebook, Complete Urdu Academy (9 extra letters + Nastaliq + Tracing),
/// Offline Multilingual Dictionary, 6 Branching Roleplay Dialogues, SM-2 Smart Revision (SRS), and Multi-Track Quiz.
class LanguageAcademyScreen extends ConsumerStatefulWidget {
  const LanguageAcademyScreen({super.key});

  @override
  ConsumerState<LanguageAcademyScreen> createState() => _LanguageAcademyScreenState();
}

class _LanguageAcademyScreenState extends ConsumerState<LanguageAcademyScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabCtrl;
  Set<String> _done = {};
  int _xp = 0;
  int _dailyGoalMin = 50;
  String _selectedGoalPath = 'Learn everything';
  int _qaidaLevel = 0; // 0 = all
  String _arabicFilter = 'Quranic';
  bool _emergencyLarge = false;
  String _dictQuery = '';
  int _quizIdx = 0;
  int _quizScore = 0;
  String? _quizPicked;

  static const _goalChoices = [
    'I cannot read Arabic',
    'I recognise Arabic letters',
    'I can read Quran slowly',
    'I can read but not understand',
    'Improve Tajweed',
    'Speak Arabic (MSA/Saudi/Gulf)',
    'Learn Urdu (read/write/speak)',
    'Learn everything',
  ];

  static const _dailyDurations = [5, 10, 15, 20, 30, 45, 50, 60];

  static const _arabicLetters = [
    ('ا', 'Alif', 'aa / a', 'ـا  ا', 'Empty space of mouth — non-connector'),
    ('ب', 'Ba', 'b', 'ـب  ـبـ  بـ  ب', 'Both lips gently together (1 dot below)'),
    ('ت', 'Ta', 't (soft)', 'ـت  ـتـ  تـ  ت', 'Tongue tip behind upper teeth (2 dots above)'),
    ('ث', 'Tha', 'th (think)', 'ـث  ـثـ  ثـ  ث', 'Tongue tip at teeth edge (3 dots above)'),
    ('ج', 'Jeem', 'j', 'ـج  ـجـ  جـ  ج', 'Middle of tongue to palate (1 dot inside)'),
    ('ح', 'Ha', 'deep h', 'ـح  ـحـ  حـ  ح', 'Middle throat whisper (no dot)'),
    ('خ', 'Kha', 'kh (throat)', 'ـخ  ـخـ  خـ  خ', 'Upper throat sound (1 dot above)'),
    ('د', 'Dal', 'd (soft)', 'ـد  د', 'Tongue tip to upper teeth roots — non-connector'),
    ('ذ', 'Dhal', 'dh (this)', 'ـذ  ذ', 'Tongue tip between teeth — non-connector'),
    ('ر', 'Ra', 'r', 'ـر  ر', 'Tongue tip taps upper gum — non-connector'),
    ('ز', 'Zay', 'z', 'ـز  ز', 'Buzzing z sound — non-connector'),
    ('س', 'Seen', 's', 'ـس  ـسـ  سـ  س', 'Light s whistle (3 teeth, no dots)'),
    ('ش', 'Sheen', 'sh', 'ـش  ـشـ  شـ  ش', 'Middle tongue spreads (3 dots above)'),
    ('ص', 'Sad', 'heavy S', 'ـص  ـصـ  صـ  ص', 'Full-mouth heavy S (back tongue raised)'),
    ('ض', 'Dad', 'heavy D', 'ـض  ـضـ  ضـ  ض', 'Side of tongue presses upper molars'),
    ('ط', 'Ta', 'heavy T', 'ـط  ـطـ  طـ  ط', 'Full-mouth heavy T'),
    ('ظ', 'Za', 'heavy Z', 'ـظ  ـظـ  ظـ  ظ', 'Heavy dh/z between teeth'),
    ('ع', 'Ayn', 'deep a', 'ـع  ـعـ  عـ  ع', 'Deep middle throat squeeze'),
    ('غ', 'Ghayn', 'gh', 'ـغ  ـغـ  غـ  غ', 'Upper throat gargle (1 dot above)'),
    ('ف', 'Fa', 'f', 'ـف  ـفـ  فـ  ف', 'Upper teeth touch lower lip (1 dot above)'),
    ('ق', 'Qaf', 'deep K', 'ـق  ـقـ  قـ  ق', 'Back tongue hits soft palate (2 dots above)'),
    ('ك', 'Kaf', 'k', 'ـك  ـكـ  كـ  ك', 'Light k forward of Qaf'),
    ('ل', 'Lam', 'l', 'ـل  ـلـ  لـ  ل', 'Edge of tongue meets upper gum'),
    ('م', 'Meem', 'm', 'ـم  ـمـ  مـ  م', 'Both lips close with soft nasal hum'),
    ('ن', 'Noon', 'n', 'ـن  ـنـ  نـ  ن', 'Tongue tip + light nose resonance (1 dot)'),
    ('ه', 'Ha', 'soft h', 'ـه  ـهـ  هـ  ه', 'Bottom throat airy h'),
    ('و', 'Waw', 'w / oo', 'ـو  و', 'Rounded lips — non-connector'),
    ('ي', 'Ya', 'y / ee', 'ـي  ـيـ  يـ  ي', 'Middle tongue raised (2 dots below)'),
  ];

  static const _urduExtraLetters = [
    ('پ', 'Pay', 'p', 'As in Paani (water)'),
    ('ٹ', 'Tay (hard)', 't (ट)', 'Tongue curls up (like "top")'),
    ('چ', 'Chay', 'ch', 'As in Chai (tea)'),
    ('ڈ', 'Dal (hard)', 'd (ड)', 'Tongue curls up (like "door")'),
    ('ڑ', 'Ray (flap)', 'r (ड़)', 'Quick tongue flap'),
    ('ژ', 'Zhay', 'zh', 'Soft "s" in "measure"'),
    ('گ', 'Gaf', 'g', 'As in Gulab (rose)'),
    ('ں', 'Noon Ghunna', 'nasal n', 'Nasal ending without hard n'),
    ('ے', 'Badi Ye', 'ay / e', 'As in Mere (my)'),
  ];

  static const _urduBlends = [
    ('بھ', 'bh', 'بھائی — Bhaai (brother)'),
    ('پھ', 'ph', 'پھول — Phool (flower)'),
    ('تھ', 'th', 'تھوڑا — Thoda (a little)'),
    ('ٹھ', 'ṭh', 'ٹھیک — Theek (fine)'),
    ('جھ', 'jh', 'جھنڈا — Jhanda (flag)'),
    ('چھ', 'chh', 'چھوٹا — Chhota (small)'),
    ('کھ', 'kh', 'کھانا — Khaana (food)'),
    ('گھ', 'gh', 'گھر — Ghar (home)'),
  ];

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 6, vsync: this);
    _loadPrefs();
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadPrefs() async {
    final sp = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _done = (sp.getStringList('academy_completed_lessons') ?? const []).toSet();
      _xp = sp.getInt('academy_xp') ?? 0;
      _dailyGoalMin = sp.getInt('academy_daily_goal') ?? 50;
      _selectedGoalPath = sp.getString('academy_goal_path') ?? 'Learn everything';
    });
  }

  Future<void> _markDone(String key) async {
    final next = Set<String>.from(_done);
    final added = next.add(key);
    if (!added) next.remove(key);
    final newXp = added ? _xp + 15 : (_xp - 15).clamp(0, 999999);
    setState(() {
      _done = next;
      _xp = newXp;
    });
    final sp = await SharedPreferences.getInstance();
    await sp.setStringList('academy_completed_lessons', next.toList());
    await sp.setInt('academy_xp', newXp);
  }

  Future<void> _saveGoal(String path, int minutes) async {
    setState(() {
      _selectedGoalPath = path;
      _dailyGoalMin = minutes;
    });
    final sp = await SharedPreferences.getInstance();
    await sp.setString('academy_goal_path', path);
    await sp.setInt('academy_daily_goal', minutes);
  }

  void _speakRaw(String rawId, String title, String sub) {
    ref.read(audioControllerProvider.notifier).play(url: 'raw://$rawId', title: title, subtitle: sub);
  }

  void _openHandwriting(bool isUrdu) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => HandwritingTraceSheet(
          title: isUrdu ? 'Urdu Nastaliq Handwriting' : 'Arabic Handwriting Pad',
          letters: isUrdu
              ? _urduExtraLetters.map((e) => e.$1).toList()
              : _arabicLetters.map((e) => e.$1).toList(),
          isUrdu: isUrdu,
        ),
      ),
    );
  }

  void _openGoalDialog() {
    String tmpPath = _selectedGoalPath;
    int tmpMin = _dailyGoalMin;
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) => Padding(
          padding: const EdgeInsets.fromLTRB(18, 4, 18, 24),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Personalise Learning Roadmap', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                const SizedBox(height: 6),
                const Text('Choose your starting level & daily goal (change anytime):', style: TextStyle(fontSize: 12.5)),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: _goalChoices
                      .map((g) => ChoiceChip(
                            label: Text(g, style: const TextStyle(fontSize: 11.5)),
                            selected: tmpPath == g,
                            onSelected: (_) => setModal(() => tmpPath = g),
                          ))
                      .toList(),
                ),
                const SizedBox(height: 14),
                const Text('Daily Goal (Minutes)', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  children: _dailyDurations
                      .map((m) => ChoiceChip(
                            label: Text('${m}m'),
                            selected: tmpMin == m,
                            onSelected: (_) => setModal(() => tmpMin = m),
                          ))
                      .toList(),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      _saveGoal(tmpPath, tmpMin);
                      Navigator.pop(ctx);
                    },
                    child: const Text('Save Learning Plan'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Map<String, String>> _buildSrsCards(
    List<Map<String, dynamic>> quranic,
    List<Map<String, dynamic>> arPhrases,
    List<Map<String, dynamic>> urPhrases,
  ) {
    final cards = <Map<String, String>>[];
    for (final w in quranic) {
      cards.add({
        'id': 'q_${w['ar']}',
        'tag': 'Quranic Arabic',
        'term': w['ar'].toString(),
        'tr': w['tr'].toString(),
        'meaning': w['en'].toString(),
        'extra': 'Urdu: ${w['ur']}  •  Root: ${w['root']}  •  Quran ${w['ref']}',
      });
    }
    for (final p in arPhrases) {
      cards.add({
        'id': 'a_${p['en']}',
        'tag': p['dialect'].toString(),
        'term': p['ar'].toString(),
        'tr': p['tr'].toString(),
        'meaning': p['en'].toString(),
        'extra': p['note'].toString(),
      });
    }
    for (final u in urPhrases) {
      cards.add({
        'id': 'u_${u['en']}',
        'tag': 'Urdu',
        'term': u['ur'].toString(),
        'tr': u['tr'].toString(),
        'meaning': u['en'].toString(),
        'extra': u['note'].toString(),
      });
    }
    return cards;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>>(
      future: ContentRepository.instance.getLanguageAcademy(),
      builder: (ctx, snap) {
        if (snap.hasError) {
          return Scaffold(
            appBar: AppBar(title: const Text('Language Academy')),
            body: Center(child: Text('Error loading academy: ${snap.error}')),
          );
        }
        if (!snap.hasData) {
          return Scaffold(
            appBar: AppBar(title: const Text('Language Academy')),
            body: const Center(child: CircularProgressIndicator()),
          );
        }
        final data = snap.data!;
        final qaida = ((data['qaida_lessons'] as List?) ?? const []).cast<Map<String, dynamic>>();
        final tajweed = ((data['tajweed_lessons'] as List?) ?? const []).cast<Map<String, dynamic>>();
        final quranic = ((data['quranic_vocab'] as List?) ?? const []).cast<Map<String, dynamic>>();
        final arPhrases = ((data['arabic_phrases'] as List?) ?? const []).cast<Map<String, dynamic>>();
        final urPhrases = ((data['urdu_phrases'] as List?) ?? const []).cast<Map<String, dynamic>>();
        final dialogues = ((data['dialogues'] as List?) ?? const []).cast<Map<String, dynamic>>();
        final exercises = ((data['exercises'] as List?) ?? const []).cast<Map<String, dynamic>>();
        final srsCards = _buildSrsCards(quranic, arPhrases, urPhrases);

        return Scaffold(
          appBar: AppBar(
            title: const FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text('Islamic Language Academy'),
            ),
            actions: [
              IconButton(
                tooltip: 'Personalise Plan',
                icon: const Icon(Icons.tune_rounded, color: SalahColors.champagneGold),
                onPressed: _openGoalDialog,
              ),
            ],
            bottom: TabBar(
              controller: _tabCtrl,
              labelPadding: const EdgeInsets.symmetric(horizontal: 4),
              tabs: const [
                Tab(child: FittedBox(fit: BoxFit.scaleDown, child: Text('Home', maxLines: 1))),
                Tab(child: FittedBox(fit: BoxFit.scaleDown, child: Text('Qaida', maxLines: 1))),
                Tab(child: FittedBox(fit: BoxFit.scaleDown, child: Text('Tajweed', maxLines: 1))),
                Tab(child: FittedBox(fit: BoxFit.scaleDown, child: Text('Arabic', maxLines: 1))),
                Tab(child: FittedBox(fit: BoxFit.scaleDown, child: Text('Urdu', maxLines: 1))),
                Tab(child: FittedBox(fit: BoxFit.scaleDown, child: Text('Practice', maxLines: 1))),
              ],
            ),
          ),
          body: TabBarView(
            controller: _tabCtrl,
            children: [
              _buildHomeTab(qaida.length, tajweed.length, quranic.length, arPhrases.length, urPhrases.length, dialogues, srsCards),
              _buildQaidaTab(qaida),
              _buildTajweedTab(tajweed),
              _buildArabicTab(quranic, arPhrases),
              _buildUrduTab(urPhrases),
              _buildPracticeTab(srsCards, dialogues, exercises),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHomeTab(
    int qaidaCount,
    int tajweedCount,
    int quranicCount,
    int arPhraseCount,
    int urPhraseCount,
    List<Map<String, dynamic>> dialogues,
    List<Map<String, String>> srsCards,
  ) {
    final paths = [
      (Icons.abc_rounded, 'Noorani Qaida', '$qaidaCount lessons • 28 audio letters', () => _tabCtrl.animateTo(1)),
      (Icons.graphic_eq_rounded, 'Tajweed Academy', '$tajweedCount Hafs rules & stops', () => _tabCtrl.animateTo(2)),
      (Icons.menu_book_rounded, 'Quranic Arabic', '$quranicCount root-tagged words', () { setState(() => _arabicFilter = 'Quranic'); _tabCtrl.animateTo(3); }),
      (Icons.record_voice_over_outlined, 'MSA & Spoken Arabic', '$arPhraseCount phrases (Saudi/Gulf)', () { setState(() => _arabicFilter = 'Saudi & Gulf'); _tabCtrl.animateTo(3); }),
      (Icons.mosque_outlined, 'Hajj & Umrah Arabic', 'Emergency large-text mode', () { setState(() { _arabicFilter = 'Hajj & Umrah'; _emergencyLarge = true; }); _tabCtrl.animateTo(3); }),
      (Icons.translate_rounded, 'Urdu Academy', '9 extra letters + $urPhraseCount phrases', () => _tabCtrl.animateTo(4)),
      (Icons.draw_outlined, 'Arabic Handwriting', 'Finger-trace 28 letters', () => _openHandwriting(false)),
      (Icons.edit_note_rounded, 'Urdu Handwriting', 'Finger-trace Nastaliq letters', () => _openHandwriting(true)),
      (Icons.forum_outlined, 'Conversation Sim', '${dialogues.length} roleplay scenarios', () => _tabCtrl.animateTo(5)),
      (Icons.style_outlined, 'Smart Revision (SRS)', '${srsCards.length} flashcards (1–60d)', () {
        Navigator.of(context).push(MaterialPageRoute(builder: (_) => SrsRevisionSheet(cards: srsCards)));
      }),
      (Icons.psychology_outlined, 'Quran Hifz Planner', 'Memorize & revise Surahs', () => context.push('/quran-hifz')),
      (Icons.history_edu_outlined, '211 Islamic Stories', 'Prophets, Seerah & Sahabah', () => context.push('/wakiya')),
    ];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: const LinearGradient(colors: [Color(0xFF032D24), SalahColors.royalEmerald]),
            border: Border.all(color: SalahColors.champagneGold.withValues(alpha: 0.5)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Text('YOUR LEARNING ROADMAP', style: TextStyle(color: SalahColors.champagneGold, fontSize: 10.5, fontWeight: FontWeight.w800, letterSpacing: 1.2)),
                  const Spacer(),
                  InkWell(
                    onTap: _openGoalDialog,
                    child: Text('Edit ($_dailyGoalMin min/day)', style: const TextStyle(color: SalahColors.softGold, fontSize: 11.5, fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(_selectedGoalPath, style: const TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _statPill('$_xp XP', 'Points'),
                  _statPill('${_done.length}', 'Completed'),
                  _statPill('${srsCards.length}', 'Vocab Cards'),
                  _statPill('100%', 'Offline'),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        const SectionHeader(title: 'Suggested 50-Min Daily Programme'),
        const SizedBox(height: 6),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: const [
                _PlanRow('Noorani Qaida (Reading & Audio)', '10 min'),
                _PlanRow('Tajweed (Hafs Rules)', '5 min'),
                _PlanRow('Quranic Arabic Vocabulary', '10 min'),
                _PlanRow('Spoken Arabic (MSA / Saudi / Gulf)', '15 min'),
                _PlanRow('Urdu Reading, Writing & Speaking', '10 min'),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        const SectionHeader(title: 'All Learning Paths'),
        const SizedBox(height: 8),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.48,
          ),
          itemCount: paths.length,
          itemBuilder: (_, i) {
            final p = paths[i];
            return InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: p.$4,
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Icon(p.$1, color: SalahColors.champagneGold, size: 22),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(p.$2, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5)),
                          Text(p.$3, maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.bodySmall),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 12),
        Text(
          'Educational Notice: XP & streaks track study consistency only — not religious merit. Transliteration is a temporary aid; review Quran recitation with a qualified teacher.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }

  Widget _statPill(String val, String label) => Column(
        children: [
          Text(val, style: const TextStyle(color: SalahColors.champagneGold, fontSize: 16, fontWeight: FontWeight.w800)),
          Text(label, style: const TextStyle(color: Colors.white70, fontSize: 10.5)),
        ],
      );

  Widget _buildQaidaTab(List<Map<String, dynamic>> lessons) {
    final filtered = _qaidaLevel == 0
        ? lessons
        : lessons.where((l) => (l['level'] as num).toInt() == _qaidaLevel).toList();
    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        ElevatedButton.icon(
          onPressed: () => _openHandwriting(false),
          icon: const Icon(Icons.draw_rounded),
          label: const Text('Open Interactive Arabic Handwriting Pad (28 Letters)'),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 44,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [(0, 'All 4 Levels'), (1, 'L1: Alphabet'), (2, 'L2: Joining'), (3, 'L3: Harakat'), (4, 'L4: Advanced')]
                .map((e) => Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: ChoiceChip(
                        label: Text(e.$2, style: const TextStyle(fontSize: 11.5)),
                        selected: _qaidaLevel == e.$1,
                        onSelected: (_) => setState(() => _qaidaLevel = e.$1),
                      ),
                    ))
                .toList(),
          ),
        ),
        const SizedBox(height: 10),
        const SectionHeader(title: 'Structured Noorani Qaida Lessons'),
        const SizedBox(height: 6),
        ...filtered.map((ls) {
          final id = ls['id'].toString();
          final isDone = _done.contains(id);
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(child: Text(ls['title'].toString(), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5))),
                      SourceBadge(label: 'Level ${ls['level']}'),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ArabicText(ls['ar'].toString(), size: 24, textAlign: TextAlign.center, color: SalahColors.champagneGold),
                  Text(ls['tr'].toString(), textAlign: TextAlign.center, style: const TextStyle(fontStyle: FontStyle.italic, fontSize: 12)),
                  const SizedBox(height: 6),
                  Text(ls['en'].toString(), style: const TextStyle(fontSize: 13.5, height: 1.5)),
                  const SizedBox(height: 6),
                  Text('Tip: ${ls['tip']}', style: Theme.of(context).textTheme.bodySmall),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      IconButton(
                        tooltip: 'Listen',
                        icon: const Icon(Icons.volume_up_rounded, color: SalahColors.champagneGold),
                        onPressed: () => NativeBridge.speakText(text: ls['example_word'].toString(), lang: 'ar'),
                      ),
                      Text('${ls['example_word']} (${ls['example_tr']})', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5)),
                      const Spacer(),
                      FilledButton.tonalIcon(
                        onPressed: () => _markDone(id),
                        icon: Icon(isDone ? Icons.check_circle : Icons.check, size: 16),
                        label: Text(isDone ? 'Done' : 'Complete', style: const TextStyle(fontSize: 12)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        }),
        const SizedBox(height: 12),
        const SectionHeader(title: '28 Arabic Letters (Tap to Hear Bundled Audio)'),
        const SizedBox(height: 6),
        ...List.generate(_arabicLetters.length, (i) {
          final l = _arabicLetters[i];
          final rawId = 'ar_l${(i + 1).toString().padLeft(2, '0')}';
          return Card(
            margin: const EdgeInsets.only(bottom: 6),
            child: ListTile(
              onTap: () => _speakRaw(rawId, '${l.$1} — ${l.$2}', 'Sound: ${l.$3}'),
              leading: SizedBox(width: 44, child: ArabicText(l.$1, size: 32, textAlign: TextAlign.center, color: SalahColors.champagneGold)),
              title: Text('${l.$2} (${l.$3})', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
              subtitle: Text('Forms: ${l.$4}\n${l.$5}', style: const TextStyle(fontSize: 11.5)),
              isThreeLine: true,
              trailing: const Icon(Icons.volume_up_rounded, color: SalahColors.champagneGold),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildTajweedTab(List<Map<String, dynamic>> lessons) {
    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        Card(
          color: SalahColors.champagneGold.withValues(alpha: 0.14),
          child: const Padding(
            padding: EdgeInsets.all(12),
            child: Text(
              'Default recitation tradition: Hafs \'an \'Asim. For verified Tajweed certification, always recite regularly before a qualified Quran teacher.',
              style: TextStyle(fontSize: 12.5, height: 1.45),
            ),
          ),
        ),
        const SizedBox(height: 10),
        ...lessons.map((tj) {
          final id = tj['id'].toString();
          final isDone = _done.contains(id);
          final examples = ((tj['examples'] as List?) ?? const []).map((e) => e.toString()).toList();
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: Padding(
              padding: const EdgeInsets.all(15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(child: Text(tj['title'].toString(), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15))),
                      SourceBadge(label: tj['rule'].toString()),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ArabicText(tj['ar'].toString(), size: 22, textAlign: TextAlign.center, color: SalahColors.champagneGold),
                  const SizedBox(height: 6),
                  Text(tj['summary'].toString(), style: const TextStyle(fontSize: 13.5, height: 1.5)),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: examples.map((ex) => Chip(label: Text(ex, style: const TextStyle(fontSize: 11.5)))).toList(),
                  ),
                  const SizedBox(height: 6),
                  Text(tj['mistake'].toString(), style: const TextStyle(fontSize: 12, color: SalahColors.warningAmber, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      IconButton(
                        tooltip: 'Share Rule',
                        icon: const Icon(Icons.share_outlined, size: 19, color: SalahColors.champagneGold),
                        onPressed: () => ShareHelper.shareText(
                          title: 'Tajweed — ${tj['title']}',
                          arabic: tj['ar'].toString(),
                          body: '${tj['summary']}\n${tj['mistake']}',
                        ),
                      ),
                      FilledButton.tonalIcon(
                        onPressed: () => _markDone(id),
                        icon: Icon(isDone ? Icons.check_circle : Icons.check, size: 16),
                        label: Text(isDone ? 'Mastered' : 'Mark Done', style: const TextStyle(fontSize: 12)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildArabicTab(List<Map<String, dynamic>> quranic, List<Map<String, dynamic>> phrases) {
    final filters = ['Quranic', 'Greetings', 'Saudi & Gulf', 'Travel & City', 'Hajj & Umrah'];
    final isQuranic = _arabicFilter == 'Quranic';
    final shownPhrases = phrases.where((p) => p['cat'] == _arabicFilter).toList();

    return Column(
      children: [
        SizedBox(
          height: 46,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
            children: filters
                .map((f) => Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: ChoiceChip(
                        label: Text(f, style: const TextStyle(fontSize: 11.5)),
                        selected: _arabicFilter == f,
                        onSelected: (_) => setState(() => _arabicFilter = f),
                      ),
                    ))
                .toList(),
          ),
        ),
        if (_arabicFilter == 'Hajj & Umrah')
          SwitchListTile(
            dense: true,
            title: const Text('Emergency Large-Text Mode (Show driver/guard)', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5)),
            value: _emergencyLarge,
            onChanged: (v) => setState(() => _emergencyLarge = v),
          ),
        Expanded(
          child: isQuranic
              ? ListView.builder(
                  padding: const EdgeInsets.fromLTRB(14, 6, 14, 24),
                  itemCount: quranic.length,
                  itemBuilder: (_, i) {
                    final w = quranic[i];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: SizedBox(width: 64, child: ArabicText(w['ar'].toString(), size: 22, textAlign: TextAlign.center, color: SalahColors.champagneGold)),
                        title: Text('${w['en']}  (${w['tr']})', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
                        subtitle: Text('Urdu: ${w['ur']}  •  Root: ${w['root']}  •  ${w['pos']} (${w['ref']})', style: const TextStyle(fontSize: 11.5)),
                        trailing: IconButton(
                          icon: const Icon(Icons.volume_up_rounded, color: SalahColors.champagneGold),
                          onPressed: () => NativeBridge.speakText(text: w['ar'].toString(), lang: 'ar'),
                        ),
                      ),
                    );
                  },
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(14, 6, 14, 24),
                  itemCount: shownPhrases.length,
                  itemBuilder: (_, i) {
                    final p = shownPhrases[i];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                Expanded(child: Text(p['en'].toString(), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5))),
                                SourceBadge(label: p['dialect'].toString()),
                              ],
                            ),
                            const SizedBox(height: 6),
                            ArabicText(p['ar'].toString(), size: _emergencyLarge ? 32 : 22, textAlign: TextAlign.right),
                            Text(p['tr'].toString(), style: const TextStyle(fontStyle: FontStyle.italic, fontSize: 13, color: SalahColors.champagneGold)),
                            const SizedBox(height: 3),
                            Row(
                              children: [
                                Expanded(child: Text(p['note'].toString(), style: Theme.of(context).textTheme.bodySmall)),
                                IconButton(
                                  icon: const Icon(Icons.volume_up_rounded, color: SalahColors.champagneGold),
                                  onPressed: () => NativeBridge.speakText(text: p['ar'].toString(), lang: 'ar'),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.share_outlined, size: 18),
                                  onPressed: () => ShareHelper.shareText(
                                    title: p['en'].toString(),
                                    arabic: p['ar'].toString(),
                                    transliteration: p['tr'].toString(),
                                    body: '${p['dialect']} • ${p['note']}',
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildUrduTab(List<Map<String, dynamic>> urPhrases) {
    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        ElevatedButton.icon(
          onPressed: () => _openHandwriting(true),
          icon: const Icon(Icons.edit_note_rounded),
          label: const Text('Open Urdu Nastaliq Handwriting Pad'),
        ),
        const SizedBox(height: 12),
        const SectionHeader(title: '9 Extra Urdu Letters (Tap for Audio)'),
        const SizedBox(height: 6),
        ...List.generate(_urduExtraLetters.length, (i) {
          final l = _urduExtraLetters[i];
          return Card(
            margin: const EdgeInsets.only(bottom: 6),
            child: ListTile(
              onTap: () => _speakRaw('ur_l${(i + 1).toString().padLeft(2, '0')}', '${l.$1} — ${l.$2}', l.$3),
              leading: SizedBox(
                width: 44,
                child: Text(l.$1, textAlign: TextAlign.center, style: const TextStyle(fontFamily: 'NotoNastaliqUrdu', fontSize: 28, color: SalahColors.champagneGold)),
              ),
              title: Text('${l.$2} (${l.$3})', style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text(l.$4),
              trailing: const Icon(Icons.volume_up_rounded, color: SalahColors.champagneGold),
            ),
          );
        }),
        const SizedBox(height: 12),
        const SectionHeader(title: 'Do-Chashmi He (ھ) Aspirations'),
        const SizedBox(height: 6),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _urduBlends
                  .map((b) => Chip(label: Text('${b.$1} (${b.$2}) • ${b.$3}', style: const TextStyle(fontSize: 11.5))))
                  .toList(),
            ),
          ),
        ),
        const SizedBox(height: 14),
        const SectionHeader(title: 'Urdu Phrases, Grammar & Proverbs'),
        const SizedBox(height: 6),
        ...urPhrases.map((u) => Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(child: Text(u['en'].toString(), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14))),
                        SourceBadge(label: u['cat'].toString()),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Directionality(
                      textDirection: TextDirection.rtl,
                      child: Text(
                        u['ur'].toString(),
                        style: const TextStyle(fontFamily: 'NotoNastaliqUrdu', fontSize: 22, height: 2.0, color: SalahColors.champagneGold),
                      ),
                    ),
                    Text(u['tr'].toString(), style: const TextStyle(fontStyle: FontStyle.italic, fontSize: 12.5)),
                    Row(
                      children: [
                        Expanded(child: Text(u['note'].toString(), style: Theme.of(context).textTheme.bodySmall)),
                        IconButton(
                          icon: const Icon(Icons.volume_up_rounded, color: SalahColors.champagneGold),
                          onPressed: () => NativeBridge.speakText(text: u['ur'].toString(), lang: 'ur'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            )),
      ],
    );
  }

  Widget _buildPracticeTab(
    List<Map<String, String>> srsCards,
    List<Map<String, dynamic>> dialogues,
    List<Map<String, dynamic>> exercises,
  ) {
    final q = _dictQuery.trim().toLowerCase();
    final dictMatches = q.isEmpty
        ? srsCards.take(8).toList()
        : srsCards.where((c) =>
            (c['meaning'] ?? '').toLowerCase().contains(q) ||
            (c['tr'] ?? '').toLowerCase().contains(q) ||
            (c['extra'] ?? '').toLowerCase().contains(q) ||
            (c['term'] ?? '').contains(_dictQuery.trim())).take(20).toList();

    final ex = exercises[_quizIdx % exercises.length];
    final opts = ((ex['opts'] as List?) ?? const []).map((e) => e.toString()).toList();
    final ans = ex['ans'].toString();

    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        // SM-2 Smart Revision Launcher
        Card(
          color: SalahColors.deepEmerald,
          child: ListTile(
            leading: const Icon(Icons.style_rounded, color: SalahColors.champagneGold, size: 30),
            title: const Text('Smart Revision Flashcards (SRS)', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
            subtitle: Text('${srsCards.length} cards • 1 / 3 / 7 / 14 / 30 / 60 day intervals', style: const TextStyle(color: SalahColors.softGold, fontSize: 12)),
            trailing: const Icon(Icons.arrow_forward_rounded, color: SalahColors.champagneGold),
            onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => SrsRevisionSheet(cards: srsCards))),
          ),
        ),
        const SizedBox(height: 16),

        // Conversation Roleplay Simulator
        const SectionHeader(title: 'Interactive Conversation Roleplay'),
        const SizedBox(height: 6),
        ...dialogues.map((d) => Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: const Icon(Icons.forum_outlined, color: SalahColors.champagneGold),
                title: Text(d['title'].toString(), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                subtitle: Text('${d['dialect']} • ${(d['turns'] as List).length} turns • Unlimited retries', style: const TextStyle(fontSize: 12)),
                trailing: const Icon(Icons.play_arrow_rounded, color: SalahColors.champagneGold),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => ConversationSimulatorSheet(
                      dialogue: d,
                      onComplete: () => _markDone('dlg_${d['id']}'),
                    ),
                  ),
                ),
              ),
            )),
        const SizedBox(height: 16),

        // Offline Multilingual Dictionary
        const SectionHeader(title: 'Offline Multilingual Dictionary (AR ↔ EN ↔ UR)'),
        const SizedBox(height: 6),
        TextField(
          onChanged: (v) => setState(() => _dictQuery = v),
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.search),
            hintText: 'Lookup English, Arabic, Urdu or Roman (e.g., mercy, rizq, paani)...',
          ),
        ),
        const SizedBox(height: 8),
        ...dictMatches.map((m) => Card(
              margin: const EdgeInsets.only(bottom: 6),
              child: ListTile(
                dense: true,
                title: Text('${m['meaning']}  •  ${m['tr']}', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                subtitle: Text('${m['term']}  |  ${m['tag']}  |  ${m['extra']}', maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11.5)),
                trailing: IconButton(
                  icon: const Icon(Icons.volume_up_rounded, size: 19, color: SalahColors.champagneGold),
                  onPressed: () => NativeBridge.speakText(
                    text: m['term'] ?? '',
                    lang: (m['tag'] ?? '').contains('Urdu') ? 'ur' : 'ar',
                  ),
                ),
              ),
            )),
        const SizedBox(height: 16),

        // Interactive Multi-Track Quiz
        SectionHeader(title: 'Quick Quiz (${(_quizIdx % exercises.length) + 1}/${exercises.length} • Score: $_quizScore)'),
        const SizedBox(height: 6),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SourceBadge(label: ex['track'].toString()),
                const SizedBox(height: 8),
                Text(ex['q'].toString(), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15.5)),
                const SizedBox(height: 10),
                ...opts.map((opt) {
                  final sel = _quizPicked == opt;
                  final ok = opt == ans;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _quizPicked == null
                            ? null
                            : (ok ? SalahColors.successJade : (sel ? SalahColors.errorRose : null)),
                        foregroundColor: _quizPicked != null && (ok || sel) ? Colors.white : null,
                      ),
                      onPressed: _quizPicked != null
                          ? null
                          : () => setState(() {
                                _quizPicked = opt;
                                if (ok) _quizScore++;
                              }),
                      child: Text(opt, style: const TextStyle(fontSize: 14.5)),
                    ),
                  );
                }),
                if (_quizPicked != null)
                  OutlinedButton(
                    onPressed: () => setState(() {
                      _quizPicked = null;
                      _quizIdx++;
                    }),
                    child: const Text('Next Question →'),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _PlanRow extends StatelessWidget {
  final String title;
  final String dur;
  const _PlanRow(this.title, this.dur);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          const Icon(Icons.check_circle_outline, size: 16, color: SalahColors.champagneGold),
          const SizedBox(width: 8),
          Expanded(child: Text(title, style: const TextStyle(fontSize: 13))),
          Text(dur, style: const TextStyle(fontWeight: FontWeight.w800, color: SalahColors.champagneGold, fontSize: 12.5)),
        ],
      ),
    );
  }
}
