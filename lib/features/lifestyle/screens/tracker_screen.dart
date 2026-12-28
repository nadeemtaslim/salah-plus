import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/services/content_repository.dart';
import '../../../core/services/local_db.dart';
import '../../../core/theme/salah_colors.dart';
import '../../../shared/widgets/luxury_components.dart';

/// Complete 3-Tab Private Worship Tracker:
/// 1) Namaz (5 daily prayers + Jamaat + 7-day % + Qaza ledger)
/// 2) Ramadan (30-day fast grid, Taraweeh, Last 10 Nights & Charity)
/// 3) Quran Khatam (114 Surahs checklist + exact Ayah % out of 6,236!)
class TrackerScreen extends StatefulWidget {
  const TrackerScreen({super.key});

  @override
  State<TrackerScreen> createState() => _TrackerScreenState();
}

class _TrackerScreenState extends State<TrackerScreen> {
  static const _prayers = ['fajr', 'dhuhr', 'asr', 'maghrib', 'isha'];
  late String _todayKey;
  final Map<String, bool> _done = {};
  final Map<String, bool> _jamaat = {};
  final Map<String, int> _qaza = {};
  int _weekPrayedCount = 0;

  // Ramadan state (persisted locally via SharedPreferences)
  final Map<int, String> _fastDays = {}; // day 1..30 -> 'fasted' | 'missed' | ''
  int _taraweehNights = 0;
  int _charityCount = 0;
  Set<int> _lastTenDone = {};

  // Quran Khatam state
  Set<int> _completedSurahs = {};

  @override
  void initState() {
    super.initState();
    final n = DateTime.now();
    _todayKey = '${n.year}-${n.month.toString().padLeft(2, '0')}-${n.day.toString().padLeft(2, '0')}';
    _load();
  }

  Future<void> _load() async {
    final logs = await LocalDb.instance.queryAll('prayer_logs');
    final qaza = await LocalDb.instance.queryAll('qaza_ledger');
    final sp = await SharedPreferences.getInstance();

    final weekKeys = List.generate(7, (i) {
      final d = DateTime.now().subtract(Duration(days: i));
      return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
    }).toSet();

    int wk = 0;
    final todayDone = <String, bool>{};
    final todayJam = <String, bool>{};
    for (final r in logs) {
      final dk = r['date_key'].toString();
      if (r['status'] == 'prayed' && weekKeys.contains(dk)) wk++;
      if (dk == _todayKey) {
        final p = r['prayer'].toString();
        todayDone[p] = r['status'] == 'prayed';
        todayJam[p] = (r['jamaat'] as int?) == 1;
      }
    }

    final fDays = <int, String>{};
    for (int d = 1; d <= 30; d++) {
      final v = sp.getString('ramadan_fast_$d') ?? '';
      if (v.isNotEmpty) fDays[d] = v;
    }

    if (mounted) {
      setState(() {
        _done
          ..clear()
          ..addAll(todayDone);
        _jamaat
          ..clear()
          ..addAll(todayJam);
        _weekPrayedCount = wk;
        for (final q in qaza) {
          _qaza[q['prayer'].toString()] = (q['missed_count'] as int?) ?? 0;
        }
        _fastDays
          ..clear()
          ..addAll(fDays);
        _taraweehNights = sp.getInt('ramadan_taraweeh') ?? 0;
        _charityCount = sp.getInt('ramadan_charity') ?? 0;
        _lastTenDone = (sp.getStringList('ramadan_last10') ?? const []).map((e) => int.tryParse(e) ?? 0).where((e) => e > 0).toSet();
        _completedSurahs = (sp.getStringList('quran_khatam_surahs') ?? const []).map((e) => int.tryParse(e) ?? 0).where((e) => e > 0).toSet();
      });
    }
  }

  Future<void> _togglePrayer(String p, bool val, bool isJamaat) async {
    setState(() {
      _done[p] = val;
      _jamaat[p] = isJamaat;
    });
    await LocalDb.instance.upsert('prayer_logs', {
      'date_key': _todayKey,
      'prayer': p,
      'status': val ? 'prayed' : 'pending',
      'jamaat': isJamaat ? 1 : 0,
      'updated_at': DateTime.now().millisecondsSinceEpoch,
    }, pk: 'date_key');
    _load();
  }

  Future<void> _adjustQaza(String p, int delta) async {
    final next = ((_qaza[p] ?? 0) + delta).clamp(0, 99999);
    setState(() => _qaza[p] = next);
    await LocalDb.instance.upsert('qaza_ledger', {
      'prayer': p,
      'missed_count': next,
      'completed_count': 0,
    }, pk: 'prayer');
  }

