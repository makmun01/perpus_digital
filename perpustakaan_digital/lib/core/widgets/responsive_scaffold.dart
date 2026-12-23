import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../services/app_state_provider.dart';

class ResponsiveLayout extends StatelessWidget {
  final Widget mobile;
  final Widget? tablet;
  final Widget? desktop;

  const ResponsiveLayout({
    super.key,
    required this.mobile,
    this.tablet,
    this.desktop,
  });

  static bool isMobile(BuildContext context) =>
      MediaQuery.of(context).size.width < 768;

  static bool isTablet(BuildContext context) =>
      MediaQuery.of(context).size.width >= 768 &&
      MediaQuery.of(context).size.width < 1100;

  static bool isDesktop(BuildContext context) =>
      MediaQuery.of(context).size.width >= 1100;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 1100 && desktop != null) {
          return desktop!;
        } else if (constraints.maxWidth >= 768 && tablet != null) {
          return tablet!;
        } else {
          return mobile;
        }
      },
    );
  }
}

// Global Demo Switcher Floating Pill: Allows reviewing both Member and Admin sides instantly!
class RoleSwitcherPill extends StatelessWidget {
  final AppStateProvider appState;

  const RoleSwitcherPill({
    super.key,
    required this.appState,
  });

  @override
  Widget build(BuildContext context) {
    final isAdmin = appState.isAdminMode;

    return Container(
      margin: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isAdmin ? AppColors.primaryNavy : AppColors.surface,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: isAdmin ? AppColors.accentLightBlue : AppColors.primary,
          width: 1.5,
        ),
        boxShadow: AppColors.elevatedShadow,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(30),
          onTap: () {
            appState.switchRole();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  appState.isAdminMode
                      ? 'Beralih ke Aplikasi Admin (${appState.currentUser.name})'
                      : 'Beralih ke Aplikasi Anggota (${appState.currentUser.name})',
                ),
                backgroundColor: appState.isAdminMode ? AppColors.primary : AppColors.accentSky,
                duration: const Duration(seconds: 2),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isAdmin ? Icons.admin_panel_settings : Icons.person_rounded,
                  size: 18,
                  color: isAdmin ? AppColors.accentLightBlue : AppColors.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  isAdmin ? 'Mode: Admin Web' : 'Mode: Anggota',
                  style: AppTypography.labelSmall.copyWith(
                    color: isAdmin ? Colors.white : AppColors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: 6),
                Icon(
                  Icons.swap_horiz_rounded,
                  size: 16,
                  color: isAdmin ? AppColors.accentLightBlue : AppColors.primary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
