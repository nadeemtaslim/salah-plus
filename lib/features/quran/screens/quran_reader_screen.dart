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

enum _KindlePaper { obsidian, sepia, ivory }

class QuranReaderScreen extends ConsumerStatefulWidget {
  final int surahNumber;
  final int initialAyah;
  final bool startKindleMode;

  const QuranReaderScreen({
    super.key,
    required this.surahNumber,
    this.initialAyah = 1,
    this.startKindleMode = false,
  });

  @override
  ConsumerState<QuranReaderScreen> createState() => _QuranReaderScreenState();
}

class _QuranReaderScreenState extends ConsumerState<QuranReaderScreen> {
  double _arabicSize = 26;
  double _lineHeight = 1.9;
  bool _showMulti = false;
  bool _showTafsir = false;
  late String _activeEdition;
  late bool _showTranslit;
  bool _showTranslation = true;
  late bool _kindleMode;
  _KindlePaper _kindlePaper = _KindlePaper.sepia;
  int _kindlePage = 0;
  PageController? _pageCtrl;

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
    _kindleMode = widget.startKindleMode;
    _kindlePage = (widget.initialAyah - 1).clamp(0, 9999);
    _pageCtrl = PageController(initialPage: _kindlePage);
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
        _kindlePage = 0;
        _pageCtrl?.dispose();
        _pageCtrl = PageController(initialPage: 0);
        _loader = _loadSurah();
      });
    }
  }

  @override
  void dispose() {
    _scrollCtrl.dispose();
    _pageCtrl?.dispose();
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
    if (_kindlePage >= ayahs.length) {
      _kindlePage = 0;
      _pageCtrl?.dispose();
      _pageCtrl = PageController(initialPage: 0);
    }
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
      showDragHandle: true,
      builder: (ctx) => ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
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

  Future<void> _bookmarkAyah(SurahMeta meta, QuranAyah a, String primaryTrans) async {
    await LocalDb.instance.upsert('bookmarks', {
      'id': 'quran_${meta.number}_${a.numberInSurah}',
      'kind': 'quran',
      'ref_id': '${meta.number}:${a.numberInSurah}',
      'title': '${meta.englishName} (${meta.number}:${a.numberInSurah})',
      'snippet': primaryTrans.length > 140 ? '${primaryTrans.substring(0, 140)}...' : primaryTrans,
      'created_at': DateTime.now().millisecondsSinceEpoch,
    });
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Bookmarked ${meta.englishName} ${meta.number}:${a.numberInSurah}')),
      );
    }
  }

  Color get _paperBg => switch (_kindlePaper) {
        _KindlePaper.obsidian => const Color(0xFF0C1411),
        _KindlePaper.sepia => const Color(0xFFF4EAD5),
        _KindlePaper.ivory => const Color(0xFFFAF9F5),
      };

  Color get _paperFg => switch (_kindlePaper) {
        _KindlePaper.obsidian => const Color(0xFFEBE8DE),
        _KindlePaper.sepia => const Color(0xFF2B2118),
        _KindlePaper.ivory => const Color(0xFF172421),
      };

  Color get _paperAccent => switch (_kindlePaper) {
        _KindlePaper.obsidian => SalahColors.champagneGold,
        _KindlePaper.sepia => const Color(0xFF7B4F12),
        _KindlePaper.ivory => SalahColors.royalEmerald,
      };

  Color get _paperBar => switch (_kindlePaper) {
        _KindlePaper.obsidian => const Color(0xFF13221D),
        _KindlePaper.sepia => const Color(0xFFE8DAC0),
        _KindlePaper.ivory => const Color(0xFFEEECE4),
      };

  @override
  Widget build(BuildContext context) {
    final audio = ref.watch(audioControllerProvider);
    final audioCtrl = ref.read(audioControllerProvider.notifier);

    ref.listen<AudioPlaybackState>(audioControllerProvider, (prev, next) {
      if (_continuous && next.queueIndex >= 0 && next.queueIndex < _cachedAyahs.length && next.queueIndex != _playingAyahIdx) {
        setState(() => _playingAyahIdx = next.queueIndex);
        if (!_kindleMode) _scrollToAyah(next.queueIndex);
      } else if (prev?.status != 'completed' && next.status == 'completed' && !_continuous) {
        setState(() => _playingAyahIdx = null);
      } else if (prev?.status != 'completed' && next.status == 'completed' && next.queueIndex >= _cachedAyahs.length - 1) {
        setState(() => _playingAyahIdx = null);
      }
    });

    return FutureBuilder<Map<String, dynamic>>(
      future: _loader,
      builder: (context, snap) {
        if (snap.hasError) {
          return Scaffold(
            appBar: AppBar(title: Text('Surah ${widget.surahNumber}')),
            body: Center(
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
            ),
          );
        }
        if (!snap.hasData) {
          return Scaffold(
            appBar: AppBar(title: Text('Surah ${widget.surahNumber}')),
            body: const Center(child: CircularProgressIndicator()),
          );
        }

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

        if (_kindleMode) {
          return _buildKindleScaffold(meta, ayahs, transMap, translit, tafsirEn, tafsirAr, audio, audioCtrl);
        }

        return Scaffold(
          appBar: AppBar(
            titleSpacing: 4,
            title: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    meta.englishName,
                    style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
                  ),
                  Text(
                    'Surah ${meta.number} • ${meta.numberOfAyahs} Ayahs • ${meta.revelationType}',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.68),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              IconButton(
                tooltip: 'Kindle Book Mode',
                icon: const Icon(Icons.menu_book_rounded, color: SalahColors.champagneGold),
                onPressed: () {
                  final start = (_playingAyahIdx ?? 0).clamp(0, ayahs.length - 1);
                  _pageCtrl?.dispose();
                  _pageCtrl = PageController(initialPage: start);
                  setState(() {
                    _kindlePage = start;
                    _kindleMode = true;
                  });
                },
              ),
              IconButton(
                tooltip: 'Reader Options (Aa)',
                icon: const Icon(Icons.tune_rounded),
                onPressed: _openSettingsSheet,
              ),
            ],
          ),
          body: Column(
            children: [
              // Single-row fit-on-screen toolbar (ZERO horizontal scrolling!)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 6, 12, 4),
                child: Row(
                  children: [
                    Expanded(
                      child: _ToolbarPill(
                        label: 'Reciter',
                        icon: Icons.person_outline_rounded,
                        active: false,
                        onTap: _pickReciter,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: _ToolbarPill(
                        label: 'Tafsir',
                        icon: Icons.auto_stories_outlined,
                        active: _showTafsir,
                        onTap: () => setState(() => _showTafsir = !_showTafsir),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: _ToolbarPill(
                        label: 'Translit',
                        icon: Icons.translate_rounded,
                        active: _showTranslit,
                        onTap: () => setState(() => _showTranslit = !_showTranslit),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: _ToolbarPill(
                        label: 'Audio',
                        icon: _continuous ? Icons.graphic_eq_rounded : Icons.headphones_rounded,
                        active: _continuous || _showPlayerBar,
                        onTap: () {
                          final v = !_continuous;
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
                        padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(22),
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [Color(0xFF032D24), SalahColors.royalEmerald],
                          ),
                          border: Border.all(color: SalahColors.champagneGold.withValues(alpha: 0.5)),
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                if (widget.surahNumber > 1)
                                  TextButton.icon(
                                    style: TextButton.styleFrom(
                                      foregroundColor: SalahColors.softGold,
                                      visualDensity: VisualDensity.compact,
                                      padding: const EdgeInsets.symmetric(horizontal: 6),
                                    ),
                                    onPressed: () => context.pushReplacement('/quran/read/${widget.surahNumber - 1}'),
                                    icon: const Icon(Icons.chevron_left_rounded, size: 18),
                                    label: const Text('Prev', style: TextStyle(fontSize: 12)),
                                  )
                                else
                                  const SizedBox(width: 56),
                                Text(
                                  'SURAH ${meta.number}',
                                  style: const TextStyle(color: SalahColors.champagneGold, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1.4),
                                ),
                                if (widget.surahNumber < 114)
                                  TextButton.icon(
                                    style: TextButton.styleFrom(
                                      foregroundColor: SalahColors.softGold,
                                      visualDensity: VisualDensity.compact,
                                      padding: const EdgeInsets.symmetric(horizontal: 6),
                                    ),
                                    onPressed: () => context.pushReplacement('/quran/read/${widget.surahNumber + 1}'),
                                    label: const Text('Next', style: TextStyle(fontSize: 12)),
                                    icon: const Icon(Icons.chevron_right_rounded, size: 18),
                                  )
                                else
                                  const SizedBox(width: 56),
                              ],
                            ),
                            ArabicText(meta.nameAr, size: 34, color: SalahColors.champagneGold, textAlign: TextAlign.center),
                            const SizedBox(height: 2),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                '${meta.englishName} — ${meta.englishNameTranslation}',
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15.5),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text('${meta.revelationType} • ${meta.numberOfAyahs} Ayahs',
                                style: const TextStyle(color: Color(0xCCFAF9F5), fontSize: 12)),
                            if (meta.number != 1 && meta.number != 9) ...[
                              const SizedBox(height: 12),
                              const Divider(color: Color(0x33D6B36A), height: 1),
                              const SizedBox(height: 10),
                              const ArabicText('بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ', size: 24, color: SalahColors.softGold, textAlign: TextAlign.center),
                            ],
                          ],
                        ),
                      );
                    }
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
                                  label: FutureBuilder<String>(
                                    future: ContentRepository.instance.getSurahName(widget.surahNumber - 1),
                                    builder: (_, sn) => Text(sn.data ?? 'Previous', maxLines: 1, overflow: TextOverflow.ellipsis),
                                  ),
                                ),
                              ),
                            if (widget.surahNumber > 1 && widget.surahNumber < 114) const SizedBox(width: 10),
                            if (widget.surahNumber < 114)
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: () => context.pushReplacement('/quran/read/${widget.surahNumber + 1}'),
                                  icon: const Icon(Icons.arrow_forward),
                                  label: FutureBuilder<String>(
                                    future: ContentRepository.instance.getSurahName(widget.surahNumber + 1),
                                    builder: (_, sn) => Text(sn.data ?? 'Next', maxLines: 1, overflow: TextOverflow.ellipsis),
                                  ),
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
                                      onPressed: () => _bookmarkAyah(meta, a, primaryTrans),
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
                                ArabicText(a.arabic, size: _arabicSize, height: _lineHeight),
                                if (_showTranslit && i < translit.length) ...[
                                  const SizedBox(height: 8),
                                  Text(translit[i], style: TextStyle(fontStyle: FontStyle.italic, fontSize: 13.5, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.72))),
                                ],
                                if (_showTranslation) ...[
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
                                ],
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
              if (_showPlayerBar) _buildBottomAudioBar(meta, ayahs, audio, audioCtrl),
            ],
          ),
        );
      },
    );
  }

  /// ALWAYS-VISIBLE, ALWAYS-CLICKABLE Kindle Book Mode with Obsidian / Sepia / Ivory themes!
  Widget _buildKindleScaffold(
    SurahMeta meta,
    List<QuranAyah> ayahs,
    Map<String, List<String>> transMap,
    List<String> translit,
    List<String> tafsirEn,
    List<String> tafsirAr,
    AudioPlaybackState audio,
    AudioController audioCtrl,
  ) {
    final safeIdx = _kindlePage.clamp(0, ayahs.length - 1);
    final currentAyah = ayahs[safeIdx];
    final currentTrans = safeIdx < transMap[_activeEdition]!.length ? transMap[_activeEdition]![safeIdx] : '';

    return Scaffold(
      backgroundColor: _paperBg,
      body: SafeArea(
        child: Column(
          children: [
            // ALWAYS-VISIBLE Top Reader Bar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              decoration: BoxDecoration(
                color: _paperBar,
                border: Border(bottom: BorderSide(color: _paperAccent.withValues(alpha: 0.25))),
              ),
              child: Row(
                children: [
                  IconButton(
                    tooltip: 'Exit Kindle Mode',
                    color: _paperFg,
                    icon: const Icon(Icons.arrow_back_rounded),
                    onPressed: () => setState(() => _kindleMode = false),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            meta.englishName,
                            style: TextStyle(color: _paperFg, fontWeight: FontWeight.w800, fontSize: 16.5),
                          ),
                        ),
                        Text(
                          'Page ${safeIdx + 1} of ${ayahs.length} • Juz ${currentAyah.juz}',
                          style: TextStyle(color: _paperFg.withValues(alpha: 0.68), fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Bookmark page',
                    color: _paperAccent,
                    icon: const Icon(Icons.bookmark_add_outlined, size: 21),
                    onPressed: () => _bookmarkAyah(meta, currentAyah, currentTrans),
                  ),
                  // Prominent, always-visible Aa Settings Pill!
                  Padding(
                    padding: const EdgeInsets.only(right: 4),
                    child: FilledButton.tonalIcon(
                      style: FilledButton.styleFrom(
                        backgroundColor: _paperAccent.withValues(alpha: 0.16),
                        foregroundColor: _paperAccent,
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        minimumSize: const Size(0, 36),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(color: _paperAccent.withValues(alpha: 0.5)),
                        ),
                      ),
                      onPressed: _openSettingsSheet,
                      icon: const Icon(Icons.text_fields_rounded, size: 17),
                      label: const Text('Aa', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5)),
                    ),
                  ),
                ],
              ),
            ),
            // Swipeable Book Page Content
            Expanded(
              child: PageView.builder(
                controller: _pageCtrl,
                itemCount: ayahs.length,
                onPageChanged: (p) {
                  setState(() => _kindlePage = p);
                  ref.read(settingsProvider.notifier).update(
                        (c) => c.copyWith(lastSurah: widget.surahNumber, lastAyah: ayahs[p].numberInSurah),
                      );
                },
                itemBuilder: (ctx, i) {
                  final a = ayahs[i];
                  final trans = i < transMap[_activeEdition]!.length ? transMap[_activeEdition]![i] : '';
                  final tText = _activeEdition == 'ar'
                      ? (i < tafsirAr.length ? tafsirAr[i] : '')
                      : (i < tafsirEn.length ? tafsirEn[i] : '');
                  final isPlaying = _playingAyahIdx == i && audio.isPlaying;

                  return SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (i == 0 && meta.number != 1 && meta.number != 9) ...[
                          ArabicText(
                            'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ',
                            size: _arabicSize - 2,
                            color: _paperAccent,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 18),
                          Divider(color: _paperAccent.withValues(alpha: 0.25)),
                          const SizedBox(height: 18),
                        ],
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(99),
                                border: Border.all(color: _paperAccent.withValues(alpha: 0.45)),
                              ),
                              child: Text(
                                '${meta.englishName}  •  ${meta.number}:${a.numberInSurah}',
                                style: TextStyle(color: _paperAccent, fontSize: 11.5, fontWeight: FontWeight.w700),
                              ),
                            ),
                            const SizedBox(width: 8),
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              color: _paperAccent,
                              icon: Icon(isPlaying ? Icons.stop_circle_rounded : Icons.play_circle_outline_rounded, size: 22),
                              onPressed: () {
                                if (isPlaying) {
                                  audioCtrl.stop();
                                  setState(() => _playingAyahIdx = null);
                                } else {
                                  _playAyahIndex(i, forceSingle: true);
                                }
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 22),
                        ArabicText(
                          a.arabic,
                          size: _arabicSize + 4,
                          height: _lineHeight + 0.15,
                          color: _paperFg,
                          textAlign: TextAlign.center,
                        ),
                        if (_showTranslit && i < translit.length) ...[
                          const SizedBox(height: 18),
                          Text(
                            translit[i],
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontStyle: FontStyle.italic,
                              fontSize: 14.5,
                              height: 1.55,
                              color: _paperAccent.withValues(alpha: 0.9),
                            ),
                          ),
                        ],
                        if (_showTranslation && trans.isNotEmpty) ...[
                          const SizedBox(height: 22),
                          Divider(color: _paperFg.withValues(alpha: 0.14)),
                          const SizedBox(height: 16),
                          Directionality(
                            textDirection: _activeEdition == 'ur' ? TextDirection.rtl : TextDirection.ltr,
                            child: Text(
                              trans,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: _paperFg.withValues(alpha: 0.9),
                                fontSize: 16.5,
                                height: _activeEdition == 'ur' ? 2.1 : 1.7,
                              ),
                            ),
                          ),
                        ],
                        if (_showTafsir && tText.isNotEmpty) ...[
                          const SizedBox(height: 20),
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: _paperAccent.withValues(alpha: 0.09),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: _paperAccent.withValues(alpha: 0.25)),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('TAFSIR', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: _paperAccent)),
                                const SizedBox(height: 6),
                                Text(tText, style: TextStyle(color: _paperFg.withValues(alpha: 0.88), fontSize: 14, height: 1.6)),
                              ],
                            ),
                          ),
                        ],
                        const SizedBox(height: 22),
                        Center(
                          child: TextButton.icon(
                            style: TextButton.styleFrom(foregroundColor: _paperAccent),
                            onPressed: () => ShareHelper.shareText(
                              title: '${meta.englishName} (${meta.number}:${a.numberInSurah})',
                              arabic: a.arabic,
                              transliteration: i < translit.length ? translit[i] : null,
                              body: trans,
                              source: 'Holy Quran ${meta.number}:${a.numberInSurah}',
                            ),
                            icon: const Icon(Icons.share_outlined, size: 17),
                            label: const Text('Share Ayah'),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            // ALWAYS-VISIBLE Bottom Kindle Controls Bar (Paper theme + Font size + Prev/Next)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: _paperBar,
                border: Border(top: BorderSide(color: _paperAccent.withValues(alpha: 0.25))),
              ),
              child: Row(
                children: [
                  _PaperDot(
                    label: 'Dark',
                    color: const Color(0xFF0C1411),
                    selected: _kindlePaper == _KindlePaper.obsidian,
                    onTap: () => setState(() => _kindlePaper = _KindlePaper.obsidian),
                  ),
                  const SizedBox(width: 6),
                  _PaperDot(
                    label: 'Sepia',
                    color: const Color(0xFFF4EAD5),
                    selected: _kindlePaper == _KindlePaper.sepia,
                    onTap: () => setState(() => _kindlePaper = _KindlePaper.sepia),
                  ),
                  const SizedBox(width: 6),
                  _PaperDot(
                    label: 'Ivory',
                    color: const Color(0xFFFAF9F5),
                    selected: _kindlePaper == _KindlePaper.ivory,
                    onTap: () => setState(() => _kindlePaper = _KindlePaper.ivory),
                  ),
                  const Spacer(),
                  IconButton(
                    tooltip: 'Smaller Arabic',
                    visualDensity: VisualDensity.compact,
                    color: _paperFg,
                    icon: const Text('A−', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                    onPressed: () => setState(() => _arabicSize = (_arabicSize - 2).clamp(18, 44)),
                  ),
                  IconButton(
                    tooltip: 'Larger Arabic',
                    visualDensity: VisualDensity.compact,
                    color: _paperFg,
                    icon: const Text('A+', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                    onPressed: () => setState(() => _arabicSize = (_arabicSize + 2).clamp(18, 44)),
                  ),
                  IconButton(
                    tooltip: 'Previous page',
                    visualDensity: VisualDensity.compact,
                    color: _paperFg,
                    icon: const Icon(Icons.chevron_left_rounded),
                    onPressed: safeIdx > 0
                        ? () => _pageCtrl?.previousPage(duration: const Duration(milliseconds: 240), curve: Curves.easeOut)
                        : null,
                  ),
                  IconButton(
                    tooltip: 'Next page',
                    visualDensity: VisualDensity.compact,
                    color: _paperFg,
                    icon: const Icon(Icons.chevron_right_rounded),
                    onPressed: safeIdx < ayahs.length - 1
                        ? () => _pageCtrl?.nextPage(duration: const Duration(milliseconds: 240), curve: Curves.easeOut)
                        : null,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomAudioBar(
    SurahMeta meta,
    List<QuranAyah> ayahs,
    AudioPlaybackState audio,
    AudioController audioCtrl,
  ) {
    return SafeArea(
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
    );
  }

  void _openSettingsSheet() {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Quran Reader Settings', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
              const SizedBox(height: 12),
              const Text('Translation Language', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: SalahColors.champagneGold)),
              const SizedBox(height: 6),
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
              const SizedBox(height: 10),
              if (_kindleMode) ...[
                const Text('Kindle Paper Theme', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: SalahColors.champagneGold)),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  children: [
                    (_KindlePaper.obsidian, 'Obsidian Night'),
                    (_KindlePaper.sepia, 'Warm Sepia'),
                    (_KindlePaper.ivory, 'Pure Ivory'),
                  ]
                      .map((p) => ChoiceChip(
                            label: Text(p.$2),
                            selected: _kindlePaper == p.$1,
                            onSelected: (_) {
                              setState(() => _kindlePaper = p.$1);
                              setModal(() {});
                            },
                          ))
                      .toList(),
                ),
                const SizedBox(height: 8),
              ],
              SwitchListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                value: _showTranslation,
                title: const Text('Show Translation'),
                onChanged: (v) {
                  setState(() => _showTranslation = v);
                  setModal(() {});
                },
              ),
              SwitchListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                value: _showTranslit,
                title: const Text('Show Transliteration'),
                onChanged: (v) {
                  setState(() => _showTranslit = v);
                  setModal(() {});
                },
              ),
              SwitchListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                value: _showTafsir,
                title: const Text('Show Tafsir'),
                onChanged: (v) {
                  setState(() => _showTafsir = v);
                  setModal(() {});
                },
              ),
              if (!_kindleMode)
                SwitchListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  value: _showMulti,
                  title: const Text('Compare All 4 Languages'),
                  onChanged: (v) {
                    setState(() => _showMulti = v);
                    setModal(() {});
                  },
                ),
              Row(
                children: [
                  const SizedBox(width: 96, child: Text('Arabic Size')),
                  Expanded(
                    child: Slider(
                      value: _arabicSize,
                      min: 18,
                      max: 44,
                      onChanged: (v) {
                        setState(() => _arabicSize = v);
                        setModal(() {});
                      },
                    ),
                  ),
                  SizedBox(width: 30, child: Text('${_arabicSize.round()}')),
                ],
              ),
              Row(
                children: [
                  const SizedBox(width: 96, child: Text('Line Spacing')),
                  Expanded(
                    child: Slider(
                      value: _lineHeight,
                      min: 1.5,
                      max: 2.6,
                      divisions: 11,
                      onChanged: (v) {
                        setState(() => _lineHeight = v);
                        setModal(() {});
                      },
                    ),
                  ),
                  SizedBox(width: 30, child: Text(_lineHeight.toStringAsFixed(1))),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ToolbarPill extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool active;
  final VoidCallback onTap;

  const _ToolbarPill({
    required this.label,
    required this.icon,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = active
        ? SalahColors.royalEmerald
        : (isDark ? const Color(0xFF142722) : const Color(0xFFEDEBE3));
    final fg = active ? SalahColors.softGold : (isDark ? Colors.white : SalahColors.deepEmerald);
    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          height: 36,
          padding: const EdgeInsets.symmetric(horizontal: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: active ? SalahColors.champagneGold : SalahColors.champagneGold.withValues(alpha: 0.25),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 15, color: active ? SalahColors.champagneGold : fg.withValues(alpha: 0.85)),
              const SizedBox(width: 4),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    maxLines: 1,
                    style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: fg),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PaperDot extends StatelessWidget {
  final String label;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  const _PaperDot({
    required this.label,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Tooltip(
        message: label,
        child: Container(
          width: 26,
          height: 26,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(
              color: selected ? SalahColors.champagneGold : Colors.grey.withValues(alpha: 0.6),
              width: selected ? 2.5 : 1,
            ),
          ),
          child: selected
              ? Icon(Icons.check, size: 14, color: color.computeLuminance() > 0.5 ? SalahColors.deepEmerald : SalahColors.champagneGold)
              : null,
        ),
      ),
    );
  }
}
