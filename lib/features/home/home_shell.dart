import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../auth/privacy_settings_provider.dart';

class HomeShell extends ConsumerWidget {
  final StatefulNavigationShell navigationShell;

  const HomeShell({super.key, required this.navigationShell});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsAsync = ref.watch(privacySettingsProvider);

    // Default to showing marketplace if settings are loading
    final marketplaceEnabled = settingsAsync.maybeWhen(
      data: (settings) => settings.marketplaceEnabled,
      orElse: () => true,
    );

    // Build destinations list based on settings
    final destinations = <NavigationDestination>[
      const NavigationDestination(
        icon: Icon(Icons.account_balance_wallet_outlined),
        selectedIcon: Icon(Icons.account_balance_wallet),
        label: 'Banking',
      ),
      if (marketplaceEnabled)
        const NavigationDestination(
          icon: Icon(Icons.storefront_outlined),
          selectedIcon: Icon(Icons.storefront),
          label: 'Marketplace',
        ),
      const NavigationDestination(
        icon: Icon(Icons.person_outline),
        selectedIcon: Icon(Icons.person),
        label: 'Profile',
      ),
    ];

    // Map the current navigation index based on marketplace visibility
    int currentIndex = navigationShell.currentIndex;
    if (!marketplaceEnabled && currentIndex > 0) {
      // If marketplace is hidden and we're on profile (was index 2, now 1)
      currentIndex = currentIndex == 2 ? 1 : currentIndex;
    }
    // Clamp to valid range
    currentIndex = currentIndex.clamp(0, destinations.length - 1);

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: currentIndex,
        onDestinationSelected: (index) {
          // Map index back to branch index based on marketplace visibility
          int branchIndex = index;
          if (!marketplaceEnabled && index >= 1) {
            // If marketplace hidden, selecting profile (index 1) goes to branch 2
            branchIndex = index + 1;
          }
          navigationShell.goBranch(
            branchIndex,
            initialLocation: branchIndex == navigationShell.currentIndex,
          );
        },
        destinations: destinations,
      ),
    );
  }
}
