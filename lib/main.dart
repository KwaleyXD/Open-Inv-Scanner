import 'dart:async';

import 'package:dynamic_color/dynamic_color.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/theme/app_theme.dart';
import 'core/theme/theme_mode_provider.dart';

void main() {
  runApp(const ProviderScope(child: InventoryScannerApp()));
}

class InventoryScannerApp extends ConsumerStatefulWidget {
  const InventoryScannerApp({super.key});

  @override
  ConsumerState<InventoryScannerApp> createState() =>
      _InventoryScannerAppState();
}

class _InventoryScannerAppState extends ConsumerState<InventoryScannerApp>
    with WidgetsBindingObserver {
  final _dynamicColorKey = GlobalKey<DynamicColorBuilderState>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final builder = _dynamicColorKey.currentState;
    if (state == AppLifecycleState.resumed && builder != null) {
      unawaited(builder.initPlatformState());
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeModeProvider);
    return DynamicColorBuilder(
      key: _dynamicColorKey,
      builder: (lightDynamic, darkDynamic) => MaterialApp(
        title: 'Inventory Scanner',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(colorScheme: lightDynamic),
        darkTheme: AppTheme.dark(colorScheme: darkDynamic),
        themeMode: themeMode,
        home: const Scaffold(body: Center(child: Text('Inventory Scanner'))),
      ),
    );
  }
}
