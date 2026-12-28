import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/salah_theme.dart';

class AppSettings {
  final String appLanguage; // ONLY: en, hi, ar, ur, bn
  final String quranTranslationLang;
  final String hadithTranslationLang;
  final String duaTranslationLang;
  final bool showTransliteration;
  final bool showMultiTranslation;
  final bool showDynamicBackgrounds;
  final bool enableAnimations;
  final bool seniorLargeText;
  final bool onboardingDone;
  final String userName;
  final String locationId;
  final double latitude;
  final double longitude;
  final String cityName;
  final String stateName;
  final String countryName;
  final double utcOffsetHours;
  final String calculationMethod;
  final String asrSchool;
  final int hijriOffsetDays;
  final String selectedAdhan; // adhan_makkah, adhan_madinah, adhan_fajr, adhan_short, custom, silent
  final bool adhanShowVisual;
  final String? customAdhanUri;
  final String? customAdhanName;
  final bool dailyHadithEnabled;
  final int dailyHadithHour;
  final bool dailyVerseEnabled;
  final int dailyVerseHour;
  final bool dailyDuaEnabled;
  final int dailyDuaHour;
  final int walkMinutesToMasjid;
  final int prepMinutesToMasjid;
  final Map<String, int> prayerMinuteAdjustments;
  final AppThemePreset themePreset;
  final int lastSurah;
  final int lastAyah;
  final int dailyQuranGoalAyahs;
  final String prayerMode;
  final String? selectedMasjidId;
  final bool wifiOnlyDownloads;
  final String updateRepoOwner; // Main repository: nadeemtaslim
  final String updateRepoName; // salah-plus

  const AppSettings({
    this.appLanguage = 'en',
    this.quranTranslationLang = 'en',
    this.hadithTranslationLang = 'en',
    this.duaTranslationLang = 'en',
    this.showTransliteration = true,
    this.showMultiTranslation = false,
    this.showDynamicBackgrounds = true,
    this.enableAnimations = true,
    this.seniorLargeText = false,
    this.onboardingDone = false,
    this.userName = '',
    this.locationId = 'kolkata',
    this.latitude = 22.5726,
    this.longitude = 88.3639,
    this.cityName = 'Kolkata',
    this.stateName = 'West Bengal',
    this.countryName = 'India',
    this.utcOffsetHours = 5.5,
    this.calculationMethod = 'karachi',
    this.asrSchool = 'hanafi',
    this.hijriOffsetDays = 0,
    this.selectedAdhan = 'adhan_makkah',
    this.adhanShowVisual = true,
    this.customAdhanUri,
    this.customAdhanName,
    this.dailyHadithEnabled = true,
    this.dailyHadithHour = 8,
    this.dailyVerseEnabled = true,
    this.dailyVerseHour = 7,
    this.dailyDuaEnabled = true,
    this.dailyDuaHour = 19,
    this.walkMinutesToMasjid = 10,
    this.prepMinutesToMasjid = 5,
    this.prayerMinuteAdjustments = const {
      'fajr': 0,
      'sunrise': 0,
      'dhuhr': 0,
      'asr': 0,
      'maghrib': 0,
      'isha': 0,
    },
    this.themePreset = AppThemePreset.royalEmerald,
    this.lastSurah = 1,
    this.lastAyah = 1,
    this.dailyQuranGoalAyahs = 20,
    this.prayerMode = 'hybrid',
    this.selectedMasjidId,
    this.wifiOnlyDownloads = true,
    this.updateRepoOwner = 'nadeemtaslim',
    this.updateRepoName = 'salah-plus',
  });

  String get resolvedAdhanUrl {
    if (selectedAdhan == 'silent') return '';
    if (selectedAdhan == 'custom' && customAdhanUri != null && customAdhanUri!.isNotEmpty) {
      return customAdhanUri!;
    }
    return 'raw://$selectedAdhan';
  }

