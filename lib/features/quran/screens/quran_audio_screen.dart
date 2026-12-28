import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/audio_controller.dart';
import '../../../core/services/content_repository.dart';
import '../../../core/theme/salah_colors.dart';

class QuranAudioScreen extends ConsumerStatefulWidget {
  const QuranAudioScreen({super.key});

  @override
  ConsumerState<QuranAudioScreen> createState() => _QuranAudioScreenState();
}

class _QuranAudioScreenState extends ConsumerState<QuranAudioScreen> {
  int _selectedSurah = 1;
  double _speed = 1.0;

  Future<void> _playSurahGapless(SurahMeta s) async {
    final audio = ref.read(audioControllerProvider);
    final ctrl = ref.read(audioControllerProvider.notifier);
    final ayahs = await ContentRepository.instance.getSurahAyahs(s.number);
    if (ayahs.isEmpty) return;
    final urls = ayahs.map((a) => AudioController.ayahUrl(audio.reciterId, a.globalNumber)).toList();
    final titles = ayahs.map((a) => '${s.englishName} ${a.surah}:${a.numberInSurah}').toList();
    await ctrl.playQueue(
      urls: urls,
      titles: titles,
      startIndex: 0,
      subtitle: '${ctrl.reciterName()} • Gapless',
      speed: _speed,
    );
  }

  @override
  Widget build(BuildContext context) {
    final audio = ref.watch(audioControllerProvider);
    final ctrl = ref.read(audioControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: const Text('Quran Audio Player'))),
      body: FutureBuilder<List<SurahMeta>>(
        future: ContentRepository.instance.getSurahs(),
        builder: (context, snap) {
          if (snap.hasError) return Center(child: Text('Error: ${snap.error}'));
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final surahs = snap.data!;
          final current = surahs[_selectedSurah - 1];

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  gradient: const LinearGradient(colors: [SalahColors.deepEmerald, SalahColors.royalEmerald]),
                  border: Border.all(color: SalahColors.champagneGold.withValues(alpha: 0.45)),
                ),
                child: Column(
                  children: [
                    const Icon(Icons.graphic_eq_rounded, size: 44, color: SalahColors.champagneGold),
                    const SizedBox(height: 8),
                    Text('${current.number}. ${current.englishName}',
                        style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w700)),
                    Text('${ctrl.reciterName()} • Gapless Stream',
                        style: const TextStyle(color: SalahColors.softGold, fontSize: 13)),
                    if (audio.isVisible && audio.title.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(audio.title, style: const TextStyle(color: Colors.white70, fontSize: 12)),
                      ),
                    if (audio.error.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(audio.error, style: const TextStyle(color: Colors.orangeAccent, fontSize: 11.5), textAlign: TextAlign.center),
                      ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        IconButton(
                          color: Colors.white,
                          icon: const Icon(Icons.skip_previous_rounded, size: 32),
                          onPressed: () {
                            if (_selectedSurah > 1) {
                              setState(() => _selectedSurah--);
                              _playSurahGapless(surahs[_selectedSurah - 1]);
                            }
                          },
                        ),
                        const SizedBox(width: 12),
                        FloatingActionButton(
                          backgroundColor: SalahColors.champagneGold,
                          foregroundColor: SalahColors.deepEmerald,
                          onPressed: () {
                            if (audio.isPlaying || audio.status == 'paused') {
                              ctrl.togglePlayPause();
                            } else {
                              _playSurahGapless(current);
                            }
                          },
                          child: Icon(audio.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded, size: 32),
                        ),
                        const SizedBox(width: 12),
                        IconButton(
                          color: Colors.white,
                          icon: const Icon(Icons.skip_next_rounded, size: 32),
                          onPressed: () {
                            if (_selectedSurah < 114) {
                              setState(() => _selectedSurah++);
                              _playSurahGapless(surahs[_selectedSurah - 1]);
                            }
                          },
                        ),
                        IconButton(
                          color: Colors.white70,
                          icon: const Icon(Icons.stop_rounded),
                          onPressed: ctrl.stop,
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [0.75, 1.0, 1.25, 1.5].map((sp) {
                        final active = _speed == sp;
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: ChoiceChip(
                            showCheckmark: active,
                            checkmarkColor: SalahColors.deepEmerald,
                            label: Text(
                              '${sp}x',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: active ? SalahColors.deepEmerald : SalahColors.ivoryWhite,
                              ),
                            ),
                            selected: active,
                            selectedColor: SalahColors.champagneGold,
                            backgroundColor: const Color(0xFF0A4D3C),
                            color: WidgetStateProperty.resolveWith((states) {
                              if (states.contains(WidgetState.selected)) return SalahColors.champagneGold;
                              return const Color(0xFF0B4F3E);
                            }),
                            side: BorderSide(
                              color: active ? SalahColors.champagneGold : SalahColors.champagneGold.withValues(alpha: 0.55),
                              width: 1.2,
                            ),
                            onSelected: (_) => setState(() => _speed = sp),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Text('Select Qari / Reciter (${AudioController.reciters.length} Verified Reciters)',
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: AudioController.reciters.map((r) => ChoiceChip(
                      label: Text(r.name, style: const TextStyle(fontSize: 12)),
                      selected: audio.reciterId == r.id,
                      onSelected: (_) => ctrl.setReciter(r.id),
                    )).toList(),
              ),
              const SizedBox(height: 16),
              const Text('Choose Surah (Tap to Play Gapless)', style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              ...surahs.map((s) => ListTile(
                    selected: s.number == _selectedSurah,
                    leading: Text('${s.number}', style: const TextStyle(fontWeight: FontWeight.w700)),
                    title: Text(s.englishName),
                    subtitle: Text('${s.numberOfAyahs} Ayahs'),
                    trailing: const Icon(Icons.play_arrow_outlined),
                    onTap: () {
                      setState(() => _selectedSurah = s.number);
                      _playSurahGapless(s);
                    },
                  )),
            ],
          );
        },
      ),
    );
  }
}
