import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/import/sources/custom_file/custom_card_entry.dart';
import '../../../core/import/sources/custom_file/custom_cards_import_service.dart';
import '../../../core/import/sources/custom_file/custom_cards_template.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/constants/platform_features.dart';
import '../../../shared/extensions/snackbar_extension.dart';
import '../../../shared/services/file_dialogs.dart';
import '../../../shared/theme/app_spacing.dart';
import '../../../shared/utils/custom_cards_parse_error_l10n.dart';
import '../providers/settings_provider.dart';
import '../screens/custom_cards_preview_screen.dart';
import '../widgets/import/import_file_field.dart';
import '../widgets/import/import_section_label.dart';
import '../widgets/import/import_start_button.dart';
import '../widgets/import/import_target_selector.dart';
import '../widgets/settings_group.dart';

/// Flow: JSON/CSV file pick → parse + validate → target collection →
/// preview screen with per-row checkboxes → import.
class CustomCardsImportContent extends ConsumerStatefulWidget {
  const CustomCardsImportContent({this.initialCollectionId, super.key});

  final int? initialCollectionId;

  @override
  ConsumerState<CustomCardsImportContent> createState() =>
      _CustomCardsImportContentState();
}

class _CustomCardsImportContentState
    extends ConsumerState<CustomCardsImportContent> {
  String? _fileName;
  List<CustomCardRow>? _rows;
  late ImportTarget _target = ImportTarget.initial(widget.initialCollectionId);
  bool _resolveFromSources = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _buildFileSection(context),
        if (_rows != null) ...<Widget>[
          const SizedBox(height: AppSpacing.md),
          _buildTargetSection(context),
        ],
      ],
    );
  }

  Widget _buildFileSection(BuildContext context) {
    final S l = S.of(context);
    return SettingsGroup(
      title: l.customImportTitle,
      children: <Widget>[
        ImportSectionLabel(l.customImportDescription),
        ImportFileField(
          fileName: _fileName,
          pickLabel: l.customImportSelectFile,
          onPick: _pickFile,
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.xs,
            AppSpacing.md,
            AppSpacing.md,
          ),
          child: Row(
            children: <Widget>[
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 40),
                  ),
                  onPressed: () => _saveTemplate(
                    fileName: CustomCardsTemplate.csvFileName,
                    content: CustomCardsTemplate.csv(),
                  ),
                  icon: const Icon(Icons.grid_on, size: 18),
                  label: Text(l.customImportCsvTemplate),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 40),
                  ),
                  onPressed: () => _saveTemplate(
                    fileName: CustomCardsTemplate.jsonFileName,
                    content: CustomCardsTemplate.json(),
                  ),
                  icon: const Icon(Icons.data_object, size: 18),
                  label: Text(l.customImportJsonTemplate),
                ),
              ),
            ],
          ),
        ),
        SwitchListTile(
          value: _resolveFromSources,
          onChanged: (bool value) =>
              setState(() => _resolveFromSources = value),
          title: Text(l.customImportResolveTitle),
          subtitle: Text(l.customImportResolveHint),
        ),
      ],
    );
  }

  Widget _buildTargetSection(BuildContext context) {
    final S l = S.of(context);
    return SettingsGroup(
      title: l.importTargetCollection,
      children: <Widget>[
        ImportTargetSelector(
          target: _target,
          showLabel: false,
          onChanged: (ImportTarget target) => setState(() => _target = target),
        ),
        ImportStartButton(
          label: l.customImportPreviewButton,
          icon: Icons.playlist_add_check,
          onPressed: _canPreview ? _openPreview : null,
        ),
      ],
    );
  }

  bool get _canPreview => _rows != null && _target.isChosen;

  Future<void> _pickFile() async {
    final S l = S.of(context);
    // Android's SAF does not reliably filter custom extensions.
    final bool useAny = kIsMobile;
    final PlatformFile? picked = await FilePicker.pickFile(
      dialogTitle: l.customImportSelectFile,
      type: useAny ? FileType.any : FileType.custom,
      allowedExtensions: useAny ? null : <String>['json', 'csv'],
    );

    if (picked == null) return;
    final Uint8List? bytes = await picked.readBytesOrNull();
    if (bytes == null || !mounted) return;

    final CustomCardsImportService service = ref.read(
      customCardsImportServiceProvider,
    );
    try {
      final List<CustomCardRow> rows = service.parseFile(
        bytes,
        fileName: picked.name,
      );
      if (!mounted) return;
      setState(() {
        _fileName = picked.name;
        _rows = rows;
      });
    } on CustomCardsParseException catch (e) {
      if (!mounted) return;
      context.showErrorSnack(localizedParseError(S.of(context), e.code));
    }
  }

  Future<void> _saveTemplate({
    required String fileName,
    required String content,
  }) async {
    final S l = S.of(context);
    final String? path = await saveBytesWithDialog(
      dialogTitle: fileName,
      fileName: fileName,
      bytes: utf8.encode(content),
    );
    if (path == null || !mounted) return;
    context.showSnack(l.customImportTemplateSaved);
  }

  Future<void> _openPreview() async {
    final List<CustomCardRow> rows = _rows!;
    final int? collectionId = _target.collectionId;
    final CustomCardsImportService service = ref.read(
      customCardsImportServiceProvider,
    );
    final Set<int> duplicates = await service.duplicateRowIndexes(
      collectionId: collectionId,
      rows: rows,
    );
    if (!mounted) return;

    final String author = ref.read(settingsNotifierProvider).authorName;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) => CustomCardsPreviewScreen(
          rows: rows,
          duplicateIndexes: duplicates,
          collectionId: collectionId,
          author: author,
          resolveFromSources: _resolveFromSources,
        ),
      ),
    );
  }
}
