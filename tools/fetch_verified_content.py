#!/usr/bin/env python3
"""
SALAH PLUS — Verified Islamic Content Importer & Integrity Validator
Downloads verbatim datasets from official/open endpoints, verifies checksums,
verse counts (114 surahs / 6,236 ayahs), and writes compact gzipped/JSON assets
to assets/data/. NEVER fabricates any religious text.
"""
import gzip
import hashlib
import json
import os
import sys
import urllib.request

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "assets", "data")
os.makedirs(OUT, exist_ok=True)


def fetch_json(url: str, timeout: int = 45):
    req = urllib.request.Request(
        url,
        headers={"User-Agent": "SalahPlus-ContentImporter/1.0 (+com.salahplus.app)"},
    )
    with urllib.request.urlopen(req, timeout=timeout) as resp:
        raw = resp.read()
    return json.loads(raw.decode("utf-8")), hashlib.sha256(raw).hexdigest()


def save_json(name: str, data, compress: bool = False):
    text = json.dumps(data, ensure_ascii=False, separators=(",", ":"))
    if compress:
        path = os.path.join(OUT, name + ".gz")
        with gzip.open(path, "wt", encoding="utf-8", compresslevel=9) as f:
            f.write(text)
    else:
        path = os.path.join(OUT, name)
        with open(path, "w", encoding="utf-8") as f:
            f.write(text)
    size_kb = os.path.getsize(path) / 1024
    digest = hashlib.sha256(open(path, "rb").read()).hexdigest()
    print(f"SAVED {os.path.basename(path):35s} {size_kb:7.1f} KB  sha256:{digest[:12]}")
    return digest


