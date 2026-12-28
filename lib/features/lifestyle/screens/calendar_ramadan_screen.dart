import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/settings_provider.dart';
import '../../../core/services/share_helper.dart';
import '../../../core/theme/salah_colors.dart';
import '../../../shared/widgets/luxury_components.dart';
import '../../prayer/prayer_calculator.dart';
import '../../prayer/prayer_providers.dart';

/// Full Interactive Islamic (Hijri + Gregorian) Calendar for ANY year (1900–2100)
/// with Month Significance, "This Day in Islamic History", Prayer Times & Share!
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

  // Authentic significance of all 12 Hijri months (no fabricated traditions)
  static const _monthSignificance = <int, String>{
    1: 'Muharram — First month of the Hijri year and one of the four sacred months (Al-Ashhur al-Hurum). Fasting on Ashura (10th) alongside the 9th or 11th is a recommended Sunnah.',
    2: 'Safar — Second month of the Islamic calendar. Islam rejects superstitions about Safar; all days belong to Allah and are blessed through gratitude and obedience.',
    3: "Rabi' al-Awwal — Third month, historically known for the birth of Prophet Muhammad ﷺ, the Hijrah migration to Madinah, and the founding of Masjid an-Nabawi.",
    4: "Rabi' al-Thani — Fourth month of the Hijri year, a time to continue consistency in daily Salah, Quran reflection, and service to family and community.",
    5: 'Jumada al-Ula — Fifth month of the Islamic calendar, reminding believers to maintain spiritual steadiness throughout the year.',
    6: 'Jumada al-Thani — Sixth month of the Islamic year, halfway through the lunar cycle — a good moment to review charity and personal goals.',
    7: 'Rajab — Seventh month and one of the four sacred months. Preparation for Ramadan begins with heightened humility, avoiding injustice, and sincere Istighfar.',
    8: "Sha'ban — Eighth month in which Prophet Muhammad ﷺ fasted frequently in anticipation of Ramadan (Sahih al-Bukhari 1969).",
    9: 'Ramadan — Ninth and holiest month: the revelation of the Holy Quran began in Ramadan. Obligatory fasting, nightly Taraweeh, charity, and seeking Laylat al-Qadr.',
    10: 'Shawwal — Tenth month beginning with Eid-ul-Fitr (1st Shawwal). Fasting six optional days in Shawwal carries great reward (Sahih Muslim 1164).',
    11: "Dhu al-Qi'dah — Eleventh month and one of the four sacred months, historically the month of truce and preparation for the Hajj pilgrimage.",
    12: 'Dhu al-Hijjah — Twelfth sacred month containing the best 10 days of the year, the Day of Arafah (9th), Eid-ul-Adha (10th), and the rites of Hajj.',
  };

  // Documented notable Hijri dates in Islamic history
  static String _historyForHijri(int month, int day, DateTime greg) {
    final key = '$month-$day';
    const map = <String, String>{
      '1-1': 'Islamic New Year — marks the Hijrah era established by Caliph Umar ibn al-Khattab (RA) beginning from the migration of Prophet Muhammad ﷺ to Madinah (622 CE).',
      '1-9': "Tasu'a — Recommended to fast alongside the 10th of Muharram (Sahih Muslim 1134).",
      '1-10': 'Day of Ashura — Allah saved Prophet Musa (AS) and his people from Pharaoh. Fasting on this day is a strong Sunnah (Sahih al-Bukhari 2004).',
      '3-12': "12 Rabi' al-Awwal — Widely remembered in Muslim history for both the birth and passing of Prophet Muhammad ﷺ.",
      '7-27': "27 Rajab — Commonly commemorated as Isra wal-Mi'raj (the Night Journey to Masjid Al-Aqsa and gifting of the five daily prayers; exact date debated among scholars).",
      '8-15': "15 Sha'ban (Middle of Sha'ban) — Historically noted as a night for personal reflection and sincere forgiveness; continue steady worship.",
      '9-1': 'First Day of Ramadan — Beginning of the blessed month of fasting, mercy, and Quranic devotion (subject to local moon sighting).',
      '9-17': 'Battle of Badr (17 Ramadan, 2 AH) — Decisive turning point in early Islamic history where 313 believers stood firm with sincere Dua.',
      '9-20': 'Conquest of Makkah / Fath Makkah (20 Ramadan, 8 AH) — Prophet Muhammad ﷺ entered Makkah humbly and forgave former enemies.',
      '9-21': 'Odd Night of the Last 10 Nights of Ramadan — Seek Laylat al-Qadr through Tahajjud, Quran, and sincere Dua.',
      '9-23': 'Odd Night of the Last 10 Nights of Ramadan — Seek Laylat al-Qadr with extra devotion and charity.',
      '9-25': 'Odd Night of the Last 10 Nights of Ramadan — Seek Laylat al-Qadr.',
      '9-27': '27th Night of Ramadan — Widely hoped to coincide with Laylat al-Qadr (Night of Decree), better than a thousand months (Quran 97:3).',
      '9-29': 'Final Odd Night of Ramadan — Prepare Zakat al-Fitr and look for the Shawwal crescent.',
      '10-1': 'Eid-ul-Fitr — Festival of breaking the fast, gratitude, charity (Zakat al-Fitr), and congregational Eid prayer (subject to moon sighting).',
      '12-8': 'Day of Tarwiyah — First day of the Hajj rites as pilgrims proceed to Mina.',
      '12-9': 'Day of Arafah — The pinnacle of Hajj and the best day of the year. Fasting for non-pilgrims expiates two years of minor sins (Sahih Muslim 1162).',
      '12-10': 'Eid-ul-Adha — Commemorates the unwavering devotion of Prophet Ibrahim (AS) and Ismail (AS), celebrated with Eid Salah and Qurbani.',
    };
    if (map.containsKey(key)) return map[key]!;
    final notes = <String>[];
    if (day == 13 || day == 14 || day == 15) {
      notes.add('Ayyam al-Beed (White Day) — Sunnah voluntary fasting day.');
    }
    if (greg.weekday == DateTime.monday || greg.weekday == DateTime.thursday) {
      notes.add('${greg.weekday == DateTime.monday ? "Monday" : "Thursday"} — Sunnah voluntary fasting day.');
    }
    if (greg.weekday == DateTime.friday) {
      notes.add('Jummah (Friday) — Read Surah Al-Kahf, send abundant Salawat, and attend Jummah prayer.');
    }
    if (notes.isEmpty) {
      return 'No major singular historical commemoration verified for this Hijri date. Use today for punctual Salah, Quran reading, and steady Dhikr.';
    }
    return notes.join('\n');
  }

  static const _events = [
    ('1 Muharram', 'Islamic New Year'),
    ('10 Muharram', 'Day of Ashura'),
    ('12 Rabi al-Awwal', 'Rabi al-Awwal observance'),
    ('1 Ramadan', 'First Day of Ramadan (moon sighting)'),
    ('17 Ramadan', 'Battle of Badr (2 AH)'),
    ('20 Ramadan', 'Conquest of Makkah (8 AH)'),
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
    final leadingBlanks = firstDay.weekday % 7;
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
    final historyNote = _historyForHijri(selectedHijri.month, selectedHijri.day, _selectedDate);
    final monthSig = _monthSignificance[selectedHijri.month] ?? '';

    return Scaffold(
      appBar: AppBar(
        title: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: const Text('Full Islamic Calendar')),
        actions: [
          IconButton(
            tooltip: 'Share Selected Date & History',
            icon: const Icon(Icons.share_outlined, color: SalahColors.champagneGold),
            onPressed: () => ShareHelper.shareText(
              title: '${selectedHijri.format()} (${_selectedDate.day} ${_months[_selectedDate.month - 1]} ${_selectedDate.year})',
              body: 'Month Significance:\n$monthSig\n\nOn This Day:\n$historyNote\n\n'
                  'Prayer Times (${s.cityName}):\n'
                  'Fajr: ${fmtTime(calc.fajr)} | Sunrise: ${fmtTime(calc.sunrise)} | Dhuhr: ${fmtTime(calc.dhuhr)} | '
                  'Asr: ${fmtTime(calc.asr)} | Maghrib: ${fmtTime(calc.maghrib)} | Isha: ${fmtTime(calc.isha)}',
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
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
                              Text('$day', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: isSel ? Colors.white : null)),
                              Text('${h.day}', style: TextStyle(fontSize: 10, color: isSel ? SalahColors.softGold : SalahColors.champagneGold, fontWeight: FontWeight.w600)),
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

          // Selected Date History & Month Significance Card
          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: BorderSide(color: SalahColors.champagneGold.withValues(alpha: 0.55)),
            ),
            child: Padding(
              padding: const EdgeInsets.all(15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.history_edu_outlined, color: SalahColors.champagneGold, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          selectedHijri.format(),
                          style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: SalahColors.champagneGold),
                        ),
                      ),
                      SourceBadge(label: selectedHijri.monthName),
                    ],
                  ),
                  Text('${_selectedDate.day} ${_months[_selectedDate.month - 1]} ${_selectedDate.year} • ${s.cityName}'),
                  const Divider(height: 18),
                  const Text('ON THIS DAY IN ISLAMIC HISTORY',
                      style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: SalahColors.champagneGold, letterSpacing: 1.0)),
                  const SizedBox(height: 4),
                  Text(historyNote, style: const TextStyle(fontSize: 13.5, height: 1.5)),
                  const SizedBox(height: 10),
                  const Text('SIGNIFICANCE OF THIS HIJRI MONTH',
                      style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: SalahColors.champagneGold, letterSpacing: 1.0)),
                  const SizedBox(height: 4),
                  Text(monthSig, style: const TextStyle(fontSize: 13, height: 1.48)),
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
          const SectionHeader(title: 'Key Islamic Dates'),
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
