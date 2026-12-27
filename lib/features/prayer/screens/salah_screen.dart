import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/l10n/app_l10n.dart';
import '../../../core/services/settings_provider.dart';
import '../../../core/theme/salah_colors.dart';
import '../../../shared/widgets/luxury_components.dart';
import '../prayer_calculator.dart';
import '../prayer_providers.dart';

class SalahScreen extends ConsumerWidget {
  const SalahScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsProvider);
    final l = AppL10n(s.appLanguage);
    final calc = ref.watch(todayCalculatedProvider);
    final rows = ref.watch(todayResolvedProvider);
    final masjid = ref.watch(selectedMasjidProvider);
    final hijri = PrayerCalculator.toHijri(DateTime.now(), offsetDays: s.hijriOffsetDays);
    final next = nextPrayerOf(rows, DateTime.now());
    final isExpired = masjid != null && masjid.isExpiredAt(DateTime.now());

    return Scaffold(
      appBar: AppBar(
        title: Text(l.tr('nav_salah')),
        actions: [
          IconButton(
            tooltip: 'Sync Alarms',
            icon: const Icon(Icons.alarm_on_outlined),
            onPressed: () async {
              await syncAlarmsAndWidgets(rows: rows, settings: s, hijri: hijri);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Exact prayer alarms & home widgets synced.')),
                );
              }
            },
          ),
          IconButton(
            tooltip: 'Adhan & Notification Health',
            icon: const Icon(Icons.notifications_active_outlined),
            onPressed: () => context.push('/adhan'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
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
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: SalahColors.champagneGold.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Text(
                          s.prayerMode.toUpperCase(),
                          style: const TextStyle(color: SalahColors.softGold, fontSize: 10, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${hijri.format()} • ${CalculationProfile.byId(s.calculationMethod).name} • ${s.asrSchool == 'hanafi' ? 'Hanafi Asr' : 'Standard Asr'}',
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
          SectionHeader(title: 'Waqt • Azan • Jamaat', actionLabel: 'Monthly', onAction: () => context.push('/monthly-timetable')),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(flex: 3, child: Text('Prayer', style: _hdrStyle(context))),
                      Expanded(flex: 2, child: Text(l.tr('waqt'), style: _hdrStyle(context), textAlign: TextAlign.center)),
                      Expanded(flex: 2, child: Text(l.tr('azan'), style: _hdrStyle(context), textAlign: TextAlign.center)),
                      Expanded(flex: 2, child: Text(l.tr('jamaat'), style: _hdrStyle(context), textAlign: TextAlign.end)),
                    ],
                  ),
                  const Divider(height: 16),
                  ...rows.map((r) {
                    final isNext = !r.isSunrise && r.key == next.row.key;
                    return Container(
                      margin: const EdgeInsets.symmetric(vertical: 2),
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                      decoration: BoxDecoration(
                        color: isNext ? SalahColors.champagneGold.withValues(alpha: 0.16) : null,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                flex: 3,
                                child: Row(
                                  children: [
                                    if (isNext)
                                      Container(
                                        width: 6,
                                        height: 6,
                                        margin: const EdgeInsets.only(right: 6),
                                        decoration: const BoxDecoration(color: SalahColors.champagneGold, shape: BoxShape.circle),
                                      ),
                                    Flexible(
                                      child: Text(
                                        r.label,
                                        style: TextStyle(fontWeight: isNext ? FontWeight.w700 : FontWeight.w600),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Expanded(
                                flex: 2,
                                child: Text(fmtTime(r.waqt), textAlign: TextAlign.center, style: const TextStyle(fontSize: 12.5)),
                              ),
                              Expanded(
                                flex: 2,
                                child: Text(r.isSunrise ? '' : fmtTime(r.azan), textAlign: TextAlign.center, style: const TextStyle(fontSize: 12.5)),
                              ),
                              Expanded(
                                flex: 2,
                                child: Text(
                                  r.isSunrise ? '' : fmtTime(r.jamaat),
                                  textAlign: TextAlign.end,
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: r.jamaat != null ? FontWeight.w700 : FontWeight.w400,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (r.khutbah != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: Text('Khutbah: ${fmtTime(r.khutbah)}', style: TextStyle(fontSize: 11, color: SalahColors.champagneGold)),
                              ),
                            ),
                        ],
                      ),
                    );
                  }),
                  const Divider(height: 16),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: SourceBadge(
                      label: rows.first.sourceLabel,
                      warning: isExpired,
                    ),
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
