import 'dart:math' as math;

class CalculationProfile {
  final String id;
  final String name;
  final String regionHint;
  final double fajrAngle;
  final double ishaAngle;
  final int? ishaFixedMinutes; // e.g., Umm Al-Qura = 90 min after Maghrib
  final double maghribMinutes;

  const CalculationProfile({
    required this.id,
    required this.name,
    required this.regionHint,
    required this.fajrAngle,
    required this.ishaAngle,
    this.ishaFixedMinutes,
    this.maghribMinutes = 0,
  });

  static const List<CalculationProfile> profiles = [
    CalculationProfile(
      id: 'karachi',
      name: 'University of Islamic Sciences, Karachi',
      regionHint: 'Suggested regional option for India, Kolkata, Pakistan & Bangladesh',
      fajrAngle: 18.0,
      ishaAngle: 18.0,
    ),
    CalculationProfile(
      id: 'mwl',
      name: 'Muslim World League (MWL)',
      regionHint: 'Europe, Far East, parts of US & global',
      fajrAngle: 18.0,
      ishaAngle: 17.0,
    ),
    CalculationProfile(
      id: 'ummAlQura',
      name: 'Umm Al-Qura University, Makkah',
      regionHint: 'Saudi Arabia & Gulf region',
      fajrAngle: 18.5,
      ishaAngle: 0.0,
      ishaFixedMinutes: 90,
    ),
    CalculationProfile(
      id: 'egypt',
      name: 'Egyptian General Authority of Survey',
      regionHint: 'Egypt, Africa & Middle East',
      fajrAngle: 19.5,
      ishaAngle: 17.5,
    ),
    CalculationProfile(
      id: 'isna',
      name: 'Islamic Society of North America (ISNA)',
      regionHint: 'North America',
      fajrAngle: 15.0,
      ishaAngle: 15.0,
    ),
    CalculationProfile(
      id: 'dubai',
      name: 'Dubai / Gulf Region',
      regionHint: 'UAE & Gulf',
      fajrAngle: 18.2,
      ishaAngle: 18.2,
    ),
    CalculationProfile(
      id: 'qatar',
      name: 'Qatar',
      regionHint: 'Qatar (18° Fajr / 90m Isha)',
      fajrAngle: 18.0,
      ishaAngle: 0.0,
      ishaFixedMinutes: 90,
    ),
    CalculationProfile(
      id: 'kuwait',
      name: 'Kuwait',
      regionHint: 'Kuwait',
      fajrAngle: 18.0,
      ishaAngle: 17.5,
    ),
    CalculationProfile(
      id: 'singapore',
      name: 'Singapore / MUIS',
      regionHint: 'Singapore & Southeast Asia',
      fajrAngle: 20.0,
      ishaAngle: 18.0,
    ),
    CalculationProfile(
      id: 'turkey',
      name: 'Diyanet İşleri Başkanlığı, Turkey',
      regionHint: 'Turkey & Balkans',
      fajrAngle: 18.0,
      ishaAngle: 17.0,
    ),
    CalculationProfile(
      id: 'moonsighting',
      name: 'Moonsighting Committee Worldwide',
      regionHint: 'Global high-latitude compatible',
      fajrAngle: 18.0,
      ishaAngle: 18.0,
    ),
    CalculationProfile(
      id: 'custom',
      name: 'Custom Angles Profile',
      regionHint: 'Customize Fajr/Isha angles to match your local masjid',
      fajrAngle: 18.0,
      ishaAngle: 18.0,
    ),
  ];

  static CalculationProfile byId(String id) {
    return profiles.firstWhere(
      (p) => p.id == id,
      orElse: () => profiles.first,
    );
  }
}

class CalculatedDayTimes {
  final DateTime date;
  final DateTime imsak;
  final DateTime fajr;
  final DateTime sunrise;
  final DateTime ishraq;
  final DateTime duha;
  final DateTime solarNoon;
  final DateTime dhuhr;
  final DateTime asr;
  final DateTime maghrib;
  final DateTime isha;
  final DateTime islamicMidnight;
  final DateTime lastThird;
  final String methodId;
  final String asrSchool;

