import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/audio_controller.dart';
import '../../../core/services/content_repository.dart';
import '../../../core/services/native_bridge.dart';
import '../../../core/services/share_helper.dart';
import '../../../core/theme/salah_colors.dart';
import '../../../shared/widgets/luxury_components.dart';

class AsmaUlHusnaScreen extends ConsumerStatefulWidget {
  const AsmaUlHusnaScreen({super.key});

  /// Verified HTTP 200 OK continuous human recitation of all 99 Names (Archive.org, 4.16 MB MP3).
  static const String _fullNamesAudioUrl =
      'https://archive.org/download/the-99-names-allah/Asma-ul-Husna%20The%2099%20Names%20Allah.mp3';

  @override
  ConsumerState<AsmaUlHusnaScreen> createState() => _AsmaUlHusnaScreenState();
}

class _AsmaUlHusnaScreenState extends ConsumerState<AsmaUlHusnaScreen> {
  String _query = '';
  bool _flashcardMode = false;
  int _idx = 0;

  void _speakName(Map<String, dynamic> item) {
    NativeBridge.speakText(
      text: item['name'].toString(),
      lang: 'ar',
    );
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 2),
        content: Text('Speaking: ${item['transliteration']} (${item['name']})'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final audio = ref.watch(audioControllerProvider);
    final audioCtrl = ref.read(audioControllerProvider.notifier);
    final isPlayingFull = audio.url == AsmaUlHusnaScreen._fullNamesAudioUrl && audio.isPlaying;
    final isLoadingFull = audio.url == AsmaUlHusnaScreen._fullNamesAudioUrl && audio.isLoading;

    return Scaffold(
      appBar: AppBar(
        title: const FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text('99 Names of Allah'),
        ),
        actions: [
          IconButton(
            tooltip: _flashcardMode ? 'List view' : 'Flashcards',
            icon: Icon(_flashcardMode ? Icons.view_list_outlined : Icons.style_outlined),
            onPressed: () => setState(() => _flashcardMode = !_flashcardMode),
          ),
        ],
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: ContentRepository.instance.getAsmaUlHusna(),
        builder: (context, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final all = snap.data!;

          final fullAudioBanner = Container(
            margin: const EdgeInsets.fromLTRB(16, 8, 16, 6),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF032D24), SalahColors.royalEmerald],
              ),
              border: Border.all(color: SalahColors.champagneGold.withValues(alpha: 0.5)),
            ),
            child: Row(
              children: [
                IconButton.filled(
                  style: IconButton.styleFrom(
                    backgroundColor: SalahColors.champagneGold,
                    foregroundColor: SalahColors.deepEmerald,
                  ),
                  icon: isLoadingFull
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2.2, color: SalahColors.deepEmerald))
                      : Icon(isPlayingFull ? Icons.pause_rounded : Icons.play_arrow_rounded),
                  onPressed: () {
                    if (isPlayingFull || (audio.url == AsmaUlHusnaScreen._fullNamesAudioUrl && audio.status == 'paused')) {
                      audioCtrl.togglePlayPause();
                    } else {
                      audioCtrl.play(
                        url: AsmaUlHusnaScreen._fullNamesAudioUrl,
                        title: 'Asma ul Husna (99 Names)',
                        subtitle: 'Full Human Recitation',
                      );
                    }
                  },
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Play Full 99 Names Audio',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14),
                      ),
                      Text(
                        audio.url == AsmaUlHusnaScreen._fullNamesAudioUrl && audio.error.isNotEmpty
                            ? audio.error
                            : (isPlayingFull
                                ? 'Playing recitation • Tap speaker on any card'
                                : 'Human recitation stream • Speaker icons work offline'),
                        style: TextStyle(
                          color: audio.url == AsmaUlHusnaScreen._fullNamesAudioUrl && audio.error.isNotEmpty
                              ? Colors.orangeAccent
                              : SalahColors.softGold,
                          fontSize: 11.5,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                if (audio.url == AsmaUlHusnaScreen._fullNamesAudioUrl && audio.isVisible)
                  IconButton(
                    tooltip: 'Stop audio',
                    color: Colors.white70,
                    icon: const Icon(Icons.stop_circle_outlined),
                    onPressed: audioCtrl.stop,
                  ),
              ],
            ),
          );

          if (_flashcardMode) {
            final item = all[_idx % all.length];
            final meaning = (item['en'] as Map?)?['meaning'] ?? '';
            return Column(
              children: [
                fullAudioBanner,
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(28),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(28),
                            gradient: const LinearGradient(colors: [SalahColors.deepEmerald, SalahColors.royalEmerald]),
                            border: Border.all(color: SalahColors.champagneGold, width: 1.5),
                          ),
                          child: Column(
                            children: [
                              Text('#${item['number']} of 99', style: const TextStyle(color: SalahColors.softGold, fontWeight: FontWeight.w600)),
                              const SizedBox(height: 16),
                              ArabicText(item['name'].toString(), size: 48, color: SalahColors.champagneGold, textAlign: TextAlign.center),
                              const SizedBox(height: 10),
                              Text(item['transliteration'].toString(), style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w700)),
                              const SizedBox(height: 8),
                              Text(meaning.toString(), style: const TextStyle(color: SalahColors.ivoryWhite, fontSize: 16), textAlign: TextAlign.center),
                              const SizedBox(height: 18),
                              Wrap(
                                spacing: 10,
                                runSpacing: 8,
                                alignment: WrapAlignment.center,
                                children: [
                                  FilledButton.icon(
                                    style: FilledButton.styleFrom(
                                      backgroundColor: SalahColors.champagneGold,
                                      foregroundColor: SalahColors.deepEmerald,
                                    ),
                                    onPressed: () => _speakName(item),
                                    icon: const Icon(Icons.volume_up_rounded, size: 18),
                                    label: const Text('Pronounce', style: TextStyle(fontWeight: FontWeight.w800)),
                                  ),
                                  OutlinedButton.icon(
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: SalahColors.softGold,
                                      side: const BorderSide(color: SalahColors.champagneGold),
                                    ),
                                    onPressed: () => ShareHelper.shareText(
                                      title: 'Asma ul Husna #${item['number']} — ${item['transliteration']}',
                                      arabic: item['name'].toString(),
                                      body: meaning.toString(),
                                    ),
                                    icon: const Icon(Icons.share_outlined, size: 18),
                                    label: const Text('Share'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 22),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            OutlinedButton.icon(
                              onPressed: () => setState(() => _idx = (_idx - 1 + all.length) % all.length),
                              icon: const Icon(Icons.arrow_back),
                              label: const Text('Prev'),
                            ),
                            ElevatedButton.icon(
                              onPressed: () => setState(() => _idx = (_idx + 1) % all.length),
                              icon: const Icon(Icons.arrow_forward),
                              label: const Text('Next'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          }

          final filtered = _query.isEmpty
              ? all
              : all.where((e) {
                  final m = ((e['en'] as Map?)?['meaning'] ?? '').toString().toLowerCase();
                  return e['transliteration'].toString().toLowerCase().contains(_query) ||
                      m.contains(_query) ||
                      e['name'].toString().contains(_query) ||
                      e['number'].toString() == _query;
                }).toList();

          return Column(
            children: [
              fullAudioBanner,
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
                child: TextField(
                  onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
                  decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Search 99 Names...'),
                ),
              ),
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 0.96,
                  ),
                  itemCount: filtered.length,
                  itemBuilder: (ctx, i) {
                    final item = filtered[i];
                    final meaning = ((item['en'] as Map?)?['meaning'] ?? '').toString();
                    return InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () => _speakName(item),
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text('${item['number']}', style: const TextStyle(fontSize: 11.5, color: SalahColors.champagneGold, fontWeight: FontWeight.w800)),
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      InkWell(
                                        borderRadius: BorderRadius.circular(99),
                                        onTap: () => _speakName(item),
                                        child: const Padding(
                                          padding: EdgeInsets.all(4),
                                          child: Icon(Icons.volume_up_rounded, size: 18, color: SalahColors.champagneGold),
                                        ),
                                      ),
                                      InkWell(
                                        borderRadius: BorderRadius.circular(99),
                                        onTap: () => ShareHelper.shareText(
                                          title: 'Asma ul Husna #${item['number']} — ${item['transliteration']}',
                                          arabic: item['name'].toString(),
                                          body: meaning,
                                        ),
                                        child: const Padding(
                                          padding: EdgeInsets.all(4),
                                          child: Icon(Icons.share_outlined, size: 16),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              Expanded(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: ArabicText(item['name'].toString(), size: 28, textAlign: TextAlign.center),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      item['transliteration'].toString(),
                                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    Text(
                                      meaning,
                                      style: Theme.of(context).textTheme.bodySmall,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
