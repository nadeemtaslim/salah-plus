#!/usr/bin/env python3
"""
SALAH PLUS v3.0.0 — Offline Audio Suite Generator
1. Downloads 4 additional authentic Adhan styles from islamcan.com (total 8 Adhans!)
2. Generates crystal-clear SOOTHING neural AI offline MP3s via edge-tts:
   - names_99_soothing.mp3 (Complete 99 Names of Allah in calm Arabic voice)
   - dhikr_soothing.mp3 (Slow calming Dhikr meditation chant)
   - naat_tala_al_badru.mp3 (Classic Tala' al-Badru 'Alayna devotional recitation)
   - naat_meetha_naam.mp3 (Meetha Meetha Mere Nabi Ka Naam devotional Urdu recitation)
   - naat_mustafa_salaam.mp3 (Mustafa Jaan-e-Rehmat devotional Urdu Salaam)
   - namaz_walkthrough.mp3 (Step-by-step Wudu counts + full Namaz recitation guide)
   - ar_l01.mp3..ar_l28.mp3 (All 28 Arabic letters pronounced clearly!)
   - ur_l01.mp3..ur_l09.mp3 (All 9 extra Urdu Nastaliq letters pronounced clearly!)
All saved straight into android/app/src/main/res/raw/ so Android plays them offline via raw://name!
"""
import asyncio
import json
import os
import urllib.request
import edge_tts

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
RAW = os.path.join(ROOT, "android", "app", "src", "main", "res", "raw")
DATA = os.path.join(ROOT, "assets", "data")
os.makedirs(RAW, exist_ok=True)


def download_more_adhans():
    urls = {
        "adhan_aqsa.mp3": "https://www.islamcan.com/audio/adhan/azan5.mp3",
        "adhan_egypt.mp3": "https://www.islamcan.com/audio/adhan/azan6.mp3",
        "adhan_turkey.mp3": "https://www.islamcan.com/audio/adhan/azan7.mp3",
        "adhan_haram.mp3": "https://www.islamcan.com/audio/adhan/azan8.mp3",
    }
    for name, url in urls.items():
        out = os.path.join(RAW, name)
        try:
            req = urllib.request.Request(url, headers={"User-Agent": "SalahPlus/3.0"})
            raw = urllib.request.urlopen(req, timeout=45).read()
            if len(raw) > 20000:
                with open(out, "wb") as f:
                    f.write(raw)
                print(f"OK raw/{name:22s} {len(raw)/1024:6.1f} KB")
        except Exception as e:
            print(f"WARN {name}: {e}")


async def tts_save(text: str, voice: str, out_name: str, rate: str = "-15%", pitch: str = "-2Hz"):
    out = os.path.join(RAW, out_name)
    comm = edge_tts.Communicate(text=text, voice=voice, rate=rate, pitch=pitch)
    await comm.save(out)
    sz = os.path.getsize(out) / 1024
    print(f"TTS raw/{out_name:28s} {sz:6.1f} KB")


