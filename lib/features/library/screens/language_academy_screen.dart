import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/services/audio_controller.dart';
import '../../../core/services/share_helper.dart';
import '../../../core/theme/salah_colors.dart';
import '../../../shared/widgets/luxury_components.dart';

/// Complete Learning Academy with 4 full structured courses (readable lessons inside EVERY module!),
/// tap-to-hear Arabic & Urdu letter sounds, quiz, progress %, Share & personal Certificate!
class LanguageAcademyScreen extends ConsumerStatefulWidget {
  const LanguageAcademyScreen({super.key});

  @override
  ConsumerState<LanguageAcademyScreen> createState() => _LanguageAcademyScreenState();
}

class _LanguageAcademyScreenState extends ConsumerState<LanguageAcademyScreen> {
  Set<String> _completedLessons = {};
  int _quizIdx = 0;
  int _score = 0;
  String? _picked;

  static const _arabicLetters = [
    ('ا', 'Alif', 'aa / a', 'ـا  ا', 'Empty space of mouth — straight tall line'),
    ('ب', 'Ba', 'b', 'ـب  ـبـ  بـ  ب', 'Both lips pressed together (1 dot below)'),
    ('ت', 'Ta', 't (soft)', 'ـت  ـتـ  تـ  ت', 'Tip of tongue behind upper teeth (2 dots above)'),
    ('ث', 'Tha', 'th (think)', 'ـث  ـثـ  ثـ  ث', 'Tongue tip touches upper teeth edge (3 dots above)'),
    ('ج', 'Jeem', 'j', 'ـج  ـجـ  جـ  ج', 'Middle of tongue meets palate (1 dot inside)'),
    ('ح', 'Ha', 'deep h', 'ـح  ـحـ  حـ  ح', 'Middle throat whisper (no dot)'),
    ('خ', 'Kha', 'kh (throat)', 'ـخ  ـخـ  خـ  خ', 'Upper throat like soft "kh" (1 dot above)'),
    ('د', 'Dal', 'd (soft)', 'ـد  د', 'Tip of tongue to roots of upper teeth'),
    ('ذ', 'Dhal', 'dh (this)', 'ـذ  ذ', 'Tip of tongue gently between teeth (1 dot)'),
    ('ر', 'Ra', 'r', 'ـر  ر', 'Tip of tongue taps upper gum ridge'),
    ('ز', 'Zay', 'z', 'ـز  ز', 'Buzzing "z" sound (1 dot above)'),
    ('س', 'Seen', 's', 'ـس  ـسـ  سـ  س', 'Light "s" whistle (3 teeth, no dots)'),
    ('ش', 'Sheen', 'sh', 'ـش  ـشـ  شـ  ش', 'Middle tongue spreads for "sh" (3 dots)'),
    ('ص', 'Sad', 'heavy S', 'ـص  ـصـ  صـ  ص', 'Full-mouth heavy "S" (back tongue raised)'),
    ('ض', 'Dad', 'heavy D', 'ـض  ـضـ  ضـ  ض', 'Side of tongue presses upper molars'),
    ('ط', 'Ta', 'heavy T', 'ـط  ـطـ  طـ  ط', 'Full-mouth heavy "T"'),
    ('ظ', 'Za', 'heavy Z', 'ـظ  ـظـ  ظـ  ظ', 'Heavy "dh/z" between teeth'),
    ('ع', 'Ayn', 'deep a', 'ـع  ـعـ  عـ  ع', 'Deep middle throat squeeze'),
    ('غ', 'Ghayn', 'gh', 'ـغ  ـغـ  غـ  غ', 'Gargling upper throat sound (1 dot)'),
    ('ف', 'Fa', 'f', 'ـف  ـفـ  فـ  ف', 'Upper teeth gently touch lower lip (1 dot)'),
    ('ق', 'Qaf', 'deep K', 'ـق  ـقـ  قـ  ق', 'Back of tongue hits soft palate (2 dots)'),
    ('ك', 'Kaf', 'k', 'ـك  ـكـ  كـ  ك', 'Light "k" forward of Qaf'),
    ('ل', 'Lam', 'l', 'ـل  ـلـ  لـ  ل', 'Edge of tongue meets upper gum'),
    ('م', 'Meem', 'm', 'ـم  ـمـ  مـ  م', 'Both lips close softly with nasal tone'),
    ('ن', 'Noon', 'n', 'ـن  ـنـ  نـ  ن', 'Tongue tip + light nose resonance (1 dot)'),
    ('ه', 'Ha', 'soft h', 'ـه  ـهـ  هـ  ه', 'Bottom throat airy "h"'),
    ('و', 'Waw', 'w / oo', 'ـو  و', 'Rounded lips pushed forward'),
    ('ي', 'Ya', 'y / ee', 'ـي  ـيـ  يـ  ي', 'Middle tongue raised toward palate (2 dots below)'),
  ];

  static const _urduExtraLetters = [
    ('پ', 'Pay', 'p', 'As in Paani (water)'),
    ('ٹ', 'Tay (hard)', 't (ट)', 'Tongue curls up (like "top")'),
    ('چ', 'Chay', 'ch', 'As in Chai (tea)'),
    ('ڈ', 'Dal (hard)', 'd (ड)', 'Tongue curls up (like "door")'),
    ('ڑ', 'Ray (flap)', 'r (ड़)', 'Quick tongue flap'),
    ('ژ', 'Zhay', 'zh', 'Soft "s" in "measure"'),
    ('گ', 'Gaf', 'g', 'As in Gulab (rose)'),
    ('ں', 'Noon Ghunna', 'nasal n', 'Nasal ending without hard "n"'),
    ('ے', 'Badi Ye', 'ay / e', 'As in Mere (my)'),
  ];

