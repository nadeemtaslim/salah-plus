# SALAH PLUS v6.1.0 — APK & Resource Size Report

## Built Release Artifacts
| File | Size (Bytes) | Size (Decimal MB) | Size (MiB) | SHA-256 |
| --- | ---: | ---: | ---: | --- |
| `Salah-arm64-v8a.apk` *(Primary / Galaxy S23 & modern phones)* | 60,759,707 | 60.76 MB | 57.94 MiB | `2b2b663665644b1057d8fe9f0b5000f494f321fa725840f084ddc3b500054b6e` |
| `SalahPlus-v6.1.0-armeabi-v7a.apk` *(Older 32-bit Android)* | 58,723,735 | 58.72 MB | 56.00 MiB | `f23bdbc6e613680364b7805a1eeb52445153d88f2e1c9f770622e9cc226719b8` |
| `Salah-Universal.apk` *(All ABIs combined, local build)* | 100,727,513 | 100.73 MB | 96.06 MiB | `b5c66c5c8992c56e5d94a384c16b12ab86d3ac1f7cae77d5fe0cff18296b449e` |
| `Salah.aab` *(Google Play App Bundle, local build)* | 97,944,256 | 97.94 MB | 93.41 MiB | `d4f75610c60268039708cfa53503fec313038aa0c7d0ab714109f58e124f9b79` |

## Compressed Size Breakdown (`Salah-arm64-v8a.apk`)
| Component | Compressed Size (MiB) | Notes |
| --- | ---: | --- |
| Offline Islamic Data (`assets/data/*.json`) | 23.77 MiB | 27 plain JSON files (114.64 MB uncompressed → ~4.8× ZIP compression) |
| Native Libraries (`lib/arm64-v8a/*.so`) | 19.39 MiB | Flutter engine + AOT Dart snapshot + SQLite |
| Bundled Audio (`res/*.mp3`) | 6.10 MiB | 45 MP3 files (8 authentic Adhans + 37 Arabic/Urdu letters) |
| Original Images (`assets/images/`) | 2.20 MiB | Dynamic prayer skies, 5 Adhan scenes, Wudu/Salah guides, icon |
| Fonts (`assets/fonts/`) | 1.79 MiB | Inter, Amiri, Noto Nastaliq Urdu, Noto Sans Bengali & Devanagari |
| Other DEX / Resources / Manifest | ~4.69 MiB | R8-shrunk Android bytecode, XML widgets, tree-shaken icons |

> **Why no bundled full Quran audio in APK:** Complete 6,236-ayah audio from a single reciter takes ~400 MB–1.2 GB+. The app stays fast and installable at **60.8 MB** while offering all text offline immediately and streaming **15 CDN-verified reciters** with gapless playback when online.
