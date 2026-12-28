import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class SurahMeta {
  final int number;
  final String nameAr;
  final String englishName;
  final String englishNameTranslation;
  final int numberOfAyahs;
  final String revelationType;

  const SurahMeta({
    required this.number,
    required this.nameAr,
    required this.englishName,
    required this.englishNameTranslation,
    required this.numberOfAyahs,
    required this.revelationType,
  });

  factory SurahMeta.fromJson(Map<String, dynamic> j) => SurahMeta(
        number: (j['number'] as num).toInt(),
        nameAr: j['name'] as String,
        englishName: j['englishName'] as String,
        englishNameTranslation: j['englishNameTranslation'] as String,
        numberOfAyahs: (j['numberOfAyahs'] as num).toInt(),
        revelationType: j['revelationType'] as String,
      );
}

class QuranAyah {
  final int surah;
  final int numberInSurah;
  final int globalNumber;
  final int juz;
  final int page;
  final int hizbQuarter;
  final int ruku;
  final int manzil;
  final bool sajda;
  final String arabic;

  const QuranAyah({
    required this.surah,
    required this.numberInSurah,
    required this.globalNumber,
    required this.juz,
    required this.page,
    required this.hizbQuarter,
    required this.ruku,
    required this.manzil,
    required this.sajda,
    required this.arabic,
  });
}

class LocationEntry {
  final String id;
  final String name;
  final String area;
  final String state;
  final String country;
  final double lat;
  final double lng;
  final String tz;
  final double offset;
  final String region;

  const LocationEntry({
    required this.id,
    required this.name,
    required this.area,
    required this.state,
    required this.country,
    required this.lat,
    required this.lng,
    required this.tz,
    required this.offset,
    required this.region,
  });

  String get displayLabel => '$name, $state';

  factory LocationEntry.fromJson(Map<String, dynamic> j) => LocationEntry(
        id: j['id'] as String,
        name: j['name'] as String,
        area: j['area'] as String,
        state: j['state'] as String,
        country: j['country'] as String,
        lat: (j['lat'] as num).toDouble(),
        lng: (j['lng'] as num).toDouble(),
        tz: j['tz'] as String,
        offset: (j['offset'] as num).toDouble(),
        region: j['region'] as String,
      );
}

class HadithEntry {
  final String num;
  final String? ar;
  final String? en;
  final String? ur;
  final String? bn;
  final String? hi;
  final String gradeLabel;

  const HadithEntry({
    required this.num,
    this.ar,
    this.en,
    this.ur,
    this.bn,
    this.hi,
    this.gradeLabel = 'Refer to edition',
  });

  String textFor(String lang) {
    switch (lang) {
      case 'ar':
        return ar ?? en ?? '';
      case 'ur':
        return (ur?.isNotEmpty == true) ? ur! : (en ?? ar ?? '');
      case 'bn':
        return (bn?.isNotEmpty == true) ? bn! : (en ?? ar ?? '');
      case 'hi':
        return (hi?.isNotEmpty == true) ? hi! : (en ?? ar ?? '');
      default:
        return en ?? ar ?? '';
    }
  }

  bool hasLanguage(String lang) {
    switch (lang) {
      case 'ar':
        return ar?.isNotEmpty == true;
      case 'ur':
        return ur?.isNotEmpty == true;
      case 'bn':
        return bn?.isNotEmpty == true;
      case 'hi':
        return hi?.isNotEmpty == true;
      default:
        return en?.isNotEmpty == true;
    }
  }

  factory HadithEntry.fromJson(Map<String, dynamic> j) => HadithEntry(
        num: (j['n'] ?? j['num'] ?? '').toString(),
        ar: (j['ara'] ?? j['ar']) as String?,
        en: (j['eng'] ?? j['en']) as String?,
        ur: (j['urd'] ?? j['ur']) as String?,
        bn: (j['ben'] ?? j['bn']) as String?,
        hi: (j['hin'] ?? j['hi']) as String?,
        gradeLabel: (j['g'] as String?)?.isNotEmpty == true
            ? j['g'] as String
            : 'Authentic Collection',
      );
}

