import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'core/services/app_state_provider.dart';
import 'features/member/presentation/splash_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const PerpustakaanDigitalApp());
}

class PerpustakaanDigitalApp extends StatefulWidget {
  final bool autoSync;

  const PerpustakaanDigitalApp({super.key, this.autoSync = true});

  @override
  State<PerpustakaanDigitalApp> createState() => _PerpustakaanDigitalAppState();
}

class _PerpustakaanDigitalAppState extends State<PerpustakaanDigitalApp> {
  late final AppStateProvider _appState;

  @override
  void initState() {
    super.initState();
    _appState = AppStateProvider(autoSync: widget.autoSync);
  }

  @override
  void dispose() {
    _appState.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppStateScope(
      notifier: _appState,
      child: MaterialApp(
        title: 'Perpustakaan Digital',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const SplashScreen(),
      ),
    );
  }
}