async def generate_all_tts():
    # 1. All 99 Names of Allah (soothing slow Arabic neural voice!)
    names = json.load(open(os.path.join(DATA, "asma_ul_husna.json"), "r", encoding="utf-8"))
    ar_names_text = "بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ. أَسْمَاءُ اللَّهِ الْحُسْنَى. " + " . ".join(
        f"يَا {n['name'].replace('ال', '', 1) if n['name'].startswith('ال') and False else n['name']}"
        for n in names
    )
    # Use clean Arabic names separated by calm pauses
    ar_names_text = "بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ. " + "، ... ".join(n["name"] for n in names) + ". سُبْحَانَهُ وَتَعَالَىٰ."
    await tts_save(ar_names_text, "ar-SA-HamedNeural", "names_99_soothing.mp3", rate="-22%", pitch="-4Hz")

    # 2. Soothing Islamic Dhikr Meditation Audio
    dhikr_text = (
        "سُبْحَانَ اللَّهِ ... سُبْحَانَ اللَّهِ ... سُبْحَانَ اللَّهِ ... "
        "الْحَمْدُ لِلَّهِ ... الْحَمْدُ لِلَّهِ ... الْحَمْدُ لِلَّهِ ... "
        "اللَّهُ أَكْبَرُ ... اللَّهُ أَكْبَرُ ... اللَّهُ أَكْبَرُ ... "
        "لَا إِلَٰهَ إِلَّا اللَّهُ ... لَا إِلَٰهَ إِلَّا اللَّهُ ... لَا إِلَٰهَ إِلَّا اللَّهُ ... "
        "أَسْتَغْفِرُ اللَّهَ الْعَظِيمَ وَأَتُوبُ إِلَيْهِ ... أَسْتَغْفِرُ اللَّهَ الْعَظِيمَ ... "
        "سُبْحَانَ اللَّهِ وَبِحَمْدِهِ، سُبْحَانَ اللَّهِ الْعَظِيمِ ... "
        "لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ."
    )
    await tts_save(dhikr_text, "ar-SA-HamedNeural", "dhikr_soothing.mp3", rate="-26%", pitch="-4Hz")

    # 3. Classic Tala' al-Badru 'Alayna (soothing Arabic devotional vocal)
    tala_text = (
        "طَلَعَ الْبَدْرُ عَلَيْنَا ... مِنْ ثَنِيَّاتِ الْوَدَاعِ ... "
        "وَجَبَ الشُّكْرُ عَلَيْنَا ... مَا دَعَا لِلَّهِ دَاعِ ... "
        "أَيُّهَا الْمَبْعُوثُ فِينَا ... جِئْتَ بِالْأَمْرِ الْمُطَاعِ ... "
        "جِئْتَ شَرَّفْتَ الْمَدِينَةَ ... مَرْحَبًا يَا خَيْرَ دَاعِ."
    )
    await tts_save(tala_text, "ar-SA-HamedNeural", "naat_tala_al_badru.mp3", rate="-22%", pitch="-2Hz")

    # 4. Meetha Meetha Mere Nabi Ka Naam (devotional Urdu vocal recitation)
    meetha_text = (
        "میٹھا میٹھا ہے میرے نبی کا نام ... صلّی اللہ علیہ وآلہ وسلم ... "
        "رحمتوں کی بارش ہے، برکتوں کا پیغام ہے ... میٹھا میٹھا ہے میرے محمد کا نام ... "
        "جب بھی لب پہ آتا ہے، دل کو چین مل جاتا ہے ... "
        "اللّٰھم صلّ علیٰ محمّد وّ علیٰ آل محمّد، کما صلّیت علیٰ ابراھیم و علیٰ آل ابراھیم، انّک حمید مّجید."
    )
    await tts_save(meetha_text, "ur-PK-AsadNeural", "naat_meetha_naam.mp3", rate="-20%", pitch="-2Hz")

    # 5. Mustafa Jaan-e-Rehmat (devotional Urdu Salaam recitation)
    salaam_text = (
        "مصطفیٰ جانِ رحمت پہ لاکھوں سلام ... شمعِ بزمِ ہدایت پہ لاکھوں سلام ... "
        "السلام علیکم یا نبی اللہ ... السلام علیکم یا رسول اللہ ... "
        "السلام علیکم یا حبیب اللہ ... صلّی اللہ علیہ وآلہ وسلم."
    )
    await tts_save(salaam_text, "ur-PK-AsadNeural", "naat_mustafa_salaam.mp3", rate="-22%", pitch="-3Hz")

    # 6. Full Wudu & Namaz Audio Walkthrough (English clear teaching voice)
    walk_text = (
        "Step by step Wudu and Salah guide. "
        "First, make intention in your heart and say Bismillah. "
        "Step 1: Wash both hands up to the wrists three times. "
        "Step 2: Rinse your mouth thoroughly three times. "
        "Step 3: Cleanse your nostrils with water three times. "
        "Step 4: Wash your entire face three times. "
        "Step 5: Wash your right arm, then left arm, up to and including the elbows, three times each. "
        "Step 6: Wipe your head and ears once with wet hands. "
        "Step 7: Wash your right foot, then left foot, up to and including the ankles, three times each. "
        "Now stand facing Qibla. Raise hands saying Allahu Akbar. Fold hands and recite Thana, A'udhu billah, Bismillah, Surah Al-Fatihah, and a short Surah. "
        "Bow into Ruku saying Subhana Rabbiyal Azim three times. Rise saying Sami Allahu liman hamidah, Rabbana wa lakal hamd. "
        "Prostrate into Sujood saying Subhana Rabbiyal A'la three times. Sit briefly saying Rabbighfir li, then prostrate a second time. "
        "In the sitting posture, recite At-Tahiyyat. In the final sitting, add Durood Ibrahim and a Quranic dua such as Rabbana atina fid-dunya hasanatan. "
        "Turn your head right and then left saying As-salamu alaykum wa rahmatullah. May Allah accept your prayer."
    )
    await tts_save(walk_text, "en-IN-PrabhatNeural", "namaz_walkthrough.mp3", rate="-12%", pitch="0Hz")

    # 7. All 28 Arabic Alphabet Letters (tap to hear pronunciation offline!)
    ar_letters = [
        ("ا", "ألف"), ("ب", "باء"), ("ت", "تاء"), ("ث", "ثاء"),
        ("ج", "جيم"), ("ح", "حاء"), ("خ", "خاء"), ("د", "دال"),
        ("ذ", "ذال"), ("ر", "راء"), ("ز", "زاي"), ("س", "سين"),
        ("ش", "شين"), ("ص", "صاد"), ("ض", "ضاد"), ("ط", "طاء"),
        ("ظ", "ظاء"), ("ع", "عين"), ("غ", "غين"), ("ف", "فاء"),
        ("ق", "قاف"), ("ك", "كاف"), ("ل", "لام"), ("م", "ميم"),
        ("ن", "نون"), ("ه", "هاء"), ("و", "واو"), ("ي", "ياء"),
    ]
    tasks = []
    for i, (ch, word) in enumerate(ar_letters, 1):
        tasks.append(tts_save(f"{word}", "ar-SA-HamedNeural", f"ar_l{i:02d}.mp3", rate="-18%", pitch="0Hz"))
    # 8. All 9 Extra Urdu Nastaliq Letters
    ur_letters = [
        "پے", "ٹے", "چے", "ڈے", "ڑے", "ژے", "گاف", "نون غنہ", "بڑی یے"
    ]
    for i, word in enumerate(ur_letters, 1):
        tasks.append(tts_save(word, "ur-PK-AsadNeural", f"ur_l{i:02d}.mp3", rate="-15%", pitch="0Hz"))

    # Run in batches of 6 to stay polite to TTS service
    for k in range(0, len(tasks), 6):
        await asyncio.gather(*tasks[k:k + 6])


async def main():
    print("[1/2] Downloading 4 additional authentic Adhans...")
    download_more_adhans()
    print("\n[2/2] Generating soothing offline neural AI audio (99 Names, Dhikr, Naats, Namaz Walkthrough, Arabic & Urdu letters)...")
    await generate_all_tts()
    print("\nALL OFFLINE AUDIO GENERATED!")


if __name__ == "__main__":
    asyncio.run(main())