  AppSettings copyWith({
    String? appLanguage,
    String? quranTranslationLang,
    String? hadithTranslationLang,
    String? duaTranslationLang,
    bool? showTransliteration,
    bool? showMultiTranslation,
    bool? showDynamicBackgrounds,
    bool? enableAnimations,
    bool? seniorLargeText,
    bool? onboardingDone,
    String? userName,
    String? locationId,
    double? latitude,
    double? longitude,
    String? cityName,
    String? stateName,
    String? countryName,
    double? utcOffsetHours,
    String? calculationMethod,
    String? asrSchool,
    int? hijriOffsetDays,
    String? selectedAdhan,
    bool? adhanShowVisual,
    String? customAdhanUri,
    String? customAdhanName,
    bool? dailyHadithEnabled,
    int? dailyHadithHour,
    bool? dailyVerseEnabled,
    int? dailyVerseHour,
    bool? dailyDuaEnabled,
    int? dailyDuaHour,
    int? walkMinutesToMasjid,
    int? prepMinutesToMasjid,
    Map<String, int>? prayerMinuteAdjustments,
    AppThemePreset? themePreset,
    int? lastSurah,
    int? lastAyah,
    int? dailyQuranGoalAyahs,
    String? prayerMode,
    String? selectedMasjidId,
    bool clearMasjidId = false,
    bool? wifiOnlyDownloads,
    String? updateRepoOwner,
    String? updateRepoName,
  }) {
    return AppSettings(
      appLanguage: appLanguage ?? this.appLanguage,
      quranTranslationLang: quranTranslationLang ?? this.quranTranslationLang,
      hadithTranslationLang:
          hadithTranslationLang ?? this.hadithTranslationLang,
      duaTranslationLang: duaTranslationLang ?? this.duaTranslationLang,
      showTransliteration: showTransliteration ?? this.showTransliteration,
      showMultiTranslation: showMultiTranslation ?? this.showMultiTranslation,
      showDynamicBackgrounds:
          showDynamicBackgrounds ?? this.showDynamicBackgrounds,
      enableAnimations: enableAnimations ?? this.enableAnimations,
      seniorLargeText: seniorLargeText ?? this.seniorLargeText,
      onboardingDone: onboardingDone ?? this.onboardingDone,
      userName: userName ?? this.userName,
      locationId: locationId ?? this.locationId,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      cityName: cityName ?? this.cityName,
      stateName: stateName ?? this.stateName,
      countryName: countryName ?? this.countryName,
      utcOffsetHours: utcOffsetHours ?? this.utcOffsetHours,
      calculationMethod: calculationMethod ?? this.calculationMethod,
      asrSchool: asrSchool ?? this.asrSchool,
      hijriOffsetDays: hijriOffsetDays ?? this.hijriOffsetDays,
      selectedAdhan: selectedAdhan ?? this.selectedAdhan,
      adhanShowVisual: adhanShowVisual ?? this.adhanShowVisual,
      customAdhanUri: customAdhanUri ?? this.customAdhanUri,
      customAdhanName: customAdhanName ?? this.customAdhanName,
      dailyHadithEnabled: dailyHadithEnabled ?? this.dailyHadithEnabled,
      dailyHadithHour: dailyHadithHour ?? this.dailyHadithHour,
      dailyVerseEnabled: dailyVerseEnabled ?? this.dailyVerseEnabled,
      dailyVerseHour: dailyVerseHour ?? this.dailyVerseHour,
      dailyDuaEnabled: dailyDuaEnabled ?? this.dailyDuaEnabled,
      dailyDuaHour: dailyDuaHour ?? this.dailyDuaHour,
      walkMinutesToMasjid: walkMinutesToMasjid ?? this.walkMinutesToMasjid,
      prepMinutesToMasjid: prepMinutesToMasjid ?? this.prepMinutesToMasjid,
      prayerMinuteAdjustments:
          prayerMinuteAdjustments ?? this.prayerMinuteAdjustments,
      themePreset: themePreset ?? this.themePreset,
      lastSurah: lastSurah ?? this.lastSurah,
      lastAyah: lastAyah ?? this.lastAyah,
      dailyQuranGoalAyahs: dailyQuranGoalAyahs ?? this.dailyQuranGoalAyahs,
      prayerMode: prayerMode ?? this.prayerMode,
      selectedMasjidId:
          clearMasjidId ? null : (selectedMasjidId ?? this.selectedMasjidId),
      wifiOnlyDownloads: wifiOnlyDownloads ?? this.wifiOnlyDownloads,
      updateRepoOwner: updateRepoOwner ?? this.updateRepoOwner,
      updateRepoName: updateRepoName ?? this.updateRepoName,
    );
  }
}

