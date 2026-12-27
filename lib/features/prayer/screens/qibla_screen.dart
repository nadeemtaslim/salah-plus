import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/services/native_bridge.dart';
import '../../../core/services/settings_provider.dart';
import '../../../core/theme/salah_colors.dart';
import '../prayer_calculator.dart';

class QiblaScreen extends ConsumerStatefulWidget {
  const QiblaScreen({super.key});

  @override
  ConsumerState<QiblaScreen> createState() => _QiblaScreenState();
}

class _QiblaScreenState extends ConsumerState<QiblaScreen> {
  double _heading = 0;
  bool _sensorAvailable = false;
  bool _interference = false;
  int _accuracy = 0;
  bool _vibratedAligned = false;

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(settingsProvider);
    final bearing = PrayerCalculator.qiblaBearing(s.latitude, s.longitude);
    final distanceKm = PrayerCalculator.distanceToKaabaKm(s.latitude, s.longitude);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Qibla Finder'),
        actions: [
          IconButton(
            tooltip: 'Open Kaaba direction in Maps',
            icon: const Icon(Icons.map_outlined),
            onPressed: () async {
              final uri = Uri.parse(
                  'https://www.google.com/maps/dir/?api=1&origin=${s.latitude},${s.longitude}&destination=${PrayerCalculator.kaabaLat},${PrayerCalculator.kaabaLng}');
              await launchUrl(uri, mode: LaunchMode.externalApplication);
            },
          ),
        ],
      ),
      body: StreamBuilder<CompassReading>(
        stream: NativeBridge.compassStream(),
        builder: (context, snap) {
          if (snap.hasData) {
            final r = snap.data!;
            _sensorAvailable = r.available;
            _heading = r.heading;
            _interference = r.hasInterference;
            _accuracy = r.accuracy;
            final diff = ((bearing - _heading + 540) % 360) - 180;
            if (_sensorAvailable && diff.abs() <= 4 && !_vibratedAligned) {
              _vibratedAligned = true;
              HapticFeedback.mediumImpact();
            } else if (diff.abs() > 8) {
              _vibratedAligned = false;
            }
          }

          final relativeRad = (bearing - _heading) * math.pi / 180.0;
          final aligned = _sensorAvailable && (((bearing - _heading + 540) % 360) - 180).abs() <= 5;

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Card(
                color: SalahColors.deepEmerald,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      const Icon(Icons.location_on_outlined, color: SalahColors.champagneGold),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${s.cityName}, ${s.countryName}',
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                            Text(
                              'Qibla Bearing: ${bearing.toStringAsFixed(1)}° from True North • ${distanceKm.toStringAsFixed(0)} km to Kaaba',
                              style: const TextStyle(color: SalahColors.softGold, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (_interference)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Card(
                    color: SalahColors.warningAmber.withValues(alpha: 0.14),
                    child: const ListTile(
                      leading: Icon(Icons.warning_amber_rounded, color: SalahColors.warningAmber),
                      title: Text('Magnetic interference detected'),
                      subtitle: Text('Move away from metal objects or rotate your phone in a figure-8 to calibrate.'),
                    ),
                  ),
                ),
              const SizedBox(height: 28),
              Center(
                child: SizedBox(
                  width: 280,
                  height: 280,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        width: 280,
                        height: 280,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              aligned ? SalahColors.successJade.withValues(alpha: 0.25) : SalahColors.royalEmerald.withValues(alpha: 0.15),
                              Colors.transparent,
                            ],
                          ),
                          border: Border.all(
                            color: aligned ? SalahColors.successJade : SalahColors.champagneGold,
                            width: aligned ? 3.5 : 2,
                          ),
                        ),
                      ),
                      const Positioned(top: 12, child: Text('N', style: TextStyle(fontWeight: FontWeight.w800))),
                      const Positioned(bottom: 12, child: Text('S', style: TextStyle(fontWeight: FontWeight.w700))),
                      const Positioned(right: 14, child: Text('E', style: TextStyle(fontWeight: FontWeight.w700))),
                      const Positioned(left: 14, child: Text('W', style: TextStyle(fontWeight: FontWeight.w700))),
                      Transform.rotate(
                        angle: _sensorAvailable ? relativeRad : bearing * math.pi / 180.0,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: aligned ? SalahColors.successJade : SalahColors.champagneGold,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.navigation_rounded, size: 32, color: SalahColors.deepEmerald),
                            ),
                            Container(width: 4, height: 85, color: SalahColors.champagneGold),
                            const SizedBox(height: 90),
                          ],
                        ),
                      ),
                      Container(
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          color: SalahColors.deepEmerald,
                          shape: BoxShape.circle,
                          border: Border.all(color: SalahColors.champagneGold, width: 2.5),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Center(
                child: Text(
                  _sensorAvailable
                      ? (aligned
                          ? 'Aligned with Qibla ✓'
                          : 'Heading: ${_heading.toStringAsFixed(0)}° • Rotate toward arrow')
                      : 'Compass sensor unavailable — showing True North Qibla angle (${bearing.toStringAsFixed(1)}°)',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: aligned ? SalahColors.successJade : null,
                  ),
                ),
              ),
              if (_sensorAvailable)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text('Sensor accuracy level: $_accuracy / 3', style: Theme.of(context).textTheme.bodySmall),
                  ),
                ),
              const SizedBox(height: 20),
              OutlinedButton.icon(
                onPressed: () async {
                  final uri = Uri.parse(
                      'https://www.google.com/maps/dir/?api=1&origin=${s.latitude},${s.longitude}&destination=${PrayerCalculator.kaabaLat},${PrayerCalculator.kaabaLng}');
                  await launchUrl(uri, mode: LaunchMode.externalApplication);
                },
                icon: const Icon(Icons.map_outlined),
                label: const Text('Open Map Direction Fallback'),
              ),
              const SizedBox(height: 8),
              Text(
                'From Kolkata (22.57°N, 88.36°E), the great-circle Qibla bearing is ~278.4° (West-Northwest), approximately 4,940 km to the Kaaba.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          );
        },
      ),
    );
  }
}
