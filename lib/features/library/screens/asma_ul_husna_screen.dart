import 'package:flutter/material.dart';
import '../../../core/services/content_repository.dart';
import '../../../core/services/share_helper.dart';
import '../../../core/theme/salah_colors.dart';
import '../../../shared/widgets/luxury_components.dart';

class AsmaUlHusnaScreen extends StatefulWidget {
  const AsmaUlHusnaScreen({super.key});

  @override
  State<AsmaUlHusnaScreen> createState() => _AsmaUlHusnaScreenState();
}

class _AsmaUlHusnaScreenState extends State<AsmaUlHusnaScreen> {
  String _query = '';
  bool _flashcardMode = false;
  int _idx = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('99 Names of Allah'),
        actions: [
          IconButton(
            tooltip: _flashcardMode ? 'List view' : 'Flashcards',
            icon: Icon(_flashcardMode ? Icons.view_list_outlined : Icons.style_outlined),
            onPressed: () => setState(() => _flashcardMode = !_flashcardMode),
          ),
        ],
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: ContentRepository.instance.getAsmaUlHusna(),
        builder: (context, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final all = snap.data!;
          if (_flashcardMode) {
            final item = all[_idx % all.length];
            final meaning = (item['en'] as Map?)?['meaning'] ?? '';
            return Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(32),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(28),
                      gradient: const LinearGradient(colors: [SalahColors.deepEmerald, SalahColors.royalEmerald]),
                      border: Border.all(color: SalahColors.champagneGold, width: 1.5),
                    ),
                    child: Column(
                      children: [
                        Text('#${item['number']} of 99', style: const TextStyle(color: SalahColors.softGold, fontWeight: FontWeight.w600)),
                        const SizedBox(height: 20),
                        ArabicText(item['name'].toString(), size: 48, color: SalahColors.champagneGold, textAlign: TextAlign.center),
                        const SizedBox(height: 12),
                        Text(item['transliteration'].toString(), style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 8),
                        Text(meaning.toString(), style: const TextStyle(color: SalahColors.ivoryWhite, fontSize: 16), textAlign: TextAlign.center),
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: SalahColors.softGold,
                            side: const BorderSide(color: SalahColors.champagneGold),
                          ),
                          onPressed: () => ShareHelper.shareText(
                            title: 'Asma ul Husna #${item['number']} — ${item['transliteration']}',
                            arabic: item['name'].toString(),
                            body: meaning.toString(),
                          ),
                          icon: const Icon(Icons.share_outlined, size: 18),
                          label: const Text('Share Name'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      OutlinedButton.icon(
                        onPressed: () => setState(() => _idx = (_idx - 1 + all.length) % all.length),
                        icon: const Icon(Icons.arrow_back),
                        label: const Text('Prev'),
                      ),
                      ElevatedButton.icon(
                        onPressed: () => setState(() => _idx = (_idx + 1) % all.length),
                        icon: const Icon(Icons.arrow_forward),
                        label: const Text('Next'),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }

          final filtered = _query.isEmpty
              ? all
              : all.where((e) {
                  final m = ((e['en'] as Map?)?['meaning'] ?? '').toString().toLowerCase();
                  return e['transliteration'].toString().toLowerCase().contains(_query) ||
                      m.contains(_query) ||
                      e['name'].toString().contains(_query) ||
                      e['number'].toString() == _query;
                }).toList();

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 6),
                child: TextField(
                  onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
                  decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Search 99 Names...'),
                ),
              ),
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 1.05,
                  ),
                  itemCount: filtered.length,
                  itemBuilder: (ctx, i) {
                    final item = filtered[i];
                    final meaning = ((item['en'] as Map?)?['meaning'] ?? '').toString();
                    return InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () => ShareHelper.shareText(
                        title: 'Asma ul Husna #${item['number']} — ${item['transliteration']}',
                        arabic: item['name'].toString(),
                        body: meaning,
                      ),
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text('${item['number']}', style: const TextStyle(fontSize: 11, color: SalahColors.champagneGold, fontWeight: FontWeight.w700)),
                              const SizedBox(height: 2),
                              ArabicText(item['name'].toString(), size: 28, textAlign: TextAlign.center),
                              const SizedBox(height: 4),
                              Text(item['transliteration'].toString(), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13), maxLines: 1, overflow: TextOverflow.ellipsis),
                              Text(meaning, style: Theme.of(context).textTheme.bodySmall, maxLines: 2, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
