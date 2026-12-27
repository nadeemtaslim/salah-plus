import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/l10n/app_l10n.dart';
import '../../../core/services/content_repository.dart';
import '../../../core/services/settings_provider.dart';
import '../../../core/theme/salah_colors.dart';
import '../../../shared/widgets/luxury_components.dart';
import '../../prayer/prayer_calculator.dart';
import '../../prayer/prayer_providers.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  Timer? _tick;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  String _heroAsset(String nextPrayerKey, bool isRamadan) {
    if (isRamadan) return 'assets/images/bg_ramadan.jpg';
    switch (nextPrayerKey) {
      case 'fajr':
        return 'assets/images/bg_isha.jpg';
      case 'sunrise':
        return 'assets/images/bg_fajr.jpg';
      case 'dhuhr':
        return 'assets/images/bg_sunrise.jpg';
      case 'asr':
        return 'assets/images/bg_dhuhr.jpg';
      case 'maghrib':
        return 'assets/images/bg_asr.jpg';
      case 'isha':
        return 'assets/images/bg_maghrib.jpg';
      default:
        return 'assets/images/bg_fajr.jpg';
    }
  }

  String _countdown(Duration d) {
    final s = d.inSeconds < 0 ? 0 : d.inSeconds;
    final h = (s ~/ 3600).toString().padLeft(2, '0');
    final m = ((s % 3600) ~/ 60).toString().padLeft(2, '0');
    final sec = (s % 60).toString().padLeft(2, '0');
    return '$h:$m:$sec';
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(settingsProvider);
    final l = AppL10n(s.appLanguage);
    final rows = ref.watch(todayResolvedProvider);
    final masjid = ref.watch(selectedMasjidProvider);
    final hijri = PrayerCalculator.toHijri(_now, offsetDays: s.hijriOffsetDays);
    final next = nextPrayerOf(rows, _now);
    final heroImg = _heroAsset(next.row.key, hijri.isRamadan);
    final leaveLead = s.walkMinutesToMasjid + s.prepMinutesToMasjid;
    final leaveAt = next.row.jamaat?.subtract(Duration(minutes: leaveLead));
    final isExpired = masjid != null && masjid.isExpiredAt(_now);

    final quickGrid = [
      (Icons.menu_book_outlined, l.tr('nav_quran'), '/quran'),
      (Icons.auto_stories_outlined, l.tr('hadith'), '/hadith'),
      (Icons.volunteer_activism_outlined, l.tr('dua'), '/dua'),
      (Icons.explore_outlined, l.tr('qibla'), '/qibla'),
      (Icons.radio_button_checked, l.tr('tasbih'), '/tasbih'),
      (Icons.library_books_outlined, l.tr('tafsir'), '/tafsir'),
      (Icons.mosque_outlined, l.tr('my_masjid'), '/masjid'),
      (Icons.calendar_month_outlined, l.tr('calendar'), '/calendar'),
      (Icons.wb_twilight, l.tr('azkar'), '/azkar'),
      (Icons.star_outline_rounded, l.tr('names_99'), '/names99'),
      (Icons.calculate_outlined, l.tr('zakat'), '/zakat'),
      (Icons.live_tv_outlined, l.tr('makkah_live'), '/haramain'),
    ];

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
          children: [
            // Top Greeting Header
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.userName.isEmpty ? l.tr('greeting') : '${l.tr('greeting')}, ${s.userName}',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 21),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          const Icon(Icons.location_on_outlined, size: 14, color: SalahColors.champagneGold),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              '${s.cityName} • ${hijri.format()}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Unified Search',
                  icon: const Icon(Icons.search),
                  onPressed: () => context.push('/search'),
                ),
                IconButton(
                  tooltip: 'Adhan & Health',
                  icon: const Icon(Icons.notifications_active_outlined),
                  onPressed: () => context.push('/adhan'),
                ),
                IconButton(
                  tooltip: 'Settings',
                  icon: const Icon(Icons.settings_outlined),
                  onPressed: () => context.push('/settings/appearance'),
                ),
              ],
            ),

            const SizedBox(height: 14),

            // Luxury Dynamic Prayer Hero Card
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(26),
                color: SalahColors.deepEmerald,
                image: s.showDynamicBackgrounds
                    ? DecorationImage(image: AssetImage(heroImg), fit: BoxFit.cover)
                    : null,
                border: Border.all(color: SalahColors.champagneGold.withValues(alpha: 0.45)),
                boxShadow: [
                  BoxShadow(
                    color: SalahColors.deepEmerald.withValues(alpha: 0.28),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(26),
                  gradient: LinearGradient(
                    colors: [
                      Colors.black.withValues(alpha: 0.58),
                      Colors.black.withValues(alpha: 0.30),
                      Colors.black.withValues(alpha: 0.65),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          l.tr('next_prayer').toUpperCase(),
                          style: const TextStyle(
                            color: SalahColors.champagneGold,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.4,
                          ),
                        ),
                        const Spacer(),
                        SourceBadge(
                          label: masjid != null ? (isExpired ? 'Expired' : masjid.name) : 'Calculated',
                          warning: isExpired,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                next.row.label,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 30,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${l.tr('waqt')}: ${fmtTime(next.row.waqt)}  •  ${l.tr('jamaat')}: ${fmtTime(next.row.jamaat)}',
                                style: const TextStyle(color: SalahColors.softGold, fontSize: 13, fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              _countdown(next.remaining),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                                fontFeatures: [FontFeature.tabularFigures()],
                              ),
                            ),
                            if (leaveAt != null)
                              Text(
                                'Leave ${fmtTime(leaveAt)}',
                                style: const TextStyle(color: Color(0xDDFAF9F5), fontSize: 11),
                              ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: rows.where((r) => !r.isSunrise).map((r) {
                        final active = r.key == next.row.key;
                        return Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                          decoration: BoxDecoration(
                            color: active
                                ? SalahColors.champagneGold.withValues(alpha: 0.28)
                                : Colors.white.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(12),
                            border: active ? Border.all(color: SalahColors.champagneGold) : null,
                          ),
                          child: Column(
                            children: [
                              Text(r.label.substring(0, r.label.length >= 3 ? 3 : r.label.length),
                                  style: TextStyle(color: active ? SalahColors.softGold : Colors.white70, fontSize: 10.5, fontWeight: FontWeight.w700)),
                              const SizedBox(height: 2),
                              Text(fmtHHMM(r.waqt!), style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w700)),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Continue Quran Reading Banner
            InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: () => context.push('/quran/read/${s.lastSurah}?ayah=${s.lastAyah}'),
              child: Card(
                child: ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: SalahColors.royalEmerald.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.menu_book_rounded, color: SalahColors.champagneGold),
                  ),
                  title: Text(l.tr('continue_reading'), style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text('Surah ${s.lastSurah}, Ayah ${s.lastAyah} • Complete Quran Offline'),
                  trailing: const Icon(Icons.chevron_right),
                ),
              ),
            ),

            const SizedBox(height: 18),
            SectionHeader(title: l.tr('quick_access')),
            const SizedBox(height: 10),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 0.9,
              ),
              itemCount: quickGrid.length,
              itemBuilder: (ctx, i) {
                final q = quickGrid[i];
                return InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => context.push(q.$3),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(q.$1, color: SalahColors.champagneGold, size: 22),
                          const SizedBox(height: 6),
                          Text(
                            q.$2,
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),

            const SizedBox(height: 18),
            SectionHeader(title: l.tr('daily_verse'), actionLabel: 'Read', onAction: () => context.push('/quran/read/2?ayah=255')),
            const SizedBox(height: 8),
            FutureBuilder<List<DuaItem>>(
              future: ContentRepository.instance.getQuranicDuas(),
              builder: (ctx, snap) {
                if (!snap.hasData || snap.data!.isEmpty) return const SizedBox.shrink();
                final d = snap.data![_now.day % snap.data!.length];
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(child: Text(d.title, style: const TextStyle(fontWeight: FontWeight.w700))),
                            SourceBadge(label: d.source),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ArabicText(d.ar, size: 21),
                        const SizedBox(height: 6),
                        Text(d.translationFor(s.duaTranslationLang), style: const TextStyle(fontSize: 13.5, height: 1.5)),
                      ],
                    ),
                  ),
                );
              },
            ),

            const SizedBox(height: 14),
            Center(
              child: Text(
                l.tr('free_forever'),
                style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: SalahColors.champagneGold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
