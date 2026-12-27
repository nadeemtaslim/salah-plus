import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/services/local_db.dart';
import '../../core/services/native_bridge.dart';
import '../../core/services/settings_provider.dart';
import 'masjid_models.dart';
import 'prayer_calculator.dart';

class SavedMasjidsNotifier extends StateNotifier<List<MasjidSchedule>> {
  SavedMasjidsNotifier() : super(const []) {
    load();
  }

  Future<void> load() async {
    final rows = await LocalDb.instance.queryAll('saved_masjids',
        orderBy: 'updated_at DESC');
    state = rows.map(MasjidSchedule.fromDbRow).toList();
  }

  Future<void> save(MasjidSchedule masjid) async {
    await LocalDb.instance.upsert('saved_masjids', masjid.toDbRow());
    await load();
  }

  Future<void> remove(String id) async {
    await LocalDb.instance.deleteByKey('saved_masjids', 'id', id);
    await load();
  }
}

final savedMasjidsProvider =
    StateNotifierProvider<SavedMasjidsNotifier, List<MasjidSchedule>>((ref) {
  return SavedMasjidsNotifier();
});

final selectedMasjidProvider = Provider<MasjidSchedule?>((ref) {
  final settings = ref.watch(settingsProvider);
  final list = ref.watch(savedMasjidsProvider);
  if (settings.selectedMasjidId == null) return null;
  for (final m in list) {
    if (m.id == settings.selectedMasjidId) return m;
  }
  return null;
});

final todayCalculatedProvider = Provider<CalculatedDayTimes>((ref) {
  final s = ref.watch(settingsProvider);
  return PrayerCalculator.calculate(
    date: DateTime.now(),
    latitude: s.latitude,
    longitude: s.longitude,
    utcOffsetHours: s.utcOffsetHours,
    methodId: s.calculationMethod,
    asrSchool: s.asrSchool,
    adjustments: s.prayerMinuteAdjustments,
  );
});

final todayResolvedProvider = Provider<List<ResolvedPrayerRow>>((ref) {
  final s = ref.watch(settingsProvider);
  final calc = ref.watch(todayCalculatedProvider);
  final masjid = ref.watch(selectedMasjidProvider);
  return MasjidSchedule.resolveDay(
    date: DateTime.now(),
    calc: calc,
    masjid: masjid,
    prayerMode: s.prayerMode,
  );
});

String fmtTime(DateTime? dt) {
  if (dt == null) return '—';
  final h = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
  final m = dt.minute.toString().padLeft(2, '0');
  final suf = dt.hour < 12 ? 'AM' : 'PM';
  return '$h:$m $suf';
}

String fmtHHMM(DateTime dt) =>
    '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';

/// Finds next upcoming prayer row (excluding sunrise) and countdown duration.
({ResolvedPrayerRow row, Duration remaining, bool isTomorrow}) nextPrayerOf(
  List<ResolvedPrayerRow> rows,
  DateTime now,
) {
  final obligatory = rows.where((r) => !r.isSunrise).toList();
  for (final r in obligatory) {
    final target = r.waqt ?? r.azan ?? r.jamaat;
    if (target != null && target.isAfter(now)) {
      return (row: r, remaining: target.difference(now), isTomorrow: false);
    }
  }
  final fajr = obligatory.first;
  final tomorrow = (fajr.waqt ?? now).add(const Duration(days: 1));
  return (row: fajr, remaining: tomorrow.difference(now), isTomorrow: true);
}

/// Syncs upcoming exact alarms and Android Home Screen Widgets.
Future<void> syncAlarmsAndWidgets({
  required List<ResolvedPrayerRow> rows,
  required AppSettings settings,
  required HijriDate hijri,
  String? dailyVerseText,
  String? dailyVerseRef,
}) async {
  final now = DateTime.now();
  final alarms = <Map<String, dynamic>>[];
  var id = 1001;
  final leaveOffset = settings.walkMinutesToMasjid + settings.prepMinutesToMasjid;

  for (final r in rows) {
    if (r.isSunrise) continue;
    final waqt = r.waqt;
    if (waqt != null && waqt.isAfter(now)) {
      alarms.add({
        'id': id++,
        'triggerAtMs': waqt.millisecondsSinceEpoch,
        'title': '${r.label} Waqt Has Begun',
        'body': '${settings.cityName} • ${fmtTime(waqt)} (${r.sourceLabel})',
        'channel': 'waqt_channel',
        'vibrate': true,
      });
    }
    final azan = r.azan;
    if (azan != null && azan.isAfter(now) && azan != waqt) {
      alarms.add({
        'id': id++,
        'triggerAtMs': azan.millisecondsSinceEpoch,
        'title': '${r.label} Azan',
        'body': 'Local masjid Azan at ${fmtTime(azan)}',
        'channel': 'adhan_channel',
        'vibrate': true,
      });
    }
    final jamaat = r.jamaat;
    if (jamaat != null && jamaat.isAfter(now)) {
      final leaveAt = jamaat.subtract(Duration(minutes: leaveOffset));
      if (leaveAt.isAfter(now)) {
        alarms.add({
          'id': id++,
          'triggerAtMs': leaveAt.millisecondsSinceEpoch,
          'title': 'Leave for ${r.label} Jamaat',
          'body':
              'Jamaat at ${fmtTime(jamaat)} (${settings.walkMinutesToMasjid}m walk + ${settings.prepMinutesToMasjid}m prep)',
          'channel': 'waqt_channel',
          'vibrate': true,
        });
      }
    }
  }

  await NativeBridge.scheduleAlarms(alarms);

  final next = nextPrayerOf(rows, now);
  final summary = rows
      .where((r) => !r.isSunrise)
      .map((r) =>
          '${r.label.padRight(8)}  W:${fmtTime(r.waqt)}  J:${fmtTime(r.jamaat)}')
      .join('\n');

  await NativeBridge.updateWidgets({
    'nextPrayer': next.row.label,
    'nextTime':
        '${fmtTime(next.row.waqt)}  •  J: ${fmtTime(next.row.jamaat)}',
    'hijriDate': hijri.format(),
    'locationLabel': settings.cityName,
    'timetableTitle': 'SALAH PLUS • ${settings.cityName.toUpperCase()}',
    'timetableBody': summary,
    if (dailyVerseText != null) 'dailyVerseText': dailyVerseText,
    if (dailyVerseRef != null) 'dailyVerseRef': dailyVerseRef,
  });
}
