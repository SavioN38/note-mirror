import 'package:uuid/uuid.dart';

const _uuid = Uuid();

int? _intValue(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value);
  return null;
}

class Page {
  final String id;
  final String imagePath;
  final int createdAt;

  Page({
    String? id,
    required this.imagePath,
    int? createdAt,
  })  : id = id ?? _uuid.v4(),
        createdAt = createdAt ?? DateTime.now().millisecondsSinceEpoch;

  Map<String, dynamic> toJson() => {
        'id': id,
        'imagePath': imagePath,
        'createdAt': createdAt,
      };

  factory Page.fromJson(Map<String, dynamic> json) {
    final page = Page.tryFromJson(json);
    if (page == null) {
      throw const FormatException('Invalid page record');
    }
    return page;
  }

  static Page? tryFromJson(dynamic value) {
    if (value is! Map) return null;
    final json = Map<String, dynamic>.from(value);
    final id = json['id'];
    final imagePath = json['imagePath'];
    final createdAt = _intValue(json['createdAt']);
    if (id is! String ||
        id.isEmpty ||
        imagePath is! String ||
        imagePath.isEmpty ||
        createdAt == null) {
      return null;
    }
    return Page(id: id, imagePath: imagePath, createdAt: createdAt);
  }

  Page copyWith({String? id, String? imagePath, int? createdAt}) => Page(
        id: id ?? this.id,
        imagePath: imagePath ?? this.imagePath,
        createdAt: createdAt ?? this.createdAt,
      );
}

class Notebook {
  final String id;
  final String title;
  final String subject;
  final int createdAt;
  final int updatedAt;
  final int openedAt;
  final List<Page> pages;

  Notebook({
    String? id,
    required this.title,
    required this.subject,
    int? createdAt,
    int? updatedAt,
    int? openedAt,
    List<Page>? pages,
  })  : id = id ?? _uuid.v4(),
        createdAt = createdAt ?? DateTime.now().millisecondsSinceEpoch,
        updatedAt = updatedAt ?? DateTime.now().millisecondsSinceEpoch,
        openedAt = openedAt ?? DateTime.now().millisecondsSinceEpoch,
        pages = pages ?? [];

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'subject': subject,
        'createdAt': createdAt,
        'updatedAt': updatedAt,
        'openedAt': openedAt,
        'pages': pages.map((p) => p.toJson()).toList(),
      };

  factory Notebook.fromJson(Map<String, dynamic> json) {
    final notebook = Notebook.tryFromJson(json);
    if (notebook == null) {
      throw const FormatException('Invalid notebook record');
    }
    return notebook;
  }

  static Notebook? tryFromJson(dynamic value) {
    if (value is! Map) return null;
    final json = Map<String, dynamic>.from(value);
    final id = json['id'];
    final title = json['title'];
    final subject = json['subject'];
    final createdAt = _intValue(json['createdAt']);
    final updatedAt = _intValue(json['updatedAt']);
    final openedAt = _intValue(json['openedAt']);
    final rawPages = json['pages'];
    if (id is! String ||
        id.isEmpty ||
        title is! String ||
        subject is! String ||
        createdAt == null ||
        updatedAt == null ||
        openedAt == null ||
        rawPages is! List) {
      return null;
    }

    final pages = rawPages
        .map(Page.tryFromJson)
        .whereType<Page>()
        .toList(growable: false);
    return Notebook(
      id: id,
      title: title,
      subject: subject,
      createdAt: createdAt,
      updatedAt: updatedAt,
      openedAt: openedAt,
      pages: pages,
    );
  }

  Notebook copyWith({
    String? id,
    String? title,
    String? subject,
    int? createdAt,
    int? updatedAt,
    int? openedAt,
    List<Page>? pages,
  }) =>
      Notebook(
        id: id ?? this.id,
        title: title ?? this.title,
        subject: subject ?? this.subject,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        openedAt: openedAt ?? this.openedAt,
        pages: pages ?? this.pages,
      );
}

enum Tab { recent, notes }

enum ScreenName { library, reader, scanner }

class ScreenState {
  final ScreenName name;
  final String? notebookId;

  const ScreenState.library()
      : name = ScreenName.library,
        notebookId = null;
  const ScreenState.reader(this.notebookId) : name = ScreenName.reader;
  const ScreenState.scanner(this.notebookId) : name = ScreenName.scanner;
}