class DuaItem {
  final String id;
  final String category;
  final String title;
  final String type;
  final String source;
  final String grade;
  final String recommendedTime;
  final int repetitions;
  final String ar;
  final String en;
  final String hi;
  final String ur;
  final String bn;
  final String tr;
  final int surah;
  final int ayah;

  const DuaItem({
    required this.id,
    required this.category,
    required this.title,
    required this.type,
    required this.source,
    required this.grade,
    required this.recommendedTime,
    required this.repetitions,
    required this.ar,
    required this.en,
    required this.hi,
    required this.ur,
    required this.bn,
    required this.tr,
    this.surah = 0,
    this.ayah = 0,
  });

  String translationFor(String lang) {
    switch (lang) {
      case 'hi':
        return hi.isNotEmpty ? hi : en;
      case 'ur':
        return ur.isNotEmpty ? ur : en;
      case 'bn':
        return bn.isNotEmpty ? bn : en;
      case 'ar':
        return ar;
      default:
        return en;
    }
  }

  factory DuaItem.fromJson(Map<String, dynamic> j) => DuaItem(
        id: j['id'].toString(),
        category: (j['category'] ?? 'General').toString(),
        title: (j['title'] ?? '').toString(),
        type: (j['type'] ?? 'Quranic Dua').toString(),
        source: (j['source'] ?? '').toString(),
        grade: (j['grade'] ?? '').toString(),
        recommendedTime: (j['recommended_time'] ?? 'Anytime').toString(),
        repetitions: (j['repetitions'] as num?)?.toInt() ?? 1,
        ar: (j['ar'] ?? '').toString(),
        en: (j['en'] ?? '').toString(),
        hi: (j['hi'] ?? j['en'] ?? '').toString(),
        ur: (j['ur'] ?? j['en'] ?? '').toString(),
        bn: (j['bn'] ?? j['en'] ?? '').toString(),
        tr: (j['tr'] ?? '').toString(),
        surah: (j['surah'] as num?)?.toInt() ?? 0,
        ayah: (j['ayah'] as num?)?.toInt() ?? 0,
      );
}

List<dynamic> _parseJsonList(String raw) => jsonDecode(raw) as List<dynamic>;

List<HadithEntry> _parseHadithList(String raw) {
  final list = jsonDecode(raw) as List<dynamic>;
  return list
      .map((e) => HadithEntry.fromJson((e as Map).cast<String, dynamic>()))
      .toList();
}

/// Offline-first repository using PLAIN .json assets (fixing Android aapt2 .gz stripping!).
/// Bundles COMPLETE 114-surah Quran, 9 complete Hadith books (36,472+ hadiths),
/// complete Hisnul Muslim (266) + Quranic Duas (24), 99 Names, and 3 complete 114-surah Tafsirs.
class ContentRepository {
  ContentRepository._();
  static final ContentRepository instance = ContentRepository._();

  List<SurahMeta>? _surahs;
  List<List<QuranAyah>>? _uthmani;
  final Map<String, List<List<String>>> _translations = {};
  final Map<String, List<List<String>>> _tafsirs = {};
  List<LocationEntry>? _locations;
  List<Map<String, dynamic>>? _names99;
  List<DuaItem>? _allDuas;
  List<Map<String, dynamic>>? _taskhir;
  final Map<String, List<HadithEntry>> _hadiths = {};

  Future<List<dynamic>> _loadJsonList(String assetPath) async {
    final str = await rootBundle.loadString(assetPath);
    if (str.length > 500000) {
      return await compute(_parseJsonList, str);
    }
    return jsonDecode(str) as List<dynamic>;
  }

  Future<List<SurahMeta>> getSurahs() async {
    if (_surahs != null) return _surahs!;
    final list = await _loadJsonList('assets/data/quran_surahs.json');
    _surahs = list
        .map((e) => SurahMeta.fromJson((e as Map).cast<String, dynamic>()))
        .toList();
    return _surahs!;
  }

