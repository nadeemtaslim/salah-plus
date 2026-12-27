import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/audio_controller.dart';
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

  static const _adhans = [
    ('adhan_makkah', 'Masjid Al-Haram Style (Offline MP3)', 'Bundled offline • Plays at local prayer time'),
    ('adhan_madinah', 'Masjid An-Nabawi Style (Offline MP3)', 'Bundled offline • Plays at local prayer time'),
    ('adhan_fajr', 'Fajr Special Adhan (Offline MP3)', 'Includes As-salatu khayrun min an-nawm'),
    ('adhan_short', 'Short Adhan Call (Offline MP3)', 'Compact tone bundled offline'),
    ('silent', 'Silent Notification Only', 'Visual notification + optional vibration'),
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
    final audioCtrl = ref.read(audioControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Adhan Audio & Alerts'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _refreshHealth),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Notification Health Card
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
                      'Device: ${_health!.manufacturer} ${_health!.model} (SDK ${_health!.sdkInt}) • Scheduled alarms: ${_health!.scheduledAlarmCount}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ] else
                    const LinearProgressIndicator(),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () async {
                            final url = s.resolvedAdhanUrl.isEmpty ? 'raw://adhan_makkah' : s.resolvedAdhanUrl;
                            final ok = await NativeBridge.testAdhan(
                              title: 'SALAH PLUS • Test Adhan',
                              body: 'Playing selected Adhan for ${s.cityName}.',
                              audioUrl: url,
                            );
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(ok ? 'Test Adhan notification & audio fired!' : 'Requires Android device.')),
                              );
                            }
                          },
                          icon: const Icon(Icons.volume_up_outlined),
                          label: const Text('TEST ADHAN'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            await syncAlarmsAndWidgets(rows: rows, settings: s, hijri: hijri);
                            await _refreshHealth();
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Scheduled exact Adhan + Daily Hadith alerts!')),
                              );
                            }
                          },
                          icon: const Icon(Icons.alarm_add_outlined),
                          label: const Text('Reschedule'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),
          SectionHeader(title: 'Offline Adhan Audio Selector (Preview & Play)'),
          const SizedBox(height: 8),
          ..._adhans.map((a) {
            final selected = s.selectedAdhan == a.$1;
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
                  title: Text(a.$2, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5)),
                  subtitle: Text(a.$3, style: Theme.of(context).textTheme.bodySmall),
                  trailing: a.$1 == 'silent'
                      ? null
                      : IconButton(
                          tooltip: 'Preview Adhan',
                          icon: Icon(
                            selected ? Icons.play_circle_fill_rounded : Icons.play_circle_outline,
                            color: SalahColors.champagneGold,
                            size: 30,
                          ),
                          onPressed: () {
                            audioCtrl.play(
                              url: 'raw://${a.$1}',
                              title: a.$2,
                              subtitle: 'Offline Adhan Preview',
                            );
                          },
                        ),
                ),
              ),
            );
          }),

          // Custom Mobile MP3 / Audio Picker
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
              title: const Text('Pick Custom MP3 / Audio from Mobile', style: TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text(
                s.customAdhanName != null ? 'Selected: ${s.customAdhanName}' : 'Choose any MP3, M4A, or WAV file on your phone for Adhan',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (s.customAdhanUri != null)
                    IconButton(
                      icon: const Icon(Icons.play_arrow_rounded, color: SalahColors.champagneGold),
                      onPressed: () => audioCtrl.play(
                        url: s.customAdhanUri!,
                        title: s.customAdhanName ?? 'Custom Adhan',
                        subtitle: 'Mobile Audio File',
                      ),
                    ),
                  ElevatedButton(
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
                            SnackBar(content: Text('Selected "${picked.name}" for Adhan!')),
                          );
                        }
                      }
                    },
                    child: const Text('Browse'),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),
          SectionHeader(title: 'Daily Motivational Hadith Notification'),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  value: s.dailyHadithEnabled,
                  title: const Text('Daily Hadith of the Day Alert', style: TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text('Every morning at ${s.dailyHadithHour}:00'),
                  onChanged: (v) async {
                    await ref.read(settingsProvider.notifier).update((c) => c.copyWith(dailyHadithEnabled: v));
                    await syncAlarmsAndWidgets(rows: rows, settings: ref.read(settingsProvider), hijri: hijri);
                  },
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      const Text('Notification Hour:'),
                      Expanded(
                        child: Slider(
                          value: s.dailyHadithHour.toDouble(),
                          min: 5,
                          max: 21,
                          divisions: 16,
                          label: '${s.dailyHadithHour}:00',
                          onChanged: (v) => ref.read(settingsProvider.notifier).update((c) => c.copyWith(dailyHadithHour: v.round())),
                        ),
                      ),
                      Text('${s.dailyHadithHour}:00', style: const TextStyle(fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),
          SwitchListTile(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: Theme.of(context).dividerColor)),
            value: _silentMode,
            title: const Text('Mosque Silent Mode (DND)', style: TextStyle(fontWeight: FontWeight.w700)),
            subtitle: const Text('Toggle Priority DND and restore your previous setting after prayer.'),
            onChanged: (v) async {
              final ok = await NativeBridge.setMosqueSilentMode(v);
              if (ok) {
                setState(() => _silentMode = v);
              } else if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Grant DND access above first.')),
                );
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
