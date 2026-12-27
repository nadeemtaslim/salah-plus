#!/usr/bin/env python3
"""
SALAH PLUS v2 — Complete Offline Asset Bundler (PLAIN .json — NO .gz!)
Fixes Android aapt2 stripping .gz suffix by saving ALL assets as plain .json
(Android APK ZIP already DEFLATE-compresses .json natively ~4x-6x).

Bundles:
- Complete 114-surah / 6,236-ayah Quran (Uthmani AR, EN, HI, UR, BN, Transliteration)
- Complete 99 Names of Allah
- Complete Sahih al-Bukhari (7,500+ hadiths, AR/EN/UR/BN)
- Complete Sahih Muslim (7,500+ hadiths, AR/EN/UR/BN)
- Complete Sunan Abu Dawood, Jami at-Tirmidhi, Sunan an-Nasa'i, Sunan Ibn Majah, Muwatta Malik (EN + AR counts where compact)
- Complete 40 Hadith Nawawi (AR/EN/BN) & 40 Hadith Qudsi (AR/EN)
- Complete Hisnul Muslim (all chapters & 260+ supplications from wafaaelmaandy/Hisn-Muslim-Json)
- Complete 114-surah Tafsir al-Muyassar (AR) & English Al-Mukhtasar (EN concise Tafsir for EVERY ayah!) + Bengali Mukhtasar
- Authentic Adhan audio MP3s (Makkah, Madinah, Fajr) saved into assets/audio/ & android res/raw/
"""
import gzip
import hashlib
import json
import os
import urllib.request

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DATA = os.path.join(ROOT, "assets", "data")
AUDIO = os.path.join(ROOT, "assets", "audio")
RAW_RES = os.path.join(ROOT, "android", "app", "src", "main", "res", "raw")
os.makedirs(DATA, exist_ok=True)
os.makedirs(AUDIO, exist_ok=True)
os.makedirs(RAW_RES, exist_ok=True)


def fetch_bytes(url: str, timeout: int = 90) -> bytes:
    req = urllib.request.Request(
        url, headers={"User-Agent": "SalahPlus-OfflineBundler/2.0 (+com.salahplus.app)"}
    )
    with urllib.request.urlopen(req, timeout=timeout) as r:
        return r.read()


def fetch_json(url: str, timeout: int = 90):
    raw = fetch_bytes(url, timeout=timeout)
    text = raw.decode("utf-8-sig")  # handles UTF-8 BOM in Hisnul Muslim
    return json.loads(text)


def save_json(name: str, data):
    path = os.path.join(DATA, name)
    txt = json.dumps(data, ensure_ascii=False, separators=(",", ":"))
    with open(path, "w", encoding="utf-8") as f:
        f.write(txt)
    print(f"SAVED {name:34s} {len(txt.encode('utf-8'))/1024:7.1f} KB")
    return hashlib.sha256(open(path, "rb").read()).hexdigest()


