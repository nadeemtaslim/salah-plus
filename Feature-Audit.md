# SALAH PLUS — Feature Audit Matrix (v6.1.0)

**Application:** SALAH PLUS (`com.salahplus.app`)  
**Creator:** Haji Nadeem Taslim  
**Framework:** Flutter 3.50 / Dart 3.14 + Native Android Kotlin (`AdhanAlarmReceiver`, `AdhanAudioService`, `SalahPlusWidgetProvider`, `MainActivity`)  
**Baseline Backup Branch:** `backup/v5-baseline` (`90a168f`)

| Feature | Previous Status (v5.0.0) | Current Status (v6.1.0) | Enhancement Made | Offline? | Test Result | Remaining Limitations |
| --- | --- | --- | --- | --- | --- | --- |
| Home Header & Branding | Truncated on narrow phones (`SALAH ...`) | **Completed** | Reduced top icons to 2 (Search + Settings), wrapped `SALAH PLUS` & `By Haji Nadeem Taslim` in `FittedBox` | Yes | Verified | — |
| Home Prayer Grid & Tahajjud | 5 prayers, no Tahajjud, `"Calculated"` label | **Completed** | 2×3 balanced grid incl. **Tahajjud** (Last Third of Night), removed `"Calculated"` & `"Completed"` labels | Yes | Unit tested | Single window label; detailed night windows inside Salah tab |
| Continue Reading & Surah Names | Generic `"Surah 1"`, `"Surah 2"` | **Completed** | Real Surah names (`Al-Faatiha`, `Al-Baqara`, etc.) across Home, Tafsir & Quran Reader nav | Yes | Unit tested | Secondary sub-screens can be further unified |
| Daily Quran Verse Card | Hardcoded link `2:255`, missing controls | **Completed** | Fixed centered Arabic alignment (`height: 2.05`), transliteration, **Audio (TTS)**, **Bookmark**, **Share**, **Read Tafsir** deep-link | Yes | Verified | — |
| Daily Hadith Card | Truncated text, no full-read button | **Completed** | Added **`Read Full Hadith`** deep-link routing directly to `/hadith?collection=nawawi&num=...` | Yes | Verified | — |
| Quran Reader Header & Toolbar | Small Surah title, horizontal-scrolling chips | **Completed** | Crisp 19pt `FittedBox` Surah title, 2 top icons, 4 `Expanded` pills fitting ONE screen (`Reciter \| Tafsir \| Translit \| Audio`) | Yes | Verified | — |
| Kindle Book Mode Quran | Hidden/unclickable settings | **Completed** | **Always-visible** top/bottom controls: Obsidian/Sepia/Ivory themes, `Aa` settings pill, font & line-spacing sliders, page-swipe, bookmark | Yes | Verified | — |
| Complete Tafsir & Tazkir | Generic Surah dropdown (`Surah 1`) | **Completed** | Real Surah names dropdown, **114 Surah introductions** (MIT), deep-link `?surah=&ayah=&lang=`, Share button | Yes | Unit tested | 3 complete editions (EN/AR/UR); Ibn Kathir/Jalalayn not yet bundled |
| Quran Audio & Reciters | 15 reciters, gapless `setNextMediaPlayer()` | **Retained** | Retained 15 CDN-verified reciters (64/128kbps) + per-verse play + toggleable bottom bar | Streaming (online) | URLs tested | Full offline Quran audio (6,236 MP3s) exceeds APK size limits (~400MB–1GB+) |
| Complete Hadith Library | 9 books / 36,472+ hadiths | **Enhanced** | Added deep-link `initialCollection`/`initialHadithNum` query param support | Yes | Unit tested | Hin/BN/UR coverage varies by upstream edition |
| Dua & Azkar Library | 302 Duas, chip filter only | **Enhanced** | Added 9 missing Hisnul Muslim duas (**311 total**), **Category Hub** with live counts, offline Arabic speaker TTS | Yes | Unit tested | — |
| 99 Names of Allah (Asma-ul-Husna) | No audio playback | **Completed** | Verified Archive.org **full human recitation stream** (4.16MB MP3) + **offline Android TTS** Arabic pronunciation per card | Individual: Yes / Full: Stream | HTTP 200 verified | Full stream requires internet unless cached |
| Learning Academy & Courses | 4 courses / 20 lessons | **Enhanced** | **6 complete courses / 28 lessons** (added **Seerah** & **Fiqh of Salah**) + overall mastery progress bar | Yes | Verified | Personal completion record only (not accredited) |
| Islamic Stories & History | 31 short hardcoded entries | **Upgraded** | **211 sourced stories + 211 deep readings across 9 shelves** (MIT, `SamaOmmy/IQRA`), search, quick facts, bookmarks & Share | Yes | Unit tested | English only in MIT source |
| Authentic Wazifa Module | 7 hardcoded entries | **Upgraded** | **16 sourced routines** with explicit **5-tier labels** (`Quranic`, `Prophetic`, `Scholarly`, `Personal`) + custom private Wazifa creator | Yes | Verified | — |
| Prayer Calculation Engine | 6 methods | **Upgraded** | **12 calculation methods** (added Dubai, Qatar, Kuwait, Singapore/MUIS, Turkey/Diyanet, Moonsighting Committee from `adhan-kotlin` MIT) | Yes | Unit tested | — |
| Adhan Notification Controls | Single `Stop Audio` button | **Enhanced** | **`Stop Adhan`**, **`Mute`**, and **`Remind +10m`** snooze exact alarm from notification shade without opening app | Yes | Code reviewed | Physical-device lock-screen testing still required |
| Daily Verse/Hadith/Dua Alerts | Only Daily Hadith toggle | **Completed** | **3 independent switches + hour sliders** (Quran Verse, Hadith, Dua) scheduled rolling 7 days | Yes | Code reviewed | — |
| Auto Silent Mode (DND) | Existing DND toggle & restore | **Retained** | Retained safe DND access check & previous interruption filter restore | Yes | Code reviewed | Requires user-granted DND policy permission |
| Settings & More Search | No search | **Completed** | Added live **Search settings, tools & modules** bar; zero Download Manager link in navigation | Yes | Verified | — |
| Android Widgets | 3 native widgets (`NextPrayer`, `DailyTimetable`, `DailyVerse`) | **Retained** | Syncs automatically on home launch & prayer updates | Yes | Code reviewed | Additional widget layouts (Tasbih/Ramadan) planned |
| Free / Privacy Policy | Zero ads/IAP/login | **Verified** | Zero promo slogans (`100% Free`, `No Ads`, `₹0`), zero trackers, zero mandatory login | Yes | Verified | — |