class SettingsNotifier extends StateNotifier<AppSettings> {
  SettingsNotifier() : super(const AppSettings()) {
    _load();
  }

  Future<void> _load() async {
    final sp = await SharedPreferences.getInstance();
    final adj = <String, int>{
      'fajr': sp.getInt('adj_fajr') ?? 0,
      'sunrise': sp.getInt('adj_sunrise') ?? 0,
      'dhuhr': sp.getInt('adj_dhuhr') ?? 0,
      'asr': sp.getInt('adj_asr') ?? 0,
      'maghrib': sp.getInt('adj_maghrib') ?? 0,
      'isha': sp.getInt('adj_isha') ?? 0,
    };
    state = AppSettings(
      appLanguage: sp.getString('app_lang') ?? 'en',
      quranTranslationLang: sp.getString('quran_lang') ?? 'en',
      hadithTranslationLang: sp.getString('hadith_lang') ?? 'en',
      duaTranslationLang: sp.getString('dua_lang') ?? 'en',
      showTransliteration: sp.getBool('show_translit') ?? true,
      showMultiTranslation: sp.getBool('show_multi_trans') ?? false,
      showDynamicBackgrounds: sp.getBool('show_dyn_bg') ?? true,
      enableAnimations: sp.getBool('enable_anim') ?? true,
      seniorLargeText: sp.getBool('senior_large_text') ?? false,
      onboardingDone: sp.getBool('onboarding_done') ?? false,
      userName: sp.getString('user_name') ?? '',
      locationId: sp.getString('loc_id') ?? 'kolkata',
      latitude: sp.getDouble('loc_lat') ?? 22.5726,
      longitude: sp.getDouble('loc_lng') ?? 88.3639,
      cityName: sp.getString('loc_city') ?? 'Kolkata',
      stateName: sp.getString('loc_state') ?? 'West Bengal',
      countryName: sp.getString('loc_country') ?? 'India',
      utcOffsetHours: sp.getDouble('loc_offset') ?? 5.5,
      calculationMethod: sp.getString('calc_method') ?? 'karachi',
      asrSchool: sp.getString('asr_school') ?? 'hanafi',
      hijriOffsetDays: sp.getInt('hijri_offset') ?? 0,
      selectedAdhan: sp.getString('selected_adhan') ?? 'adhan_makkah',
      adhanShowVisual: sp.getBool('adhan_show_visual') ?? true,
      customAdhanUri: sp.getString('custom_adhan_uri'),
      customAdhanName: sp.getString('custom_adhan_name'),
      dailyHadithEnabled: sp.getBool('daily_hadith_enabled') ?? true,
      dailyHadithHour: sp.getInt('daily_hadith_hour') ?? 8,
      dailyVerseEnabled: sp.getBool('daily_verse_enabled') ?? true,
      dailyVerseHour: sp.getInt('daily_verse_hour') ?? 7,
      dailyDuaEnabled: sp.getBool('daily_dua_enabled') ?? true,
      dailyDuaHour: sp.getInt('daily_dua_hour') ?? 19,
      walkMinutesToMasjid: sp.getInt('walk_min') ?? 10,
      prepMinutesToMasjid: sp.getInt('prep_min') ?? 5,
      prayerMinuteAdjustments: adj,
      themePreset: AppThemePresetX.fromKey(sp.getString('theme_preset')),
      lastSurah: sp.getInt('last_surah') ?? 1,
      lastAyah: sp.getInt('last_ayah') ?? 1,
      dailyQuranGoalAyahs: sp.getInt('quran_goal') ?? 20,
      prayerMode: sp.getString('prayer_mode') ?? 'hybrid',
      selectedMasjidId: sp.getString('selected_masjid_id'),
      wifiOnlyDownloads: sp.getBool('wifi_only_dl') ?? true,
      updateRepoOwner: sp.getString('update_repo_owner') ?? 'nadeemtaslim',
      updateRepoName: sp.getString('update_repo_name') ?? 'salah-plus',
    );
  }

