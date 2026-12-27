# SALAH PLUS — Religious Content Licensing & Source Register

> **Authenticity Policy:** Salah Plus NEVER fabricates Quranic Arabic, translations, Hadith, Tafsir, references, live broadcasts, audio files, or local mosque timetables. Every bundled dataset is SHA-256 checksummed in `assets/data/content_manifest.json`.

| Content Asset | File | Source / Edition | Language(s) | Count / Scope | License & Redistribution Action Required |
|---|---|---|---|---|---|
| **114 Surahs Metadata** | `quran_surahs.json` | AlQuran Cloud API (`/v1/surah`) | AR / EN | 114 Surahs | Public API metadata; keep attribution. |
| **Holy Quran (Uthmani Arabic)** | `quran_uthmani.json.gz` | Tanzil Project via AlQuran Cloud (`quran-uthmani`) | Arabic | 114 Surahs / 6,236 Ayahs | CC BY 3.0 verbatim unmodified ONLY; preserve Tanzil notice & link. |
| **English Quran Translation** | `quran_en_sahih.json.gz` | Saheeh International (`en.sahih`) via AlQuran Cloud | English | 6,236 Ayahs | Confirm written redistribution terms with publisher before Play Store launch. |
| **Hindi Quran Translation** | `quran_hi_hindi.json.gz` | Suhel Farooq Khan & Saifur Rahman Nadwi (`hi.hindi`) | Hindi | 6,236 Ayahs | Confirm redistribution terms with rights holders. |
| **Urdu Quran Translation** | `quran_ur_jalandhry.json.gz` | Fateh Muhammad Jalandhry (`ur.jalandhry`) | Urdu | 6,236 Ayahs | Confirm redistribution terms with rights holders. |
| **Bengali Quran Translation** | `quran_bn_bengali.json.gz` | Muhiuddin Khan (`bn.bengali`) | Bengali | 6,236 Ayahs | Confirm redistribution terms with rights holders. |
| **English Transliteration** | `quran_en_transliteration.json.gz` | AlQuran Cloud (`en.transliteration`) | Translit | 6,236 Ayahs | Preserve attribution & verify terms. |
| **99 Names of Allah** | `asma_ul_husna.json` | AlAdhan API (`/v1/asmaAlHusna`) | AR / EN | 99 Names | Keep attribution to Islamic Network / AlAdhan. |
| **40 Hadith Imam Nawawi** | `hadith_nawawi.json.gz` | `fawazahmed0/hadith-api` CDN | AR / EN / BN | Complete (42) | Wrapper is ISC; verify underlying translation rights before commercial redistribution. |
| **40 Hadith Qudsi** | `hadith_qudsi.json.gz` | `fawazahmed0/hadith-api` CDN | AR / EN | Complete (40) | Verify underlying translation rights. |
| **Sahih al-Bukhari (Starter)** | `hadith_bukhari_starter.json.gz` | `fawazahmed0/hadith-api` CDN | AR / EN / UR / BN | First 60 (full downloadable in-app) | Verify individual edition redistribution rights; Hindi Hadith currently NOT available verbatim (shown transparently in UI). |
| **Sahih Muslim (Starter)** | `hadith_muslim_starter.json.gz` | `fawazahmed0/hadith-api` CDN | AR / EN / UR / BN | First 60 (full downloadable in-app) | Verify individual edition redistribution rights. |
| **Quranic Duas & Taskhir** | `quranic_duas.json`, `taskhir_verses.json` | Extracted verbatim from bundled Quran files via `tools/build_derived_assets.py` | AR / EN / HI / UR / BN / Tr | 24 Duas + 9 Taskhir | Zero manual retyping; inherits Quran text integrity. |
| **City Coordinates** | `locations.json` | Standard geographic coordinates (Kolkata neighborhoods, India & global) | — | 41 localities | NO mosque timetables included or fabricated. |
| **Audio Recitations** | Streamed via CDN | `cdn.islamic.network/quran/audio-surah/128/<reciter>/<surah>.mp3` | Arabic | Streamed | Confirm caching/offline redistribution rights per reciter before bundling MP3s. |
| **Adhan Recordings** | External / User Import | Makkah/Madinah/Aqsa recordings | Arabic | NOT bundled | Owner must license authentic MP3 recordings or keep user-import only before shipping bundled audio. |
| **Live Haramain** | External links | Official YouTube/Haramain portals | — | Links only | Never restream unauthorized video/audio. |
| **Typography Fonts** | `assets/fonts/*.ttf` | Inter, Amiri, Noto Nastaliq Urdu, Noto Sans Bengali, Noto Sans Devanagari | 5 languages | 6 TTF files | SIL Open Font License (OFL) — free for bundling & distribution. |
