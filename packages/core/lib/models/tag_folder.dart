import 'model_annotations.dart';
import 'tag.dart';

part 'tag_folder.model.g.dart';

/// Groups related tags in the tag dialogs; a tag sits in at most one folder.
@generateCopyWith
class TagFolder with _$TagFolderCopyWith {
  const TagFolder({
    required this.id,
    required this.name,
    required this.createdAt,
    this.color,
    this.sortOrder = 0,
    this.collapsed = false,
  });

  factory TagFolder.fromDb(Map<String, dynamic> row) {
    return TagFolder(
      id: row['id'] as int,
      name: row['name'] as String,
      color: row['color'] as int?,
      sortOrder: row['sort_order'] as int? ?? 0,
      collapsed: (row['collapsed'] as int? ?? 0) != 0,
      createdAt: row['created_at'] as int,
    );
  }

  final int id;

  /// Unique app-wide, case-insensitively in Dart.
  final String name;

  /// ARGB int.
  @Clearable()
  final int? color;

  final int sortOrder;

  /// Shared by every tag dialog, so it lives with the folder.
  final bool collapsed;

  /// Unix timestamp in seconds.
  final int createdAt;

  Map<String, dynamic> toDb() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'color': color,
      'sort_order': sortOrder,
      'collapsed': collapsed ? 1 : 0,
      'created_at': createdAt,
    };
  }

  // Order travels as list order and `collapsed` is view state, so neither is
  // written.
  Map<String, dynamic> toExport() {
    return <String, dynamic>{'name': name, 'color': color};
  }

  static TagFolder? findByNameCaseInsensitive(
    Iterable<TagFolder> folders,
    String name,
  ) {
    final String needle = name.trim().toLowerCase();
    for (final TagFolder folder in folders) {
      if (folder.name.toLowerCase() == needle) return folder;
    }
    return null;
  }
}

/// Tags travel by name, so each entry carries its folder's name and color
/// rather than an id the importing side would not know.
List<Map<String, dynamic>> exportTagsWithFolders(
  Iterable<Tag> tags,
  Iterable<TagFolder> folders,
) {
  final Map<int, TagFolder> byId = <int, TagFolder>{
    for (final TagFolder folder in folders) folder.id: folder,
  };
  return <Map<String, dynamic>>[
    for (final Tag tag in tags)
      <String, dynamic>{
        ...tag.toExport(),
        if (byId[tag.folderId]
            case final TagFolder folder) ...<String, dynamic>{
          'folder': folder.name,
          'folder_color': folder.color,
        },
      },
  ];
}
