import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import '../../../core/l10n/app_l10n.dart';
import '../../../core/services/audio_controller.dart';
import '../../../core/services/local_db.dart';
import '../../../core/services/native_bridge.dart';
import '../../../core/services/settings_provider.dart';
import '../../../core/services/update_checker.dart';
import '../../../core/theme/salah_colors.dart';
import '../../../core/theme/salah_theme.dart';
import '../../../shared/widgets/luxury_components.dart';
import '../../prayer/prayer_calculator.dart';
import '../../prayer/prayer_providers.dart';

class AppearanceSettingsScreen extends ConsumerWidget {
  const AppearanceSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsProvider);
    return Scaffold(
      appBar: AppBar(title: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: const Text('Appearance & Accessibility'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SectionHeader(title: 'Luxury Themes'),
          const SizedBox(height: 8),
          ...AppThemePreset.values.map((t) => Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: RadioListTile<AppThemePreset>(
                  value: t,
                  groupValue: s.themePreset,
                  activeColor: SalahColors.champagneGold,
                  title: Text(t.label(s.appLanguage), style: const TextStyle(fontWeight: FontWeight.w600)),
                  onChanged: (v) {
                    if (v != null) ref.read(settingsProvider.notifier).update((c) => c.copyWith(themePreset: v));
                  },
                ),
              )),
          const SizedBox(height: 12),
          SwitchListTile(
            value: s.showDynamicBackgrounds,
            title: const Text('Dynamic Prayer-Time Backgrounds'),
            onChanged: (v) => ref.read(settingsProvider.notifier).update((c) => c.copyWith(showDynamicBackgrounds: v)),
          ),
          SwitchListTile(
            value: s.enableAnimations,
            title: const Text('Smooth Animations'),
            onChanged: (v) => ref.read(settingsProvider.notifier).update((c) => c.copyWith(enableAnimations: v)),
          ),
          SwitchListTile(
            value: s.seniorLargeText,
            title: const Text('Senior Citizen / Large Text Mode'),
            onChanged: (v) => ref.read(settingsProvider.notifier).update((c) => c.copyWith(seniorLargeText: v)),
          ),
        ],
      ),
    );
  }
}

class LanguageSettingsScreen extends ConsumerWidget {
  const LanguageSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsProvider);
    return Scaffold(
      appBar: AppBar(title: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: const Text('Languages & Reading Options'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Card(
            child: Padding(
              padding: EdgeInsets.all(12),
              child: Text('Interface supports strictly 5 official languages: English, Hindi, Arabic (RTL), Urdu (RTL), and Bengali.'),
            ),
          ),
          const SizedBox(height: 12),
          SectionHeader(title: 'App Interface Language'),
          const SizedBox(height: 8),
          ...AppLanguage.supported.map((lang) => RadioListTile<String>(
                value: lang.code,
                groupValue: s.appLanguage,
                activeColor: SalahColors.champagneGold,
                title: Text('${lang.nativeName} — ${lang.englishName}'),
                onChanged: (v) {
                  if (v != null) ref.read(settingsProvider.notifier).update((c) => c.copyWith(appLanguage: v));
                },
              )),
          const Divider(height: 24),
          SectionHeader(title: 'Independent Translation Preferences'),
          const SizedBox(height: 8),
          _langDropdown('Quran Translation', s.quranTranslationLang,
              (v) => ref.read(settingsProvider.notifier).update((c) => c.copyWith(quranTranslationLang: v))),
          _langDropdown('Hadith Translation', s.hadithTranslationLang,
              (v) => ref.read(settingsProvider.notifier).update((c) => c.copyWith(hadithTranslationLang: v))),
          _langDropdown('Dua Translation', s.duaTranslationLang,
              (v) => ref.read(settingsProvider.notifier).update((c) => c.copyWith(duaTranslationLang: v))),
          SwitchListTile(
            value: s.showTransliteration,
            title: const Text('Show English Transliteration'),
            onChanged: (v) => ref.read(settingsProvider.notifier).update((c) => c.copyWith(showTransliteration: v)),
          ),
          SwitchListTile(
            value: s.showMultiTranslation,
            title: const Text('Compare Multiple Translations Simultaneously'),
            onChanged: (v) => ref.read(settingsProvider.notifier).update((c) => c.copyWith(showMultiTranslation: v)),
          ),
        ],
      ),
    );
  }

  Widget _langDropdown(String label, String val, ValueChanged<String> onChanged) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: DropdownButtonFormField<String>(
          value: val,
          decoration: InputDecoration(labelText: label),
          items: AppLanguage.supported
              .where((l) => l.code != 'ar')
              .map((l) => DropdownMenuItem(value: l.code, child: Text('${l.nativeName} (${l.englishName})')))
              .toList(),
          onChanged: (v) {
            if (v != null) onChanged(v);
          },
        ),
      );
}

