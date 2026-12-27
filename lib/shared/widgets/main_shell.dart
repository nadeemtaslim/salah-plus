import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/l10n/app_l10n.dart';
import '../../../core/services/audio_controller.dart';
import '../../../core/services/settings_provider.dart';
import '../../../core/theme/salah_colors.dart';

/// Adaptive responsive navigation shell with a PERSISTENT MINI AUDIO PLAYER BAR
/// right above the bottom navigation bar (Play / Pause / Stop / Reciter info)!
class MainShell extends ConsumerWidget {
  final Widget child;
  final int currentIndex;

  const MainShell({super.key, required this.child, required this.currentIndex});

  static const _routes = ['/home', '/quran', '/salah', '/library', '/more'];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n(ref.watch(settingsProvider).appLanguage);
    final audio = ref.watch(audioControllerProvider);
    final audioCtrl = ref.read(audioControllerProvider.notifier);
    final isTablet = MediaQuery.sizeOf(context).width >= 720;

    final destinations = [
      (Icons.home_outlined, Icons.home_rounded, l.tr('nav_home')),
      (Icons.menu_book_outlined, Icons.menu_book_rounded, l.tr('nav_quran')),
      (Icons.mosque_outlined, Icons.mosque_rounded, l.tr('nav_salah')),
      (Icons.auto_stories_outlined, Icons.auto_stories_rounded, l.tr('nav_library')),
      (Icons.grid_view_outlined, Icons.grid_view_rounded, l.tr('nav_more')),
    ];

    Widget miniPlayer() {
      if (!audio.isVisible) return const SizedBox.shrink();
      return InkWell(
        onTap: () => context.push('/quran-audio'),
        child: Container(
          margin: const EdgeInsets.fromLTRB(10, 0, 10, 6),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: SalahColors.deepEmerald,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: SalahColors.champagneGold.withValues(alpha: 0.6)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.2),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              audio.isLoading
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: SalahColors.champagneGold,
                      ),
                    )
                  : Icon(
                      audio.status == 'error'
                          ? Icons.error_outline
                          : Icons.graphic_eq_rounded,
                      color: audio.status == 'error'
                          ? Colors.redAccent
                          : SalahColors.champagneGold,
                      size: 22,
                    ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      audio.title.isEmpty ? 'Quran Audio' : audio.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 12.5,
                      ),
                    ),
                    Text(
                      audio.error.isNotEmpty
                          ? audio.error
                          : (audio.subtitle.isEmpty
                              ? audio.status.toUpperCase()
                              : audio.subtitle),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: audio.error.isNotEmpty
                            ? Colors.orangeAccent
                            : SalahColors.softGold,
                        fontSize: 10.5,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                color: SalahColors.champagneGold,
                icon: Icon(audio.isPlaying
                    ? Icons.pause_circle_filled_rounded
                    : Icons.play_circle_filled_rounded),
                onPressed: audioCtrl.togglePlayPause,
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                color: Colors.white70,
                icon: const Icon(Icons.stop_circle_outlined),
                onPressed: audioCtrl.stop,
              ),
            ],
          ),
        ),
      );
    }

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
            Expanded(
              child: Column(
                children: [
                  Expanded(child: child),
                  miniPlayer(),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      body: Column(
        children: [
          Expanded(child: child),
          miniPlayer(),
        ],
      ),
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