  static const _courses = [
    _CourseData(
      id: 'arabic_foundations',
      title: 'Quranic Arabic: Beginner to Reader',
      level: 'Beginner • 6 Full Lessons',
      about: 'Start from zero and learn all 28 Arabic letters, connected forms, short vowels (Harakat), Tanween, Sukoon, Shaddah, and everyday Quranic words.',
      resources: ['28 Arabic Letters Audio Tab', 'Connected Shape Reference', 'Core Quranic Vocabulary Sheet'],
      modules: [
        _LessonData(
          id: 'm1',
          title: 'Lesson 1: Meet the Arabic Alphabet',
          summary: 'Right-to-left script with 28 letters.',
          arabic: 'أ ب ت ث ج ح خ د ذ ر ز س ش ص ض ط ظ ع غ ف ق ك ل م ن ه و ي',
          content: 'Arabic is written and read from RIGHT to LEFT. Every letter has a distinct name and sound. Notice there are no capital or lowercase letters — instead, letters change shape slightly depending on whether they appear at the beginning, middle, or end of a word.\n\nPractice Tip: Open the "Arabic Letters" tab next door and tap 5 letters every day to master their sounds.',
        ),
        _LessonData(
          id: 'm2',
          title: 'Lesson 2: Dots & Sound Families',
          summary: 'Master matching shapes distinguished by dots.',
          arabic: 'ب ت ث  •  ج ح خ  •  د ذ  •  ر ز  •  س ش  •  ص ض',
          content: 'Many Arabic letters share the EXACT same base curve and differ only by dots:\n• Boat family: ب (1 below = B), ت (2 above = T), ث (3 above = Th)\n• Wave family: ج (1 inside = J), ح (empty = deep H), خ (1 above = Kh)\n• Heavy vs Light: Always raise the back of your tongue for ص ض ط ظ ق غ خ.',
        ),
        _LessonData(
          id: 'm3',
          title: 'Lesson 3: The 6 Non-Connecting Letters',
          summary: 'Know which letters never join to the left.',
          arabic: 'ا  د  ذ  ر  ز  و',
          content: 'Most Arabic letters hold hands on both sides. Only SIX letters refuse to connect to the letter coming after them (to their left):\nAlif (ا), Dal (د), Dhal (ذ), Ra (ر), Zay (ز), and Waw (و).\n\nExample: رَزَقَ (Razaqa — He provided). Notice Ra and Zay stand cleanly separate.',
        ),
        _LessonData(
          id: 'm4',
          title: 'Lesson 4: Short Vowels (Harakat)',
          summary: 'Fatha (Zabar), Kasra (Zer), Damma (Pesh).',
          arabic: 'بَ (Ba)  •  بِ (Bi)  •  بُ (Bu)',
          content: '• Fatha / Zabar (ــَـ): Short dash ABOVE → short "a" sound (like "u" in "but").\n• Kasra / Zer (ــِـ): Short dash BELOW → short "i" sound (like "i" in "sit").\n• Damma / Pesh (ــُـ): Tiny curl ABOVE → short "u" sound (like "u" in "put").\n\nKeep each vowel crisp — just ONE beat long!',
        ),
        _LessonData(
          id: 'm5',
          title: 'Lesson 5: Tanween, Sukoon & Shaddah',
          summary: 'Double vowels, resting stop & doubled consonants.',
          arabic: 'بً (ban)  •  بٍ (bin)  •  بٌ (bun)  •  بْ (b)  •  بّ (bb)',
          content: '• Tanween (ــً ــٍ ــٌ): Adds an "-n" sound at the end of nouns: Kitaabun, Baytin, Qalaman.\n• Sukoon (ــْـ): Tiny circle indicating NO vowel — stop gently on the consonant: قُلْ (Qul).\n• Shaddah (ــّـ): "w"-shaped mark meaning double/stress the letter: رَبِّ (Rabbi).',
        ),
        _LessonData(
          id: 'm6',
          title: 'Lesson 6: Essential Quranic Vocabulary',
          summary: 'High-frequency words appearing hundreds of times.',
          arabic: 'رَبّ • كِتَاب • نُور • رَحْمَة • هُدًى • صَلَاة • جَنَّة',
          content: '• رَبّ (Rabb) — Lord / Sustainer\n• كِتَاب (Kitab) — Book / Scripture\n• نُور (Noor) — Light\n• رَحْمَة (Rahmah) — Mercy\n• هُدًى (Huda) — Guidance\n• صَلَاة (Salah) — Prayer\n• جَنَّة (Jannah) — Paradise\n• قَلْب (Qalb) — Heart\n• عِلْم (Ilm) — Knowledge\n• سَلَام (Salam) — Peace',
        ),
      ],
    ),
    _CourseData(
      id: 'tajweed_mastery',
      title: 'Recite with Fluency: Complete Tajweed',
      level: 'Intermediate → Advanced • 6 Full Lessons',
      about: 'Master essential rules for reciting the Holy Quran accurately and respectfully: Makharij, Sifaat, Noon/Meem Sakinah, Qalqalah, Madd, and Waqf stops.',
      resources: ['Qalqalah Echo Letters', 'Idgham & Ikhfa Rules', 'Quranic Stop Symbols Key'],
      modules: [
        _LessonData(
          id: 't1',
          title: 'Lesson 1: Makharij al-Huruf (5 Articulation Areas)',
          summary: 'Where every Arabic sound originates.',
          arabic: 'ٱلْجَوْف • ٱلْحَلْق • ٱللِّسَان • ٱلشَّفَتَان • ٱلْخَيْشُوم',
          content: 'Every Arabic letter emerges from one of 5 main speech zones:\n1. Al-Jawf (Empty mouth space): Long vowels ا و ي.\n2. Al-Halq (Throat): ء ه (bottom), ع ح (middle), غ خ (upper).\n3. Al-Lisan (Tongue): Most consonants (ق ك ج ش ي ض ل ن ر ط د ت ص ز س ظ ذ ث).\n4. Ash-Shafatan (Lips): ف ب م و.\n5. Al-Khayshoom (Nasal cavity): Ghunna nasal resonance.',
        ),
        _LessonData(
          id: 't2',
          title: 'Lesson 2: Heavy vs Light Letters (Tafkheem)',
          summary: 'The 7 permanently heavy letters.',
          arabic: 'خُصَّ ضَغْطٍ قِظْ  (خ ص ض غ ط ق ظ)',
          content: 'Memorize the classic mnemonic "Khussa Daghtin Qiz" — these 7 letters are ALWAYS pronounced full-mouth (heavy) by elevating the back of your tongue toward the roof of the mouth. All other letters are light (except ر and ل of "Allah" depending on surrounding vowels).',
        ),
        _LessonData(
          id: 't3',
          title: 'Lesson 3: Noon Sakinah (نْ) & Tanween Rules',
          summary: 'Izhar, Idgham, Iqlab & Ikhfa.',
          arabic: 'ي ر م ل و ن  (يَرْمَلُونَ)',
          content: 'When نْ or Tanween is followed by:\n1. Throat letters (ء ه ع ح غ خ) → IZHAR (pronounce clearly).\n2. Letters in ي ر م ل و ن → IDGHAM (merge smoothly; nasal with ي ن م و).\n3. Letter ب → IQLAB (change N sound to hidden M with nasal hold).\n4. Remaining 15 letters → IKHFA (softly hide N sound with 2-count nasal tone).',
        ),
        _LessonData(
          id: 't4',
          title: 'Lesson 4: Ghunna (Nasal Resonance)',
          summary: 'Hold Noon/Meem Shaddah for 2 counts.',
          arabic: 'إِنَّ • ثُمَّ • عَمَّ',
          content: 'Whenever you see Noon Mushaddadah (نّ) or Meem Mushaddadah (مّ), linger gently on the nasal hum for TWO full counts before moving to the next vowel. Think of "In-na", "Thum-ma", "Am-ma" with peaceful serenity.',
        ),
        _LessonData(
          id: 't5',
          title: 'Lesson 5: Qalqalah & Madd Elongation',
          summary: 'Echo bounce & smooth stretching.',
          arabic: 'قُطْبُ جَدٍّ  (ق ط ب ج د)',
          content: '• Qalqalah (Echo letters: ق ط ب ج د): Give a crisp, light rebound when carrying Sukoon — e.g., قُلْ هُوَ اللَّهُ أَحَدْ (Ahad!).\n• Natural Madd (2 counts): Stretch ا after Fatha, و after Damma, ي after Kasra.\n• Secondary Madd (4–6 counts): Stretch longer when followed by Hamza (ء) or Sukoon (~).',
        ),
        _LessonData(
          id: 't6',
          title: 'Lesson 6: Al-Waqf wal-Ibtida (Quran Stop Marks)',
          summary: 'Know exactly where to pause or continue.',
          arabic: 'مـ  •  لا  •  ج  •  صلے  •  قلے',
          content: '• مـ (Waqf Lazim): MUST stop to preserve true meaning.\n• لا (La): Do NOT stop here; continue reading smoothly.\n• ج (Ja\'iz): Equal option to pause or continue.\n• صلے (Al-Wasl Awla): Better to continue.\n• قلے (Al-Waqf Awla): Better to stop and breathe.',
        ),
      ],
    ),
    _CourseData(
      id: 'urdu_nastaliq',
      title: 'Urdu Reading & Nastaliq Script',
      level: 'Beginner → Reader • 4 Full Lessons',
      about: 'Read Urdu books, Naat poetry, Hadith translations, and Tafsir comfortably using authentic Nastaliq typography and the 9 extra Urdu letters.',
      resources: ['9 Extra Urdu Letters Audio Tab', 'Aspiration (Do-Chashmi He) Chart', 'Everyday Islamic Urdu Phrases'],
      modules: [
        _LessonData(
          id: 'u1',
          title: 'Lesson 1: The 9 Extra Urdu Letters',
          summary: 'Sounds unique to Urdu beyond Arabic.',
          arabic: 'پ  ٹ  چ  ڈ  ڑ  ژ  گ  ں  ے',
          content: 'Urdu uses all 28 Arabic letters PLUS these 9 essential letters for South Asian speech:\nپ (P), ٹ (hard T), چ (Ch), ڈ (hard D), ڑ (flapped R), ژ (Zh), گ (G), ں (nasal Noon Ghunna), and ے (Badi Ye "ay/e"). Tap the "Urdu Letters" tab to hear each one!',
        ),
        _LessonData(
          id: 'u2',
          title: 'Lesson 2: Do-Chashmi He (ھ) Aspirations',
          summary: 'Breath-filled consonant blends.',
          arabic: 'بھ  پھ  تھ  ٹھ  جھ  چھ  کھ  گھ',
          content: 'Adding the butterfly-shaped ھ (Do-Chashmi He) adds a soft puff of air:\n• بھائی (Bhaai — brother)\n• پھول (Phool — flower)\n• گھر (Ghar — home)\n• کھانا (Khaana — food)',
        ),
        _LessonData(
          id: 'u3',
          title: 'Lesson 3: Reading Diagonal Nastaliq Flow',
          summary: 'Follow flowing word cascades naturally.',
          arabic: 'اَلْحَمْدُ لِلّٰہِ رَبِّ الْعَالَمِیْن',
          content: 'Unlike straight-line Arabic Naskh, Urdu Nastaliq stacks letters gently downwards from top-right to bottom-left. Read the whole word shape by recognizing starting dots, curves, and ending tail (ا، ر، ن، ں، ے).',
        ),
        _LessonData(
          id: 'u4',
          title: 'Lesson 4: Everyday Islamic Urdu Phrases',
          summary: 'Respectful daily expressions.',
          arabic: 'السلام علیکم • جزاک اللہ خیر • ماشاءاللہ',
          content: '• السلام علیکم (Assalamu Alaikum) — Peace be upon you\n• وعلیکم السلام (Wa Alaikumus Salam) — And upon you be peace\n• جزاک اللہ خیر (JazakAllah Khair) — May Allah reward you with good\n• ان شاء اللہ (InshaAllah) — If Allah wills\n• ماشاءاللہ (MashaAllah) — As Allah has willed',
        ),
      ],
    ),
    _CourseData(
      id: 'pillars_iman',
      title: 'Pillars of Islam, Iman & Daily Sunnah',
      level: 'Essential Foundations • 4 Full Lessons',
      about: 'Clear, authentic overview of the Five Pillars of Islam, Six Articles of Faith, everyday Prophetic manners, and sincere intention (Niyyah).',
      resources: ['Hadith Jibril Reference (Sahih Muslim 8)', 'Daily Sunnah Checklist'],
      modules: [
        _LessonData(
          id: 'p1',
          title: 'Lesson 1: Five Pillars of Islam',
          summary: 'Core actions defining Muslim practice.',
          arabic: 'شَهَادَة • صَلَاة • زَكَاة • صَوْم • حَجّ',
          content: '1. Shahadah: Declaring there is no god worthy of worship except Allah, and Muhammad ﷺ is His Messenger.\n2. Salah: Performing the 5 daily prayers.\n3. Zakat: Annual 2.5% obligatory charity on qualifying wealth.\n4. Sawm: Fasting in the blessed month of Ramadan.\n5. Hajj: Pilgrimage to Makkah once in a lifetime if able.',
        ),
        _LessonData(
          id: 'p2',
          title: 'Lesson 2: Six Articles of Iman (Faith)',
          summary: 'Foundations of belief in the heart.',
          arabic: 'بِٱللَّٰهِ • مَلَائِكَتِهِ • كُتُبِهِ • رُسُلِهِ • ٱلْيَوْمِ ٱلْآخِرِ • ٱلْقَدَرِ',
          content: 'Belief in: (1) Allah alone, (2) His Angels, (3) His Revealed Books, (4) His Prophets & Messengers, (5) The Last Day (Hereafter), and (6) Divine Decree (Qadar), both good and challenging.',
        ),
        _LessonData(
          id: 'p3',
          title: 'Lesson 3: Sincerity (Ikhlas) & Good Character',
          summary: 'The weightiest deed on the scale.',
          arabic: 'إِنَّمَا ٱلْأَعْمَالُ بِٱلنِّيَّاتِ',
          content: '"Actions are judged only by intentions." (Sahih al-Bukhari 1). Good manners toward parents, neighbors, spouses, animals, and strangers elevate a believer more than outward show.',
        ),
        _LessonData(
          id: 'p4',
          title: 'Lesson 4: Everyday Prophetic Sunnah Habits',
          summary: 'Simple routines that bring Barakah.',
          arabic: 'بِسْمِ ٱللَّٰهِ • ٱلْحَمْدُ لِلَّٰهِ',
          content: '• Say Bismillah before eating, entering/leaving home, or starting any good work.\n• Use the right hand for eating, drinking, and giving.\n• Smile gently, greet people warmly with Salam, and forgive others.\n• Sleep early after Isha and wake up briefly for Fajr & remembrance.',
        ),
      ],
    ),
    _CourseData(
      id: 'seerah_prophet',
      title: 'Seerah of Prophet Muhammad ﷺ',
      level: 'Inspiring History • 4 Full Lessons',
      about: 'Walk through the blessed life of the Final Messenger ﷺ from Makkah to Madinah — his honesty, patience, leadership, brotherhood, and universal mercy.',
      resources: ['Key Dates Timeline', 'Lessons from the Farewell Sermon', 'Related Quranic References'],
      modules: [
        _LessonData(
          id: 's1',
          title: 'Lesson 1: Birth & Honesty in Makkah',
          summary: 'Al-Sadiq and Al-Amin before Prophethood.',
          arabic: 'ٱلصَّادِقُ ٱلْأَمِينُ',
          content: 'Born in the Year of the Elephant (570 CE) in Makkah, Muhammad ﷺ grew up an orphan under the care of his grandfather Abdul Muttalib and uncle Abu Talib. Known across Makkah as As-Sadiq (The Truthful) and Al-Amin (The Trustworthy), even those who later opposed his message entrusted him with their valuables.',
        ),
        _LessonData(
          id: 's2',
          title: 'Lesson 2: First Revelation & Patience',
          summary: 'Cave of Hira, Surah Al-Alaq & steadfastness.',
          arabic: 'ٱقْرَأْ بِٱسْمِ رَبِّكَ ٱلَّذِي خَلَقَ',
          content: 'At age 40 in the Cave of Hira, Angel Jibril brought the first words of the Quran: "Read in the name of your Lord who created" (Quran 96:1). Over 13 difficult years in Makkah, the Prophet ﷺ taught pure monotheism, dignity for the weak, and unmatched patience despite boycott and persecution.',
        ),
        _LessonData(
          id: 's3',
          title: 'Lesson 3: The Hijrah & Madinah Brotherhood',
          summary: 'Building a compassionate community.',
          arabic: 'إِنَّمَا ٱلْمُؤْمِنُونَ إِخْوَةٌ',
          content: 'The migration (Hijrah, 622 CE) marks Year 1 of the Islamic calendar. Upon arriving in Madinah, the Prophet ﷺ first built Masjid an-Nabawi, united the Muhajirun and Ansar in brotherhood, and drafted the Charter of Madinah establishing mutual justice and rights among diverse tribes.',
        ),
        _LessonData(
          id: 's4',
          title: 'Lesson 4: Mercy at Makkah & Farewell Sermon',
          summary: 'Forgiveness, equality & timeless guidance.',
          arabic: 'وَمَا أَرْسَلْنَاكَ إِلَّا رَحْمَةً لِّلْعَالَمِينَ',
          content: 'Entering Makkah peacefully in 8 AH, the Prophet ﷺ forgave his former enemies: "No blame upon you today." In his Farewell Sermon (10 AH), he proclaimed equality for all humanity: no Arab has superiority over a non-Arab, nor a non-Arab over an Arab, except by piety and good character.',
        ),
      ],
    ),
    _CourseData(
      id: 'fiqh_salah',
      title: 'Fiqh of Salah & Purification',
      level: 'Practical Worship • 4 Full Lessons',
      about: 'Understand the practical rulings of Wudu, Ghusl, Tayammum, pillars and conditions of Salah, Sajdah Sahw (prostration of forgetfulness), Jummah, and travel prayer.',
      resources: ['Hanafi & Shafi Comparison Notes', 'Sajdah Sahw Quick Chart', 'Qaza & Travel Prayer Guide'],
      modules: [
        _LessonData(
          id: 'f1',
          title: 'Lesson 1: Wudu, Ghusl & Tayammum Essentials',
          summary: 'When each purification applies.',
          arabic: 'إِنَّ ٱللَّٰهَ يُحِبُّ ٱلتَّوَّابِينَ وَيُحِبُّ ٱلْمُتَطَهِّرِينَ',
          content: '• Wudu: Obligatory before Salah & touching the Mushaf. Fard acts (Quran 5:6): washing face, arms to elbows, wiping head, washing feet to ankles.\n• Ghusl: Full body purification rinsing mouth, nose, and entire body.\n• Tayammum: Dry purification using clean earth/dust when water is unavailable or harmful.',
        ),
        _LessonData(
          id: 'f2',
          title: 'Lesson 2: Conditions & Pillars (Fard) of Salah',
          summary: 'Keys that validate every prayer.',
          arabic: 'أَقِيمُوا ٱلصَّلَاةَ',
          content: 'Before starting (Shurut): Purity of body, clothes & place; covering Awrah; prayer time begun; facing Qibla; sincere Niyyah.\nInside Salah (Arkan): Opening Takbir (Takbiratul Ihram), Standing (Qiyam), Reciting Al-Fatihah, Bowing (Ruku), Rising steadily, Two Prostrations (Sujood), Final Sitting (Qa\'dah) & Salam.',
        ),
        _LessonData(
          id: 'f3',
          title: 'Lesson 3: Sajdah Sahw (Forgetfulness Prostration)',
          summary: 'How to gently correct an honest mistake.',
          arabic: 'سَجْدَتَا ٱلسَّهْوِ',
          content: 'If you accidentally miss a Wajib act (e.g., forgetting first Tashahhud) or add/hesitate on a Rak\'ah count, perform two extra prostrations (Sajdah Sahw) at the end of prayer (Hanafi: after 1 Salam to the right, 2 sajdahs, Tashahhud, Durood, Dua, Salam; Shafi/Maliki/Hanbali: right before Salam or after per specific error).',
        ),
        _LessonData(
          id: 'f4',
          title: 'Lesson 4: Jummah, Jamaat & Travel (Qasr)',
          summary: 'Congregational blessings & traveler mercy.',
          arabic: 'فَلَا جُنَاحَ عَلَيْكُمْ أَن تَقْصُرُوا مِنَ ٱلصَّلَاةِ',
          content: '• Jamaat: Praying in congregation carries 27× greater reward (Sahih al-Bukhari 645).\n• Jummah: 2 Fard Rak\'ahs led after the Friday Khutbah, replacing Dhuhr.\n• Travel (Qasr): When traveling beyond ~78–88 km (approx. 48 miles), shorten 4-Rak\'ah Fard prayers (Dhuhr, Asr, Isha) to 2 Rak\'ahs as a mercy from Allah.',
        ),
      ],
    ),
  ];