class BookmarksNotesScreen extends StatefulWidget {
  const BookmarksNotesScreen({super.key});

  @override
  State<BookmarksNotesScreen> createState() => _BookmarksNotesScreenState();
}

class _BookmarksNotesScreenState extends State<BookmarksNotesScreen> {
  List<Map<String, dynamic>> _bookmarks = [];
  List<Map<String, dynamic>> _notes = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final b = await LocalDb.instance.queryAll('bookmarks', orderBy: 'created_at DESC');
    final n = await LocalDb.instance.queryAll('notes', orderBy: 'updated_at DESC');
    if (mounted) setState(() { _bookmarks = b; _notes = n; });
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: const Text('Bookmarks & Private Notes')),
          bottom: const TabBar(tabs: [Tab(text: 'Bookmarks'), Tab(text: 'Notes')]),
        ),
        floatingActionButton: FloatingActionButton.extended(
          backgroundColor: SalahColors.royalEmerald,
          foregroundColor: Colors.white,
          icon: const Icon(Icons.bookmark_add_outlined),
          label: const Text('Quick Save'),
          onPressed: () async {
            final tCtrl = TextEditingController();
            final bCtrl = TextEditingController();
            final ok = await showDialog<bool>(
              context: context,
              builder: (ctx) => AlertDialog(
                title: const Text('Quick Save Verse / Dua / Prayer'),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(controller: tCtrl, decoration: const InputDecoration(labelText: 'Title (e.g., My Morning Dua)')),
                    const SizedBox(height: 8),
                    TextField(controller: bCtrl, maxLines: 3, decoration: const InputDecoration(labelText: 'Arabic / Transliteration / Note')),
                  ],
                ),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                  ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Save')),
                ],
              ),
            );
            if (ok == true && tCtrl.text.trim().isNotEmpty) {
              await LocalDb.instance.upsert('bookmarks', {
                'id': 'custom_${DateTime.now().millisecondsSinceEpoch}',
                'kind': 'custom',
                'ref_id': 'Personal',
                'title': tCtrl.text.trim(),
                'snippet': bCtrl.text.trim(),
                'created_at': DateTime.now().millisecondsSinceEpoch,
              });
              _load();
            }
          },
        ),
        body: TabBarView(
          children: [
            _bookmarks.isEmpty
                ? const Center(child: Text('No bookmarks saved yet.'))
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _bookmarks.length,
                    itemBuilder: (ctx, i) {
                      final b = _bookmarks[i];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          title: Text(b['title'].toString(), style: const TextStyle(fontWeight: FontWeight.w700)),
                          subtitle: Text((b['snippet'] ?? '').toString(), maxLines: 2, overflow: TextOverflow.ellipsis),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () async {
                              await LocalDb.instance.deleteByKey('bookmarks', 'id', b['id']);
                              _load();
                            },
                          ),
                        ),
                      );
                    },
                  ),
            _notes.isEmpty
                ? const Center(child: Text('No personal notes saved yet.'))
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _notes.length,
                    itemBuilder: (ctx, i) {
                      final n = _notes[i];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          title: Text('${n['kind']} • ${n['ref_id']}', style: const TextStyle(fontWeight: FontWeight.w700)),
                          subtitle: Text(n['body'].toString()),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () async {
                              await LocalDb.instance.deleteByKey('notes', 'id', n['id']);
                              _load();
                            },
                          ),
                        ),
                      );
                    },
                  ),
          ],
        ),
      ),
    );
  }
}

