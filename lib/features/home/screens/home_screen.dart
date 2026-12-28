import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/l10n/app_l10n.dart';
import '../../../core/services/audio_controller.dart';
import '../../../core/services/content_repository.dart';
import '../../../core/services/local_db.dart';
import '../../../core/services/native_bridge.dart';
import '../../../core/services/settings_provider.dart';
import '../../../core/services/share_helper.dart';
import '../../../core/services/update_checker.dart';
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
  UpdateInfo? _update;

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
    Future.microtask(() async {
      // Auto-sync alarms & daily hadith notifications on home launch
      final s = ref.read(settingsProvider);
      final rows = ref.read(todayResolvedProvider);
      final hijri = PrayerCalculator.toHijri(DateTime.now(), offsetDays: s.hijriOffsetDays);
      await syncAlarmsAndWidgets(rows: rows, settings: s, hijri: hijri);
      // Check Haji Nadeem Taslim's main GitHub repo for updates
      final info = await AppUpdateService.checkForUpdates(
        owner: s.updateRepoOwner,
        repo: s.updateRepoName,
      );
      if (mounted && info != null && info.hasUpdate) {
        setState(() => _update = info);
      }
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
    final calc = ref.watch(todayCalculatedProvider);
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
      (Icons.star_outline_rounded, '99 Names', '/names99'),
      (Icons.school_outlined, 'Courses', '/learn-languages'),
      (Icons.mosque_outlined, l.tr('my_masjid'), '/masjid'),
      (Icons.bookmark_rounded, 'Bookmarks', '/bookmarks'),
      (Icons.notifications_active_outlined, 'Alerts', '/adhan'),
      (Icons.check_circle_outline, 'Track', '/tracker'),
      (Icons.explore, 'Explore', '/explore'),
    ];

    // Listen for live lock-screen Adhan alarm launches while app is open
    ref.listen(audioControllerProvider, (prev, next) {
      final p = next.pendingAdhanRoute;
      if (p != null) {
        ref.read(audioControllerProvider.notifier).clearPendingAdhanRoute();
        final q = '?id=${Uri.encodeComponent(p.adhanId)}&title=${Uri.encodeComponent(p.title)}';
        context.push('${p.route}$q');
      }
    });

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
          children: [
            // Clean Spacious Header: ONLY 2 crisp icons so SALAH PLUS fits 100% on ONE row!
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'SALAH PLUS',
                          maxLines: 1,
                          style: TextStyle(
                            color: Theme.of(context).brightness == Brightness.dark
                                ? SalahColors.champagneGold
                                : SalahColors.deepEmerald,
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 2.0,
                          ),
                        ),
                      ),
                      const SizedBox(height: 1),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: const Text(
                          'By Haji Nadeem Taslim',
                          maxLines: 1,
                          style: TextStyle(
                            color: SalahColors.champagneGold,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Search',
                  icon: const Icon(Icons.search_rounded),
                  onPressed: () => context.push('/search'),
                ),
                IconButton(
                  tooltip: 'Settings',
                  icon: const Icon(Icons.tune_rounded),
                  onPressed: () => context.push('/settings/appearance'),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              s.userName.isEmpty ? l.tr('greeting') : '${l.tr('greeting')}, ${s.userName}',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 22, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 5),
            Wrap(
              spacing: 10,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.location_on_outlined, size: 14, color: SalahColors.champagneGold),
                    const SizedBox(width: 3),
                    Text(
                      '${s.cityName}, ${s.stateName}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
                InkWell(
                  borderRadius: BorderRadius.circular(99),
                  onTap: () => context.push('/calendar'),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                    decoration: BoxDecoration(
                      color: SalahColors.champagneGold.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(99),
                      border: Border.all(color: SalahColors.champagneGold.withValues(alpha: 0.5)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.calendar_month_outlined, size: 12, color: SalahColors.champagneGold),
                        const SizedBox(width: 4),
                        Text(
                          hijri.format(),
                          style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            if (_update != null) ...[
              const SizedBox(height: 10),
              Consumer(
                builder: (ctx, r, _) {
                  final au = r.watch(audioControllerProvider);
                  final downloading = au.updateStatus == 'downloading';
                  return Card(
                    color: SalahColors.champagneGold.withValues(alpha: 0.18),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: const BorderSide(color: SalahColors.champagneGold),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ListTile(
                          leading: const Icon(Icons.system_update, color: SalahColors.deepEmerald),
                          title: Text(_update!.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                          subtitle: Text(
                            downloading
                                ? 'Downloading APK inside app... ${au.updateProgress}%'
                                : 'Version ${_update!.latestVersion} available',
                          ),
                          trailing: ElevatedButton(
                            onPressed: downloading
                                ? null
                                : () async {
                                    if (_update!.hasDirectApk) {
                                      await NativeBridge.downloadAndInstallApk(
                                        url: _update!.apkUrl,
                                        fileName: 'SalahPlus-v${_update!.latestVersion}.apk',
                                      );
                                    } else {
                                      await launchUrl(
                                        Uri.parse(_update!.downloadUrl),
                                        mode: LaunchMode.externalApplication,
                                      );
                                    }
                                  },
                            child: Text(downloading ? '${au.updateProgress}%' : 'Install'),
                          ),
                        ),
                        if (downloading)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                            child: LinearProgressIndicator(
                              value: au.updateProgress / 100.0,
                              color: SalahColors.royalEmerald,
                            ),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ],

            const SizedBox(height: 14),

            // Award-Winning Luxury Dynamic Prayer Hero Card WITH TAHAJJUD!
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(28),
                color: SalahColors.deepEmerald,
                image: s.showDynamicBackgrounds
                    ? DecorationImage(image: AssetImage(heroImg), fit: BoxFit.cover)
                    : null,
                border: Border.all(color: SalahColors.champagneGold.withValues(alpha: 0.55), width: 1.2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.30),
                    blurRadius: 24,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(28),
                  gradient: LinearGradient(
                    colors: [
                      Colors.black.withValues(alpha: 0.62),
                      Colors.black.withValues(alpha: 0.34),
                      Colors.black.withValues(alpha: 0.72),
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
                            letterSpacing: 1.6,
                          ),
                        ),
                        const Spacer(),
                        if (masjid != null)
                          SourceBadge(
                            label: isExpired ? 'Schedule Expired' : masjid.name,
                            warning: isExpired,
                            onDark: true,
                          )
                        else
                          SourceBadge(
                            label: s.asrSchool == 'hanafi' ? 'Hanafi' : 'Standard',
                            onDark: true,
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                next.row.label,
                                style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w900, letterSpacing: -0.4),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                next.row.jamaat != null
                                    ? '${l.tr('waqt')}: ${fmtTime(next.row.waqt)}  •  ${l.tr('jamaat')}: ${fmtTime(next.row.jamaat)}'
                                    : '${l.tr('waqt')}: ${fmtTime(next.row.waqt)}',
                                style: const TextStyle(color: SalahColors.softGold, fontSize: 13, fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                _countdown(next.remaining),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 26,
                                  fontWeight: FontWeight.w800,
                                  fontFeatures: [FontFeature.tabularFigures()],
                                ),
                              ),
                            ),
                            if (leaveAt != null)
                              Text('Leave ${fmtTime(leaveAt)}', style: const TextStyle(color: Color(0xDDFAF9F5), fontSize: 11)),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Balanced 2×3 Grid Including TAHAJJUD!
                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 3,
                      mainAxisSpacing: 8,
                      crossAxisSpacing: 8,
                      childAspectRatio: 2.05,
                      children: [
                        ...rows.where((r) => !r.isSunrise).map((r) {
                          final active = r.key == next.row.key;
                          return Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                            decoration: BoxDecoration(
                              color: active
                                  ? SalahColors.champagneGold.withValues(alpha: 0.28)
                                  : Colors.white.withValues(alpha: 0.10),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: active ? SalahColors.champagneGold : Colors.white.withValues(alpha: 0.16),
                                width: active ? 1.4 : 0.8,
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  r.label,
                                  maxLines: 1,
                                  style: TextStyle(
                                    color: active ? SalahColors.softGold : Colors.white70,
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 1),
                                Text(
                                  fmtHHMM(r.waqt!),
                                  style: const TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.w800),
                                ),
                              ],
                            ),
                          );
                        }),
                        // 6th Tile: TAHAJJUD (Last Third of the Night!)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                          decoration: BoxDecoration(
                            color: const Color(0xFF0A3A30).withValues(alpha: 0.72),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: SalahColors.champagneGold.withValues(alpha: 0.45), width: 1),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text(
                                'Tahajjud',
                                maxLines: 1,
                                style: TextStyle(color: SalahColors.champagneGold, fontSize: 10.5, fontWeight: FontWeight.w700),
                              ),
                              const SizedBox(height: 1),
                              Text(
                                fmtHHMM(calc.lastThird),
                                style: const TextStyle(color: SalahColors.softGold, fontSize: 12.5, fontWeight: FontWeight.w800),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 14),

            // Luxury Continue Quran Reading + Kindle Book Mode Card
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(22),
                side: BorderSide(color: SalahColors.champagneGold.withValues(alpha: 0.42)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: SalahColors.champagneGold.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(Icons.menu_book_rounded, color: SalahColors.champagneGold, size: 22),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(l.tr('continue_reading'), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                              FutureBuilder<String>(
                                future: ContentRepository.instance.getSurahName(s.lastSurah),
                                builder: (_, sn) => Text(
                                  sn.hasData
                                      ? '${sn.data} (${s.lastSurah}) • Ayah ${s.lastAyah}'
                                      : 'Ayah ${s.lastAyah}',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () => context.push('/quran/read/${s.lastSurah}?ayah=${s.lastAyah}'),
                            icon: const Icon(Icons.auto_stories_rounded, size: 18),
                            label: const Text('Read Surah'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: SalahColors.champagneGold),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                            ),
                            onPressed: () => context.push('/quran/read/${s.lastSurah}?ayah=${s.lastAyah}&kindle=1'),
                            icon: const Icon(Icons.import_contacts_rounded, size: 18, color: SalahColors.champagneGold),
                            label: const Text('Kindle Mode'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),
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

            const SizedBox(height: 16),
            // Daily Motivational Hadith Card with Read Full Hadith deep link!
            SectionHeader(title: l.tr('daily_hadith'), actionLabel: 'All Hadith', onAction: () => context.push('/hadith')),
            const SizedBox(height: 8),
            FutureBuilder<List<HadithEntry>>(
              future: ContentRepository.instance.getHadiths('nawawi'),
              builder: (ctx, snap) {
                if (snap.hasError) {
                  return Card(child: Padding(padding: const EdgeInsets.all(14), child: Text('Error loading Hadith: ${snap.error}')));
                }
                if (!snap.hasData || snap.data!.isEmpty) return const SizedBox.shrink();
                final h = snap.data![_now.day % snap.data!.length];
                final text = h.textFor(s.hadithTranslationLang);
                final isLong = text.length > 260;
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(child: Text('40 Hadith an-Nawawi #${h.num}', style: const TextStyle(fontWeight: FontWeight.w800))),
                            const SourceBadge(label: 'Sahih / Nawawi'),
                            IconButton(
                              tooltip: 'Share full Hadith',
                              visualDensity: VisualDensity.compact,
                              icon: const Icon(Icons.share_outlined, size: 19, color: SalahColors.champagneGold),
                              onPressed: () => ShareHelper.shareText(
                                title: 'Hadith of the Day — 40 Hadith an-Nawawi #${h.num}',
                                arabic: h.ar,
                                body: text,
                                source: '40 Hadith an-Nawawi #${h.num}',
                              ),
                            ),
                          ],
                        ),
                        if (h.ar?.isNotEmpty == true) ...[
                          const SizedBox(height: 8),
                          ArabicText(h.ar!.length > 160 ? '${h.ar!.substring(0, 160)}…' : h.ar!, size: 19, height: 1.9),
                        ],
                        const SizedBox(height: 8),
                        Text(
                          text,
                          maxLines: isLong ? 5 : null,
                          overflow: isLong ? TextOverflow.ellipsis : TextOverflow.visible,
                          style: const TextStyle(fontSize: 13.5, height: 1.55),
                        ),
                        const SizedBox(height: 10),
                        Align(
                          alignment: Alignment.centerRight,
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: SalahColors.champagneGold),
                              visualDensity: VisualDensity.compact,
                            ),
                            onPressed: () => context.push('/hadith?collection=nawawi&num=${Uri.encodeComponent(h.num)}'),
                            icon: const Icon(Icons.auto_stories_outlined, size: 16, color: SalahColors.champagneGold),
                            label: const Text('Read Full Hadith', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700)),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),

            const SizedBox(height: 14),
            SectionHeader(title: l.tr('daily_verse'), actionLabel: 'Tafsir', onAction: () => context.push('/tafsir')),
            const SizedBox(height: 8),
            FutureBuilder<List<DuaItem>>(
              future: ContentRepository.instance.getQuranicDuas(),
              builder: (ctx, snap) {
                if (snap.hasError) {
                  return Card(child: Padding(padding: const EdgeInsets.all(14), child: Text('Error loading Verse: ${snap.error}')));
                }
                if (!snap.hasData || snap.data!.isEmpty) return const SizedBox.shrink();
                final quranOnly = snap.data!.where((e) => e.surah > 0 && e.ayah > 0).toList();
                final pool = quranOnly.isNotEmpty ? quranOnly : snap.data!;
                final d = pool[_now.day % pool.length];
                final text = d.translationFor(s.duaTranslationLang);
                final targetSurah = d.surah > 0 ? d.surah : 2;
                final targetAyah = d.ayah > 0 ? d.ayah : 255;
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: FutureBuilder<String>(
                                future: ContentRepository.instance.getSurahName(targetSurah),
                                builder: (_, sn) => Text(
                                  sn.hasData
                                      ? '${sn.data} ($targetSurah:$targetAyah)'
                                      : d.title,
                                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5),
                                ),
                              ),
                            ),
                            SourceBadge(label: d.type),
                          ],
                        ),
                        const SizedBox(height: 10),
                        ArabicText(d.ar, size: 22, height: 2.05, textAlign: TextAlign.center),
                        if (s.showTransliteration && d.tr.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(
                            d.tr,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontStyle: FontStyle.italic,
                              fontSize: 12.5,
                              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.72),
                            ),
                          ),
                        ],
                        const SizedBox(height: 8),
                        Text(text, textAlign: TextAlign.center, style: const TextStyle(fontSize: 13.8, height: 1.55)),
                        const SizedBox(height: 10),
                        const Divider(height: 1),
                        const SizedBox(height: 4),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            IconButton(
                              tooltip: 'Pronounce Arabic',
                              icon: const Icon(Icons.volume_up_outlined, size: 20, color: SalahColors.champagneGold),
                              onPressed: () => NativeBridge.speakText(text: d.ar, lang: 'ar'),
                            ),
                            IconButton(
                              tooltip: 'Bookmark',
                              icon: const Icon(Icons.bookmark_add_outlined, size: 20),
                              onPressed: () async {
                                await LocalDb.instance.upsert('bookmarks', {
                                  'id': 'daily_${d.id}',
                                  'kind': 'quran',
                                  'ref_id': '$targetSurah:$targetAyah',
                                  'title': d.title,
                                  'snippet': text,
                                  'created_at': DateTime.now().millisecondsSinceEpoch,
                                });
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text('Bookmarked $targetSurah:$targetAyah')),
                                  );
                                }
                              },
                            ),
                            IconButton(
                              tooltip: 'Share',
                              icon: const Icon(Icons.share_outlined, size: 20, color: SalahColors.champagneGold),
                              onPressed: () => ShareHelper.shareText(
                                title: d.title,
                                arabic: d.ar,
                                transliteration: d.tr,
                                body: text,
                                source: d.source,
                              ),
                            ),
                            TextButton.icon(
                              onPressed: () => context.push('/tafsir?surah=$targetSurah&ayah=$targetAyah'),
                              icon: const Icon(Icons.menu_book_outlined, size: 16),
                              label: const Text('Read Tafsir', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),

            const SizedBox(height: 16),
            const Center(
              child: Text(
                'SALAH PLUS — Created by Haji Nadeem Taslim',
                style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: SalahColors.champagneGold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
