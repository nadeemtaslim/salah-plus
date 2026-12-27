import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/services/native_bridge.dart';
import '../../../core/services/settings_provider.dart';
import '../../../core/theme/salah_colors.dart';
import '../prayer_calculator.dart';

/// Fixed True-North Declination-Corrected Qibla Compass.
/// The entire N/E/S/W compass rose rotates -heading so North points to REAL Geographic North,
/// and the Kaaba marker sits at the exact great-circle bearing on that rose.
class QiblaScreen extends ConsumerStatefulWidget {
  const QiblaScreen({super.key});

  @override
  ConsumerState<QiblaScreen> createState() => _QiblaScreenState();
}

class _QiblaScreenState extends ConsumerState<QiblaScreen> {
  bool _vibratedAligned = false;
  late final Stream<CompassReading> _stream;

  @override
  void initState() {
    super.initState();
    _stream = NativeBridge.compassStream().asBroadcastStream();
    final s = ref.read(settingsProvider);
    NativeBridge.setCompassLocation(s.latitude, s.longitude);
  }

  Future<void> _useGps() async {
    await NativeBridge.requestLocationPermission();
    final loc = await NativeBridge.getLastLocation();
    if (loc != null) {
      await ref.read(settingsProvider.notifier).update((c) => c.copyWith(
            latitude: loc.lat,
            longitude: loc.lng,
            cityName: 'GPS Location',
          ));
      await NativeBridge.setCompassLocation(loc.lat, loc.lng);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Updated Qibla coordinates: ${loc.lat.toStringAsFixed(4)}, ${loc.lng.toStringAsFixed(4)}')),
        );
      }
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Turn on GPS & grant location permission, or keep your selected city.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(settingsProvider);
    final bearing = PrayerCalculator.qiblaBearing(s.latitude, s.longitude);
    final distanceKm = PrayerCalculator.distanceToKaabaKm(s.latitude, s.longitude);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Qibla Finder (True North)'),
        actions: [
          IconButton(
            tooltip: 'Use GPS Location',
            icon: const Icon(Icons.my_location_outlined),
            onPressed: _useGps,
          ),
          IconButton(
            tooltip: 'Open in Google Maps',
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
        stream: _stream,
        builder: (context, snap) {
          final reading = snap.data;
          final sensorAvailable = reading?.available ?? false;
          final heading = reading?.heading ?? 0.0;
          final declination = reading?.declination ?? 0.0;
          final interference = reading?.hasInterference ?? false;
          final diff = ((bearing - heading + 540) % 360) - 180;
          final aligned = sensorAvailable && diff.abs() <= 5;

          if (aligned && !_vibratedAligned) {
            _vibratedAligned = true;
            HapticFeedback.mediumImpact();
          } else if (diff.abs() > 8) {
            _vibratedAligned = false;
          }

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Card(
                color: SalahColors.deepEmerald,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      const Icon(Icons.explore_rounded, color: SalahColors.champagneGold, size: 28),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${s.cityName} (${s.latitude.toStringAsFixed(3)}°, ${s.longitude.toStringAsFixed(3)}°)',
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                            Text(
                              'Qibla: ${bearing.toStringAsFixed(1)}° True North • ${distanceKm.toStringAsFixed(0)} km to Kaaba',
                              style: const TextStyle(color: SalahColors.softGold, fontSize: 12),
                            ),
                            if (sensorAvailable)
                              Text(
                                'Heading: ${heading.toStringAsFixed(0)}° • Mag Declination: ${declination.toStringAsFixed(1)}°',
                                style: const TextStyle(color: Color(0xCCFAF9F5), fontSize: 11),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (interference)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Card(
                    color: SalahColors.warningAmber.withValues(alpha: 0.14),
                    child: const ListTile(
                      leading: Icon(Icons.warning_amber_rounded, color: SalahColors.warningAmber),
                      title: Text('Magnetic interference detected'),
                      subtitle: Text('Move away from magnets/cases and wave phone in a figure-8 to calibrate.'),
                    ),
                  ),
                ),
              const SizedBox(height: 22),
              // Fixed top phone-heading marker
              Center(
                child: Icon(
                  Icons.arrow_drop_down_rounded,
                  size: 38,
                  color: aligned ? SalahColors.successJade : SalahColors.champagneGold,
                ),
              ),
              Center(
                child: SizedBox(
                  width: 288,
                  height: 288,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Outer ring
                      Container(
                        width: 288,
                        height: 288,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: aligned
                              ? SalahColors.successJade.withValues(alpha: 0.12)
                              : SalahColors.deepEmerald.withValues(alpha: 0.06),
                          border: Border.all(
                            color: aligned ? SalahColors.successJade : SalahColors.champagneGold,
                            width: aligned ? 4 : 2.5,
                          ),
                        ),
                      ),
                      // ENTIRE Compass Rose rotates -heading so N always points to REAL North!
                      Transform.rotate(
                        angle: sensorAvailable ? (-heading * math.pi / 180.0) : 0,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            const Positioned(
                              top: 10,
                              child: Text('N', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: Colors.redAccent)),
                            ),
                            const Positioned(bottom: 10, child: Text('S', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16))),
                            const Positioned(right: 12, child: Text('E', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16))),
                            const Positioned(left: 12, child: Text('W', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16))),
                            // Kaaba direction needle placed at EXACT bearing relative to North!
                            Transform.rotate(
                              angle: bearing * math.pi / 180.0,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(6),
                                    decoration: BoxDecoration(
                                      color: aligned ? SalahColors.successJade : SalahColors.deepEmerald,
                                      shape: BoxShape.circle,
                                      border: Border.all(color: SalahColors.champagneGold, width: 2),
                                    ),
                                    child: const Icon(Icons.mosque_rounded, size: 22, color: SalahColors.champagneGold),
                                  ),
                                  Container(width: 4, height: 86, color: SalahColors.champagneGold),
                                  const SizedBox(height: 118),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 18,
                        height: 18,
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
              const SizedBox(height: 20),
              Center(
                child: Text(
                  sensorAvailable
                      ? (aligned
                          ? 'FACING THE QIBLA ✓'
                          : 'Turn ${diff > 0 ? "RIGHT (clockwise)" : "LEFT (counter-clockwise)"} by ${diff.abs().toStringAsFixed(0)}°')
                      : 'Compass sensor unavailable — face ${bearing.toStringAsFixed(1)}° clockwise from North',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: aligned ? SalahColors.successJade : null,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Text(
                    'How to hold: Lay your phone FLAT parallel to the ground (screen facing the sky). Rotate until the gold mosque icon aligns with the top pointer arrow.',
                    style: Theme.of(context).textTheme.bodySmall,
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _useGps,
                icon: const Icon(Icons.my_location_outlined),
                label: const Text('Calibrate Location with GPS'),
              ),
            ],
          );
        },
      ),
    );
  }
}