  Future<void> _cycleRamadanDay(int day) async {
    final cur = _fastDays[day] ?? '';
    final next = cur == '' ? 'fasted' : (cur == 'fasted' ? 'missed' : '');
    setState(() => _fastDays[day] = next);
    final sp = await SharedPreferences.getInstance();
    await sp.setString('ramadan_fast_$day', next);
  }

  Future<void> _toggleSurahDone(int num) async {
    final next = Set<int>.from(_completedSurahs);
    if (!next.add(num)) next.remove(num);
    setState(() => _completedSurahs = next);
    final sp = await SharedPreferences.getInstance();
    await sp.setStringList('quran_khatam_surahs', next.map((e) => '$e').toList());
  }

  @override
  Widget build(BuildContext context) {
    final completedToday = _prayers.where((p) => _done[p] == true).length;
    final weekPct = ((_weekPrayedCount / 35) * 100).clamp(0, 100).round();
    final fastedCount = _fastDays.values.where((v) => v == 'fasted').length;
    final missedFastCount = _fastDays.values.where((v) => v == 'missed').length;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: const Text('Namaz, Ramadan & Quran')),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Namaz'),
              Tab(text: 'Ramadan'),
              Tab(text: 'Quran Khatam'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // TAB 1: NAMAZ & QAZA
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  color: SalahColors.deepEmerald,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('PRIVATE WORSHIP JOURNAL • ON DEVICE ONLY',
                            style: TextStyle(color: SalahColors.champagneGold, fontSize: 11, fontWeight: FontWeight.w800)),
                        const SizedBox(height: 6),
                        Text('Today: $completedToday / 5 Prayers  •  7-Day: $weekPct%',
                            style: const TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w800)),
                        const SizedBox(height: 8),
                        LinearProgressIndicator(
                          value: completedToday / 5,
                          color: SalahColors.champagneGold,
                          backgroundColor: Colors.white24,
                          minHeight: 8,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        const SizedBox(height: 6),
                        const Text('No leaderboards. No guilt messages. Track peacefully for your own growth.',
                            style: TextStyle(color: Color(0xCCFAF9F5), fontSize: 11.5)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                SectionHeader(title: "Today's Checklist ($_todayKey)"),
                const SizedBox(height: 8),
                Card(
                  child: Column(
                    children: _prayers.map((p) {
                      final d = _done[p] == true;
                      final j = _jamaat[p] == true;
                      return CheckboxListTile(
                        value: d,
                        activeColor: SalahColors.royalEmerald,
                        title: Text(p.toUpperCase(), style: const TextStyle(fontWeight: FontWeight.w700)),
                        subtitle: Text(d ? (j ? 'Prayed in Jamaat' : 'Prayed individually') : 'Tap to mark'),
                        secondary: TextButton(
                          onPressed: () => _togglePrayer(p, true, !j),
                          child: Text(j ? 'Jamaat ✓' : 'Jamaat', style: TextStyle(fontSize: 11, color: j ? SalahColors.champagneGold : null)),
                        ),
                        onChanged: (v) => _togglePrayer(p, v ?? false, j),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 16),
                const SectionHeader(title: 'Qaza (Missed Prayers) Ledger'),
                const SizedBox(height: 8),
                Card(
                  child: Column(
                    children: _prayers.map((p) {
                      final c = _qaza[p] ?? 0;
                      return ListTile(
                        title: Text(p.toUpperCase(), style: const TextStyle(fontWeight: FontWeight.w700)),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(icon: const Icon(Icons.remove_circle_outline), onPressed: () => _adjustQaza(p, -1)),
                            Text('$c', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                            IconButton(icon: const Icon(Icons.add_circle_outline), onPressed: () => _adjustQaza(p, 1)),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),

            // TAB 2: RAMADAN 30-DAY TRACKER
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  color: SalahColors.deepEmerald,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('RAMADAN COMPLETION TRACKER',
                            style: TextStyle(color: SalahColors.champagneGold, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1.2)),
                        const SizedBox(height: 6),
                        Text('$fastedCount / 30 Fasts Completed  •  $missedFastCount Missed',
                            style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
                        const SizedBox(height: 8),
                        LinearProgressIndicator(
                          value: fastedCount / 30,
                          color: SalahColors.champagneGold,
                          backgroundColor: Colors.white24,
                          minHeight: 8,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        const SizedBox(height: 6),
                        const Text('Tap any day below to cycle: Pending → Fasted (Green) → Missed (Amber).',
                            style: TextStyle(color: Colors.white70, fontSize: 11.5)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 6,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                  ),
                  itemCount: 30,
                  itemBuilder: (ctx, i) {
                    final day = i + 1;
                    final st = _fastDays[day] ?? '';
                    final bg = st == 'fasted'
                        ? SalahColors.successJade
                        : (st == 'missed' ? SalahColors.warningAmber : Theme.of(context).cardColor);
                    final fg = st.isNotEmpty ? Colors.white : null;
                    return InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () => _cycleRamadanDay(day),
                      child: Container(
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: bg,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: SalahColors.champagneGold.withValues(alpha: 0.45)),
                        ),
                        child: Text('$day', style: TextStyle(fontWeight: FontWeight.w800, color: fg)),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 16),
                Card(
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.nights_stay_outlined, color: SalahColors.champagneGold),
                        title: const Text('Taraweeh Nights Prayed', style: TextStyle(fontWeight: FontWeight.w700)),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.remove_circle_outline),
                              onPressed: () async {
                                final v = (_taraweehNights - 1).clamp(0, 30);
                                setState(() => _taraweehNights = v);
                                (await SharedPreferences.getInstance()).setInt('ramadan_taraweeh', v);
                              },
                            ),
                            Text('$_taraweehNights', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                            IconButton(
                              icon: const Icon(Icons.add_circle_outline),
                              onPressed: () async {
                                final v = (_taraweehNights + 1).clamp(0, 30);
                                setState(() => _taraweehNights = v);
                                (await SharedPreferences.getInstance()).setInt('ramadan_taraweeh', v);
                              },
                            ),
                          ],
                        ),
                      ),
                      ListTile(
                        leading: const Icon(Icons.volunteer_activism_outlined, color: SalahColors.champagneGold),
                        title: const Text('Charity / Sadaqah Days', style: TextStyle(fontWeight: FontWeight.w700)),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.remove_circle_outline),
                              onPressed: () async {
                                final v = (_charityCount - 1).clamp(0, 30);
                                setState(() => _charityCount = v);
                                (await SharedPreferences.getInstance()).setInt('ramadan_charity', v);
                              },
                            ),
                            Text('$_charityCount', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                            IconButton(
                              icon: const Icon(Icons.add_circle_outline),
                              onPressed: () async {
                                final v = (_charityCount + 1).clamp(0, 30);
                                setState(() => _charityCount = v);
                                (await SharedPreferences.getInstance()).setInt('ramadan_charity', v);
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                const SectionHeader(title: 'Last 10 Nights (Laylat al-Qadr Focus)'),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: List.generate(10, (i) {
                    final n = 21 + i;
                    final isOdd = n.isOdd;
                    final sel = _lastTenDone.contains(n);
                    return FilterChip(
                      label: Text('Night $n${isOdd ? " ★" : ""}'),
                      selected: sel,
                      onSelected: (_) async {
                        final next = Set<int>.from(_lastTenDone);
                        if (!next.add(n)) next.remove(n);
                        setState(() => _lastTenDone = next);
                        (await SharedPreferences.getInstance())
                            .setStringList('ramadan_last10', next.map((e) => '$e').toList());
                      },
                    );
                  }),
                ),
              ],
            ),

            // TAB 3: QURAN KHATAM TRACKER (ALL 114 SURAHS / 6,236 AYAHS)
            FutureBuilder<List<SurahMeta>>(
              future: ContentRepository.instance.getSurahs(),
              builder: (ctx, snap) {
                if (!snap.hasData) return const Center(child: CircularProgressIndicator());
                final surahs = snap.data!;
                final completedAyahs = surahs
                    .where((s) => _completedSurahs.contains(s.number))
                    .fold<int>(0, (acc, s) => acc + s.numberOfAyahs);
                final frac = completedAyahs / 6236.0;
                final pct = (frac * 100).round();

                return ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Card(
                      color: SalahColors.deepEmerald,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('QURAN KHATAM PROGRESS',
                                style: TextStyle(color: SalahColors.champagneGold, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1.2)),
                            const SizedBox(height: 6),
                            Text('${_completedSurahs.length} / 114 Surahs  •  $pct% ($completedAyahs / 6,236 Ayahs)',
                                style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w800)),
                            const SizedBox(height: 8),
                            LinearProgressIndicator(
                              value: frac,
                              color: SalahColors.champagneGold,
                              backgroundColor: Colors.white24,
                              minHeight: 8,
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    ...surahs.map((s) {
                      final done = _completedSurahs.contains(s.number);
                      return Card(
                        margin: const EdgeInsets.only(bottom: 6),
                        child: CheckboxListTile(
                          value: done,
                          activeColor: SalahColors.royalEmerald,
                          title: Text('${s.number}. ${s.englishName}', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                          subtitle: Text('${s.numberOfAyahs} Ayahs • ${s.revelationType}'),
                          secondary: IconButton(
                            tooltip: 'Read Surah',
                            icon: const Icon(Icons.menu_book_outlined, color: SalahColors.champagneGold),
                            onPressed: () => context.push('/quran/read/${s.number}'),
                          ),
                          onChanged: (_) => _toggleSurahDone(s.number),
                        ),
                      );
                    }),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
