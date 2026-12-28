import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/settings_provider.dart';
import '../../../core/theme/salah_colors.dart';
import '../prayer_calculator.dart';
import '../prayer_providers.dart';

class PrayerComparisonScreen extends ConsumerWidget {
  const PrayerComparisonScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsProvider);
    final masjid = ref.watch(selectedMasjidProvider);
    final calc = ref.watch(todayCalculatedProvider);
    final today = DateTime.now();

    const prayers = ['fajr', 'dhuhr', 'asr', 'maghrib', 'isha'];

    return Scaffold(
      appBar: AppBar(title: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: const Text('Compare Calc vs My Masjid'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: SalahColors.champagneGold.withValues(alpha: 0.12),
            child: const Padding(
              padding: EdgeInsets.all(14),
              child: Text(
                'Accuracy Rule: Calculation differences compare Calculated WAQT against Masjid WAQT or AZAN — never directly against Jamaat time.',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  const Row(
                    children: [
                      Expanded(flex: 2, child: Text('Prayer', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12))),
                      Expanded(flex: 2, child: Text('Calc Waqt', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12), textAlign: TextAlign.center)),
                      Expanded(flex: 2, child: Text('Masjid Waqt', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12), textAlign: TextAlign.center)),
                      Expanded(flex: 2, child: Text('Diff', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12), textAlign: TextAlign.end)),
                    ],
                  ),
                  const Divider(height: 18),
                  ...prayers.map((k) {
                    final cw = calc.waqtFor(k);
                    final entry = masjid?.daily[k];
                    DateTime? mw;
                    if (entry?.waqt != null) {
                      final p = entry!.waqt!.split(':');
                      if (p.length == 2) {
                        mw = DateTime(today.year, today.month, today.day, int.parse(p[0]), int.parse(p[1]));
                      }
                    }
                    final diff = mw != null ? mw.difference(cw).inMinutes : null;
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Row(
                        children: [
                          Expanded(flex: 2, child: Text(k.toUpperCase(), style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12))),
                          Expanded(flex: 2, child: Text(fmtTime(cw), textAlign: TextAlign.center, style: const TextStyle(fontSize: 12))),
                          Expanded(flex: 2, child: Text(mw != null ? fmtTime(mw) : 'Not set', textAlign: TextAlign.center, style: const TextStyle(fontSize: 12))),
                          Expanded(
                            flex: 2,
                            child: Text(
                              diff == null ? '—' : '${diff >= 0 ? '+' : ''}${diff}m',
                              textAlign: TextAlign.end,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: diff == null
                                    ? null
                                    : (diff.abs() <= 2 ? SalahColors.successJade : SalahColors.warningAmber),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          const Text('Compare Calculation Profiles (Today)', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
          const SizedBox(height: 8),
          ...CalculationProfile.profiles.where((p) => p.id != 'custom').map((p) {
            final c = PrayerCalculator.calculate(
              date: today,
              latitude: s.latitude,
              longitude: s.longitude,
              utcOffsetHours: s.utcOffsetHours,
              methodId: p.id,
              asrSchool: s.asrSchool,
            );
            final selected = s.calculationMethod == p.id;
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(color: selected ? SalahColors.champagneGold : Theme.of(context).dividerColor, width: selected ? 2 : 1),
                ),
                child: ListTile(
                  title: Text(p.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
                  subtitle: Text('Fajr ${fmtHHMM(c.fajr)} • Dhuhr ${fmtHHMM(c.dhuhr)} • Asr ${fmtHHMM(c.asr)} • Maghrib ${fmtHHMM(c.maghrib)} • Isha ${fmtHHMM(c.isha)}'),
                  trailing: selected
                      ? const Icon(Icons.check_circle, color: SalahColors.champagneGold)
                      : TextButton(
                          onPressed: () => ref.read(settingsProvider.notifier).update((curr) => curr.copyWith(calculationMethod: p.id)),
                          child: const Text('Use'),
                        ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