  const CalculatedDayTimes({
    required this.date,
    required this.imsak,
    required this.fajr,
    required this.sunrise,
    required this.ishraq,
    required this.duha,
    required this.solarNoon,
    required this.dhuhr,
    required this.asr,
    required this.maghrib,
    required this.isha,
    required this.islamicMidnight,
    required this.lastThird,
    required this.methodId,
    required this.asrSchool,
  });

  DateTime waqtFor(String key) {
    switch (key) {
      case 'fajr':
        return fajr;
      case 'sunrise':
        return sunrise;
      case 'dhuhr':
        return dhuhr;
      case 'asr':
        return asr;
      case 'maghrib':
        return maghrib;
      case 'isha':
        return isha;
      default:
        return dhuhr;
    }
  }

  DateTime? prayerEndFor(String key) {
    switch (key) {
      case 'fajr':
        return sunrise;
      case 'dhuhr':
        return asr;
      case 'asr':
        return maghrib;
      case 'maghrib':
        return isha;
      case 'isha':
        return islamicMidnight;
      default:
        return null;
    }
  }
}

class HijriDate {
  final int year;
  final int month;
  final int day;

  const HijriDate({required this.year, required this.month, required this.day});

  static const List<String> monthNames = [
    'Muharram',
    'Safar',
    'Rabi al-Awwal',
    'Rabi al-Thani',
    'Jumada al-Ula',
    'Jumada al-Thani',
    'Rajab',
    "Sha'ban",
    'Ramadan',
    'Shawwal',
    "Dhu al-Qa'dah",
    'Dhu al-Hijjah',
  ];

  String get monthName =>
      (month >= 1 && month <= 12) ? monthNames[month - 1] : '';

  String format() => '$day $monthName $year AH';
  bool get isRamadan => month == 9;
}

/// Zero-dependency pure-Dart astronomical prayer calculator (Jean Meeus / PrayTimes).
/// Verified against AlAdhan reference calculations for Kolkata, India & worldwide.
class PrayerCalculator {
  PrayerCalculator._();

  static const double kaabaLat = 21.422487;
  static const double kaabaLng = 39.826206;

  static double _dtr(double d) => d * math.pi / 180.0;
  static double _rtd(double r) => r * 180.0 / math.pi;
  static double _fixAngle(double a) {
    var v = a % 360.0;
    if (v < 0) v += 360.0;
    return v;
  }

  static double _fixHour(double h) {
    var v = h % 24.0;
    if (v < 0) v += 24.0;
    return v;
  }

  static double _julianDate(int y, int m, int d) {
    if (m <= 2) {
      y -= 1;
      m += 12;
    }
    final a = (y / 100).floor();
    final b = 2 - a + (a / 4).floor();
    return (365.25 * (y + 4716)).floor() +
        (30.6001 * (m + 1)).floor() +
        d +
        b -
        1524.5;
  }

  static ({double decl, double eqt}) _sunPosition(double jd) {
    final d = jd - 2451545.0;
    final g = _fixAngle(357.529 + 0.98560028 * d);
    final q = _fixAngle(280.459 + 0.98564736 * d);
    final l = _fixAngle(
        q + 1.915 * math.sin(_dtr(g)) + 0.020 * math.sin(_dtr(2 * g)));
    final e = 23.439 - 0.00000036 * d;
    final ra = _rtd(math.atan2(
            math.cos(_dtr(e)) * math.sin(_dtr(l)), math.cos(_dtr(l)))) /
        15.0;
    final eqt = q / 15.0 - _fixHour(ra);
    final decl = _rtd(math.asin(math.sin(_dtr(e)) * math.sin(_dtr(l))));
    return (decl: decl, eqt: eqt);
  }