  Future<void> update(AppSettings Function(AppSettings current) fn) async {
    final next = fn(state);
    state = next;
    final sp = await SharedPreferences.getInstance();
    await sp.setString('app_lang', next.appLanguage);
    await sp.setString('quran_lang', next.quranTranslationLang);
    await sp.setString('hadith_lang', next.hadithTranslationLang);
    await sp.setString('dua_lang', next.duaTranslationLang);
    await sp.setBool('show_translit', next.showTransliteration);
    await sp.setBool('show_multi_trans', next.showMultiTranslation);
    await sp.setBool('show_dyn_bg', next.showDynamicBackgrounds);
    await sp.setBool('enable_anim', next.enableAnimations);
    await sp.setBool('senior_large_text', next.seniorLargeText);
    await sp.setBool('onboarding_done', next.onboardingDone);
    await sp.setString('user_name', next.userName);
    await sp.setString('loc_id', next.locationId);
    await sp.setDouble('loc_lat', next.latitude);
    await sp.setDouble('loc_lng', next.longitude);
    await sp.setString('loc_city', next.cityName);
    await sp.setString('loc_state', next.stateName);
    await sp.setString('loc_country', next.countryName);
    await sp.setDouble('loc_offset', next.utcOffsetHours);
    await sp.setString('calc_method', next.calculationMethod);
    await sp.setString('asr_school', next.asrSchool);
    await sp.setInt('hijri_offset', next.hijriOffsetDays);
    await sp.setString('selected_adhan', next.selectedAdhan);
    await sp.setBool('adhan_show_visual', next.adhanShowVisual);
    if (next.customAdhanUri != null) {
      await sp.setString('custom_adhan_uri', next.customAdhanUri!);
    }
    if (next.customAdhanName != null) {
      await sp.setString('custom_adhan_name', next.customAdhanName!);
    }
    await sp.setBool('daily_hadith_enabled', next.dailyHadithEnabled);
    await sp.setInt('daily_hadith_hour', next.dailyHadithHour);
    await sp.setBool('daily_verse_enabled', next.dailyVerseEnabled);
    await sp.setInt('daily_verse_hour', next.dailyVerseHour);
    await sp.setBool('daily_dua_enabled', next.dailyDuaEnabled);
    await sp.setInt('daily_dua_hour', next.dailyDuaHour);
    await sp.setInt('walk_min', next.walkMinutesToMasjid);
    await sp.setInt('prep_min', next.prepMinutesToMasjid);
    await sp.setString('theme_preset', next.themePreset.key);
    await sp.setInt('last_surah', next.lastSurah);
    await sp.setInt('last_ayah', next.lastAyah);
    await sp.setInt('quran_goal', next.dailyQuranGoalAyahs);
    await sp.setString('prayer_mode', next.prayerMode);
    if (next.selectedMasjidId != null) {
      await sp.setString('selected_masjid_id', next.selectedMasjidId!);
    } else {
      await sp.remove('selected_masjid_id');
    }
    await sp.setBool('wifi_only_dl', next.wifiOnlyDownloads);
    await sp.setString('update_repo_owner', next.updateRepoOwner);
    await sp.setString('update_repo_name', next.updateRepoName);
    for (final entry in next.prayerMinuteAdjustments.entries) {
      await sp.setInt('adj_${entry.key}', entry.value);
    }
  }
}

final settingsProvider =
    StateNotifierProvider<SettingsNotifier, AppSettings>((ref) {
  return SettingsNotifier();
});
