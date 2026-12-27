import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/settings_provider.dart';
import '../../../core/theme/salah_colors.dart';
import '../../../shared/widgets/luxury_components.dart';
import '../../prayer/prayer_calculator.dart';
import '../../prayer/prayer_providers.dart';

class CalendarRamadanScreen extends ConsumerStatefulWidget {
  const CalendarRamadanScreen({super.key});

  @override
  ConsumerState<CalendarRamadanScreen> createState() => _CalendarRamadanScreenState();
}

class _CalendarRamadanScreenState extends ConsumerState<CalendarRamadanScreen> {
  DateTime _selectedDate = DateTime.now();

  static const _events = [
    ('1 Muharram', 'Islamic New Year'),
    ('10 Muharram', 'Day of Ashura'),
    ('12 Rabi al-Awwal', 'Rabi al-Awwal historical observance'),
    ('1 Ramadan', 'First Day of Ramadan (subject to moon sighting)'),
    ('21–29 Ramadan (Odd Nights)', 'Last Ten Nights / Laylat al-Qadr'),
    ('1 Shawwal', 'Eid-ul-Fitr (subject to moon sighting)'),
    ('9 Dhu al-Hijjah', 'Day of Arafah (fasting recommended)'),
    ('10 Dhu al-Hijjah', 'Eid-ul-Adha (subject to moon sighting)'),
  ];

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(settingsProvider);
    final hijri = PrayerCalculator.toHijri(_selectedDate, offsetDays: s.hijriOffsetDays);
    final calc = PrayerCalculator.calculate(
      date: _selectedDate,
      latitude: s.latitude,
      longitude: s.longitude,
      utcOffsetHours: s.utcOffsetHours,
      methodId: s.calculationMethod,
      asrSchool: s.asrSchool,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Islamic Calendar & Ramadan')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              image: const DecorationImage(
                image: AssetImage('assets/images/bg_ramadan.jpg'),
                fit: BoxFit.cover,
              ),
              border: Border.all(color: SalahColors.champagneGold.withValues(alpha: 0.45)),
            ),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('RAMADAN & HIJRI MODE', style: TextStyle(color: SalahColors.champagneGold, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1.2)),
                  const SizedBox(height: 6),
                  Text(hijri.format(), style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800)),
                  Text('${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year} • ${s.cityName}',
                      style: const TextStyle(color: SalahColors.softGold, fontSize: 13)),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(child: _timePill('Imsak (safety)', fmtTime(calc.imsak))),
                      const SizedBox(width: 8),
                      Expanded(child: _timePill('Sehri End / Fajr', fmtTime(calc.fajr))),
                      const SizedBox(width: 8),
                      Expanded(child: _timePill('Iftar / Maghrib', fmtTime(calc.maghrib))),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Expanded(child: Text('Manual Hijri Moon-Sighting Adjustment', style: TextStyle(fontWeight: FontWeight.w700))),
                      Text('${s.hijriOffsetDays >= 0 ? '+' : ''}${s.hijriOffsetDays} day(s)', style: const TextStyle(fontWeight: FontWeight.w700, color: SalahColors.champagneGold)),
                    ],
                  ),
                  Slider(
                    value: s.hijriOffsetDays.toDouble(),
                    min: -3,
                    max: 3,
                    divisions: 6,
                    onChanged: (v) => ref.read(settingsProvider.notifier).update((c) => c.copyWith(hijriOffsetDays: v.round())),
                  ),
                  Row(
                    children: [
                      ElevatedButton.icon(
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: context,
                            firstDate: DateTime(1950),
                            lastDate: DateTime(2100),
                            initialDate: _selectedDate,
                          );
                          if (picked != null) setState(() => _selectedDate = picked);
                        },
                        icon: const Icon(Icons.date_range_outlined, size: 18),
                        label: const Text('Convert Date'),
                      ),
                      const SizedBox(width: 8),
                      TextButton(onPressed: () => setState(() => _selectedDate = DateTime.now()), child: const Text('Today')),
                    ],
                  ),
                  Text('Note: Hijri dates are tabular calculations and remain subject to local moon sighting in India / West Bengal.', style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          SectionHeader(title: 'Key Islamic Dates'),
          const SizedBox(height: 8),
          ..._events.map((e) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Card(
                  child: ListTile(
                    leading: const Icon(Icons.brightness_3_outlined, color: SalahColors.champagneGold),
                    title: Text(e.$2, style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text(e.$1),
                  ),
                ),
              )),
        ],
      ),
    );
  }

  Widget _timePill(String label, String time) => Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(10)),
        child: Column(
          children: [
            Text(label, style: const TextStyle(color: SalahColors.softGold, fontSize: 10), maxLines: 1, overflow: TextOverflow.ellipsis),
            Text(time, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12.5)),
          ],
        ),
      );
}
