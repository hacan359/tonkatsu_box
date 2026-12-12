import 'dart:async';

import 'package:core/models/collection_import.dart';
import 'package:core/models/import_source_kind.dart';
import 'package:core/models/universal_import_result.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/api/anilist_api.dart';
import '../../../core/import/import_progress.dart';
import '../../../core/import/sources/anilist/anilist_import_service.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/theme/app_spacing.dart';
import '../providers/settings_provider.dart';
import '../widgets/import/import_mode_selector.dart';
import '../widgets/import/import_progress_group.dart';
import '../widgets/import/import_runner.dart';
import '../widgets/import/import_section_label.dart';
import '../widgets/import/import_source_scaffold.dart';
import '../widgets/import/import_target_selector.dart';

/// Form + progress UI for importing an AniList user's public anime/manga lists.
class AniListImportContent extends ConsumerStatefulWidget {
  const AniListImportContent({this.initialCollectionId, super.key});

  final int? initialCollectionId;

  @override
  ConsumerState<AniListImportContent> createState() =>
      _AniListImportContentState();
}

class _AniListImportContentState extends ConsumerState<AniListImportContent>
    with InlineImportRunner<AniListImportContent> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _newNameController = TextEditingController();

  bool _includeAnime = true;
  bool _includeManga = true;
  ImportMode _mode = ImportMode.newOnly;

  late ImportTarget _target = ImportTarget.initial(widget.initialCollectionId);

  @override
  void initState() {
    super.initState();
    final SharedPreferences prefs = ref.read(sharedPreferencesProvider);
    final String? saved = prefs.getString(SettingsKeys.aniListUsername);
    if (saved != null && saved.isNotEmpty) {
      _usernameController.text = saved;
    }
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _newNameController.dispose();
    super.dispose();
  }

  bool get _canStart {
    if (isImporting) return false;
    if (_usernameController.text.trim().isEmpty) return false;
    if (!_includeAnime && !_includeManga) return false;
    return _target.isChosen;
  }

  @override
  Widget build(BuildContext context) {
    final S l = S.of(context);
    final ImportProgress? progress = importProgress;

    return ImportSourceScaffold(
      title: l.aniListImportTitle,
      subtitle: l.aniListImportSubtitle,
      startLabel: l.importStart,
      onStart: _canStart ? _startImport : null,
      progress: isImporting && progress != null
          ? _buildProgress(l, progress)
          : null,
      fields: <Widget>[
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          child: TextField(
            controller: _usernameController,
            enabled: !isImporting,
            decoration: InputDecoration(
              labelText: l.aniListImportUsername,
              hintText: l.importUsernameHint,
              prefixIcon: const Icon(Icons.person_outline),
            ),
            onChanged: (_) => setState(() {}),
          ),
        ),
        _buildIncludeSection(l),
        ImportModeSelector(
          mode: _mode,
          enabled: !isImporting,
          overwriteSubtitle: l.aniListImportModeOverwriteSubtitle,
          onChanged: (ImportMode mode) => setState(() => _mode = mode),
        ),
        const SizedBox(height: AppSpacing.sm),
        ImportTargetSelector(
          target: _target,
          enabled: !isImporting,
          newNameController: _newNameController,
          newNameHint: _defaultCollectionName(l),
          onNewNameChanged: () => setState(() {}),
          onChanged: (ImportTarget target) => setState(() => _target = target),
        ),
      ],
    );
  }

  Widget _buildIncludeSection(S l) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        ImportSectionLabel(l.aniListImportInclude),
        CheckboxListTile(
          value: _includeAnime,
          onChanged: isImporting
              ? null
              : (bool? v) => setState(() => _includeAnime = v ?? false),
          title: Text(l.importAnimeList),
          dense: true,
          controlAffinity: ListTileControlAffinity.leading,
        ),
        CheckboxListTile(
          value: _includeManga,
          onChanged: isImporting
              ? null
              : (bool? v) => setState(() => _includeManga = v ?? false),
          title: Text(l.importMangaList),
          dense: true,
          controlAffinity: ListTileControlAffinity.leading,
        ),
      ],
    );
  }

  Widget _buildProgress(S l, ImportProgress progress) {
    final String? currentItem = progress.currentItem;
    return ImportProgressGroup(
      title: switch (progress.stage) {
        ImportStage.fetchingAnime => l.aniListImportFetchingAnime,
        ImportStage.fetchingManga => l.aniListImportFetchingManga,
        ImportStage.completed => l.importComplete,
        _ => l.importAddingItems,
      },
      progress: progress,
      currentItemText: currentItem == null
          ? null
          : l.importProcessingItem(currentItem),
      stats: <Widget>[
        ImportStatRow.imported(l.importImportedCount(progress.imported)),
        ImportStatRow.updated(l.importUpdatedCount(progress.updated)),
      ],
    );
  }

  String _defaultCollectionName(S l) {
    final String trimmed = _usernameController.text.trim();
    if (trimmed.isEmpty) return l.aniListImportNewCollectionDefault('username');
    return l.aniListImportNewCollectionDefault(trimmed);
  }

  Future<void> _startImport() async {
    final S l = S.of(context);
    final String userName = _usernameController.text.trim();
    final String authorName = ref.read(settingsNotifierProvider).authorName;
    final String typedName = _newNameController.text.trim();
    final String newCollectionName = typedName.isEmpty
        ? _defaultCollectionName(l)
        : typedName;
    final AniListImportService service = ref.read(aniListImportServiceProvider);

    await runInlineImport(
      source: ImportSourceKind.aniList,
      options: <String, Object?>{
        CollectionImportOption.mode: _mode.name,
        CollectionImportOption.includeAnime: _includeAnime,
        CollectionImportOption.includeManga: _includeManga,
      },
      start: (void Function(ImportProgress) onProgress) async {
        final UniversalImportResult result = await service.import(
          AniListImportOptions(
            userName: userName,
            mode: _mode,
            author: authorName,
            newCollectionName: newCollectionName,
            includeAnime: _includeAnime,
            includeManga: _includeManga,
            collectionId: _target.collectionId,
          ),
          onProgress: onProgress,
        );
        // Remembered for the next import — fire and forget.
        unawaited(
          ref
              .read(sharedPreferencesProvider)
              .setString(SettingsKeys.aniListUsername, userName),
        );
        return result;
      },
      describeError: (Exception e) => switch (e) {
        AniListUserNotFoundException() => l.aniListImportUserNotFound(userName),
        AniListPrivateProfileException() => l.aniListImportPrivateProfile(
          userName,
        ),
        _ => null,
      },
    );
  }
}
