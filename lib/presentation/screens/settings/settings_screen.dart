import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/services/preferences_service.dart';
import '../../../core/services/security_service.dart';
import '../../../core/services/backup_service.dart';
import '../../../core/services/google_drive_service.dart';

/// Gizlilik Politikası URL'i
const String _privacyPolicyUrl = 'https://infonetoapp-cloud.github.io/avukatpro/privacy-policy.html';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _isBackingUp = false;
  bool _isRestoring = false;
  bool _isGoogleDriveBackingUp = false;
  bool _isGoogleDriveRestoring = false;

  @override
  void initState() {
    super.initState();
    _checkGoogleSignIn();
  }

  Future<void> _checkGoogleSignIn() async {
    final service = ref.read(googleDriveServiceProvider);
    final signedIn = await service.signInSilently();
    if (mounted && signedIn) {
      ref.read(isGoogleSignedInProvider.notifier).state = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final themeMode = ref.watch(themeModeProvider);
    final isPinEnabled = ref.watch(isPinEnabledProvider);
    final lastBackup = ref.watch(lastBackupDateProvider);

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppBar(
        backgroundColor: colorScheme.surface,
        surfaceTintColor: Colors.transparent,
        title: const Text('Ayarlar'),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Görünüm Bölümü
          _SectionHeader(title: 'Görünüm'),
          const SizedBox(height: 8),
          _SettingsCard(
            children: [
              _ThemeSetting(
                currentMode: themeMode,
                onChanged: (mode) {
                  ref.read(themeModeProvider.notifier).setTheme(mode);
                },
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Güvenlik Bölümü
          _SectionHeader(title: 'Güvenlik'),
          const SizedBox(height: 8),
          _SettingsCard(
            children: [
              isPinEnabled.when(
                data: (enabled) => _PinSetting(
                  isEnabled: enabled,
                  onToggle: () => _showPinDialog(enabled),
                ),
                loading: () => const ListTile(
                  title: Text('PIN Kilidi'),
                  trailing: CircularProgressIndicator(),
                ),
                error: (_, __) => const ListTile(
                  title: Text('PIN Kilidi'),
                  subtitle: Text('Yüklenemedi'),
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Yedekleme Bölümü
          _SectionHeader(title: 'Yedekleme'),
          const SizedBox(height: 8),
          _SettingsCard(
            children: [
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: colorScheme.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.backup,
                    color: colorScheme.primary,
                  ),
                ),
                title: const Text('Yedekle'),
                subtitle: lastBackup.when(
                  data: (date) => Text(
                    date != null
                        ? 'Son: ${_formatDate(date)}'
                        : 'Henüz yedekleme yapılmadı',
                  ),
                  loading: () => const Text('Yükleniyor...'),
                  error: (_, __) => const Text('Bilinmiyor'),
                ),
                trailing: _isBackingUp
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.chevron_right),
                onTap: _isBackingUp ? null : _createBackup,
              ),
              const Divider(height: 1),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: colorScheme.secondary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.restore,
                    color: colorScheme.secondary,
                  ),
                ),
                title: const Text('Geri Yükle'),
                subtitle: const Text('Yedekten verileri geri yükle'),
                trailing: _isRestoring
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.chevron_right),
                onTap: _isRestoring ? null : _restoreBackup,
              ),
              const Divider(height: 1),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: colorScheme.tertiary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.folder_open,
                    color: colorScheme.tertiary,
                  ),
                ),
                title: const Text('Yedeklerim'),
                subtitle: const Text('Mevcut yedekleri görüntüle'),
                trailing: const Icon(Icons.chevron_right),
                onTap: _showBackupList,
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Google Drive Bölümü
          _SectionHeader(title: 'Google Drive'),
          const SizedBox(height: 8),
          _buildGoogleDriveSection(colorScheme),

          const SizedBox(height: 24),

          // Bildirimler Bölümü
          _SectionHeader(title: 'Bildirimler'),
          const SizedBox(height: 8),
          _SettingsCard(
            children: [
              _NotificationSettings(),
            ],
          ),

          const SizedBox(height: 24),

          // Hakkında Bölümü
          _SectionHeader(title: 'Hakkında'),
          const SizedBox(height: 8),
          _SettingsCard(
            children: [
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.info_outline,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                title: const Text('Versiyon'),
                subtitle: const Text('1.0.0'),
              ),
              const Divider(height: 1),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.privacy_tip_outlined,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                title: const Text('Gizlilik Politikası'),
                subtitle: const Text('KVKK ve GDPR uyumlu'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _showPrivacyPolicyDialog(),
              ),
            ],
          ),

          const SizedBox(height: 100),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year} '
        '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }

  Future<void> _showPinDialog(bool isEnabled) async {
    if (isEnabled) {
      // PIN'i kaldır
      final confirm = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('PIN Kilidini Kaldır'),
          content: const Text('PIN kilidini kaldırmak istediğinizden emin misiniz?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('İptal'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Kaldır'),
            ),
          ],
        ),
      );

      if (confirm == true) {
        final result = await ref.read(securityServiceProvider).removePin();
        if (result && mounted) {
          ref.invalidate(isPinEnabledProvider);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('PIN kilidi kaldırıldı')),
          );
        }
      }
    } else {
      // Yeni PIN ayarla
      await _showSetPinDialog();
    }
  }

  Future<void> _showSetPinDialog() async {
    final pinController = TextEditingController();
    final confirmController = TextEditingController();

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('PIN Ayarla'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: pinController,
              keyboardType: TextInputType.number,
              maxLength: 6,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'PIN (4-6 haneli)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: confirmController,
              keyboardType: TextInputType.number,
              maxLength: 6,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'PIN Tekrar',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('İptal'),
          ),
          FilledButton(
            onPressed: () {
              if (pinController.text.length < 4) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('PIN en az 4 haneli olmalı')),
                );
                return;
              }
              if (pinController.text != confirmController.text) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('PIN\'ler eşleşmiyor')),
                );
                return;
              }
              Navigator.pop(context, true);
            },
            child: const Text('Kaydet'),
          ),
        ],
      ),
    );

    if (result == true && mounted) {
      final success = await ref.read(securityServiceProvider).setPin(pinController.text);
      if (success) {
        ref.invalidate(isPinEnabledProvider);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('PIN başarıyla ayarlandı'),
              backgroundColor: Colors.green,
            ),
          );
        }
      }
    }
  }

  Future<void> _createBackup() async {
    setState(() => _isBackingUp = true);

    try {
      final result = await ref.read(backupServiceProvider).createBackup();

      if (!mounted) return;

      if (result.isSuccess) {
        ref.invalidate(lastBackupDateProvider);
        ref.invalidate(backupListProvider);

        final shareResult = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Yedekleme Başarılı'),
            content: Text(
              'Yedek oluşturuldu: ${result.fileName}\n'
              'Boyut: ${_formatSize(result.size ?? 0)}\n\n'
              'Yedeği paylaşmak ister misiniz?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Hayır'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Paylaş'),
              ),
            ],
          ),
        );

        if (shareResult == true && result.path != null) {
          await ref.read(backupServiceProvider).shareBackup(result.path!);
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result.error ?? 'Yedekleme başarısız'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isBackingUp = false);
      }
    }
  }

  Future<void> _restoreBackup() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Geri Yükle'),
        content: const Text(
          'Yedekten geri yükleme yapıldığında mevcut veriler silinecektir.\n\n'
          'Devam etmek istiyor musunuz?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('İptal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.orange),
            child: const Text('Devam Et'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _isRestoring = true);

    try {
      final result = await ref.read(backupServiceProvider).restoreFromPicker();

      if (!mounted) return;

      if (result.isSuccess) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Geri yükleme başarılı. Uygulama yeniden başlatılmalı.'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 5),
          ),
        );
      } else if (!result.isCancelled) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result.error ?? 'Geri yükleme başarısız'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isRestoring = false);
      }
    }
  }

  Future<void> _showBackupList() async {
    final backups = await ref.read(backupListProvider.future);

    if (!mounted) return;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        minChildSize: 0.3,
        maxChildSize: 0.9,
        expand: false,
        builder: (context, scrollController) => Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Text(
                    'Yedeklerim',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: backups.isEmpty
                  ? const Center(
                      child: Text('Henüz yedek yok'),
                    )
                  : ListView.builder(
                      controller: scrollController,
                      itemCount: backups.length,
                      itemBuilder: (context, index) {
                        final backup = backups[index];
                        return ListTile(
                          leading: const Icon(Icons.backup),
                          title: Text(backup.fileName),
                          subtitle: Text(
                            '${backup.formattedDate} • ${backup.formattedSize}',
                          ),
                          trailing: PopupMenuButton<String>(
                            onSelected: (value) async {
                              if (value == 'share') {
                                await ref.read(backupServiceProvider).shareBackup(backup.path);
                              } else if (value == 'delete') {
                                await ref.read(backupServiceProvider).deleteBackup(backup.path);
                                ref.invalidate(backupListProvider);
                                Navigator.pop(context);
                                _showBackupList();
                              }
                            },
                            itemBuilder: (context) => [
                              const PopupMenuItem(
                                value: 'share',
                                child: ListTile(
                                  leading: Icon(Icons.share),
                                  title: Text('Paylaş'),
                                  contentPadding: EdgeInsets.zero,
                                ),
                              ),
                              const PopupMenuItem(
                                value: 'delete',
                                child: ListTile(
                                  leading: Icon(Icons.delete, color: Colors.red),
                                  title: Text('Sil', style: TextStyle(color: Colors.red)),
                                  contentPadding: EdgeInsets.zero,
                                ),
                              ),
                            ],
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

  // ============ GOOGLE DRIVE ============

  Widget _buildGoogleDriveSection(ColorScheme colorScheme) {
    final googleDriveService = ref.watch(googleDriveServiceProvider);
    final isSignedIn = ref.watch(isGoogleSignedInProvider);
    final lastGoogleBackup = ref.watch(lastGoogleDriveBackupProvider);

    return _SettingsCard(
      children: [
        // Google Hesabı
        ListTile(
          leading: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: isSignedIn 
                  ? Colors.green.withValues(alpha: 0.1)
                  : colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              isSignedIn ? Icons.cloud_done : Icons.cloud_off,
              color: isSignedIn ? Colors.green : colorScheme.onSurfaceVariant,
            ),
          ),
          title: Text(isSignedIn 
              ? googleDriveService.currentUser?.email ?? 'Bağlı'
              : 'Google Hesabı'),
          subtitle: Text(isSignedIn 
              ? 'Bağlı'
              : 'Giriş yapılmadı'),
          trailing: isSignedIn
              ? TextButton(
                  onPressed: _signOutGoogleDrive,
                  child: const Text('Çıkış'),
                )
              : FilledButton(
                  onPressed: _signInGoogleDrive,
                  child: const Text('Giriş'),
                ),
        ),
        if (isSignedIn) ...[
          const Divider(height: 1),
          // Google Drive'a Yedekle
          ListTile(
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.blue.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.cloud_upload,
                color: Colors.blue,
              ),
            ),
            title: const Text('Drive\'a Yedekle'),
            subtitle: lastGoogleBackup.when(
              data: (date) => Text(
                date != null
                    ? 'Son: ${_formatDate(date)}'
                    : 'Henüz yedeklenmedi',
              ),
              loading: () => const Text('Yükleniyor...'),
              error: (_, __) => const Text('Bilinmiyor'),
            ),
            trailing: _isGoogleDriveBackingUp
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.chevron_right),
            onTap: _isGoogleDriveBackingUp ? null : _backupToGoogleDrive,
          ),
          const Divider(height: 1),
          // Drive'dan Geri Yükle
          ListTile(
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.orange.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.cloud_download,
                color: Colors.orange,
              ),
            ),
            title: const Text('Drive\'dan Geri Yükle'),
            subtitle: const Text('Bulut yedeklerini görüntüle'),
            trailing: _isGoogleDriveRestoring
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.chevron_right),
            onTap: _isGoogleDriveRestoring ? null : _showGoogleDriveBackups,
          ),
        ],
      ],
    );
  }

  Future<void> _signInGoogleDrive() async {
    final service = ref.read(googleDriveServiceProvider);
    final result = await service.signIn();

    if (!mounted) return;

    if (result.isSuccess) {
      ref.read(isGoogleSignedInProvider.notifier).state = true;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.message ?? 'Giriş başarılı'),
          backgroundColor: Colors.green,
        ),
      );
    } else if (!result.isCancelled) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.error ?? 'Giriş başarısız'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _signOutGoogleDrive() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Google Çıkış'),
        content: const Text('Google hesabından çıkmak istediğinizden emin misiniz?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('İptal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Çıkış'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final service = ref.read(googleDriveServiceProvider);
      await service.signOut();
      ref.read(isGoogleSignedInProvider.notifier).state = false;
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Google hesabından çıkış yapıldı')),
        );
      }
    }
  }

  Future<void> _backupToGoogleDrive() async {
    setState(() => _isGoogleDriveBackingUp = true);

    try {
      final service = ref.read(googleDriveServiceProvider);
      final result = await service.backupToGoogleDrive();

      if (!mounted) return;

      if (result.isSuccess) {
        ref.invalidate(lastGoogleDriveBackupProvider);
        ref.invalidate(googleDriveBackupsProvider);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Google Drive yedekleme başarılı: ${result.fileName}'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result.error ?? 'Yedekleme başarısız'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isGoogleDriveBackingUp = false);
      }
    }
  }

  Future<void> _showGoogleDriveBackups() async {
    final backups = await ref.read(googleDriveBackupsProvider.future);

    if (!mounted) return;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        minChildSize: 0.3,
        maxChildSize: 0.9,
        expand: false,
        builder: (context, scrollController) => Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Icon(Icons.cloud, color: Colors.blue),
                  const SizedBox(width: 8),
                  const Text(
                    'Google Drive Yedekleri',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: backups.isEmpty
                  ? const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.cloud_off, size: 48, color: Colors.grey),
                          SizedBox(height: 12),
                          Text('Henüz yedek yok'),
                        ],
                      ),
                    )
                  : ListView.builder(
                      controller: scrollController,
                      itemCount: backups.length,
                      itemBuilder: (context, index) {
                        final backup = backups[index];
                        return ListTile(
                          leading: const Icon(Icons.cloud, color: Colors.blue),
                          title: Text(backup.name),
                          subtitle: Text(
                            '${backup.formattedDate} • ${backup.formattedSize}',
                          ),
                          trailing: PopupMenuButton<String>(
                            onSelected: (value) async {
                              if (value == 'restore') {
                                Navigator.pop(context);
                                await _restoreFromGoogleDrive(backup.id, backup.name);
                              } else if (value == 'delete') {
                                final confirm = await showDialog<bool>(
                                  context: context,
                                  builder: (ctx) => AlertDialog(
                                    title: const Text('Sil'),
                                    content: Text('${backup.name} silinsin mi?'),
                                    actions: [
                                      TextButton(
                                        onPressed: () => Navigator.pop(ctx, false),
                                        child: const Text('İptal'),
                                      ),
                                      FilledButton(
                                        onPressed: () => Navigator.pop(ctx, true),
                                        style: FilledButton.styleFrom(backgroundColor: Colors.red),
                                        child: const Text('Sil'),
                                      ),
                                    ],
                                  ),
                                );
                                if (confirm == true) {
                                  final service = ref.read(googleDriveServiceProvider);
                                  await service.deleteBackup(backup.id);
                                  ref.invalidate(googleDriveBackupsProvider);
                                  Navigator.pop(context);
                                  _showGoogleDriveBackups();
                                }
                              }
                            },
                            itemBuilder: (context) => [
                              const PopupMenuItem(
                                value: 'restore',
                                child: ListTile(
                                  leading: Icon(Icons.restore, color: Colors.green),
                                  title: Text('Geri Yükle'),
                                  contentPadding: EdgeInsets.zero,
                                ),
                              ),
                              const PopupMenuItem(
                                value: 'delete',
                                child: ListTile(
                                  leading: Icon(Icons.delete, color: Colors.red),
                                  title: Text('Sil', style: TextStyle(color: Colors.red)),
                                  contentPadding: EdgeInsets.zero,
                                ),
                              ),
                            ],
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

  Future<void> _restoreFromGoogleDrive(String fileId, String fileName) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Google Drive Geri Yükle'),
        content: Text(
          '$fileName dosyasından geri yükleme yapılacak.\n\n'
          'Mevcut veriler silinecektir. Devam etmek istiyor musunuz?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('İptal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.orange),
            child: const Text('Geri Yükle'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _isGoogleDriveRestoring = true);

    try {
      final service = ref.read(googleDriveServiceProvider);
      final result = await service.restoreFromGoogleDrive(fileId);

      if (!mounted) return;

      if (result.isSuccess) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Geri yükleme başarılı. Uygulama yeniden başlatılmalı.'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 5),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result.error ?? 'Geri yükleme başarısız'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isGoogleDriveRestoring = false);
      }
    }
  }

  void _showPrivacyPolicyDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.privacy_tip, color: Theme.of(context).colorScheme.primary),
            const SizedBox(width: 12),
            const Expanded(child: Text('Gizlilik Politikası')),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.green.withValues(alpha: 0.3)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.verified_user, color: Colors.green, size: 20),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'KVKK ve GDPR Uyumlu',
                        style: TextStyle(fontWeight: FontWeight.w600, color: Colors.green),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                '🔒 Verileriniz Güvende',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),
              const SizedBox(height: 8),
              const Text(
                '• Tüm veriler sadece cihazınızda saklanır\n'
                '• İnternet bağlantısı gerektirmez\n'
                '• Bulut veya sunuculara veri gönderilmez\n'
                '• OCR işlemi tamamen cihaz üzerinde yapılır\n'
                '• PIN ve biyometrik kilitleme desteği\n'
                '• Şifreli yedekleme ile veri güvenliği',
                style: TextStyle(height: 1.5),
              ),
              const SizedBox(height: 16),
              const Text(
                '📱 Offline-First Tasarım',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),
              const SizedBox(height: 8),
              const Text(
                'Bu uygulama tamamen çevrimdışı çalışacak şekilde tasarlanmıştır. '
                'Müvekkil bilgileriniz ve dava dosyalarınız asla cihazınızı terk etmez.',
                style: TextStyle(height: 1.5),
              ),
              const SizedBox(height: 16),
              const Text(
                '☁️ İsteğe Bağlı Bulut Yedekleme',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),
              const SizedBox(height: 8),
              const Text(
                'Google Drive yedeklemesi tamamen isteğe bağlıdır. '
                'Yedekleriniz şifreli olarak sizin hesabınızda saklanır.',
                style: TextStyle(height: 1.5),
              ),
              const SizedBox(height: 20),
              const Divider(),
              const SizedBox(height: 12),
              const Text(
                'Detaylı gizlilik politikamızı okumak için aşağıdaki butona tıklayın.',
                style: TextStyle(fontSize: 13, color: Colors.grey),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Kapat'),
          ),
          FilledButton.icon(
            onPressed: () async {
              Navigator.pop(context);
              await _openPrivacyPolicy();
            },
            icon: const Icon(Icons.open_in_new, size: 18),
            label: const Text('Tam Metni Oku'),
          ),
        ],
      ),
    );
  }

  Future<void> _openPrivacyPolicy() async {
    final Uri url = Uri.parse(_privacyPolicyUrl);
    try {
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Gizlilik politikası sayfası açılamadı'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Hata: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  String _formatSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}

// ============ WIDGETS ============

class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: Theme.of(context).colorScheme.primary,
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  final List<Widget> children;

  const _SettingsCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.2),
        ),
      ),
      child: Column(children: children),
    );
  }
}

