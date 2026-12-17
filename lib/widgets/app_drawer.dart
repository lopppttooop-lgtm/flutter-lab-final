import 'package:flutter/material.dart';

import '../state/build_state.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({
    super.key,
    required this.buildState,
    required this.onCreateComponent,
    required this.onReloadComponents,
  });

  final BuildState buildState;
  final VoidCallback onCreateComponent;
  final VoidCallback onReloadComponents;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Drawer(
      key: const Key('app_drawer'),
      child: SafeArea(
        top: false,
        child: ListenableBuilder(
          listenable: buildState,
          builder: (BuildContext context, Widget? child) {
            return ListView(
              padding: EdgeInsets.zero,
              children: <Widget>[
                DrawerHeader(
                  decoration: BoxDecoration(color: colorScheme.primary),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: <Widget>[
                      CircleAvatar(
                        radius: 22.0,
                        backgroundColor: colorScheme.primaryContainer,
                        child: Icon(
                          Icons.computer_rounded,
                          size: 24.0,
                          color: colorScheme.onPrimaryContainer,
                        ),
                      ),
                      const SizedBox(height: 8.0),
                      Text(
                        'PC Build Tracker',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.titleLarge?.copyWith(
                          color: colorScheme.onPrimary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 2.0),
                      Text(
                        'Parts tracked: ${buildState.totalCount}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.onPrimary.withValues(alpha: 0.85),
                        ),
                      ),
                    ],
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.memory_rounded),
                  title: const Text('All Components'),
                  selected: true,
                  selectedTileColor:
                      colorScheme.secondaryContainer.withValues(alpha: 0.5),
                  onTap: () => Navigator.of(context).pop(),
                ),
                ListTile(
                  key: const Key('drawer_add_part'),
                  leading: const Icon(Icons.add_circle_outline),
                  title: const Text('Add New Component'),
                  onTap: () {
                    Navigator.of(context).pop();
                    onCreateComponent();
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.refresh_rounded),
                  title: const Text('Reload from API'),
                  onTap: () {
                    Navigator.of(context).pop();
                    onReloadComponents();
                  },
                ),
                Divider(color: colorScheme.outlineVariant),
                SwitchListTile(
                  key: const Key('drawer_sort_switch'),
                  secondary: const Icon(Icons.sort_by_alpha_rounded),
                  title: const Text('Sort A–Z'),
                  subtitle: const Text('Persisted locally'),
                  value: buildState.sortAlphabetically,
                  onChanged: (_) => buildState.toggleSortOrder(),
                ),
                ListTile(
                  key: const Key('drawer_theme_tile'),
                  leading: Icon(
                    isDark
                        ? Icons.light_mode_outlined
                        : Icons.dark_mode_outlined,
                  ),
                  title: Text(
                    isDark ? 'Switch to Light Mode' : 'Switch to Dark Mode',
                  ),
                  subtitle: const Text('Persisted locally'),
                  onTap: () {
                    Navigator.of(context).pop();
                    buildState.toggleTheme(isDark);
                  },
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}