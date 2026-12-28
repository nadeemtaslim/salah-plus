import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/services/audio_controller.dart';
import '../../../core/services/native_bridge.dart';
import '../../../core/theme/salah_colors.dart';
import '../../../shared/widgets/luxury_components.dart';

/// Authentic Natural Recitations (External Links — NO Robotic AI Voices!)
/// plus Peaceful Guided Dhikr Breathing Timer & Personal Phone Audio Picker.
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

  // Clean official/search links for genuine natural human voices (NO synthetic AI TTS!)
  static const _externalLinks = [
    (
      '99 Names of Allah (Asma ul Husna)',
      'Natural vocal recitation by renowned reciters (Mishary / Kamal Uddin)',
      'https://www.youtube.com/results?search_query=99+names+of+allah+beautiful+recitation+natural+voice',
      Icons.star_outline_rounded,
    ),
    (
      'Meetha Meetha Mere Nabi Ka Naam',
      'Authentic human Naat Sharif recitation (external official search)',
      'https://www.youtube.com/results?search_query=meetha+meetha+mere+nabi+ka+naam+naat',
      Icons.music_note_rounded,
    ),
    (
      "Tala' al-Badru 'Alayna",
      'Classic Prophetic welcome Nasheed performed by natural vocals',
      'https://www.youtube.com/results?search_query=tala+al+badru+alayna+nasheed',
      Icons.library_music_outlined,
    ),
    (
      'Mustafa Jaan-e-Rehmat (Salaam)',
      'Reverent Urdu Salaam by authentic Naat Khwans',
      'https://www.youtube.com/results?search_query=mustafa+jaan+e+rehmat+salaam',
      Icons.graphic_eq_rounded,
    ),
    (
      'Calming Islamic Dhikr & Tasbih Ambience',
      'Peaceful natural voice Dhikr for reflection & sleep',
      'https://www.youtube.com/results?search_query=peaceful+dhikr+subhanallah+alhamdulillah+calm+voice',
      Icons.self_improvement_outlined,
    ),
    (
      'Quran Surah Ar-Rahman (Relaxing Recitation)',
      'Authentic soothing Qari recitation (also playable in Quran Audio tab!)',
      'https://www.youtube.com/results?search_query=surah+ar+rahman+mishary+alafasy+beautiful+recitation',
      Icons.menu_book_outlined,
    ),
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
    final ctrl = ref.read(audioControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: const Text('Naat, 99 Names & Meditation'))),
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
                const Text('CALM DHIKR BREATHING TIMER',
                    style: TextStyle(color: SalahColors.champagneGold, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1.3)),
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
                  label: Text(_running ? 'Stop Breathing Session' : 'Start Guided Silent Breathing'),
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),
          Card(
            color: SalahColors.champagneGold.withValues(alpha: 0.12),
            child: const Padding(
              padding: EdgeInsets.all(12),
              child: Text(
                'Natural Human Voices Only: Robotic AI-generated Naat & meditation tracks have been removed. Use the links below to enjoy authentic human vocalists legally, or pick any Naat saved on your phone.',
                style: TextStyle(fontSize: 12.5, height: 1.45),
              ),
            ),
          ),

          const SizedBox(height: 16),
          const SectionHeader(title: 'Authentic Naats & 99 Names (External Links)'),
          const SizedBox(height: 8),
          ..._externalLinks.map((t) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Card(
                  child: ListTile(
                    leading: Icon(t.$4, color: SalahColors.champagneGold, size: 26),
                    title: Text(t.$1, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                    subtitle: Text(t.$2, style: Theme.of(context).textTheme.bodySmall),
                    trailing: const Icon(Icons.open_in_new_rounded, color: SalahColors.champagneGold),
                    onTap: () => launchUrl(Uri.parse(t.$3), mode: LaunchMode.externalApplication),
                  ),
                ),
              )),

          const SizedBox(height: 12),
          const SectionHeader(title: 'Play Your Own Saved Audio (Offline)'),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.audio_file_outlined, color: SalahColors.champagneGold),
              title: Text(_customName ?? 'Pick Naat / Dhikr from Mobile', style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: const Text('Play any personal MP3 stored on your device offline'),
              trailing: ElevatedButton(
                onPressed: () async {
                  final p = await NativeBridge.pickAudioFile();
                  if (p != null) {
                    setState(() {
                      _customUri = p.uri;
                      _customName = p.name;
                    });
                    ctrl.play(url: p.uri, title: p.name, subtitle: 'Personal Audio');
                  }
                },
                child: const Text('Pick'),
              ),
              onTap: _customUri == null
                  ? null
                  : () => ctrl.play(url: _customUri!, title: _customName ?? 'Naat', subtitle: 'Personal Audio'),
            ),
          ),
        ],
      ),
    );
  }
}
