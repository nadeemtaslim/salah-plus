import 'dart:convert';
import 'prayer_calculator.dart';

/// Strict separation of Waqt, Azan, Jamaat, Khutbah, and Prayer End.
class ResolvedPrayerRow {
  final String key; // fajr, sunrise, dhuhr, asr, maghrib, isha
  final String label;
  final DateTime? waqt;
  final DateTime? azan;
  final DateTime? jamaat;
  final DateTime? khutbah;
  final DateTime? prayerEnd;
  final String sourceLabel;
  final bool isSunrise;
  final bool isExpiredFallback;

  const ResolvedPrayerRow({
    required this.key,
    required this.label,
    this.waqt,
    this.azan,
    this.jamaat,
    this.khutbah,
    this.prayerEnd,
    required this.sourceLabel,
    this.isSunrise = false,
    this.isExpiredFallback = false,
  });

  DateTime? get primaryAlertTime => jamaat ?? azan ?? waqt;
}

/// Time slot saved as HH:mm (24h). Null means NOT provided — never fabricated!
class MasjidPrayerEntry {
  final String? waqt;
  final String? azan;
  final String? jamaat;
  final int? jamaatMinutesAfterAzan;

  const MasjidPrayerEntry({
    this.waqt,
    this.azan,
    this.jamaat,
    this.jamaatMinutesAfterAzan,
  });

  Map<String, dynamic> toJson() => {
        if (waqt != null) 'waqt': waqt,
        if (azan != null) 'azan': azan,
        if (jamaat != null) 'jamaat': jamaat,
        if (jamaatMinutesAfterAzan != null)
          'jamaat_offset': jamaatMinutesAfterAzan,
      };

  factory MasjidPrayerEntry.fromJson(Map<String, dynamic> j) =>
      MasjidPrayerEntry(
        waqt: j['waqt'] as String?,
        azan: j['azan'] as String?,
        jamaat: j['jamaat'] as String?,
        jamaatMinutesAfterAzan: (j['jamaat_offset'] as num?)?.toInt(),
      );
}

class JummahSession {
  final String label;
  final String? khutbah;
  final String? jamaat;

  const JummahSession({required this.label, this.khutbah, this.jamaat});

  Map<String, dynamic> toJson() => {
        'label': label,
        'khutbah': khutbah,
        'jamaat': jamaat,
      };

  factory JummahSession.fromJson(Map<String, dynamic> j) => JummahSession(
        label: j['label'] ?? 'Jummah',
        khutbah: j['khutbah'] as String?,
        jamaat: j['jamaat'] as String?,
      );
}

class MasjidSchedule {
  final String id;
  final String name;
  final String address;
  final String city;
  final String role; // home, office, travel
  final bool verified;
  final String sourceType; // override, verified, imported, recurring
  final DateTime? validFrom;
  final DateTime? validUntil;
  final DateTime updatedAt;
  final Map<String, MasjidPrayerEntry> daily;
  final List<JummahSession> jummahSessions;
  final String? notes;
  final String? eidFitrTime;
  final String? eidAdhaTime;

  const MasjidSchedule({
    required this.id,
    required this.name,
    required this.address,
    required this.city,
    this.role = 'home',
    this.verified = false,
    this.sourceType = 'recurring',
    this.validFrom,
    this.validUntil,
    required this.updatedAt,
    required this.daily,
    this.jummahSessions = const [],
    this.notes,
    this.eidFitrTime,
    this.eidAdhaTime,
  });

  bool isExpiredAt(DateTime date) {
    if (validUntil == null) return false;
    final day = DateTime(date.year, date.month, date.day);
    final end = DateTime(validUntil!.year, validUntil!.month, validUntil!.day);
    return day.isAfter(end);
  }

  Map<String, dynamic> toDbRow() => {
        'id': id,
        'name': name,
        'address': address,
        'city': city,
        'role': role,
        'verified': verified ? 1 : 0,
        'valid_from': validFrom?.toIso8601String(),
        'valid_until': validUntil?.toIso8601String(),
        'schedule_json': jsonEncode({
          'source_type': sourceType,
          'daily': daily.map((k, v) => MapEntry(k, v.toJson())),
          'jummah': jummahSessions.map((e) => e.toJson()).toList(),
          'notes': notes,
          'eid_fitr': eidFitrTime,
          'eid_adha': eidAdhaTime,
        }),
        'updated_at': updatedAt.millisecondsSinceEpoch,
      };

