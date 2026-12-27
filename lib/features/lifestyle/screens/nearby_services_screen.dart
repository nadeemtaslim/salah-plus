import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/services/settings_provider.dart';
import '../../../core/theme/salah_colors.dart';

class NearbyServicesScreen extends ConsumerWidget {
  const NearbyServicesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsProvider);
    final categories = [
      ('Mosques & Masjids', 'mosque', Icons.mosque_outlined),
      ('Halal Restaurants', 'halal restaurant', Icons.restaurant_outlined),
      ('Halal Grocery & Meat', 'halal grocery', Icons.storefront_outlined),
      ('Islamic Bookstores', 'islamic bookstore', Icons.menu_book_outlined),
      ('Madrasas & Schools', 'madrasa islamic school', Icons.school_outlined),
      ('Muslim Cemeteries (Qabristan)', 'muslim cemetery', Icons.park_outlined),
    ];

    return Scaffold(
      appBar: AppBar(title: Text('Nearby • ${s.cityName}')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: SalahColors.champagneGold.withValues(alpha: 0.14),
            child: const Padding(
              padding: EdgeInsets.all(12),
              child: Text(
                'Community listings shown via OpenStreetMap / Google Maps near your selected city. Please verify halal certification directly with each establishment.',
                style: TextStyle(fontSize: 12.5),
              ),
            ),
          ),
          const SizedBox(height: 12),
          ...categories.map((c) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Card(
                  child: ListTile(
                    leading: Icon(c.$3, color: SalahColors.champagneGold),
                    title: Text(c.$1, style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: Text('Search near ${s.cityName} (${s.latitude.toStringAsFixed(3)}, ${s.longitude.toStringAsFixed(3)})'),
                    trailing: const Icon(Icons.open_in_new, size: 18),
                    onTap: () async {
                      final q = Uri.encodeComponent('${c.$2} near ${s.cityName}, ${s.countryName}');
                      await launchUrl(
                        Uri.parse('https://www.google.com/maps/search/?api=1&query=$q'),
                        mode: LaunchMode.externalApplication,
                      );
                    },
                  ),
                ),
              )),
        ],
      ),
    );
  }
}
