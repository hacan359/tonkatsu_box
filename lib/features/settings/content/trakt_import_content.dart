import 'dart:async';
import 'dart:typed_data';

import 'package:core/models/collection_import.dart';
import 'package:core/models/import_source_kind.dart';
import 'package:core/models/universal_import_result.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/import/import_progress.dart';
import '../../../core/import/sources/trakt/trakt_import_service.dart';
import '../../../core/services/import_service.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/constants/platform_features.dart';
import '../../../shared/services/file_dialogs.dart';
import '../../../shared/theme/app_colors.dart';
import '../../../shared/theme/app_spacing.dart';
import '../../../shared/theme/app_typography.dart';
import '../../../shared/widgets/logo_loader.dart';
import '../providers/settings_provider.dart';
import '../widgets/import/import_file_field.dart';
import '../widgets/import/import_notice.dart';
import '../widgets/import/import_runner.dart';
import '../widgets/import/import_section_label.dart';
import '../widgets/import/import_start_button.dart';
import '../widgets/import/import_target_selector.dart';
import '../widgets/settings_group.dart';

/// Flow: ZIP file pick → preview → options → import progress.
class TraktImportContent extends ConsumerStatefulWidget {
  const TraktImportContent({this.initialCollectionId, super.key});

  final int? initialCollectionId;

  @override
  ConsumerState<TraktImportContent> createState() => _TraktImportContentState();
}