class PrivacyBackupScreen extends ConsumerWidget {
  const PrivacyBackupScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: const Text('Privacy, Backup & Data'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                '• Zero Advertising SDKs\n'
                '• Zero Personal Data Selling\n'
                '• Zero Mandatory Login\n'
                '• All worship logs, notes, Qaza ledger & imported schedules stay privately on your device.',
                style: TextStyle(height: 1.65),
              ),
            ),
          ),
          const SizedBox(height: 14),
          ElevatedButton.icon(
            onPressed: () async {
              final json = await LocalDb.instance.exportBackupJson();
              await Share.share(const JsonEncoder.withIndent('  ').convert(json), subject: 'Salah Plus Local Backup');
            },
            icon: const Icon(Icons.download_outlined),
            label: const Text('Export Private JSON Backup'),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(foregroundColor: SalahColors.errorRose),
            onPressed: () async {
              final ok = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Wipe all local data?'),
                  content: const Text('Deletes bookmarks, notes, prayer tracker, Qaza ledger, Tasbih counts, and saved masjids.'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                    ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Wipe')),
                  ],
                ),
              );
              if (ok == true) {
                await LocalDb.instance.wipeAllUserData();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('All local user data wiped.')));
                }
              }
            },
            icon: const Icon(Icons.delete_forever_outlined),
            label: const Text('Delete All Personal Data'),
          ),
        ],
      ),
    );
  }
}

class WidgetsSettingsScreen extends ConsumerWidget {
  const WidgetsSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsProvider);
    final rows = ref.watch(todayResolvedProvider);
    final hijri = PrayerCalculator.toHijri(DateTime.now(), offsetDays: s.hijriOffsetDays);
    return Scaffold(
      appBar: AppBar(title: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: const Text('Android Home Screen Widgets'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Card(
            child: Padding(
              padding: EdgeInsets.all(14),
              child: Text('Three native Android AppWidgets are registered: Next Prayer & Countdown, Local Masjid Timetable, and Daily Ayah. Long-press your home screen → Widgets → Salah Plus to place them.'),
            ),
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: () async {
              await syncAlarmsAndWidgets(rows: rows, settings: s, hijri: hijri);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Synced latest prayer schedule to Android widgets!')));
              }
            },
            icon: const Icon(Icons.sync),
            label: const Text('Push Latest Data to Widgets'),
          ),
        ],
      ),
    );
  }
}

class SourcesLicensesScreen extends StatelessWidget {
  const SourcesLicensesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const items = [
      ('Holy Quran (Uthmani Arabic)', 'Tanzil Project via AlQuran Cloud API • Verbatim unmodified text (CC BY 3.0 — attribution preserved).'),
      ('Translations (EN/HI/UR/BN/Translit)', 'Saheeh Int., S.F. Khan & S.R. Nadwi, F.M. Jalandhry, Muhiuddin Khan via AlQuran Cloud — confirm publisher redistribution rights before commercial Play Store release.'),
      ('99 Names of Allah', 'AlAdhan API (/v1/asmaAlHusna) — complete 99 verified entries.'),
      ('40 Hadith Nawawi / Qudsi / Bukhari & Muslim starter', 'fawazahmed0/hadith-api CDN — verify individual translation redistribution licenses in docs/CONTENT_LICENSING_REGISTER.md.'),
      ('Prayer Times & Qibla Math', 'Pure-Dart NOAA/Meeus astronomical engine verified against AlAdhan reference.'),
      ('Typography Fonts', 'Inter, Amiri, Noto Nastaliq Urdu, Noto Sans Bengali, Noto Sans Devanagari — SIL Open Font License (OFL).'),
      ('Haramain Live Links', 'External official links only — zero unauthorized restreaming.'),
    ];
    return Scaffold(
      appBar: AppBar(title: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: const Text('Sources & Licenses Register'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: items
            .map((e) => Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    leading: const Icon(Icons.verified_outlined, color: SalahColors.champagneGold),
                    title: Text(e.$1, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
                    subtitle: Text(e.$2, style: Theme.of(context).textTheme.bodySmall),
                  ),
                ))
            .toList(),
      ),
    );
  }
}

