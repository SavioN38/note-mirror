import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import '../theme/app_theme.dart';
import 'about_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _cameraGranted = false;
  bool _galleryGranted = false;

  @override
  void initState() {
    super.initState();
    _checkPermissions();
  }

  Future<void> _checkPermissions() async {
    // Note: On Android 13+, READ_MEDIA_IMAGES is used
    // We check via SharedPreferences or just show the current state
    // For now, we'll show a generic status
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _cameraGranted = prefs.getBool('camera_permission_granted') ?? false;
      _galleryGranted = prefs.getBool('gallery_permission_granted') ?? false;
    });
  }

  Future<void> _openAppSettings() async {
    try {
      await launchUrl(Uri.parse('android-app://com.notemirror.app'));
    } catch (_) {
      // Fallback to generic settings
      await launchUrl(
          Uri.parse('android.settings.APPLICATION_DETAILS_SETTINGS'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final displayFont = theme.textTheme.displayLarge!.fontFamily!;
    final bodyFont = theme.textTheme.bodyLarge!.fontFamily!;

    return Scaffold(
      backgroundColor: AppColors.deskDeep,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: Container(
                  width: double.infinity,
                  constraints: const BoxConstraints(maxWidth: 448),
                  decoration: BoxDecoration(
                    color: AppColors.ink,
                    borderRadius: MediaQuery.of(context).size.width >= 768
                        ? BorderRadius.circular(AppTheme.radiusDevice)
                        : BorderRadius.zero,
                    border: MediaQuery.of(context).size.width >= 768
                        ? Border.all(
                            color:
                                const Color(0xFFE8D2AA).withValues(alpha: 0.14),
                            width: 1)
                        : null,
                    boxShadow: MediaQuery.of(context).size.width >= 768
                        ? [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.55),
                              offset: const Offset(0, 30),
                              blurRadius: 80,
                            ),
                            BoxShadow(
                              color: Colors.white.withValues(alpha: 0.03),
                              offset: Offset.zero,
                              blurRadius: 0,
                              spreadRadius: 1,
                            ),
                          ]
                        : null,
                  ),
                  child: Column(
                    children: [
                      _buildHeader(theme, displayFont, bodyFont),
                      Expanded(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildSectionHeader('APP', theme),
                              const SizedBox(height: 12),
                              _buildSettingsTile(
                                theme,
                                icon: LucideIcons.info,
                                title: 'About NoteMirror',
                                subtitle: 'Version, description, and credits',
                                onTap: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (_) => const AboutScreen()),
                                ),
                              ),
                              const SizedBox(height: 24),
                              _buildSectionHeader('PERMISSIONS', theme),
                              const SizedBox(height: 12),
                              _buildPermissionTile(
                                theme,
                                icon: LucideIcons.camera,
                                title: 'Camera',
                                subtitle:
                                    'Required for capturing document photos',
                                granted: _cameraGranted,
                                onTap: _openAppSettings,
                              ),
                              const SizedBox(height: 8),
                              _buildPermissionTile(
                                theme,
                                icon: LucideIcons.image,
                                title: 'Photos & Gallery',
                                subtitle:
                                    'Required for selecting images from gallery',
                                granted: _galleryGranted,
                                onTap: _openAppSettings,
                              ),
                            ],
                          ),
                        ),
                      ),
                      _buildBottomNav(theme),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(ThemeData theme, String displayFont, String bodyFont) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(LucideIcons.chevronLeft,
                color: AppColors.cream, size: 24),
            style: IconButton.styleFrom(
              minimumSize: const Size(44, 44),
              padding: EdgeInsets.zero,
            ),
          ),
          Expanded(
            child: Text(
              'Settings',
              style: theme.textTheme.displayMedium!.copyWith(
                fontFamily: displayFont,
                fontSize: 24,
                fontWeight: FontWeight.w600,
                color: AppColors.cream,
                height: 1.1,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, ThemeData theme) {
    return Text(
      title,
      style: theme.textTheme.labelMedium!.copyWith(
        color: AppColors.goldDim,
        letterSpacing: 1.0,
      ),
    );
  }

  Widget _buildSettingsTile(
    ThemeData theme, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppTheme.radiusFieldBox),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.ink2,
            borderRadius: BorderRadius.circular(AppTheme.radiusFieldBox),
            border: Border.all(color: AppColors.line, width: 1),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.panel,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: AppColors.cream, size: 20),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.bodyLarge!
                          .copyWith(color: AppColors.cream),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodySmall!
                          .copyWith(color: AppColors.cream2),
                    ),
                  ],
                ),
              ),
              Icon(LucideIcons.chevronRight,
                  color: AppColors.goldDim, size: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPermissionTile(
    ThemeData theme, {
    required IconData icon,
    required String title,
    required String subtitle,
    required bool granted,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppTheme.radiusFieldBox),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.ink2,
            borderRadius: BorderRadius.circular(AppTheme.radiusFieldBox),
            border: Border.all(color: AppColors.line, width: 1),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.panel,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: AppColors.cream, size: 20),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.bodyLarge!
                          .copyWith(color: AppColors.cream),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodySmall!
                          .copyWith(color: AppColors.cream2),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: granted
                      ? AppColors.gold.withValues(alpha: 0.2)
                      : AppColors.line.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(AppTheme.radiusPill),
                ),
                child: Text(
                  granted ? 'Granted' : 'Not granted',
                  style: theme.textTheme.bodySmall!.copyWith(
                    color: granted ? AppColors.gold : AppColors.cream2,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomNav(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      child: Center(
        child: TextButton(
          onPressed: () => Navigator.pop(context),
          style: TextButton.styleFrom(
            foregroundColor: AppColors.cream2,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppTheme.radiusPill),
            ),
          ),
          child: Text(
            'Done',
            style:
                theme.textTheme.labelLarge!.copyWith(color: AppColors.cream2),
          ),
        ),
      ),
    );
  }
}
