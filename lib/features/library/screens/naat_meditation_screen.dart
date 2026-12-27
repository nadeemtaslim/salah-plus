import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/audio_controller.dart';
import '../../../core/services/native_bridge.dart';
import '../../../core/theme/salah_colors.dart';
import '../../../shared/widgets/luxury_components.dart';

/// 100% Built-in Offline Naat, Soothing 99 Names of Allah & Islamic Meditation Audio Player.
/// Zero YouTube redirects required!
class NaatMeditationScreen extends ConsumerStatefulWidget {
  const NaatMeditationScreen({super.key});

  @override
  ConsumerState<NaatMeditationScreen> createState() => _NaatMeditationScreenState();
}

class _NaatMeditationScreenState extends ConsumerState<NaatMeditationScreen> {
  Timer? _timer;
  bool _running = false;
  int _phaseSec = 0;
  String? _customName;
  String? _customUri;

  static const _phrases = [
    ('Inhale Slowly (4s)', 'SubhanAllah'),
    ('Hold Gently (4s)', 'Alhamdulillah'),
    ('Exhale Peacefully (4s)', 'Allahu Akbar'),
    ('Rest in Dhikr (4s)', 'La ilaha illallah'),
  ];

  static const _tracks = [
    ('names_99_soothing', '99 Names of Allah (Asma ul Husna)', 'Soothing complete calm Arabic recitation (AI voice)'),
    ('dhikr_soothing', 'Soothing Dhikr Meditation Chant', 'Calming SubhanAllah, Alhamdulillah & Istighfar (AI voice)'),
    ('naat_meetha_naam', 'Meetha Meetha Mere Nabi Ka Naam', 'Devotional Urdu vocal recitation (AI voice)'),
    ('naat_tala_al_badru', "Tala' al-Badru 'Alayna", 'Classic Prophetic welcome Nasheed vocal (AI voice)'),
    ('naat_mustafa_salaam', 'Mustafa Jaan-e-Rehmat (Salaam)', 'Reverent Urdu Salaam vocal (AI voice)'),
    ('namaz_walkthrough', 'Full Wudu & Namaz Audio Guide', 'Step-by-step teaching narration'),
  ];

  void _toggleMeditation() {
    if (_running) {
      _timer?.cancel();
      setState(() => _running = false);
    } else {
      setState(() {
        _running = true;
        _phaseSec = 0;
      });
      ref.read(audioControllerProvider.notifier).play(
            url: 'raw://dhikr_soothing',
            title: 'Soothing Dhikr Meditation',
            subtitle: 'Built-in peaceful audio',
          );
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() => _phaseSec = (_phaseSec + 1) % 16);
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final phaseIdx = (_phaseSec ~/ 4) % 4;
    final phase = _phrases[phaseIdx];
    final audio = ref.watch(audioControllerProvider);
    final ctrl = ref.read(audioControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Naat, 99 Names & Meditation')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: const LinearGradient(colors: [SalahColors.deepEmerald, SalahColors.royalEmerald]),
              border: Border.all(color: SalahColors.champagneGold.withValues(alpha: 0.45)),
            ),
            child: Column(
              children: [
                const Text('SOOTHING DHIKR MEDITATION', style: TextStyle(color: SalahColors.champagneGold, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1.3)),
                const SizedBox(height: 16),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 900),
                  width: _running && (phaseIdx == 0 || phaseIdx == 1) ? 160 : 124,
                  height: _running && (phaseIdx == 0 || phaseIdx == 1) ? 160 : 124,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: SalahColors.champagneGold.withValues(alpha: 0.16),
                    border: Border.all(color: SalahColors.champagneGold, width: 2.5),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(phase.$2, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15), textAlign: TextAlign.center),
                      if (_running) Text(phase.$1, style: const TextStyle(color: SalahColors.softGold, fontSize: 11)),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: _toggleMeditation,
                  icon: Icon(_running ? Icons.stop : Icons.self_improvement_outlined),
                  label: Text(_running ? 'Stop Session' : 'Start Guided Meditation + Audio'),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),
          const SectionHeader(title: 'Built-In Soothing Audio Library (No Internet Needed)'),
          const SizedBox(height: 8),
          ..._tracks.map((t) {
            final isPlayingThis = audio.isPlaying && audio.url == 'raw://${t.$1}';
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                  side: BorderSide(color: isPlayingThis ? SalahColors.champagneGold : Theme.of(context).dividerColor, width: isPlayingThis ? 2 : 1),
                ),
                child: ListTile(
                  leading: Icon(isPlayingThis ? Icons.graphic_eq_rounded : Icons.music_note_rounded, color: SalahColors.champagneGold, size: 28),
                  title: Text(t.$2, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                  subtitle: Text(t.$3, style: Theme.of(context).textTheme.bodySmall),
                  trailing: IconButton(
                    icon: Icon(isPlayingThis ? Icons.stop_circle_rounded : Icons.play_circle_fill_rounded, color: SalahColors.champagneGold, size: 32),
                    onPressed: () {
                      if (isPlayingThis) {
                        ctrl.stop();
                      } else {
                        ctrl.play(url: 'raw://${t.$1}', title: t.$2, subtitle: 'Built-in Islamic Audio');
                      }
                    },
                  ),
                ),
              ),
            );
          }),

          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: const Icon(Icons.audio_file_outlined, color: SalahColors.champagneGold),
              title: Text(_customName ?? 'Add Your Own Naat from Phone', style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: const Text('Play any personal Naat or lecture from mobile storage'),
              trailing: ElevatedButton(
                onPressed: () async {
                  final p = await NativeBridge.pickAudioFile();
                  if (p != null) {
                    setState(() { _customUri = p.uri; _customName = p.name; });
                    ctrl.play(url: p.uri, title: p.name, subtitle: 'Personal Audio');
                  }
                },
                child: const Text('Pick'),
              ),
              onTap: _customUri == null ? null : () => ctrl.play(url: _customUri!, title: _customName ?? 'Naat', subtitle: 'Personal Audio'),
            ),
          ),
        ],
      ),
    );
  }
}
