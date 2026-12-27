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
        builder: (context, child) {
          if (child == null) return const SizedBox.shrink();
          return LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth <= 450) {
                return child;
              }
              return ColoredBox(
                color: const Color(0xFFE8EEF5),
                child: Center(
                  child: Container(
                    width: 450,
                    height: constraints.maxHeight,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF00236F).withValues(alpha: 0.14),
                          blurRadius: 32,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: ClipRect(child: child),
                  ),
                ),
              );
            },
          );
        },
        home: const SplashScreen(),
      ),
    );
  }
}
