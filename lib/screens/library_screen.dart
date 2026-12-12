import 'package:flutter/material.dart' hide Tab;
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../models/models.dart';
import '../storage/notebook_repository.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import 'reader_screen.dart';
import 'settings_screen.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  final _repo = NotebookRepository.instance;
  Tab _tab = Tab.recent;
  String _query = '';
  String _subject = 'All';
  bool _creating = false;
  String _title = '';
  String _subjectInput = 'Mathematics';
  final _chipRowKey = GlobalKey();
  final _scrollController = ScrollController();
  ImageProvider? _paperTexture;

  static const _suggested = [
    'Mathematics',
    'Physics',
    'Chemistry',
    'Biology',
    'Literature'
  ];

  @override
  void initState() {
    super.initState();
    _repo.initialize().then((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadPaperTexture(context);
  }

  Future<void> _loadPaperTexture(BuildContext context) async {
    final texture = AssetImage('assets/images/paper.jpg');
    await precacheImage(texture, context);
    if (mounted) {
      setState(() => _paperTexture = texture);
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  List<String> get _subjects => _repo.getAllSubjects();

  List<Notebook> get _visible => _repo.getFiltered(
        tab: _tab,
        query: _query,
        subject: _subject,
      );

  void _openNotebook(String id) {
    _repo.touch(id);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ReaderScreen(notebookId: id),
      ),
    ).then((_) => setState(() {}));
  }

  void _submitCreate() {
    final name = _title.trim();
    if (name.isEmpty) return;
    final id = _repo.createNotebook(
        name, _subjectInput.trim().isEmpty ? 'General' : _subjectInput.trim());
    setState(() {
      _creating = false;
      _title = '';
      _subjectInput = 'Mathematics';
    });
    _openNotebook(id);
  }

  void _openSettings() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const SettingsScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final displayFont = theme.textTheme.displayLarge!.fontFamily!;
    final bodyFont = theme.textTheme.bodyLarge!.fontFamily!;

    if (_repo.spotlightSubject != null && _repo.spotlightSubject != _subject) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        setState(() {
          _subject = _repo.spotlightSubject!;
          if (_tab != Tab.notes) _tab = Tab.notes;
        });
        _scrollToSubjectChip(_repo.spotlightSubject!);
        _repo.clearSpotlight();
      });
    }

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
                          child: _buildContent(theme, displayFont, bodyFont)),
                      _buildBottomNav(theme),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomSheet:
          _creating ? _buildCreateModal(theme, displayFont, bodyFont) : null,
    );
  }

  Widget _buildHeader(ThemeData theme, String displayFont, String bodyFont) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'NoteMirror',
                      style: theme.textTheme.displayLarge!.copyWith(
                        fontFamily: displayFont,
                        fontSize: 36,
                        fontWeight: FontWeight.w600,
                        color: AppColors.cream,
                        height: 1.0,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Flourish(),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => setState(() => _creating = true),
                icon: const Icon(LucideIcons.plus,
                    size: 20, color: AppColors.gold),
                style: IconButton.styleFrom(
                  minimumSize: const Size(44, 44),
                  padding: EdgeInsets.zero,
                  shape: const CircleBorder(),
                  backgroundColor: Colors.transparent,
                  side: const BorderSide(color: AppColors.line, width: 1),
                ),
              ),
            ],
          ),
          if (_tab == Tab.notes) ...[
            const SizedBox(height: 16),
            TextField(
              decoration: InputDecoration(
                hintText: 'Search or filter...',
                prefixIcon: const Icon(LucideIcons.search,
                    size: 16, color: AppColors.goldDim),
                prefixIconConstraints: const BoxConstraints(minWidth: 40),
              ),
              style:
                  theme.textTheme.bodyLarge!.copyWith(color: AppColors.cream),
              onChanged: (v) => setState(() => _query = v),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 40,
              child: ListView.builder(
                key: _chipRowKey,
                scrollDirection: Axis.horizontal,
                controller: _scrollController,
                itemCount: _subjects.length,
                padding: EdgeInsets.zero,
                itemBuilder: (_, i) {
                  final item = _subjects[i];
                  return Padding(
                    padding: EdgeInsets.only(
                        right: i == _subjects.length - 1 ? 0 : 8),
                    child: ChipButton(
                      label: item,
                      selected: item == _subject,
                      onPressed: () => setState(() => _subject = item),
                    ),
                  );
                },
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildContent(ThemeData theme, String displayFont, String bodyFont) {
    if (_visible.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(
            'No notebooks here yet. Start one and scan the first page.',
            style:
                theme.textTheme.bodyMedium!.copyWith(color: AppColors.cream2),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
      itemCount: _visible.length,
      itemBuilder: (_, i) {
        final notebook = _visible[i];
        return Padding(
          padding: EdgeInsets.only(bottom: i == _visible.length - 1 ? 0 : 12),
          child: PaperCard(
            notebook: notebook,
            variant: i % 3,
            onTap: () => _openNotebook(notebook.id),
            paperTexture: _paperTexture,
          ),
        );
      },
    );
  }

  Widget _buildBottomNav(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Flexible(
            child: PillButton(
              label: 'Recent',
              isPrimary: _tab == Tab.recent,
              onPressed: () => setState(() => _tab = Tab.recent),
              width: 110,
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: PillButton(
              label: 'Notes',
              isPrimary: _tab == Tab.notes,
              onPressed: () => setState(() => _tab = Tab.notes),
              width: 110,
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            onPressed: _openSettings,
            icon: const Icon(LucideIcons.settings,
                size: 20, color: AppColors.gold),
            style: IconButton.styleFrom(
              minimumSize: const Size(44, 44),
              padding: EdgeInsets.zero,
              shape: const CircleBorder(),
              backgroundColor: Colors.transparent,
              side: const BorderSide(color: AppColors.line, width: 1),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCreateModal(
      ThemeData theme, String displayFont, String bodyFont) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.ink2,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        border: Border.all(color: AppColors.line, width: 1),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: 20 + MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'New notebook',
                    style: theme.textTheme.displayMedium!.copyWith(
                      fontFamily: displayFont,
                      fontSize: 28,
                      fontWeight: FontWeight.w600,
                      color: AppColors.cream,
                    ),
                  ),
                  IconButton(
                    onPressed: () => setState(() => _creating = false),
                    icon: const Icon(LucideIcons.x, color: AppColors.cream2),
                    style: IconButton.styleFrom(
                      minimumSize: const Size(44, 44),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                autofocus: true,
                decoration: InputDecoration(
                  labelText: 'Name',
                  hintText: 'Mathematics',
                  labelStyle: theme.textTheme.bodySmall!
                      .copyWith(color: AppColors.cream2),
                ),
                style:
                    theme.textTheme.bodyLarge!.copyWith(color: AppColors.cream),
                onChanged: (v) => setState(() => _title = v),
              ),
              const SizedBox(height: 16),
              TextField(
                decoration: InputDecoration(
                  labelText: 'Subject',
                  labelStyle: theme.textTheme.bodySmall!
                      .copyWith(color: AppColors.cream2),
                ),
                style:
                    theme.textTheme.bodyLarge!.copyWith(color: AppColors.cream),
                onChanged: (v) => setState(() => _subjectInput = v),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _suggested
                    .map((item) => ChipButton(
                          label: item,
                          selected: _subjectInput == item,
                          onPressed: () {
                            setState(() {
                              _subjectInput = item;
                              if (_title.trim().isEmpty) _title = item;
                            });
                          },
                        ))
                    .toList(),
              ),
              const SizedBox(height: 20),
              PillButton(
                label: 'Create notebook',
                onPressed: _title.trim().isEmpty ? null : _submitCreate,
                disabled: _title.trim().isEmpty,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _scrollToSubjectChip(String subject) {
    final index = _subjects.indexOf(subject);
    if (index >= 0 && _scrollController.hasClients) {
      final itemWidth = 80.0;
      final targetOffset = index * (itemWidth + 8) -
          _scrollController.position.viewportDimension / 2 +
          itemWidth / 2;
      _scrollController.animateTo(
        targetOffset.clamp(0, _scrollController.position.maxScrollExtent),
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }
}
