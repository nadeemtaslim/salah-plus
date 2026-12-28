import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'core/l10n/app_l10n.dart';
import 'core/services/settings_provider.dart';
import 'core/theme/salah_theme.dart';
import 'features/home/screens/home_screen.dart';
import 'features/home/screens/onboarding_screen.dart';
import 'features/home/screens/splash_screen.dart';
import 'features/library/screens/asma_ul_husna_screen.dart';
import 'features/library/screens/dua_azkar_screen.dart';
import 'features/library/screens/explore_islamic_hub_screen.dart';
import 'features/library/screens/hadith_library_screen.dart';
import 'features/library/screens/hajj_umrah_screen.dart';
import 'features/library/screens/islamic_learning_screen.dart';
import 'features/library/screens/language_academy_screen.dart';
import 'features/library/screens/library_screen.dart';
import 'features/library/screens/naat_meditation_screen.dart';
import 'features/library/screens/tasbih_screen.dart';
import 'features/library/screens/wakiya_history_screen.dart';
import 'features/library/screens/wazifa_screen.dart';
import 'features/lifestyle/screens/calendar_ramadan_screen.dart';
import 'features/lifestyle/screens/haramain_live_screen.dart';
import 'features/lifestyle/screens/nearby_services_screen.dart';
import 'features/lifestyle/screens/tracker_screen.dart';
import 'features/lifestyle/screens/zakat_screen.dart';
import 'features/more/screens/ask_salah_plus_screen.dart';
import 'features/more/screens/download_manager_screen.dart';
import 'features/more/screens/more_screen.dart';
import 'features/more/screens/search_screen.dart';
import 'features/more/screens/settings_screens.dart';
import 'features/prayer/screens/adhan_player_screen.dart';
import 'features/prayer/screens/adhan_settings_screen.dart';
import 'features/prayer/screens/manual_timetable_screen.dart';
import 'features/prayer/screens/monthly_timetable_screen.dart';
import 'features/prayer/screens/my_masjid_screen.dart';
import 'features/prayer/screens/prayer_comparison_screen.dart';
import 'features/prayer/screens/qibla_screen.dart';
import 'features/prayer/screens/salah_screen.dart';
import 'features/prayer/screens/timetable_scanner_screen.dart';
import 'features/quran/screens/quran_audio_screen.dart';
import 'features/quran/screens/quran_hifz_screen.dart';
import 'features/quran/screens/quran_home_screen.dart';
import 'features/quran/screens/quran_reader_screen.dart';
import 'features/quran/screens/surah_stories_screen.dart';
import 'features/quran/screens/tafsir_taskhir_screen.dart';
import 'shared/widgets/main_shell.dart';

