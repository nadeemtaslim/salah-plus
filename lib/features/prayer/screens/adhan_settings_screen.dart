import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/services/native_bridge.dart';
import '../../../core/services/settings_provider.dart';
import '../../../core/theme/salah_colors.dart';
import '../../../shared/widgets/luxury_components.dart';
import '../prayer_calculator.dart';
import '../prayer_providers.dart';

class AdhanSettingsScreen extends ConsumerStatefulWidget {
  const AdhanSettingsScreen({super.key});

  @override
  ConsumerState<AdhanSettingsScreen> createState() => _AdhanSettingsScreenState();
}

class _AdhanSettingsScreenState extends ConsumerState<AdhanSettingsScreen> {
  NotificationHealth? _health;
  bool _silentMode = false;

  // Clean names — NO "Offline MP3" labels!
  static const _adhans = [
    ('adhan_makkah', 'Masjid Al-Haram, Makkah', 'Reverent Makkah call to prayer'),
    ('adhan_madinah', 'Masjid An-Nabawi, Madinah', 'Peaceful Madinah call to prayer'),
    ('adhan_fajr', 'Fajr Dawn Adhan', 'Includes As-salatu khayrun min an-nawm'),
    ('adhan_short', 'Melodious Short Adhan', 'Gentle concise reminder'),
    ('adhan_aqsa', 'Masjid Al-Aqsa', 'Traditional Jerusalem melody'),
    ('adhan_egypt', 'Egyptian Classic', 'Heartfelt Cairo maqam recitation'),
    ('adhan_turkey', 'Turkish Maqam', 'Classical Ottoman minaret style'),
    ('adhan_haram', 'Haramain Echo', 'Deep resonant mosque call'),
    ('silent', 'Silent Notification Only', 'Visual alert + optional vibration'),
  ];

  @override
  void initState() {
    super.initState();
    _refreshHealth();
  }

