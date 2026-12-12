import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/models.dart';

class NotebookRepository {
  NotebookRepository._();
  static final NotebookRepository instance = NotebookRepository._();

  List<Notebook> _notebooks = [];
  String? _spotlightSubject;
  bool _initialized = false;
  Future<void>? _initialization;
  Future<void> _writeQueue = Future<void>.value();

  List<Notebook> get notebooks => List.unmodifiable(_notebooks);
  String? get spotlightSubject => _spotlightSubject;
  bool get isInitialized => _initialized;

  static const _storageKey = 'notemirror_notebooks';
  static const _spotlightKey = 'notemirror_spotlight';

  final List<Map<String, dynamic>> _seedData = [
    {
      'id': 'seed-oak',
      'title': 'The Shadow of the Oak',
      'subject': 'Literature',
      'createdAt': -1426032000000, // 1924-10-24
      'updatedAt': -1426032000000,
      'openedAt': -1426032000000,
      'pages': [],
    },
    {
      'id': 'seed-ink',
      'title': 'A Study in Ink & Shadows',
      'subject': 'Art',
      'createdAt': -1426291200000, // 1924-10-21
      'updatedAt': -1426291200000,
      'openedAt': -1426291200000,
      'pages': [],
    },
    {
      'id': 'seed-night',
      'title': 'Nightfall Journal',
      'subject': 'Journal',
      'createdAt': -1426809600000, // 1924-10-15
      'updatedAt': -1426809600000,
      'openedAt': -1426809600000,
      'pages': [],
    },
    {
      'id': 'seed-frag',
      'title': 'Fragments of Memory',
      'subject': 'Literature',
      'createdAt': -1427414400000, // 1924-10-08
      'updatedAt': -1427414400000,
      'openedAt': -1427414400000,
      'pages': [],
    },
    {
      'id': 'seed-draft',
      'title': 'Draft of Chapter III',
      'subject': 'Literature',
      'createdAt': -1426032000000, // 1924-10-24
      'updatedAt': -1426032000000,
      'openedAt': -1426118400000, // 1924-10-23
      'pages': [],
    },
    {
      'id': 'seed-phil',
      'title': 'Philosophical Fragments',
      'subject': 'Philosophy',
      'createdAt': -1426550400000, // 1924-10-18
      'updatedAt': -1426550400000,
      'openedAt': -1426550400000,
      'pages': [],
    },
    {
      'id': 'seed-autumn',
      'title': 'Autumn Reflections',
      'subject': 'Journal',
      'createdAt': -1426809600000, // 1924-10-15
      'updatedAt': -1426809600000,
      'openedAt': -1426896000000, // 1924-10-14
      'pages': [],
    },
    {
      'id': 'seed-dream',
      'title': 'Dream Log',
      'subject': 'Journal',
      'createdAt': -1427068800000, // 1924-10-12
      'updatedAt': -1427068800000,
      'openedAt': -1427068800000,
      'pages': [],
    },
    {
      'id': 'seed-inkwell',
      'title': 'The Inkwell Notes',
      'subject': 'Notes',
      'createdAt': -1427414400000, // 1924-10-08
      'updatedAt': -1427414400000,
      'openedAt': -1427500800000, // 1924-10-07
      'pages': [],
    },
  ];

  Future<void> initialize() => _initialization ??= _initialize();

