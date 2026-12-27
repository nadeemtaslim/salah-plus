import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/l10n/app_l10n.dart';
import '../../../core/services/settings_provider.dart';
import '../../../core/theme/salah_colors.dart';

class LibraryScreen extends ConsumerWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n(ref.watch(settingsProvider).appLanguage);
    final items = [
      (Icons.auto_stories, l.tr('hadith'), 'All 9 books • 36,000+ offline', '/hadith'),
      (Icons.volunteer_activism_outlined, l.tr('dua'), '290 Duas • Quranic & Hisnul Muslim', '/dua'),
      (Icons.wb_twilight, l.tr('azkar'), 'Guided Morning & Evening Azkar', '/azkar'),
      (Icons.radio_button_checked, l.tr('tasbih'), 'Animated bead ring & haptics', '/tasbih'),
      (Icons.star_outline_rounded, l.tr('names_99'), 'Asma ul Husna • Flashcards', '/names99'),
      (Icons.school_outlined, 'Wudu, Namaz & Muezzin', 'Rakat colors, 6 postures & Iqamah', '/learning'),
      (Icons.translate_outlined, 'Arabic & Urdu Courses', 'Structured lessons & certificate', '/learn-languages'),
      (Icons.auto_awesome_outlined, 'Quranic Surah Stories', 'All 114 illustrated story cards', '/surah-stories'),
      (Icons.explore, 'Explore Islamic Hub', 'Courses, khutbahs, history & series', '/explore'),
      (Icons.self_improvement_outlined, 'Wazifa & Jummah', 'Authentic remembrances & checklist', '/wazifa'),
      (Icons.music_note_outlined, 'Naat & Meditation', 'Natural voice links & breathing', '/naat-meditation'),
      (Icons.history_edu_outlined, 'Wakiya History', 'Prophets & Islamic stories', '/wakiya'),
      (Icons.mosque_outlined, l.tr('hajj_umrah'), 'Pilgrimage guide & counters', '/hajj-umrah'),
      (Icons.calendar_month_outlined, l.tr('calendar'), 'Full Hijri calendar (1900–2100)', '/calendar'),
      (Icons.check_circle_outline, 'Namaz/Ramadan/Quran', '3-tab completion tracker', '/tracker'),
      (Icons.calculate_outlined, l.tr('zakat'), 'India INR ₹ • Gold/Silver Nisab', '/zakat'),
      (Icons.live_tv_outlined, l.tr('makkah_live'), 'Haramain clocks & official live', '/haramain'),
      (Icons.map_outlined, 'Nearby Halal', 'Mosques, halal food & services', '/nearby'),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(l.tr('nav_library')),
        actions: [
          IconButton(icon: const Icon(Icons.search), onPressed: () => context.push('/search')),
        ],
      ),
      body: GridView.builder(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.18,
        ),
        itemCount: items.length,
        itemBuilder: (ctx, i) {
          final it = items[i];
          return InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => context.push(it.$4),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: SalahColors.champagneGold.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(it.$1, color: SalahColors.champagneGold, size: 22),
                    ),
                    const Spacer(),
                    Text(it.$2, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15), maxLines: 1, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 2),
                    Text(it.$3, style: Theme.of(context).textTheme.bodySmall, maxLines: 2, overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
