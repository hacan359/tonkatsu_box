import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/glass_dialog.dart';
import '../../../../shared/theme/app_spacing.dart';

/// Pops a `Map<String, dynamic>` with `url` and `label` keys,
/// or `null` if the user cancelled.
class AddLinkDialog extends StatefulWidget {
  const AddLinkDialog({this.initialUrl, this.initialLabel, super.key});

  /// Non-null switches the dialog to edit mode.
  final String? initialUrl;

  final String? initialLabel;

  static Future<Map<String, dynamic>?> show(
    BuildContext context, {
    String? initialUrl,
    String? initialLabel,
  }) {
    return showGlassDialog<Map<String, dynamic>>(
      context: context,
      builder: (BuildContext context) {
        return AddLinkDialog(
          initialUrl: initialUrl,
          initialLabel: initialLabel,
        );
      },
    );
  }

  @override
  State<AddLinkDialog> createState() => _AddLinkDialogState();
}

class _AddLinkDialogState extends State<AddLinkDialog> {
  late final TextEditingController _urlController;
  late final TextEditingController _labelController;
  bool get _isEditing => widget.initialUrl != null;

  @override
  void initState() {
    super.initState();
    _urlController = TextEditingController(text: widget.initialUrl ?? '');
    _labelController = TextEditingController(text: widget.initialLabel ?? '');
  }

  @override
  void dispose() {
    _urlController.dispose();
    _labelController.dispose();
    super.dispose();
  }

  bool get _canSubmit {
    final String url = _urlController.text.trim();
    return url.startsWith('http://') || url.startsWith('https://');
  }

  void _submit() {
    if (!_canSubmit) return;

    final String url = _urlController.text.trim();
    final String label = _labelController.text.trim();

    Navigator.of(context).pop(<String, dynamic>{
      'url': url,
      'label': label.isNotEmpty ? label : url,
    });
  }

  @override
  Widget build(BuildContext context) {
    final S l = S.of(context);
    return GlassAlertDialog(
      scrollable: true,
      title: Text(_isEditing ? l.editLinkTitle : l.canvasAddLink),
      content: SizedBox(
        width: AppSpacing.dialogNarrowWidth,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              TextField(
                controller: _urlController,
                decoration: InputDecoration(
                  labelText: l.urlLabel,
                  hintText: l.urlHint,
                  border: const OutlineInputBorder(),
                ),
                autofocus: true,
                onChanged: (_) => setState(() {}),
                onSubmitted: (_) => _submit(),
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: _labelController,
                decoration: InputDecoration(
                  labelText: l.linkLabelOptional,
                  hintText: l.linkLabelHint,
                  border: const OutlineInputBorder(),
                ),
                onSubmitted: (_) => _submit(),
              ),
            ],
          ),
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l.cancel),
        ),
        FilledButton(
          onPressed: _canSubmit ? _submit : null,
          child: Text(_isEditing ? l.save : l.add),
        ),
      ],
    );
  }
}
