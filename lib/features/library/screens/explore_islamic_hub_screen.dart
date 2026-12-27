import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/theme/salah_colors.dart';
import '../../../shared/widgets/luxury_components.dart';

/// Free Islamic Explore Hub (inspired by Qalbox Academy/Series/Lifestyle/Shorts screenshots —
/// ZERO paywalls, ZERO ads, using authentic built-in modules & official external links!).
class ExploreIslamicHubScreen extends StatelessWidget {
  const ExploreIslamicHubScreen({super.key});

  static const _categories = [
    (
      'Free Academy & Courses',
      'Quranic Arabic, Tajweed (Makharij, Sifaat, Waqf) & Urdu Nastaliq — with free certificate.',
      Icons.school_outlined,
      '/learn-languages',
    ),
    (
      'Quranic Surahs & Stories',
      'Swipe through illustrated story cards for all 114 Surahs (Saad, Az-Zumar, Ghaafir, Fussilat & more).',
      Icons.auto_awesome_outlined,
      '/surah-stories',
    ),
    (
      'Wudu, Namaz & Muezzin Guide',
      'Color-coded Rakat chart, 6 aligned postures & full Adhan/Iqamah/Imam role guide.',
      Icons.mosque_outlined,
      '/learning',
    ),
    (
      'Wakiya — Islamic History',
      'Inspiring authentic accounts of Prophets, Sahabah & turning points in Islamic civilization.',
      Icons.history_edu_outlined,
      '/wakiya',
    ),
    (
      'Ask Salah Plus (Unlimited Free)',
      'Instant source-cited answers across Quran, Hadith, Duas & 99 Names — no paywall, no token limit.',
      Icons.question_answer_outlined,
      '/ask',
    ),
    (
      'Namaz, Ramadan & Quran Tracker',
      'Track daily prayers, 30-day Ramadan fasts, Taraweeh & full 6,236-Ayah Khatam progress.',
      Icons.check_circle_outline,
      '/tracker',
    ),
  ];

  static const _officialChannels = [
    (
      'Al-Aqsa & Masjid Al-Haram Live Reflections',
      'Official public broadcasts & Friday Khutbahs from sacred sanctuaries.',
      'https://www.youtube.com/results?search_query=masjid+al+haram+makkah+live+official',
      Icons.live_tv_rounded,
    ),
    (
      'Friday Khutbahs & Inspirational Reminders',
      'Verified scholars discussing patience, family, mercy & purpose.',
      'https://www.youtube.com/results?search_query=islamic+friday+khutbah+reminder+english+urdu',
      Icons.record_voice_over_outlined,
    ),
    (
      'Imam Ash-Shafi\'i Poetry & Wisdom Series',
      'Timeless reflections on humility, knowledge, gratitude & reliance on Allah.',
      'https://www.youtube.com/results?search_query=imam+shafii+poetry+wisdom+series',
      Icons.menu_book_outlined,
    ),
    (
      'Islamic Short Reflections & Lifestyle',
      'Halal travel, Muslim heritage, charity & mindful daily Sunnah habits.',
      'https://www.youtube.com/results?search_query=muslim+heritage+documentary+islamic+history',
      Icons.explore_outlined,
    ),
    (
      'Natural Voice Naats & 99 Names',
      'Authentic human Naat Khwans & Asma ul Husna recitations (no AI voices).',
      'https://www.youtube.com/results?search_query=beautiful+naat+and+99+names+of+allah+recitation',
      Icons.music_note_outlined,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Explore Islamic Hub (Free)')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              gradient: const LinearGradient(colors: [SalahColors.deepEmerald, SalahColors.royalEmerald]),
              border: Border.all(color: SalahColors.champagneGold.withValues(alpha: 0.55)),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text('FREE ALTERNATIVE TO PAID APPS',
                        style: TextStyle(color: SalahColors.champagneGold, fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1.2)),
                    Spacer(),
                    SourceBadge(label: '₹0 FOREVER', onDark: true),
                  ],
                ),
                SizedBox(height: 8),
                Text(
                  'Academy, Surah Stories, History, Unlimited Ask Salah Plus, 15 Verified Reciters & Curated Khutbahs — zero subscriptions, zero ads.',
                  style: TextStyle(color: Colors.white, fontSize: 13.5, height: 1.48),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const SectionHeader(title: 'Built-In Free Experiences (Offline Ready)'),
          const SizedBox(height: 8),
          ..._categories.map((c) => Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: SalahColors.champagneGold.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(c.$3, color: SalahColors.champagneGold),
                  ),
                  title: Text(c.$1, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5)),
                  subtitle: Text(c.$2, style: Theme.of(context).textTheme.bodySmall),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push(c.$4),
                ),
              )),
          const SizedBox(height: 16),
          const SectionHeader(title: 'Curated Series, Khutbahs & Reflections (External)'),
          const SizedBox(height: 8),
          ..._officialChannels.map((v) => Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: Icon(v.$4, color: SalahColors.champagneGold, size: 26),
                  title: Text(v.$1, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                  subtitle: Text(v.$2, style: Theme.of(context).textTheme.bodySmall),
                  trailing: const Icon(Icons.open_in_new_rounded, size: 20, color: SalahColors.champagneGold),
                  onTap: () => launchUrl(Uri.parse(v.$3), mode: LaunchMode.externalApplication),
                ),
              )),
          const SizedBox(height: 10),
          Text(
            'Note on Licensing: Salah Plus does not pirate or restream copyrighted subscription videos (e.g., Qalbox exclusives or copyrighted commercial translations like The Clear Quran®). External items open official public sources.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