class _TraktImportContentState extends ConsumerState<TraktImportContent> {
  TraktZipInfo? _zipInfo;
  Uint8List? _zipBytes;
  String? _zipName;
  bool _importWatched = true;
  bool _importRatings = true;
  bool _importWatchlist = true;
  late ImportTarget _target = ImportTarget.initial(widget.initialCollectionId);
  bool _isValidating = false;
  String? _validationError;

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
            text: l.traktRequiresOwnTmdbKey,
            icon: Icons.warning_amber_rounded,
            color: AppColors.warning,
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        _buildFilePickerSection(l),
        if (_zipInfo?.isValid ?? false) ...<Widget>[
          const SizedBox(height: AppSpacing.md),
          _buildPreviewSection(context),
          const SizedBox(height: AppSpacing.md),
          _buildOptionsSection(l, hasOwnTmdbKey: hasOwnTmdbKey),
        ],
      ],
    );
  }

  Widget _buildFilePickerSection(S l) {
    final bool picked = _zipBytes != null && (_zipInfo?.isValid ?? false);
    return SettingsGroup(
      title: l.traktImportFrom,
      children: <Widget>[
        ImportSectionLabel(l.traktImportDescription),
        if (_isValidating)
          const Padding(
            padding: EdgeInsets.all(AppSpacing.md),
            child: Center(child: LogoLoader()),
          )
        else
          ImportFileField(
            fileName: picked ? _zipName ?? '' : null,
            pickLabel: l.traktSelectZipFile,
            onPick: _pickFile,
            error: _validationError,
          ),
      ],
    );
  }

  Widget _buildPreviewSection(BuildContext context) {
    final TraktZipInfo info = _zipInfo!;
    final S l10n = S.of(context);

    return SettingsGroup(
      title: l10n.preview,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.xs,
          ),
          child: Text(
            l10n.traktUser(info.username),
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ),
        _buildPreviewRow(
          Icons.movie,
          l10n.traktWatchedMovies,
          info.watchedMovieCount,
        ),
        _buildPreviewRow(
          Icons.tv,
          l10n.traktWatchedShows,
          info.watchedShowCount,
        ),
        _buildPreviewRow(
          Icons.star,
          l10n.traktRatedMovies,
          info.ratedMovieCount,
        ),
        _buildPreviewRow(
          Icons.star_half,
          l10n.traktRatedShows,
          info.ratedShowCount,
        ),
        _buildPreviewRow(
          Icons.bookmark,
          l10n.traktWatchlist,
          info.watchlistCount,
        ),
      ],
    );
  }

  Widget _buildPreviewRow(IconData icon, String label, int count) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      child: Row(
        children: <Widget>[
          Icon(icon, size: 18, color: AppColors.textSecondary),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: Text(label, style: AppTypography.body)),
          Text(
            '$count',
            style: AppTypography.body.copyWith(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  Widget _buildOptionsSection(S l, {required bool hasOwnTmdbKey}) {
    final bool anySelected =
        _importWatched || _importRatings || _importWatchlist;
    return SettingsGroup(
      title: l.importOptions,
      children: <Widget>[
        CheckboxListTile(
          title: Text(l.traktImportWatched),
          subtitle: Text(l.traktImportWatchedDesc),
          value: _importWatched,
          dense: true,
          onChanged: (bool? value) {
            setState(() => _importWatched = value ?? true);
          },
        ),
        CheckboxListTile(
          title: Text(l.traktImportRatings),
          subtitle: Text(l.traktImportRatingsDesc),
          value: _importRatings,
          dense: true,
          onChanged: (bool? value) {
            setState(() => _importRatings = value ?? true);
          },
        ),
        CheckboxListTile(
          title: Text(l.traktImportWatchlist),
          subtitle: Text(l.traktImportWatchlistDesc),
          value: _importWatchlist,
          dense: true,
          onChanged: (bool? value) {
            setState(() => _importWatchlist = value ?? true);
          },
        ),
        ImportTargetSelector(
          target: _target,
          onChanged: (ImportTarget target) => setState(() => _target = target),
        ),
        ImportStartButton(
          label: l.importStart,
          onPressed: anySelected && _target.isChosen && hasOwnTmdbKey
              ? _startImport
              : null,
        ),
      ],
    );
  }

  Future<void> _pickFile() async {
    // Android's FileType.custom does not filter custom extensions.
    final bool useAny = kIsMobile;
    final PlatformFile? picked = await FilePicker.pickFile(
      dialogTitle: S.of(context).traktSelectZipExport,
      type: useAny ? FileType.any : FileType.custom,
      allowedExtensions: useAny ? null : <String>['zip'],
    );

    if (picked == null) return;

    final Uint8List? bytes = await picked.readBytesOrNull();
    if (bytes == null) return;

    setState(() {
      _isValidating = true;
      _validationError = null;
      _zipInfo = null;
      _zipBytes = null;
    });

    final TraktImportService service = ref.read(traktImportServiceProvider);
    final TraktZipInfo info = await service.validateZip(bytes);

    if (!mounted) return;

    setState(() {
      _isValidating = false;
      if (info.isValid) {
        _zipInfo = info;
        _zipBytes = bytes;
        _zipName = picked.name;
        _validationError = null;
      } else {
        _zipInfo = null;
        _zipBytes = null;
        _validationError = info.error ?? S.of(context).traktInvalidExport;
      }
    });
  }

  Future<void> _startImport() async {
    final TraktImportService service = ref.read(traktImportServiceProvider);
    final Uint8List? bytes = _zipBytes;
    if (bytes == null) return;

    final UniversalImportResult? result = await runImportInDialog(
      context,
      title: S.of(context).traktImporting,
      start: (void Function(ImportProgress) onProgress) => service.import(
        TraktImportOptions(
          bytes: bytes,
          collectionId: _target.collectionId,
          importWatched: _importWatched,
          importRatings: _importRatings,
          importWatchlist: _importWatchlist,
        ),
        onProgress: onProgress,
      ),
    );
    if (result == null || !mounted) return;

    completeImport(
      context,
      ref,
      result: result,
      source: ImportSourceKind.trakt,
      options: <String, Object?>{
        CollectionImportOption.importWatched: _importWatched,
        CollectionImportOption.importRatings: _importRatings,
        CollectionImportOption.importWatchlist: _importWatchlist,
      },
    );
  }
}
