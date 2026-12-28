import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/services/share_helper.dart';
import '../../../core/theme/salah_colors.dart';
import '../../../shared/widgets/luxury_components.dart';

/// Authentic Daily Wazifa & Spiritual Practice Module with transparent 5-tier classification:
/// 1. Quranic  2. Prophetic  3. Scholarly  4. Traditional  5. Personal
/// Zero fabricated religious benefits or guaranteed worldly outcome claims.
class WazifaScreen extends StatefulWidget {
  const WazifaScreen({super.key});

  @override
  State<WazifaScreen> createState() => _WazifaScreenState();
}

class _WazifaScreenState extends State<WazifaScreen> {
  final Set<String> _fridayDone = {};
  final Map<String, int> _counts = {};
  List<Map<String, dynamic>> _personal = [];
  String _tierFilter = 'All';

  static const _tiers = ['All', 'Quranic', 'Prophetic', 'Scholarly', 'Personal'];

  static const _wazifas = [
    ('istighfar', 'Quranic', 'Istighfar for Relief & Mercy', 'أَسْتَغْفِرُ ٱللَّهَ ٱلْعَظِيمَ وَأَتُوبُ إِلَيْهِ', 'Astaghfirullaha al-Azim wa atubu ilayh', 100, 'Quran 71:10–12 • General forgiveness brings mercy and ease.'),
    ('ayatul_kursi', 'Quranic', 'Ayatul Kursi (Verse of the Throne)', 'ٱللَّهُ لَا إِلَٰهَ إِلَّا هُوَ ٱلْحَيُّ ٱلْقَيُّومُ ۚ لَا تَأْخُذُهُۥ سِنَةٌ وَلَا نَوْمٌ', 'Allahu la ilaha illa Huwal-Hayyul-Qayyum...', 1, 'Quran 2:255 • Sahih al-Bukhari 2311 — recite after every Farz prayer & before sleep.'),
    ('baqarah_last2', 'Quranic', 'Last Two Ayahs of Al-Baqarah', 'آمَنَ ٱلرَّسُولُ بِمَا أُنزِلَ إِلَيْهِ مِن رَّبِّهِ وَٱلْمُؤْمِنُونَ', 'Amanar-Rasulu bima unzila ilayhi mir-Rabbihi wal-mu\'minun...', 1, 'Quran 2:285–286 • Sahih al-Bukhari 5009 — suffices the believer at night.'),
    ('quls_3', 'Prophetic', 'Three Quls (Al-Ikhlas, Al-Falaq, An-Nas)', 'قُلْ هُوَ ٱللَّهُ أَحَدٌ • قُلْ أَعُوذُ بِرَبِّ ٱلْفَلَقِ • قُلْ أَعُوذُ بِرَبِّ ٱلنَّاسِ', 'Surah 112, 113 & 114', 3, 'Sunan Abi Dawud 5082 — morning & evening protection (3× each).'),
    ('dua_yunus', 'Quranic', 'Dua Yunus (In Hardship & Distress)', 'لَا إِلَٰهَ إِلَّا أَنتَ سُبْحَانَكَ إِنِّي كُنتُ مِنَ ٱلظَّالِمِينَ', 'La ilaha illa Anta, Subhanaka inni kuntu minaz-zalimin', 40, 'Quran 21:87 • Jami at-Tirmidhi 3505 (count is optional personal routine).'),
    ('hasbunallah', 'Quranic', 'Hasbunallahu wa Ni\'mal-Wakeel', 'حَسْبُنَا ٱللَّهُ وَنِعْمَ ٱلْوَكِيلُ', 'Hasbunallahu wa ni\'mal-Wakeel', 7, 'Quran 3:173 • Sahih al-Bukhari 4563 — reliance fully on Allah.'),
    ('hasbiyallah', 'Quranic', 'Hasbiyallahu La Ilaha Illa Huwa', 'حَسْبِيَ ٱللَّهُ لَا إِلَٰهَ إِلَّا هُوَ ۖ عَلَيْهِ تَوَكَّلْتُ', 'Hasbiyallahu la ilaha illa Huwa, alayhi tawakkaltu...', 7, 'Quran 9:129 • Sunan Abi Dawud 5081 — morning & evening (7×).'),
    ('salawat', 'Prophetic', 'Durood / Salawat on Prophet ﷺ', 'ٱللَّٰهُمَّ صَلِّ عَلَىٰ مُحَمَّدٍ وَعَلَىٰ آلِ مُحَمَّدٍ', 'Allahumma salli ala Muhammad wa ala aali Muhammad', 100, 'Sahih Muslim 408 — one blessing sent brings ten in return.'),
    ('tasbih_fatimi', 'Prophetic', 'SubhanAllah (Post-Salah)', 'سُبْحَانَ ٱللَّهِ', 'SubhanAllah', 33, 'Sahih al-Bukhari 843 — part of Tasbih Fatimi.'),
    ('tahmid', 'Prophetic', 'Alhamdulillah (Post-Salah)', 'ٱلْحَمْدُ لِلَّهِ', 'Alhamdulillah', 33, 'Sahih Muslim 223 — fills the scale of good deeds.'),
    ('takbir', 'Prophetic', 'Allahu Akbar (Post-Salah)', 'ٱللَّٰهُ أَكْبَرُ', 'Allahu Akbar', 34, 'Sahih al-Bukhari 843 — completes the 100 post-Salah remembrance.'),
    ('tawheed', 'Prophetic', 'SubhanAllahi wa bihamdihi', 'سُبْحَانَ ٱللَّهِ وَبِحَمْدِهِ، سُبْحَانَ ٱللَّهِ ٱلْعَظِيمِ', 'SubhanAllahi wa bihamdihi, SubhanAllahi al-Azim', 100, 'Sahih al-Bukhari 6406 — light on tongue, heavy on the scale.'),
    ('hawqala', 'Prophetic', 'La hawla wa la quwwata illa billah', 'لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِٱللَّهِ', 'La hawla wa la quwwata illa billah', 33, 'Sahih al-Bukhari 4205 — a treasure from the treasures of Paradise.'),
    ('istikhara_note', 'Prophetic', 'Salat al-Istikhara (Guidance Prayer)', 'ٱللَّٰهُمَّ إِنِّي أَسْتَخِيرُكَ بِعِلْمِكَ وَأَسْتَقْدِرُكَ بِقُدْرَتِكَ', '2 Rak\'ah Nafl + Dua al-Istikhara', 1, 'Sahih al-Bukhari 1166 — full Dua available inside the Dua Library.'),
    ('tahajjud_note', 'Scholarly', 'Tahajjud Night Prayer Routine', 'رَبِّ ٱغْفِرْ لِي وَتُبْ عَلَيَّ إِنَّكَ أَنْتَ ٱلتَّوَّابُ ٱلرَّحِيمُ', '2–8 Rak\'ah in the Last Third of the Night', 2, 'Recommended voluntary worship after Isha/sleep (Sahih al-Bukhari 1145).'),
    ('salatul_hajat', 'Scholarly', 'Salat al-Hajat (Prayer of Need)', 'سُبْحَانَ ٱللَّهِ وَٱلْحَمْدُ لِلَّهِ وَلَا إِلَٰهَ إِلَّا ٱللَّهُ', '2 Rak\'ah Nafl + Praise, Salawat & personal Dua', 1, 'Taught by scholars across schools; chain debated — seek Allah sincerely without fixed outcome claims.'),
  ];