  Future<void> _initialize() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_storageKey);
    _spotlightSubject = prefs.getString(_spotlightKey);

    var shouldSave = false;
    if (jsonString != null && jsonString.isNotEmpty) {
      try {
        final decoded = jsonDecode(jsonString);
        if (decoded is List) {
          _notebooks =
              decoded.map(Notebook.tryFromJson).whereType<Notebook>().toList();
          shouldSave = _notebooks.length != decoded.length;
        }
      } catch (_) {
        _notebooks = [];
      }
    }

    if (_notebooks.isEmpty) {
      _notebooks = _seedData.map(Notebook.fromJson).toList();
      shouldSave = true;
    }

    final migrated = await _migrateImages();
    if (shouldSave || migrated) await _saveNow();
    _initialized = true;
  }

  Future<bool> _migrateImages() async {
    final pagesDir = await _getPagesDirectory();
    if (!await pagesDir.exists()) await pagesDir.create(recursive: true);

    var changed = false;
    for (var notebookIndex = 0;
        notebookIndex < _notebooks.length;
        notebookIndex++) {
      final notebook = _notebooks[notebookIndex];
      final pages = <Page>[];
      var notebookChanged = false;
      for (final page in notebook.pages) {
        var migratedPage = page;
        if (page.imagePath.startsWith('data:image/')) {
          final comma = page.imagePath.indexOf(',');
          final header = comma >= 0 ? page.imagePath.substring(0, comma) : '';
          final payload = comma >= 0 ? page.imagePath.substring(comma + 1) : '';
          if (header.contains(';base64') && payload.isNotEmpty) {
            try {
              final file = File('${pagesDir.path}/${page.id}.jpg');
              await file.writeAsBytes(base64Decode(payload), flush: true);
              migratedPage = page.copyWith(imagePath: file.path);
              changed = true;
              notebookChanged = true;
            } on FormatException {
              // Keep an unparseable legacy URI rather than deleting user data.
            } on IOException {
              // Keep the URI if the file-backed migration cannot be written.
            }
          }
        }

        if (_isManagedPagePath(migratedPage.imagePath, pagesDir.path) &&
            !await File(migratedPage.imagePath).exists()) {
          changed = true;
          notebookChanged = true;
          continue;
        }
        pages.add(migratedPage);
      }
      if (notebookChanged) {
        _notebooks[notebookIndex] = notebook.copyWith(pages: pages);
      }
    }

    final referenced = _notebooks
        .expand((notebook) => notebook.pages)
        .map((page) => File(page.imagePath).absolute.path)
        .toSet();
    try {
      await for (final entity in pagesDir.list()) {
        if (entity is File && !referenced.contains(entity.absolute.path)) {
          await entity.delete();
          changed = true;
        }
      }
    } on IOException {
      // Cleanup is best effort and must not prevent loading notebooks.
    }
    return changed;
  }

  bool _isManagedPagePath(String path, String pagesPath) {
    final absolute = File(path).absolute.path;
    final directory = Directory(pagesPath).absolute.path;
    return absolute.startsWith('$directory${Platform.pathSeparator}');
  }

  Future<Directory> _getPagesDirectory() async {
    final appDir = await getApplicationDocumentsDirectory();
    return Directory('${appDir.path}/pages');
  }

  Future<void> _saveNow() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _storageKey,
      jsonEncode(_notebooks.map((n) => n.toJson()).toList()),
    );
    if (_spotlightSubject != null) {
      await prefs.setString(_spotlightKey, _spotlightSubject!);
    } else {
      await prefs.remove(_spotlightKey);
    }
  }

  Future<void> _queueSave() {
    final operation = _writeQueue.then((_) => _saveNow());
    _writeQueue = operation.catchError((_) {});
    return _writeQueue;
  }

  String createNotebook(String title, String subject) {
    final now = DateTime.now().millisecondsSinceEpoch;
    final name = subject.trim().isEmpty ? 'General' : subject.trim();
    final notebook = Notebook(
      title: title.trim(),
      subject: name,
      createdAt: now,
      updatedAt: now,
      openedAt: now,
    );
    _notebooks.insert(0, notebook);
    _spotlightSubject = name;
    _queueSave();
    return notebook.id;
  }

  void clearSpotlight() {
    _spotlightSubject = null;
    _queueSave();
  }

  void touch(String notebookId) {
    final index = _notebooks.indexWhere((n) => n.id == notebookId);
    if (index >= 0) {
      _notebooks[index] = _notebooks[index]
          .copyWith(openedAt: DateTime.now().millisecondsSinceEpoch);
      _queueSave();
    }
  }

  void addPages(String notebookId, List<String> imagePaths) {
    final index = _notebooks.indexWhere((n) => n.id == notebookId);
    if (index >= 0) {
      final now = DateTime.now().millisecondsSinceEpoch;
      final newPages = imagePaths
          .asMap()
          .entries
          .map((e) => Page(imagePath: e.value, createdAt: now + e.key))
          .toList();
      _notebooks[index] = _notebooks[index].copyWith(
        pages: [..._notebooks[index].pages, ...newPages],
        updatedAt: now,
        openedAt: now,
      );
      _queueSave();
    }
  }

  void deletePage(String notebookId, String pageId) {
    final index = _notebooks.indexWhere((n) => n.id == notebookId);
    if (index >= 0) {
      final page = _notebooks[index].pages.firstWhere(
            (p) => p.id == pageId,
            orElse: () => throw StateError('Page not found'),
          );
      _deletePageFile(page.imagePath);
      _notebooks[index] = _notebooks[index].copyWith(
        pages: _notebooks[index].pages.where((p) => p.id != pageId).toList(),
        updatedAt: DateTime.now().millisecondsSinceEpoch,
      );
      _queueSave();
    }
  }

  void movePage(String notebookId, String pageId, int dir) {
    final index = _notebooks.indexWhere((n) => n.id == notebookId);
    if (index >= 0) {
      final pages = List<Page>.from(_notebooks[index].pages);
      final i = pages.indexWhere((p) => p.id == pageId);
      final j = i + dir;
      if (i >= 0 && j >= 0 && j < pages.length) {
        final item = pages.removeAt(i);
        pages.insert(j, item);
        _notebooks[index] = _notebooks[index].copyWith(
          pages: pages,
          updatedAt: DateTime.now().millisecondsSinceEpoch,
        );
        _queueSave();
      }
    }
  }

  void renameNotebook(String notebookId, String title) {
    final index = _notebooks.indexWhere((n) => n.id == notebookId);
    if (index >= 0) {
      _notebooks[index] = _notebooks[index].copyWith(
        title: title.trim().isEmpty ? _notebooks[index].title : title.trim(),
        updatedAt: DateTime.now().millisecondsSinceEpoch,
      );
      _queueSave();
    }
  }

  void deleteNotebook(String notebookId) {
    final index = _notebooks.indexWhere((n) => n.id == notebookId);
    if (index >= 0) {
      for (final page in _notebooks[index].pages) {
        _deletePageFile(page.imagePath);
      }
      _notebooks.removeAt(index);
      _queueSave();
    }
  }

  Future<void> _deletePageFile(String path) async {
    try {
      final file = File(path);
      if (await file.exists()) await file.delete();
    } catch (_) {
      // File cleanup is best effort; metadata persistence remains authoritative.
    }
  }

  List<Notebook> getRecent({int limit = 8}) {
    final sorted = List<Notebook>.from(_notebooks);
    sorted.sort((a, b) => b.openedAt.compareTo(a.openedAt));
    return sorted.take(limit).toList();
  }

  List<String> getAllSubjects() {
    final set = _notebooks.map((n) => n.subject).toSet();
    return ['All', ...set];
  }

  List<Notebook> getFiltered({
    required Tab tab,
    required String query,
    required String subject,
  }) {
    var list = List<Notebook>.from(_notebooks);
    if (tab == Tab.recent) {
      list.sort((a, b) => b.openedAt.compareTo(a.openedAt));
      return list.take(8).toList();
    }
    if (subject != 'All')
      list = list.where((n) => n.subject == subject).toList();
    if (query.isNotEmpty) {
      final q = query.toLowerCase();
      list = list
          .where((n) =>
              n.title.toLowerCase().contains(q) ||
              n.subject.toLowerCase().contains(q))
          .toList();
    }
    list.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return list;
  }
}
