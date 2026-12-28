import 'package:core/database/dao/global_tag_dao.dart';
import 'package:core/models/tag_folder.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database_service.dart';
import 'global_tags_provider.dart';

/// Tag folders in manual order.
final AsyncNotifierProvider<TagFoldersNotifier, List<TagFolder>>
tagFoldersProvider = AsyncNotifierProvider<TagFoldersNotifier, List<TagFolder>>(
  TagFoldersNotifier.new,
);

class TagFoldersNotifier extends AsyncNotifier<List<TagFolder>> {
  @override
  Future<List<TagFolder>> build() async {
    final GlobalTagDao dao = ref.watch(globalTagDaoProvider);
    return dao.getFolders();
  }

  /// A name already taken (case-insensitively) hands back that folder.
  Future<TagFolder> create(String name, {int? color}) async {
    final List<TagFolder> current = state.valueOrNull ?? await future;
    final TagFolder? existing = TagFolder.findByNameCaseInsensitive(
      current,
      name,
    );
    if (existing != null) return existing;
    final GlobalTagDao dao = ref.read(globalTagDaoProvider);
    final TagFolder folder = await dao.createFolder(name, color: color);
    state = AsyncData<List<TagFolder>>(<TagFolder>[...current, folder]);
    return folder;
  }

  /// Does nothing when another folder already carries [name].
  Future<void> rename(int folderId, String name) async {
    final TagFolder? taken = TagFolder.findByNameCaseInsensitive(
      state.valueOrNull ?? <TagFolder>[],
      name,
    );
    if (taken != null && taken.id != folderId) return;
    await ref.read(globalTagDaoProvider).renameFolder(folderId, name);
    _patch(folderId, (TagFolder f) => f.copyWith(name: name));
  }

  Future<void> updateColor(int folderId, int? color) async {
    await ref.read(globalTagDaoProvider).updateFolderColor(folderId, color);
    _patch(
      folderId,
      (TagFolder f) => f.copyWith(color: color, clearColor: color == null),
    );
  }

  Future<void> setCollapsed(int folderId, bool collapsed) async {
    _patch(folderId, (TagFolder f) => f.copyWith(collapsed: collapsed));
    await ref
        .read(globalTagDaoProvider)
        .setFolderCollapsed(folderId, collapsed);
  }

  /// Deletes the folder only; its tags stay and fall out of any folder.
  Future<void> delete(int folderId) async {
    await ref.read(globalTagDaoProvider).deleteFolder(folderId);
    state = AsyncData<List<TagFolder>>(
      (state.valueOrNull ?? <TagFolder>[])
          .where((TagFolder f) => f.id != folderId)
          .toList(),
    );
    ref.read(globalTagsProvider.notifier).clearFolder(folderId);
  }

  Future<void> reorder(List<int> orderedIds) async {
    final Map<int, TagFolder> byId = <int, TagFolder>{
      for (final TagFolder f in state.valueOrNull ?? <TagFolder>[]) f.id: f,
    };
    final List<TagFolder> reordered = <TagFolder>[];
    for (int i = 0; i < orderedIds.length; i++) {
      final TagFolder? folder = byId.remove(orderedIds[i]);
      if (folder != null) reordered.add(folder.copyWith(sortOrder: i));
    }
    reordered.addAll(byId.values);
    state = AsyncData<List<TagFolder>>(reordered);
    await ref.read(globalTagDaoProvider).setFolderSortOrders(orderedIds);
  }

  void _patch(int folderId, TagFolder Function(TagFolder) update) {
    state = AsyncData<List<TagFolder>>(
      (state.valueOrNull ?? <TagFolder>[])
          .map((TagFolder f) => f.id == folderId ? update(f) : f)
          .toList(),
    );
  }
}