class _ThemeSetting extends StatelessWidget {
  final String currentMode;
  final ValueChanged<String> onChanged;

  const _ThemeSetting({
    required this.currentMode,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: colorScheme.primary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          currentMode == 'dark'
              ? Icons.dark_mode
              : currentMode == 'light'
                  ? Icons.light_mode
                  : Icons.brightness_auto,
          color: colorScheme.primary,
        ),
      ),
      title: const Text('Tema'),
      subtitle: Text(_getThemeLabel(currentMode)),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => _showThemePicker(context),
    );
  }

  String _getThemeLabel(String mode) {
    switch (mode) {
      case 'light':
        return 'Açık';
      case 'dark':
        return 'Koyu';
      default:
        return 'Sistem';
    }
  }

  void _showThemePicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 16),
            const Text(
              'Tema Seçin',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.brightness_auto),
              title: const Text('Sistem'),
              trailing: currentMode == 'system'
                  ? const Icon(Icons.check, color: Colors.green)
                  : null,
              onTap: () {
                onChanged('system');
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.light_mode),
              title: const Text('Açık'),
              trailing: currentMode == 'light'
                  ? const Icon(Icons.check, color: Colors.green)
                  : null,
              onTap: () {
                onChanged('light');
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.dark_mode),
              title: const Text('Koyu'),
              trailing: currentMode == 'dark'
                  ? const Icon(Icons.check, color: Colors.green)
                  : null,
              onTap: () {
                onChanged('dark');
                Navigator.pop(context);
              },
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _PinSetting extends StatelessWidget {
  final bool isEnabled;
  final VoidCallback onToggle;

  const _PinSetting({
    required this.isEnabled,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: (isEnabled ? Colors.green : colorScheme.surfaceContainerHighest)
              .withValues(alpha: isEnabled ? 0.1 : 1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          isEnabled ? Icons.lock : Icons.lock_open,
          color: isEnabled ? Colors.green : colorScheme.onSurfaceVariant,
        ),
      ),
      title: const Text('PIN Kilidi'),
      subtitle: Text(isEnabled ? 'Aktif' : 'Kapalı'),
      trailing: Switch(
        value: isEnabled,
        onChanged: (_) => onToggle(),
      ),
      onTap: onToggle,
    );
  }
}

class _NotificationSettings extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    final notificationsEnabled = ref.watch(notificationsEnabledProvider);

    return notificationsEnabled.when(
      data: (enabled) => ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: (enabled ? colorScheme.primary : colorScheme.surfaceContainerHighest)
                .withValues(alpha: enabled ? 0.1 : 1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            enabled ? Icons.notifications_active : Icons.notifications_off,
            color: enabled ? colorScheme.primary : colorScheme.onSurfaceVariant,
          ),
        ),
        title: const Text('Bildirimler'),
        subtitle: Text(enabled ? 'Aktif' : 'Kapalı'),
        trailing: Switch(
          value: enabled,
          onChanged: (value) async {
            await ref.read(preferencesServiceProvider).setNotificationsEnabled(value);
            ref.invalidate(notificationsEnabledProvider);
          },
        ),
      ),
      loading: () => const ListTile(
        title: Text('Bildirimler'),
        trailing: CircularProgressIndicator(),
      ),
      error: (_, __) => const ListTile(
        title: Text('Bildirimler'),
        subtitle: Text('Yüklenemedi'),
      ),
    );
  }
}
