import 'dart:io';
import 'dart:math' as math;
import 'package:flutter/material.dart' hide Page;
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../models/models.dart';
import '../storage/notebook_repository.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import 'scanner_screen.dart';

class ReaderScreen extends StatefulWidget {
  final String notebookId;

  const ReaderScreen({super.key, required this.notebookId});

  @override
  State<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends State<ReaderScreen> {
  final _repo = NotebookRepository.instance;
  int _index = 0;
  bool _confirmDelete = false;

  Notebook? get _notebook {
    try {
      return _repo.notebooks.firstWhere((n) => n.id == widget.notebookId);
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final displayFont = theme.textTheme.displayLarge!.fontFamily!;
    final bodyFont = theme.textTheme.bodyLarge!.fontFamily!;

    if (_notebook == null) {
      return _buildNotFound(theme, displayFont);
    }

    final pages = _notebook!.pages;
    final safeIndex = _index.clamp(0, math.max(0, pages.length - 1)).toInt();
    final page = pages.isNotEmpty ? pages[safeIndex] : null;

    return Scaffold(
      backgroundColor: AppColors.deskDeep,
      body: SafeArea(
        child: Stack(
          children: [
            Column(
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
                                color: const Color(0xFFE8D2AA)
                                    .withValues(alpha: 0.14),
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
                          _buildHeader(theme, displayFont, bodyFont, page,
                              pages, safeIndex),
                          Expanded(
                            child: page != null
                                ? _buildPageView(theme, page)
                                : _buildEmptyState(
                                    theme, displayFont, bodyFont),
                          ),
                          if (pages.isNotEmpty)
                            _buildThumbnailStrip(theme, pages),
                          _buildBottomActions(theme, pages, page, safeIndex),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            if (_confirmDelete)
              _buildDeleteDialog(theme, displayFont, bodyFont),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(ThemeData theme, String displayFont, String bodyFont,
      Page? page, List<Page> pages, int safeIndex) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 20, 12, 8),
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _notebook!.title,
                  style: theme.textTheme.displayMedium!.copyWith(
                    fontFamily: displayFont,
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                    color: AppColors.cream,
                    height: 1.1,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  '${_notebook!.subject}${pages.isNotEmpty ? ' · ${safeIndex + 1} of ${pages.length}' : ' · empty'}',
                  style: theme.textTheme.bodySmall!
                      .copyWith(color: AppColors.cream2),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => setState(() => _confirmDelete = true),
            icon:
                const Icon(LucideIcons.trash2, color: AppColors.gold, size: 18),
            style: IconButton.styleFrom(
              minimumSize: const Size(44, 44),
              padding: EdgeInsets.zero,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPageView(ThemeData theme, Page page) {
    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppTheme.radiusCard),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            offset: const Offset(0, 8),
            blurRadius: 18,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppTheme.radiusCard),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Paper texture background
            Image.asset(
              'assets/images/paper.jpg',
              fit: BoxFit.cover,
            ),
            // Inner border
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppTheme.radiusCard),
                border: Border.all(
                  color: const Color(0xFF5A3C1E).withValues(alpha: 0.16),
                  width: 1,
                ),
              ),
            ),
            // Page image
            Center(
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Image.file(
                  File(page.imagePath),
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(
      ThemeData theme, String displayFont, String bodyFont) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppTheme.radiusCard),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            offset: const Offset(0, 8),
            blurRadius: 18,
          ),
        ],
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset('assets/images/paper.jpg', fit: BoxFit.cover),
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppTheme.radiusCard),
              border: Border.all(
                color: const Color(0xFF5A3C1E).withValues(alpha: 0.16),
                width: 1,
              ),
            ),
          ),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'No pages yet',
                  style: theme.textTheme.displaySmall!.copyWith(
                    fontFamily: displayFont,
                    fontSize: 28,
                    color: AppColors.inkText,
                  ),
                ),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: Text(
                    'Scan the paper notebook. New sheets can be added any day, and old ones removed, so this copy stays the same as the one on your desk.',
                    style: theme.textTheme.bodySmall!
                        .copyWith(color: AppColors.inkSoft),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildThumbnailStrip(ThemeData theme, List<Page> pages) {
    return Container(
      height: 64,
      margin: const EdgeInsets.only(top: 12),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: pages.length,
        itemBuilder: (_, i) {
          final isSelected = i == _index;
          return GestureDetector(
            onTap: () => setState(() => _index = i),
            child: Container(
              width: 48,
              margin: const EdgeInsets.only(right: 8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isSelected ? AppColors.gold : AppColors.line,
                  width: isSelected ? 2 : 1,
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: Image.file(
                  File(pages[i].imagePath),
                  fit: BoxFit.cover,
                  width: 48,
                  height: 64,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildBottomActions(
      ThemeData theme, List<Page> pages, Page? page, int safeIndex) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      child: Row(
        children: [
          PillButton(
            label: '',
            leadingIcon: LucideIcons.chevronLeft,
            isPrimary: false,
            disabled: page == null || safeIndex == 0,
            onPressed: () {
              if (page == null) return;
              _repo.movePage(_notebook!.id, page.id, -1);
              setState(() =>
                  _index = (safeIndex - 1).clamp(0, pages.length - 1).toInt());
            },
            width: 44,
          ),
          const SizedBox(width: 8),
          if (page != null)
            PillButton(
              label: 'Remove page',
              isPrimary: false,
              onPressed: () {
                _repo.deletePage(_notebook!.id, page.id);
                setState(() => _index =
                    (safeIndex - 1).clamp(0, pages.length - 1).toInt());
              },
            )
          else
            const Spacer(),
          const Spacer(),
          PillButton(
            label: 'Pages',
            leadingIcon: LucideIcons.plus,
            isPrimary: true,
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ScannerScreen(notebookId: _notebook!.id),
              ),
            ).then((_) => setState(() {})),
          ),
          const Spacer(),
          PillButton(
            label: '',
            trailingIcon: LucideIcons.chevronRight,
            isPrimary: false,
            disabled: page == null || safeIndex >= pages.length - 1,
            onPressed: () {
              if (page == null) return;
              _repo.movePage(_notebook!.id, page.id, 1);
              setState(() =>
                  _index = (safeIndex + 1).clamp(0, pages.length - 1).toInt());
            },
            width: 44,
          ),
        ],
      ),
    );
  }

  Widget _buildDeleteDialog(
      ThemeData theme, String displayFont, String bodyFont) {
    return Stack(
      children: [
        Container(
          color: Colors.black.withValues(alpha: 0.55),
        ),
        Align(
          alignment: Alignment.bottomCenter,
          child: Container(
            width: double.infinity,
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.ink2,
              borderRadius: BorderRadius.circular(32),
              border: Border.all(color: AppColors.line, width: 1),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Delete this notebook?',
                  style: theme.textTheme.displayMedium!.copyWith(
                    fontFamily: displayFont,
                    fontSize: 28,
                    fontWeight: FontWeight.w600,
                    color: AppColors.cream,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Pages saved on this device will be removed with it.',
                  style: theme.textTheme.bodyMedium!
                      .copyWith(color: AppColors.cream2),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: PillButton(
                        label: 'Keep',
                        isPrimary: false,
                        onPressed: () => setState(() => _confirmDelete = false),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: PillButton(
                        label: 'Delete',
                        isPrimary: true,
                        onPressed: () {
                          _repo.deleteNotebook(_notebook!.id);
                          Navigator.pop(context);
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNotFound(ThemeData theme, String displayFont) {
    return Scaffold(
      backgroundColor: AppColors.deskDeep,
      body: SafeArea(
        child: Center(
          child: Container(
            width: double.infinity,
            constraints: const BoxConstraints(maxWidth: 448),
            decoration: BoxDecoration(
              color: AppColors.ink,
              borderRadius: MediaQuery.of(context).size.width >= 768
                  ? BorderRadius.circular(AppTheme.radiusDevice)
                  : BorderRadius.zero,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'This notebook is gone.',
                  style: theme.textTheme.displayMedium!.copyWith(
                    fontFamily: displayFont,
                    fontSize: 24,
                    color: AppColors.cream,
                  ),
                ),
                const SizedBox(height: 24),
                PillButton(
                  label: 'Back',
                  isPrimary: true,
                  onPressed: () => Navigator.pop(context),
                  width: 160,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