class AboutScreen extends ConsumerWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsProvider);
    final audioState = ref.watch(audioControllerProvider);
    return Scaffold(
      appBar: AppBar(title: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: const Text('About & Credits'))),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: Image.asset('assets/images/app_icon.png', width: 92, height: 92),
            ),
          ),
          const SizedBox(height: 14),
          const Text('SALAH PLUS', textAlign: TextAlign.center, style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, letterSpacing: 2)),
          const SizedBox(height: 4),
          const Text('By Haji Nadeem Taslim', textAlign: TextAlign.center, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: SalahColors.champagneGold)),
          const Text('One App for Every Muslim', textAlign: TextAlign.center, style: TextStyle(fontSize: 13)),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Version: 6.2.0+8\n'
                'Package: com.salahplus.app\n'
                'Creator & Maintainer: Haji Nadeem Taslim\n'
                'Update Repository: ${s.updateRepoOwner}/${s.updateRepoName}\n\n'
                'Highlights in v6.2.0 (Includes v5 + v6 + v6.1 + Academy):\n'
                '• Fixed Muezzin & Imam TabBar Header (Zero Clipping)\n'
                '• Complete Offline Islamic Language Academy (6 Tabs):\n'
                '  – Personalised Roadmap & 50-min Daily Plan\n'
                '  – 4-Level Noorani Qaida (20 lessons + 28 audio letters)\n'
                '  – Interactive Arabic & Urdu Nastaliq Finger-Tracing Pads\n'
                '  – 12-Lesson Hafs \'an \'Asim Tajweed Academy\n'
                '  – 96 Root-Tagged Quranic Arabic Words\n'
                '  – 44 MSA, Saudi, Gulf & Hajj Emergency Phrases\n'
                '  – Complete Urdu Academy (9 extra letters + blends + 25 phrases)\n'
                '  – Offline Multilingual Dictionary (EN ↔ AR ↔ UR)\n'
                '  – 6 Branching Offline Roleplay Dialogues\n'
                '  – SM-2 Spaced-Repetition Flashcards (1–60d) & 16-Q Quiz\n'
                '• Plus ALL v6.1 features: 211 MIT Stories, Real Surah Names,\n'
                '  Kindle Mode, 311-Dua Hub, 99 Names Audio, 12 Calc Methods',
                style: const TextStyle(height: 1.5),
              ),
            ),
          ),
          if (audioState.updateStatus == 'downloading') ...[
            const SizedBox(height: 14),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Downloading Update... ${audioState.updateProgress}%', style: const TextStyle(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(value: audioState.updateProgress / 100.0, color: SalahColors.champagneGold),
                  ],
                ),
              ),
            ),
          ] else if (audioState.updateStatus == 'error') ...[
            const SizedBox(height: 10),
            Text('Update error: ${audioState.updateError}', style: const TextStyle(color: SalahColors.errorRose, fontSize: 12.5)),
          ],
          const SizedBox(height: 14),
          ElevatedButton.icon(
            onPressed: audioState.updateStatus == 'downloading'
                ? null
                : () async {
                    final info = await AppUpdateService.checkForUpdates(
                      owner: s.updateRepoOwner,
                      repo: s.updateRepoName,
                    );
                    if (!context.mounted) return;
                    if (info == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('No update manifest found yet on ${s.updateRepoOwner}/${s.updateRepoName}.')),
                      );
                    } else if (info.hasUpdate && info.hasDirectApk) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Downloading v${info.latestVersion} inside app...')),
                      );
                      await NativeBridge.downloadAndInstallApk(
                        url: info.apkUrl,
                        fileName: 'SalahPlus-v${info.latestVersion}.apk',
                      );
                    } else if (info.hasUpdate) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Update ${info.latestVersion} available! ${info.notes}')),
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('You are on the latest version (${info.currentVersion}).')),
                      );
                    }
                  },
            icon: const Icon(Icons.system_update_outlined),
            label: const Text('Check & Install Update'),
          ),
        ],
      ),
    );
  }
}
