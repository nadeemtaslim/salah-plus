import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/audio_controller.dart';
import '../../../core/services/settings_provider.dart';
import '../../../core/theme/salah_colors.dart';
import '../../../shared/widgets/luxury_components.dart';

/// Impactful Full-Screen Adhan Visual Player that smoothly crossfades & zooms
/// across 5 rotating sacred mosque & muezzin scenes every 6 seconds while Adhan plays!
class AdhanPlayerScreen extends ConsumerStatefulWidget {
  final String? initialAdhanId;
  final String? initialTitle;

  const AdhanPlayerScreen({super.key, this.initialAdhanId, this.initialTitle});

  @override
  ConsumerState<AdhanPlayerScreen> createState() => _AdhanPlayerScreenState();
}

class _AdhanPlayerScreenState extends ConsumerState<AdhanPlayerScreen> {
  static const _scenes = [
    ('assets/images/adhan_scene_1.jpg', 'Masjid Al-Haram, Makkah'),
    ('assets/images/adhan_scene_2.jpg', 'Masjid An-Nabawi, Madinah'),
    ('assets/images/adhan_scene_3.jpg', 'Calling the Adhan at Sunset'),
    ('assets/images/adhan_scene_4.jpg', 'Sacred Courtyard at Dawn'),
    ('assets/images/adhan_scene_5.jpg', 'Night Under the Crescent'),
  ];

  Timer? _sceneTimer;
  int _sceneIdx = 0;
  bool _zoomIn = true;
  bool _showDuaAfter = false;

  @override
  void initState() {
    super.initState();
    _sceneTimer = Timer.periodic(const Duration(seconds: 6), (_) {
      if (mounted) {
        setState(() {
          _sceneIdx = (_sceneIdx + 1) % _scenes.length;
          _zoomIn = !_zoomIn;
        });
      }
    });
    Future.microtask(() {
      final s = ref.read(settingsProvider);
      final id = widget.initialAdhanId ?? (s.selectedAdhan == 'silent' ? 'adhan_makkah' : s.selectedAdhan);
      final url = id == 'custom' && s.customAdhanUri != null ? s.customAdhanUri! : 'raw://$id';
      ref.read(audioControllerProvider.notifier).play(
            url: url,
            title: widget.initialTitle ?? 'Adhan Call to Prayer',
            subtitle: 'Salah Plus • By Haji Nadeem Taslim',
          );
    });
  }

  @override
  void dispose() {
    _sceneTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final audio = ref.watch(audioControllerProvider);
    final ctrl = ref.read(audioControllerProvider.notifier);
    final scene = _scenes[_sceneIdx];

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Smooth 5-Scene Auto-Rotating Ken Burns Motion Background
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 1400),
            child: AnimatedScale(
              key: ValueKey(_sceneIdx),
              scale: _zoomIn ? 1.08 : 1.0,
              duration: const Duration(seconds: 6),
              curve: Curves.easeInOut,
              child: Image.asset(
                scene.$1,
                fit: BoxFit.cover,
                width: double.infinity,
                height: double.infinity,
              ),
            ),
          ),

          // Atmospheric cinematic dark vignette for crisp readable text
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.65),
                  Colors.black.withValues(alpha: 0.25),
                  Colors.black.withValues(alpha: 0.85),
                ],
              ),
            ),
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Row(
                    children: [
                      IconButton(
                        color: Colors.white,
                        icon: const Icon(Icons.close_rounded, size: 28),
                        onPressed: () {
                          ctrl.stop();
                          Navigator.pop(context);
                        },
                      ),
                      Expanded(
                        child: Column(
                          children: [
                            const Text('SALAH PLUS • ADHAN',
                                style: TextStyle(color: SalahColors.champagneGold, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 2)),
                            Text(scene.$2, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600)),
                          ],
                        ),
                      ),
                      IconButton(
                        color: SalahColors.champagneGold,
                        tooltip: 'Next Scene',
                        icon: const Icon(Icons.skip_next_rounded),
                        onPressed: () => setState(() => _sceneIdx = (_sceneIdx + 1) % _scenes.length),
                      ),
                    ],
                  ),
                  const Spacer(),
                  if (!_showDuaAfter) ...[
                    const ArabicText(
                      'ٱللَّٰهُ أَكْبَرُ ٱللَّٰهُ أَكْبَرُ\nحَيَّ عَلَىٰ ٱلصَّلَاةِ • حَيَّ عَلَىٰ ٱلْفَلَاحِ\nلَا إِلَٰهَ إِلَّا ٱللَّٰهُ',
                      size: 27,
                      color: Colors.white,
                      textAlign: TextAlign.center,
                      bold: true,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Allahu Akbar • Hayya alas-Salah • Hayya alal-Falah • La ilaha illallah',
                      style: TextStyle(color: SalahColors.softGold, fontStyle: FontStyle.italic, fontSize: 13),
                      textAlign: TextAlign.center,
                    ),
                  ] else ...[
                    const Text('DUA AFTER ADHAN (Sahih al-Bukhari 614)',
                        style: TextStyle(color: SalahColors.champagneGold, fontSize: 11, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 8),
                    const ArabicText(
                      'ٱللَّٰهُمَّ رَبَّ هَٰذِهِ ٱلدَّعْوَةِ ٱلتَّامَّةِ وَٱلصَّلَاةِ ٱلْقَائِمَةِ آتِ مُحَمَّدًا ٱلْوَسِيلَةَ وَٱلْفَضِيلَةَ وَٱبْعَثْهُ مَقَامًا مَحْمُودًا ٱلَّذِي وَعَدْتَهُ',
                      size: 20,
                      color: Colors.white,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Allahumma Rabba hadhihid-da\'watit-tammah was-salatil-qa\'imah, ati Muhammadanil-wasilata wal-fadilah, wab\'ath-hu maqamam-mahmudanilladhi wa\'adtah.',
                      style: TextStyle(color: SalahColors.softGold, fontSize: 12.5, fontStyle: FontStyle.italic),
                      textAlign: TextAlign.center,
                    ),
                  ],
                  const SizedBox(height: 16),
                  // 5 scene indicator dots
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(_scenes.length, (i) => AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: _sceneIdx == i ? 24 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: _sceneIdx == i ? SalahColors.champagneGold : Colors.white38,
                            borderRadius: BorderRadius.circular(99),
                          ),
                        )),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      OutlinedButton(
                        style: OutlinedButton.styleFrom(foregroundColor: Colors.white, side: const BorderSide(color: SalahColors.champagneGold)),
                        onPressed: () => setState(() => _showDuaAfter = !_showDuaAfter),
                        child: Text(_showDuaAfter ? 'Adhan Words' : 'Dua After Adhan'),
                      ),
                      const SizedBox(width: 14),
                      FloatingActionButton(
                        backgroundColor: SalahColors.champagneGold,
                        foregroundColor: SalahColors.deepEmerald,
                        onPressed: ctrl.togglePlayPause,
                        child: Icon(audio.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded, size: 32),
                      ),
                      const SizedBox(width: 14),
                      IconButton.filled(
                        style: IconButton.styleFrom(backgroundColor: Colors.white24),
                        color: Colors.white,
                        icon: const Icon(Icons.stop_rounded),
                        onPressed: () {
                          ctrl.stop();
                          Navigator.pop(context);
                        },
                      ),
                    ],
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
