import 'package:core/models/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/theme/app_spacing.dart';
import '../../../../shared/theme/app_typography.dart';
import '../../../../shared/widgets/collection_picker_field.dart';
import '../../../collections/providers/collections_provider.dart';
import 'import_section_label.dart';

/// Where an import lands: a collection the import creates, or an existing one.
class ImportTarget {
  const ImportTarget.createNew()
    : useNewCollection = true,
      selectedCollectionId = null;

  const ImportTarget.existing(this.selectedCollectionId)
    : useNewCollection = false;

  factory ImportTarget.initial(int? collectionId) => collectionId == null
      ? const ImportTarget.createNew()
      : ImportTarget.existing(collectionId);

  final bool useNewCollection;
  final int? selectedCollectionId;

  bool get isChosen => useNewCollection || selectedCollectionId != null;

  int? get collectionId => useNewCollection ? null : selectedCollectionId;
}

class ImportTargetSelector extends ConsumerWidget {
  const ImportTargetSelector({
    required this.target,
    required this.onChanged,
    this.enabled = true,
    this.showLabel = true,
    this.newNameController,
    this.newNameHint,
    this.onNewNameChanged,
    super.key,
  });

  final ImportTarget target;
  final ValueChanged<ImportTarget> onChanged;
  final bool enabled;
  final bool showLabel;

  /// Shown while "create new" is selected; omit when the source names the
  /// collection itself.
  final TextEditingController? newNameController;
  final String? newNameHint;
  final VoidCallback? onNewNameChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final S l = S.of(context);
    final TextEditingController? nameController = newNameController;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (showLabel) ImportSectionLabel(l.importTargetCollection),
        RadioGroup<bool>(
          groupValue: target.useNewCollection,
          onChanged: (bool? value) {
            if (value == null || !enabled) return;
            _select(useNew: value);
          },
          child: Column(
            children: <Widget>[
              ListTile(
                title: Text(l.importCreateNew),
                leading: const Radio<bool>(value: true),
                dense: true,
                onTap: enabled ? () => _select(useNew: true) : null,
              ),
              ListTile(
                title: Text(l.importUseExistingCollection),
                leading: const Radio<bool>(value: false),
                dense: true,
                onTap: enabled ? () => _select(useNew: false) : null,
              ),
            ],
          ),
        ),
        if (!target.useNewCollection)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: _buildPicker(l, ref.watch(collectionsProvider)),
          )
        else if (nameController != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: TextField(
              controller: nameController,
              enabled: enabled,
              decoration: InputDecoration(
                labelText: l.importNewCollectionName,
                hintText: newNameHint,
              ),
              onChanged: (_) => onNewNameChanged?.call(),
            ),
          ),
      ],
    );
  }

  void _select({required bool useNew}) {
    onChanged(
      useNew
          ? const ImportTarget.createNew()
          : ImportTarget.existing(target.selectedCollectionId),
    );
  }

  Widget _buildPicker(S l, AsyncValue<List<Collection>> collections) {
    return collections.when(
      data: (List<Collection> all) {
        if (all.isEmpty) {
          return Text(
            l.importNoCollections,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          );
        }
        final int? selected = target.selectedCollectionId;
        final bool selectedExists =
            selected != null && all.any((Collection c) => c.id == selected);
        return CollectionPickerField(
          value: selectedExists ? selected : null,
          hint: l.importSelectCollection,
          title: l.importSelectCollection,
          enabled: enabled,
          onChanged: (int? id) => onChanged(ImportTarget.existing(id)),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (Object e, StackTrace s) => Text(
        l.importErrorLoadingCollections,
        style: AppTypography.bodySmall.copyWith(color: AppColors.statusDropped),
      ),
    );
  }
}
