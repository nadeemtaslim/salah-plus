import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/services/audio_controller.dart';
import '../../../core/services/native_bridge.dart';
import '../../../core/theme/salah_colors.dart';
import '../../../shared/widgets/luxury_components.dart';

/// Classic Naat links (official/authorized search links — zero pirated MP3s!),
/// Mobile MP3 importer, and Soothing Islamic Dhikr Breathing Reflection Timer.
class NaatMeditationScreen extends ConsumerStatefulWidget {
  const NaatMeditationScreen({super.key});

  @override
  ConsumerState<NaatMeditationScreen> createState() => _NaatMeditationScreenState();
}

class _NaatMeditationScreenState extends ConsumerState<NaatMeditationScreen> {
  Timer? _timer;
  bool _running = false;
  int _phaseSec = 0;
  String? _customNaatName;
  String? _customNaatUri;

  static const _phrases = [
    ('Inhale Slowly (4s)', 'SubhanAllah'),
    ('Hold Gently (4s)', 'Alhamdulillah'),
    ('Exhale Peacefully (4s)', 'Allahu Akbar'),
    ('Rest in Dhikr (4s)', 'La ilaha illallah'),
  ];

  static const _naats = [
    ('Meetha Meetha Mere Nabi Ka Naam', 'Classic Urdu Naat', 'https://www.youtube.com/results?search_query=Meetha+Meetha+Mere+Nabi+Ka+Naam+Naat'),
    ('Tala\' al-Badru \'Alayna', 'Traditional Prophetic Welcome Nasheed', 'https://www.youtube.com/results?search_query=Tala+al+Badru+Alayna'),
    ('Mustafa Jaan-e-Rehmat (Salaam)', 'Classic Urdu Salaam', 'https://www.youtube.com/results?search_query=Mustafa+Jaan+e+Rehmat+Salam'),
    ('Ya Nabi Salam Alaika', 'Traditional Arabic/Urdu Nasheed', 'https://www.youtube.com/results?search_query=Ya+Nabi+Salam+Alaika'),
    ('Soothing Quran & Rain Ambience', 'Peaceful Islamic Meditation', 'https://www.youtube.com/results?search_query=Peaceful+Quran+Recitation+Rain+Sounds'),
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
    final audioCtrl = ref.read(audioControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Naat & Islamic Meditation')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Soothing Dhikr Breathing Meditation Ring
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: const LinearGradient(colors: [SalahColors.deepEmerald, SalahColors.royalEmerald]),
              border: Border.all(color: SalahColors.champagneGold.withValues(alpha: 0.45)),
            ),
            child: Column(
              children: [
                const Text('DHIKR BREATHING REFLECTION', style: TextStyle(color: SalahColors.champagneGold, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1.3)),
                const SizedBox(height: 16),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 900),
                  width: _running && (phaseIdx == 0 || phaseIdx == 1) ? 164 : 126,
                  height: _running && (phaseIdx == 0 || phaseIdx == 1) ? 164 : 126,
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
                  label: Text(_running ? 'Stop Session' : 'Start Peaceful Dhikr Session'),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),
          const SectionHeader(title: 'Play Your Own Naat / Audio MP3 Offline'),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.library_music_outlined, color: SalahColors.champagneGold),
              title: Text(_customNaatName ?? 'Import Naat / Zikr MP3 from Phone', style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: const Text('Plays in the bottom Mini-Player Bar offline'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_customNaatUri != null)
                    IconButton(
                      icon: const Icon(Icons.play_circle_filled, color: SalahColors.champagneGold, size: 30),
                      onPressed: () => audioCtrl.play(url: _customNaatUri!, title: _customNaatName ?? 'Naat', subtitle: 'Offline Mobile Audio'),
                    ),
                  ElevatedButton(
                    onPressed: () async {
                      final p = await NativeBridge.pickAudioFile();
                      if (p != null) {
                        setState(() {
                          _customNaatUri = p.uri;
                          _customNaatName = p.name;
                        });
                        audioCtrl.play(url: p.uri, title: p.name, subtitle: 'Offline Mobile Audio');
                      }
                    },
                    child: const Text('Pick'),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),
          const SectionHeader(title: 'Classic Naats & Soothing Voices (Official Links)'),
          const SizedBox(height: 4),
          Text('External official search links are used to respect artist/copyright permissions.', style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 8),
          ..._naats.map((n) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Card(
                  child: ListTile(
                    leading: const Icon(Icons.music_note_outlined, color: SalahColors.champagneGold),
                    title: Text(n.$1, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
                    subtitle: Text(n.$2),
                    trailing: const Icon(Icons.open_in_new, size: 18),
                    onTap: () => launchUrl(Uri.parse(n.$3), mode: LaunchMode.externalApplication),
                  ),
                ),
              )),
        ],
      ),
    );
  }
}
