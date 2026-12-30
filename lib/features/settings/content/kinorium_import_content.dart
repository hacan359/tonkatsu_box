import 'dart:async';
import 'dart:typed_data';

import 'package:core/models/collection_import.dart';
import 'package:core/models/import_source_kind.dart';
import 'package:core/models/universal_import_result.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/import/import_progress.dart';
import '../../../core/import/sources/kinorium/kinorium_import_service.dart';
import '../../../core/services/import_service.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/constants/platform_features.dart';
import '../../../shared/services/file_dialogs.dart';
import '../../../shared/theme/app_colors.dart';
import '../../../shared/theme/app_spacing.dart';
import '../providers/settings_provider.dart';
import '../widgets/import/import_file_field.dart';
import '../widgets/import/import_notice.dart';
import '../widgets/import/import_runner.dart';
import '../widgets/import/import_section_label.dart';
import '../widgets/import/import_start_button.dart';
import '../widgets/import/import_target_selector.dart';
import '../widgets/settings_group.dart';

/// Flow: CSV file pick → options (watchlist toggle, target) → import progress.
class KinoriumImportContent extends ConsumerStatefulWidget {
  const KinoriumImportContent({this.initialCollectionId, super.key});

  final int? initialCollectionId;

  @override
  ConsumerState<KinoriumImportContent> createState() =>
      _KinoriumImportContentState();
}

class _KinoriumImportContentState extends ConsumerState<KinoriumImportContent> {
  Uint8List? _csvBytes;
  String? _csvName;
  bool _isWishlist = false;
  bool _importNotes = false;
  late ImportTarget _target = ImportTarget.initial(widget.initialCollectionId);

  @override
  Widget build(BuildContext context) {
    final S l = S.of(context);
    final SettingsState settings = ref.watch(settingsNotifierProvider);
    final bool hasOwnTmdbKey =
        settings.hasTmdbKey && !settings.isTmdbKeyBuiltIn;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (!hasOwnTmdbKey) ...<Widget>[
          ImportNotice(
            text: l.kinoriumRecommendOwnTmdbKey,
            icon: Icons.info_outline,
            color: AppColors.brand,
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        SettingsGroup(
          title: l.kinoriumImportFrom,
          children: <Widget>[
            ImportSectionLabel(l.kinoriumImportDescription),
            ImportFileField(
              fileName: _csvBytes == null ? null : _csvName ?? '',
              pickLabel: l.kinoriumSelectCsvFile,
              onPick: _pickFile,
            ),
          ],
        ),
        if (_csvBytes != null) ...<Widget>[
          const SizedBox(height: AppSpacing.md),
          _buildOptionsSection(l),
        ],
      ],
    );
  }

  Widget _buildOptionsSection(S l) {
    return SettingsGroup(
      title: l.importOptions,
      children: <Widget>[
        CheckboxListTile(
          title: Text(l.kinoriumIsWatchlist),
          subtitle: Text(l.kinoriumIsWatchlistDesc),
          value: _isWishlist,
          dense: true,
          onChanged: (bool? value) {
            setState(() => _isWishlist = value ?? false);
          },
        ),
        CheckboxListTile(
          title: Text(l.kinoriumImportNotes),
          subtitle: Text(l.kinoriumImportNotesDesc),
          value: _importNotes,
          dense: true,
          onChanged: (bool? value) {
            setState(() => _importNotes = value ?? false);
          },
        ),
        ImportTargetSelector(
          target: _target,
          onChanged: (ImportTarget target) => setState(() => _target = target),
        ),
        ImportStartButton(
          label: l.importStart,
          onPressed: _target.isChosen ? _startImport : null,
        ),
      ],
    );
  }

  Future<void> _pickFile() async {
    // Android's FileType.custom does not filter custom extensions.
    final bool useAny = kIsMobile;
    final PlatformFile? picked = await FilePicker.pickFile(
      dialogTitle: S.of(context).kinoriumSelectCsvExport,
      type: useAny ? FileType.any : FileType.custom,
      allowedExtensions: useAny ? null : <String>['csv'],
    );

    if (picked == null) return;

    final Uint8List? bytes = await picked.readBytesOrNull();
    if (bytes == null) return;

    setState(() {
      _csvBytes = bytes;
      _csvName = picked.name;
    });
  }

  Future<void> _startImport() async {
    final KinoriumImportService service = ref.read(
      kinoriumImportServiceProvider,
    );
    final S l = S.of(context);
    final Uint8List? bytes = _csvBytes;
    if (bytes == null) return;

    final UniversalImportResult? result = await runImportInDialog(
      context,
      title: l.kinoriumImporting,
      start: (void Function(ImportProgress) onProgress) => service.import(
        KinoriumImportOptions(
          bytes: bytes,
          collectionId: _target.collectionId,
          isWishlist: _isWishlist,
          importNotes: _importNotes,
          reasons: KinoriumWishlistReasons(
            notFound: l.kinoriumReasonNotFound,
            apiError: l.kinoriumReasonApiError,
            unsupportedType: l.kinoriumReasonUnsupportedType,
            duplicate: l.kinoriumReasonDuplicate,
          ),
        ),
        onProgress: onProgress,
      ),
    );
    if (result == null || !mounted) return;

    completeImport(
      context,
      ref,
      result: result,
      source: ImportSourceKind.kinorium,
      options: <String, Object?>{
        CollectionImportOption.isWishlist: _isWishlist,
        CollectionImportOption.importNotes: _importNotes,
      },
    );
  }
}