  Future<void> _refreshHealth() async {
    final h = await NativeBridge.getNotificationHealth();
    if (mounted) setState(() => _health = h);
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(settingsProvider);
    final rows = ref.watch(todayResolvedProvider);
    final hijri = PrayerCalculator.toHijri(DateTime.now(), offsetDays: s.hijriOffsetDays);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Adhan & Alerts'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _refreshHealth),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Health Diagnostics
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        _health?.isHealthy == true ? Icons.verified_rounded : Icons.health_and_safety_outlined,
                        color: _health?.isHealthy == true ? SalahColors.successJade : SalahColors.warningAmber,
                      ),
                      const SizedBox(width: 8),
                      const Expanded(child: Text('Notification Health Diagnostics', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15))),
                    ],
                  ),
                  const SizedBox(height: 10),
                  if (_health != null) ...[
                    _diagRow('Notifications Permission', _health!.notificationsEnabled, () async {
                      await NativeBridge.requestNotificationPermission();
                      await NativeBridge.openNotificationSettings();
                    }),
                    _diagRow('Exact Alarms (AlarmManager)', _health!.exactAlarmAllowed, NativeBridge.openExactAlarmSettings),
                    _diagRow('Battery Optimization Off', _health!.ignoringBatteryOptimization, NativeBridge.openBatterySettings),
                    _diagRow('Adhan Channel Active', !_health!.adhanChannelMuted, NativeBridge.openNotificationSettings),
                    _diagRow('DND Access (Mosque Silent Mode)', _health!.dndAccessGranted, NativeBridge.openDndSettings),
                    const Divider(height: 16),
                    Text(
                      'Device: ${_health!.manufacturer} ${_health!.model} • Scheduled alerts: ${_health!.scheduledAlarmCount}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ] else
                    const LinearProgressIndicator(),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            final id = s.selectedAdhan == 'silent' ? 'adhan_makkah' : s.selectedAdhan;
                            context.push('/adhan-player?id=$id&title=Adhan%20Experience');
                          },
                          icon: const Icon(Icons.play_arrow_rounded),
                          label: const Text('PLAY 5-SCENE ADHAN'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton.icon(
                        onPressed: () async {
                          await syncAlarmsAndWidgets(rows: rows, settings: s, hijri: hijri);
                          await _refreshHealth();
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Scheduled all prayer & Daily Hadith alerts!')),
                            );
                          }
                        },
                        icon: const Icon(Icons.alarm_add_outlined),
                        label: const Text('Sync'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),
          const SectionHeader(title: 'Adhan Visual Experience Option'),
          const SizedBox(height: 8),
          Card(
            child: SwitchListTile(
              value: s.adhanShowVisual,
              activeColor: SalahColors.champagneGold,
              title: const Text('Show 5-Scene Adhan Visual Screen on Alarm', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
              subtitle: const Text(
                'When ON, prayer alarms open 5 animated mosque/muezzin scenes over the lock screen. When OFF, only audio + notification alert play. (No pre-rendered AI .mp4 video is bundled.)',
                style: TextStyle(fontSize: 12),
              ),
              onChanged: (v) async {
                await ref.read(settingsProvider.notifier).update((c) => c.copyWith(adhanShowVisual: v));
                await syncAlarmsAndWidgets(rows: rows, settings: ref.read(settingsProvider), hijri: hijri);
              },
            ),
          ),

          const SizedBox(height: 16),
          const SectionHeader(title: 'Choose Your Adhan Voice (8 Voices)'),
          const SizedBox(height: 8),
          ..._adhans.map((a) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Card(
                child: ListTile(
                  leading: Radio<String>(
                    value: a.$1,
                    groupValue: s.selectedAdhan,
                    activeColor: SalahColors.champagneGold,
                    onChanged: (v) {
                      if (v != null) {
                        ref.read(settingsProvider.notifier).update((c) => c.copyWith(selectedAdhan: v));
                      }
                    },
                  ),
                  title: Text(a.$2, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                  subtitle: Text(a.$3, style: Theme.of(context).textTheme.bodySmall),
                  trailing: a.$1 == 'silent'
                      ? null
                      : IconButton(
                          tooltip: 'Play with 5 rotating scenes',
                          icon: const Icon(Icons.play_circle_fill_rounded, color: SalahColors.champagneGold, size: 32),
                          onPressed: () => context.push('/adhan-player?id=${a.$1}&title=${Uri.encodeComponent(a.$2)}'),
                        ),
                ),
              ),
            );
          }),

          // Custom Mobile MP3 Picker
          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: BorderSide(
                color: s.selectedAdhan == 'custom' ? SalahColors.champagneGold : Theme.of(context).dividerColor,
                width: s.selectedAdhan == 'custom' ? 2 : 1,
              ),
            ),
            child: ListTile(
              leading: const Icon(Icons.audio_file_outlined, color: SalahColors.champagneGold, size: 28),
              title: const Text('Pick Custom Audio from Phone', style: TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text(
                s.customAdhanName != null ? 'Selected: ${s.customAdhanName}' : 'Choose any audio file stored on your device',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              trailing: ElevatedButton(
                onPressed: () async {
                  final picked = await NativeBridge.pickAudioFile();
                  if (picked != null) {
                    await ref.read(settingsProvider.notifier).update((c) => c.copyWith(
                          selectedAdhan: 'custom',
                          customAdhanUri: picked.uri,
                          customAdhanName: picked.name,
                        ));
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Selected "${picked.name}"')),
                      );
                    }
                  }
                },
                child: const Text('Browse'),
              ),
            ),
          ),

          const SizedBox(height: 16),
          const SectionHeader(title: 'Daily Spiritual Notifications'),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  value: s.dailyVerseEnabled,
                  activeColor: SalahColors.champagneGold,
                  title: const Text('Quran Verse of the Day', style: TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text('Every day at ${s.dailyVerseHour}:00'),
                  onChanged: (v) async {
                    await ref.read(settingsProvider.notifier).update((c) => c.copyWith(dailyVerseEnabled: v));
                    await syncAlarmsAndWidgets(rows: rows, settings: ref.read(settingsProvider), hijri: hijri);
                  },
                ),
                if (s.dailyVerseEnabled)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        const Text('Verse Hour:'),
                        Expanded(
                          child: Slider(
                            value: s.dailyVerseHour.toDouble(),
                            min: 5,
                            max: 22,
                            divisions: 17,
                            onChanged: (v) => ref.read(settingsProvider.notifier).update((c) => c.copyWith(dailyVerseHour: v.round())),
                          ),
                        ),
                        Text('${s.dailyVerseHour}:00', style: const TextStyle(fontWeight: FontWeight.w700)),
                      ],
                    ),
                  ),
                const Divider(height: 1),
                SwitchListTile(
                  value: s.dailyHadithEnabled,
                  activeColor: SalahColors.champagneGold,
                  title: const Text('Hadith of the Day', style: TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text('Every day at ${s.dailyHadithHour}:00'),
                  onChanged: (v) async {
                    await ref.read(settingsProvider.notifier).update((c) => c.copyWith(dailyHadithEnabled: v));
                    await syncAlarmsAndWidgets(rows: rows, settings: ref.read(settingsProvider), hijri: hijri);
                  },
                ),
                if (s.dailyHadithEnabled)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        const Text('Hadith Hour:'),
                        Expanded(
                          child: Slider(
                            value: s.dailyHadithHour.toDouble(),
                            min: 5,
                            max: 22,
                            divisions: 17,
                            onChanged: (v) => ref.read(settingsProvider.notifier).update((c) => c.copyWith(dailyHadithHour: v.round())),
                          ),
                        ),
                        Text('${s.dailyHadithHour}:00', style: const TextStyle(fontWeight: FontWeight.w700)),
                      ],
                    ),
                  ),
                const Divider(height: 1),
                SwitchListTile(
                  value: s.dailyDuaEnabled,
                  activeColor: SalahColors.champagneGold,
                  title: const Text('Dua of the Day', style: TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text('Every day at ${s.dailyDuaHour}:00'),
                  onChanged: (v) async {
                    await ref.read(settingsProvider.notifier).update((c) => c.copyWith(dailyDuaEnabled: v));
                    await syncAlarmsAndWidgets(rows: rows, settings: ref.read(settingsProvider), hijri: hijri);
                  },
                ),
                if (s.dailyDuaEnabled)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        const Text('Dua Hour:'),
                        Expanded(
                          child: Slider(
                            value: s.dailyDuaHour.toDouble(),
                            min: 5,
                            max: 22,
                            divisions: 17,
                            onChanged: (v) => ref.read(settingsProvider.notifier).update((c) => c.copyWith(dailyDuaHour: v.round())),
                          ),
                        ),
                        Text('${s.dailyDuaHour}:00', style: const TextStyle(fontWeight: FontWeight.w700)),
                      ],
                    ),
                  ),
              ],
            ),
          ),

          const SizedBox(height: 14),
          SwitchListTile(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: Theme.of(context).dividerColor)),
            value: _silentMode,
            title: const Text('Mosque Silent Mode (DND)', style: TextStyle(fontWeight: FontWeight.w700)),
            subtitle: const Text('Toggle Priority DND and restore afterwards.'),
            onChanged: (v) async {
              final ok = await NativeBridge.setMosqueSilentMode(v);
              if (ok) {
                setState(() => _silentMode = v);
              } else if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Grant DND access above first.')));
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _diagRow(String label, bool ok, VoidCallback onFix) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Icon(ok ? Icons.check_circle : Icons.error_outline,
                size: 18, color: ok ? SalahColors.successJade : SalahColors.warningAmber),
            const SizedBox(width: 8),
            Expanded(child: Text(label, style: const TextStyle(fontSize: 13))),
            if (!ok) TextButton(onPressed: onFix, child: const Text('Fix', style: TextStyle(fontSize: 12))),
          ],
        ),
      );
}