  Future<List<QuranAyah>> getSurahAyahs(int surahNumber) async {
    if (_uthmani == null) {
      final list = await _loadJsonList('assets/data/quran_uthmani.json');
      _uthmani = list.map((s) {
        final sm = (s as Map).cast<String, dynamic>();
        final n = (sm['n'] as num).toInt();
        final ayahs = (sm['a'] as List).map((a) {
          final am = (a as Map).cast<String, dynamic>();
          return QuranAyah(
            surah: n,
            numberInSurah: (am['i'] as num).toInt(),
            globalNumber: (am['g'] as num).toInt(),
            juz: (am['j'] as num).toInt(),
            page: (am['p'] as num).toInt(),
            hizbQuarter: (am['h'] as num).toInt(),
            ruku: (am['r'] as num).toInt(),
            manzil: (am['m'] as num).toInt(),
            sajda: am['sj'] == 1,
            arabic: am['t'] as String,
          );
        }).toList();
        return ayahs;
      }).toList();
    }
    return _uthmani![(surahNumber - 1).clamp(0, 113)];
  }

  Future<List<String>> getSurahTranslation(String edition, int surahNumber) async {
    if (!_translations.containsKey(edition)) {
      const assetMap = {
        'en': 'assets/data/quran_en_sahih.json',
        'hi': 'assets/data/quran_hi_hindi.json',
        'ur': 'assets/data/quran_ur_jalandhry.json',
        'bn': 'assets/data/quran_bn_bengali.json',
        'tr': 'assets/data/quran_en_transliteration.json',
      };
      final path = assetMap[edition] ?? assetMap['en']!;
      final list = await _loadJsonList(path);
      _translations[edition] =
          list.map((s) => (s as List).map((e) => e.toString()).toList()).toList();
    }
    return _translations[edition]![(surahNumber - 1).clamp(0, 113)];
  }

  /// Complete 114-surah offline Tafsir (en, ar, ur).
  Future<List<String>> getSurahTafsir(String lang, int surahNumber) async {
    final key = (lang == 'ar' || lang == 'ur') ? lang : 'en';
    if (!_tafsirs.containsKey(key)) {
      const pathMap = {
        'en': 'assets/data/tafsir_en_mukhtasar.json',
        'ar': 'assets/data/tafsir_ar_muyassar.json',
        'ur': 'assets/data/tafsir_ur_tazkirul.json',
      };
      final list = await _loadJsonList(pathMap[key]!);
      _tafsirs[key] =
          list.map((s) => (s as List).map((e) => e.toString()).toList()).toList();
    }
    return _tafsirs[key]![(surahNumber - 1).clamp(0, 113)];
  }

  Future<List<LocationEntry>> getLocations() async {
    if (_locations != null) return _locations!;
    final list = await _loadJsonList('assets/data/locations.json');
    _locations = list
        .map((e) => LocationEntry.fromJson((e as Map).cast<String, dynamic>()))
        .toList();
    return _locations!;
  }

  Future<List<Map<String, dynamic>>> getAsmaUlHusna() async {
    if (_names99 != null) return _names99!;
    final list = await _loadJsonList('assets/data/asma_ul_husna.json');
    _names99 = list.map((e) => (e as Map).cast<String, dynamic>()).toList();
    return _names99!;
  }

  /// Combined Quranic Duas (24) + Complete Hisnul Muslim (266) = 290 verified supplications!
  Future<List<DuaItem>> getQuranicDuas() async {
    if (_allDuas != null) return _allDuas!;
    final qList = await _loadJsonList('assets/data/quranic_duas.json');
    final hList = await _loadJsonList('assets/data/hisnul_muslim.json');
    _allDuas = [
      ...qList.map((e) => DuaItem.fromJson((e as Map).cast<String, dynamic>())),
      ...hList.map((e) => DuaItem.fromJson((e as Map).cast<String, dynamic>())),
    ];
    return _allDuas!;
  }

  Future<List<Map<String, dynamic>>> getTaskhirVerses() async {
    if (_taskhir != null) return _taskhir!;
    final list = await _loadJsonList('assets/data/taskhir_verses.json');
    _taskhir = list.map((e) => (e as Map).cast<String, dynamic>()).toList();
    return _taskhir!;
  }

