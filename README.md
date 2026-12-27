# SALAH PLUS — One App for Every Muslim

> **Your Complete Islamic Companion — Free Forever • Zero Ads • Zero Subscriptions • Zero Mandatory Login**
> Package ID: `com.salahplus.app`

## 📲 Download & Install on Android
Open one of the links below, tap **Download raw file** (or the download icon), and open the `.apk` to install:

- **Recommended (most modern 64-bit phones, 29 MB):** [downloads/SalahPlus-v1.0.0-arm64-v8a.apk](downloads/SalahPlus-v1.0.0-arm64-v8a.apk)
- **Older 32-bit Android phones (27 MB):** [downloads/SalahPlus-v1.0.0-armeabi-v7a.apk](downloads/SalahPlus-v1.0.0-armeabi-v7a.apk)
- **Universal APK — all devices (66 MB):** [downloads/SalahPlus-v1.0.0-universal.apk](downloads/SalahPlus-v1.0.0-universal.apk)
- **Play Store App Bundle (AAB, 64 MB):** [downloads/SalahPlus-v1.0.0.aab](downloads/SalahPlus-v1.0.0.aab)

> **Note:** These builds use a debug signing placeholder, so Android will ask to allow **Install unknown apps** when installing directly. Replace with your own release keystore before uploading to Google Play (`docs/PRIVACY_AND_RELEASE_GUIDE.md`).

---

# SALAH PLUS — One App for Every Muslim

> **Your Complete Islamic Companion — Free Forever.**
> Package ID: `com.salahplus.app` | Zero Ads • Zero Subscriptions • Zero Premium Locks • Zero Mandatory Login

![Salah Plus Icon](store/play_store_icon_512.png)

## Highlights
- **Exact Local Masjid Prayer System (Kolkata, India & Worldwide):** Strictly separates **Waqt**, **Azan**, **Jamaat**, **Khutbah**, and **Prayer End** across 5 modes (Verified Masjid, OCR Timetable Scanner/Validator, Manual Editor, Calculated, Hybrid). Never fabricates missing mosque times or silently reuses expired Jamaat schedules.
- **Complete Verified Holy Quran Offline (2.2 MB total bundle):** All **114 Surahs / 6,236 Ayahs** verbatim in Uthmani Arabic, English, Hindi, Urdu, Bengali, and English Transliteration — SHA-256 verified in `assets/data/content_manifest.json`.
- **Exactly Five Official Interface Languages:** English (`en`), Hindi (`hi`), Arabic (`ar`, RTL), Urdu (`ur`, RTL), Bengali (`bn`) with offline SIL Open Font License typography (`Inter`, `Amiri`, `Noto Nastaliq Urdu`, `Noto Sans Bengali`, `Noto Sans Devanagari`).
- **7 Luxury Material 3 Themes & Dynamic Backgrounds:** Royal Emerald, Makkah Black & Gold, Madinah Green, Pearl White, Midnight Blue, AMOLED Black, System Default + original Fajr/Sunrise/Dhuhr/Asr/Maghrib/Isha/Ramadan architectural artwork.
- **Native Android Integrations:** `AlarmManager.setExactAndAllowWhileIdle`, reboot/timezone rescheduler, foreground `MediaPlayer` audio service, hardware `SensorManager` Qibla compass, Notification Health Diagnostics, Test Adhan, Mosque Silent Mode (DND), and 3 Home Screen AppWidgets.
- **Complete Islamic Companion:** Hadith Library (Nawawi, Qudsi, Bukhari/Muslim starters + full Download Manager), Quranic Duas & Guided Azkar, 99 Names of Allah flashcards, Digital Tasbih, Salah Learning Academy (+ Kids Mode), Hajj & Umrah Companion, Hijri Calendar & Ramadan Mode, Private Prayer/Qaza Tracker, Zakat Calculator (India INR ₹ + Tola/Gram/Oz/Kg), Haramain Live Official Links, Nearby Halal Search, Unified Offline Search (with South Asian synonyms), and Source-Grounded Ask Salah Plus.
- **Backend & Mosque Admin Portal:** Includes `backend/supabase_schema.sql` (PostgreSQL/RLS) and standalone `admin_panel/index.html`.

## Repository Structure
```text
salah_plus/
├── lib/                  # Flutter source (core, features, shared)
├── android/              # Native Kotlin exact alarms, audio service, compass, widgets
├── assets/
│   ├── data/             # SHA-256 verified offline Quran, Hadith, Duas, 99 Names, locations
│   ├── fonts/            # Offline OFL fonts for all 5 languages
│   └── images/           # Original Salah Plus icon & 7 dynamic architectural backgrounds
├── backend/              # Supabase/PostgreSQL schema & RLS policies
├── admin_panel/          # Standalone Mosque Admin Web Dashboard
├── tools/                # Reproducible content importers & SHA-256 validators
├── store/                # Google Play Store 512px icon
├── docs/                 # Licensing Register, Privacy Policy, Release Guide, Checklist
└── test/                 # Automated unit & widget tests
```

## Build & Verify Commands
```bash
flutter pub get
flutter analyze
flutter test
flutter build apk --release
flutter build appbundle --release
```

To re-fetch and re-verify all Islamic datasets from official endpoints:
```bash
python3 tools/fetch_verified_content.py
python3 tools/build_derived_assets.py
```

## Documentation
- [Content Licensing & Source Register](docs/CONTENT_LICENSING_REGISTER.md)
- [Privacy Policy, Costs & Release Signing Guide](docs/PRIVACY_AND_RELEASE_GUIDE.md)
- [Development Checklist & Known Limitations](docs/DEVELOPMENT_CHECKLIST.md)
