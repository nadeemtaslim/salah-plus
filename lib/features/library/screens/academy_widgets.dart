import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/services/native_bridge.dart';
import '../../../core/services/share_helper.dart';
import '../../../core/theme/salah_colors.dart';
import '../../../shared/widgets/luxury_components.dart';

/// Interactive Finger-Tracing Handwriting Pad with dotted Arabic / Urdu letter template guide.
class HandwritingTraceSheet extends StatefulWidget {
  final String title;
  final List<String> letters;
  final bool isUrdu;

  const HandwritingTraceSheet({
    super.key,
    required this.title,
    required this.letters,
    this.isUrdu = false,
  });

  @override
  State<HandwritingTraceSheet> createState() => _HandwritingTraceSheetState();
}

class _HandwritingTraceSheetState extends State<HandwritingTraceSheet> {
  int _idx = 0;
  bool _showGuide = true;
  final List<List<Offset>> _strokes = [];
  List<Offset> _current = [];

  @override
  Widget build(BuildContext context) {
    final letter = widget.letters[_idx % widget.letters.length];
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final canvasBg = isDark ? const Color(0xFF0A221C) : const Color(0xFFFAF9F5);
    final inkColor = isDark ? SalahColors.champagneGold : SalahColors.deepEmerald;

    return Scaffold(
      appBar: AppBar(
        title: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text(widget.title)),
        actions: [
          IconButton(
            tooltip: _showGuide ? 'Hide Guide' : 'Show Guide',
            icon: Icon(_showGuide ? Icons.visibility_rounded : Icons.visibility_off_rounded),
            onPressed: () => setState(() => _showGuide = !_showGuide),
          ),
          IconButton(
            tooltip: 'Clear Canvas',
            icon: const Icon(Icons.cleaning_services_outlined),
            onPressed: () => setState(_strokes.clear),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 6),
            child: Row(
              children: [
                Text(
                  'Letter ${_idx + 1} / ${widget.letters.length}  •  Trace Right → Left',
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                ),
                const Spacer(),
                IconButton(
                  tooltip: 'Pronounce',
                  icon: const Icon(Icons.volume_up_rounded, color: SalahColors.champagneGold),
                  onPressed: () => NativeBridge.speakText(text: letter, lang: widget.isUrdu ? 'ur' : 'ar'),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 46,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: widget.letters.length,
              itemBuilder: (_, i) {
                final sel = i == _idx;
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    label: Text(
                      widget.letters[i],
                      style: TextStyle(
                        fontFamily: widget.isUrdu ? 'NotoNastaliqUrdu' : 'Amiri',
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    selected: sel,
                    onSelected: (_) => setState(() {
                      _idx = i;
                      _strokes.clear();
                    }),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: canvasBg,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: SalahColors.champagneGold.withValues(alpha: 0.55), width: 1.5),
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Baseline guide rule
                      Positioned(
                        left: 20,
                        right: 20,
                        top: 0,
                        bottom: 0,
                        child: CustomPaint(painter: _WritingLinesPainter(isDark: isDark)),
                      ),
                      if (_showGuide)
                        IgnorePointer(
                          child: Text(
                            letter,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: widget.isUrdu ? 'NotoNastaliqUrdu' : 'Amiri',
                              fontSize: 210,
                              color: SalahColors.champagneGold.withValues(alpha: 0.22),
                              height: 1.2,
                            ),
                          ),
                        ),
                      GestureDetector(
                        onPanStart: (d) {
                          setState(() {
                            _current = [d.localPosition];
                            _strokes.add(_current);
                          });
                        },
                        onPanUpdate: (d) {
                          setState(() => _current.add(d.localPosition));
                        },
                        onPanEnd: (_) => _current = [],
                        child: SizedBox.expand(
                          child: CustomPaint(
                            painter: _StrokePainter(strokes: _strokes, color: inkColor),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => setState(_strokes.clear),
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text('Clear'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => setState(() {
                        _idx = (_idx + 1) % widget.letters.length;
                        _strokes.clear();
                      }),
                      icon: const Icon(Icons.arrow_forward_rounded),
                      label: const Text('Next Letter'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WritingLinesPainter extends CustomPainter {
  final bool isDark;
  _WritingLinesPainter({required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = (isDark ? Colors.white : Colors.black).withValues(alpha: 0.1)
      ..strokeWidth = 1;
    canvas.drawLine(Offset(0, size.height * 0.35), Offset(size.width, size.height * 0.35), p);
    canvas.drawLine(Offset(0, size.height * 0.65), Offset(size.width, size.height * 0.65), p);
  }

  @override
  bool shouldRepaint(covariant _WritingLinesPainter oldDelegate) => oldDelegate.isDark != isDark;
}

class _StrokePainter extends CustomPainter {
  final List<List<Offset>> strokes;
  final Color color;
  _StrokePainter({required this.strokes, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 9.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    for (final s in strokes) {
      if (s.length < 2) continue;
      final path = Path()..moveTo(s.first.dx, s.first.dy);
      for (int i = 1; i < s.length; i++) {
        path.lineTo(s[i].dx, s[i].dy);
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _StrokePainter oldDelegate) => true;
}

/// Interactive Branching Offline Roleplay Conversation Simulator.
class ConversationSimulatorSheet extends StatefulWidget {
  final Map<String, dynamic> dialogue;
  final VoidCallback onComplete;

  const ConversationSimulatorSheet({
    super.key,
    required this.dialogue,
    required this.onComplete,
  });

  @override
  State<ConversationSimulatorSheet> createState() => _ConversationSimulatorSheetState();
}

class _ConversationSimulatorSheetState extends State<ConversationSimulatorSheet> {
  int _turnIdx = 0;
  int? _selectedOpt;
  int _correctCount = 0;

  @override
  Widget build(BuildContext context) {
    final turns = ((widget.dialogue['turns'] as List?) ?? const []).cast<Map<String, dynamic>>();
    final finished = _turnIdx >= turns.length;

    return Scaffold(
      appBar: AppBar(
        title: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(widget.dialogue['title'].toString()),
        ),
      ),
      body: finished
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.check_circle_rounded, size: 64, color: SalahColors.successJade),
                    const SizedBox(height: 12),
                    const Text('Dialogue Complete!', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 6),
                    Text('Score: $_correctCount / ${turns.length} first-try responses'),
                    const SizedBox(height: 18),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        OutlinedButton(
                          onPressed: () => setState(() {
                            _turnIdx = 0;
                            _selectedOpt = null;
                            _correctCount = 0;
                          }),
                          child: const Text('Practice Again'),
                        ),
                        const SizedBox(width: 12),
                        ElevatedButton(
                          onPressed: () {
                            widget.onComplete();
                            Navigator.pop(context);
                          },
                          child: const Text('Finish'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            )
          : Builder(
              builder: (_) {
                final turn = turns[_turnIdx];
                final opts = ((turn['options'] as List?) ?? const []).cast<Map<String, dynamic>>();
                final pickedMap = _selectedOpt != null ? opts[_selectedOpt!] : null;
                final isCorrect = pickedMap?['correct'] == true;

                return ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Text(
                      '${widget.dialogue['dialect']} • Turn ${_turnIdx + 1} / ${turns.length}',
                      style: const TextStyle(color: SalahColors.champagneGold, fontWeight: FontWeight.w800, fontSize: 12),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        gradient: const LinearGradient(colors: [SalahColors.deepEmerald, SalahColors.royalEmerald]),
                        border: Border.all(color: SalahColors.champagneGold.withValues(alpha: 0.5)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          ArabicText(turn['prompt_ar'].toString(), size: 25, color: Colors.white),
                          const SizedBox(height: 6),
                          Text(
                            turn['prompt_tr'].toString(),
                            style: const TextStyle(color: SalahColors.softGold, fontStyle: FontStyle.italic, fontSize: 13.5),
                          ),
                          const SizedBox(height: 4),
                          Text(turn['prompt_en'].toString(), style: const TextStyle(color: Colors.white, fontSize: 14)),
                          const SizedBox(height: 8),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton.icon(
                              style: TextButton.styleFrom(foregroundColor: SalahColors.softGold),
                              onPressed: () => NativeBridge.speakText(
                                text: turn['prompt_ar'].toString(),
                                lang: widget.dialogue['dialect'].toString().contains('Urdu') ? 'ur' : 'ar',
                              ),
                              icon: const Icon(Icons.volume_up_rounded, size: 18),
                              label: const Text('Listen'),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text('Choose the best reply:', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                    const SizedBox(height: 8),
                    ...List.generate(opts.length, (i) {
                      final o = opts[i];
                      final selected = _selectedOpt == i;
                      final ok = o['correct'] == true;
                      Color? border;
                      if (_selectedOpt != null && selected) {
                        border = ok ? SalahColors.successJade : SalahColors.errorRose;
                      }
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                          side: BorderSide(color: border ?? Theme.of(context).dividerColor, width: border != null ? 2 : 1),
                        ),
                        child: ListTile(
                          title: Text(o['text'].toString(), style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                          trailing: selected ? Icon(ok ? Icons.check_circle : Icons.error_outline, color: border) : null,
                          onTap: () {
                            setState(() {
                              if (_selectedOpt == null && ok) _correctCount++;
                              _selectedOpt = i;
                            });
                          },
                        ),
                      );
                    }),
                    if (pickedMap != null) ...[
                      const SizedBox(height: 8),
                      Card(
                        color: (isCorrect ? SalahColors.successJade : SalahColors.errorRose).withValues(alpha: 0.14),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isCorrect ? 'Correct!' : 'Try Again — Explanation:',
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: isCorrect ? SalahColors.successJade : SalahColors.errorRose,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(pickedMap['explain'].toString(), style: const TextStyle(fontSize: 13.5, height: 1.45)),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (isCorrect)
                        ElevatedButton.icon(
                          onPressed: () => setState(() {
                            _turnIdx++;
                            _selectedOpt = null;
                          }),
                          icon: const Icon(Icons.arrow_forward_rounded),
                          label: Text(_turnIdx + 1 < turns.length ? 'Next Turn' : 'Complete Dialogue'),
                        )
                      else
                        OutlinedButton(
                          onPressed: () => setState(() => _selectedOpt = null),
                          child: const Text('Retry Unlimited'),
                        ),
                    ],
                  ],
                );
              },
            ),
    );
  }
}

/// Offline Spaced-Repetition Flashcard Engine (intervals: 1, 3, 7, 14, 30, 60 days).
class SrsRevisionSheet extends StatefulWidget {
  final List<Map<String, String>> cards;
  const SrsRevisionSheet({super.key, required this.cards});

  @override
  State<SrsRevisionSheet> createState() => _SrsRevisionSheetState();
}

class _SrsRevisionSheetState extends State<SrsRevisionSheet> {
  static const _intervals = [1, 3, 7, 14, 30, 60];
  int _idx = 0;
  bool _revealed = false;
  Map<String, int> _levels = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final sp = await SharedPreferences.getInstance();
    final raw = sp.getString('academy_srs_levels');
    if (raw != null && raw.isNotEmpty) {
      final decoded = (jsonDecode(raw) as Map).map((k, v) => MapEntry(k.toString(), (v as num).toInt()));
      if (mounted) setState(() => _levels = decoded);
    }
  }

  Future<void> _rate(String key, int delta) async {
    final cur = _levels[key] ?? 0;
    final next = (cur + delta).clamp(0, _intervals.length - 1);
    setState(() {
      _levels[key] = next;
      _revealed = false;
      _idx = (_idx + 1) % widget.cards.length;
    });
    final sp = await SharedPreferences.getInstance();
    await sp.setString('academy_srs_levels', jsonEncode(_levels));
    await sp.setInt('academy_xp', (sp.getInt('academy_xp') ?? 0) + (delta > 0 ? 10 : 3));
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.cards[_idx % widget.cards.length];
    final key = c['id'] ?? c['term'] ?? '$_idx';
    final lvl = _levels[key] ?? 0;
    final nextDays = _intervals[lvl.clamp(0, _intervals.length - 1)];

    return Scaffold(
      appBar: AppBar(
        title: const FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text('Smart Revision (SRS)')),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text(
              'Card ${_idx + 1} / ${widget.cards.length}  •  Interval: ${nextDays}d  •  Track: ${c['tag'] ?? 'Vocab'}',
              style: const TextStyle(color: SalahColors.champagneGold, fontWeight: FontWeight.w700, fontSize: 12),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _revealed = !_revealed),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(28),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(28),
                    gradient: const LinearGradient(colors: [Color(0xFF032D24), SalahColors.royalEmerald]),
                    border: Border.all(color: SalahColors.champagneGold.withValues(alpha: 0.6), width: 1.4),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ArabicText(c['term'] ?? '', size: 42, color: SalahColors.champagneGold, textAlign: TextAlign.center),
                      const SizedBox(height: 10),
                      Text(
                        c['tr'] ?? '',
                        style: const TextStyle(color: SalahColors.softGold, fontStyle: FontStyle.italic, fontSize: 18),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      IconButton(
                        color: SalahColors.softGold,
                        icon: const Icon(Icons.volume_up_rounded, size: 28),
                        onPressed: () => NativeBridge.speakText(
                          text: c['term'] ?? '',
                          lang: (c['tag'] ?? '').contains('Urdu') ? 'ur' : 'ar',
                        ),
                      ),
                      if (_revealed) ...[
                        const Divider(color: Color(0x44D6B36A), height: 28),
                        Text(
                          c['meaning'] ?? '',
                          style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800),
                          textAlign: TextAlign.center,
                        ),
                        if ((c['extra'] ?? '').isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(
                            c['extra']!,
                            style: const TextStyle(color: Color(0xCCFAF9F5), fontSize: 13.5),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ] else ...[
                        const SizedBox(height: 24),
                        const Text('Tap card to reveal meaning', style: TextStyle(color: Colors.white60, fontSize: 13)),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (!_revealed)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => setState(() => _revealed = true),
                  child: const Text('Show Meaning'),
                ),
              )
            else
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => _rate(key, -2),
                      child: const Text('Again (1d)', style: TextStyle(fontSize: 11.5)),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => _rate(key, 0),
                      child: const Text('Hard', style: TextStyle(fontSize: 11.5)),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => _rate(key, 1),
                      child: const Text('Good', style: TextStyle(fontSize: 11.5)),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: SalahColors.successJade, foregroundColor: Colors.white),
                      onPressed: () => _rate(key, 2),
                      child: const Text('Easy', style: TextStyle(fontSize: 11.5)),
                    ),
                  ),
                ],
              ),
            const SizedBox(height: 6),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () => ShareHelper.shareText(
                  title: 'Vocabulary Card — ${c['tag'] ?? 'Academy'}',
                  arabic: c['term'] ?? '',
                  transliteration: c['tr'] ?? '',
                  body: '${c['meaning'] ?? ''} ${c['extra'] ?? ''}'.trim(),
                ),
                icon: const Icon(Icons.share_outlined, size: 16),
                label: const Text('Share'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
