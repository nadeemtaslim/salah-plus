import 'package:flutter/material.dart';
import '../../../core/theme/salah_colors.dart';
import '../../../shared/widgets/luxury_components.dart';

/// Authentic Wakiya (Stories from the Quran & Islamic History) — zero visual depictions of Prophets.
class WakiyaHistoryScreen extends StatelessWidget {
  const WakiyaHistoryScreen({super.key});

  static const _stories = [
    ('Prophet Ibrahim (AS) & the Fire', 'Quran 21:68–70', 'When tyranny cast Prophet Ibrahim (AS) into a blazing fire for defending pure Tawhid, Allah commanded: "O fire, be coolness and safety upon Ibrahim." He emerged unharmed — teaching unshakeable trust (Tawakkul).'),
    ('Prophet Musa (AS) & the Parting Sea', 'Quran 26:61–67', 'Trapped between the Red Sea and Pharaoh\'s army, Musa (AS) declared firmly: "Indeed, with me is my Lord; He will guide me." The sea parted into paths of safety — reminding believers that relief arrives when hope looks lost.'),
    ('Prophet Yunus (AS) in the Whale', 'Quran 21:87–88', 'In layers of darkness beneath the sea, Yunus (AS) cried out: "La ilaha illa Anta, Subhanaka inni kuntu minaz-zalimin." Allah answered his sincere repentance and delivered him from distress.'),
    ('Prophet Yusuf (AS) & Forgiveness', 'Quran 12:92', 'After years of betrayal, slavery, and imprisonment, Yusuf (AS) met the brothers who wronged him with mercy: "No blame will there be upon you today. May Allah forgive you."'),
    ('Year of the Elephant (Am al-Fil)', 'Surah Al-Fil 105', 'When Abraha marched with elephants to destroy the Kaaba in the year Prophet Muhammad ﷺ was born, Allah protected His Sacred House by sending flocks of birds — proving no army can overcome His decree.'),
    ('Cave of Thawr (The Hijrah)', 'Quran 9:40', 'When pursuers stood right outside the cave mouth during the migration to Madinah, the Prophet ﷺ comforted Abu Bakr (RA): "Do not grieve; indeed Allah is with us."'),
    ('Conquest of Makkah (Mercy Over Revenge)', 'Seerah • 8 AH', 'Returning to the city that had persecuted Muslims for 13 years, Prophet Muhammad ﷺ entered humbly with his head bowed and forgave his former enemies: "Go, for you are free."'),
    ('Umar ibn al-Khattab (RA) & Justice', 'Islamic History', 'Caliph Umar (RA) personally carried flour on his own shoulders at night to feed a hungry family in Madinah, insisting no leader escapes accountability before Allah for even the poorest citizen.'),
    ('Salahuddin Ayyubi & Jerusalem', 'Islamic History • 583 AH', 'When reclaiming Jerusalem, Salahuddin protected civilians, freed captives generously, and honored places of worship — earning respect even among adversaries for chivalry and mercy.'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Islamic History (Wakiya)')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: _stories.map((s) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.history_edu_outlined, color: SalahColors.champagneGold),
                          const SizedBox(width: 8),
                          Expanded(child: Text(s.$1, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15.5))),
                        ],
                      ),
                      const SizedBox(height: 6),
                      SourceBadge(label: s.$2),
                      const SizedBox(height: 8),
                      Text(s.$3, style: const TextStyle(fontSize: 14, height: 1.55)),
                    ],
                  ),
                ),
              ),
            )).toList(),
      ),
    );
  }
}