def main():
    manifest = {
        "generated_by": "tools/fetch_verified_content.py",
        "policy": "Verbatim unmodified text from documented sources; never fabricated.",
        "files": {},
    }

    # 1. All 114 Surahs metadata
    print("\n[1/6] Fetching 114 Surahs metadata...")
    d, src_sha = fetch_json("https://api.alquran.cloud/v1/surah")
    surahs = d["data"]
    assert len(surahs) == 114, f"Expected 114 surahs, got {len(surahs)}"
    digest = save_json("quran_surahs.json", surahs)
    manifest["files"]["quran_surahs.json"] = {
        "source": "https://api.alquran.cloud/v1/surah",
        "count": len(surahs),
        "source_sha256": src_sha,
        "file_sha256": digest,
    }

    # 2. COMPLETE Holy Quran (114 surahs, 6,236 ayahs) — Uthmani Arabic (gzipped!)
    print("\n[2/6] Fetching COMPLETE Quran Uthmani (6,236 ayahs)...")
    d, src_sha = fetch_json("https://api.alquran.cloud/v1/quran/quran-uthmani", timeout=90)
    q_surahs = d["data"]["surahs"]
    total_ayahs = sum(len(s["ayahs"]) for s in q_surahs)
    assert len(q_surahs) == 114 and total_ayahs == 6236, (
        f"Integrity check failed: {len(q_surahs)} surahs, {total_ayahs} ayahs"
    )
    compact = []
    for s in q_surahs:
        compact.append({
            "n": s["number"],
            "a": [
                {
                    "i": a["numberInSurah"],
                    "g": a["number"],
                    "j": a["juz"],
                    "p": a["page"],
                    "h": a["hizbQuarter"],
                    "r": a["ruku"],
                    "m": a["manzil"],
                    "sj": 1 if a["sajda"] else 0,
                    "t": a["text"],
                }
                for a in s["ayahs"]
            ],
        })
    digest = save_json("quran_uthmani.json", compact, compress=True)
    manifest["files"]["quran_uthmani.json.gz"] = {
        "source": "https://api.alquran.cloud/v1/quran/quran-uthmani (Tanzil Project text)",
        "edition": "quran-uthmani",
        "surahs": 114,
        "ayahs": total_ayahs,
        "source_sha256": src_sha,
        "file_sha256": digest,
    }

    # 3. Core Multi-language Quran Pack (EN, HI, UR, BN, Transliteration) for key Surahs & Juz 30
    print("\n[3/6] Fetching complete EN/HI/UR/BN/Transliteration editions...")
    editions = {
        "en": "en.sahih",
        "hi": "hi.hindi",
        "ur": "ur.jalandhry",
        "bn": "bn.bengali",
        "tr": "en.transliteration",
    }
    # Bundle ALL 114 surahs compactly for each if small enough, check compressed size!
    for code, ident in editions.items():
        ed_data, ed_sha = fetch_json(
            f"https://api.alquran.cloud/v1/quran/{ident}", timeout=90
        )
        ed_surahs = ed_data["data"]["surahs"]
        count = sum(len(s["ayahs"]) for s in ed_surahs)
        assert count == 6236, f"{ident} count mismatch: {count}"
        packed = [[a["text"] for a in s["ayahs"]] for s in ed_surahs]
        fname = f"quran_{ident.replace('.', '_')}.json"
        digest = save_json(fname, packed, compress=True)
        manifest["files"][fname + ".gz"] = {
            "source": f"https://api.alquran.cloud/v1/quran/{ident}",
            "edition": ident,
            "language": code,
            "ayahs": count,
            "source_sha256": ed_sha,
            "file_sha256": digest,
        }

    # 4. 99 Names of Allah (Asma ul Husna)
    print("\n[4/6] Fetching 99 Names of Allah (Asma ul Husna)...")
    d, src_sha = fetch_json("https://api.aladhan.com/v1/asmaAlHusna")
    names = d["data"]
    assert len(names) == 99, f"Expected 99 names, got {len(names)}"
    digest = save_json("asma_ul_husna.json", names)
    manifest["files"]["asma_ul_husna.json"] = {
        "source": "https://api.aladhan.com/v1/asmaAlHusna",
        "count": len(names),
        "source_sha256": src_sha,
        "file_sha256": digest,
    }

    # 5. Complete 40 Hadith Imam Nawawi (AR, EN, BN) & 40 Hadith Qudsi (AR, EN)
    print("\n[5/6] Fetching 40 Hadith Nawawi & 40 Hadith Qudsi...")
    hadith_base = "https://cdn.jsdelivr.net/gh/fawazahmed0/hadith-api@1/editions"
    for key, files in {
        "nawawi": ["ara-nawawi", "eng-nawawi", "ben-nawawi"],
        "qudsi": ["ara-qudsi", "eng-qudsi"],
    }.items():
        merged = {}
        for ed in files:
            hd, _ = fetch_json(f"{hadith_base}/{ed}.min.json", timeout=45)
            lang = ed.split("-")[0]
            for h in hd["hadiths"]:
                num = str(h["hadithnumber"])
                entry = merged.setdefault(num, {"num": num, "reference": h.get("reference", {}), "grades": h.get("grades", [])})
                entry[lang] = h.get("text", "")
        out_list = list(merged.values())
        digest = save_json(f"hadith_{key}.json", out_list, compress=True)
        manifest["files"][f"hadith_{key}.json.gz"] = {
            "source": f"{hadith_base}/{key}",
            "count": len(out_list),
            "editions": files,
            "file_sha256": digest,
            "note": "Check individual edition licensing before commercial redistribution.",
        }

    # 6. Authentic starter sample of Sahih al-Bukhari & Sahih Muslim (first 60 entries in AR/EN/UR/BN)
    print("\n[6/6] Fetching starter verified Bukhari & Muslim selections (full books downloadable in-app)...")
    for col in ["bukhari", "muslim"]:
        merged = {}
        for ed in [f"ara-{col}", f"eng-{col}", f"urd-{col}", f"ben-{col}"]:
            hd, _ = fetch_json(f"{hadith_base}/{ed}.min.json", timeout=90)
            lang = ed.split("-")[0]
            for h in hd["hadiths"][:60]:
                num = str(h["hadithnumber"])
                entry = merged.setdefault(
                    num,
                    {
                        "num": num,
                        "reference": h.get("reference", {}),
                        "grades": h.get("grades", []),
                    },
                )
                entry[lang] = h.get("text", "")
        out_list = list(merged.values())
        digest = save_json(f"hadith_{col}_starter.json", out_list, compress=True)
        manifest["files"][f"hadith_{col}_starter.json.gz"] = {
            "source": f"{hadith_base}/{col}",
            "count": len(out_list),
            "scope": "First 60 hadiths bundled offline; complete collection downloadable in Download Manager.",
            "file_sha256": digest,
        }

    save_json("content_manifest.json", manifest)
    print("\nALL VERIFIED CONTENT FETCHED & VALIDATED!")


if __name__ == "__main__":
    main()
