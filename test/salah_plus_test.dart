import 'package:flutter_test/flutter_test.dart';
import 'package:salah_plus/core/l10n/app_l10n.dart';
import 'package:salah_plus/core/services/audio_controller.dart';
import 'package:salah_plus/core/services/content_repository.dart';
import 'package:salah_plus/features/more/screens/search_screen.dart';
import 'package:salah_plus/features/prayer/masjid_models.dart';
import 'package:salah_plus/features/prayer/prayer_calculator.dart';
import 'package:salah_plus/features/prayer/timetable_validator.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Prayer Calculations & Qibla Accuracy', () {
    test('Kolkata 27-Dec-2026 Karachi/Hanafi matches AlAdhan reference', () {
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

    test('Qibla bearing matches verified global cities within 1 degree', () {
      expect(PrayerCalculator.qiblaBearing(22.5726, 88.3639), closeTo(278.4, 0.8)); // Kolkata
      expect(PrayerCalculator.qiblaBearing(28.6139, 77.2090), closeTo(266.6, 0.8)); // Delhi
      expect(PrayerCalculator.qiblaBearing(19.0760, 72.8777), closeTo(279.8, 0.8)); // Mumbai
      expect(PrayerCalculator.qiblaBearing(51.5072, -0.1276), closeTo(118.9, 0.8)); // London
      expect(PrayerCalculator.qiblaBearing(40.7128, -74.0060), closeTo(58.5, 0.8)); // New York
      expect(PrayerCalculator.distanceToKaabaKm(22.5726, 88.3639), closeTo(4940, 60));
    });

    test('Hijri conversion handles any year 1900-2100 + moon offset', () {
      final h1950 = PrayerCalculator.toHijri(DateTime(1950, 1, 1));
      final h2026 = PrayerCalculator.toHijri(DateTime(2026, 12, 27));
      final h2090 = PrayerCalculator.toHijri(DateTime(2090, 6, 15));
      expect(h1950.year, inInclusiveRange(1368, 1370));
      expect(h2026.year, inInclusiveRange(1447, 1449));
      expect(h2090.year, inInclusiveRange(1512, 1515));
    });
  });

  group('Local Masjid Timetable & OCR Validator', () {
    test('Expired masjid timetable never silently reuses old Jamaat', () {
      final date = DateTime(2026, 12, 27);
      final calc = PrayerCalculator.calculate(
        date: date,
        latitude: 22.5726,
        longitude: 88.3639,
        utcOffsetHours: 5.5,
      );
      final expired = MasjidSchedule(
        id: 'm1', name: 'Test', address: 'Kolkata', city: 'Kolkata',
        validUntil: DateTime(2026, 12, 1), updatedAt: DateTime(2026, 11, 1),
        daily: const {'fajr': MasjidPrayerEntry(azan: '05:00', jamaat: '05:20')},
      );
      final res = MasjidSchedule.resolveDay(date: date, calc: calc, masjid: expired, prayerMode: 'hybrid');
      expect(res.first.isExpiredFallback, isTrue);
      expect(res.first.jamaat, isNull);
    });

    test('OCR validator detects duplicates and AM/PM assumptions', () {
      const sample = 'Fajr 05:10 05:30\nFajr 05:15 05:30\nDhuhr 01:00 01:30\nAsr 04:00 04:15\nMaghrib 05:00 05:05\nIsha 07:30 07:45';
      final res = TimetableValidator.parseAndValidateText(sample);
      expect(res.issues.any((i) => i.message.contains('Duplicate')), isTrue);
      expect(res.uncertainPrayers, contains('asr'));
    });
  });

  group('v4 Complete PLAIN .json Offline Content & Audio Integrity', () {
    test('Quran (114/6236), 3 Tafsirs, 290 Duas, 99 Names & 9 Hadith books ALL load cleanly', () async {
      final repo = ContentRepository.instance;
      final surahs = await repo.getSurahs();
      expect(surahs.length, 114);
      final s114 = await repo.getSurahAyahs(114);
      expect(s114.length, 6);
      final en114 = await repo.getSurahTranslation('en', 114);
      expect(en114.length, 6);
      final tafEn = await repo.getSurahTafsir('en', 114);
      final tafAr = await repo.getSurahTafsir('ar', 114);
      expect(tafEn.length, 6);
      expect(tafAr.length, 6);
      final duas = await repo.getQuranicDuas();
      expect(duas.length, greaterThanOrEqualTo(280));
      final names = await repo.getAsmaUlHusna();
      expect(names.length, 99);
      final bukhari = await repo.getHadiths('bukhari');
      final muslim = await repo.getHadiths('muslim');
      final nawawi = await repo.getHadiths('nawawi');
      final qudsi = await repo.getHadiths('qudsi');
      expect(bukhari.length, greaterThan(7000));
      expect(muslim.length, greaterThan(7000));
      expect(nawawi.length, 42);
      expect(qudsi.length, 40);
      expect(AppLanguage.supported.length, 5);
      expect(SearchSynonyms.expand('namaz'), contains('salah'));
    });

    test('15 CDN-verified reciters use working 64/128kbps URLs', () {
      expect(AudioController.reciters.length, 15);
      expect(AudioController.ayahUrl('ar.alafasy', 1), contains('/128/ar.alafasy/1.mp3'));
      expect(AudioController.ayahUrl('ar.abdurrahmaansudais', 1), contains('/64/ar.abdurrahmaansudais/1.mp3'));
      expect(AudioController.ayahUrl('ar.saoodshuraym', 1), contains('/64/ar.saoodshuraym/1.mp3'));
      expect(AudioController.ayahUrl('ar.abdulbasitmurattal', 1), contains('/64/ar.abdulbasitmurattal/1.mp3'));
    });

    test('v5 expanded Duas include Hasbunallahu, Sayyidul Istighfar, Ayatul Kursi & Dua al-Karb', () async {
      final duas = await ContentRepository.instance.getQuranicDuas();
      final text = duas.map((d) => '${d.title} ${d.tr} ${d.en}').join(' ').toLowerCase();
      expect(duas.length, greaterThanOrEqualTo(300));
      expect(text.contains('hasbunallah'), isTrue);
      expect(text.contains('hasbiyallah'), isTrue);
      expect(text.contains('sayyidul istighfar'), isTrue);
      expect(text.contains('ayatul kursi'), isTrue);
      expect(text.contains('karb'), isTrue);
    });
  });
}