  static double _hourAngle(double angleDeg, double latDeg, double declDeg) {
    final num = -math.sin(_dtr(angleDeg)) -
        math.sin(_dtr(latDeg)) * math.sin(_dtr(declDeg));
    final den = math.cos(_dtr(latDeg)) * math.cos(_dtr(declDeg));
    final cosH = (num / den).clamp(-1.0, 1.0);
    return _rtd(math.acos(cosH)) / 15.0;
  }

  static double _asrOffset(int factor, double latDeg, double declDeg) {
    final diff = (latDeg - declDeg).abs();
    final angle = -_rtd(math.atan(1.0 / (factor + math.tan(_dtr(diff)))));
    return _hourAngle(angle, latDeg, declDeg);
  }

  static DateTime _hoursToDateTime(DateTime date, double hours, int adjustMin) {
    var totalMinutes = (hours * 60.0).round() + adjustMin;
    var dayShift = 0;
    while (totalMinutes < 0) {
      totalMinutes += 1440;
      dayShift -= 1;
    }
    while (totalMinutes >= 1440) {
      totalMinutes -= 1440;
      dayShift += 1;
    }
    final h = totalMinutes ~/ 60;
    final m = totalMinutes % 60;
    return DateTime(date.year, date.month, date.day + dayShift, h, m);
  }

  static CalculatedDayTimes calculate({
    required DateTime date,
    required double latitude,
    required double longitude,
    required double utcOffsetHours,
    String methodId = 'karachi',
    String asrSchool = 'hanafi',
    double? customFajrAngle,
    double? customIshaAngle,
    Map<String, int> adjustments = const {},
  }) {
    final profile = CalculationProfile.byId(methodId);
    final fajrAngle = customFajrAngle ?? profile.fajrAngle;
    final ishaAngle = customIshaAngle ?? profile.ishaAngle;
    final asrFactor = asrSchool == 'hanafi' ? 2 : 1;

    final jd = _julianDate(date.year, date.month, date.day) - longitude / 360.0;
    final sunMid = _sunPosition(jd + 0.5);
    final noon = _fixHour(12.0 + utcOffsetHours - longitude / 15.0 - sunMid.eqt);

    final sunFajr = _sunPosition(jd + 0.2);
    final sunRise = _sunPosition(jd + 0.25);
    final sunAsr = _sunPosition(jd + 0.6);
    final sunSet = _sunPosition(jd + 0.72);
    final sunIsha = _sunPosition(jd + 0.78);

    // High-latitude safety: angle-based portion fallback if cosine exceeds limit
    final rawFajrCos = (-math.sin(_dtr(fajrAngle)) -
            math.sin(_dtr(latitude)) * math.sin(_dtr(sunFajr.decl))) /
        (math.cos(_dtr(latitude)) * math.cos(_dtr(sunFajr.decl)));
    final rawIshaCos = (-math.sin(_dtr(ishaAngle)) -
            math.sin(_dtr(latitude)) * math.sin(_dtr(sunIsha.decl))) /
        (math.cos(_dtr(latitude)) * math.cos(_dtr(sunIsha.decl)));

    final sunriseH = noon - _hourAngle(0.833, latitude, sunRise.decl);
    final sunsetH = noon + _hourAngle(0.833, latitude, sunSet.decl);
    final nightDuration = (sunriseH + 24.0) - sunsetH;

    final fajrH = rawFajrCos.abs() <= 1.0
        ? noon - _hourAngle(fajrAngle, latitude, sunFajr.decl)
        : sunriseH - (fajrAngle / 60.0) * nightDuration;

    final dhuhrH = noon + 1.0 / 60.0; // subtle 1-min post-zenith safety
    final asrH = noon + _asrOffset(asrFactor, latitude, sunAsr.decl);
    final maghribH = sunsetH + profile.maghribMinutes / 60.0;

    final ishaH = profile.ishaFixedMinutes != null
        ? maghribH + profile.ishaFixedMinutes! / 60.0
        : (rawIshaCos.abs() <= 1.0
            ? noon + _hourAngle(ishaAngle, latitude, sunIsha.decl)
            : sunsetH + (ishaAngle / 60.0) * nightDuration);

    final fajrDt = _hoursToDateTime(date, fajrH, adjustments['fajr'] ?? 0);
    final sunriseDt =
        _hoursToDateTime(date, sunriseH, adjustments['sunrise'] ?? 0);
    final solarNoonDt = _hoursToDateTime(date, noon, 0);
    final dhuhrDt = _hoursToDateTime(date, dhuhrH, adjustments['dhuhr'] ?? 0);
    final asrDt = _hoursToDateTime(date, asrH, adjustments['asr'] ?? 0);
    final maghribDt =
        _hoursToDateTime(date, maghribH, adjustments['maghrib'] ?? 0);
    final ishaDt = _hoursToDateTime(date, ishaH, adjustments['isha'] ?? 0);

    final nextFajrDt = fajrDt.add(const Duration(days: 1));
    final nightMins = nextFajrDt.difference(maghribDt).inMinutes;
    final midnightDt = maghribDt.add(Duration(minutes: nightMins ~/ 2));
    final lastThirdDt = nextFajrDt.subtract(Duration(minutes: nightMins ~/ 3));

    return CalculatedDayTimes(
      date: DateTime(date.year, date.month, date.day),
      imsak: fajrDt.subtract(const Duration(minutes: 10)),
      fajr: fajrDt,
      sunrise: sunriseDt,
      ishraq: sunriseDt.add(const Duration(minutes: 15)),
      duha: sunriseDt.add(
          Duration(minutes: (solarNoonDt.difference(sunriseDt).inMinutes ~/ 2))),
      solarNoon: solarNoonDt,
      dhuhr: dhuhrDt,
      asr: asrDt,
      maghrib: maghribDt,
      isha: ishaDt,
      islamicMidnight: midnightDt,
      lastThird: lastThirdDt,
      methodId: methodId,
      asrSchool: asrSchool,
    );
  }

