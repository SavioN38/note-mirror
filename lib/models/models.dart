import 'package:uuid/uuid.dart';

const _uuid = Uuid();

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

  factory Page.fromJson(Map<String, dynamic> json) => Page(
        id: json['id'] as String,
        imagePath: json['imagePath'] as String,
        createdAt: json['createdAt'] as int,
      );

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

  factory Notebook.fromJson(Map<String, dynamic> json) => Notebook(
        id: json['id'] as String,
        title: json['title'] as String,
        subject: json['subject'] as String,
        createdAt: json['createdAt'] as int,
        updatedAt: json['updatedAt'] as int,
        openedAt: json['openedAt'] as int,
        pages: (json['pages'] as List).map((p) => Page.fromJson(p)).toList(),
      );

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
