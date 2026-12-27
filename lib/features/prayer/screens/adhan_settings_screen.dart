import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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
    ('makkah_full', 'Masjid Al-Haram, Makkah', 'Full Adhan (local prayer timezone)'),
    ('madinah_full', 'Masjid An-Nabawi, Madinah', 'Full Adhan (local prayer timezone)'),
    ('fajr_special', 'Fajr Authentic Adhan', 'Includes As-salatu khayrun min an-nawm'),
    ('aqsa', 'Masjid Al-Aqsa', 'Authorized / external audio pack'),
    ('short_chime', 'Short Gentle Reminder', 'Battery-friendly notification tone'),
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
        title: const Text('Adhan & Notification Health'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _refreshHealth),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Health Diagnostic Card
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
                    _diagRow('Notifications Permission', _health!.notificationsEnabled, NativeBridge.openNotificationSettings),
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
                            final ok = await NativeBridge.testAdhan(
                              title: 'SALAH PLUS • Test Adhan',
                              body: 'Using ${s.cityName} local timetable (${s.selectedAdhan}).',
                            );
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(ok ? 'Test notification fired!' : 'Test alarm requires Android device.')),
                              );
                            }
                          },
                          icon: const Icon(Icons.play_arrow_rounded),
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
                                const SnackBar(content: Text('Rescheduled exact alarms for today.')),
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
          SectionHeader(title: 'Smart Leave-for-Masjid Timer'),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  Row(
                    children: [
                      const Expanded(child: Text('Walking / Travel time')),
                      Text('${s.walkMinutesToMasjid} min', style: const TextStyle(fontWeight: FontWeight.w700)),
                    ],
                  ),
                  Slider(
                    value: s.walkMinutesToMasjid.toDouble(),
                    min: 2,
                    max: 45,
                    divisions: 43,
                    onChanged: (v) => ref.read(settingsProvider.notifier).update((c) => c.copyWith(walkMinutesToMasjid: v.round())),
                  ),
                  Row(
                    children: [
                      const Expanded(child: Text('Preparation (Wudu) time')),
                      Text('${s.prepMinutesToMasjid} min', style: const TextStyle(fontWeight: FontWeight.w700)),
                    ],
                  ),
                  Slider(
                    value: s.prepMinutesToMasjid.toDouble(),
                    min: 0,
                    max: 20,
                    divisions: 20,
                    onChanged: (v) => ref.read(settingsProvider.notifier).update((c) => c.copyWith(prepMinutesToMasjid: v.round())),
                  ),
                  Text(
                    'Total reminder lead time: ${s.walkMinutesToMasjid + s.prepMinutesToMasjid} min before local masjid Jamaat.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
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
                  const SnackBar(content: Text('Grant DND access in Notification Health above to use Mosque Silent Mode.')),
                );
              }
            },
          ),

          const SizedBox(height: 16),
          SectionHeader(title: 'Adhan Recording Selection'),
          const SizedBox(height: 4),
          Text(
            'Note: Recordings ALWAYS trigger at your selected local city/masjid time (e.g., Kolkata IST), never Makkah timezone. Bundle or download licensed MP3 files via the Download Manager.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 8),
          ..._adhans.map((a) {
            final selected = s.selectedAdhan == a.$1;
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Card(
                child: RadioListTile<String>(
                  value: a.$1,
                  groupValue: s.selectedAdhan,
                  activeColor: SalahColors.champagneGold,
                  title: Text(a.$2, style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text(a.$3, style: Theme.of(context).textTheme.bodySmall),
                  selected: selected,
                  onChanged: (v) {
                    if (v != null) {
                      ref.read(settingsProvider.notifier).update((c) => c.copyWith(selectedAdhan: v));
                    }
                  },
                ),
              ),
            );
          }),

          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Android Manufacturer Tips', style: TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  Text(
                    '• Xiaomi / Redmi / POCO: Enable Autostart & set Battery Saver to "No restrictions".\n'
                    '• Samsung: Add Salah Plus to "Never sleeping apps".\n'
                    '• OnePlus / Realme / Oppo: Allow background activity & exact alarms.\n'
                    '• Vivo: Enable High Background Power Consumption.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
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
            if (!ok)
              TextButton(
                onPressed: onFix,
                child: const Text('Fix', style: TextStyle(fontSize: 12)),
              ),
          ],
        ),
      );
}