  factory MasjidSchedule.fromDbRow(Map<String, dynamic> row) {
    final s = jsonDecode(row['schedule_json'] as String) as Map<String, dynamic>;
    final rawDaily = (s['daily'] as Map?) ?? {};
    return MasjidSchedule(
      id: row['id'] as String,
      name: row['name'] as String,
      address: row['address'] as String,
      city: row['city'] as String,
      role: (row['role'] as String?) ?? 'home',
      verified: (row['verified'] as int?) == 1,
      sourceType: (s['source_type'] as String?) ?? 'recurring',
      validFrom: row['valid_from'] != null
          ? DateTime.tryParse(row['valid_from'] as String)
          : null,
      validUntil: row['valid_until'] != null
          ? DateTime.tryParse(row['valid_until'] as String)
          : null,
      updatedAt:
          DateTime.fromMillisecondsSinceEpoch((row['updated_at'] as int?) ?? 0),
      daily: rawDaily.map((k, v) => MapEntry(
          k.toString(), MasjidPrayerEntry.fromJson((v as Map).cast()))),
      jummahSessions: ((s['jummah'] as List?) ?? [])
          .map((e) => JummahSession.fromJson((e as Map).cast()))
          .toList(),
      notes: s['notes'] as String?,
      eidFitrTime: s['eid_fitr'] as String?,
      eidAdhaTime: s['eid_adha'] as String?,
    );
  }

  /// Resolves a day's schedule strictly obeying:
  /// 1. Waqt vs Azan vs Jamaat separation.
  /// 2. Never silently falling back to expired congregation times.
  /// 3. Never fabricating missing Azan/Jamaat times.
  static List<ResolvedPrayerRow> resolveDay({
    required DateTime date,
    required CalculatedDayTimes calc,
    required MasjidSchedule? masjid,
    required String prayerMode,
  }) {
    final expired = masjid != null && masjid.isExpiredAt(date);
    final useMasjid =
        masjid != null && !expired && prayerMode != 'calculated';
    final isFriday = date.weekday == DateTime.friday;
    const keys = [
      ('fajr', 'Fajr'),
      ('sunrise', 'Sunrise'),
      ('dhuhr', 'Dhuhr'),
      ('asr', 'Asr'),
      ('maghrib', 'Maghrib'),
      ('isha', 'Isha'),
    ];

    return keys.map((item) {
      final k = item.$1;
      final label = item.$2;
      if (k == 'sunrise') {
        return ResolvedPrayerRow(
          key: k,
          label: label,
          waqt: calc.sunrise,
          sourceLabel: 'Astronomical (${calc.methodId.toUpperCase()})',
          isSunrise: true,
        );
      }

      final calcWaqt = calc.waqtFor(k);
      final entry = useMasjid ? masjid.daily[k] : null;
      final waqt = (entry?.waqt != null && prayerMode != 'hybrid')
          ? _parseHHMM(date, entry!.waqt!) ?? calcWaqt
          : (entry?.waqt != null
              ? _parseHHMM(date, entry!.waqt!) ?? calcWaqt
              : calcWaqt);

      DateTime? azan = entry?.azan != null ? _parseHHMM(date, entry!.azan!) : null;
      DateTime? jamaat =
          entry?.jamaat != null ? _parseHHMM(date, entry!.jamaat!) : null;
      if (jamaat == null &&
          entry?.jamaatMinutesAfterAzan != null &&
          azan != null) {
        jamaat = azan.add(Duration(minutes: entry!.jamaatMinutesAfterAzan!));
      }

      DateTime? khutbah;
      if (k == 'dhuhr' &&
          isFriday &&
          useMasjid &&
          masjid.jummahSessions.isNotEmpty) {
        final j = masjid.jummahSessions.first;
        khutbah = j.khutbah != null ? _parseHHMM(date, j.khutbah!) : null;
        if (j.jamaat != null) {
          jamaat = _parseHHMM(date, j.jamaat!) ?? jamaat;
        }
      }

      String source;
      if (expired) {
        source = 'Calculated Waqt (Masjid timetable expired)';
      } else if (useMasjid && (azan != null || jamaat != null)) {
        source = prayerMode == 'hybrid'
            ? 'Hybrid • Calc Waqt + ${masjid.name}'
            : '${masjid.verified ? 'Verified' : 'User'} • ${masjid.name}';
      } else {
        source = 'Calculated (${calc.methodId.toUpperCase()} / ${calc.asrSchool})';
      }

      return ResolvedPrayerRow(
        key: k,
        label: (k == 'dhuhr' && isFriday) ? 'Jummah' : label,
        waqt: waqt,
        azan: azan,
        jamaat: jamaat,
        khutbah: khutbah,
        prayerEnd: calc.prayerEndFor(k),
        sourceLabel: source,
        isExpiredFallback: expired,
      );
    }).toList();
  }

  static DateTime? _parseHHMM(DateTime date, String raw) {
    final parts = raw.trim().split(':');
    if (parts.length != 2) return null;
    final h = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    if (h == null || m == null || h < 0 || h > 23 || m < 0 || m > 59) {
      return null;
    }
    return DateTime(date.year, date.month, date.day, h, m);
  }
}