  static const _quiz = [
    ('Tap the heavy "S" sound in Arabic:', 'ص', ['س', 'ص', 'ش', 'ث']),
    ('Which Urdu letter makes the "P" sound in Paani?', 'پ', ['ب', 'پ', 'ف', 'ت']),
    ('Where does "Ayn (ع)" come from?', 'Middle throat', ['Lips', 'Teeth', 'Middle throat', 'Nose']),
    ('What does Fatha (Zabar ــَـ) sound like?', 'Short "a"', ['Short "a"', 'Short "i"', 'Short "u"', 'Silent']),
    ('How do you read "كِتَابٌ"?', 'Kitaabun (Book)', ['Qalamun (Pen)', 'Kitaabun (Book)', 'Baytun (House)', 'Masjidun']),
    ('Which letters are Qalqalah (echo letters)?', 'ق ط ب ج د', ['ق ط ب ج د', 'ي ر م ل و ن', 'ا د ذ ر ز و', 'س ص ش ض']),
  ];

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    final sp = await SharedPreferences.getInstance();
    final list = sp.getStringList('academy_completed_lessons') ?? const [];
    if (mounted) setState(() => _completedLessons = list.toSet());
  }

  Future<void> _toggleLesson(String lessonKey) async {
    final next = Set<String>.from(_completedLessons);
    if (!next.add(lessonKey)) next.remove(lessonKey);
    setState(() => _completedLessons = next);
    final sp = await SharedPreferences.getInstance();
    await sp.setStringList('academy_completed_lessons', next.toList());
  }

  void _speak(String rawId, String label, String sub) {
    ref.read(audioControllerProvider.notifier).play(url: 'raw://$rawId', title: label, subtitle: sub);
  }

  double _courseProgress(_CourseData c) {
    if (c.modules.isEmpty) return 0;
    final done = c.modules.where((m) => _completedLessons.contains('${c.id}_${m.id}')).length;
    return done / c.modules.length;
  }

  void _openLessonReader(_CourseData course, _LessonData lesson, VoidCallback onChanged) {
    final key = '${course.id}_${lesson.id}';
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setModal) {
          final done = _completedLessons.contains(key);
          return SizedBox(
            height: MediaQuery.of(ctx).size.height * 0.85,
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(
                    color: SalahColors.deepEmerald,
                    borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(course.title, style: const TextStyle(color: SalahColors.softGold, fontSize: 11.5, fontWeight: FontWeight.w700)),
                            Text(lesson.title, style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w800)),
                          ],
                        ),
                      ),
                      IconButton(
                        color: SalahColors.champagneGold,
                        icon: const Icon(Icons.share_outlined),
                        onPressed: () => ShareHelper.shareText(
                          title: '${course.title} — ${lesson.title}',
                          arabic: lesson.arabic,
                          body: lesson.content,
                        ),
                      ),
                      IconButton(color: Colors.white, icon: const Icon(Icons.close), onPressed: () => Navigator.pop(ctx)),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(18),
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: SalahColors.champagneGold.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: SalahColors.champagneGold.withValues(alpha: 0.5)),
                        ),
                        child: ArabicText(lesson.arabic, size: 26, textAlign: TextAlign.center),
                      ),
                      const SizedBox(height: 16),
                      Text(lesson.content, style: const TextStyle(fontSize: 15, height: 1.7)),
                    ],
                  ),
                ),
                SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: done ? SalahColors.successJade : SalahColors.royalEmerald,
                          foregroundColor: Colors.white,
                        ),
                        onPressed: () async {
                          await _toggleLesson(key);
                          setModal(() {});
                          onChanged();
                        },
                        icon: Icon(done ? Icons.check_circle : Icons.check),
                        label: Text(done ? 'Completed ✓ (Tap to Unmark)' : 'Mark Lesson Complete'),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _openCourseDetail(_CourseData c) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setModal) {
          final pct = _courseProgress(c);
          final pctInt = (pct * 100).round();
          return DefaultTabController(
            length: 3,
            child: SizedBox(
              height: MediaQuery.of(ctx).size.height * 0.88,
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: const BoxDecoration(
                      color: SalahColors.deepEmerald,
                      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(c.title, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
                            ),
                            IconButton(color: Colors.white, icon: const Icon(Icons.close), onPressed: () => Navigator.pop(ctx)),
                          ],
                        ),
                        Text(c.level, style: const TextStyle(color: SalahColors.softGold, fontSize: 12.5, fontWeight: FontWeight.w600)),
                        const SizedBox(height: 10),
                        LinearProgressIndicator(
                          value: pct,
                          color: SalahColors.champagneGold,
                          backgroundColor: Colors.white24,
                          minHeight: 8,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Text('$pctInt% completed', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
                            const Spacer(),
                            TextButton.icon(
                              onPressed: pctInt >= 80 ? () => _showCertificate(context, c.title, pctInt) : null,
                              icon: Icon(Icons.workspace_premium, size: 17, color: pctInt >= 80 ? SalahColors.champagneGold : Colors.white38),
                              label: Text(
                                pctInt >= 80 ? 'View Certificate' : 'Certificate at 80%',
                                style: TextStyle(color: pctInt >= 80 ? SalahColors.champagneGold : Colors.white54, fontSize: 12),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const TabBar(tabs: [Tab(text: 'Lessons'), Tab(text: 'About'), Tab(text: 'Resources')]),
                  Expanded(
                    child: TabBarView(
                      children: [
                        ListView(
                          padding: const EdgeInsets.all(14),
                          children: c.modules.map((m) {
                            final key = '${c.id}_${m.id}';
                            final done = _completedLessons.contains(key);
                            return Card(
                              margin: const EdgeInsets.only(bottom: 8),
                              child: ListTile(
                                leading: Icon(
                                  done ? Icons.check_circle_rounded : Icons.play_lesson_outlined,
                                  color: done ? SalahColors.successJade : SalahColors.champagneGold,
                                ),
                                title: Text(m.title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                                subtitle: Text(m.summary, style: const TextStyle(fontSize: 12.5)),
                                trailing: const Icon(Icons.chevron_right),
                                onTap: () => _openLessonReader(c, m, () => setModal(() {})),
                              ),
                            );
                          }).toList(),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(18),
                          child: Text(c.about, style: const TextStyle(fontSize: 14.5, height: 1.6)),
                        ),
                        ListView(
                          padding: const EdgeInsets.all(16),
                          children: c.resources
                              .map((r) => Card(
                                    margin: const EdgeInsets.only(bottom: 8),
                                    child: ListTile(
                                      leading: const Icon(Icons.check_circle_outline, color: SalahColors.champagneGold),
                                      title: Text(r, style: const TextStyle(fontWeight: FontWeight.w600)),
                                    ),
                                  ))
                              .toList(),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _showCertificate(BuildContext context, String courseTitle, int pct) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: SalahColors.deepEmerald,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: SalahColors.champagneGold, width: 2),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.workspace_premium, size: 54, color: SalahColors.champagneGold),
            const SizedBox(height: 8),
            const Text('CERTIFICATE OF COMPLETION',
                style: TextStyle(color: SalahColors.champagneGold, fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 1.4)),
            const SizedBox(height: 10),
            const Text('Awarded by SALAH PLUS Academy', style: TextStyle(color: Colors.white70, fontSize: 12)),
            const SizedBox(height: 8),
            Text(courseTitle, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            Text('Progress Achieved: $pct%', style: const TextStyle(color: SalahColors.softGold, fontSize: 12.5)),
            const SizedBox(height: 6),
            const Text('For mastery of Quran recitation, review with a qualified teacher.',
                textAlign: TextAlign.center, style: TextStyle(color: Colors.white54, fontSize: 11)),
          ],
        ),
        actions: [
          TextButton.icon(
            icon: const Icon(Icons.share_outlined, color: SalahColors.champagneGold),
            label: const Text('Share', style: TextStyle(color: SalahColors.champagneGold)),
            onPressed: () => ShareHelper.shareText(
              title: 'SALAH PLUS Academy Certificate',
              body: 'Completed "$courseTitle" ($pct% progress) in the SALAH PLUS Learning Academy!',
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: SalahColors.champagneGold, foregroundColor: SalahColors.deepEmerald),
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Alhamdulillah'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final q = _quiz[_quizIdx % _quiz.length];
    final totalLessons = _courses.fold<int>(0, (sum, c) => sum + c.modules.length);
    final completedTotal = _courses.fold<int>(
      0,
      (sum, c) => sum + c.modules.where((m) => _completedLessons.contains('${c.id}_${m.id}')).length,
    );
    final overallPct = totalLessons == 0 ? 0.0 : completedTotal / totalLessons;

    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: const FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text('Learning Academy'),
          ),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Courses'),
              Tab(text: 'Arabic'),
              Tab(text: 'Urdu'),
              Tab(text: 'Quiz'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // TAB 1: FULL STRUCTURED COURSES WITH READABLE LESSONS
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22),
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF032D24), SalahColors.royalEmerald],
                    ),
                    border: Border.all(color: SalahColors.champagneGold.withValues(alpha: 0.5)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Text('SALAH PLUS ACADEMY',
                              style: TextStyle(color: SalahColors.champagneGold, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1.3)),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                            decoration: BoxDecoration(
                              color: SalahColors.champagneGold.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(99),
                            ),
                            child: Text(
                              '$completedTotal / $totalLessons Lessons',
                              style: const TextStyle(color: SalahColors.softGold, fontSize: 11, fontWeight: FontWeight.w800),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        '6 complete courses with 28 full lessons: Quranic Arabic, Tajweed, Urdu Nastaliq, Pillars & Iman, Seerah & Fiqh of Salah.',
                        style: TextStyle(color: Colors.white, fontSize: 13, height: 1.45),
                      ),
                      const SizedBox(height: 12),
                      LinearProgressIndicator(
                        value: overallPct,
                        color: SalahColors.champagneGold,
                        backgroundColor: Colors.white24,
                        minHeight: 7,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        'Overall Mastery: ${(overallPct * 100).round()}% • Earn a certificate at 80% per course',
                        style: const TextStyle(color: SalahColors.softGold, fontSize: 11.5, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                ..._courses.map((c) {
                  final pct = _courseProgress(c);
                  final pctInt = (pct * 100).round();
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () => _openCourseDetail(c),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(child: Text(c.title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16))),
                                SourceBadge(label: '${c.modules.length} Lessons'),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(c.level, style: const TextStyle(color: SalahColors.champagneGold, fontSize: 12, fontWeight: FontWeight.w700)),
                            const SizedBox(height: 6),
                            Text(c.about, maxLines: 2, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.bodySmall),
                            const SizedBox(height: 10),
                            LinearProgressIndicator(
                              value: pct,
                              color: SalahColors.royalEmerald,
                              backgroundColor: SalahColors.champagneGold.withValues(alpha: 0.2),
                              minHeight: 7,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                Text('$pctInt% completed', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                                const Spacer(),
                                const Text('Start Learning →', style: TextStyle(color: SalahColors.champagneGold, fontWeight: FontWeight.w800, fontSize: 12.5)),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ),

            // TAB 2: Arabic Letters
            ListView.builder(
              padding: const EdgeInsets.all(14),
              itemCount: _arabicLetters.length + 1,
              itemBuilder: (ctx, i) {
                if (i == 0) {
                  return const Padding(
                    padding: EdgeInsets.only(bottom: 10),
                    child: Card(
                      color: SalahColors.deepEmerald,
                      child: Padding(
                        padding: EdgeInsets.all(12),
                        child: Text(
                          'Tap any letter card to hear its pronunciation, and study its connected forms and mouth position (Makhraj).',
                          style: TextStyle(color: Colors.white, fontSize: 13),
                        ),
                      ),
                    ),
                  );
                }
                final idx = i - 1;
                final l = _arabicLetters[idx];
                final rawId = 'ar_l${(idx + 1).toString().padLeft(2, '0')}';
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Card(
                    child: ListTile(
                      onTap: () => _speak(rawId, '${l.$1} — ${l.$2}', 'Sound: ${l.$3}'),
                      leading: SizedBox(width: 48, child: ArabicText(l.$1, size: 34, textAlign: TextAlign.center, color: SalahColors.champagneGold)),
                      title: Text('${l.$2}  (${l.$3})', style: const TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Text('Forms: ${l.$4}\nTip: ${l.$5}', style: const TextStyle(fontSize: 12)),
                      isThreeLine: true,
                      trailing: const Icon(Icons.volume_up_rounded, color: SalahColors.champagneGold),
                    ),
                  ),
                );
              },
            ),

            // TAB 3: Urdu Extra Letters
            ListView(
              padding: const EdgeInsets.all(14),
              children: [
                const Card(
                  color: SalahColors.deepEmerald,
                  child: Padding(
                    padding: EdgeInsets.all(12),
                    child: Text(
                      'Urdu uses all 28 Arabic letters PLUS these 9 extra letters shown in Nastaliq script. Tap any card to hear it spoken.',
                      style: TextStyle(color: Colors.white, fontSize: 13),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                ...List.generate(_urduExtraLetters.length, (idx) {
                  final l = _urduExtraLetters[idx];
                  final rawId = 'ur_l${(idx + 1).toString().padLeft(2, '0')}';
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Card(
                      child: ListTile(
                        onTap: () => _speak(rawId, '${l.$1} — ${l.$2}', l.$3),
                        leading: Directionality(
                          textDirection: TextDirection.rtl,
                          child: SizedBox(
                            width: 48,
                            child: Text(l.$1, textAlign: TextAlign.center, style: const TextStyle(fontFamily: 'NotoNastaliqUrdu', fontSize: 30, color: SalahColors.champagneGold)),
                          ),
                        ),
                        title: Text('${l.$2}  (${l.$3})', style: const TextStyle(fontWeight: FontWeight.w700)),
                        subtitle: Text(l.$4),
                        trailing: const Icon(Icons.volume_up_rounded, color: SalahColors.champagneGold),
                      ),
                    ),
                  );
                }),
              ],
            ),

            // TAB 4: Quiz
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Question ${(_quizIdx % _quiz.length) + 1} / ${_quiz.length}  •  Score: $_score',
                      style: const TextStyle(color: SalahColors.champagneGold, fontWeight: FontWeight.w700), textAlign: TextAlign.center),
                  const SizedBox(height: 12),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Text(q.$1, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700), textAlign: TextAlign.center),
                    ),
                  ),
                  const SizedBox(height: 14),
                  ...q.$3.map((opt) {
                    final selected = _picked == opt;
                    final correct = opt == q.$2;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _picked == null ? null : (correct ? SalahColors.successJade : (selected ? SalahColors.errorRose : null)),
                        ),
                        onPressed: _picked != null ? null : () => setState(() { _picked = opt; if (correct) _score++; }),
                        child: Text(opt, style: const TextStyle(fontSize: 17)),
                      ),
                    );
                  }),
                  if (_picked != null)
                    OutlinedButton(
                      onPressed: () => setState(() { _picked = null; _quizIdx++; }),
                      child: const Text('Next Question'),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LessonData {
  final String id;
  final String title;
  final String summary;
  final String arabic;
  final String content;
  const _LessonData({
    required this.id,
    required this.title,
    required this.summary,
    required this.arabic,
    required this.content,
  });
}

class _CourseData {
  final String id;
  final String title;
  final String level;
  final String about;
  final List<String> resources;
  final List<_LessonData> modules;
  const _CourseData({
    required this.id,
    required this.title,
    required this.level,
    required this.about,
    required this.resources,
    required this.modules,
  });
}
