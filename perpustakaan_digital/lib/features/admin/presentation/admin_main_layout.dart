import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/services/app_state_provider.dart';
import '../../../core/widgets/responsive_scaffold.dart';
import '../../member/presentation/member_main_layout.dart';
import 'admin_dashboard_screen.dart';
import 'book_management_screen.dart';
import 'book_availability_screen.dart';
import 'loan_management_screen.dart';
import 'payment_management_screen.dart';
import 'payment_verification_screen.dart';

class AdminMainLayout extends StatefulWidget {
  final AppStateProvider appState;
  final int initialIndex;

  const AdminMainLayout({
    super.key,
    required this.appState,
    this.initialIndex = 0,
  });

  @override
  State<AdminMainLayout> createState() => _AdminMainLayoutState();
}

class _AdminMainLayoutState extends State<AdminMainLayout> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    widget.appState.addListener(_onStateChange);
  }

  @override
  void dispose() {
    widget.appState.removeListener(_onStateChange);
    super.dispose();
  }

  void _onStateChange() {
    if (mounted) setState(() {});
  }

  void setTab(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final pendingPaymentsCount = widget.appState.pendingPaymentsCount;
    final isDesktopOrTablet = MediaQuery.of(context).size.width >= 850;

    final screens = [
      AdminDashboardScreen(
        appState: widget.appState,
        onNavigateToTab: setTab,
      ),
      BookManagementScreen(appState: widget.appState),
      BookAvailabilityScreen(appState: widget.appState),
      LoanManagementScreen(appState: widget.appState),
      PaymentManagementScreen(
        appState: widget.appState,
        onNavigateToVerification: () => setTab(5),
      ),
      PaymentVerificationScreen(appState: widget.appState),
    ];

    if (isDesktopOrTablet) {
      // Desktop / Web Layout with Sidebar Navigation (Requirement E.6)
      return Scaffold(
        body: Stack(
          children: [
            Row(
              children: [
                _buildDesktopSidebar(pendingPaymentsCount),
                Expanded(
                  child: Container(
                    color: AppColors.background,
                    child: screens[_currentIndex],
                  ),
                ),
              ],
            ),
            Positioned(
              top: 14,
              right: 18,
              child: RoleSwitcherPill(appState: widget.appState),
            ),
          ],
        ),
      );
    } else {
      // Mobile Responsive Admin Layout with Navigation Drawer & App Bar
      return Scaffold(
        appBar: AppBar(
          backgroundColor: AppColors.primaryNavy,
          foregroundColor: Colors.white,
          title: Text(
            _getScreenTitle(_currentIndex),
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
          actions: [
            RoleSwitcherPill(appState: widget.appState),
          ],
        ),
        drawer: _buildMobileDrawer(pendingPaymentsCount),
        body: screens[_currentIndex],
      );
    }
  }

  String _getScreenTitle(int index) {
    switch (index) {
      case 0:
        return 'Dashboard Pengelola';
      case 1:
        return 'Manajemen Buku';
      case 2:
        return 'Ketersediaan Buku';
      case 3:
        return 'Manajemen Pinjaman';
      case 4:
        return 'Data Pembayaran';
      case 5:
        return 'Verifikasi Pembayaran';
      default:
        return 'Admin Perpustakaan';
    }
  }

  Widget _buildDesktopSidebar(int pendingPaymentsCount) {
    return Container(
      width: 260,
      decoration: const BoxDecoration(
        color: AppColors.primaryNavy,
        border: Border(right: BorderSide(color: Color(0xFF1E293B), width: 1)),
      ),
      child: Column(
        children: [
          // Sidebar Header Branding
          Padding(
            padding: const EdgeInsets.all(24),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.accentSky,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.local_library_rounded, color: Colors.white, size: 24),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Perpustakaan',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        'Admin Dashboard Web',
                        style: TextStyle(
                          color: AppColors.accentLightBlue.withValues(alpha: 0.9),
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFF1E293B)),

          // Navigation Menu Items
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
              children: [
                _buildSidebarItem(
                  index: 0,
                  icon: Icons.dashboard_rounded,
                  title: 'Dashboard Utama',
                ),
                _buildSidebarItem(
                  index: 1,
                  icon: Icons.menu_book_rounded,
                  title: 'Manajemen Koleksi',
                ),
                _buildSidebarItem(
                  index: 2,
                  icon: Icons.inventory_2_outlined,
                  title: 'Ketersediaan Stok',
                ),
                _buildSidebarItem(
                  index: 3,
                  icon: Icons.assignment_rounded,
                  title: 'Manajemen Peminjaman',
                ),
                _buildSidebarItem(
                  index: 4,
                  icon: Icons.receipt_long_rounded,
                  title: 'Riwayat Pembayaran',
                ),
                _buildSidebarItem(
                  index: 5,
                  icon: Icons.verified_user_rounded,
                  title: 'Verifikasi Pembayaran',
                  badgeCount: pendingPaymentsCount > 0 ? pendingPaymentsCount : null,
                ),
              ],
            ),
          ),

          // Sidebar Footer with Current Admin User info
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: Color(0xFF071224),
              border: Border(top: BorderSide(color: Color(0xFF1E293B))),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: AppColors.accentSky,
                  child: const Icon(Icons.person, color: Colors.white, size: 20),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.appState.currentUser.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12.5,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Text(
                        'Petugas & Administrator',
                        style: TextStyle(color: Colors.white54, fontSize: 10),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.logout_rounded, color: Colors.white70, size: 18),
                  tooltip: 'Kembali ke Anggota',
                  onPressed: () {
                    widget.appState.switchRole();
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (_) => MemberMainLayout(appState: widget.appState),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebarItem({
    required int index,
    required IconData icon,
    required String title,
    int? badgeCount,
  }) {
    final isSelected = _currentIndex == index;

    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Material(
        color: isSelected ? AppColors.accentSky.withValues(alpha: 0.2) : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () => setTab(index),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: 20,
                  color: isSelected ? AppColors.accentLightBlue : Colors.white70,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      color: isSelected ? Colors.white : Colors.white70,
                      fontSize: 13.5,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                    ),
                  ),
                ),
                if (badgeCount != null) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.danger,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '$badgeCount',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMobileDrawer(int pendingPaymentsCount) {
    return Drawer(
      backgroundColor: AppColors.primaryNavy,
      child: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              color: const Color(0xFF071224),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.accentSky,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.admin_panel_settings, color: Colors.white, size: 26),
                  ),
                  const SizedBox(width: 12),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Perpustakaan Digital',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      Text(
                        'Aplikasi Pengelola',
                        style: TextStyle(color: AppColors.accentLightBlue, fontSize: 12),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(12),
                children: [
                  _buildDrawerItem(0, Icons.dashboard_rounded, 'Dashboard Utama'),
                  _buildDrawerItem(1, Icons.menu_book_rounded, 'Manajemen Buku'),
                  _buildDrawerItem(2, Icons.inventory_2_outlined, 'Ketersediaan Buku'),
                  _buildDrawerItem(3, Icons.assignment_rounded, 'Manajemen Peminjaman'),
                  _buildDrawerItem(4, Icons.receipt_long_rounded, 'Riwayat Pembayaran'),
                  _buildDrawerItem(
                    5,
                    Icons.verified_user_rounded,
                    'Verifikasi Pembayaran',
                    badge: pendingPaymentsCount > 0 ? '$pendingPaymentsCount' : null,
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Colors.white24),
                ),
                icon: const Icon(Icons.swap_horiz_rounded),
                label: const Text('Beralih ke Aplikasi Anggota'),
                onPressed: () {
                  widget.appState.switchRole();
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => MemberMainLayout(appState: widget.appState),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawerItem(int index, IconData icon, String title, {String? badge}) {
    final isSelected = _currentIndex == index;
    return ListTile(
      leading: Icon(icon, color: isSelected ? AppColors.accentLightBlue : Colors.white70),
      title: Text(
        title,
        style: TextStyle(
          color: isSelected ? Colors.white : Colors.white70,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      trailing: badge != null
          ? Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.danger,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                badge,
                style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
              ),
            )
          : null,
      selected: isSelected,
      onTap: () {
        setTab(index);
        Navigator.pop(context);
      },
    );
  }
}
