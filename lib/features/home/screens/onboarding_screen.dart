import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/l10n/app_l10n.dart';
import '../../../core/services/content_repository.dart';
import '../../../core/services/settings_provider.dart';
import '../../../core/theme/salah_colors.dart';
import '../../prayer/prayer_calculator.dart';

/// Skippable Smart Onboarding covering language (exact 5), location/Kolkata,
/// prayer method, Hanafi/Standard Asr, Adhan selection, and Quran preferences.
/// Zero compulsory registration!
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  int _step = 0;
  String _cityFilter = '';
  final _nameCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    await ref.read(settingsProvider.notifier).update(
          (c) => c.copyWith(onboardingDone: true, userName: _nameCtrl.text.trim()),
        );
    if (mounted) context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(settingsProvider);
    final l = AppL10n(s.appLanguage);
    const total = 6;

    return Scaffold(
      appBar: AppBar(
        title: Text('Welcome • Step ${_step + 1} / $total'),
        actions: [
          TextButton(onPressed: _finish, child: Text(l.tr('skip'))),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            LinearProgressIndicator(
              value: (_step + 1) / total,
              color: SalahColors.champagneGold,
              backgroundColor: SalahColors.champagneGold.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            const SizedBox(height: 20),
            Expanded(child: _buildStep(s)),
            const SizedBox(height: 12),
            Row(
              children: [
                if (_step > 0)
                  OutlinedButton(
                    onPressed: () => setState(() => _step--),
                    child: Text(l.tr('back')),
                  ),
                const Spacer(),
                ElevatedButton(
                  onPressed: () {
                    if (_step < total - 1) {
                      setState(() => _step++);
                    } else {
                      _finish();
                    }
                  },
                  child: Text(_step < total - 1 ? l.tr('next') : 'Enter Salah Plus'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStep(AppSettings s) {
    switch (_step) {
      case 0:
        return ListView(
          children: [
            Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Image.asset('assets/images/app_icon.png', width: 72, height: 72),
              ),
            ),
            const SizedBox(height: 14),
            const Text('Choose Your Language', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800), textAlign: TextAlign.center),
            const SizedBox(height: 6),
            const Text('Exactly five official interface languages. No login required.', textAlign: TextAlign.center),
            const SizedBox(height: 16),
            ...AppLanguage.supported.map((lang) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Card(
                    child: RadioListTile<String>(
                      value: lang.code,
                      groupValue: s.appLanguage,
                      activeColor: SalahColors.champagneGold,
                      title: Text(lang.nativeName, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                      subtitle: Text('${lang.englishName}${lang.isRtl ? ' (RTL)' : ''}'),
                      onChanged: (v) {
                        if (v != null) {
                          ref.read(settingsProvider.notifier).update((c) => c.copyWith(
                                appLanguage: v,
                                quranTranslationLang: v == 'ar' ? 'en' : v,
                                duaTranslationLang: v == 'ar' ? 'en' : v,
                              ));
                        }
                      },
                    ),
                  ),
                )),
          ],
        );
      case 1:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Select Your Location', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            const Text('Kolkata, West Bengal localities, major Indian & global cities supported offline.'),
            const SizedBox(height: 12),
            TextField(
              onChanged: (v) => setState(() => _cityFilter = v.trim().toLowerCase()),
              decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Search Kolkata, Howrah, Park Circus, Delhi...'),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: FutureBuilder<List<LocationEntry>>(
                future: ContentRepository.instance.getLocations(),
                builder: (ctx, snap) {
                  if (!snap.hasData) return const Center(child: CircularProgressIndicator());
                  final list = snap.data!
                      .where((loc) => _cityFilter.isEmpty ||
                          loc.name.toLowerCase().contains(_cityFilter) ||
                          loc.area.toLowerCase().contains(_cityFilter) ||
                          loc.state.toLowerCase().contains(_cityFilter) ||
                          loc.country.toLowerCase().contains(_cityFilter))
                      .toList();
                  return ListView.builder(
                    itemCount: list.length,
                    itemBuilder: (ctx, i) {
                      final loc = list[i];
                      final selected = loc.id == s.locationId;
                      return RadioListTile<String>(
                        value: loc.id,
                        groupValue: s.locationId,
                        activeColor: SalahColors.champagneGold,
                        selected: selected,
                        title: Text(loc.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Text('${loc.area}, ${loc.state} • ${loc.country}'),
                        onChanged: (_) => ref.read(settingsProvider.notifier).update((c) => c.copyWith(
                              locationId: loc.id,
                              cityName: loc.name,
                              stateName: loc.state,
                              countryName: loc.country,
                              latitude: loc.lat,
                              longitude: loc.lng,
                              utcOffsetHours: loc.offset,
                            )),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        );
      case 2:
        return ListView(
          children: [
            const Text('Calculation Method & Asr', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            const Text('Karachi & Hanafi are suggested for Kolkata/India — verify against your local masjid.'),
            const SizedBox(height: 14),
            ...CalculationProfile.profiles.map((p) => Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: RadioListTile<String>(
                    value: p.id,
                    groupValue: s.calculationMethod,
                    activeColor: SalahColors.champagneGold,
                    title: Text(p.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5)),
                    subtitle: Text(p.regionHint, style: const TextStyle(fontSize: 11.5)),
                    onChanged: (v) {
                      if (v != null) ref.read(settingsProvider.notifier).update((c) => c.copyWith(calculationMethod: v));
                    },
                  ),
                )),
            const SizedBox(height: 12),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'hanafi', label: Text('Hanafi Asr')),
                ButtonSegment(value: 'standard', label: Text('Shafi/Maliki/Hanbali')),
              ],
              selected: {s.asrSchool},
              onSelectionChanged: (v) => ref.read(settingsProvider.notifier).update((c) => c.copyWith(asrSchool: v.first)),
            ),
          ],
        );
      case 3:
        return ListView(
          children: [
            const Text('Your Local Masjid Mode', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            const Text('Salah Plus separates Waqt (prayer start), local Azan, and Jamaat. You can add your exact local masjid schedule inside "My Masjid" anytime.'),
            const SizedBox(height: 16),
            ...[('hybrid', 'Hybrid Mode (Recommended)', 'Calculated Waqt + your actual local masjid Azan & Jamaat.'), ('calculated', 'Calculated Prayer Times', 'Pure offline astronomical calculations.')].map((m) => Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: RadioListTile<String>(
                    value: m.$1,
                    groupValue: s.prayerMode,
                    activeColor: SalahColors.champagneGold,
                    title: Text(m.$2, style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: Text(m.$3),
                    onChanged: (v) {
                      if (v != null) ref.read(settingsProvider.notifier).update((c) => c.copyWith(prayerMode: v));
                    },
                  ),
                )),
          ],
        );
      case 4:
        return ListView(
          children: [
            const Text('Optional Greeting Name', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            const Text('No account or login is ever required. Everything stays privately on your device.'),
            const SizedBox(height: 16),
            TextField(
              controller: _nameCtrl,
              decoration: const InputDecoration(labelText: 'First name (optional)', hintText: 'e.g., Abdullah'),
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              value: s.showTransliteration,
              title: const Text('Show English Transliteration in Quran & Duas'),
              onChanged: (v) => ref.read(settingsProvider.notifier).update((c) => c.copyWith(showTransliteration: v)),
            ),
            SwitchListTile(
              value: s.showDynamicBackgrounds,
              title: const Text('Dynamic Prayer-Time Home Backgrounds'),
              onChanged: (v) => ref.read(settingsProvider.notifier).update((c) => c.copyWith(showDynamicBackgrounds: v)),
            ),
          ],
        );
      default:
        return ListView(
          children: [
            const Icon(Icons.verified_rounded, size: 60, color: SalahColors.champagneGold),
            const SizedBox(height: 14),
            const Text('Ready Offline!', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800), textAlign: TextAlign.center),
            const SizedBox(height: 10),
            const Text(
              'Already bundled inside Salah Plus:\n'
              '• Complete Holy Quran (114 Surahs / 6,236 Ayahs)\n'
              '• Arabic Uthmani + English, Hindi, Urdu, Bengali & Transliteration\n'
              '• All 99 Names of Allah (Asma ul Husna)\n'
              '• 40 Hadith Nawawi, 40 Hadith Qudsi & Starter Bukhari/Muslim\n'
              '• Verified Quranic Duas & Taskhir verses\n'
              '• Offline Astronomical Prayer Calculator & Qibla math',
              style: TextStyle(fontSize: 14, height: 1.65),
            ),
            const SizedBox(height: 14),
            const Text(
              '100% FREE FOREVER • NO ADS • NO SUBSCRIPTIONS • NO TRACKERS',
              textAlign: TextAlign.center,
              style: TextStyle(fontWeight: FontWeight.w800, color: SalahColors.champagneGold, fontSize: 12),
            ),
          ],
        );
    }
  }
}