  /// Great-circle Qibla bearing in degrees clockwise from True North (0..360).
  static double qiblaBearing(double lat, double lng) {
    final phi1 = _dtr(lat);
    final phi2 = _dtr(kaabaLat);
    final dLng = _dtr(kaabaLng - lng);
    final y = math.sin(dLng);
    final x =
        math.cos(phi1) * math.tan(phi2) - math.sin(phi1) * math.cos(dLng);
    return _fixAngle(_rtd(math.atan2(y, x)));
  }

  /// Haversine distance to the Kaaba in kilometers.
  static double distanceToKaabaKm(double lat, double lng) {
    const r = 6371.0;
    final dLat = _dtr(kaabaLat - lat);
    final dLng = _dtr(kaabaLng - lng);
    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_dtr(lat)) *
            math.cos(_dtr(kaabaLat)) *
            math.sin(dLng / 2) *
            math.sin(dLng / 2);
    return r * 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
  }

  /// Tabular/Kuwaiti Hijri conversion with optional moon-sighting offset (days).
  /// Clearly marked in UI as subject to local moon sighting.
  static HijriDate toHijri(DateTime gDate, {int offsetDays = 0}) {
    final d = DateTime(gDate.year, gDate.month, gDate.day)
        .add(Duration(days: offsetDays));
    final jd = _julianDate(d.year, d.month, d.day).round();
    var l = jd - 1948440 + 10632;
    final n = ((l - 1) / 10631).floor();
    l = l - 10631 * n + 354;
    final j = ((10985 - l) / 5316).floor() * ((50 * l) / 17719).floor() +
        (l / 5670).floor() * ((43 * l) / 15238).floor();
    l = l -
        ((30 - j) / 15).floor() * ((17719 * j) / 50).floor() -
        (j / 16).floor() * ((15238 * j) / 43).floor() +
        29;
    final month = ((24 * l) / 709).floor();
    final day = l - ((709 * month) / 24).floor();
    final year = 30 * n + j - 30;
    return HijriDate(year: year, month: month, day: day);
  }
}
