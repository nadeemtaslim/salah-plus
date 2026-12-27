import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/services/local_db.dart';
import '../../../core/theme/salah_colors.dart';
import '../../../shared/widgets/luxury_components.dart';

class TasbihScreen extends StatefulWidget {
  const TasbihScreen({super.key});

  @override
  State<TasbihScreen> createState() => _TasbihScreenState();
}

class _TasbihScreenState extends State<TasbihScreen> {
  static const _presets = [
    ('subhanallah', 'SubhanAllah', 'سُبْحَانَ ٱللَّٰهِ', 33),
    ('alhamdulillah', 'Alhamdulillah', 'ٱلْحَمْدُ لِلَّٰهِ', 33),
    ('allahuakbar', 'Allahu Akbar', 'ٱللَّٰهُ أَكْبَرُ', 34),
    ('istighfar', 'Astaghfirullah', 'أَسْتَغْفِرُ ٱللَّٰهَ', 100),
    ('tahlil', 'La ilaha illallah', 'لَا إِلَٰهَ إِلَّا ٱللَّٰهُ', 100),
    ('bihamdihi', 'SubhanAllahi wa bihamdihi', 'سُبْحَانَ ٱللَّٰهِ وَبِحَمْدِهِ', 100),
    ('salawat', 'Salawat / Durood', 'ٱللَّٰهُمَّ صَلِّ عَلَىٰ مُحَمَّدٍ', 100),
  ];

  String _id = 'subhanallah';
  String _label = 'SubhanAllah';
  String _arabic = 'سُبْحَانَ ٱللَّٰهِ';
  int _count = 0;
  int _target = 33;
  int _lifetime = 0;
  bool _haptic = true;

  @override
  void initState() {
    super.initState();
    _loadCurrent();
  }

  Future<void> _loadCurrent() async {
    final rows = await LocalDb.instance.queryAll('tasbih_counters');
    final found = rows.where((r) => r['id'] == _id).toList();
    if (found.isNotEmpty && mounted) {
      setState(() {
        _count = (found.first['count'] as int?) ?? 0;
        _target = (found.first['target'] as int?) ?? _target;
        _lifetime = (found.first['total_lifetime'] as int?) ?? 0;
      });
    } else if (mounted) {
      setState(() {
        _count = 0;
        _lifetime = 0;
      });
    }
  }

  Future<void> _persist() async {
    await LocalDb.instance.upsert('tasbih_counters', {
      'id': _id,
      'label': _label,
      'arabic': _arabic,
      'count': _count,
      'target': _target,
      'total_lifetime': _lifetime,
      'updated_at': DateTime.now().millisecondsSinceEpoch,
    });
  }

  void _tap() {
    if (_haptic) HapticFeedback.lightImpact();
    setState(() {
      _count++;
      _lifetime++;
      if (_count == _target && _haptic) {
        HapticFeedback.heavyImpact();
      }
    });
    _persist();
  }

  @override
  Widget build(BuildContext context) {
    final progress = _target > 0 ? (_count / _target).clamp(0.0, 1.0) : 0.0;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Digital Tasbih'),
        actions: [
          IconButton(
            tooltip: 'Toggle Haptics',
            icon: Icon(_haptic ? Icons.vibration : Icons.mobile_off_outlined),
            onPressed: () => setState(() => _haptic = !_haptic),
          ),
          IconButton(
            tooltip: 'Reset Counter',
            icon: const Icon(Icons.refresh),
            onPressed: () async {
              final ok = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Reset counter?'),
                  content: const Text('Your lifetime count is preserved.'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                    ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Reset')),
                  ],
                ),
              );
              if (ok == true) {
                setState(() => _count = 0);
                _persist();
              }
            },
          ),
        ],
      ),
      body: Column(
        children: [
          SizedBox(
            height: 50,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              children: _presets.map((p) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(p.$2, style: const TextStyle(fontSize: 12)),
                      selected: _id == p.$1,
                      onSelected: (_) {
                        setState(() {
                          _id = p.$1;
                          _label = p.$2;
                          _arabic = p.$3;
                          _target = p.$4;
                        });
                        _loadCurrent();
                      },
                    ),
                  )).toList(),
            ),
          ),
          const SizedBox(height: 12),
          ArabicText(_arabic, size: 34, textAlign: TextAlign.center, color: SalahColors.champagneGold),
          Text(_label, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          Text('Lifetime total: $_lifetime', style: Theme.of(context).textTheme.bodySmall),
          Expanded(
            child: GestureDetector(
              onTap: _tap,
              behavior: HitTestBehavior.opaque,
              child: Center(
                child: SizedBox(
                  width: 240,
                  height: 240,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 240,
                        height: 240,
                        child: CircularProgressIndicator(
                          value: progress,
                          strokeWidth: 12,
                          backgroundColor: SalahColors.champagneGold.withValues(alpha: 0.16),
                          valueColor: const AlwaysStoppedAnimation(SalahColors.champagneGold),
                        ),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('$_count', style: const TextStyle(fontSize: 64, fontWeight: FontWeight.w800)),
                          Text('of $_target  •  Tap anywhere', style: Theme.of(context).textTheme.bodySmall),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Wrap(
              spacing: 8,
              alignment: WrapAlignment.center,
              children: [33, 34, 99, 100, 500].map((t) => ChoiceChip(
                    label: Text('$t'),
                    selected: _target == t,
                    onSelected: (_) {
                      setState(() => _target = t);
                      _persist();
                    },
                  )).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
