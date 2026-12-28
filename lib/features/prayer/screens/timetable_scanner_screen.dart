import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/services/settings_provider.dart';
import '../../../core/theme/salah_colors.dart';
import '../masjid_models.dart';
import '../prayer_providers.dart';
import '../timetable_validator.dart';

/// Mode B: Masjid Timetable Scanner & Validator
/// Accepts OCR-extracted text from printed notice boards, WhatsApp messages,
/// or PDF schedules, flags AM/PM confusion, missing entries, unusual gaps,
/// duplicates, and ordering errors, and requires explicit user review before saving.
class TimetableScannerScreen extends ConsumerStatefulWidget {
  const TimetableScannerScreen({super.key});

  @override
  ConsumerState<TimetableScannerScreen> createState() => _TimetableScannerScreenState();
}

class _TimetableScannerScreenState extends ConsumerState<TimetableScannerScreen> {
  final _nameCtrl = TextEditingController();
  final _ocrCtrl = TextEditingController();
  Map<String, MasjidPrayerEntry> _parsed = {};
  List<TimetableIssue> _issues = [];
  List<String> _uncertain = [];
  bool _reviewed = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _ocrCtrl.dispose();
    super.dispose();
  }

  void _analyze() {
    final res = TimetableValidator.parseAndValidateText(_ocrCtrl.text);
    setState(() {
      _parsed = res.entries;
      _issues = res.issues;
      _uncertain = res.uncertainPrayers;
      _reviewed = false;
    });
  }

  Future<void> _activate() async {
    if (_parsed.isEmpty || !_reviewed) return;
    final city = ref.read(settingsProvider).cityName;
    final id = 'scan_${DateTime.now().millisecondsSinceEpoch}';
    final m = MasjidSchedule(
      id: id,
      name: _nameCtrl.text.trim().isEmpty ? 'Imported Timetable ($city)' : _nameCtrl.text.trim(),
      address: 'Imported locally (private)',
      city: city,
      role: 'home',
      verified: false,
      sourceType: 'imported',
      updatedAt: DateTime.now(),
      daily: _parsed,
    );
    await ref.read(savedMasjidsProvider.notifier).save(m);
    await ref.read(settingsProvider.notifier).update(
          (c) => c.copyWith(selectedMasjidId: id, prayerMode: 'hybrid'),
        );
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Confirmed & saved ${m.name} privately on your device.')),
      );
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: const Text('Timetable Scanner & Validator'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Supports English, Bengali, Hindi, Arabic & Urdu labels', style: TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Text(
                    'Paste text copied from a WhatsApp mosque notice, PDF timetable, or device OCR scan (e.g. Google Lens). Camera/ML Kit auto-OCR plugin can be optionally enabled without bloating the core offline APK. Always review uncertain entries before activating.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _nameCtrl,
            decoration: const InputDecoration(labelText: 'Masjid Name', hintText: 'e.g., My Local Masjid'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _ocrCtrl,
            maxLines: 7,
            decoration: const InputDecoration(
              labelText: 'Paste / Type Notice Board Timetable Text',
              hintText: 'Example:\nFajr 05:15 05:30\nDhuhr 12:45 01:15\nAsr 04:00 04:15\nMaghrib 05:00 05:05\nIsha 07:30 07:45',
            ),
          ),
          const SizedBox(height: 10),
          ElevatedButton.icon(
            onPressed: _analyze,
            icon: const Icon(Icons.fact_check_outlined),
            label: const Text('Extract & Validate Timetable'),
          ),
          if (_issues.isNotEmpty) ...[
            const SizedBox(height: 16),
            const Text('Detected Checks & Warnings', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            ..._issues.map((i) => Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Card(
                    color: (i.severity == 'error' ? SalahColors.errorRose : SalahColors.warningAmber).withValues(alpha: 0.1),
                    child: ListTile(
                      dense: true,
                      leading: Icon(
                        i.severity == 'error' ? Icons.error_outline : Icons.warning_amber_rounded,
                        color: i.severity == 'error' ? SalahColors.errorRose : SalahColors.warningAmber,
                      ),
                      title: Text(i.message, style: const TextStyle(fontSize: 13)),
                    ),
                  ),
                )),
          ],
          if (_parsed.isNotEmpty) ...[
            const SizedBox(height: 16),
            const Text('Extracted Preview (Review Carefully)', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            Card(
              child: Column(
                children: _parsed.entries.map((e) {
                  final flag = _uncertain.contains(e.key);
                  return ListTile(
                    leading: Icon(flag ? Icons.help_outline : Icons.check_circle_outline,
                        color: flag ? SalahColors.warningAmber : SalahColors.successJade),
                    title: Text(e.key.toUpperCase(), style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: Text('Azan: ${e.value.azan ?? 'Not listed'}  •  Jamaat: ${e.value.jamaat ?? 'Not listed'}'),
                  );
                }).toList(),
              ),
            ),
            CheckboxListTile(
              value: _reviewed,
              onChanged: (v) => setState(() => _reviewed = v ?? false),
              title: const Text('I have reviewed AM/PM, dates & Jamaat timings against the original mosque notice.'),
              controlAffinity: ListTileControlAffinity.leading,
            ),
            ElevatedButton.icon(
              onPressed: _reviewed ? _activate : null,
              icon: const Icon(Icons.verified_outlined),
              label: const Text('Confirm & Save Privately'),
            ),
          ],
        ],
      ),
    );
  }
}
