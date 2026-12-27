import 'package:flutter/material.dart';
import '../../../core/services/share_helper.dart';
import '../../../core/theme/salah_colors.dart';
import '../../../shared/widgets/luxury_components.dart';

/// Full Categorized Islamic History (Wakiya) Encyclopedia — 6 Eras, 30 Authentic Accounts.
/// Zero visual depictions of Prophets.
class WakiyaHistoryScreen extends StatefulWidget {
  const WakiyaHistoryScreen({super.key});

  @override
  State<WakiyaHistoryScreen> createState() => _WakiyaHistoryScreenState();
}

class _WakiyaHistoryScreenState extends State<WakiyaHistoryScreen> {
  String _era = 'All';

  static const _eras = ['All', 'Prophets', 'Seerah', 'Caliphs', 'Sahabah', 'Scholars & Golden Age'];

  static const _stories = [
    // PROPHETS
    ('Prophets', 'Prophet Adam (AS) & Repentance', 'Quran 7:23', 'When Adam (AS) and Hawwa slipped, they immediately turned back with sincere humility: "Rabbana zalamna anfusana..." Teaching humanity that mercy always follows sincere Tawbah.'),
    ('Prophets', 'Prophet Nuh (AS) & the Ark', 'Quran 11:36–48', 'For 950 years Nuh (AS) called his people to Tawhid with tireless patience. Allah commanded him to build the Ark, preserving faith through the great flood.'),
    ('Prophets', 'Prophet Ibrahim (AS) & the Fire', 'Quran 21:68–70', 'Thrown into a blazing fire for refusing idol worship, Ibrahim (AS) trusted Allah completely. Allah commanded the fire: "Be coolness and safety upon Ibrahim."'),
    ('Prophets', 'Ibrahim & Ismail (AS): Building the Kaaba', 'Quran 2:127', 'Father and son raised the Sacred Foundations of the Kaaba together, praying humbly: "Rabbana taqabbal minna..." — our Lord, accept this service from us.'),
    ('Prophets', 'Prophet Yusuf (AS) & Forgiveness', 'Quran 12:92', 'After betrayal, slavery, and prison, Yusuf (AS) rose to lead Egypt and forgave the very brothers who threw him into a well: "No blame will there be upon you today."'),
    ('Prophets', 'Prophet Ayyub (AS) & Patience', 'Quran 21:83–84', 'Losing health, wealth, and family, Ayyub (AS) never complained bitterly — he turned gently to Allah, who restored his health and doubled his blessings.'),
    ('Prophets', 'Prophet Musa (AS) & Parting the Sea', 'Quran 26:61–67', 'Cornered between Pharaoh\'s army and the Red Sea, Musa (AS) declared: "Indeed, with me is my Lord; He will guide me." The sea parted into dry paths of deliverance.'),
    ('Prophets', 'Prophet Yunus (AS) in the Whale', 'Quran 21:87–88', 'From darkness beneath the ocean inside the whale, Yunus (AS) prayed "La ilaha illa Anta, Subhanaka inni kuntu minaz-zalimin" and Allah answered him immediately.'),
    ('Prophets', 'Prophet Dawood (AS) & Gratitude', 'Quran 34:10–13', 'Blessed with kingship, wisdom, and a melodic voice in praising Allah, Dawood (AS) taught leaders to fast alternate days and work with their own hands.'),
    ('Prophets', 'Prophet Sulayman (AS) & Humility', 'Quran 27:19', 'Overhearing an ant warn its colony while commanding a vast kingdom, Sulayman (AS) smiled and thanked Allah — refusing pride even with unmatched power.'),
    ('Prophets', 'Prophet Isa (AS) & Mercy', 'Quran 19:30–33', 'Born miraculously to Maryam (AS), Isa (AS) healed the sick by Allah\'s permission and called people to worship the One God with compassion and humility.'),
    // SEERAH
    ('Seerah', 'Year of the Elephant (Am al-Fil)', 'Surah Al-Fil 105', 'When Abraha marched with elephants against the Kaaba in the year Prophet Muhammad ﷺ was born, Allah protected His House with flocks of birds carrying stones.'),
    ('Seerah', 'First Revelation in Cave Hira', 'Quran 96:1–5', 'At age 40, Angel Jibril brought the first command: "Iqra!" (Read in the name of your Lord) — marking the dawn of the final guidance for humanity.'),
    ('Seerah', 'Journey to Ta\'if & Mercy', 'Sahih al-Bukhari 3231', 'Rejected and stoned until bleeding in Ta\'if, the Prophet ﷺ refused the angel\'s offer to crush the city, praying instead that their descendants would worship Allah.'),
    ('Seerah', 'Isra wal-Mi\'raj & Gift of Salah', 'Quran 17:1', 'In one blessed night journey to Masjid Al-Aqsa and beyond the heavens, the five daily prayers were gifted directly to the Ummah.'),
    ('Seerah', 'Hijrah & Cave of Thawr', 'Quran 9:40', 'As pursuers stood outside Cave Thawr, Prophet Muhammad ﷺ reassured Abu Bakr (RA): "Do not grieve; indeed Allah is with us."'),
    ('Seerah', 'Battle of Badr (17 Ramadan, 2 AH)', 'Quran 3:123', 'Outnumbered more than three to one, 313 believers stood firm with sincere dua and Allah granted a decisive victory for truth.'),
    ('Seerah', 'Battle of Uhud & Discipline', 'Quran 3:152', 'A lasting lesson in obeying leadership and guarding against worldly distraction — yet believers rose back with renewed faith and unity.'),
    ('Seerah', 'Treaty of Hudaybiyyah (6 AH)', 'Surah Al-Fath 48:1', 'What looked like a difficult compromise became a "clear victory" — peace allowed Islam to spread freely across Arabia within two years.'),
    ('Seerah', 'Conquest of Makkah (8 AH)', 'Seerah', 'Returning triumphant to the city that persecuted Muslims for 13 years, Prophet Muhammad ﷺ entered humbly and forgave his enemies: "Go, you are free."'),
    ('Seerah', 'Farewell Sermon (Hajjatul Wada)', '10 AH', 'In his final address at Arafah, the Prophet ﷺ abolished racism and class superiority: "An Arab has no superiority over a non-Arab except by piety."'),
    // CALIPHS
    ('Caliphs', 'Abu Bakr as-Siddiq (RA)', '1st Caliph', 'Known for unwavering truth, generosity in charity, and preserving the unity of the Ummah and compiling the Quran after the Prophet ﷺ passed away.'),
    ('Caliphs', 'Umar ibn al-Khattab (RA) & Justice', '2nd Caliph', 'Carried sacks of flour on his own shoulders at night to feed a hungry family, fearing accountability before Allah for even one neglected citizen.'),
    ('Caliphs', 'Uthman ibn Affan (RA) & Generosity', '3rd Caliph', 'Bought the Well of Rumah for free public water, funded hardship campaigns, and unified the standard Mushaf copy of the Holy Quran.'),
    ('Caliphs', 'Ali ibn Abi Talib (RA) & Wisdom', '4th Caliph', 'Renowned for courage, deep Quranic knowledge, humility in leadership, and memorable counsel on mercy, patience, and self-accountability.'),
    // SAHABAH & WOMEN
    ('Sahabah', 'Khadijah bint Khuwaylid (RA)', 'Mother of Believers', 'First person to embrace Islam, she comforted Prophet Muhammad ﷺ after the first revelation with unmatched loyalty, courage, and generosity.'),
    ('Sahabah', 'Bilal ibn Rabah (RA) — First Muezzin', 'Sahih al-Bukhari', 'Enduring scorching desert stones crying "Ahad! Ahad!" (One! One!), the freed Ethiopian slave became Islam\'s very first caller to prayer atop the Kaaba.'),
    ('Sahabah', 'Aisha bint Abi Bakr (RA) — Scholar', 'Mother of Believers', 'Transmitted over 2,200 authentic Hadiths, teaching men and women fiqh, medicine, poetry, and Quranic explanation for decades.'),
    // SCHOLARS & GOLDEN AGE
    ('Scholars & Golden Age', 'Imam Abu Hanifa & Imam Bukhari', 'Classical Heritage', 'Imam Abu Hanifa systematized compassionate Islamic jurisprudence (Fiqh), while Imam Bukhari traveled thousands of miles over 16 years verifying Sahih al-Bukhari.'),
    ('Scholars & Golden Age', 'Salahuddin Ayyubi & Jerusalem', '583 AH / 1187 CE', 'Upon liberating Jerusalem, Salahuddin protected civilians, freed poor captives with his own funds, and safeguarded places of worship — inspiring generations with chivalry.'),
    ('Scholars & Golden Age', 'Golden Age of Science (House of Wisdom)', 'Baghdad / Cordoba', 'Muslim scholars like Al-Khwarizmi (algebra/algorithms), Ibn al-Haytham (optics), and Ibn Sina (medicine) advanced human knowledge as an act of grateful reflection.'),
  ];

