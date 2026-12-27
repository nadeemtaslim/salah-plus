import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/l10n/app_l10n.dart';
import '../../../core/services/settings_provider.dart';
import '../../../core/theme/salah_colors.dart';

class MoreScreen extends ConsumerWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n(ref.watch(settingsProvider).appLanguage);
    final entries = [
      (Icons.search, 'Unified Islamic Search', 'Quran, Hadith, Duas & 99 Names offline', '/search'),
      (Icons.auto_awesome_outlined, 'Ask Salah Plus', 'Source-grounded knowledge assistant', '/ask'),
      (Icons.bookmark_outline, 'Bookmarks & Notes', 'Saved ayahs, hadiths & private notes', '/bookmarks'),
      (Icons.download_outlined, 'Download Manager', 'Offline content packs & verification', '/downloads'),
      (Icons.palette_outlined, 'Appearance & Themes', '7 luxury themes, dynamic bg & accessibility', '/settings/appearance'),
      (Icons.language, 'Languages & Reading', 'EN, HI, AR, UR, BN + transliteration', '/settings/language'),
      (Icons.notifications_active_outlined, 'Adhan & Notification Health', 'Exact alarms, test Adhan & battery tips', '/adhan'),
      (Icons.widgets_outlined, 'Home Screen Widgets', 'Sync Android widget cards', '/settings/widgets'),
      (Icons.privacy_tip_outlined, 'Privacy & Backup', 'Zero trackers, export & wipe data', '/settings/privacy'),
      (Icons.verified_outlined, 'Religious Sources & Licenses', 'Provenance register & SHA-256 hashes', '/settings/sources'),
      (Icons.flag_outlined, 'Report Incorrect Info', 'Help keep schedules & texts accurate', '/settings/about'),
      (Icons.info_outline, 'About Salah Plus', 'Free Forever mission & credits', '/settings/about'),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(l.tr('nav_more'))),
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
              subtitle: const Text('One App for Every Muslim • 100% Free Forever', style: TextStyle(color: Colors.white70, fontSize: 12)),
            ),
          ),
          const SizedBox(height: 12),
          ...entries.map((e) => Padding(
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