  /// All 9 complete offline Hadith collections (36,472+ hadiths!).
  Future<List<HadithEntry>> getHadiths(String collection) async {
    if (_hadiths.containsKey(collection)) return _hadiths[collection]!;
    const pathMap = {
      'bukhari': 'assets/data/hadith_bukhari.json',
      'muslim': 'assets/data/hadith_muslim.json',
      'abudawud': 'assets/data/hadith_abudawud.json',
      'tirmidhi': 'assets/data/hadith_tirmidhi.json',
      'nasai': 'assets/data/hadith_nasai.json',
      'ibnmajah': 'assets/data/hadith_ibnmajah.json',
      'malik': 'assets/data/hadith_malik.json',
      'nawawi': 'assets/data/hadith_nawawi.json',
      'qudsi': 'assets/data/hadith_qudsi.json',
    };
    final path = pathMap[collection] ?? pathMap['nawawi']!;
    final raw = await rootBundle.loadString(path);
    final parsed = raw.length > 500000
        ? await compute(_parseHadithList, raw)
        : _parseHadithList(raw);
    _hadiths[collection] = parsed;
    return parsed;
  }

  Future<List<({int surah, int ayah, String text, String arabic})>> searchQuran(
    String query, {
    String edition = 'en',
    int limit = 40,
  }) async {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return [];
    final results = <({int surah, int ayah, String text, String arabic})>[];
    for (int s = 1; s <= 114; s++) {
      final ayahs = await getSurahAyahs(s);
      final trans = await getSurahTranslation(edition, s);
      for (int i = 0; i < ayahs.length; i++) {
        final t = i < trans.length ? trans[i] : '';
        if (t.toLowerCase().contains(q) || ayahs[i].arabic.contains(query.trim())) {
          results.add((
            surah: s,
            ayah: ayahs[i].numberInSurah,
            text: t,
            arabic: ayahs[i].arabic,
          ));
          if (results.length >= limit) return results;
        }
      }
    }
    return results;
  }

  Map<String, dynamic>? _storyLibrary;
  Map<String, String>? _surahIntros;

  /// MIT-licensed 211 sourced Islamic stories + 211 deep readings across 9 shelves (SamaOmmy/IQRA, 4cc11f4).
  Future<Map<String, dynamic>> getStoryLibrary() async {
    if (_storyLibrary != null) return _storyLibrary!;
    final raw = await rootBundle.loadString('assets/data/islamic_stories_211.json');
    _storyLibrary = jsonDecode(raw) as Map<String, dynamic>;
    return _storyLibrary!;
  }

  /// MIT-licensed 114 Surah introductions (SamaOmmy/IQRA, 4cc11f4).
  Future<Map<String, String>> getSurahIntros() async {
    if (_surahIntros != null) return _surahIntros!;
    final raw = await rootBundle.loadString('assets/data/surah_intros.json');
    final map = (jsonDecode(raw) as Map<String, dynamic>)['intros'] as Map<String, dynamic>;
    _surahIntros = map.map((k, v) => MapEntry(k, v.toString()));
    return _surahIntros!;
  }

  /// Returns cached real Surah name (e.g. "Al-Baqarah") immediately, or falls back to "Al-Fatihah" lookup.
  Future<String> getSurahName(int surahNumber) async {
    final surahs = await getSurahs();
    return surahs[(surahNumber - 1).clamp(0, surahs.length - 1)].englishName;
  }

  Map<String, dynamic>? _academyData;

  /// Independently authored offline Islamic Language Academy dataset (Qaida, Tajweed, Quranic Arabic, MSA/Saudi/Gulf, Hajj/Umrah, Urdu, Dialogues, Exercises).
  Future<Map<String, dynamic>> getLanguageAcademy() async {
    if (_academyData != null) return _academyData!;
    final raw = await rootBundle.loadString('assets/data/language_academy_data.json');
    _academyData = jsonDecode(raw) as Map<String, dynamic>;
    return _academyData!;
  }
}
