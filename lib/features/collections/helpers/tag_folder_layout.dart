import 'package:core/models/tag.dart';
import 'package:core/models/tag_folder.dart';
import 'package:core/models/tag_sort_mode.dart';

/// One row of the grouped tag list.
sealed class TagListEntry {
  const TagListEntry();
}

final class TagEntry extends TagListEntry {
  const TagEntry(this.tag, {required this.inFolder});

  final Tag tag;
  final bool inFolder;
}

final class TagFolderEntry extends TagListEntry {
  const TagFolderEntry(this.folder, {required this.tagCount});

  final TagFolder folder;
  final int tagCount;
}

/// What a drag in the grouped list has to persist.
sealed class TagListMove {
  const TagListMove();
}

final class TagMove extends TagListMove {
  const TagMove({
    required this.tagOrder,
    required this.tagId,
    required this.folderId,
    required this.folderChanged,
  });

  /// Every tag id in its new global order, hidden tags included.
  final List<int> tagOrder;
  final int tagId;
  final int? folderId;
  final bool folderChanged;
}

final class FolderMove extends TagListMove {
  const FolderMove(this.folderOrder);

  final List<int> folderOrder;
}

/// Tags outside any folder first, then each folder's header followed by its
/// tags. A collapsed folder contributes its header only.
List<TagListEntry> buildTagListEntries({
  required List<Tag> tags,
  required List<TagFolder> folders,
  required TagSortMode sortMode,
}) {
  final List<TagFolder> orderedFolders = switch (sortMode) {
    TagSortMode.manual => folders,
    TagSortMode.alphaAsc => List<TagFolder>.of(folders)..sort(_byNameAsc),
    TagSortMode.alphaDesc => List<TagFolder>.of(
      folders,
    )..sort((TagFolder a, TagFolder b) => _byNameAsc(b, a)),
  };
  final Set<int> folderIds = <int>{
    for (final TagFolder folder in folders) folder.id,
  };
  // A tag pointing at a folder that no longer exists reads as unfiled.
  final Map<int?, List<Tag>> bySection = <int?, List<Tag>>{};
  for (final Tag tag in sortMode.apply(tags)) {
    final int? section = folderIds.contains(tag.folderId) ? tag.folderId : null;
    (bySection[section] ??= <Tag>[]).add(tag);
  }
  return <TagListEntry>[
    for (final Tag tag in bySection[null] ?? const <Tag>[])
      TagEntry(tag, inFolder: false),
    for (final TagFolder folder in orderedFolders) ...<TagListEntry>[
      TagFolderEntry(folder, tagCount: bySection[folder.id]?.length ?? 0),
      if (!folder.collapsed)
        for (final Tag tag in bySection[folder.id] ?? const <Tag>[])
          TagEntry(tag, inFolder: true),
    ],
  ];
}

/// [newIndex] counts after the removal. A tag joins the folder whose header
/// ends up above it; a header reorders folders and moves no tag.
TagListMove moveTagListEntry({
  required List<TagListEntry> entries,
  required List<Tag> tags,
  required int oldIndex,
  required int newIndex,
}) {
  final List<TagListEntry> moved = List<TagListEntry>.of(entries);
  final TagListEntry dragged = moved.removeAt(oldIndex);
  moved.insert(newIndex, dragged);

  if (dragged is! TagEntry) {
    return FolderMove(<int>[
      for (final TagListEntry entry in moved)
        if (entry is TagFolderEntry) entry.folder.id,
    ]);
  }

  final List<int?> sections = <int?>[null];
  final Map<int?, List<int>> visible = <int?, List<int>>{};
  int? folderId;
  for (final TagListEntry entry in moved) {
    switch (entry) {
      case TagFolderEntry(:final TagFolder folder):
        sections.add(folder.id);
      case TagEntry(:final Tag tag):
        (visible[sections.last] ??= <int>[]).add(tag.id);
        if (identical(entry, dragged)) folderId = sections.last;
    }
  }

  // Tags of collapsed folders are not in the list, yet the stored order
  // covers every tag, so they keep their place at the head of their folder.
  final Set<int> shown = <int>{
    for (final TagListEntry entry in entries)
      if (entry is TagEntry) entry.tag.id,
  };
  final Map<int?, List<int>> hidden = <int?, List<int>>{};
  for (final Tag tag in tags) {
    if (!shown.contains(tag.id)) {
      (hidden[tag.folderId] ??= <int>[]).add(tag.id);
    }
  }

  return TagMove(
    tagOrder: <int>[
      for (final int? section in sections) ...<int>[
        ...?hidden[section],
        ...?visible[section],
      ],
    ],
    tagId: dragged.tag.id,
    folderId: folderId,
    folderChanged: folderId != (dragged.inFolder ? dragged.tag.folderId : null),
  );
}

int _byNameAsc(TagFolder a, TagFolder b) =>
    a.name.toLowerCase().compareTo(b.name.toLowerCase());
