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
      'createdAt': 1325548800000, // 1924-10-24
      'updatedAt': 1325548800000,
      'openedAt': 1325548800000,
      'pages': [],
    },
    {
      'id': 'seed-ink',
      'title': 'A Study in Ink & Shadows',
      'subject': 'Art',
      'createdAt': 1325289600000, // 1924-10-21
      'updatedAt': 1325289600000,
      'openedAt': 1325289600000,
      'pages': [],
    },
    {
      'id': 'seed-night',
      'title': 'Nightfall Journal',
      'subject': 'Journal',
      'createdAt': 1324684800000, // 1924-10-15
      'updatedAt': 1324684800000,
      'openedAt': 1324684800000,
      'pages': [],
    },
    {
      'id': 'seed-frag',
      'title': 'Fragments of Memory',
      'subject': 'Literature',
      'createdAt': 1324080000000, // 1924-10-08
      'updatedAt': 1324080000000,
      'openedAt': 1324080000000,
      'pages': [],
    },
    {
      'id': 'seed-draft',
      'title': 'Draft of Chapter III',
      'subject': 'Literature',
      'createdAt': 1325548800000, // 1924-10-24
      'updatedAt': 1325548800000,
      'openedAt': 1325462400000, // 1924-10-23
      'pages': [],
    },
    {
      'id': 'seed-phil',
      'title': 'Philosophical Fragments',
      'subject': 'Philosophy',
      'createdAt': 1324944000000, // 1924-10-18
      'updatedAt': 1324944000000,
      'openedAt': 1324944000000,
      'pages': [],
    },
    {
      'id': 'seed-autumn',
      'title': 'Autumn Reflections',
      'subject': 'Journal',
      'createdAt': 1324684800000, // 1924-10-15
      'updatedAt': 1324684800000,
      'openedAt': 1324598400000, // 1924-10-14
      'pages': [],
    },
    {
      'id': 'seed-dream',
      'title': 'Dream Log',
      'subject': 'Journal',
      'createdAt': 1324339200000, // 1924-10-12
      'updatedAt': 1324339200000,
      'openedAt': 1324339200000,
      'pages': [],
    },
    {
      'id': 'seed-inkwell',
      'title': 'The Inkwell Notes',
      'subject': 'Notes',
      'createdAt': 1324080000000, // 1924-10-08
      'updatedAt': 1324080000000,
      'openedAt': 1323993600000, // 1924-10-07
      'pages': [],
    },
  ];

  Future<void> initialize() async {
    if (_initialized) return;

    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_storageKey);
    _spotlightSubject = prefs.getString(_spotlightKey);

    if (jsonString != null && jsonString.isNotEmpty) {
      try {
        final List<dynamic> decoded = jsonDecode(jsonString);
        _notebooks = decoded
            .map((e) => Notebook.fromJson(e as Map<String, dynamic>))
            .toList();
      } catch (_) {
        _notebooks = _seedData.map((e) => Notebook.fromJson(e)).toList();
        await _save();
      }
    } else {
      _notebooks = _seedData.map((e) => Notebook.fromJson(e)).toList();
      await _save();
    }

    // Migrate old base64 images to files
    await _migrateImages();

    _initialized = true;
  }

  Future<void> _migrateImages() async {
    final pagesDir = await _getPagesDirectory();
    if (!await pagesDir.exists()) {
      await pagesDir.create(recursive: true);
    }

    for (final notebook in _notebooks) {
      for (final page in notebook.pages) {
        if (page.imagePath.startsWith('data:')) {
          // Old base64 format - save as file
          // Check if it's an image data URI by checking the prefix
          if (page.imagePath.startsWith('data:image/')) {
            // Extract base64 from data URI
            final base64Str = page.imagePath.split(',').last;
            final bytes = base64Decode(base64Str);
            final file = File('${pagesDir.path}/${page.id}.jpg');
            await file.writeAsBytes(bytes);
            // Update path
            final index = notebook.pages.indexOf(page);
            if (index >= 0) {
              notebook.pages[index] = page.copyWith(imagePath: file.path);
            }
          }
        }
      }
    }
    await _save();
  }

  Future<Directory> _getPagesDirectory() async {
    final appDir = await getApplicationDocumentsDirectory();
    return Directory('${appDir.path}/pages');
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        _storageKey, jsonEncode(_notebooks.map((n) => n.toJson()).toList()));
    if (_spotlightSubject != null) {
      await prefs.setString(_spotlightKey, _spotlightSubject!);
    } else {
      await prefs.remove(_spotlightKey);
    }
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
    _save();
    return notebook.id;
  }

  void clearSpotlight() {
    _spotlightSubject = null;
    _save();
  }

  void touch(String notebookId) {
    final index = _notebooks.indexWhere((n) => n.id == notebookId);
    if (index >= 0) {
      _notebooks[index] = _notebooks[index]
          .copyWith(openedAt: DateTime.now().millisecondsSinceEpoch);
      _save();
    }
  }

  void addPages(String notebookId, List<String> imagePaths) {
    final index = _notebooks.indexWhere((n) => n.id == notebookId);
    if (index >= 0) {
      final now = DateTime.now().millisecondsSinceEpoch;
      final newPages = imagePaths
          .asMap()
          .entries
          .map((e) => Page(
                imagePath: e.value,
                createdAt: now + e.key,
              ))
          .toList();
      final updatedPages = [..._notebooks[index].pages, ...newPages];
      _notebooks[index] = _notebooks[index].copyWith(
        pages: updatedPages,
        updatedAt: now,
        openedAt: now,
      );
      _save();
    }
  }

  void deletePage(String notebookId, String pageId) {
    final index = _notebooks.indexWhere((n) => n.id == notebookId);
    if (index >= 0) {
      final page = _notebooks[index].pages.firstWhere((p) => p.id == pageId,
          orElse: () => throw StateError('Page not found'));
      _deletePageFile(page.imagePath);
      final updatedPages =
          _notebooks[index].pages.where((p) => p.id != pageId).toList();
      _notebooks[index] = _notebooks[index].copyWith(
        pages: updatedPages,
        updatedAt: DateTime.now().millisecondsSinceEpoch,
      );
      _save();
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
        _save();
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
      _save();
    }
  }

  void deleteNotebook(String notebookId) {
    final index = _notebooks.indexWhere((n) => n.id == notebookId);
    if (index >= 0) {
      // Delete all page files
      for (final page in _notebooks[index].pages) {
        _deletePageFile(page.imagePath);
      }
      _notebooks.removeAt(index);
      _save();
    }
  }

  Future<void> _deletePageFile(String path) async {
    try {
      final file = File(path);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {
      // Ignore errors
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

    if (subject != 'All') {
      list = list.where((n) => n.subject == subject).toList();
    }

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
