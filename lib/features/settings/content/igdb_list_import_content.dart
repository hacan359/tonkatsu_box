import 'dart:async';
import 'dart:typed_data';

import 'package:core/models/collection_import.dart';
import 'package:core/models/import_source_kind.dart';
import 'package:core/models/item_status.dart';
import 'package:core/models/media_type.dart';
import 'package:core/models/platform.dart' as model;
import 'package:core/models/universal_import_result.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/database_service.dart';
import '../../../core/import/import_progress.dart';
import '../../../core/import/sources/igdb_list/igdb_list_import_service.dart';
import '../../../core/services/import_service.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/constants/platform_features.dart';
import '../../../shared/services/file_dialogs.dart';
import '../../../shared/theme/app_colors.dart';
import '../../../shared/theme/app_spacing.dart';
import '../../../shared/theme/app_typography.dart';
import '../../../shared/widgets/glass_dialog.dart';
import '../../collections/widgets/status_chip_row.dart';
import '../../search/models/search_source.dart';
import '../../search/utils/filter_ui.dart';
import '../../search/widgets/filter_dropdown.dart';
import '../providers/settings_provider.dart';
import '../widgets/import/import_file_field.dart';
import '../widgets/import/import_notice.dart';
import '../widgets/import/import_runner.dart';
import '../widgets/import/import_section_label.dart';
import '../widgets/import/import_start_button.dart';
import '../widgets/import/import_target_selector.dart';
import '../widgets/settings_group.dart';

/// Flow: CSV file pick → options (status, platform, target) → import progress.
class IgdbListImportContent extends ConsumerStatefulWidget {
  const IgdbListImportContent({this.initialCollectionId, super.key});

  final int? initialCollectionId;

  @override
  ConsumerState<IgdbListImportContent> createState() =>
      _IgdbListImportContentState();
}

class _IgdbListImportContentState extends ConsumerState<IgdbListImportContent> {
  Uint8List? _csvBytes;
  String? _csvName;
  ItemStatus _status = ItemStatus.notStarted;
  int? _platformId;
  String? _platformName;
  late ImportTarget _target = ImportTarget.initial(widget.initialCollectionId);

  List<model.Platform> _platforms = <model.Platform>[];
  bool _platformsLoaded = false;

  @override
  void initState() {
    super.initState();
    _loadPlatforms();
  }

  void _loadPlatforms() {
    final DatabaseService db = ref.read(databaseServiceProvider);
    db.gameDao.getAllPlatforms().then((List<model.Platform> platforms) {
      if (!mounted) return;
      platforms.sort(
        (model.Platform a, model.Platform b) => a.name.compareTo(b.name),
      );
      setState(() {
        _platforms = platforms;
        _platformsLoaded = true;
      });
    });
  }

  bool get _igdbConnected =>
      ref.read(settingsNotifierProvider).connectionStatus ==
      ConnectionStatus.connected;