final appRouter = GoRouter(
  initialLocation: '/splash',
  routes: [
    GoRoute(path: '/splash', builder: (_, __) => const SplashScreen()),
    GoRoute(path: '/onboarding', builder: (_, __) => const OnboardingScreen()),
    ShellRoute(
      builder: (context, state, child) {
        final loc = state.uri.path;
        final idx = loc.startsWith('/quran')
            ? 1
            : (loc.startsWith('/salah')
                ? 2
                : (loc.startsWith('/library')
                    ? 3
                    : (loc.startsWith('/more') ? 4 : 0)));
        return MainShell(currentIndex: idx, child: child);
      },
      routes: [
        GoRoute(path: '/home', builder: (_, __) => const HomeScreen()),
        GoRoute(path: '/quran', builder: (_, __) => const QuranHomeScreen()),
        GoRoute(path: '/salah', builder: (_, __) => const SalahScreen()),
        GoRoute(path: '/library', builder: (_, __) => const LibraryScreen()),
        GoRoute(path: '/more', builder: (_, __) => const MoreScreen()),
      ],
    ),
    GoRoute(
      path: '/quran/read/:surah',
      builder: (_, st) => QuranReaderScreen(
        surahNumber: int.tryParse(st.pathParameters['surah'] ?? '1') ?? 1,
        initialAyah: int.tryParse(st.uri.queryParameters['ayah'] ?? '1') ?? 1,
        startKindleMode: st.uri.queryParameters['kindle'] == '1',
      ),
    ),
    GoRoute(path: '/surah-stories', builder: (_, __) => const SurahStoriesScreen()),
    GoRoute(
      path: '/tafsir',
      builder: (_, st) => TafsirTaskhirScreen(
        initialSurah: int.tryParse(st.uri.queryParameters['surah'] ?? '1') ?? 1,
        initialAyah: int.tryParse(st.uri.queryParameters['ayah'] ?? '1') ?? 1,
        initialLang: st.uri.queryParameters['lang'],
      ),
    ),
    GoRoute(path: '/quran-audio', builder: (_, __) => const QuranAudioScreen()),
    GoRoute(path: '/quran-hifz', builder: (_, __) => const QuranHifzScreen()),
    GoRoute(path: '/monthly-timetable', builder: (_, __) => const MonthlyTimetableScreen()),
    GoRoute(path: '/masjid', builder: (_, __) => const MyMasjidScreen()),
    GoRoute(path: '/manual-timetable', builder: (_, __) => const ManualTimetableScreen()),
    GoRoute(path: '/timetable-scanner', builder: (_, __) => const TimetableScannerScreen()),
    GoRoute(path: '/prayer-comparison', builder: (_, __) => const PrayerComparisonScreen()),
    GoRoute(path: '/adhan', builder: (_, __) => const AdhanSettingsScreen()),
    GoRoute(
      path: '/adhan-player',
      builder: (_, st) => AdhanPlayerScreen(
        initialAdhanId: st.uri.queryParameters['id'],
        initialTitle: st.uri.queryParameters['title'],
      ),
    ),
    GoRoute(path: '/qibla', builder: (_, __) => const QiblaScreen()),
    GoRoute(
      path: '/hadith',
      builder: (_, st) => HadithLibraryScreen(
        initialCollection: st.uri.queryParameters['collection'],
        initialHadithNum: st.uri.queryParameters['num'],
      ),
    ),
    GoRoute(path: '/dua', builder: (_, __) => const DuaAzkarScreen()),
    GoRoute(path: '/azkar', builder: (_, __) => const DuaAzkarScreen(guidedAzkarMode: true)),
    GoRoute(path: '/tasbih', builder: (_, __) => const TasbihScreen()),
    GoRoute(path: '/names99', builder: (_, __) => const AsmaUlHusnaScreen()),
    GoRoute(path: '/learning', builder: (_, __) => const IslamicLearningScreen()),
    GoRoute(path: '/learn-languages', builder: (_, __) => const LanguageAcademyScreen()),
    GoRoute(path: '/explore', builder: (_, __) => const ExploreIslamicHubScreen()),
    GoRoute(path: '/wazifa', builder: (_, __) => const WazifaScreen()),
    GoRoute(path: '/naat-meditation', builder: (_, __) => const NaatMeditationScreen()),
    GoRoute(path: '/wakiya', builder: (_, __) => const WakiyaHistoryScreen()),
    GoRoute(path: '/hajj-umrah', builder: (_, __) => const HajjUmrahScreen()),
    GoRoute(path: '/calendar', builder: (_, __) => const CalendarRamadanScreen()),
    GoRoute(path: '/tracker', builder: (_, __) => const TrackerScreen()),
    GoRoute(path: '/zakat', builder: (_, __) => const ZakatScreen()),
    GoRoute(path: '/haramain', builder: (_, __) => const HaramainLiveScreen()),
    GoRoute(path: '/nearby', builder: (_, __) => const NearbyServicesScreen()),
    GoRoute(path: '/search', builder: (_, __) => const SearchScreen()),
    GoRoute(path: '/ask', builder: (_, __) => const AskSalahPlusScreen()),
    GoRoute(path: '/bookmarks', builder: (_, __) => const BookmarksNotesScreen()),
    GoRoute(path: '/downloads', builder: (_, __) => const DownloadManagerScreen()),
    GoRoute(path: '/settings/appearance', builder: (_, __) => const AppearanceSettingsScreen()),
    GoRoute(path: '/settings/language', builder: (_, __) => const LanguageSettingsScreen()),
    GoRoute(path: '/settings/privacy', builder: (_, __) => const PrivacyBackupScreen()),
    GoRoute(path: '/settings/widgets', builder: (_, __) => const WidgetsSettingsScreen()),
    GoRoute(path: '/settings/sources', builder: (_, __) => const SourcesLicensesScreen()),
    GoRoute(path: '/settings/about', builder: (_, __) => const AboutScreen()),
  ],
);

class SalahPlusApp extends ConsumerWidget {
  const SalahPlusApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsProvider);
    final langObj = AppLanguage.fromCode(s.appLanguage);
    final mode = switch (s.themePreset) {
      AppThemePreset.pearlWhite ||
      AppThemePreset.madinahGreen ||
      AppThemePreset.royalEmerald =>
        ThemeMode.light,
      AppThemePreset.makkahBlackGold ||
      AppThemePreset.midnightBlue ||
      AppThemePreset.amoledBlack =>
        ThemeMode.dark,
      AppThemePreset.system => ThemeMode.system,
    };

    return MaterialApp.router(
      title: 'SALAH PLUS',
      debugShowCheckedModeBanner: false,
      routerConfig: appRouter,
      locale: langObj.locale,
      supportedLocales: AppLanguage.supported.map((e) => e.locale).toList(),
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: SalahTheme.light(preset: s.themePreset, lang: s.appLanguage),
      darkTheme: SalahTheme.dark(preset: s.themePreset, lang: s.appLanguage),
      themeMode: mode,
      builder: (context, child) {
        final mq = MediaQuery.of(context);
        final clampedScaler = s.seniorLargeText
            ? const TextScaler.linear(1.18)
            : mq.textScaler.clamp(minScaleFactor: 0.9, maxScaleFactor: 1.15);
        return Directionality(
          textDirection: langObj.isRtl ? TextDirection.rtl : TextDirection.ltr,
          child: MediaQuery(
            data: mq.copyWith(textScaler: clampedScaler),
            child: child ?? const SizedBox.shrink(),
          ),
        );
      },
    );
  }
}
