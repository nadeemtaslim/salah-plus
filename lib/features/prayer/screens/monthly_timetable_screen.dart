import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import '../../../core/services/settings_provider.dart';
import '../../../core/theme/salah_colors.dart';
import '../prayer_calculator.dart';
import '../prayer_providers.dart';

class MonthlyTimetableScreen extends ConsumerWidget {
  const MonthlyTimetableScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsProvider);
    final now = DateTime.now();
    final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
    final rows = List.generate(daysInMonth, (i) {
      final d = DateTime(now.year, now.month, i + 1);
      final c = PrayerCalculator.calculate(
        date: d,
        latitude: s.latitude,
        longitude: s.longitude,
        utcOffsetHours: s.utcOffsetHours,
        methodId: s.calculationMethod,
        asrSchool: s.asrSchool,
        adjustments: s.prayerMinuteAdjustments,
      );
      return (d: d, h: PrayerCalculator.toHijri(d, offsetDays: s.hijriOffsetDays), c: c);
    });

    return Scaffold(
      appBar: AppBar(
        title: Text('${s.cityName} • ${now.month}/${now.year}'),
        actions: [
          IconButton(
            tooltip: 'Share timetable',
            icon: const Icon(Icons.share_outlined),
            onPressed: () {
              final buf = StringBuffer('SALAH PLUS — ${s.cityName} (${now.month}/${now.year})\nMethod: ${s.calculationMethod.toUpperCase()} / ${s.asrSchool}\nDate | Fajr | Sunrise | Dhuhr | Asr | Maghrib | Isha\n');
              for (final r in rows) {
                buf.writeln('${r.d.day}/${r.d.month} | ${fmtHHMM(r.c.fajr)} | ${fmtHHMM(r.c.sunrise)} | ${fmtHHMM(r.c.dhuhr)} | ${fmtHHMM(r.c.asr)} | ${fmtHHMM(r.c.maghrib)} | ${fmtHHMM(r.c.isha)}');
              }
              Share.share(buf.toString());
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(12),
          child: DataTable(
            headingRowColor: WidgetStateProperty.all(SalahColors.royalEmerald),
            headingTextStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12),
            dataTextStyle: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurface),
            columnSpacing: 16,
            columns: const [
              DataColumn(label: Text('Day')),
              DataColumn(label: Text('Hijri')),
              DataColumn(label: Text('Fajr')),
              DataColumn(label: Text('Sunrise')),
              DataColumn(label: Text('Dhuhr')),
              DataColumn(label: Text('Asr')),
              DataColumn(label: Text('Maghrib')),
              DataColumn(label: Text('Isha')),
            ],
            rows: rows.map((r) {
              final today = r.d.day == now.day;
              return DataRow(
                color: today ? WidgetStateProperty.all(SalahColors.champagneGold.withValues(alpha: 0.2)) : null,
                cells: [
                  DataCell(Text('${r.d.day}', style: TextStyle(fontWeight: today ? FontWeight.w800 : FontWeight.w500))),
                  DataCell(Text('${r.h.day} ${r.h.monthName.split(' ').first}')),
                  DataCell(Text(fmtHHMM(r.c.fajr))),
                  DataCell(Text(fmtHHMM(r.c.sunrise))),
                  DataCell(Text(fmtHHMM(r.c.dhuhr))),
                  DataCell(Text(fmtHHMM(r.c.asr))),
                  DataCell(Text(fmtHHMM(r.c.maghrib))),
                  DataCell(Text(fmtHHMM(r.c.isha))),
                ],
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}
