import 'package:flutter/material.dart';
import '../../../core/services/app_state_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/custom_button.dart';

class SettingsScreen extends StatefulWidget {
  final AppStateProvider appState;

  const SettingsScreen({super.key, required this.appState});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final TextEditingController _apiUrlController;
  bool _testingConnection = false;

  @override
  void initState() {
    super.initState();
    _apiUrlController = TextEditingController(text: widget.appState.apiBaseUrl);
  }

  @override
  void dispose() {
    _apiUrlController.dispose();
    super.dispose();
  }

  Future<void> _testAndSaveUrl() async {
    setState(() => _testingConnection = true);
    final ok = await widget.appState.updateBackendUrl(_apiUrlController.text.trim());
    if (!mounted) return;
    setState(() => _testingConnection = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? 'Terhubung ke server backend & data tersinkronisasi!'
              : 'Server tidak terjangkau (${widget.appState.lastSyncError ?? "Offline"}). Mode lokal tetap aktif.',
        ),
        backgroundColor: ok ? AppColors.success : AppColors.warning,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.appState,
      builder: (context, _) {
        final appState = widget.appState;
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: const AppHeader(
            title: 'Pengaturan Aplikasi',
            subtitle: 'Koneksi Server, Notifikasi & Pembaca E-Book',
          ),
          body: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              // Backend Connection Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Koneksi Server Backend',
                          style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.bold),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: appState.isBackendOnline
                                ? AppColors.success.withValues(alpha: 0.12)
                                : AppColors.warning.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            appState.isBackendOnline ? 'Online' : 'Mode Lokal',
                            style: TextStyle(
                              color: appState.isBackendOnline ? AppColors.success : AppColors.warning,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Gunakan http://10.0.2.2:8080 untuk Emulator Android, atau IP komputer Anda (mis. http://192.168.1.10:8080) untuk HP Android fisik.',
                      style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _apiUrlController,
                      decoration: InputDecoration(
                        labelText: 'URL API Backend',
                        hintText: 'http://10.0.2.2:8080',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        prefixIcon: const Icon(Icons.dns_rounded),
                      ),
                    ),
                    const SizedBox(height: 12),
                    CustomButton(
                      text: _testingConnection ? 'Menghubungkan...' : 'Simpan & Sinkronkan Data',
                      icon: Icons.sync_rounded,
                      isLoading: _testingConnection,
                      onPressed: _testingConnection ? null : _testAndSaveUrl,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Notification Settings
              Material(
                color: AppColors.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: const BorderSide(color: AppColors.border),
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    SwitchListTile(
                      title: const Text('Notifikasi Peminjaman & Pembayaran'),
                      subtitle: const Text('Terima pembaruan status transaksi'),
                      value: appState.notificationsEnabled,
                      onChanged: appState.setNotificationsEnabled,
                    ),
                    const Divider(height: 1, color: AppColors.border),
                    SwitchListTile(
                      title: const Text('Pengingat Batas Waktu Pengembalian'),
                      subtitle: const Text('Ingatkan sebelum tanggal jatuh tempo'),
                      value: appState.dueReminderEnabled,
                      onChanged: appState.setDueReminderEnabled,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // E-Book Reader Preferences
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Preferensi Pembaca E-Book',
                      style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text('Ukuran Teks Default: ${appState.ebookFontSize.toInt()} pt'),
                    Slider(
                      value: appState.ebookFontSize,
                      min: 12,
                      max: 24,
                      divisions: 6,
                      onChanged: appState.setEbookFontSize,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // App Info
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Informasi Aplikasi',
                      style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    _infoRow('Nama Aplikasi', 'Perpustakaan Digital Mobile'),
                    _infoRow('Package ID', 'com.perpustakaandigital.mobile'),
                    _infoRow('Versi', '1.0.0+1'),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary)),
          Text(value, style: AppTypography.bodySmall.copyWith(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
