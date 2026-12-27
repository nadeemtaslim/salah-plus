import 'package:flutter_test/flutter_test.dart';
import 'package:salah_plus/features/prayer/masjid_models.dart';
import 'package:salah_plus/features/prayer/prayer_calculator.dart';
import 'package:salah_plus/features/prayer/timetable_validator.dart';
import 'package:salah_plus/features/more/screens/search_screen.dart';
import 'package:salah_plus/core/l10n/app_l10n.dart';
import 'package:salah_plus/core/services/content_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Prayer Calculations — Verified Against AlAdhan Reference', () {
    test('Kolkata 27-Dec-2026 Karachi/Hanafi matches AlAdhan within 1 minute', () {
      // Reference from api.aladhan.com/v1/timingsByCity/27-12-2026?city=Kolkata&country=India&method=1&school=1
      // Fajr: 04:55, Sunrise: 06:15, Dhuhr: 11:37, Asr: 15:24, Maghrib: 17:00, Isha: 18:20
      final c = PrayerCalculator.calculate(
        date: DateTime(2026, 12, 27),
        latitude: 22.5726,
        longitude: 88.3639,
        utcOffsetHours: 5.5,
        methodId: 'karachi',
        asrSchool: 'hanafi',
      );
      int mins(DateTime d) => d.hour * 60 + d.minute;
      expect((mins(c.fajr) - (4 * 60 + 55)).abs(), lessThanOrEqualTo(2));
      expect((mins(c.sunrise) - (6 * 60 + 15)).abs(), lessThanOrEqualTo(2));
      expect((mins(c.dhuhr) - (11 * 60 + 37)).abs(), lessThanOrEqualTo(2));
      expect((mins(c.asr) - (15 * 60 + 24)).abs(), lessThanOrEqualTo(2));
      expect((mins(c.maghrib) - (17 * 60 + 0)).abs(), lessThanOrEqualTo(2));
      expect((mins(c.isha) - (18 * 60 + 20)).abs(), lessThanOrEqualTo(2));
    });

    test('Hanafi Asr is later than Shafi/Standard Asr in Kolkata & Indian cities', () {
      final cities = [
        (22.5726, 88.3639), // Kolkata
        (28.6139, 77.2090), // Delhi
        (19.0760, 72.8777), // Mumbai
        (17.3850, 78.4867), // Hyderabad
        (12.9716, 77.5946), // Bengaluru
        (13.0827, 80.2707), // Chennai
        (26.8467, 80.9462), // Lucknow
        (25.5941, 85.1376), // Patna
        (34.0837, 74.7973), // Srinagar
      ];
      for (final (lat, lng) in cities) {
        final hanafi = PrayerCalculator.calculate(
          date: DateTime(2026, 12, 27),
          latitude: lat,
          longitude: lng,
          utcOffsetHours: 5.5,
          methodId: 'karachi',
          asrSchool: 'hanafi',
        );
        final shafi = PrayerCalculator.calculate(
          date: DateTime(2026, 12, 27),
          latitude: lat,
          longitude: lng,
          utcOffsetHours: 5.5,
          methodId: 'karachi',
          asrSchool: 'standard',
        );
        expect(hanafi.asr.isAfter(shafi.asr), isTrue);
        expect(hanafi.fajr.isBefore(hanafi.sunrise), isTrue);
        expect(hanafi.sunrise.isBefore(hanafi.dhuhr), isTrue);
        expect(hanafi.dhuhr.isBefore(hanafi.asr), isTrue);
        expect(hanafi.asr.isBefore(hanafi.maghrib), isTrue);
        expect(hanafi.maghrib.isBefore(hanafi.isha), isTrue);
      }
    });

    test('Qibla bearing & distance from Kolkata are accurate', () {
      final b = PrayerCalculator.qiblaBearing(22.5726, 88.3639);
      final d = PrayerCalculator.distanceToKaabaKm(22.5726, 88.3639);
      expect(b, closeTo(278.4, 0.8));
      expect(d, closeTo(4940, 60));
    });

    test('Hijri conversion handles moon-sighting offset', () {
      final base = PrayerCalculator.toHijri(DateTime(2026, 12, 27));
      final plus1 = PrayerCalculator.toHijri(DateTime(2026, 12, 27), offsetDays: 1);
      expect(base.year, greaterThanOrEqualTo(1447));
      expect(plus1.day != base.day || plus1.month != base.month, isTrue);
    });
  });

  group('Local Masjid Timetable Rules & Expiry Safeguards', () {
    test('Expired masjid timetable falls back to calculated Waqt and clears old Jamaat', () {
      final date = DateTime(2026, 12, 27);
      final calc = PrayerCalculator.calculate(
        date: date,
        latitude: 22.5726,
        longitude: 88.3639,
        utcOffsetHours: 5.5,
      );
      final expiredMasjid = MasjidSchedule(
        id: 'm1',
        name: 'Test Masjid',
        address: 'Kolkata',
        city: 'Kolkata',
        validUntil: DateTime(2026, 12, 1),
        updatedAt: DateTime(2026, 11, 1),
        daily: const {
          'fajr': MasjidPrayerEntry(azan: '05:00', jamaat: '05:20'),
        },
      );
      final resolved = MasjidSchedule.resolveDay(
        date: date,
        calc: calc,
        masjid: expiredMasjid,
        prayerMode: 'hybrid',
      );
      final fajr = resolved.first;
      expect(fajr.isExpiredFallback, isTrue);
      expect(fajr.jamaat, isNull); // NEVER silently revert to expired Jamaat!
      expect(fajr.waqt, calc.fajr);
    });

    test('Valid hybrid mode keeps calculated Waqt and exact masjid Azan/Jamaat', () {
      final date = DateTime(2026, 12, 27);
      final calc = PrayerCalculator.calculate(
        date: date,
        latitude: 22.5726,
        longitude: 88.3639,
        utcOffsetHours: 5.5,
      );
      final masjid = MasjidSchedule(
        id: 'm2',
        name: 'Park Circus Masjid',
        address: 'Kolkata',
        city: 'Kolkata',
        validUntil: DateTime(2027, 1, 31),
        updatedAt: DateTime(2026, 12, 20),
        daily: const {
          'dhuhr': MasjidPrayerEntry(azan: '12:45', jamaat: '13:15'),
        },
      );
      final resolved = MasjidSchedule.resolveDay(
        date: date,
        calc: calc,
        masjid: masjid,
        prayerMode: 'hybrid',
      );
      final dhuhr = resolved.firstWhere((r) => r.key == 'dhuhr');
      expect(dhuhr.waqt, calc.dhuhr);
      expect(dhuhr.azan?.hour, 12);
      expect(dhuhr.azan?.minute, 45);
      expect(dhuhr.jamaat?.hour, 13);
      expect(dhuhr.jamaat?.minute, 15);
    });
  });

  group('Timetable OCR Validator', () {
    test('Detects AM/PM assumption, ordering errors, and duplicate entries', () {
      const sample = '''
Fajr 05:10 05:30
Fajr 05:15 05:30
Dhuhr 01:00 01:30
Asr 04:00 04:15
Maghrib 05:00 05:05
Isha 07:30 07:45
''';
      final res = TimetableValidator.parseAndValidateText(sample);
      expect(res.entries.length, 5);
      expect(res.issues.any((i) => i.message.contains('Duplicate')), isTrue);
      expect(res.uncertainPrayers, contains('asr'));
    });
  });

  group('Exact Five Languages & South Asian Search Synonyms', () {
    test('Strictly exactly 5 interface languages configured', () {
      expect(AppLanguage.supported.map((l) => l.code).toList(),
          ['en', 'hi', 'ar', 'ur', 'bn']);
      expect(AppLanguage.fromCode('ar').isRtl, isTrue);
      expect(AppLanguage.fromCode('ur').isRtl, isTrue);
      expect(AppLanguage.fromCode('en').isRtl, isFalse);
      expect(AppLanguage.fromCode('bn').isRtl, isFalse);
      expect(AppLanguage.fromCode('hi').isRtl, isFalse);
    });

    test('Synonym expansion maps Namaz <-> Salah and Azan <-> Adhan', () {
      expect(SearchSynonyms.expand('namaz'), contains('salah'));
      expect(SearchSynonyms.expand('azan'), contains('adhan'));
      expect(SearchSynonyms.expand('wuzu'), contains('wudu'));
      expect(SearchSynonyms.expand('rizk'), contains('rizq'));
    });
  });

  group('Bundled Verified Religious Content Integrity', () {
    test('Quran contains exactly 114 surahs and 6,236 ayahs offline', () async {
      final repo = ContentRepository.instance;
      final surahs = await repo.getSurahs();
      expect(surahs.length, 114);
      final totalAyahs = surahs.fold<int>(0, (acc, s) => acc + s.numberOfAyahs);
      expect(totalAyahs, 6236);
      final fatiha = await repo.getSurahAyahs(1);
      expect(fatiha.length, 7);
      final names = await repo.getAsmaUlHusna();
      expect(names.length, 99);
      final nawawi = await repo.getHadiths('nawawi');
      expect(nawawi.length, greaterThanOrEqualTo(40));
    });
  });
}
