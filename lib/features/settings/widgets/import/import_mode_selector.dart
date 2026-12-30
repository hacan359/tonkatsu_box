import 'package:material_ui/material_ui.dart';

import '../../../../core/import/sources/anilist/anilist_import_service.dart'
    show ImportMode;
import '../../../../l10n/app_localizations.dart';
import 'import_section_label.dart';

class ImportModeSelector extends StatelessWidget {
  const ImportModeSelector({
    required this.mode,
    required this.onChanged,
    required this.overwriteSubtitle,
    this.enabled = true,
    super.key,
  });

  final ImportMode mode;
  final ValueChanged<ImportMode> onChanged;
  final String overwriteSubtitle;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final S l = S.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        ImportSectionLabel(l.importMode),
        RadioGroup<ImportMode>(
          groupValue: mode,
          onChanged: (ImportMode? value) {
            if (value == null || !enabled) return;
            onChanged(value);
          },
          child: Column(
            children: <Widget>[
              ListTile(
                title: Text(l.importModeNewOnly),
                subtitle: Text(l.importModeNewOnlySubtitle),
                leading: const Radio<ImportMode>(value: ImportMode.newOnly),
                dense: true,
                onTap: enabled ? () => onChanged(ImportMode.newOnly) : null,
              ),
              ListTile(
                title: Text(l.importModeOverwrite),
                subtitle: Text(overwriteSubtitle),
                leading: const Radio<ImportMode>(value: ImportMode.overwrite),
                dense: true,
                onTap: enabled ? () => onChanged(ImportMode.overwrite) : null,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
