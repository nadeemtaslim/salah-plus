import 'package:flutter/material.dart';
import '../../../core/services/local_db.dart';
import '../../../core/theme/salah_colors.dart';
import '../../../shared/widgets/luxury_components.dart';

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
    if (mounted) {
      setState(() {
        for (final r in logs) {
          if (r['date_key'] == _todayKey) {
            final p = r['prayer'].toString();
            _done[p] = r['status'] == 'prayed';
            _jamaat[p] = (r['jamaat'] as int?) == 1;
          }
        }
        for (final q in qaza) {
          _qaza[q['prayer'].toString()] = (q['missed_count'] as int?) ?? 0;
        }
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

  @override
  Widget build(BuildContext context) {
    final completed = _prayers.where((p) => _done[p] == true).length;
    return Scaffold(
      appBar: AppBar(title: const Text('Prayer & Qaza Tracker')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: SalahColors.deepEmerald,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Private Worship Journal • Stored Only On Device',
                      style: TextStyle(color: SalahColors.champagneGold, fontSize: 11.5, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  Text('Today: $completed / 5 Prayers', style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 6),
                  LinearProgressIndicator(
                    value: completed / 5,
                    color: SalahColors.champagneGold,
                    backgroundColor: Colors.white24,
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  const SizedBox(height: 6),
                  const Text('No public leaderboards. No guilt-based messages. Pause anytime.',
                      style: TextStyle(color: Color(0xCCFAF9F5), fontSize: 11.5)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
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
          SectionHeader(title: 'Qaza (Missed Prayers) Ledger'),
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
    );
  }
}
