import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:core/models/collection_import.dart';
import 'package:core/models/import_source_kind.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/import/import_progress.dart';
import '../../../core/import/sources/mal/mal_import_service.dart';
import '../../../core/services/import_service.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/constants/platform_features.dart';
import '../../../shared/extensions/snackbar_extension.dart';
import '../../../shared/services/file_dialogs.dart';
import '../../../shared/theme/app_colors.dart';
import '../../../shared/theme/app_spacing.dart';
import '../../../shared/theme/app_typography.dart';
import '../providers/settings_provider.dart';
import '../widgets/import/import_progress_group.dart';
import '../widgets/import/import_runner.dart';
import '../widgets/import/import_section_label.dart';
import '../widgets/import/import_source_scaffold.dart';
import '../widgets/import/import_target_selector.dart';

/// Flow: file input → progress → navigate to the result screen.
class MalImportContent extends ConsumerStatefulWidget {
  const MalImportContent({this.initialCollectionId, super.key});

  final int? initialCollectionId;

  @override
  ConsumerState<MalImportContent> createState() => _MalImportContentState();
}

class _MalImportContentState extends ConsumerState<MalImportContent>
    with InlineImportRunner<MalImportContent> {
  final TextEditingController _newNameController = TextEditingController(
    text: 'MyAnimeList Import',
  );

  late ImportTarget _target = ImportTarget.initial(widget.initialCollectionId);
  bool _overwriteExisting = false;

  _PickedFile? _animePicked;
  _PickedFile? _mangaPicked;

  @override
  void dispose() {
    _newNameController.dispose();
    super.dispose();
  }

  bool get _canStart {
    if (isImporting) return false;
    if (_animePicked == null && _mangaPicked == null) return false;
    if (_target.useNewCollection) {
      return _newNameController.text.trim().isNotEmpty;
    }
    return _target.isChosen;
  }

  @override
  Widget build(BuildContext context) {
    final S l = S.of(context);
    final ImportProgress? progress = importProgress;

    return ImportSourceScaffold(
      title: l.malImportTitle,
      subtitle: l.malImportSubtitle,
      startLabel: l.importStart,
      onStart: _canStart ? _startImport : null,
      progress: isImporting && progress != null
          ? _buildProgress(l, progress)
          : null,
      fields: <Widget>[
        ImportSectionLabel(l.malImportFilesHint),
        _buildFileTile(
          l: l,
          label: l.importAnimeList,
          picked: _animePicked,
          onPick: () => _pickFile(MalFileKind.anime),
          onRemove: () => setState(() => _animePicked = null),
        ),
        _buildFileTile(
          l: l,
          label: l.importMangaList,
          picked: _mangaPicked,
          onPick: () => _pickFile(MalFileKind.manga),
          onRemove: () => setState(() => _mangaPicked = null),
        ),
        const SizedBox(height: AppSpacing.sm),
        ImportTargetSelector(
          target: _target,
          enabled: !isImporting,
          newNameController: _newNameController,
          onNewNameChanged: () => setState(() {}),
          onChanged: (ImportTarget target) => setState(() => _target = target),
        ),
        const SizedBox(height: AppSpacing.sm),
        SwitchListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          value: _overwriteExisting,
          onChanged: isImporting
              ? null
              : (bool v) => setState(() => _overwriteExisting = v),
          title: Text(l.malImportOverwriteExisting),
          subtitle: Text(
            l.malImportOverwriteExistingHint,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFileTile({
    required S l,
    required String label,
    required _PickedFile? picked,
    required VoidCallback onPick,
    required VoidCallback onRemove,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(label, style: AppTypography.bodySmall),
                if (picked != null)
                  Text(
                    '${picked.fileName} — ${l.malImportEntriesCount(picked.entryCount)}',
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
          if (picked == null)
            TextButton.icon(
              onPressed: isImporting ? null : onPick,
              icon: const Icon(Icons.add, size: 18),
              label: Text(l.malImportPickFiles),
            )
          else
            IconButton(
              onPressed: isImporting ? null : onRemove,
              icon: const Icon(Icons.close),
              tooltip: l.remove,
            ),
        ],
      ),
    );
  }

  Widget _buildProgress(S l, ImportProgress progress) {
    final int? retryWait = progress.retryWaitSeconds;
    final String? currentItem = progress.currentItem;
    return ImportProgressGroup(
      title: retryWait != null
          ? l.malImportRateLimitWait(
              retryWait,
              progress.retryAttempt ?? 1,
              progress.retryMaxAttempts ?? 3,
            )
          : switch (progress.stage) {
              ImportStage.reading => l.malImportReadingFiles,
              ImportStage.fetchingAnime => l.malImportResolvingAnime,
              ImportStage.fetchingManga => l.malImportResolvingManga,
              ImportStage.completed => l.importComplete,
              _ => l.importAddingItems,
            },
      progress: progress,
      currentItemText: currentItem == null
          ? null
          : l.importProcessingItem(currentItem),
      stats: <Widget>[
        ImportStatRow.imported(l.importImportedCount(progress.imported)),
        ImportStatRow.wishlisted(l.malImportWishlisted(progress.wishlisted)),
        ImportStatRow.updated(l.importUpdatedCount(progress.updated)),
      ],
    );
  }

  Future<void> _pickFile(MalFileKind expectedKind) async {
    final S l = S.of(context);
    final PlatformFile? picked = await FilePicker.pickFile(
      dialogTitle: l.malImportPickFiles,
      // Android's FileType.custom does not filter custom extensions.
      type: kIsMobile ? FileType.any : FileType.custom,
      allowedExtensions: kIsMobile ? null : <String>['xml'],
    );

    if (picked == null) return;
    final Uint8List? bytes = await picked.readBytesOrNull();
    if (bytes == null || !mounted) return;

    final String fileName = picked.name;
    try {
      // Inside the try: a non-UTF8 pick (e.g. MAL's gzipped export) must land
      // in the invalid-file snackbar, not escape as an uncaught exception.
      final String xml = utf8.decode(bytes);
      final MalImportService service = ref.read(malImportServiceProvider);
      final MalParsedFile parsed = service.parseString(xml);

      if (parsed.kind != expectedKind) {
        if (!mounted) return;
        context.showSnack(
          parsed.kind == MalFileKind.anime
              ? l.importAnimeList
              : l.importMangaList,
          type: SnackType.info,
        );
      }

      setState(() {
        final _PickedFile pickedFile = _PickedFile(
          xml: xml,
          fileName: fileName,
          entryCount: parsed.entries.length,
        );
        if (parsed.kind == MalFileKind.anime) {
          _animePicked = pickedFile;
        } else {
          _mangaPicked = pickedFile;
        }
      });
    } on FormatException catch (e) {
      if (!mounted) return;
      context.showSnack(
        l.malImportInvalidFile(e.message),
        type: SnackType.error,
      );
    }
  }

  Future<void> _startImport() async {
    final String authorName = ref.read(settingsNotifierProvider).authorName;
    final MalImportService service = ref.read(malImportServiceProvider);

    await runInlineImport(
      source: ImportSourceKind.mal,
      options: <String, Object?>{
        CollectionImportOption.overwriteExisting: _overwriteExisting,
      },
      start: (void Function(ImportProgress) onProgress) => service.import(
        MalImportOptions(
          animeXml: _animePicked?.xml,
          mangaXml: _mangaPicked?.xml,
          author: authorName,
          newCollectionName: _newNameController.text.trim(),
          overwriteExistingItems: _overwriteExisting,
          collectionId: _target.collectionId,
        ),
        onProgress: onProgress,
      ),
    );
  }
}

class _PickedFile {
  const _PickedFile({
    required this.xml,
    required this.fileName,
    required this.entryCount,
  });

  final String xml;
  final String fileName;
  final int entryCount;
}
