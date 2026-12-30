import 'dart:async';

import 'package:core/models/collection_import.dart';
import 'package:core/models/data_source.dart';
import 'package:core/models/import_source_kind.dart';
import 'package:core/models/universal_import_result.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/api/hardcover_api.dart';
import '../../../core/import/import_progress.dart';
import '../../../core/import/sources/anilist/anilist_import_service.dart'
    show ImportMode;
import '../../../core/import/sources/hardcover/hardcover_import_service.dart';
import '../../../core/services/import_service.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/theme/app_colors.dart';
import '../../../shared/theme/app_spacing.dart';
import '../providers/settings_provider.dart';
import '../widgets/import/import_mode_selector.dart';
import '../widgets/import/import_notice.dart';
import '../widgets/import/import_progress_group.dart';
import '../widgets/import/import_runner.dart';
import '../widgets/import/import_source_scaffold.dart';
import '../widgets/import/import_target_selector.dart';

/// Form + progress UI for importing a Hardcover user's book library.
class HardcoverImportContent extends ConsumerStatefulWidget {
  const HardcoverImportContent({this.initialCollectionId, super.key});

  final int? initialCollectionId;

  @override
  ConsumerState<HardcoverImportContent> createState() =>
      _HardcoverImportContentState();
}

class _HardcoverImportContentState extends ConsumerState<HardcoverImportContent>
    with InlineImportRunner<HardcoverImportContent> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _newNameController = TextEditingController();

  ImportMode _mode = ImportMode.newOnly;

  late ImportTarget _target = ImportTarget.initial(widget.initialCollectionId);

  @override
  void initState() {
    super.initState();
    final SharedPreferences prefs = ref.read(sharedPreferencesProvider);
    final String? saved = prefs.getString(SettingsKeys.hardcoverUsername);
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

  bool _canStart({required bool hasKey}) {
    if (isImporting || !hasKey) return false;
    if (_usernameController.text.trim().isEmpty) return false;
    return _target.isChosen;
  }

  @override
  Widget build(BuildContext context) {
    final S l = S.of(context);
    final bool hasKey = ref.watch(settingsNotifierProvider).hasHardcoverKey;
    final ImportProgress? progress = importProgress;

    return ImportSourceScaffold(
      title: l.hardcoverImportTitle,
      subtitle: l.hardcoverImportSubtitle,
      notice: hasKey
          ? null
          : ImportNotice(
              text: l.hardcoverImportTokenMissing,
              icon: Icons.key_off,
              color: AppColors.statusDropped,
            ),
      startLabel: l.importStartButton,
      onStart: _canStart(hasKey: hasKey) ? _startImport : null,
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
              labelText: l.importUsername,
              hintText: l.importUsernameHint,
              prefixIcon: const Icon(Icons.person_outline),
            ),
            onChanged: (_) => setState(() {}),
          ),
        ),
        ImportModeSelector(
          mode: _mode,
          enabled: !isImporting,
          overwriteSubtitle: l.importModeOverwriteSubtitle,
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

  Widget _buildProgress(S l, ImportProgress progress) {
    final String? currentItem = progress.currentItem;
    return ImportProgressGroup(
      title: switch (progress.stage) {
        ImportStage.fetchingBooks => l.importFetchingBooks,
        ImportStage.completed => l.importResultComplete(
          DataSource.hardcover.label,
        ),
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
    return l.importNewCollectionDefault(
      DataSource.hardcover.label,
      trimmed.isEmpty ? 'username' : trimmed,
    );
  }

  Future<void> _startImport() async {
    final S l = S.of(context);
    final String userName = _usernameController.text.trim();
    final String authorName = ref.read(settingsNotifierProvider).authorName;
    final String typedName = _newNameController.text.trim();
    final String newCollectionName = typedName.isEmpty
        ? _defaultCollectionName(l)
        : typedName;
    final HardcoverImportService service = ref.read(
      hardcoverImportServiceProvider,
    );

    await runInlineImport(
      source: ImportSourceKind.hardcover,
      options: <String, Object?>{CollectionImportOption.mode: _mode.name},
      start: (void Function(ImportProgress) onProgress) async {
        final UniversalImportResult result = await service.import(
          HardcoverImportOptions(
            userName: userName,
            mode: _mode,
            author: authorName,
            newCollectionName: newCollectionName,
            collectionId: _target.collectionId,
          ),
          onProgress: onProgress,
        );
        // Remembered for the next import — fire and forget.
        unawaited(
          ref
              .read(sharedPreferencesProvider)
              .setString(SettingsKeys.hardcoverUsername, userName),
        );
        return result;
      },
      describeError: (Exception e) => switch (e) {
        HardcoverUserNotFoundException() => l.importUserNotFound(userName),
        // Carries a localizable-enough message (expired token, throttling).
        HardcoverApiException(:final String message) => message,
        _ => null,
      },
    );
  }
}
