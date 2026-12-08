import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:renewly/l10n/gen/app_localizations.dart';

/// The tabs at the bottom of the app: Home, Subscriptions and Vault. Settings joins when
/// that screen exists. Each tab keeps its own place while another is shown.
class AppShell extends StatelessWidget {
  const new({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        // Tapping the open tab again returns it to its first screen.
        onDestinationSelected: (index) =>
            navigationShell.goBranch(index, initialLocation: index == navigationShell.currentIndex),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home),
            label: l10n.navHome,
          ),
          NavigationDestination(icon: const Icon(Icons.autorenew), label: l10n.navSubscriptions),
          NavigationDestination(
            icon: const Icon(Icons.folder_outlined),
            selectedIcon: const Icon(Icons.folder),
            label: l10n.navVault,
          ),
        ],
      ),
    );
  }
}
