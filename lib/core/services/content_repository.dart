import 'dart:convert';
import 'dart:io';
import 'package:archive/archive.dart';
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
  final Map<String, dynamic> reference;
  final List<dynamic> grades;

  const HadithEntry({
    required this.num,
    this.ar,
    this.en,
    this.ur,
    this.bn,
    this.hi,
    this.reference = const {},
    this.grades = const [],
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

  String get gradeLabel {
    if (grades.isEmpty) return 'Refer to edition';
    final g = grades.first;
    if (g is Map) {
      final name = g['name'] ?? '';
      final grade = g['grade'] ?? '';
      return '$grade${name.toString().isNotEmpty ? ' ($name)' : ''}';
    }
    return g.toString();
  }

  factory HadithEntry.fromJson(Map<String, dynamic> j) => HadithEntry(
        num: j['num'].toString(),
        ar: j['ara'] as String?,
        en: j['eng'] as String?,
        ur: j['urd'] as String?,
        bn: j['ben'] as String?,
        hi: j['hin'] as String?,
        reference: (j['reference'] as Map?)?.cast<String, dynamic>() ?? {},
        grades: (j['grades'] as List?) ?? [],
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
  });

  String translationFor(String lang) {
    switch (lang) {
      case 'hi':
        return hi;
      case 'ur':
        return ur;
      case 'bn':
        return bn;
      case 'ar':
        return ar;
      default:
        return en;
    }
  }

  factory DuaItem.fromJson(Map<String, dynamic> j) => DuaItem(
        id: j['id'].toString(),
        category: j['category'] ?? 'General',
        title: j['title'] ?? '',
        type: j['type'] ?? 'Quranic Dua',
        source: j['source'] ?? '',
        grade: j['grade'] ?? '',
        recommendedTime: j['recommended_time'] ?? 'Anytime',
        repetitions: (j['repetitions'] as num?)?.toInt() ?? 1,
        ar: j['ar'] ?? '',
        en: j['en'] ?? '',
        hi: j['hi'] ?? j['en'] ?? '',
        ur: j['ur'] ?? j['en'] ?? '',
        bn: j['bn'] ?? j['en'] ?? '',
        tr: j['tr'] ?? '',
      );
}

/// Offline-first repository serving all SHA-256 verified bundled assets
/// (114 Surahs / 6,236 Ayahs in AR, EN, HI, UR, BN, Transliteration + 99 Names + Hadith + Duas + Taskhir + Locations).
class ContentRepository {
  ContentRepository._();
  static final ContentRepository instance = ContentRepository._();

  List<SurahMeta>? _surahs;
  List<List<QuranAyah>>? _uthmani;
  final Map<String, List<List<String>>> _translations = {};
  List<LocationEntry>? _locations;
  List<Map<String, dynamic>>? _names99;
  List<DuaItem>? _quranicDuas;
  List<Map<String, dynamic>>? _taskhir;
  final Map<String, List<HadithEntry>> _hadiths = {};

  static List<int> _decodeGzip(Uint8List bytes) {
    if (!kIsWeb) {
      try {
        return gzip.decode(bytes);
      } catch (_) {}
    }
    return const GZipDecoder().decodeBytes(bytes);
  }

  Future<dynamic> _loadGzJson(String assetPath) async {
    final bd = await rootBundle.load(assetPath);
    final raw = bd.buffer.asUint8List(bd.offsetInBytes, bd.lengthInBytes);
    final decoded = _decodeGzip(raw);
    return jsonDecode(utf8.decode(decoded));
  }

  Future<dynamic> _loadJson(String assetPath) async {
    final str = await rootBundle.loadString(assetPath);
    return jsonDecode(str);
  }

  Future<List<SurahMeta>> getSurahs() async {
    if (_surahs != null) return _surahs!;
    final list = await _loadJson('assets/data/quran_surahs.json') as List;
    _surahs = list.map((e) => SurahMeta.fromJson(e)).toList();
    return _surahs!;
  }

