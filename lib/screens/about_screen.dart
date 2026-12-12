import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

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
                      _buildHeader(theme, displayFont, bodyFont, context),
                      Expanded(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              _buildAppIcon(theme),
                              const SizedBox(height: 24),
                              Text(
                                'NoteMirror',
                                style: theme.textTheme.displayMedium!.copyWith(
                                  fontFamily: displayFont,
                                  fontSize: 32,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.cream,
                                  height: 1.0,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Version 1.0.0+1',
                                style: theme.textTheme.bodyMedium!
                                    .copyWith(color: AppColors.cream2),
                              ),
                              const SizedBox(height: 24),
                              const Flourish(),
                              const SizedBox(height: 24),
                              Text(
                                'Your paper notebooks, preserved digitally.',
                                style: theme.textTheme.bodyLarge!.copyWith(
                                  color: AppColors.cream,
                                  height: 1.6,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'NoteMirror is an offline-first digital notebook application that lets you scan, organize, and preserve your handwritten notes. It uses perspective correction and image enhancement to create clean, readable digital copies of your paper pages.',
                                style: theme.textTheme.bodyMedium!.copyWith(
                                  color: AppColors.cream2,
                                  height: 1.6,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 24),
                              const Flourish(),
                              const SizedBox(height: 24),
                              Text(
                                'Developer: SavioN',
                                style: theme.textTheme.bodyMedium!
                                    .copyWith(color: AppColors.goldDim),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Built with Flutter \u2022 No cloud \u2022 No accounts',
                                style: theme.textTheme.bodySmall!
                                    .copyWith(color: AppColors.inkSoft),
                              ),
                            ],
                          ),
                        ),
                      ),
                      _buildBottomNav(theme, context),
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

  Widget _buildHeader(ThemeData theme, String displayFont, String bodyFont,
      BuildContext context) {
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
              'About',
              style: theme.textTheme.displayMedium!.copyWith(
                fontFamily: displayFont,
                fontSize: 24,
                fontWeight: FontWeight.w600,
                color: AppColors.cream,
                height: 1.1,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(width: 44),
        ],
      ),
    );
  }

  Widget _buildAppIcon(ThemeData theme) {
    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        color: AppColors.paper,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
            color: const Color(0xFF5A3C1E).withValues(alpha: 0.16), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            offset: const Offset(0, 8),
            blurRadius: 18,
          ),
        ],
      ),
      child: Center(
        child: Icon(
          LucideIcons.bookOpen,
          size: 40,
          color: AppColors.inkText,
        ),
      ),
    );
  }

  Widget _buildBottomNav(ThemeData theme, BuildContext context) {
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
