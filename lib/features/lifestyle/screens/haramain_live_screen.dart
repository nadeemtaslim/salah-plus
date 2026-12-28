import 'dart:async';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/theme/salah_colors.dart';
import '../../prayer/prayer_calculator.dart';
import '../../prayer/prayer_providers.dart';

class HaramainLiveScreen extends StatefulWidget {
  const HaramainLiveScreen({super.key});

  @override
  State<HaramainLiveScreen> createState() => _HaramainLiveScreenState();
}

class _HaramainLiveScreenState extends State<HaramainLiveScreen> {
  Timer? _t;
  DateTime _nowUtc = DateTime.now().toUtc();

  @override
  void initState() {
    super.initState();
    _t = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _nowUtc = DateTime.now().toUtc());
    });
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  Future<void> _openOfficial(String url) async {
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final ksa = _nowUtc.add(const Duration(hours: 3));
    final makkahTimes = PrayerCalculator.calculate(
      date: ksa,
      latitude: 21.4225,
      longitude: 39.8262,
      utcOffsetHours: 3.0,
      methodId: 'ummAlQura',
      asrSchool: 'standard',
    );
    final madinahTimes = PrayerCalculator.calculate(
      date: ksa,
      latitude: 24.4672,
      longitude: 39.6111,
      utcOffsetHours: 3.0,
      methodId: 'ummAlQura',
      asrSchool: 'standard',
    );
    final ksaClock =
        '${ksa.hour.toString().padLeft(2, '0')}:${ksa.minute.toString().padLeft(2, '0')}:${ksa.second.toString().padLeft(2, '0')} AST';

    return Scaffold(
      appBar: AppBar(title: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: const Text('Makkah & Madinah Live'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: SalahColors.champagneGold.withValues(alpha: 0.14),
            child: const Padding(
              padding: EdgeInsets.all(12),
              child: Text(
                'Official links only — Salah Plus never redistributes unauthorized live streams. Haram clocks use Saudi time (AST UTC+3) and do NOT affect your local prayer notifications.',
                style: TextStyle(fontSize: 12.5),
              ),
            ),
          ),
          const SizedBox(height: 14),
          _haramCard(
            title: 'Masjid Al-Haram, Makkah',
            clock: ksaClock,
            times: makkahTimes,
            url: 'https://www.youtube.com/results?search_query=Saudi+Quran+TV+Live+Makkah+Official',
            btnLabel: 'Open Official Makkah Broadcast',
          ),
          const SizedBox(height: 14),
          _haramCard(
            title: 'Masjid An-Nabawi, Madinah',
            clock: ksaClock,
            times: madinahTimes,
            url: 'https://www.youtube.com/results?search_query=Saudi+Sunnah+TV+Live+Madinah+Official',
            btnLabel: 'Open Official Madinah Broadcast',
          ),
          const SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: () => _openOfficial('https://haramainrecordings.com'),
            icon: const Icon(Icons.headphones_outlined),
            label: const Text('Official Haramain Recordings Archive'),
          ),
        ],
      ),
    );
  }

  Widget _haramCard({
    required String title,
    required String clock,
    required CalculatedDayTimes times,
    required String url,
    required String btnLabel,
  }) =>
      Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: const LinearGradient(colors: [SalahColors.deepEmerald, SalahColors.royalEmerald]),
          border: Border.all(color: SalahColors.champagneGold.withValues(alpha: 0.45)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.mosque_outlined, color: SalahColors.champagneGold),
                const SizedBox(width: 8),
                Expanded(child: Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16))),
                Text(clock, style: const TextStyle(color: SalahColors.softGold, fontWeight: FontWeight.w700, fontSize: 12)),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              'Fajr ${fmtHHMM(times.fajr)} • Dhuhr ${fmtHHMM(times.dhuhr)} • Asr ${fmtHHMM(times.asr)} • Maghrib ${fmtHHMM(times.maghrib)} • Isha ${fmtHHMM(times.isha)}',
              style: const TextStyle(color: Color(0xDDFAF9F5), fontSize: 12),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: () => _openOfficial(url),
              icon: const Icon(Icons.open_in_new, size: 18),
              label: Text(btnLabel),
            ),
          ],
        ),
      );
}
