import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/services/local_db.dart';
import '../../../core/theme/salah_colors.dart';
import '../../../shared/widgets/luxury_components.dart';

/// Real Animated Bead-Ring Digital Tasbih:
/// Glossy beads physically slide forward around a circular cord on every tap,
/// with golden active-bead highlight, ripple ring, haptic feedback, and target milestones.
class TasbihScreen extends StatefulWidget {
  const TasbihScreen({super.key});

  @override
  State<TasbihScreen> createState() => _TasbihScreenState();
}

class _TasbihScreenState extends State<TasbihScreen>
    with TickerProviderStateMixin {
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
  bool _celebrate = false;

  late final AnimationController _beadCtrl;
  late final AnimationController _pulseCtrl;
  double _beadOffset = 0.0;

  @override
  void initState() {
    super.initState();
    _beadCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 260));
    _pulseCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 380));
    _loadCurrent();
  }

  @override
  void dispose() {
    _beadCtrl.dispose();
    _pulseCtrl.dispose();
    super.dispose();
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
      _beadOffset += 1.0;
      _celebrate = _target > 0 && _count % _target == 0;
      if (_celebrate && _haptic) {
        HapticFeedback.heavyImpact();
      }
    });
    _beadCtrl.forward(from: 0);
    _pulseCtrl.forward(from: 0);
    _persist();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final ringBeads = _target <= 34 ? _target : 33;
    final filledMod = _target > 0 ? (_count % _target == 0 && _count > 0 ? _target : _count % _target) : 0;

    return Scaffold(
      appBar: AppBar(
        title: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: const Text('Animated Digital Tasbih')),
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
                setState(() {
                  _count = 0;
                  _celebrate = false;
                });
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
                          _celebrate = false;
                        });
                        _loadCurrent();
                      },
                    ),
                  )).toList(),
            ),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: ArabicText(_arabic, size: 32, textAlign: TextAlign.center, color: SalahColors.champagneGold),
          ),
          Text(_label, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          Text('Lifetime total: $_lifetime  •  Rounds: ${_target > 0 ? _count ~/ _target : 0}',
              style: Theme.of(context).textTheme.bodySmall),
          if (_celebrate)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                decoration: BoxDecoration(
                  color: SalahColors.successJade.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(99),
                  border: Border.all(color: SalahColors.successJade),
                ),
                child: Text(
                  'MashaAllah! Completed $_count ($_target× target)',
                  style: const TextStyle(color: SalahColors.successJade, fontWeight: FontWeight.w700, fontSize: 12),
                ),
              ),
            ),
          Expanded(
            child: GestureDetector(
              onTap: _tap,
              behavior: HitTestBehavior.opaque,
              child: Center(
                child: AnimatedBuilder(
                  animation: Listenable.merge([_beadCtrl, _pulseCtrl]),
                  builder: (_, __) {
                    final slideFrac = Curves.easeOutBack.transform(_beadCtrl.value);
                    final animAngle = ((_beadOffset - 1.0) + slideFrac) * (2 * math.pi / ringBeads);
                    final pulseScale = 1.0 + 0.06 * math.sin(_pulseCtrl.value * math.pi);
                    return SizedBox(
                      width: 300,
                      height: 300,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          // Expanding golden ripple wave on tap
                          if (_pulseCtrl.value > 0 && _pulseCtrl.value < 1)
                            Opacity(
                              opacity: (1.0 - _pulseCtrl.value) * 0.45,
                              child: Container(
                                width: 150 + _pulseCtrl.value * 140,
                                height: 150 + _pulseCtrl.value * 140,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(color: SalahColors.champagneGold, width: 2.5),
                                ),
                              ),
                            ),
                          CustomPaint(
                            size: const Size(292, 292),
                            painter: _TasbihBeadRingPainter(
                              beadCount: ringBeads,
                              filledCount: _target <= 34 ? filledMod : ((_count % 33)),
                              angleOffset: animAngle,
                              isDark: isDark,
                              tapPulse: 1.0 - _pulseCtrl.value,
                            ),
                          ),
                          Transform.scale(
                            scale: pulseScale,
                            child: Container(
                              width: 146,
                              height: 146,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: const RadialGradient(
                                  colors: [SalahColors.royalEmerald, SalahColors.deepEmerald],
                                ),
                                border: Border.all(color: SalahColors.champagneGold, width: 2),
                                boxShadow: [
                                  BoxShadow(
                                    color: SalahColors.champagneGold.withValues(alpha: 0.25),
                                    blurRadius: 20,
                                  ),
                                ],
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  AnimatedSwitcher(
                                    duration: const Duration(milliseconds: 140),
                                    transitionBuilder: (child, anim) => ScaleTransition(
                                      scale: anim,
                                      child: FadeTransition(opacity: anim, child: child),
                                    ),
                                    child: Text(
                                      '$_count',
                                      key: ValueKey(_count),
                                      style: const TextStyle(
                                        color: SalahColors.softGold,
                                        fontSize: 48,
                                        fontWeight: FontWeight.w900,
                                        fontFeatures: [FontFeature.tabularFigures()],
                                      ),
                                    ),
                                  ),
                                  Text(
                                    'of $_target • TAP',
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 1.1,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 18),
            child: Wrap(
              spacing: 8,
              alignment: WrapAlignment.center,
              children: [33, 34, 99, 100, 500].map((t) => ChoiceChip(
                    label: Text('$t'),
                    selected: _target == t,
                    onSelected: (_) {
                      setState(() {
                        _target = t;
                        _celebrate = false;
                      });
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

class _TasbihBeadRingPainter extends CustomPainter {
  final int beadCount;
  final int filledCount;
  final double angleOffset;
  final bool isDark;
  final double tapPulse;

  _TasbihBeadRingPainter({
    required this.beadCount,
    required this.filledCount,
    required this.angleOffset,
    required this.isDark,
    required this.tapPulse,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.42;

    // Circular woven cord string
    final cordPaint = Paint()
      ..color = SalahColors.champagneGold.withValues(alpha: 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0;
    canvas.drawCircle(center, radius, cordPaint);

    // Top marker triangle (Imam bead indicator at 12 o'clock)
    final markerPaint = Paint()..color = SalahColors.champagneGold;
    final topY = center.dy - radius - 22;
    final tri = Path()
      ..moveTo(center.dx, topY + 10)
      ..lineTo(center.dx - 7, topY)
      ..lineTo(center.dx + 7, topY)
      ..close();
    canvas.drawPath(tri, markerPaint);

    // Individual glossy sliding beads
    final step = (2 * math.pi) / beadCount;
    for (int i = 0; i < beadCount; i++) {
      final a = -math.pi / 2 + i * step + angleOffset;
      final bx = center.dx + math.cos(a) * radius;
      final by = center.dy + math.sin(a) * radius;
      final isMarker = i == 0 || i == beadCount ~/ 3 || i == (2 * beadCount) ~/ 3;
      final isActive = i < filledCount;
      final beadR = isMarker ? 11.0 : 8.5;

      // Subtle shadow
      canvas.drawCircle(
        Offset(bx, by + 2),
        beadR,
        Paint()..color = Colors.black.withValues(alpha: 0.25),
      );

      // Glossy radial shader for 3D bead illusion
      final colors = isActive
          ? [const Color(0xFFFFF2C2), SalahColors.champagneGold, const Color(0xFF9C7830)]
          : (isDark
              ? [const Color(0xFF1D7A62), SalahColors.royalEmerald, const Color(0xFF012018)]
              : [const Color(0xFF147D64), SalahColors.deepEmerald, const Color(0xFF02231B)]);
      final beadPaint = Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.35, -0.35),
          colors: colors,
        ).createShader(Rect.fromCircle(center: Offset(bx, by), radius: beadR));
      canvas.drawCircle(Offset(bx, by), beadR, beadPaint);

      // Specular highlight dot
      canvas.drawCircle(
        Offset(bx - beadR * 0.3, by - beadR * 0.3),
        beadR * 0.22,
        Paint()..color = Colors.white.withValues(alpha: isActive ? 0.85 : 0.45),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _TasbihBeadRingPainter old) =>
      old.angleOffset != angleOffset ||
      old.filledCount != filledCount ||
      old.isDark != isDark ||
      old.tapPulse != tapPulse;
}
