# SALAH PLUS — Bundled Offline Content Inventory (v6.1.0)

Every dataset below is bundled as **plain `.json`** inside `assets/data/` (avoiding Android `aapt2` `.gz` auto-decompression bugs) and loads **100% offline in airplane mode**.

| Dataset File | Entries / Scope | Size (Plain JSON) | Source / Attribution |
| --- | --- | --- | --- |
| `quran_uthmani.json` | 114 Surahs / 6,236 Ayahs (Hafs/Uthmani) | 1.70 MB | Tanzil Project / AlQuran Cloud |
| `quran_surahs.json` | 114 Surah metadata records | 0.02 MB | AlQuran Cloud / Tanzil |
| `surah_intros.json` | 114 Surah introductions | 0.01 MB | `SamaOmmy/IQRA` (MIT, `4cc11f4`) |
| `quran_en_sahih.json` | English translation (114 Surahs) | 0.84 MB | AlQuran Cloud (Saheeh International) |
| `quran_hi_hindi.json` | Hindi translation (114 Surahs) | 2.28 MB | AlQuran Cloud |
| `quran_ur_jalandhry.json` | Urdu translation (114 Surahs) | 1.36 MB | AlQuran Cloud (Fateh Muhammad Jalandhry) |
| `quran_bn_bengali.json` | Bengali translation (114 Surahs) | 2.03 MB | AlQuran Cloud |
| `quran_en_transliteration.json` | English transliteration (114 Surahs) | 0.62 MB | AlQuran Cloud |
| `tafsir_en_mukhtasar.json` | English Tafsir al-Mukhtasar (114 Surahs) | 1.68 MB | `spa5k/tafsir_api` |
| `tafsir_ar_muyassar.json` | Arabic Tafsir al-Muyassar (114 Surahs) | 2.40 MB | `spa5k/tafsir_api` |
| `tafsir_ur_tazkirul.json` | Urdu Tazkirul Quran (114 Surahs) | 10.88 MB | `spa5k/tafsir_api` |
| `taskhir_verses.json` | 9 curated Taskhir Quranic verses | 0.02 MB | Verified Quran references |
| `hadith_bukhari.json` | Sahih al-Bukhari (7,589 entries) | 34.15 MB | `fawazahmed0/hadith-api` |
| `hadith_muslim.json` | Sahih Muslim (7,564 entries) | 26.47 MB | `fawazahmed0/hadith-api` |
| `hadith_abudawud.json` | Sunan Abi Dawud (5,274 entries) | 7.24 MB | `fawazahmed0/hadith-api` |
| `hadith_tirmidhi.json` | Jami at-Tirmidhi (3,998 entries) | 7.03 MB | `fawazahmed0/hadith-api` |
| `hadith_nasai.json` | Sunan an-Nasa'i (5,765 entries) | 7.19 MB | `fawazahmed0/hadith-api` |
| `hadith_ibnmajah.json` | Sunan Ibn Majah (4,343 entries) | 5.23 MB | `fawazahmed0/hadith-api` |
| `hadith_malik.json` | Muwatta Malik (1,858 entries) | 2.91 MB | `fawazahmed0/hadith-api` |
| `hadith_nawawi.json` | 40 Hadith an-Nawawi (42 entries) | 0.13 MB | `fawazahmed0/hadith-api` |
| `hadith_qudsi.json` | 40 Hadith Qudsi (40 entries) | 0.08 MB | `fawazahmed0/hadith-api` |
| `hisnul_muslim.json` | Complete Hisnul Muslim (266 entries) | 0.29 MB | Hisnul Muslim (Sa'id al-Qahtani) |
| `quranic_duas.json` | Quranic & Prophetic Duas (45 entries, incl. v6 additions) | 0.09 MB | Quran + Sahih Hadith verified |
| `asma_ul_husna.json` | 99 Names of Allah | 0.01 MB | Standard Asma-ul-Husna enumeration |
| `islamic_stories_211.json` | **211 sourced stories + 211 deep readings (9 shelves)** | 0.87 MB | `SamaOmmy/IQRA` (MIT, `4cc11f4`) |
| `locations.json` | 41 Indian & global preset cities (Kolkata default) | 0.01 MB | Open coordinates |

## Verified Totals (Actual Bundled Counts)
- **Surahs / Ayahs:** 114 / 6,236
- **Quran Translations + Transliteration:** 4 languages (`EN`, `HI`, `UR`, `BN`) + English Transliteration
- **Complete Tafsir Editions:** 3 (`EN` Al-Mukhtasar, `AR` Al-Muyassar, `UR` Tazkirul Quran)
- **Hadith Collections / Entries:** 9 books / **36,473** entries
- **Duas & Azkar:** **311** entries (`266` Hisnul Muslim + `45` Quranic/Prophetic)
- **Wazifa Entries:** **16** sourced routines across 4 tiers + user-created private routines
- **Islamic Stories & Deep Readings:** **211** sourced accounts + **211** deep readings (9 shelves)
- **Learning Academy Courses / Lessons:** **6** courses / **28** full lessons
- **Prayer Calculation Methods:** **12** methods (`Karachi`, `MWL`, `Umm Al-Qura`, `Egypt`, `ISNA`, `Dubai`, `Qatar`, `Kuwait`, `Singapore`, `Turkey`, `Moonsighting`, `Custom`)
- **Bundled Raw Audio Files:** **45** MP3 files (8 authentic Adhans + 37 Arabic/Urdu alphabet letter sounds)
- **Online Reciter Streams (CDN Verified):** **15** reciters (64/128 kbps) + 1 verified 99 Names human recitation stream (`archive.org`, 4.16 MB)
- **Supported Interface Languages:** **5** (`English`, `Hindi`, `Arabic`, `Urdu`, `Bengali`)