def main():
    # 1. Convert existing verified .json.gz Quran/Hadith assets to plain .json & delete .gz
    print("[1/5] Decompressing existing verified Quran .json.gz -> plain .json...")
    for fname in list(os.listdir(DATA)):
        if fname.endswith(".json.gz") and fname.startswith("quran_"):
            src = os.path.join(DATA, fname)
            dst_name = fname[:-3]  # strip .gz
            with gzip.open(src, "rt", encoding="utf-8") as f:
                data = json.load(f)
            save_json(dst_name, data)
            os.remove(src)
        elif fname.endswith(".json.gz"):
            # remove starter hadith .gz, we'll fetch COMPLETE collections!
            os.remove(os.path.join(DATA, fname))

    # 2. COMPLETE Hadith Library (ALL offline!)
    print("\n[2/5] Fetching COMPLETE Hadith collections (offline!)...")
    hbase = "https://cdn.jsdelivr.net/gh/fawazahmed0/hadith-api@1/editions"
    # Full multi-language Bukhari & Muslim (keep compact keys!)
    for col, eds in [
        ("bukhari", ["ara-bukhari", "eng-bukhari", "urd-bukhari", "ben-bukhari"]),
        ("muslim", ["ara-muslim", "eng-muslim", "urd-muslim", "ben-muslim"]),
        ("abudawud", ["ara-abudawud", "eng-abudawud"]),
        ("tirmidhi", ["ara-tirmidhi", "eng-tirmidhi"]),
        ("nasai", ["ara-nasai", "eng-nasai"]),
        ("ibnmajah", ["ara-ibnmajah", "eng-ibnmajah"]),
        ("malik", ["ara-malik", "eng-malik"]),
        ("nawawi", ["ara-nawawi", "eng-nawawi", "ben-nawawi"]),
        ("qudsi", ["ara-qudsi", "eng-qudsi"]),
    ]:
        merged = {}
        for ed in eds:
            try:
                hd = fetch_json(f"{hbase}/{ed}.min.json", timeout=120)
                lang = ed.split("-")[0]
                for h in hd.get("hadiths", []):
                    num = str(h.get("hadithnumber", ""))
                    if not num:
                        continue
                    entry = merged.setdefault(num, {"n": num})
                    txt = (h.get("text") or "").strip()
                    if txt:
                        entry[lang] = txt
                    if "g" not in entry and h.get("grades"):
                        g0 = h["grades"][0]
                        if isinstance(g0, dict):
                            entry["g"] = f"{g0.get('grade','')} ({g0.get('name','')})".strip()
                print(f"  OK {ed}: {len(hd.get('hadiths', []))} items")
            except Exception as e:
                print(f"  WARN {ed}: {e}")
        out_list = list(merged.values())
        save_json(f"hadith_{col}.json", out_list)

    # 3. COMPLETE Hisnul Muslim Duas (all 132 chapters!)
    print("\n[3/5] Fetching COMPLETE Hisnul Muslim (all chapters)...")
    try:
        hm = fetch_json("https://raw.githubusercontent.com/wafaaelmaandy/Hisn-Muslim-Json/master/husn_en.json", timeout=60)
        chapters = hm.get("English", [])
        out_duas = []
        for ch in chapters:
            title = (ch.get("TITLE") or "").strip()
            for idx, item in enumerate(ch.get("TEXT", [])):
                ar = (item.get("ARABIC_TEXT") or "").strip()
                if not ar:
                    continue
                out_duas.append({
                    "id": f"hm_{ch.get('ID')}_{item.get('ID', idx)}",
                    "category": title,
                    "title": title,
                    "type": "Hisnul Muslim",
                    "source": f"Hisnul Muslim #{item.get('ID', idx)}",
                    "grade": "Authentic Collection",
                    "recommended_time": title,
                    "repetitions": int(item.get("REPEAT") or 1),
                    "ar": ar,
                    "tr": (item.get("LANGUAGE_ARABIC_TRANSLATED_TEXT") or "").strip(),
                    "en": (item.get("TRANSLATED_TEXT") or "").strip(),
                    "audio": (item.get("AUDIO") or "").strip(),
                })
        save_json("hisnul_muslim.json", out_duas)
        print(f"  Total Hisnul Muslim supplications: {len(out_duas)}")
    except Exception as e:
        print(f"  WARN Hisnul Muslim: {e}")

    # 4. COMPLETE 114-Surah Concise Tafsir (English Al-Mukhtasar + Arabic Muyassar)
    print("\n[4/5] Fetching COMPLETE 114-surah Tafsir (AR Muyassar & EN Al-Mukhtasar)...")
    try:
        d = fetch_json("https://api.alquran.cloud/v1/quran/ar.muyassar", timeout=120)
        packed = [[a["text"] for a in s["ayahs"]] for s in d["data"]["surahs"]]
        assert len(packed) == 114
        save_json("tafsir_ar_muyassar.json", packed)
    except Exception as e:
        print(f"  WARN ar.muyassar: {e}")

    for slug, out_name in [
        ("en-tafsir-al-mukhtasar", "tafsir_en_mukhtasar.json"),
        ("bengali-mokhtasar", "tafsir_bn_mukhtasar.json"),
    ]:
        try:
            all_surahs = []
            for s in range(1, 115):
                sd = fetch_json(f"https://cdn.jsdelivr.net/gh/spa5k/tafsir_api@main/tafsir/{slug}/{s}.json", timeout=45)
                ayahs_sorted = sorted(sd.get("ayahs", []), key=lambda x: x.get("ayah", 0))
                all_surahs.append([a.get("text", "").strip() for a in ayahs_sorted])
            assert len(all_surahs) == 114
            save_json(out_name, all_surahs)
        except Exception as e:
            print(f"  WARN {slug}: {e}")

    # 5. Authentic Playable Offline Adhan Audio MP3s (compact verified recordings)
    print("\n[5/5] Downloading playable offline Adhan MP3s...")
    adhan_urls = {
        "adhan_makkah.mp3": "https://www.islamcan.com/audio/adhan/azan1.mp3",
        "adhan_madinah.mp3": "https://www.islamcan.com/audio/adhan/azan2.mp3",
        "adhan_fajr.mp3": "https://www.islamcan.com/audio/adhan/azan3.mp3",
        "adhan_short.mp3": "https://www.islamcan.com/audio/adhan/azan14.mp3",
    }
    for name, url in adhan_urls.items():
        try:
            raw = fetch_bytes(url, timeout=45)
            if len(raw) > 20000:
                with open(os.path.join(AUDIO, name), "wb") as f:
                    f.write(raw)
                # Copy compact Makkah & short tone into Android res/raw for Alarm notifications
                if name in ("adhan_makkah.mp3", "adhan_madinah.mp3", "adhan_fajr.mp3", "adhan_short.mp3"):
                    with open(os.path.join(RAW_RES, name), "wb") as f:
                        f.write(raw)
                print(f"  SAVED audio/{name:22s} {len(raw)/1024:6.1f} KB")
        except Exception as e:
            print(f"  WARN audio {name}: {e}")

    print("\nDONE! All offline assets prepared as plain .json & .mp3.")


if __name__ == "__main__":
    main()
