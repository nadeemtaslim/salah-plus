# SALAH PLUS — Third-Party Open-Source Licences & Attribution Register

## Reference Repositories Audited

| Repository | URL | Commit | Licence | Usage in SALAH PLUS |
| --- | --- | --- | --- | --- |
| **IQRA** | https://github.com/SamaOmmy/IQRA | `4cc11f4` | **MIT** | Imported MIT-written `discover.stories` (211 stories), `discover.deep` (211 deep readings), `discover.shelves` (9 shelves), and `surahIntros` (114 Surah introductions) into `assets/data/islamic_stories_211.json` and `assets/data/surah_intros.json` with attribution. |
| **Adhan Kotlin** | https://github.com/batoulapps/adhan-kotlin | `1efb865` | **MIT** | Referenced standard twilight angles & intervals for **Dubai**, **Qatar**, **Kuwait**, **Singapore**, **Turkey (Diyanet)**, and **Moonsighting Committee** calculation profiles inside `prayer_calculator.dart`. |
| **Al-Azan Compose** | https://github.com/meypod/al-azan-compose | `8a18a07` | **AGPL-3.0** | **Reference-only (NO code copied)** — audited feature concepts (notification actions, snooze, silent mode, alarm health). Re-implemented independently. |
| **Quran for Android** | https://github.com/quran/quran_android | `aa51d49` | **GPL-3.0** | **Reference-only (NO code copied)** — audited UX concepts (distraction-free reading, ayah navigation, theme switching). Re-implemented independently. |

## Religious Text, Audio & Font Sources
- **Quran Arabic Text & Metadata:** Tanzil Project / AlQuran Cloud (unmodified original Uthmani text).
- **Quran Translations & Tafsir:** AlQuran Cloud editions & `spa5k/tafsir_api` (Al-Mukhtasar, Tafsir al-Muyassar, Tazkirul Quran).
- **Hadith Collections:** `fawazahmed0/hadith-api` (classical collections with edition references).
- **Hisnul Muslim:** Sa'id ibn Ali ibn Wahf al-Qahtani (via public open dataset).
- **Fonts:** Inter, Amiri, Noto Nastaliq Urdu, Noto Sans Bengali, Noto Sans Devanagari (SIL Open Font License 1.1).
- **Online Audio:** `cdn.islamic.network` (15 verified reciters), `archive.org` (`Asma-ul-Husna The 99 Names Allah.mp3`, HTTP 200 OK).

> Note: Code licences (MIT) apply to application source code and MIT-authored text only. Sacred texts, scholarly translations, Tafsir, and audio recordings remain under their respective original authors' and publishers' terms.
