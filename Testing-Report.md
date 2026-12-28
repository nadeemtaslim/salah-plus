# SALAH PLUS v6.1.0 — Testing & QA Report

## Static Analysis & Automated Tests
- **`flutter analyze --no-fatal-infos --no-fatal-warnings`:** **0 errors, 0 warnings** (126 info deprecation hints only, primarily Flutter SDK lint advisories).
- **`flutter test`:** **10 / 10 tests PASSED**:
  1. Kolkata 27-Dec-2026 Karachi/Hanafi prayer calculation matches AlAdhan reference within ±2 min.
  2. Qibla bearing matches verified global cities (Kolkata, Delhi, Mumbai, London, New York) within 1°.
  3. Hijri date conversion handles years 1900–2100 + manual moon-sighting offset.
  4. Expired local masjid timetable never silently reuses old Jamaat timings.
  5. OCR timetable validator detects duplicates and flags AM/PM assumptions.
  6. Offline plain `.json` asset integrity: 114/6,236 Quran, 3 complete Tafsirs (EN/AR/UR), 266+ Hisnul Muslim, 99 Names, 9 Hadith books (`Bukhari > 7,000`, `Muslim > 7,000`, `Nawawi 42`, `Qudsi 40`), 5 languages, synonym search expansion.
  7. 15 CDN-verified Quran reciter URLs use working 64/128 kbps endpoints.
  8. Expanded v6/v6.1 Duas (**311 total**) contain `Hasbunallahu`, `Hasbiyallahu`, `Sayyidul Istighfar`, `Ayatul Kursi`, `Dua al-Karb`, `Allahummak-fineehim`, `Fala Takilni`, `Allahumma'jurni fi Musibati`, `Istikhara`, `Allahumma la Sahla`, and `Allahumma innaka Afuwwun`.
  9. **v6.1 Audited Datasets:** 12 prayer calculation methods (incl. Dubai `18.2°`, Singapore `20.0°`, Turkey `18.0°`, Qatar `90m`), **211 sourced Islamic stories + 211 deep readings across 9 shelves**, **114 Surah introductions**, real Surah names (`Al-Faatiha`, `Al-Baqara`, `An-Naas`).
  10. Animated full-screen SplashScreen widget boot test passes with zero crashes.

## Build & Package Verification
- **`aapt2 dump badging`:** `com.salahplus.app`, `versionName='6.1.0'`, `versionCode='2007'`, `minSdkVersion='24'`, `targetSdkVersion='35'`, `compileSdkVersion='36'`.
- **ZIP & R8 Resource Verification (`app-arm64-v8a-release.apk`):**
  - 27 plain `.json` datasets (`0` `.gz` files — immune to `aapt2` decompression issues).
  - 45 raw `.mp3` audio files (6.10 MiB — 8 authentic Adhans + 37 Arabic/Urdu alphabet letter sounds).
  - 5 `adhan_scene_` images, 0 `.mp4` files, XML widget & `FileProvider` configs intact.
- **External Audio Endpoint Check:** `archive.org` full 99 Names human recitation MP3 returned **HTTP 302 → 200 OK** (4,161,663 bytes).

## Honest Limitations (No Physical Android Device Attached)
- Automated builds, static analysis, unit/widget tests, `aapt2` resource checks, and APK zip audits were performed in this Linux CI environment.
- **Physical-device testing** (e.g., Samsung Galaxy S23 lock-screen Adhan wake-up, battery optimization exemptions, hardware magnetometer calibration, incoming phone call interruptions, airplane-mode cold launch) **was NOT executed here** and must be verified on a real Android phone.
- **Signing Key:** No private production keystore was provided in this environment; APKs are signed with `CN=Android Debug` (SHA-256 `fe40c506caa92158f88a576f06b777243e4ae83006dda80c1347887d27006498`). To publish on Google Play or update over a differently-signed release, re-sign with your own private release keystore.
- **Full Offline Quran Audio:** Bundling 6,236 MP3 files per reciter requires ~400 MB–1.2 GB+ per reciter and cannot fit inside a single standard APK; streaming uses 15 verified `cdn.islamic.network` reciters with gapless `MediaPlayer.setNextMediaPlayer()`.
- **Non-blocking Gradle Warning:** `share_plus` still applies legacy Kotlin Gradle Plugin (KGP); builds succeed cleanly today.
