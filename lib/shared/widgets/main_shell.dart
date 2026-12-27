import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/l10n/app_l10n.dart';
import '../../../core/services/settings_provider.dart';
import '../../../core/theme/salah_colors.dart';

/// Adaptive responsive navigation shell:
/// - Phones (<720dp): Bottom Navigation Bar (5 tabs: Home, Quran, Salah, Library, More)
/// - Tablets (>=720dp): Luxury side NavigationRail
class MainShell extends ConsumerWidget {
  final Widget child;
  final int currentIndex;

  const MainShell({super.key, required this.child, required this.currentIndex});

  static const _routes = ['/home', '/quran', '/salah', '/library', '/more'];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n(ref.watch(settingsProvider).appLanguage);
    final isTablet = MediaQuery.sizeOf(context).width >= 720;

    final destinations = [
      (Icons.home_outlined, Icons.home_rounded, l.tr('nav_home')),
      (Icons.menu_book_outlined, Icons.menu_book_rounded, l.tr('nav_quran')),
      (Icons.mosque_outlined, Icons.mosque_rounded, l.tr('nav_salah')),
      (Icons.auto_stories_outlined, Icons.auto_stories_rounded, l.tr('nav_library')),
      (Icons.grid_view_outlined, Icons.grid_view_rounded, l.tr('nav_more')),
    ];

    if (isTablet) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: currentIndex,
              labelType: NavigationRailLabelType.all,
              backgroundColor: Theme.of(context).colorScheme.surface,
              indicatorColor: SalahColors.champagneGold.withValues(alpha: 0.2),
              leading: Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.asset('assets/images/app_icon.png', width: 42, height: 42),
                ),
              ),
              onDestinationSelected: (i) => context.go(_routes[i]),
              destinations: destinations
                  .map((d) => NavigationRailDestination(
                        icon: Icon(d.$1),
                        selectedIcon: Icon(d.$2, color: SalahColors.champagneGold),
                        label: Text(d.$3),
                      ))
                  .toList(),
            ),
            const VerticalDivider(width: 1),
            Expanded(child: child),
          ],
        ),
      );
    }

    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: currentIndex,
        onDestinationSelected: (i) => context.go(_routes[i]),
        destinations: destinations
            .map((d) => NavigationDestination(
                  icon: Icon(d.$1),
                  selectedIcon: Icon(d.$2),
                  label: d.$3,
                ))
            .toList(),
      ),
    );
  }
}
