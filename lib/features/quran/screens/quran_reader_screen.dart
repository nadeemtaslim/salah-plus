import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/services/audio_controller.dart';
import '../../../core/services/content_repository.dart';
import '../../../core/services/local_db.dart';
import '../../../core/services/settings_provider.dart';
import '../../../core/services/share_helper.dart';
import '../../../core/theme/salah_colors.dart';
import '../../../shared/widgets/luxury_components.dart';

class QuranReaderScreen extends ConsumerStatefulWidget {
  final int surahNumber;
  final int initialAyah;

  const QuranReaderScreen({
    super.key,
    required this.surahNumber,
    this.initialAyah = 1,
  });

  @override
  ConsumerState<QuranReaderScreen> createState() => _QuranReaderScreenState();
}

class _QuranReaderScreenState extends ConsumerState<QuranReaderScreen> {
  double _arabicSize = 26;
  bool _showMulti = false;
  bool _showTafsir = false;
  late String _activeEdition;
  late bool _showTranslit;
  int? _playingAyahIdx;
  bool _continuous = false;
  bool _showPlayerBar = false;
  List<QuranAyah> _cachedAyahs = [];
  SurahMeta? _cachedMeta;
  final ScrollController _scrollCtrl = ScrollController();
  Future<Map<String, dynamic>>? _loader;

  @override
  void initState() {
    super.initState();
    final s = ref.read(settingsProvider);
    _activeEdition = s.quranTranslationLang;
    _showTranslit = s.showTransliteration;
    _showMulti = s.showMultiTranslation;
    _loader = _loadSurah();
    Future.microtask(() {
      ref.read(settingsProvider.notifier).update(
            (c) => c.copyWith(lastSurah: widget.surahNumber, lastAyah: widget.initialAyah),
          );
    });
  }

