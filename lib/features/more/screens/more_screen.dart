import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/l10n/app_l10n.dart';
import '../../../core/services/settings_provider.dart';
import '../../../core/theme/salah_colors.dart';

class MoreScreen extends ConsumerStatefulWidget {
  const MoreScreen({super.key});

  @override
  ConsumerState<MoreScreen> createState() => _MoreScreenState();
}

class _MoreScreenState extends ConsumerState<MoreScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l = AppL10n(ref.watch(settingsProvider).appLanguage);
    final entries = [
      (Icons.explore, 'Explore Islamic Hub', 'Academy, series, khutbahs & reflections', '/explore'),
      (Icons.history_edu_outlined, 'Islamic Stories (211 Accounts)', 'Prophets, Seerah, Sahabah, Women & Scholars', '/wakiya'),
      (Icons.auto_awesome_outlined, 'Quranic Surah Stories', 'All 114 illustrated story cards', '/surah-stories'),
      (Icons.auto_fix_high_outlined, 'Authentic Wazifa & Sunnah', 'Quranic, Prophetic, Scholarly & Personal', '/wazifa'),
      (Icons.search, 'Unified Islamic Search', 'Quran, Hadith, Duas, Stories & 99 Names', '/search'),
      (Icons.auto_awesome, 'Ask Salah Plus', 'Source-cited Islamic knowledge assistant', '/ask'),
      (Icons.bookmark_outline, 'Quick Bookmarks & Notes', 'Saved ayahs, duas, stories & notes', '/bookmarks'),
      (Icons.play_circle_outline, 'Adhan Visual Experience', '5-scene lock-screen Adhan wallpaper', '/adhan-player'),
      (Icons.notifications_active_outlined, 'Adhan, Silent Mode & Alerts', '8 Adhan voices, DND, Verse/Hadith/Dua alerts', '/adhan'),
      (Icons.palette_outlined, 'Appearance & Themes', '7 luxury themes, dynamic bg & accessibility', '/settings/appearance'),
      (Icons.language, 'Languages & Reading', 'EN, HI, AR, UR, BN + transliteration', '/settings/language'),
      (Icons.widgets_outlined, 'Home Screen Widgets', 'Sync Android widget cards', '/settings/widgets'),
      (Icons.privacy_tip_outlined, 'Privacy & Backup', 'Zero trackers, export & wipe data', '/settings/privacy'),
      (Icons.verified_outlined, 'Religious Sources & Licenses', 'Provenance register & open-source attributions', '/settings/sources'),
      (Icons.info_outline, 'About & Credits', 'By Haji Nadeem Taslim • Check Updates', '/settings/about'),
    ];

    final filtered = _query.isEmpty
        ? entries
        : entries.where((e) =>
            e.$2.toLowerCase().contains(_query) ||
            e.$3.toLowerCase().contains(_query)).toList();

    return Scaffold(
      appBar: AppBar(
        title: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(l.tr('nav_more')),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          Card(
            color: SalahColors.deepEmerald,
            child: ListTile(
              contentPadding: const EdgeInsets.all(14),
              leading: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset('assets/images/app_icon.png', width: 48, height: 48),
              ),
              title: const Text('SALAH PLUS', style: TextStyle(color: SalahColors.champagneGold, fontWeight: FontWeight.w800, letterSpacing: 1.5)),
              subtitle: const Text('By Haji Nadeem Taslim • One App for Every Muslim', style: TextStyle(color: Colors.white70, fontSize: 12)),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              hintText: 'Search settings, tools & modules...',
            ),
          ),
          const SizedBox(height: 12),
          ...filtered.map((e) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Card(
                  child: ListTile(
                    leading: Icon(e.$1, color: SalahColors.champagneGold),
                    title: Text(e.$2, style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text(e.$3, style: Theme.of(context).textTheme.bodySmall),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.push(e.$4),
                  ),
                ),
              )),
        ],
      ),
    );
  }
}