  @override
  Widget build(BuildContext context) {
    final S l = S.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (!_igdbConnected) ...<Widget>[
          ImportNotice(
            text: l.importIgdbRequired,
            icon: Icons.warning_amber,
            color: AppColors.statusDropped,
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        SettingsGroup(
          title: l.igdbImportTitle,
          children: <Widget>[
            ImportSectionLabel(l.igdbImportDescription),
            ImportFileField(
              fileName: _csvBytes == null ? null : _csvName ?? '',
              pickLabel: l.igdbImportSelectCsvFile,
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
        _buildStatusSelector(l),
        _buildPlatformSelector(l),
        ImportTargetSelector(
          target: _target,
          onChanged: (ImportTarget target) => setState(() => _target = target),
        ),
        ImportStartButton(
          label: l.importStart,
          onPressed: _canStart ? _startImport : null,
        ),
      ],
    );
  }

  Widget _buildStatusSelector(S l) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            l.igdbImportStatusLabel,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          StatusChipRow(
            status: _status,
            mediaType: MediaType.game,
            onChanged: (ItemStatus status) => setState(() => _status = status),
          ),
        ],
      ),
    );
  }

  Widget _buildPlatformSelector(S l) {
    final bool hasValue = _platformId != null;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      dense: true,
      title: Text(l.platform, style: AppTypography.body),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 160),
            child: Text(
              hasValue ? _platformName ?? '' : l.igdbImportPlatformSelect,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.end,
              style: AppTypography.body.copyWith(
                color: hasValue ? AppColors.brand : AppColors.statusDropped,
                fontWeight: hasValue ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Icon(Icons.chevron_right, size: 18, color: AppColors.textTertiary),
        ],
      ),
      onTap: _platformsLoaded ? _pickPlatform : null,
    );
  }

  bool get _canStart {
    final bool hasTarget = _target.isChosen;
    return hasTarget && _platformId != null;
  }

  Future<void> _pickPlatform() async {
    final S l = S.of(context);
    final List<FilterOption> options = <FilterOption>[
      for (final model.Platform p in _platforms)
        FilterOption(
          id: p.id.toString(),
          label: p.abbreviation != null
              ? '${p.name} (${p.abbreviation})'
              : p.name,
          value: p.id,
        ),
    ];

    final Object? result = await showGlassDialog<Object>(
      context: context,
      builder: (BuildContext context) => SearchableFilterDialog(
        title: l.platform,
        options: options,
        isLoading: false,
        currentValue: _platformId,
        allLabel: l.igdbImportPlatformSelect,
        showAllOption: false,
      ),
    );
    if (result == null || result == kFilterResetSentinel || !mounted) return;

    if (result is int) {
      setState(() {
        _platformId = result;
        _platformName = options
            .firstWhere((FilterOption o) => o.value == result)
            .label;
      });
    }
  }

  Future<void> _pickFile() async {
    // Android's FileType.custom does not filter custom extensions.
    final bool useAny = kIsMobile;
    final PlatformFile? picked = await FilePicker.pickFile(
      dialogTitle: S.of(context).igdbImportSelectCsvExport,
      type: useAny ? FileType.any : FileType.custom,
      allowedExtensions: useAny ? null : <String>['csv'],
    );

    if (picked == null) return;

    final Uint8List? bytes = await picked.readBytesOrNull();
    if (bytes == null) return;

    setState(() {
      _csvBytes = bytes;
      _csvName = picked.name;
      _status = _statusFromFileName(picked.name);
    });
  }

  Future<void> _startImport() async {
    final IgdbListImportService service = ref.read(
      igdbListImportServiceProvider,
    );
    final S l = S.of(context);
    final String authorName = ref.read(settingsNotifierProvider).authorName;
    final Uint8List? bytes = _csvBytes;
    final int? platformId = _platformId;
    if (bytes == null || platformId == null) return;

    final UniversalImportResult? result = await runImportInDialog(
      context,
      title: l.importing,
      start: (void Function(ImportProgress) onProgress) => service.import(
        IgdbListImportOptions(
          bytes: bytes,
          author: authorName,
          status: _status,
          platformId: platformId,
          wishlistReason: l.igdbReasonNotFound,
          collectionId: _target.collectionId,
        ),
        onProgress: onProgress,
      ),
    );
    if (result == null || !mounted) return;

    completeImport(
      context,
      ref,
      result: result,
      source: ImportSourceKind.igdbList,
      options: <String, Object?>{
        CollectionImportOption.status: _status.value,
        CollectionImportOption.platformId: platformId,
      },
    );
  }

  /// Guesses the default status from the export file name (IGDB names each
  /// list export after the list: `played.csv`, `playing.csv`, …).
  ItemStatus _statusFromFileName(String fileName) {
    final String name = fileName.toLowerCase();
    if (name.contains('want')) return ItemStatus.planned;
    if (name.contains('playing')) return ItemStatus.inProgress;
    if (name.contains('played')) return ItemStatus.completed;
    return ItemStatus.notStarted;
  }
}
