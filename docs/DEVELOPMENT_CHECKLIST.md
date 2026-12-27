# SALAH PLUS — Development Checklist & Known Limitations

## Implemented & Verified in Codebase
- [x] **Package ID:** `com.salahplus.app` (Android Mobile & Tablet adaptive BottomNav / NavigationRail).
- [x] **Strict Free Forever:** Zero ad SDKs, zero IAP, zero subscriptions, zero mandatory login.
- [x] **Original Branding Assets:** Custom emerald-and-gold app icon (crescent + Kaaba + geometric star/plus), adaptive foreground/monochrome icons, notification icon, Play Store 512px icon, splash screen, and all 7 dynamic prayer-time architectural backgrounds (Fajr, Sunrise, Dhuhr, Asr, Maghrib, Isha, Ramadan).
- [x] **Exactly 5 Interface Languages:** English (`en`), Hindi (`hi`), Arabic (`ar`, RTL), Urdu (`ur`, RTL), Bengali (`bn`) — plus offline bundled OFL fonts (`Inter`, `Amiri`, `Noto Nastaliq Urdu`, `Noto Sans Bengali`, `Noto Sans Devanagari`).
- [x] **7 Luxury Material 3 Themes:** Royal Emerald, Makkah Black & Gold, Madinah Green, Pearl White, Midnight Blue, AMOLED Black, System Default + Senior Large Text mode.
- [x] **Verified Offline Content Bundle (2.2 MB gzipped, SHA-256 manifest):**
  - Complete **114 Surahs / 6,236 Ayahs** Holy Quran verbatim in Uthmani Arabic, English, Hindi, Urdu, Bengali, and English Transliteration.
  - Complete **99 Names of Allah** (Asma ul Husna).
  - Complete **40 Hadith Imam Nawawi** (AR/EN/BN) & **40 Hadith Qudsi** (AR/EN).
  - Verified starter **Sahih al-Bukhari (60)** & **Sahih Muslim (60)** (AR/EN/UR/BN) + real in-app Download Manager for full collections.
  - **24 verbatim Quranic Duas** (Rabbana, Prophets, Ayat al-Kursi, 3 Quls) & **9 verbatim Taskhir verses**.
  - **41 real city/neighborhood coordinates** including 20 Kolkata & West Bengal localities (zero fabricated mosque timetables!).
- [x] **Prayer Timing Engine:** Pure-Dart NOAA/Meeus astronomical calculator verified against AlAdhan Kolkata reference (`Karachi` & `Hanafi`), strict Waqt/Azan/Jamaat/Khutbah separation, 5 timing modes, expired-timetable safety fallback, Prayer Comparison screen, Monthly timetable export.
- [x] **My Masjid, Manual Timetable Editor & OCR Validator:** Saves Home/Office/Travel masjids, multiple Jummah/Eid/expiry dates, 5-language text timetable parser flagging AM/PM assumptions, duplicates, ordering errors & unusual gaps.
- [x] **Native Android Kotlin Integrations:** `AlarmManager.setExactAndAllowWhileIdle`, `BOOT_COMPLETED`/`TIMEZONE_CHANGED`/`TIME_SET` receiver, foreground `MediaPlayer` audio service, hardware `SensorManager` Qibla compass EventChannel, Notification Health Diagnostics, Test Adhan, DND Mosque Silent Mode, and **3 Home Screen AppWidgetProviders**.
- [x] **Full Feature Suite:** Quran Reader (multi-translation comparison, bookmarks, notes, copy/share, audio stream), Tafsir & Taskhir, Quran Audio Player, Hifz Spaced Repetition, Hadith Library, Dua & Guided Azkar, Digital Tasbih, 99 Names Flashcards, Salah Learning Academy (+ Kids Mode), Hajj & Umrah Companion (Tawaf/Sa'i counters), Hijri Calendar & Ramadan Mode, Private Prayer & Qaza Tracker, Zakat Calculator (India INR ₹ + Tola/Gram/Oz/Kg), Haramain Live Official Links, Nearby Halal Search, Unified Offline Search (with South Asian synonyms), Source-Grounded Ask Salah Plus, Download Manager, Privacy/JSON Backup/Data Wipe.
- [x] **Backend & Mosque Admin Portal:** `backend/supabase_schema.sql` (PostgreSQL + RLS + private verification docs + audit logs) and standalone `admin_panel/index.html`.
- [x] **Play Store Ready Assets:** `store/play_store_icon_512.png`, `docs/CONTENT_LICENSING_REGISTER.md`, `docs/PRIVACY_AND_RELEASE_GUIDE.md`.

## Honest Known Limitations & Next Steps Before Public Play Store Launch
1. **Licensed Adhan Audio MP3s:** Not bundled in APK to respect copyright. Add owner-licensed Makkah/Madinah/Fajr MP3s under `res/raw/` or Cloudflare R2 CDN.
2. **Camera ML Kit OCR Plugin:** Currently uses text/paste OCR validation (`TimetableScannerScreen`) to keep APK lightweight and avoid 25+ MB native ML Kit binaries; optionally add `google_mlkit_text_recognition` + `image_picker` in a later build if live camera scanning is prioritized.
3. **Hindi Hadith Editions:** Verbatim Hindi Hadith datasets are not currently included in `fawazahmed0/hadith-api`; UI transparently shows English + Arabic instead of fabricating Hindi translations.
4. **Full Bukhari/Muslim & Tafsir Packs:** Starter sets are bundled; full multi-MB collections download on demand via the Download Manager.
5. **Release Keystore Signing:** Release APK/AAB built in this environment use debug signing key as placeholder (`android/app/build.gradle.kts`). Sign with your own keystore before Play Store upload.
6. **Physical Device / Emulator Testing:** No Android emulator binary is installed in this cloud VM; unit & widget tests run on host Dart/Flutter, and Android compilation is verified via Gradle APK/AAB build. Always verify exact alarms, lock-screen Adhan audio, widgets, and hardware compass on physical Xiaomi, Samsung, OnePlus, and Pixel devices before launch.
7. **Live Mosque Backend:** Deploy `backend/supabase_schema.sql` to a Supabase project and wire its URL/anon key to enable live cross-device mosque verification sync.
8. **AI Recitation Tajweed Check:** Intentionally disabled until a validated Quranic-Arabic speech model is evaluated against qualified Qaris; Hifz studio recommends teacher verification.
9. **Translation Redistribution Permissions:** Confirm written redistribution permissions for each individual Quran/Hadith translation listed in `docs/CONTENT_LICENSING_REGISTER.md`.
