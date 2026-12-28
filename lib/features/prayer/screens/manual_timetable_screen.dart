import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/services/settings_provider.dart';
import '../../../core/theme/salah_colors.dart';
import '../masjid_models.dart';
import '../prayer_providers.dart';
import '../timetable_validator.dart';

class ManualTimetableScreen extends ConsumerStatefulWidget {
  const ManualTimetableScreen({super.key});

  @override
  ConsumerState<ManualTimetableScreen> createState() => _ManualTimetableScreenState();
}

class _ManualTimetableScreenState extends ConsumerState<ManualTimetableScreen> {
  final _nameCtrl = TextEditingController();
  final _addrCtrl = TextEditingController();
  final _jummahKhutbah = TextEditingController();
  final _jummahJamaat = TextEditingController();
  final _eidFitr = TextEditingController();
  final _eidAdha = TextEditingController();
  final _notesCtrl = TextEditingController();
  String _role = 'home';
  DateTime? _validUntil;

  final Map<String, TextEditingController> _azan = {};
  final Map<String, TextEditingController> _jamaat = {};

  static const _keys = ['fajr', 'dhuhr', 'asr', 'maghrib', 'isha'];

  @override
  void initState() {
    super.initState();
    for (final k in _keys) {
      _azan[k] = TextEditingController();
      _jamaat[k] = TextEditingController();
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _addrCtrl.dispose();
    _jummahKhutbah.dispose();
    _jummahJamaat.dispose();
    _eidFitr.dispose();
    _eidAdha.dispose();
    _notesCtrl.dispose();
    for (final c in _azan.values) c.dispose();
    for (final c in _jamaat.values) c.dispose();
    super.dispose();
  }

  Future<void> _pickTime(TextEditingController ctrl) async {
    final res = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 13, minute: 15),
    );
    if (res != null) {
      ctrl.text = '${res.hour.toString().padLeft(2, '0')}:${res.minute.toString().padLeft(2, '0')}';
      setState(() {});
    }
  }

  Future<void> _save() async {
    if (_nameCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter your masjid name.')),
      );
      return;
    }
    final daily = <String, MasjidPrayerEntry>{};
    for (final k in _keys) {
      daily[k] = MasjidPrayerEntry(
        azan: _azan[k]!.text.trim().isEmpty ? null : _azan[k]!.text.trim(),
        jamaat: _jamaat[k]!.text.trim().isEmpty ? null : _jamaat[k]!.text.trim(),
      );
    }
    final issues = TimetableValidator.validateMap(daily, validUntil: _validUntil);
    final errors = issues.where((i) => i.severity == 'error').toList();
    if (errors.isNotEmpty) {
      await showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Please Check Timetable'),
          content: Text(errors.map((e) => '• ${e.message}').join('\n')),
          actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Fix'))],
        ),
      );
      return;
    }

    final city = ref.read(settingsProvider).cityName;
    final id = 'masjid_${DateTime.now().millisecondsSinceEpoch}';
    final m = MasjidSchedule(
      id: id,
      name: _nameCtrl.text.trim(),
      address: _addrCtrl.text.trim().isEmpty ? city : _addrCtrl.text.trim(),
      city: city,
      role: _role,
      verified: false,
      sourceType: 'recurring',
      validFrom: DateTime.now(),
      validUntil: _validUntil,
      updatedAt: DateTime.now(),
      daily: daily,
      jummahSessions: (_jummahJamaat.text.trim().isNotEmpty || _jummahKhutbah.text.trim().isNotEmpty)
          ? [JummahSession(label: '1st Jummah', khutbah: _jummahKhutbah.text.trim(), jamaat: _jummahJamaat.text.trim())]
          : const [],
      eidFitrTime: _eidFitr.text.trim().isEmpty ? null : _eidFitr.text.trim(),
      eidAdhaTime: _eidAdha.text.trim().isEmpty ? null : _eidAdha.text.trim(),
      notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
    );

    await ref.read(savedMasjidsProvider.notifier).save(m);
    await ref.read(settingsProvider.notifier).update(
          (c) => c.copyWith(selectedMasjidId: id, prayerMode: 'hybrid'),
        );
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Saved & activated ${m.name} (Hybrid Mode).')),
      );
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: const Text('Manual Masjid Timetable'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _nameCtrl,
            decoration: const InputDecoration(labelText: 'Masjid Name *', hintText: 'e.g., Your neighbourhood masjid'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _addrCtrl,
            decoration: const InputDecoration(labelText: 'Address / Locality', hintText: 'e.g., Park Circus, Kolkata'),
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            value: _role,
            decoration: const InputDecoration(labelText: 'Masjid Role'),
            items: const [
              DropdownMenuItem(value: 'home', child: Text('Home Masjid')),
              DropdownMenuItem(value: 'office', child: Text('Office Masjid')),
              DropdownMenuItem(value: 'travel', child: Text('Travel Masjid')),
            ],
            onChanged: (v) => setState(() => _role = v ?? 'home'),
          ),
          const SizedBox(height: 16),
          const Text('Daily Azan & Jamaat (24h HH:mm)', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
          const SizedBox(height: 8),
          ..._keys.map((k) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    SizedBox(width: 72, child: Text(k.toUpperCase(), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12))),
                    Expanded(
                      child: TextField(
                        controller: _azan[k],
                        readOnly: true,
                        onTap: () => _pickTime(_azan[k]!),
                        decoration: const InputDecoration(labelText: 'Azan', hintText: '--:--'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _jamaat[k],
                        readOnly: true,
                        onTap: () => _pickTime(_jamaat[k]!),
                        decoration: const InputDecoration(labelText: 'Jamaat', hintText: '--:--'),
                      ),
                    ),
                  ],
                ),
              )),
          const SizedBox(height: 12),
          const Text('Jummah & Eid Timings (Optional)', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: TextField(controller: _jummahKhutbah, readOnly: true, onTap: () => _pickTime(_jummahKhutbah), decoration: const InputDecoration(labelText: 'Khutbah'))),
              const SizedBox(width: 8),
              Expanded(child: TextField(controller: _jummahJamaat, readOnly: true, onTap: () => _pickTime(_jummahJamaat), decoration: const InputDecoration(labelText: 'Jummah Jamaat'))),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: TextField(controller: _eidFitr, readOnly: true, onTap: () => _pickTime(_eidFitr), decoration: const InputDecoration(labelText: 'Eid-ul-Fitr'))),
              const SizedBox(width: 8),
              Expanded(child: TextField(controller: _eidAdha, readOnly: true, onTap: () => _pickTime(_eidAdha), decoration: const InputDecoration(labelText: 'Eid-ul-Adha'))),
            ],
          ),
          const SizedBox(height: 12),
          ListTile(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: BorderSide(color: Theme.of(context).dividerColor)),
            title: Text(_validUntil == null ? 'Validity End Date (Optional)' : 'Valid until: ${_validUntil!.day}/${_validUntil!.month}/${_validUntil!.year}'),
            subtitle: const Text('You will be alerted when this timetable expires.'),
            trailing: const Icon(Icons.calendar_today_outlined, color: SalahColors.champagneGold),
            onTap: () async {
              final d = await showDatePicker(
                context: context,
                firstDate: DateTime.now(),
                lastDate: DateTime.now().add(const Duration(days: 730)),
                initialDate: DateTime.now().add(const Duration(days: 30)),
              );
              if (d != null) setState(() => _validUntil = d);
            },
          ),
          const SizedBox(height: 10),
          TextField(controller: _notesCtrl, maxLines: 2, decoration: const InputDecoration(labelText: 'Notes (Optional)')),
          const SizedBox(height: 18),
          ElevatedButton.icon(
            onPressed: _save,
            icon: const Icon(Icons.save_outlined),
            label: const Text('Validate & Save Masjid Timetable'),
          ),
        ],
      ),
    );
  }
}
