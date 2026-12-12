import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:path_provider/path_provider.dart';
import '../engine/perspective_scanner.dart';
import '../models/models.dart';
import '../storage/notebook_repository.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class ScannerScreen extends StatefulWidget {
  final String notebookId;

  const ScannerScreen({super.key, required this.notebookId});

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen> {
  final _repo = NotebookRepository.instance;
  final _picker = ImagePicker();
  final _stageKey = GlobalKey();

  Notebook? get _notebook {
    try {
      return _repo.notebooks.firstWhere((n) => n.id == widget.notebookId);
    } catch (_) {
      return null;
    }
  }

  bool _cameraError = false;
  String? _cameraErrorMsg;
  bool _showCamera = true;

  _Shot? _shot;
  Enhance _enhance = Enhance.defaults;
  final List<String> _batch = [];
  bool _busy = false;
  int? _dragIndex;
  String? _currentSourcePath;

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> _capturePhoto() async {
    try {
      final file = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: PerspectiveScanner.maxEdge.toDouble(),
        maxHeight: PerspectiveScanner.maxEdge.toDouble(),
        imageQuality: 85,
      );
      if (file != null) {
        final result = await PerspectiveScanner.readAndCorrectExif(file.path);
        setState(() {
          _showCamera = false;
          _shot = _Shot(
            source: result.bytes,
            corners: PerspectiveScanner.defaultCorners
                .map((p) => Point(x: p.x, y: p.y))
                .toList(),
          );
          _currentSourcePath = file.path;
          _cameraError = false;
        });
      }
    } on Exception catch (e) {
      setState(() {
        _cameraError = true;
        _cameraErrorMsg = _getUserFriendlyError(e);
      });
    } catch (e) {
      setState(() {
        _cameraError = true;
        _cameraErrorMsg = 'Camera error: ${e.toString()}';
      });
    }
  }

  Future<void> _pickFromGallery() async {
    try {
      final file = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: PerspectiveScanner.maxEdge.toDouble(),
        maxHeight: PerspectiveScanner.maxEdge.toDouble(),
        imageQuality: 85,
      );
      if (file != null) {
        final result = await PerspectiveScanner.readAndCorrectExif(file.path);
        setState(() {
          _showCamera = false;
          _shot = _Shot(
            source: result.bytes,
            corners: PerspectiveScanner.defaultCorners
                .map((p) => Point(x: p.x, y: p.y))
                .toList(),
          );
          _currentSourcePath = file.path;
        });
      }
    } on Exception catch (e) {
      setState(() {
        _cameraError = true;
        _cameraErrorMsg = _getUserFriendlyError(e);
      });
    } catch (e) {
      setState(() {
        _cameraError = true;
        _cameraErrorMsg = 'Could not read that image';
      });
    }
  }

  String _getUserFriendlyError(Exception e) {
    final msg = e.toString().toLowerCase();
    if (msg.contains('permission') || msg.contains('denied')) {
      return 'Permission denied. Please grant access in Settings.';
    }
    if (msg.contains('cancel') || msg.contains('cancelled')) {
      return 'Selection cancelled';
    }
    if (msg.contains('not found') || msg.contains('no such file')) {
      return 'Image file not found';
    }
    if (msg.contains('zero') || msg.contains('empty')) {
      return 'Empty image file';
    }
    return 'Error: ${e.toString()}';
  }

  Future<void> _useSample() async {
    try {
      final pagesDir = await _getPagesDirectory();
      final outputPath =
          '${pagesDir.path}/sample_${DateTime.now().millisecondsSinceEpoch}.jpg';
      await PerspectiveScanner.generateSamplePage(
        title: _notebook?.title ?? 'Notebook',
        outputPath: outputPath,
      );
      final bytes = await File(outputPath).readAsBytes();
      setState(() {
        _showCamera = false;
        _shot = _Shot(
          source: bytes,
          corners: PerspectiveScanner.defaultCorners
              .map((p) => Point(x: p.x, y: p.y))
              .toList(),
        );
        _currentSourcePath = outputPath;
      });
    } catch (e) {
      setState(() {
        _cameraError = true;
        _cameraErrorMsg = 'Failed to generate sample page';
      });
    }
  }

  Future<Directory> _getPagesDirectory() async {
    final appDir = await getApplicationDocumentsDirectory();
    final dir = Directory('${appDir.path}/pages');
    if (!await dir.exists()) await dir.create(recursive: true);
    final tempDir = Directory('${dir.path}/temp');
    if (!await tempDir.exists()) await tempDir.create(recursive: true);
    return dir;
  }

  void _moveCorner(Offset localPosition) {
    if (_dragIndex == null || _shot == null) return;
    final renderBox =
        _stageKey.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox == null) return;

    final size = renderBox.size;
    final x = (localPosition.dx / size.width).clamp(0.02, 0.98);
    final y = (localPosition.dy / size.height).clamp(0.02, 0.98);

    setState(() {
      final corners = List<Point>.from(_shot!.corners);
      corners[_dragIndex!] = Point(x: x, y: y);
      _shot = _Shot(source: _shot!.source, corners: corners);
    });
  }

  Future<void> _commitShot() async {
    if (_shot == null || _busy || _currentSourcePath == null) return;
    setState(() => _busy = true);

    try {
      final pagesDir = await _getPagesDirectory();
      final outputPath =
          '${pagesDir.path}/page_${DateTime.now().millisecondsSinceEpoch}.jpg';

      final tempDir = Directory('${pagesDir.path}/temp');
      if (!await tempDir.exists()) await tempDir.create(recursive: true);
      final tempPath =
          '${tempDir.path}/capture_${DateTime.now().millisecondsSinceEpoch}.jpg';
      await File(tempPath).writeAsBytes(_shot!.source);

      try {
        final resultPath = await PerspectiveScanner.warpAndEnhance(
          inputPath: tempPath,
          corners: _shot!.corners,
          enhance: _enhance,
          outputPath: outputPath,
        );

        if (!mounted) return;
        setState(() {
          _batch.add(resultPath);
          _shot = null;
          _currentSourcePath = null;
        });
      } finally {
        final tempFile = File(tempPath);
        if (await tempFile.exists()) await tempFile.delete();
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _cameraError = true;
        _cameraErrorMsg = 'Processing failed: ${e.toString()}';
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _saveBatch() {
    if (_notebook == null || _batch.isEmpty) return;
    _repo.addPages(_notebook!.id, _batch);
    Navigator.pop(context);
  }

  void _retake() {
    setState(() {
      _shot = null;
      _currentSourcePath = null;
      _showCamera = true;
    });
  }

  void _removeFromBatch(int index) {
    setState(() {
      _batch.removeAt(index);
    });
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
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: _showCamera
                              ? _buildCameraView(theme)
                              : _buildEditorView(theme, displayFont, bodyFont),
                        ),
                      ),
                      _buildBottomActions(theme),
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
                  'Scan pages',
                  style: theme.textTheme.displayMedium!.copyWith(
                    fontFamily: displayFont,
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                    color: AppColors.cream,
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _notebook?.title ?? '',
                  style: theme.textTheme.bodySmall!
                      .copyWith(color: AppColors.cream2),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCameraView(ThemeData theme) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(32),
      ),
      child: Stack(
        children: [
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  LucideIcons.camera,
                  size: 64,
                  color: AppColors.cream2.withValues(alpha: 0.5),
                ),
                const SizedBox(height: 16),
                Text(
                  'Tap to capture',
                  style: theme.textTheme.bodyMedium!
                      .copyWith(color: AppColors.cream2),
                ),
              ],
            ),
          ),
          if (_cameraError)
            Positioned(
              bottom: 16,
              left: 16,
              right: 16,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.ink.withValues(alpha: 0.8),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  _cameraErrorMsg ?? 'Camera error',
                  style: theme.textTheme.bodySmall!
                      .copyWith(color: AppColors.cream),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildEditorView(
      ThemeData theme, String displayFont, String bodyFont) {
    if (_shot == null) return const SizedBox();

    return Column(
      children: [
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return GestureDetector(
                key: _stageKey,
                onPanStart: (details) {
                  if (_shot == null) return;
                  final renderBox = _stageKey.currentContext?.findRenderObject()
                      as RenderBox?;
                  if (renderBox == null) return;
                  final local = renderBox.globalToLocal(details.globalPosition);
                  _checkCornerHit(local);
                },
                onPanUpdate: (details) {
                  if (_dragIndex == null) return;
                  final renderBox = _stageKey.currentContext?.findRenderObject()
                      as RenderBox?;
                  if (renderBox == null) return;
                  final local = renderBox.globalToLocal(details.globalPosition);
                  _moveCorner(local);
                },
                onPanEnd: (_) => setState(() => _dragIndex = null),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.black,
                    borderRadius: BorderRadius.circular(32),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(32),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        ColorFiltered(
                          colorFilter: ColorFilter.matrix(_getColorMatrix()),
                          child: Image.memory(
                            _shot!.source,
                            fit: BoxFit.contain,
                            gaplessPlayback: true,
                          ),
                        ),
                        CustomPaint(
                          painter: _CropPolygonPainter(corners: _shot!.corners),
                        ),
                        ..._shot!.corners.asMap().entries.map((entry) {
                          final i = entry.key;
                          final p = entry.value;
                          return Positioned(
                            left: p.x * constraints.maxWidth - 20,
                            top: p.y * constraints.maxHeight - 20,
                            child: GestureDetector(
                              onPanStart: (_) => setState(() => _dragIndex = i),
                              onPanUpdate: (details) {
                                if (_dragIndex != i) return;
                                final renderBox = _stageKey.currentContext
                                    ?.findRenderObject() as RenderBox?;
                                if (renderBox == null) return;
                                final local = renderBox
                                    .globalToLocal(details.globalPosition);
                                _moveCorner(local);
                              },
                              onPanEnd: (_) =>
                                  setState(() => _dragIndex = null),
                              child: Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: AppColors.gold,
                                  border: Border.all(
                                      color: AppColors.cream, width: 2),
                                ),
                              ),
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        if (_shot != null) ...[
          const SizedBox(height: 12),
          _buildSliders(theme),
        ],
        if (_batch.isNotEmpty) ...[
          const SizedBox(height: 12),
          _buildBatchPreview(theme),
        ],
      ],
    );
  }

  List<double> _getColorMatrix() {
    final c = _enhance.contrast;
    final b = _enhance.brightness;
    return [
      c,
      0,
      0,
      0,
      (b - 1) * 255 * 0.5,
      0,
      c,
      0,
      0,
      (b - 1) * 255 * 0.5,
      0,
      0,
      c,
      0,
      (b - 1) * 255 * 0.5,
      0,
      0,
      0,
      1,
      0,
    ];
  }

  void _checkCornerHit(Offset local) {
    if (_shot == null) return;
    final renderBox =
        _stageKey.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox == null) return;
    final size = renderBox.size;

    for (int i = 0; i < _shot!.corners.length; i++) {
      final p = _shot!.corners[i];
      final dx = local.dx - p.x * size.width;
      final dy = local.dy - p.y * size.height;
      if (dx * dx + dy * dy < 400) {
        setState(() => _dragIndex = i);
        break;
      }
    }
  }

  Widget _buildSliders(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        children: [
          _buildSlider(theme, 'Contrast', _enhance.contrast, 0.8, 1.7, 0.02,
              (v) => setState(() => _enhance = _enhance.copyWith(contrast: v))),
          _buildSlider(
              theme,
              'Light',
              _enhance.brightness,
              0.85,
              1.3,
              0.02,
              (v) =>
                  setState(() => _enhance = _enhance.copyWith(brightness: v))),
          _buildSlider(theme, 'Shadows', _enhance.shadow, 0, 70, 1,
              (v) => setState(() => _enhance = _enhance.copyWith(shadow: v))),
        ],
      ),
    );
  }

  Widget _buildSlider(ThemeData theme, String label, double value, double min,
      double max, double step, ValueChanged<double> onChanged) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style:
                  theme.textTheme.bodySmall!.copyWith(color: AppColors.cream2)),
          const SizedBox(height: 4),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: AppColors.gold,
              inactiveTrackColor: AppColors.line,
              thumbColor: AppColors.cream,
              overlayColor: AppColors.gold.withValues(alpha: 0.2),
              trackHeight: 2,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
            ),
            child: Slider(
              value: value,
              min: min,
              max: max,
              divisions: ((max - min) / step).round(),
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBatchPreview(ThemeData theme) {
    return SizedBox(
      height: 64,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _batch.length,
        itemBuilder: (_, i) {
          return Container(
            width: 48,
            margin: const EdgeInsets.only(right: 8),
            child: Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.file(
                    File(_batch[i]),
                    fit: BoxFit.cover,
                    width: 48,
                    height: 64,
                  ),
                ),
                Positioned(
                  top: -4,
                  right: -4,
                  child: GestureDetector(
                    onTap: () => _removeFromBatch(i),
                    child: Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.ink,
                      ),
                      child: const Center(
                        child: Text('x',
                            style: TextStyle(
                                color: AppColors.cream2, fontSize: 12)),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildBottomActions(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          if (_showCamera) ...[
            PillButton(
              label: 'Capture',
              isPrimary: true,
              onPressed: _capturePhoto,
            ),
            PillButton(
              label: 'Upload',
              leadingIcon: LucideIcons.imagePlus,
              isPrimary: false,
              onPressed: _pickFromGallery,
            ),
            PillButton(
              label: 'Sample page',
              isPrimary: false,
              onPressed: _useSample,
            ),
          ],
          if (!_showCamera && _shot != null) ...[
            PillButton(
              label: 'Retake',
              isPrimary: false,
              disabled: _busy,
              onPressed: _retake,
            ),
            PillButton(
              label: _busy ? 'Straightening...' : 'Add to batch',
              isPrimary: true,
              disabled: _busy,
              onPressed: _commitShot,
            ),
          ],
          if (_batch.isNotEmpty)
            PillButton(
              label: 'Save ${_batch.length} to book',
              isPrimary: true,
              onPressed: _saveBatch,
            ),
        ],
      ),
    );
  }
}

class _Shot {
  final Uint8List source;
  final List<Point> corners;

  _Shot({required this.source, required this.corners});
}

class _CropPolygonPainter extends CustomPainter {
  final List<Point> corners;

  _CropPolygonPainter({required this.corners});

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path();
    for (int i = 0; i < corners.length; i++) {
      final p = corners[i];
      final x = p.x * size.width;
      final y = p.y * size.height;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();

    final fillPaint = Paint()
      ..color = AppColors.gold.withValues(alpha: 0.15)
      ..style = PaintingStyle.fill;
    canvas.drawPath(path, fillPaint);

    final strokePaint = Paint()
      ..color = AppColors.gold
      ..strokeWidth = 0.6 * math.max(size.width, size.height) / 400
      ..style = PaintingStyle.stroke;
    canvas.drawPath(path, strokePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return oldDelegate is _CropPolygonPainter && oldDelegate.corners != corners;
  }
}