  @override
  void didUpdateWidget(covariant QuranReaderScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.surahNumber != widget.surahNumber) {
      setState(() {
        _playingAyahIdx = null;
        _loader = _loadSurah();
      });
    }
  }

  @override
  void dispose() {
    _scrollCtrl.dispose();
    super.dispose();
  }

  Future<Map<String, dynamic>> _loadSurah() async {
    final repo = ContentRepository.instance;
    final surahs = await repo.getSurahs();
    final meta = surahs[widget.surahNumber - 1];
    final ayahs = await repo.getSurahAyahs(widget.surahNumber);
    final en = await repo.getSurahTranslation('en', widget.surahNumber);
    final hi = await repo.getSurahTranslation('hi', widget.surahNumber);
    final ur = await repo.getSurahTranslation('ur', widget.surahNumber);
    final bn = await repo.getSurahTranslation('bn', widget.surahNumber);
    final tr = await repo.getSurahTranslation('tr', widget.surahNumber);
    final tafsirEn = await repo.getSurahTafsir('en', widget.surahNumber);
    final tafsirAr = await repo.getSurahTafsir('ar', widget.surahNumber);
    _cachedAyahs = ayahs;
    _cachedMeta = meta;
    return {
      'meta': meta,
      'ayahs': ayahs,
      'en': en,
      'hi': hi,
      'ur': ur,
      'bn': bn,
      'tr': tr,
      'tafsirEn': tafsirEn,
      'tafsirAr': tafsirAr,
    };
  }

  void _playAyahIndex(int idx, {bool forceSingle = false}) {
    if (_cachedAyahs.isEmpty || _cachedMeta == null) return;
    final safeIdx = idx.clamp(0, _cachedAyahs.length - 1);
    final audio = ref.read(audioControllerProvider);
    final ctrl = ref.read(audioControllerProvider.notifier);
    setState(() {
      _playingAyahIdx = safeIdx;
      if (!forceSingle) _showPlayerBar = true;
    });

    if (_continuous && !forceSingle) {
      final urls = _cachedAyahs
          .map((a) => AudioController.ayahUrl(audio.reciterId, a.globalNumber))
          .toList();
      final titles = _cachedAyahs
          .map((a) => '${_cachedMeta!.englishName} ${a.surah}:${a.numberInSurah}')
          .toList();
      ctrl.playQueue(
        urls: urls,
        titles: titles,
        startIndex: safeIdx,
        subtitle: '${ctrl.reciterName()} • Gapless',
      );
    } else {
      final ayah = _cachedAyahs[safeIdx];
      ctrl.play(
        url: AudioController.ayahUrl(audio.reciterId, ayah.globalNumber),
        title: '${_cachedMeta!.englishName} ${ayah.surah}:${ayah.numberInSurah}',
        subtitle: ctrl.reciterName(),
      );
    }
    _scrollToAyah(safeIdx);
  }

  void _scrollToAyah(int safeIdx) {
    if (_scrollCtrl.hasClients) {
      final est = (safeIdx * 230.0).clamp(0.0, _scrollCtrl.position.maxScrollExtent);
      _scrollCtrl.animateTo(est, duration: const Duration(milliseconds: 400), curve: Curves.easeOut);
    }
  }

  void _pickReciter() {
    final audio = ref.read(audioControllerProvider);
    final ctrl = ref.read(audioControllerProvider.notifier);
    showModalBottomSheet(
      context: context,
      builder: (ctx) => ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Choose Quran Reciter (15 Verified)', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
          const SizedBox(height: 8),
          ...AudioController.reciters.map((r) => RadioListTile<String>(
                value: r.id,
                groupValue: audio.reciterId,
                activeColor: SalahColors.champagneGold,
                title: Text(r.name),
                subtitle: Text('${r.bitrate} kbps • Gapless continuous ready'),
                onChanged: (v) {
                  if (v != null) {
                    ctrl.setReciter(v);
                    if (_playingAyahIdx != null) _playAyahIndex(_playingAyahIdx!);
                  }
                  Navigator.pop(ctx);
                },
              )),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final audio = ref.watch(audioControllerProvider);
    final audioCtrl = ref.read(audioControllerProvider.notifier);

    ref.listen<AudioPlaybackState>(audioControllerProvider, (prev, next) {
      if (_continuous && next.queueIndex >= 0 && next.queueIndex < _cachedAyahs.length && next.queueIndex != _playingAyahIdx) {
        setState(() => _playingAyahIdx = next.queueIndex);
        _scrollToAyah(next.queueIndex);
      } else if (prev?.status != 'completed' && next.status == 'completed' && !_continuous) {
        setState(() => _playingAyahIdx = null);
      } else if (prev?.status != 'completed' && next.status == 'completed' && next.queueIndex >= _cachedAyahs.length - 1) {
        setState(() => _playingAyahIdx = null);
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: Text('Surah ${widget.surahNumber}'),
        actions: [
          if (widget.surahNumber > 1)
            IconButton(
              tooltip: 'Previous Surah',
              icon: const Icon(Icons.skip_previous_rounded),
              onPressed: () => context.pushReplacement('/quran/read/${widget.surahNumber - 1}'),
            ),
          if (widget.surahNumber < 114)
            IconButton(
              tooltip: 'Next Surah',
              icon: const Icon(Icons.skip_next_rounded),
              onPressed: () => context.pushReplacement('/quran/read/${widget.surahNumber + 1}'),
            ),
          IconButton(
            tooltip: 'Choose Reciter',
            icon: const Icon(Icons.record_voice_over_outlined),
            onPressed: _pickReciter,
          ),
          IconButton(
            tooltip: 'Reader Options',
            icon: const Icon(Icons.tune),
            onPressed: _openSettingsSheet,
          ),
        ],
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _loader,
        builder: (context, snap) {
          if (snap.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline, size: 48, color: SalahColors.errorRose),
                    const SizedBox(height: 12),
                    Text('Could not load Surah ${widget.surahNumber}', style: const TextStyle(fontWeight: FontWeight.w700)),
                    Text('${snap.error}', textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
                    const SizedBox(height: 12),
                    ElevatedButton(onPressed: () => setState(() => _loader = _loadSurah()), child: const Text('Retry')),
                  ],
                ),
              ),
            );
          }
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final d = snap.data!;
          final meta = d['meta'] as SurahMeta;
          final ayahs = d['ayahs'] as List<QuranAyah>;
          final transMap = {
            'en': d['en'] as List<String>,
            'hi': d['hi'] as List<String>,
            'ur': d['ur'] as List<String>,
            'bn': d['bn'] as List<String>,
          };
          final translit = d['tr'] as List<String>;
          final tafsirEn = d['tafsirEn'] as List<String>;
          final tafsirAr = d['tafsirAr'] as List<String>;

          return Column(
            children: [
              // Clean toolbar
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                child: Row(
                  children: [
                    ActionChip(
                      avatar: const Icon(Icons.person_outline, size: 16, color: SalahColors.champagneGold),
                      label: Text(audioCtrl.reciterName().split(' ').last, style: const TextStyle(fontSize: 11.5)),
                      onPressed: _pickReciter,
                    ),
                    const SizedBox(width: 6),
                    FilterChip(
                      label: const Text('Tafsir', style: TextStyle(fontSize: 11.5)),
                      selected: _showTafsir,
                      onSelected: (v) => setState(() => _showTafsir = v),
                    ),
                    const SizedBox(width: 6),
                    FilterChip(
                      label: const Text('Translit', style: TextStyle(fontSize: 11.5)),
                      selected: _showTranslit,
                      onSelected: (v) => setState(() => _showTranslit = v),
                    ),
                    const SizedBox(width: 6),
                    FilterChip(
                      label: const Text('Continuous Bar', style: TextStyle(fontSize: 11.5)),
                      selected: _continuous,
                      onSelected: (v) {
                        setState(() {
                          _continuous = v;
                          _showPlayerBar = v;
                        });
                        if (v) {
                          _playAyahIndex(_playingAyahIdx ?? 0);
                        } else {
                          audioCtrl.stop();
                          setState(() => _playingAyahIdx = null);
                        }
                      },
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  controller: _scrollCtrl,
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 20),
                  itemCount: ayahs.length + 2,
                  itemBuilder: (ctx, idx) {
                    if (idx == 0) {
                      return Container(
                        margin: const EdgeInsets.only(bottom: 14),
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          gradient: const LinearGradient(colors: [SalahColors.deepEmerald, SalahColors.royalEmerald]),
                          border: Border.all(color: SalahColors.champagneGold.withValues(alpha: 0.45)),
                        ),
                        child: Column(
                          children: [
                            ArabicText(meta.nameAr, size: 32, color: SalahColors.champagneGold, textAlign: TextAlign.center),
                            Text('${meta.englishName} — ${meta.englishNameTranslation}',
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16)),
                            Text('${meta.revelationType} • ${meta.numberOfAyahs} Ayahs',
                                style: const TextStyle(color: Color(0xCCFAF9F5), fontSize: 12)),
                            if (meta.number != 1 && meta.number != 9) ...[
                              const SizedBox(height: 10),
                              const ArabicText('بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ', size: 24, color: SalahColors.softGold, textAlign: TextAlign.center),
                            ],
                          ],
                        ),
                      );
                    }
                    // Bottom Next/Prev Surah navigation row
                    if (idx == ayahs.length + 1) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Row(
                          children: [
                            if (widget.surahNumber > 1)
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () => context.pushReplacement('/quran/read/${widget.surahNumber - 1}'),
                                  icon: const Icon(Icons.arrow_back),
                                  label: Text('Surah ${widget.surahNumber - 1}'),
                                ),
                              ),
                            if (widget.surahNumber > 1 && widget.surahNumber < 114) const SizedBox(width: 10),
                            if (widget.surahNumber < 114)
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: () => context.pushReplacement('/quran/read/${widget.surahNumber + 1}'),
                                  icon: const Icon(Icons.arrow_forward),
                                  label: Text('Next: Surah ${widget.surahNumber + 1}'),
                                ),
                              ),
                          ],
                        ),
                      );
                    }

                    final i = idx - 1;
                    final a = ayahs[i];
                    final isActive = _playingAyahIdx == i;
                    final primaryTrans = i < transMap[_activeEdition]!.length ? transMap[_activeEdition]![i] : '';
                    final tText = _activeEdition == 'ar'
                        ? (i < tafsirAr.length ? tafsirAr[i] : '')
                        : (i < tafsirEn.length ? tafsirEn[i] : '');

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Card(
                        color: isActive ? SalahColors.champagneGold.withValues(alpha: 0.16) : null,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                          side: BorderSide(
                            color: isActive ? SalahColors.champagneGold : Theme.of(context).dividerColor,
                            width: isActive ? 2.2 : 1,
                          ),
                        ),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(20),
                          onTap: () => _playAyahIndex(i, forceSingle: !_continuous),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: isActive ? SalahColors.champagneGold : SalahColors.champagneGold.withValues(alpha: 0.16),
                                        borderRadius: BorderRadius.circular(99),
                                      ),
                                      child: Text(
                                        isActive ? 'PLAYING ${meta.number}:${a.numberInSurah}' : '${meta.number}:${a.numberInSurah} • Juz ${a.juz}',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w800,
                                          color: isActive ? SalahColors.deepEmerald : null,
                                        ),
                                      ),
                                    ),
                                    const Spacer(),
                                    IconButton(
                                      tooltip: isActive && audio.isPlaying ? 'Stop this verse' : 'Play this verse',
                                      visualDensity: VisualDensity.compact,
                                      icon: Icon(
                                        isActive && audio.isPlaying ? Icons.stop_circle_rounded : Icons.play_circle_outline_rounded,
                                        size: 22,
                                        color: SalahColors.champagneGold,
                                      ),
                                      onPressed: () {
                                        if (isActive && audio.isPlaying) {
                                          audioCtrl.stop();
                                          setState(() => _playingAyahIdx = null);
                                        } else {
                                          _playAyahIndex(i, forceSingle: true);
                                        }
                                      },
                                    ),
                                    IconButton(
                                      visualDensity: VisualDensity.compact,
                                      icon: const Icon(Icons.bookmark_add_outlined, size: 19),
                                      onPressed: () async {
                                        await LocalDb.instance.upsert('bookmarks', {
                                          'id': 'quran_${meta.number}_${a.numberInSurah}',
                                          'kind': 'quran',
                                          'ref_id': '${meta.number}:${a.numberInSurah}',
                                          'title': '${meta.englishName} (${meta.number}:${a.numberInSurah})',
                                          'snippet': primaryTrans.length > 140 ? '${primaryTrans.substring(0, 140)}...' : primaryTrans,
                                          'created_at': DateTime.now().millisecondsSinceEpoch,
                                        });
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(content: Text('Bookmarked ${meta.number}:${a.numberInSurah}')),
                                          );
                                        }
                                      },
                                    ),
                                    IconButton(
                                      visualDensity: VisualDensity.compact,
                                      icon: const Icon(Icons.copy, size: 17),
                                      onPressed: () {
                                        Clipboard.setData(ClipboardData(text: '${a.arabic}\n$primaryTrans (${meta.number}:${a.numberInSurah})'));
                                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Copied verse')));
                                      },
                                    ),
                                    IconButton(
                                      tooltip: 'Share full verse',
                                      visualDensity: VisualDensity.compact,
                                      icon: const Icon(Icons.share_outlined, size: 19, color: SalahColors.champagneGold),
                                      onPressed: () => ShareHelper.shareText(
                                        title: '${meta.englishName} (${meta.number}:${a.numberInSurah})',
                                        arabic: a.arabic,
                                        transliteration: i < translit.length ? translit[i] : null,
                                        body: primaryTrans,
                                        source: 'Holy Quran ${meta.number}:${a.numberInSurah}',
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                ArabicText(a.arabic, size: _arabicSize),
                                if (_showTranslit && i < translit.length) ...[
                                  const SizedBox(height: 8),
                                  Text(translit[i], style: TextStyle(fontStyle: FontStyle.italic, fontSize: 13.5, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7))),
                                ],
                                const SizedBox(height: 10),
                                if (_showMulti)
                                  ...['en', 'hi', 'ur', 'bn'].map((code) => Padding(
                                        padding: const EdgeInsets.only(bottom: 8),
                                        child: Column(
                                          crossAxisAlignment: code == 'ur' ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                                          children: [
                                            Text(code.toUpperCase(), style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: SalahColors.champagneGold)),
                                            Directionality(
                                              textDirection: code == 'ur' ? TextDirection.rtl : TextDirection.ltr,
                                              child: Text(i < transMap[code]!.length ? transMap[code]![i] : '', style: TextStyle(fontSize: 14.5, height: code == 'ur' ? 2.0 : 1.55)),
                                            ),
                                          ],
                                        ),
                                      ))
                                else
                                  Directionality(
                                    textDirection: _activeEdition == 'ur' ? TextDirection.rtl : TextDirection.ltr,
                                    child: Text(primaryTrans, style: TextStyle(fontSize: 15, height: _activeEdition == 'ur' ? 2.05 : 1.6)),
                                  ),
                                if (_showTafsir && tText.isNotEmpty) ...[
                                  const Divider(height: 16),
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: SalahColors.champagneGold.withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Text('TAFSIR', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: SalahColors.champagneGold)),
                                        const SizedBox(height: 4),
                                        Text(tText, style: const TextStyle(fontSize: 13.5, height: 1.55)),
                                      ],
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              // Bottom audio navigation bar shown ONLY when "Continuous Bar" is checked!
              if (_showPlayerBar)
                SafeArea(
                  top: false,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: SalahColors.deepEmerald,
                      border: Border(top: BorderSide(color: SalahColors.champagneGold.withValues(alpha: 0.6), width: 1.5)),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                _playingAyahIdx != null
                                    ? 'Ayah ${meta.number}:${_playingAyahIdx! + 1} / ${ayahs.length}'
                                    : 'Tap Play to recite ${meta.englishName}',
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                audio.error.isNotEmpty
                                    ? audio.error
                                    : '${audioCtrl.reciterName()} • Gapless Continuous',
                                style: TextStyle(color: audio.error.isNotEmpty ? Colors.orangeAccent : SalahColors.softGold, fontSize: 11),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          color: Colors.white,
                          icon: const Icon(Icons.skip_previous_rounded),
                          onPressed: () => _playAyahIndex((_playingAyahIdx ?? 0) - 1),
                        ),
                        IconButton.filled(
                          style: IconButton.styleFrom(backgroundColor: SalahColors.champagneGold),
                          color: SalahColors.deepEmerald,
                          icon: Icon(audio.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded),
                          onPressed: () {
                            if (_playingAyahIdx == null) {
                              _playAyahIndex(0);
                            } else {
                              audioCtrl.togglePlayPause();
                            }
                          },
                        ),
                        IconButton(
                          color: Colors.white,
                          icon: const Icon(Icons.skip_next_rounded),
                          onPressed: () => _playAyahIndex((_playingAyahIdx ?? -1) + 1),
                        ),
                        IconButton(
                          tooltip: 'Stop & hide bar',
                          color: Colors.white70,
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () {
                            audioCtrl.stop();
                            setState(() {
                              _playingAyahIdx = null;
                              _continuous = false;
                              _showPlayerBar = false;
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  void _openSettingsSheet() {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) => Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Quran Reader Options', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 17)),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: [('en', 'English'), ('hi', 'हिन्दी'), ('ur', 'اردو'), ('bn', 'বাংলা')]
                    .map((e) => ChoiceChip(
                          label: Text(e.$2),
                          selected: _activeEdition == e.$1,
                          onSelected: (_) {
                            setState(() => _activeEdition = e.$1);
                            setModal(() {});
                          },
                        ))
                    .toList(),
              ),
              SwitchListTile(
                value: _showMulti,
                title: const Text('Compare All 4 Languages'),
                onChanged: (v) {
                  setState(() => _showMulti = v);
                  setModal(() {});
                },
              ),
              Row(
                children: [
                  const Text('Arabic Size'),
                  Expanded(
                    child: Slider(
                      value: _arabicSize,
                      min: 18,
                      max: 42,
                      onChanged: (v) {
                        setState(() => _arabicSize = v);
                        setModal(() {});
                      },
                    ),
                  ),
                  Text('${_arabicSize.round()}'),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
