import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/settings_provider.dart';
import '../../../core/theme/salah_colors.dart';
import '../../../shared/widgets/luxury_components.dart';
import '../../prayer/prayer_calculator.dart';
import '../../prayer/prayer_providers.dart';

/// Full Interactive Islamic (Hijri + Gregorian) Calendar for ANY year (1900–2100).
class CalendarRamadanScreen extends ConsumerStatefulWidget {
  const CalendarRamadanScreen({super.key});

  @override
  ConsumerState<CalendarRamadanScreen> createState() => _CalendarRamadanScreenState();
}

class _CalendarRamadanScreenState extends ConsumerState<CalendarRamadanScreen> {
  int _viewYear = DateTime.now().year;
  int _viewMonth = DateTime.now().month;
  DateTime _selectedDate = DateTime.now();

  static const _months = [
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December',
  ];

  static const _events = [
    ('1 Muharram', 'Islamic New Year'),
    ('10 Muharram', 'Day of Ashura'),
    ('12 Rabi al-Awwal', 'Rabi al-Awwal observance'),
    ('1 Ramadan', 'First Day of Ramadan (moon sighting)'),
    ('21–29 Ramadan', 'Last Ten Nights / Laylat al-Qadr'),
    ('1 Shawwal', 'Eid-ul-Fitr (moon sighting)'),
    ('9 Dhu al-Hijjah', 'Day of Arafah'),
    ('10 Dhu al-Hijjah', 'Eid-ul-Adha (moon sighting)'),
  ];

