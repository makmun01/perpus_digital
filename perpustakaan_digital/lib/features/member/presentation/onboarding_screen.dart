import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/custom_button.dart';
import 'login_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  final List<Map<String, dynamic>> _onboardingData = [
    {
      'icon': Icons.auto_stories_rounded,
      'title': 'Katalog Buku Lengkap',
      'subtitle':
          'Jelajahi koleksi buku fisik dan referensi ilmiah terbaik. Cek ketersediaan eksemplar secara langsung dalam genggaman Anda.',
      'badge': 'Koleksi Terupdate',
    },
    {
      'icon': Icons.calendar_month_rounded,
      'title': 'Peminjaman Fleksibel & Transparan',
      'subtitle':
          'Tentukan durasi peminjaman dari 3 hingga 30 hari. Dapatkan rincian biaya yang transparan dan tanggal jatuh tempo yang terkelola rapi.',
      'badge': 'Bebas Ribet',
    },
    {
      'icon': Icons.qr_code_2_rounded,
      'title': 'Pengambilan Mudah dengan Kode Akses',
      'subtitle':
          'Selesaikan pembayaran via QRIS, Transfer Bank, atau Tunai. Tiket kode akses resmi otomatis terbit untuk pengambilan di meja perpustakaan.',
      'badge': 'Pengambilan Praktis',
    },
  ];

  void _onNext() {
    if (_currentIndex < _onboardingData.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    } else {
      _navigateToLogin();
    }
  }

  void _navigateToLogin() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          TextButton(
            onPressed: _navigateToLogin,
            child: Text(
              'Lewati',
              style: AppTypography.labelLarge.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _onboardingData.length,
                onPageChanged: (index) {
                  setState(() {
                    _currentIndex = index;
                  });
                },
                itemBuilder: (context, index) {
                  final item = _onboardingData[index];
                  return Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                        // Illustration Container
                        GestureDetector(
                          onTap: () {
                            if (index == _onboardingData.length - 1) {
                              _navigateToLogin();
                            } else {
                              _onNext();
                            }
                          },
                          child: Container(
                            width: 180,
                            height: 180,
                            decoration: BoxDecoration(
                              color: AppColors.accentLight,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.accentLightBlue.withValues(alpha: 0.4),
                                width: 3,
                              ),
                            ),
                            child: Center(
                              child: Icon(
                                item['icon'] as IconData,
                                size: 80,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 36),
                        // Badge Tag
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceVariant,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Text(
                            item['badge'] as String,
                            style: AppTypography.labelSmall.copyWith(
                              color: AppColors.accentSky,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        // Title
                        Text(
                          item['title'] as String,
                          textAlign: TextAlign.center,
                          style: AppTypography.displayMedium.copyWith(
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                            height: 1.3,
                          ),
                        ),
                        const SizedBox(height: 12),
                        // Subtitle
                        Text(
                          item['subtitle'] as String,
                          textAlign: TextAlign.center,
                          style: AppTypography.bodyMedium.copyWith(
                            color: AppColors.textSecondary,
                            height: 1.5,
                          ),
                        ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            // Bottom Action Area
            Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                children: [
                  // Indicators
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(_onboardingData.length, (index) {
                      final isActive = index == _currentIndex;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: isActive ? 28 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: isActive ? AppColors.primary : AppColors.border,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 28),
                  CustomButton(
                    text: _currentIndex == _onboardingData.length - 1
                        ? 'Mulai Sekarang'
                        : 'Lanjutkan',
                    icon: _currentIndex == _onboardingData.length - 1
                        ? Icons.rocket_launch_rounded
                        : Icons.arrow_forward_rounded,
                    onPressed: _onNext,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
