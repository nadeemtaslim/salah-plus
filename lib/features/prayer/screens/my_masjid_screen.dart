import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import '../../../core/services/settings_provider.dart';
import '../../../core/theme/salah_colors.dart';
import '../../../shared/widgets/luxury_components.dart';
import '../prayer_providers.dart';

class MyMasjidScreen extends ConsumerWidget {
  const MyMasjidScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final masjids = ref.watch(savedMasjidsProvider);
    final selectedId = ref.watch(settingsProvider).selectedMasjidId;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Masjid'),
        actions: [
          IconButton(
            tooltip: 'Scan Timetable',
            icon: const Icon(Icons.document_scanner_outlined),
            onPressed: () => context.push('/timetable-scanner'),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: SalahColors.royalEmerald,
        foregroundColor: Colors.white,
        onPressed: () => context.push('/manual-timetable'),
        icon: const Icon(Icons.add),
        label: const Text('Add Masjid Schedule'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.verified_user_outlined, color: SalahColors.champagneGold),
                      SizedBox(width: 8),
                      Expanded(child: Text('Zero Fabricated Mosque Schedules', style: TextStyle(fontWeight: FontWeight.w700))),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Salah Plus never invents Jamaat times for mosques in Kolkata or elsewhere. Add your local masjid timetable manually, scan a notice board / WhatsApp timetable, or sync a verified masjid published via the Mosque Admin Portal.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          SectionHeader(title: 'Saved Masjids (${masjids.length})'),
          const SizedBox(height: 8),
          if (masjids.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    const Icon(Icons.mosque_outlined, size: 48, color: SalahColors.champagneGold),
                    const SizedBox(height: 10),
                    const Text('No local masjid added yet', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                    const SizedBox(height: 6),
                    Text(
                      'Tap "Add Masjid Schedule" to enter exact Azan, Jamaat, Jummah, and Ramadan timings, or scan a printed notice board.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 8,
                      children: [
                        ElevatedButton.icon(
                          onPressed: () => context.push('/manual-timetable'),
                          icon: const Icon(Icons.edit_calendar_outlined, size: 18),
                          label: const Text('Manual Entry'),
                        ),
                        OutlinedButton.icon(
                          onPressed: () => context.push('/timetable-scanner'),
                          icon: const Icon(Icons.document_scanner_outlined, size: 18),
                          label: const Text('Scan Timetable'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            )
          else
            ...masjids.map((m) {
              final active = m.id == selectedId;
              final expired = m.isExpiredAt(DateTime.now());
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                    side: BorderSide(
                      color: active ? SalahColors.champagneGold : Theme.of(context).dividerColor,
                      width: active ? 2 : 1,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(m.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                            ),
                            SourceBadge(
                              label: expired
                                  ? 'EXPIRED'
                                  : (m.verified ? 'VERIFIED' : m.role.toUpperCase()),
                              warning: expired,
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text('${m.address}, ${m.city}', style: Theme.of(context).textTheme.bodySmall),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 12,
                          runSpacing: 4,
                          children: m.daily.entries.map((e) {
                            return Text(
                              '${e.key.toUpperCase()}: J ${e.value.jamaat ?? '—'}',
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            ElevatedButton(
                              onPressed: () {
                                ref.read(settingsProvider.notifier).update(
                                      (c) => c.copyWith(selectedMasjidId: m.id, prayerMode: 'hybrid'),
                                    );
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('Following ${m.name} (Hybrid Mode: Calc Waqt + Masjid Jamaat).')),
                                );
                              },
                              child: Text(active ? 'Active' : 'Use Masjid'),
                            ),
                            const SizedBox(width: 8),
                            IconButton(
                              tooltip: 'Share Timetable',
                              icon: const Icon(Icons.share_outlined),
                              onPressed: () {
                                final text = '${m.name} (${m.city})\n' +
                                    m.daily.entries
                                        .map((e) => '${e.key.toUpperCase()} — Azan: ${e.value.azan ?? '—'}, Jamaat: ${e.value.jamaat ?? '—'}')
                                        .join('\n');
                                Share.share(text);
                              },
                            ),
                            const Spacer(),
                            IconButton(
                              tooltip: 'Delete',
                              icon: const Icon(Icons.delete_outline, color: SalahColors.errorRose),
                              onPressed: () async {
                                await ref.read(savedMasjidsProvider.notifier).remove(m.id);
                                if (active) {
                                  await ref.read(settingsProvider.notifier).update(
                                        (c) => c.copyWith(clearMasjidId: true, prayerMode: 'calculated'),
                                      );
                                }
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => context.push('/nearby'),
            icon: const Icon(Icons.map_outlined),
            label: const Text('Find Nearby Mosques & Halal Services'),
          ),
        ],
      ),
    );
  }
}
