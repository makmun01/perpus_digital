import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/services/app_state_provider.dart';
import 'admin_main_layout.dart';

class AdminLoginScreen extends StatefulWidget {
  final AppStateProvider appState;

  const AdminLoginScreen({super.key, required this.appState});

  @override
  State<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends State<AdminLoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController(text: 'admin.library@perpustakaan.id');
  final _passwordController = TextEditingController(text: 'AdminSecurePass2026!');
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleAdminLogin() {
    if (_formKey.currentState?.validate() ?? false) {
      setState(() => _isLoading = true);
      Future.delayed(const Duration(milliseconds: 600), () {
        if (mounted) {
          setState(() => _isLoading = false);
          widget.appState.loginAdmin(email: _emailController.text.trim());
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => AdminMainLayout(appState: widget.appState),
            ),
          );
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryNavy,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Container(
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.3),
                      blurRadius: 30,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Badge Portal
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.accentLight,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.shield_rounded, size: 14, color: AppColors.accentSky),
                              const SizedBox(width: 6),
                              Text(
                                'PORTAL RESMI PETUGAS & ADMIN',
                                style: AppTypography.labelSmall.copyWith(
                                  color: AppColors.accentSky,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Masuk Dashboard',
                        style: AppTypography.headlineMedium.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Autentikasi pengelola untuk akses data koleksi, sirkulasi pinjaman, dan verifikasi keuangan.',
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Email input
                      CustomTextField(
                        label: 'Email Petugas / NIP',
                        hintText: 'admin.library@perpustakaan.id',
                        controller: _emailController,
                        prefixIcon: Icons.badge_outlined,
                        validator: (val) => val == null || val.isEmpty ? 'Email wajib diisi' : null,
                      ),
                      const SizedBox(height: 16),

                      // Password input
                      CustomTextField(
                        label: 'Kata Sandi Administrator',
                        hintText: '••••••••••••',
                        controller: _passwordController,
                        prefixIcon: Icons.lock_outline_rounded,
                        isPassword: true,
                        validator: (val) => val == null || val.isEmpty ? 'Kata sandi wajib diisi' : null,
                      ),
                      const SizedBox(height: 24),

                      // Login Button
                      CustomButton(
                        text: 'Masuk ke Dashboard Admin',
                        icon: Icons.dashboard_rounded,
                        isLoading: _isLoading,
                        onPressed: _handleAdminLogin,
                      ),
                      const SizedBox(height: 16),

                      // Back to member app
                      Center(
                        child: TextButton.icon(
                          icon: const Icon(Icons.arrow_back_rounded, size: 16),
                          label: const Text('Kembali ke Aplikasi Anggota'),
                          style: TextButton.styleFrom(foregroundColor: AppColors.textSecondary),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
