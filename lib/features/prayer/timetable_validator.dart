import 'masjid_models.dart';

class TimetableIssue {
  final String severity; // error, warning
  final String prayer;
  final String message;

  const TimetableIssue({
    required this.severity,
    required this.prayer,
    required this.message,
  });
}

/// Parses raw OCR / notice-board / WhatsApp text timetables and detects:
/// - AM/PM confusion
/// - Missing prayer times
/// - Incorrect prayer ordering
/// - Unusual Azan-to-Jamaat gaps
/// - Duplicate entries
/// - Expired validity dates
class TimetableValidator {
  TimetableValidator._();

  static const List<String> order = ['fajr', 'dhuhr', 'asr', 'maghrib', 'isha'];

  static ({
    Map<String, MasjidPrayerEntry> entries,
    List<TimetableIssue> issues,
    List<String> uncertainPrayers,
  }) parseAndValidateText(String rawText) {
    final lines = rawText.split(RegExp(r'[\r\n]+'));
    final entries = <String, MasjidPrayerEntry>{};
    final issues = <TimetableIssue>[];
    final uncertain = <String>[];
    final seen = <String>{};

    final timeRx = RegExp(r'(\d{1,2})\s*[:.]\s*(\d{2})\s*(am|pm|AM|PM)?');

    for (final line in lines) {
      final low = line.toLowerCase();
      String? key;
      if (low.contains('fajr') || low.contains('fajar') || low.contains('ফজর') || low.contains('फ़ज्र') || low.contains('فجر') || low.contains('الفجر')) {
        key = 'fajr';
      } else if (low.contains('dhuhr') || low.contains('zuhr') || low.contains('zohar') || low.contains('যোহর') || low.contains('ज़ुहर') || low.contains('ظہر') || low.contains('الظهر')) {
        key = 'dhuhr';
      } else if (low.contains('asr') || low.contains('asar') || low.contains('আসর') || low.contains('अस्र') || low.contains('عصر') || low.contains('العصر')) {
        key = 'asr';
      } else if (low.contains('maghrib') || low.contains('magrib') || low.contains('মাগরিব') || low.contains('मग़रिब') || low.contains('مغرب') || low.contains('المغرب')) {
        key = 'maghrib';
      } else if (low.contains('isha') || low.contains('esha') || low.contains('এশা') || low.contains('इशा') || low.contains('عشاء') || low.contains('العشاء')) {
        key = 'isha';
      }
      if (key == null) continue;

      if (seen.contains(key)) {
        issues.add(TimetableIssue(
          severity: 'warning',
          prayer: key,
          message: 'Duplicate entry detected for ${key.toUpperCase()}. Please review.',
        ));
        uncertain.add(key);
      }
      seen.add(key);

      final matches = timeRx.allMatches(line).toList();
      if (matches.isEmpty) {
        uncertain.add(key);
        continue;
      }

      final parsed = matches.map((m) {
        var h = int.tryParse(m.group(1)!) ?? 0;
        final min = int.tryParse(m.group(2)!) ?? 0;
        final ampm = m.group(3)?.toLowerCase();
        var ambiguous = false;
        if (ampm == 'pm' && h < 12) {
          h += 12;
        } else if (ampm == 'am' && h == 12) {
          h = 0;
        } else if (ampm == null) {
          // Heuristic for Indian mosque notice boards omitting AM/PM
          if ((key == 'asr' || key == 'maghrib' || key == 'isha') && h < 12) {
            h += 12;
            ambiguous = true;
          } else if (key == 'dhuhr' && h >= 1 && h <= 4) {
            h += 12;
            ambiguous = true;
          }
        }
        return (
          hhmm: '${h.toString().padLeft(2, '0')}:${min.toString().padLeft(2, '0')}',
          mins: h * 60 + min,
          ambiguous: ambiguous,
          valid: h >= 0 && h <= 23 && min >= 0 && min <= 59,
        );
      }).toList();

      if (parsed.any((p) => !p.valid)) {
        issues.add(TimetableIssue(
          severity: 'error',
          prayer: key,
          message: 'Invalid clock time found in ${key.toUpperCase()}.',
        ));
        uncertain.add(key);
        continue;
      }
      if (parsed.any((p) => p.ambiguous)) {
        issues.add(TimetableIssue(
          severity: 'warning',
          prayer: key,
          message: 'AM/PM assumed for ${key.toUpperCase()}. Please confirm before activating.',
        ));
        uncertain.add(key);
      }

      String? azan;
      String? jamaat;
      if (parsed.length == 1) {
        jamaat = parsed[0].hhmm;
      } else {
        azan = parsed[0].hhmm;
        jamaat = parsed[1].hhmm;
        final gap = parsed[1].mins - parsed[0].mins;
        if (gap < 0) {
          issues.add(TimetableIssue(
            severity: 'error',
            prayer: key,
            message: '${key.toUpperCase()} Jamaat appears earlier than Azan.',
          ));
          uncertain.add(key);
        } else if (gap > 90) {
          issues.add(TimetableIssue(
            severity: 'warning',
            prayer: key,
            message: 'Unusual gap (${gap}m) between Azan and Jamaat for ${key.toUpperCase()}.',
          ));
          uncertain.add(key);
        }
      }
      entries[key] = MasjidPrayerEntry(azan: azan, jamaat: jamaat);
    }

    issues.addAll(validateMap(entries));
    return (
      entries: entries,
      issues: issues,
      uncertainPrayers: uncertain.toSet().toList(),
    );
  }

  static List<TimetableIssue> validateMap(
    Map<String, MasjidPrayerEntry> entries, {
    DateTime? validUntil,
  }) {
    final issues = <TimetableIssue>[];
    int? prevMins;
    String? prevKey;

    for (final k in order) {
      final e = entries[k];
      if (e == null || (e.azan == null && e.jamaat == null && e.waqt == null)) {
        issues.add(TimetableIssue(
          severity: 'warning',
          prayer: k,
          message: 'No Azan or Jamaat entered for ${k.toUpperCase()}.',
        ));
        continue;
      }
      final ref = e.jamaat ?? e.azan ?? e.waqt;
      final mins = _toMins(ref!);
      if (mins != null) {
        if (prevMins != null && mins <= prevMins) {
          issues.add(TimetableIssue(
            severity: 'error',
            prayer: k,
            message:
                '${k.toUpperCase()} ($ref) is not after ${prevKey!.toUpperCase()}. Check AM/PM.',
          ));
        }
        prevMins = mins;
        prevKey = k;
      }
    }

    if (validUntil != null && validUntil.isBefore(DateTime.now())) {
      issues.add(const TimetableIssue(
        severity: 'error',
        prayer: 'schedule',
        message: 'Timetable validity date has expired.',
      ));
    }

    return issues;
  }

  static int? _toMins(String hhmm) {
    final p = hhmm.split(':');
    if (p.length != 2) return null;
    final h = int.tryParse(p[0]);
    final m = int.tryParse(p[1]);
    if (h == null || m == null) return null;
    return h * 60 + m;
  }
}
