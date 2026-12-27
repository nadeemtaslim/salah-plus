import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/l10n/app_l10n.dart';
import '../../../core/services/local_db.dart';
import '../../../core/services/settings_provider.dart';
import '../../../core/theme/salah_colors.dart';
import '../../../shared/widgets/luxury_components.dart';
import '../masjid_models.dart';
import '../prayer_calculator.dart';
import '../prayer_providers.dart';

class SalahScreen extends ConsumerStatefulWidget {
  const SalahScreen({super.key});

  @override
  ConsumerState<SalahScreen> createState() => _SalahScreenState();
}

class _SalahScreenState extends ConsumerState<SalahScreen> {
  DateTime _selectedDate = DateTime.now();
  final Map<String, bool> _loggedPrayers = {};
  final Set<String> _mutedPrayers = {};

  static const _monthNames = [
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December',
  ];

  String _dateKey(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  void initState() {
    super.initState();
    _loadLogsFor(_selectedDate);
  }

  Future<void> _loadLogsFor(DateTime d) async {
    final key = _dateKey(d);
    final rows = await LocalDb.instance.queryAll('prayer_logs');
    if (!mounted) return;
    setState(() {
      _loggedPrayers.clear();
      for (final r in rows) {
        if (r['date_key'] == key && r['status'] == 'prayed') {
          _loggedPrayers[r['prayer'].toString()] = true;
        }
      }
    });
  }

  Future<void> _togglePrayerLog(String prayerKey) async {
    final cur = _loggedPrayers[prayerKey] == true;
    final nextVal = !cur;
    setState(() => _loggedPrayers[prayerKey] = nextVal);
    await LocalDb.instance.upsert('prayer_logs', {
      'date_key': _dateKey(_selectedDate),
      'prayer': prayerKey,
      'status': nextVal ? 'prayed' : 'pending',
      'jamaat': 0,
      'updated_at': DateTime.now().millisecondsSinceEpoch,
    }, pk: 'date_key');
  }

  IconData _prayerIcon(String key) => switch (key) {
        'fajr' => Icons.wb_twilight_rounded,
        'sunrise' => Icons.wb_sunny_outlined,
        'dhuhr' => Icons.light_mode_rounded,
        'asr' => Icons.brightness_6_rounded,
        'maghrib' => Icons.nights_stay_outlined,
        'isha' => Icons.dark_mode_rounded,
        _ => Icons.access_time,
      };

  String _fmtShortCountdown(Duration d) {
    final totalMin = d.inMinutes < 0 ? 0 : d.inMinutes;
    final h = totalMin ~/ 60;
    final m = totalMin % 60;
    if (h == 0) return 'in ${m}m';
    return 'in ${h}h ${m}m';
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(settingsProvider);
    final l = AppL10n(s.appLanguage);
    final masjid = ref.watch(selectedMasjidProvider);
    final now = DateTime.now();
    final isToday = _isSameDay(_selectedDate, now);

    final calc = PrayerCalculator.calculate(
      date: _selectedDate,
      latitude: s.latitude,
      longitude: s.longitude,
      utcOffsetHours: s.utcOffsetHours,
      methodId: s.calculationMethod,
      asrSchool: s.asrSchool,
      adjustments: s.prayerMinuteAdjustments,
    );
    final rows = MasjidSchedule.resolveDay(
      date: _selectedDate,
      calc: calc,
      masjid: masjid,
      prayerMode: s.prayerMode,
    );
    final hijri = PrayerCalculator.toHijri(_selectedDate, offsetDays: s.hijriOffsetDays);
    final next = nextPrayerOf(rows, now);
    final isExpired = masjid != null && masjid.isExpiredAt(_selectedDate);

    // 7-day strip starting Sunday of current week containing _selectedDate
    final sundayOffset = _selectedDate.weekday % 7;
    final weekStart = DateTime(_selectedDate.year, _selectedDate.month, _selectedDate.day - sundayOffset);
    final weekDays = List.generate(7, (i) => weekStart.add(Duration(days: i)));
    final dayLetters = ['S', 'M', 'T', 'W', 'T', 'F', 'S'];

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${_selectedDate.day} ${_monthNames[_selectedDate.month - 1]} ${_selectedDate.year}',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            Text(
              hijri.format(),
              style: const TextStyle(fontSize: 12, color: SalahColors.champagneGold, fontWeight: FontWeight.w600),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Full Hijri Calendar (1900–2100)',
            icon: const Icon(Icons.calendar_month_outlined),
            onPressed: () => context.push('/calendar'),
          ),
          IconButton(
            tooltip: 'Sync Alarms',
            icon: const Icon(Icons.alarm_on_outlined),
            onPressed: () async {
              final todayRows = ref.read(todayResolvedProvider);
              final todayHijri = PrayerCalculator.toHijri(now, offsetDays: s.hijriOffsetDays);
              await syncAlarmsAndWidgets(rows: todayRows, settings: s, hijri: todayHijri);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Exact prayer alarms & home widgets synced.')),
                );
              }
            },
          ),
          IconButton(
            tooltip: 'Adhan & Health',
            icon: const Icon(Icons.notifications_active_outlined),
            onPressed: () => context.push('/adhan'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
        children: [
          // Horizontal 7-Day Calendar Strip (like Muslim Pro reference, 100% Free!)
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
              child: Row(
                children: [
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(Icons.chevron_left),
                    onPressed: () {
                      final d = _selectedDate.subtract(const Duration(days: 7));
                      setState(() => _selectedDate = d);
                      _loadLogsFor(d);
                    },
                  ),
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: List.generate(7, (i) {
                        final day = weekDays[i];
                        final selected = _isSameDay(day, _selectedDate);
                        final todayMark = _isSameDay(day, now);
                        return InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () {
                            setState(() => _selectedDate = day);
                            _loadLogsFor(day);
                          },
                          child: Container(
                            width: 36,
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            decoration: BoxDecoration(
                              color: selected ? SalahColors.deepEmerald : Colors.transparent,
                              borderRadius: BorderRadius.circular(14),
                              border: todayMark && !selected
                                  ? Border.all(color: SalahColors.champagneGold)
                                  : null,
                            ),
                            child: Column(
                              children: [
                                Text(
                                  dayLetters[i],
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                    color: selected ? SalahColors.softGold : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${day.day}',
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w800,
                                    color: selected ? Colors.white : null,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(Icons.chevron_right),
                    onPressed: () {
                      final d = _selectedDate.add(const Duration(days: 7));
                      setState(() => _selectedDate = d);
                      _loadLogsFor(d);
                    },
                  ),
                ],
              ),
            ),
          ),

          if (!isToday)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: () {
                    setState(() => _selectedDate = DateTime.now());
                    _loadLogsFor(_selectedDate);
                  },
                  icon: const Icon(Icons.today, size: 16),
                  label: const Text('Back to Today'),
                ),
              ),
            ),

          const SizedBox(height: 8),

          if (isExpired)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Card(
                color: SalahColors.warningAmber.withValues(alpha: 0.12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(color: SalahColors.warningAmber.withValues(alpha: 0.5)),
                ),
                child: ListTile(
                  leading: const Icon(Icons.warning_amber_rounded, color: SalahColors.warningAmber),
                  title: Text(l.tr('timetable_expired'), style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: const Text('Showing calculated Waqt only. Old Jamaat times are NOT silently reused.'),
                  trailing: TextButton(
                    onPressed: () => context.push('/masjid'),
                    child: const Text('Update'),
                  ),
                ),
              ),
            ),

          // Active Mode & Source Banner
          Card(
            color: SalahColors.deepEmerald,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.mosque_outlined, color: SalahColors.champagneGold, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          masjid?.name ?? '${s.cityName}, ${s.stateName}',
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16),
                        ),
                      ),
                      SourceBadge(label: s.prayerMode.toUpperCase(), onDark: true),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${CalculationProfile.byId(s.calculationMethod).name} • ${s.asrSchool == 'hanafi' ? 'Hanafi Asr' : 'Standard Asr'}',
                    style: const TextStyle(color: Color(0xCCFAF9F5), fontSize: 12),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _modeChip(ref, s.prayerMode, 'hybrid', 'Hybrid'),
                      _modeChip(ref, s.prayerMode, 'calculated', 'Calculated'),
                      _modeChip(ref, s.prayerMode, 'manual', 'Manual Masjid'),
                      _modeChip(ref, s.prayerMode, 'verified', 'Verified'),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),
          SectionHeader(
            title: 'Waqt • Azan • Jamaat',
            actionLabel: 'Monthly',
            onAction: () => context.push('/monthly-timetable'),
          ),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
              child: Column(
                children: [
                  Row(
                    children: [
                      const SizedBox(width: 30),
                      Expanded(flex: 3, child: Text('Prayer', style: _hdrStyle(context))),
                      Expanded(flex: 2, child: Text(l.tr('waqt'), style: _hdrStyle(context), textAlign: TextAlign.center)),
                      Expanded(flex: 2, child: Text(l.tr('azan'), style: _hdrStyle(context), textAlign: TextAlign.center)),
                      Expanded(flex: 2, child: Text(l.tr('jamaat'), style: _hdrStyle(context), textAlign: TextAlign.end)),
                      const SizedBox(width: 30),
                    ],
                  ),
                  const Divider(height: 16),
                  ...rows.map((r) {
                    final isNext = isToday && !r.isSunrise && r.key == next.row.key;
                    final prayed = _loggedPrayers[r.key] == true;
                    final muted = _mutedPrayers.contains(r.key);
                    return Container(
                      margin: const EdgeInsets.symmetric(vertical: 3),
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
                      decoration: BoxDecoration(
                        color: isNext ? SalahColors.champagneGold.withValues(alpha: 0.16) : null,
                        borderRadius: BorderRadius.circular(14),
                        border: isNext ? Border.all(color: SalahColors.champagneGold.withValues(alpha: 0.65)) : null,
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              if (!r.isSunrise)
                                InkWell(
                                  borderRadius: BorderRadius.circular(99),
                                  onTap: () => _togglePrayerLog(r.key),
                                  child: Padding(
                                    padding: const EdgeInsets.only(right: 6),
                                    child: Icon(
                                      prayed ? Icons.check_circle_rounded : Icons.circle_outlined,
                                      size: 21,
                                      color: prayed ? SalahColors.successJade : SalahColors.champagneGold.withValues(alpha: 0.7),
                                    ),
                                  ),
                                )
                              else
                                const SizedBox(width: 27),
                              Expanded(
                                flex: 3,
                                child: Row(
                                  children: [
                                    Icon(_prayerIcon(r.key), size: 15, color: SalahColors.champagneGold),
                                    const SizedBox(width: 5),
                                    Flexible(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            r.label,
                                            style: TextStyle(fontWeight: isNext ? FontWeight.w800 : FontWeight.w600, fontSize: 13),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          if (isNext)
                                            Text(
                                              _fmtShortCountdown(next.remaining),
                                              style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: SalahColors.champagneGold),
                                            ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Expanded(
                                flex: 2,
                                child: Text(fmtTime(r.waqt), textAlign: TextAlign.center, style: const TextStyle(fontSize: 12)),
                              ),
                              Expanded(
                                flex: 2,
                                child: Text(r.isSunrise ? '' : fmtTime(r.azan), textAlign: TextAlign.center, style: const TextStyle(fontSize: 12)),
                              ),
                              Expanded(
                                flex: 2,
                                child: Text(
                                  r.isSunrise ? '' : fmtTime(r.jamaat),
                                  textAlign: TextAlign.end,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: r.jamaat != null ? FontWeight.w700 : FontWeight.w400,
                                  ),
                                ),
                              ),
                              if (!r.isSunrise)
                                IconButton(
                                  visualDensity: VisualDensity.compact,
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                                  icon: Icon(
                                    muted ? Icons.notifications_off_outlined : Icons.notifications_active_outlined,
                                    size: 16,
                                    color: muted ? Colors.grey : SalahColors.champagneGold,
                                  ),
                                  onPressed: () => setState(() {
                                    if (muted) {
                                      _mutedPrayers.remove(r.key);
                                    } else {
                                      _mutedPrayers.add(r.key);
                                    }
                                  }),
                                )
                              else
                                const SizedBox(width: 28),
                            ],
                          ),
                          if (r.khutbah != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 4, left: 28),
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: Text('Khutbah: ${fmtTime(r.khutbah)}', style: const TextStyle(fontSize: 11, color: SalahColors.champagneGold)),
                              ),
                            ),
                        ],
                      ),
                    );
                  }),
                  const Divider(height: 16),
                  Row(
                    children: [
                      Expanded(child: SourceBadge(label: rows.first.sourceLabel, warning: isExpired)),
                      TextButton(
                        onPressed: () => context.push('/tracker'),
                        child: const Text('Full Tracker →', style: TextStyle(fontSize: 12)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),
          SectionHeader(title: 'Masjid Tools & Setup'),
          const SizedBox(height: 8),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 2.35,
            children: [
              _toolTile(context, Icons.mosque, 'My Masjid', 'Manage schedules', () => context.push('/masjid')),
              _toolTile(context, Icons.document_scanner_outlined, 'Timetable Scanner', 'OCR & verify', () => context.push('/timetable-scanner')),
              _toolTile(context, Icons.edit_calendar_outlined, 'Manual Editor', 'Jummah & Eid', () => context.push('/manual-timetable')),
              _toolTile(context, Icons.compare_arrows, 'Compare Times', 'Calc vs Masjid', () => context.push('/prayer-comparison')),
              _toolTile(context, Icons.explore_outlined, 'Qibla Finder', 'Compass & dist', () => context.push('/qibla')),
              _toolTile(context, Icons.notifications_active_outlined, 'Adhan & Health', 'Test & fix alerts', () => context.push('/adhan')),
            ],
          ),

          const SizedBox(height: 16),
          SectionHeader(title: 'Voluntary Windows & Night Division'),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  _infoRow('Sehri / Imsak (10m safety)', fmtTime(calc.imsak)),
                  _infoRow('Ishraq (~15m post-sunrise)', fmtTime(calc.ishraq)),
                  _infoRow('Duha / Chasht (mid-morning)', fmtTime(calc.duha)),
                  _infoRow('Solar Noon (Zawal)', fmtTime(calc.solarNoon)),
                  _infoRow('Islamic Midnight', fmtTime(calc.islamicMidnight)),
                  _infoRow('Last Third (Tahajjud)', fmtTime(calc.lastThird)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Note: Voluntary windows (Ishraq, Duha, Zawal, Last Third) are astronomical points; avoid voluntary prayers during sunrise, exact solar noon (Zawal), and sunset.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  TextStyle _hdrStyle(BuildContext context) => TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
      );

  Widget _modeChip(WidgetRef ref, String current, String mode, String label) {
    final active = current == mode;
    return ChoiceChip(
      showCheckmark: active,
      checkmarkColor: SalahColors.deepEmerald,
      label: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: active ? SalahColors.deepEmerald : SalahColors.ivoryWhite,
        ),
      ),
      selected: active,
      selectedColor: SalahColors.champagneGold,
      backgroundColor: const Color(0xFF0A4D3C),
      color: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return SalahColors.champagneGold;
        return const Color(0xFF0B4F3E);
      }),
      side: BorderSide(
        color: active ? SalahColors.champagneGold : SalahColors.champagneGold.withValues(alpha: 0.45),
        width: 1.2,
      ),
      onSelected: (_) => ref.read(settingsProvider.notifier).update((c) => c.copyWith(prayerMode: mode)),
    );
  }

  Widget _toolTile(BuildContext context, IconData icon, String title, String sub, VoidCallback onTap) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              Icon(icon, color: SalahColors.champagneGold, size: 22),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13), maxLines: 1, overflow: TextOverflow.ellipsis),
                    Text(sub, style: Theme.of(context).textTheme.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoRow(String k, String v) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(
          children: [
            Expanded(child: Text(k, style: const TextStyle(fontSize: 13))),
            Text(v, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
          ],
        ),
      );
}
