import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import '../../../core/services/content_repository.dart';
import '../../../core/services/local_db.dart';
import '../../../core/services/native_bridge.dart';
import '../../../core/services/settings_provider.dart';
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
  late String _activeEdition;
  late bool _showTranslit;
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
    return {'meta': meta, 'ayahs': ayahs, 'en': en, 'hi': hi, 'ur': ur, 'bn': bn, 'tr': tr};
  }

  Future<void> _saveBookmark(SurahMeta meta, QuranAyah ayah, String trans) async {
    await LocalDb.instance.upsert('bookmarks', {
      'id': 'quran_${meta.number}_${ayah.numberInSurah}',
      'kind': 'quran',
      'ref_id': '${meta.number}:${ayah.numberInSurah}',
      'title': '${meta.englishName} (${meta.number}:${ayah.numberInSurah})',
      'snippet': trans.length > 140 ? '${trans.substring(0, 140)}...' : trans,
      'created_at': DateTime.now().millisecondsSinceEpoch,
    });
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Bookmarked ${meta.englishName} ${meta.number}:${ayah.numberInSurah}')),
      );
    }
  }

  Future<void> _addNote(SurahMeta meta, QuranAyah ayah) async {
    final ctrl = TextEditingController();
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Note • ${meta.number}:${ayah.numberInSurah}'),
        content: TextField(controller: ctrl, maxLines: 4, decoration: const InputDecoration(hintText: 'Write a private reflection...')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Save')),
        ],
      ),
    );
    if (saved == true && ctrl.text.trim().isNotEmpty) {
      await LocalDb.instance.upsert('notes', {
        'id': 'note_q_${meta.number}_${ayah.numberInSurah}',
        'kind': 'quran',
        'ref_id': '${meta.number}:${ayah.numberInSurah}',
        'body': ctrl.text.trim(),
        'updated_at': DateTime.now().millisecondsSinceEpoch,
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Surah ${widget.surahNumber}'),
        actions: [
          IconButton(
            tooltip: 'Play Surah (Alafasy)',
            icon: const Icon(Icons.play_circle_outline),
            onPressed: () async {
              final url =
                  'https://cdn.islamic.network/quran/audio-surah/128/ar.alafasy/${widget.surahNumber}.mp3';
              final ok = await NativeBridge.playAudio(
                url: url,
                title: 'Surah ${widget.surahNumber} • Mishary Alafasy',
                subtitle: 'Islamic Network CDN (streaming)',
              );
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(ok
                        ? 'Streaming Surah ${widget.surahNumber} in background player.'
                        : 'Open on Android device to stream background audio.'),
                  ),
                );
              }
            },
          ),
          IconButton(
            tooltip: 'Display Options',
            icon: const Icon(Icons.tune),
            onPressed: _openSettingsSheet,
          ),
        ],
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _loader,
        builder: (context, snap) {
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

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
            itemCount: ayahs.length + 1,
            itemBuilder: (ctx, idx) {
              if (idx == 0) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    gradient: const LinearGradient(
                      colors: [SalahColors.deepEmerald, SalahColors.royalEmerald],
                    ),
                    border: Border.all(color: SalahColors.champagneGold.withValues(alpha: 0.45)),
                  ),
                  child: Column(
                    children: [
                      ArabicText(meta.nameAr, size: 32, color: SalahColors.champagneGold, textAlign: TextAlign.center),
                      const SizedBox(height: 4),
                      Text(
                        '${meta.englishName} — ${meta.englishNameTranslation}',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${meta.revelationType} • ${meta.numberOfAyahs} Ayahs • Tanzil Uthmani Text (Verbatim)',
                        style: const TextStyle(color: Color(0xCCFAF9F5), fontSize: 12),
                      ),
                      if (meta.number != 1 && meta.number != 9) ...[
                        const SizedBox(height: 12),
                        const ArabicText(
                          'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ',
                          size: 24,
                          color: SalahColors.softGold,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ],
                  ),
                );
              }

              final i = idx - 1;
              final a = ayahs[i];
              final primaryTrans = transMap[_activeEdition]![i];

              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Card(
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
                                color: SalahColors.champagneGold.withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(99),
                              ),
                              child: Text(
                                '${meta.number}:${a.numberInSurah}  •  Juz ${a.juz}  •  Pg ${a.page}',
                                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
                              ),
                            ),
                            if (a.sajda)
                              const Padding(
                                padding: EdgeInsets.only(left: 6),
                                child: Chip(label: Text('Sajdah', style: TextStyle(fontSize: 10)), visualDensity: VisualDensity.compact),
                              ),
                            const Spacer(),
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              icon: const Icon(Icons.bookmark_add_outlined, size: 19),
                              onPressed: () => _saveBookmark(meta, a, primaryTrans),
                            ),
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              icon: const Icon(Icons.edit_note_outlined, size: 19),
                              onPressed: () => _addNote(meta, a),
                            ),
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              icon: const Icon(Icons.share_outlined, size: 19),
                              onPressed: () => Share.share(
                                '${a.arabic}\n\n$primaryTrans\n\n— Holy Quran ${meta.number}:${a.numberInSurah} (${meta.englishName}) via Salah Plus',
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        ArabicText(a.arabic, size: _arabicSize),
                        if (_showTranslit) ...[
                          const SizedBox(height: 8),
                          Text(
                            translit[i],
                            style: TextStyle(
                              fontStyle: FontStyle.italic,
                              fontSize: 13.5,
                              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                            ),
                          ),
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
                                      child: Text(
                                        transMap[code]![i],
                                        style: TextStyle(
                                          fontSize: 14.5,
                                          height: code == 'ur' ? 2.0 : 1.55,
                                          fontFamily: code == 'ur'
                                              ? 'NotoNastaliqUrdu'
                                              : (code == 'bn'
                                                  ? 'NotoSansBengali'
                                                  : (code == 'hi' ? 'NotoSansDevanagari' : 'Inter')),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ))
                        else
                          Directionality(
                            textDirection: _activeEdition == 'ur' ? TextDirection.rtl : TextDirection.ltr,
                            child: Text(
                              primaryTrans,
                              style: TextStyle(
                                fontSize: 15,
                                height: _activeEdition == 'ur' ? 2.05 : 1.6,
                                fontFamily: _activeEdition == 'ur'
                                    ? 'NotoNastaliqUrdu'
                                    : (_activeEdition == 'bn'
                                        ? 'NotoSansBengali'
                                        : (_activeEdition == 'hi' ? 'NotoSansDevanagari' : 'Inter')),
                              ),
                            ),
                          ),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton.icon(
                            icon: const Icon(Icons.copy, size: 14),
                            label: const Text('Copy', style: TextStyle(fontSize: 11)),
                            onPressed: () {
                              Clipboard.setData(ClipboardData(text: '${a.arabic}\n$primaryTrans (${meta.number}:${a.numberInSurah})'));
                              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Copied verse')));
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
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
              const Text('Quran Reader Preferences', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 17)),
              const SizedBox(height: 12),
              const Text('Translation Language'),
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
              SwitchListTile(
                value: _showTranslit,
                title: const Text('English Transliteration'),
                onChanged: (v) {
                  setState(() => _showTranslit = v);
                  setModal(() {});
                },
              ),
              SwitchListTile(
                value: _showMulti,
                title: const Text('Compare All 4 Translations Side-by-Side'),
                onChanged: (v) {
                  setState(() => _showMulti = v);
                  setModal(() {});
                },
              ),
              Row(
                children: [
                  const Text('Arabic Font Size'),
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
