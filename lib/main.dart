import 'package:flutter/material.dart';

import 'screens/components_list_screen.dart';
import 'services/component_repository.dart';
import 'services/settings_service.dart';
import 'state/build_state.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final BuildState buildState = BuildState(
    repository: ComponentRepository(),
    settingsService: SettingsService(),
  );
  await buildState.loadSavedSettings();

  runApp(PcBuildTrackerApp(buildState: buildState));
}

class PcBuildTrackerApp extends StatelessWidget {
  const PcBuildTrackerApp({super.key, required this.buildState});

  final BuildState buildState;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: buildState,
      builder: (BuildContext context, Widget? child) {
        return MaterialApp(
          title: 'PC Build Tracker - Lab Final',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: buildState.themeMode,
          home: ComponentsListScreen(buildState: buildState),
        );
      },
    );
  }
}