  Future<List<QuranAyah>> getSurahAyahs(int surahNumber) async {
    if (_uthmani == null) {
      final list = await _loadGzJson('assets/data/quran_uthmani.json.gz') as List;
      _uthmani = list.map((s) {
        final n = (s['n'] as num).toInt();
        final ayahs = (s['a'] as List).map((a) {
          return QuranAyah(
            surah: n,
            numberInSurah: (a['i'] as num).toInt(),
            globalNumber: (a['g'] as num).toInt(),
            juz: (a['j'] as num).toInt(),
            page: (a['p'] as num).toInt(),
            hizbQuarter: (a['h'] as num).toInt(),
            ruku: (a['r'] as num).toInt(),
            manzil: (a['m'] as num).toInt(),
            sajda: a['sj'] == 1,
            arabic: a['t'] as String,
          );
        }).toList();
        return ayahs;
      }).toList();
    }
    return _uthmani![surahNumber - 1];
  }

  Future<List<String>> getSurahTranslation(String edition, int surahNumber) async {
    if (!_translations.containsKey(edition)) {
      final assetMap = {
        'en': 'assets/data/quran_en_sahih.json.gz',
        'hi': 'assets/data/quran_hi_hindi.json.gz',
        'ur': 'assets/data/quran_ur_jalandhry.json.gz',
        'bn': 'assets/data/quran_bn_bengali.json.gz',
        'tr': 'assets/data/quran_en_transliteration.json.gz',
      };
      final path = assetMap[edition] ?? assetMap['en']!;
      final list = await _loadGzJson(path) as List;
      _translations[edition] =
          list.map((s) => (s as List).map((e) => e.toString()).toList()).toList();
    }
    return _translations[edition]![surahNumber - 1];
  }

  Future<List<LocationEntry>> getLocations() async {
    if (_locations != null) return _locations!;
    final list = await _loadJson('assets/data/locations.json') as List;
    _locations = list.map((e) => LocationEntry.fromJson(e)).toList();
    return _locations!;
  }

  Future<List<Map<String, dynamic>>> getAsmaUlHusna() async {
    if (_names99 != null) return _names99!;
    final list = await _loadJson('assets/data/asma_ul_husna.json') as List;
    _names99 = list.map((e) => (e as Map).cast<String, dynamic>()).toList();
    return _names99!;
  }

  Future<List<DuaItem>> getQuranicDuas() async {
    if (_quranicDuas != null) return _quranicDuas!;
    final list = await _loadJson('assets/data/quranic_duas.json') as List;
    _quranicDuas = list.map((e) => DuaItem.fromJson(e)).toList();
    return _quranicDuas!;
  }

  Future<List<Map<String, dynamic>>> getTaskhirVerses() async {
    if (_taskhir != null) return _taskhir!;
    final list = await _loadJson('assets/data/taskhir_verses.json') as List;
    _taskhir = list.map((e) => (e as Map).cast<String, dynamic>()).toList();
    return _taskhir!;
  }

  Future<List<HadithEntry>> getHadiths(String collection) async {
    if (_hadiths.containsKey(collection)) return _hadiths[collection]!;
    final pathMap = {
      'nawawi': 'assets/data/hadith_nawawi.json.gz',
      'qudsi': 'assets/data/hadith_qudsi.json.gz',
      'bukhari': 'assets/data/hadith_bukhari_starter.json.gz',
      'muslim': 'assets/data/hadith_muslim_starter.json.gz',
    };
    final path = pathMap[collection] ?? pathMap['nawawi']!;
    final list = await _loadGzJson(path) as List;
    final parsed = list.map((e) => HadithEntry.fromJson(e)).toList();
    _hadiths[collection] = parsed;
    return parsed;
  }

  /// Fast offline search across all 114 surahs / 6,236 ayahs in selected edition.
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
}
