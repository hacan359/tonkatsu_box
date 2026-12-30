import 'dart:async';

import 'package:core/models/import_source_kind.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/import/import_progress.dart';
import '../../../core/import/sources/steam/steam_import_service.dart';
import '../../../core/services/import_service.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/theme/app_colors.dart';
import '../../../shared/theme/app_spacing.dart';
import '../../../shared/theme/app_typography.dart';
import '../providers/settings_provider.dart';
import '../widgets/import/import_helper_link.dart';
import '../widgets/import/import_notice.dart';
import '../widgets/import/import_progress_group.dart';
import '../widgets/import/import_runner.dart';
import '../widgets/import/import_source_scaffold.dart';
import '../widgets/import/import_target_selector.dart';

/// Flow: key input → progress → result.
class SteamImportContent extends ConsumerStatefulWidget {
  const SteamImportContent({this.initialCollectionId, super.key});

  final int? initialCollectionId;

  @override
  ConsumerState<SteamImportContent> createState() => _SteamImportContentState();
}

class _SteamImportContentState extends ConsumerState<SteamImportContent>
    with InlineImportRunner<SteamImportContent> {
  final TextEditingController _apiKeyController = TextEditingController();
  final TextEditingController _steamIdController = TextEditingController();

  bool _rememberCredentials = false;

  late ImportTarget _target = ImportTarget.initial(widget.initialCollectionId);

  @override
  void initState() {
    super.initState();
    final SharedPreferences prefs = ref.read(sharedPreferencesProvider);
    final bool remember =
        prefs.getBool(SettingsKeys.steamRememberCredentials) ?? false;
    if (!remember) return;
    final String? apiKey = prefs.getString(SettingsKeys.steamApiKey);
    final String? steamId = prefs.getString(SettingsKeys.steamId);
    if (apiKey != null) _apiKeyController.text = apiKey;
    if (steamId != null) _steamIdController.text = steamId;
    _rememberCredentials = true;
  }

  @override
  void dispose() {
    _apiKeyController.dispose();
    _steamIdController.dispose();
    super.dispose();
  }

  bool get _canStart =>
      _apiKeyController.text.trim().isNotEmpty &&
      _steamIdController.text.trim().isNotEmpty &&
      _target.isChosen &&
      !isImporting;

  bool get _igdbConnected =>
      ref.read(settingsNotifierProvider).connectionStatus ==
      ConnectionStatus.connected;

  @override
  Widget build(BuildContext context) {
    final S l = S.of(context);
    final ImportProgress? progress = importProgress;

    return ImportSourceScaffold(
      title: l.steamImportTitle,
      subtitle: l.importIgdbMatchNote,
      notice: _igdbConnected
          ? null
          : ImportNotice(
              text: l.importIgdbRequired,
              icon: Icons.warning_amber,
              color: AppColors.statusDropped,
            ),
      startLabel: l.steamImportButton,
      onStart: _canStart ? _startImport : null,
      progress: isImporting && progress != null
          ? _buildProgress(l, progress)
          : null,
      fields: <Widget>[
        _buildCredentialField(
          controller: _apiKeyController,
          label: l.steamImportApiKey,
          helperText: l.steamImportApiKeyHint,
          helperUrl: 'https://steamcommunity.com/dev/apikey',
        ),
        _buildCredentialField(
          controller: _steamIdController,
          label: l.steamImportSteamId,
          helperText: l.steamImportSteamIdHint,
          helperUrl: 'https://steamidfinder.com',
          keyboardType: TextInputType.number,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.xs,
          ),
          child: Row(
            children: <Widget>[
              Icon(Icons.public, size: 16, color: AppColors.textTertiary),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  l.steamImportPublicWarning,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textTertiary,
                  ),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
          child: CheckboxListTile(
            value: _rememberCredentials,
            onChanged: isImporting
                ? null
                : (bool? value) {
                    setState(() => _rememberCredentials = value ?? false);
                  },
            title: Text(
              l.steamImportRememberCredentials,
              style: AppTypography.bodySmall,
            ),
            controlAffinity: ListTileControlAffinity.leading,
            dense: true,
            contentPadding: EdgeInsets.zero,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        ImportTargetSelector(
          target: _target,
          enabled: !isImporting,
          onChanged: (ImportTarget target) => setState(() => _target = target),
        ),
      ],
    );
  }

  Widget _buildCredentialField({
    required TextEditingController controller,
    required String label,
    required String helperText,
    required String helperUrl,
    TextInputType? keyboardType,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          TextField(
            controller: controller,
            enabled: !isImporting,
            decoration: InputDecoration(labelText: label),
            keyboardType: keyboardType,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: AppSpacing.xs),
          ImportHelperLink(text: helperText, url: helperUrl),
        ],
      ),
    );
  }

  Widget _buildProgress(S l, ImportProgress progress) {
    final String? currentItem = progress.currentItem;
    return ImportProgressGroup(
      title: switch (progress.stage) {
        ImportStage.fetchingGames => l.steamImportFetchingLibrary,
        ImportStage.completed => l.importComplete,
        _ => l.steamImportMatching,
      },
      progress: progress,
      currentItemText: currentItem == null
          ? null
          : l.steamImportLookingUp(currentItem),
      stats: <Widget>[
        ImportStatRow.imported(l.steamImportImported(progress.imported)),
        ImportStatRow.wishlisted(l.steamImportWishlisted(progress.wishlisted)),
        ImportStatRow.updated(l.steamImportUpdated(progress.updated)),
      ],
    );
  }

  Future<void> _startImport() async {
    final String apiKey = _apiKeyController.text.trim();
    final String steamId = _steamIdController.text.trim();
    final String authorName = ref.read(settingsNotifierProvider).authorName;

    final SharedPreferences prefs = ref.read(sharedPreferencesProvider);
    if (_rememberCredentials) {
      unawaited(prefs.setString(SettingsKeys.steamApiKey, apiKey));
      unawaited(prefs.setString(SettingsKeys.steamId, steamId));
      unawaited(prefs.setBool(SettingsKeys.steamRememberCredentials, true));
    } else {
      unawaited(prefs.remove(SettingsKeys.steamApiKey));
      unawaited(prefs.remove(SettingsKeys.steamId));
      unawaited(prefs.setBool(SettingsKeys.steamRememberCredentials, false));
    }

    final SteamImportService service = ref.read(steamImportServiceProvider);

    // The collection is created lazily inside the adapter, only after the Steam
    // library loads, so a failed import never leaves an empty collection behind.
    await runInlineImport(
      source: ImportSourceKind.steam,
      start: (void Function(ImportProgress) onProgress) => service.import(
        SteamImportOptions(
          apiKey: apiKey,
          steamId: steamId,
          author: authorName,
          collectionId: _target.collectionId,
        ),
        onProgress: onProgress,
      ),
    );
  }
}