  static const _fridaySunnah = [
    'Perform Ghusl (ritual bath)',
    'Use Miswak & wear clean clothes / perfume (for men)',
    'Read Surah Al-Kahf (Chapter 18)',
    'Send abundant Salawat / Durood on Prophet ﷺ',
    'Go early to Jummah prayer',
    'Make heartfelt Dua during the last hour before Maghrib',
  ];

  @override
  void initState() {
    super.initState();
    _loadPersonal();
  }

  Future<void> _loadPersonal() async {
    final sp = await SharedPreferences.getInstance();
    final raw = sp.getStringList('personal_wazifas') ?? const [];
    final list = <Map<String, dynamic>>[];
    for (final item in raw) {
      final parts = item.split('||');
      if (parts.length >= 3) {
        list.add({
          'id': parts[0],
          'title': parts[1],
          'target': int.tryParse(parts[2]) ?? 33,
          'note': parts.length > 3 ? parts[3] : 'Personal routine',
        });
      }
    }
    if (mounted) setState(() => _personal = list);
  }

  Future<void> _addPersonalWazifa() async {
    final titleCtrl = TextEditingController();
    final targetCtrl = TextEditingController(text: '33');
    final noteCtrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('New Personal Routine'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Dhikr / Routine Name')),
            const SizedBox(height: 8),
            TextField(controller: targetCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Daily Count Target')),
            const SizedBox(height: 8),
            TextField(controller: noteCtrl, decoration: const InputDecoration(labelText: 'Personal Note (Optional)')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Save')),
        ],
      ),
    );
    if (ok == true && titleCtrl.text.trim().isNotEmpty) {
      final id = 'p_${DateTime.now().millisecondsSinceEpoch}';
      final target = int.tryParse(targetCtrl.text.trim()) ?? 33;
      final note = noteCtrl.text.trim().isEmpty ? 'Personal private routine' : noteCtrl.text.trim();
      final sp = await SharedPreferences.getInstance();
      final raw = List<String>.from(sp.getStringList('personal_wazifas') ?? const []);
      raw.add('$id||${titleCtrl.text.trim()}||$target||$note');
      await sp.setStringList('personal_wazifas', raw);
      await _loadPersonal();
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = _tierFilter == 'Personal'
        ? const []
        : (_tierFilter == 'All' ? _wazifas : _wazifas.where((w) => w.$2 == _tierFilter).toList());
    final showPersonal = _tierFilter == 'All' || _tierFilter == 'Personal';

    return Scaffold(
      appBar: AppBar(
        title: const FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text('Authentic Wazifa & Sunnah')),
        actions: [
          IconButton(
            tooltip: 'Add Personal Routine',
            icon: const Icon(Icons.add_circle_outline, color: SalahColors.champagneGold),
            onPressed: _addPersonalWazifa,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: SalahColors.champagneGold.withValues(alpha: 0.14),
            child: const Padding(
              padding: EdgeInsets.all(12),
              child: Text(
                'Every entry clearly labels its source tier: Quranic, Prophetic, Scholarly, or Personal. Zero fabricated rituals or guaranteed worldly outcome claims.',
                style: TextStyle(fontSize: 12.5, height: 1.45),
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: _tiers
                  .map((t) => Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ChoiceChip(
                          label: Text(t, style: const TextStyle(fontSize: 11.5)),
                          selected: _tierFilter == t,
                          onSelected: (_) => setState(() => _tierFilter = t),
                        ),
                      ))
                  .toList(),
            ),
          ),
          const SizedBox(height: 12),
          const SectionHeader(title: 'Friday (Jummah) Checklist'),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: _fridaySunnah
                  .map((item) => CheckboxListTile(
                        dense: true,
                        activeColor: SalahColors.royalEmerald,
                        value: _fridayDone.contains(item),
                        title: Text(item, style: const TextStyle(fontSize: 13.5)),
                        onChanged: (v) => setState(() => v == true ? _fridayDone.add(item) : _fridayDone.remove(item)),
                      ))
                  .toList(),
            ),
          ),
          if (showPersonal && _personal.isNotEmpty) ...[
            const SizedBox(height: 16),
            const SectionHeader(title: 'My Personal Routines (Private)'),
            const SizedBox(height: 8),
            ..._personal.map((p) {
              final id = p['id'].toString();
              final target = p['target'] as int;
              final cur = _counts[id] ?? 0;
              final done = cur >= target;
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(child: Text(p['title'].toString(), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15))),
                            const SourceBadge(label: 'Personal'),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(p['note'].toString(), style: Theme.of(context).textTheme.bodySmall),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            ElevatedButton.icon(
                              onPressed: () {
                                HapticFeedback.lightImpact();
                                setState(() => _counts[id] = done ? 0 : cur + 1);
                              },
                              icon: Icon(done ? Icons.check_circle : Icons.touch_app_outlined, size: 18),
                              label: Text(done ? 'Done ($cur/$target)' : '$cur / $target'),
                            ),
                            const Spacer(),
                            TextButton(onPressed: () => setState(() => _counts[id] = 0), child: const Text('Reset')),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ],
          if (items.isNotEmpty) ...[
            const SizedBox(height: 16),
            SectionHeader(title: 'Sourced Daily Wazifa (${items.length})'),
            const SizedBox(height: 8),
            ...items.map((w) {
              final cur = _counts[w.$1] ?? 0;
              final done = cur >= w.$6;
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(child: Text(w.$3, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15))),
                            SourceBadge(label: w.$2),
                          ],
                        ),
                        const SizedBox(height: 6),
                        ArabicText(w.$4, size: 22),
                        Text(w.$5, style: const TextStyle(fontStyle: FontStyle.italic, fontSize: 12.5)),
                        const SizedBox(height: 4),
                        Text(w.$7, style: Theme.of(context).textTheme.bodySmall),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            ElevatedButton.icon(
                              onPressed: () {
                                HapticFeedback.lightImpact();
                                setState(() => _counts[w.$1] = done ? 0 : cur + 1);
                              },
                              icon: Icon(done ? Icons.check_circle : Icons.touch_app_outlined, size: 18),
                              label: Text(done ? 'Done ($cur/${w.$6})' : '$cur / ${w.$6}'),
                            ),
                            const Spacer(),
                            TextButton(onPressed: () => setState(() => _counts[w.$1] = 0), child: const Text('Reset')),
                            IconButton(
                              tooltip: 'Share Wazifa',
                              visualDensity: VisualDensity.compact,
                              icon: const Icon(Icons.share_outlined, size: 19, color: SalahColors.champagneGold),
                              onPressed: () => ShareHelper.shareText(
                                title: '${w.$3} (${w.$6}×)',
                                arabic: w.$4,
                                transliteration: w.$5,
                                body: w.$7,
                                source: '${w.$2} • ${w.$7}',
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ],
        ],
      ),
    );
  }
}
