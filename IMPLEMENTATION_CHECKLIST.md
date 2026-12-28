# SALAH PLUS v6.1.0 — Persistent Implementation Checklist

- [x] **Phase 1:** Full existing project audit + `backup/v5-baseline` branch (`90a168f`).
- [x] **Phase 2:** Cloned & inspected `IQRA` (MIT), `adhan-kotlin` (MIT), `al-azan-compose` (AGPL-3.0 ref-only), `quran_android` (GPL-3.0 ref-only).
- [x] **Phase 3:** Design polish, single-line Home header (`SALAH PLUS` / `By Haji Nadeem Taslim`), Tahajjud grid tile, removed `"Calculated"` & `"Completed"` labels, responsive `FittedBox` headers across screens, crisp bottom nav labels.
- [x] **Phase 4:** 12 Prayer Calculation Methods (`adhan-kotlin` MIT), Notification shade controls (`Stop Adhan`, `Mute`, `Remind +10m`), 3 independent daily notification toggles (Verse/Hadith/Dua), Auto Silent Mode (DND).
- [x] **Phase 5:** Real Surah names across Home, Quran Reader & Tafsir, 114 Surah introductions, single-row non-scrolling toolbar (`Reciter | Tafsir | Translit | Audio`), always-visible Kindle Book Mode (`Obsidian`/`Sepia`/`Ivory` + `Aa` sliders).
- [x] **Phase 6:** Daily Hadith `Read Full Hadith` deep-link, Daily Verse aligned Arabic + Audio/Bookmark/Share/`Read Tafsir`, 311-Dua Category Hub + 9 added Hisnul Muslim duas, 5-tier Wazifa + custom routines.
- [x] **Phase 7:** 211 sourced Islamic stories + 211 deep readings across 9 shelves (MIT), 6-course / 28-lesson Academy (added Seerah & Fiqh of Salah), 99 Names human recitation stream + offline speaker TTS.
- [x] **Phase 8:** Live Search in Settings/More, clamped text scaling (`0.9–1.15`, `1.18` senior mode), zero Download Manager link in navigation.
- [x] **Phase 9:** Plain `.json` verified datasets (no `.gz`), `flutter analyze` 0 errors / 0 warnings, `flutter test` **10 / 10 passed**.
- [x] **Phase 10:** Built & audited `arm64-v8a`, `armeabi-v7a`, Universal APK & AAB, generated `APK-Size-Report.md`, `Testing-Report.md`, `SHA256SUMS.txt`, and pushing v6.1.0 to GitHub.