  void _shiftMonth(int delta) {
    setState(() {
      _viewMonth += delta;
      if (_viewMonth > 12) {
        _viewMonth = 1;
        _viewYear++;
      } else if (_viewMonth < 1) {
        _viewMonth = 12;
        _viewYear--;
      }
      _viewYear = _viewYear.clamp(1900, 2100);
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(settingsProvider);
    final selectedHijri = PrayerCalculator.toHijri(_selectedDate, offsetDays: s.hijriOffsetDays);
    final firstDay = DateTime(_viewYear, _viewMonth, 1);
    final daysInMonth = DateTime(_viewYear, _viewMonth + 1, 0).day;
    final leadingBlanks = firstDay.weekday % 7; // Sun=0..Sat=6
    final firstHijri = PrayerCalculator.toHijri(firstDay, offsetDays: s.hijriOffsetDays);
    final lastHijri = PrayerCalculator.toHijri(DateTime(_viewYear, _viewMonth, daysInMonth), offsetDays: s.hijriOffsetDays);
    final calc = PrayerCalculator.calculate(
      date: _selectedDate,
      latitude: s.latitude,
      longitude: s.longitude,
      utcOffsetHours: s.utcOffsetHours,
      methodId: s.calculationMethod,
      asrSchool: s.asrSchool,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Full Islamic Calendar')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Month & Year Picker Header
          Card(
            color: SalahColors.deepEmerald,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
              child: Column(
                children: [
                  Row(
                    children: [
                      IconButton(color: SalahColors.champagneGold, icon: const Icon(Icons.chevron_left), onPressed: () => _shiftMonth(-1)),
                      Expanded(
                        child: Column(
                          children: [
                            Text(
                              '${_months[_viewMonth - 1]} $_viewYear',
                              style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800),
                            ),
                            Text(
                              '${firstHijri.monthName} – ${lastHijri.monthName} ${lastHijri.year} AH',
                              style: const TextStyle(color: SalahColors.softGold, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                      IconButton(color: SalahColors.champagneGold, icon: const Icon(Icons.chevron_right), onPressed: () => _shiftMonth(1)),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      TextButton.icon(
                        style: TextButton.styleFrom(foregroundColor: SalahColors.champagneGold),
                        icon: const Icon(Icons.date_range, size: 16),
                        label: const Text('Jump Year (1900–2100)'),
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: context,
                            firstDate: DateTime(1900),
                            lastDate: DateTime(2100),
                            initialDate: _selectedDate,
                          );
                          if (picked != null) {
                            setState(() {
                              _selectedDate = picked;
                              _viewYear = picked.year;
                              _viewMonth = picked.month;
                            });
                          }
                        },
                      ),
                      TextButton(
                        style: TextButton.styleFrom(foregroundColor: Colors.white),
                        onPressed: () {
                          final now = DateTime.now();
                          setState(() {
                            _selectedDate = now;
                            _viewYear = now.year;
                            _viewMonth = now.month;
                          });
                        },
                        child: const Text('Today'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 12),

          // Full Interactive Month Grid (Gregorian + Hijri Day!)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                children: [
                  Row(
                    children: const ['S', 'M', 'T', 'W', 'T', 'F', 'S']
                        .map((d) => Expanded(
                              child: Center(
                                child: Text(d, style: const TextStyle(fontWeight: FontWeight.w800, color: SalahColors.champagneGold, fontSize: 12)),
                              ),
                            ))
                        .toList(),
                  ),
                  const SizedBox(height: 8),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 7,
                      mainAxisSpacing: 4,
                      crossAxisSpacing: 4,
                      childAspectRatio: 0.9,
                    ),
                    itemCount: leadingBlanks + daysInMonth,
                    itemBuilder: (ctx, idx) {
                      if (idx < leadingBlanks) return const SizedBox.shrink();
                      final day = idx - leadingBlanks + 1;
                      final dt = DateTime(_viewYear, _viewMonth, day);
                      final h = PrayerCalculator.toHijri(dt, offsetDays: s.hijriOffsetDays);
                      final isSel = dt.year == _selectedDate.year && dt.month == _selectedDate.month && dt.day == _selectedDate.day;
                      final isFri = dt.weekday == DateTime.friday;
                      return InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: () => setState(() => _selectedDate = dt),
                        child: Container(
                          decoration: BoxDecoration(
                            color: isSel
                                ? SalahColors.royalEmerald
                                : (h.isRamadan ? SalahColors.champagneGold.withValues(alpha: 0.16) : null),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: isSel ? SalahColors.champagneGold : (isFri ? SalahColors.champagneGold.withValues(alpha: 0.5) : Colors.transparent),
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                '$day',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                  color: isSel ? Colors.white : null,
                                ),
                              ),
                              Text(
                                '${h.day}',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: isSel ? SalahColors.softGold : SalahColors.champagneGold,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 12),

          // Selected Date Details + Prayer Times
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(selectedHijri.format(), style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: SalahColors.champagneGold)),
                  Text('${_selectedDate.day} ${_months[_selectedDate.month - 1]} ${_selectedDate.year} • ${s.cityName}'),
                  const Divider(height: 18),
                  Wrap(
                    spacing: 14,
                    runSpacing: 6,
                    children: [
                      Text('Sehri/Fajr: ${fmtTime(calc.fajr)}', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12.5)),
                      Text('Sunrise: ${fmtTime(calc.sunrise)}', style: const TextStyle(fontSize: 12.5)),
                      Text('Dhuhr: ${fmtTime(calc.dhuhr)}', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12.5)),
                      Text('Asr: ${fmtTime(calc.asr)}', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12.5)),
                      Text('Iftar/Maghrib: ${fmtTime(calc.maghrib)}', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5)),
                      Text('Isha: ${fmtTime(calc.isha)}', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12.5)),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  const Expanded(child: Text('Moon-Sighting Offset', style: TextStyle(fontWeight: FontWeight.w600))),
                  IconButton(
                    icon: const Icon(Icons.remove_circle_outline),
                    onPressed: () => ref.read(settingsProvider.notifier).update((c) => c.copyWith(hijriOffsetDays: (c.hijriOffsetDays - 1).clamp(-3, 3))),
                  ),
                  Text('${s.hijriOffsetDays >= 0 ? '+' : ''}${s.hijriOffsetDays}d', style: const TextStyle(fontWeight: FontWeight.w800)),
                  IconButton(
                    icon: const Icon(Icons.add_circle_outline),
                    onPressed: () => ref.read(settingsProvider.notifier).update((c) => c.copyWith(hijriOffsetDays: (c.hijriOffsetDays + 1).clamp(-3, 3))),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 14),
          SectionHeader(title: 'Key Islamic Dates'),
          const SizedBox(height: 8),
          ..._events.map((e) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Card(
                  child: ListTile(
                    dense: true,
                    leading: const Icon(Icons.brightness_3_outlined, color: SalahColors.champagneGold, size: 18),
                    title: Text(e.$2, style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text(e.$1),
                  ),
                ),
              )),
        ],
      ),
    );
  }
}