  @override
  Widget build(BuildContext context) {
    final items = _era == 'All' ? _stories : _stories.where((s) => s.$1 == _era).toList();
    return Scaffold(
      appBar: AppBar(title: Text('Islamic History (${_stories.length} Stories)')),
      body: Column(
        children: [
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              children: _eras.map((e) => Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ChoiceChip(
                      label: Text(e, style: const TextStyle(fontSize: 11.5)),
                      selected: _era == e,
                      onSelected: (_) => setState(() => _era = e),
                    ),
                  )).toList(),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 30),
              itemCount: items.length,
              itemBuilder: (ctx, i) {
                final s = items[i];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(15),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.history_edu_outlined, color: SalahColors.champagneGold, size: 20),
                              const SizedBox(width: 8),
                              Expanded(child: Text(s.$2, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15))),
                              IconButton(
                                tooltip: 'Share Story',
                                visualDensity: VisualDensity.compact,
                                icon: const Icon(Icons.share_outlined, size: 18, color: SalahColors.champagneGold),
                                onPressed: () => ShareHelper.shareText(
                                  title: s.$2,
                                  body: s.$4,
                                  source: '${s.$1} • ${s.$3}',
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              SourceBadge(label: s.$1),
                              const SizedBox(width: 6),
                              Text(s.$3, style: Theme.of(context).textTheme.bodySmall),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(s.$4, style: const TextStyle(fontSize: 13.8, height: 1.55)),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
