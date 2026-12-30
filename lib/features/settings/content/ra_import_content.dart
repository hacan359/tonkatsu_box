import 'dart:async';

import 'package:core/models/collection_import.dart';
import 'package:core/models/import_source_kind.dart';
import 'package:core/models/ra_user_profile.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/api/api_error_extract.dart';
import '../../../core/api/ra_api.dart';
import '../../../core/import/import_progress.dart';
import '../../../core/import/sources/ra/ra_import_service.dart';
import '../../../core/selfhost/server_credentials.dart';
import '../../../core/services/import_service.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/extensions/snackbar_extension.dart';
import '../../../shared/theme/app_colors.dart';
import '../../../shared/theme/app_spacing.dart';
import '../../../shared/theme/app_typography.dart';
import '../providers/settings_provider.dart';
import '../widgets/import/import_helper_link.dart';
import '../widgets/import/import_notice.dart';
import '../widgets/import/import_progress_group.dart';
import '../widgets/import/import_runner.dart';
import '../widgets/import/import_section_label.dart';
import '../widgets/import/import_source_scaffold.dart';
import '../widgets/import/import_target_selector.dart';

/// Flow: credentials input → progress → result.
class RaImportContent extends ConsumerStatefulWidget {
  const RaImportContent({this.initialCollectionId, super.key});

  final int? initialCollectionId;

  @override
  ConsumerState<RaImportContent> createState() => _RaImportContentState();
}

class _RaImportContentState extends ConsumerState<RaImportContent>
    with InlineImportRunner<RaImportContent> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _apiKeyController = TextEditingController();

  bool _isCheckingProfile = false;
  RaUserProfile? _profile;

  bool _addToWishlist = true;

  late ImportTarget _target = ImportTarget.initial(widget.initialCollectionId);

  @override
  void initState() {
    super.initState();
    _loadSavedCredentials();
  }

  Future<void> _loadSavedCredentials() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? username = prefs.getString(SettingsKeys.raUsername);
    final String? apiKey = prefs.getString(SettingsKeys.raApiKey);
    if (username != null) _usernameController.text = username;
    if (apiKey != null) _apiKeyController.text = apiKey;
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _apiKeyController.dispose();
    super.dispose();
  }

  bool get _canStart =>
      _usernameController.text.trim().isNotEmpty &&
      _apiKeyController.text.trim().isNotEmpty &&
      _target.isChosen &&
      !isImporting &&
      _igdbConnected;

  bool get _igdbConnected =>
      ref.read(settingsNotifierProvider).connectionStatus ==
      ConnectionStatus.connected;

  @override
  Widget build(BuildContext context) {
    final S l = S.of(context);
    final ImportProgress? progress = importProgress;

    return ImportSourceScaffold(
      title: l.raImportTitle,
      subtitle: l.importIgdbMatchNote,
      notice: _igdbConnected
          ? null
          : ImportNotice(
              text: l.importIgdbRequired,
              icon: Icons.warning_amber,
              color: AppColors.statusDropped,
            ),
      startLabel: l.importStart,
      onStart: _canStart ? _startImport : null,
      progress: isImporting && progress != null
          ? _buildProgress(l, progress)
          : null,
      fields: <Widget>[
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              TextField(
                controller: _usernameController,
                enabled: !isImporting,
                decoration: InputDecoration(labelText: l.importUsername),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: _apiKeyController,
                enabled: !isImporting,
                obscureText: true,
                decoration: InputDecoration(labelText: l.credentialsApiKey),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: AppSpacing.xs),
              ImportHelperLink(
                text: l.raGetApiKey,
                url: 'https://retroachievements.org/controlpanel.php',
              ),
              const SizedBox(height: AppSpacing.md),
              OutlinedButton.icon(
                onPressed: isImporting || _isCheckingProfile
                    ? null
                    : _checkProfile,
                icon: _isCheckingProfile
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.verified_user_outlined, size: 18),
                label: Text(l.credentialsVerifyConnection),
              ),
            ],
          ),
        ),
        if (_profile != null) ...<Widget>[
          const SizedBox(height: AppSpacing.sm),
          _buildProfileCard(),
        ],
        const SizedBox(height: AppSpacing.sm),
        ImportSectionLabel(l.importOptions),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: CheckboxListTile(
            title: Text(l.raImportOptionWishlist, style: AppTypography.body),
            value: _addToWishlist,
            dense: true,
            controlAffinity: ListTileControlAffinity.leading,
            contentPadding: EdgeInsets.zero,
            onChanged: isImporting
                ? null
                : (bool? value) {
                    setState(() => _addToWishlist = value ?? true);
                  },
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

  Widget _buildProgress(S l, ImportProgress progress) {
    return ImportProgressGroup(
      title: switch (progress.stage) {
        ImportStage.reading => l.raImportFetchingLibrary,
        ImportStage.fetchingGames => l.raImportSearchingIgdb,
        ImportStage.completed => l.importComplete,
        _ => l.raImportMatching(progress.currentItem ?? ''),
      },
      progress: progress,
      stats: <Widget>[
        ImportStatRow.imported(l.raImportAdded(progress.imported)),
        ImportStatRow.updated(l.raImportUpdated(progress.updated)),
        ImportStatRow.wishlisted(l.raImportToWishlist(progress.wishlisted)),
      ],
    );
  }

  Future<void> _checkProfile() async {
    final String username = _usernameController.text.trim();
    final String apiKey = _apiKeyController.text.trim();
    if (username.isEmpty || apiKey.isEmpty) return;

    setState(() {
      _isCheckingProfile = true;
      _profile = null;
    });

    try {
      final RaApi api = RaApi();
      api.setCredentials(username: username, apiKey: apiKey);
      final RaUserProfile profile = await api.getUserProfile(username);

      // Persist credentials on successful verification: the achievement
      // refresh on the item card needs them without a full import.
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString(SettingsKeys.raUsername, username);
      await prefs.setString(SettingsKeys.raApiKey, apiKey);
      await syncCredentialsToServer(prefs);
      ref
          .read(raApiProvider)
          .setCredentials(username: username, apiKey: apiKey);

      if (mounted) {
        setState(() {
          _profile = profile;
          _isCheckingProfile = false;
        });
      }
    } on Exception catch (e) {
      if (!mounted) return;
      setState(() => _isCheckingProfile = false);
      final ApiError err = extractApiError(e);
      context.showErrorSnack(
        S.of(context).raConnectionFailed(err.message),
        detail: err.detail,
      );
    }
  }

  Widget _buildProfileCard() {
    final RaUserProfile profile = _profile!;
    final S l = S.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.success.withAlpha(20),
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
          border: Border.all(color: AppColors.success.withAlpha(77)),
        ),
        child: Row(
          children: <Widget>[
            if (profile.userPicUrl != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                child: Image.network(
                  profile.userPicUrl!,
                  width: 48,
                  height: 48,
                  errorBuilder: (
                    BuildContext context,
                    Object error,
                    StackTrace? stack,
                  ) => const Icon(Icons.person, size: 48),
                ),
              ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(profile.user, style: AppTypography.h3),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    '${l.raProfilePoints(profile.totalPoints)} \u2022 '
                    '${l.raProfileMemberSince(profile.memberSince.split(' ').first)}',
                    style: AppTypography.bodySmall,
                  ),
                  if (profile.richPresenceMsg != null &&
                      profile.richPresenceMsg!.isNotEmpty) ...<Widget>[
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      profile.richPresenceMsg!,
                      style: AppTypography.caption.copyWith(
                        color: AppColors.textTertiary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _startImport() async {
    final String username = _usernameController.text.trim();
    final String apiKey = _apiKeyController.text.trim();
    final String authorName = ref.read(settingsNotifierProvider).authorName;

    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(SettingsKeys.raUsername, username);
    await prefs.setString(SettingsKeys.raApiKey, apiKey);
    await syncCredentialsToServer(prefs);
    if (!mounted) return;

    final RaImportService service = ref.read(raImportServiceProvider);

    // The collection is created lazily inside the adapter, only after the RA
    // library loads, so a failed import never leaves an empty collection.
    await runInlineImport(
      source: ImportSourceKind.retroAchievements,
      options: <String, Object?>{
        CollectionImportOption.addToWishlist: _addToWishlist,
      },
      start: (void Function(ImportProgress) onProgress) {
        ref
            .read(raApiProvider)
            .setCredentials(username: username, apiKey: apiKey);
        return service.import(
          RaImportOptions(
            raUsername: username,
            author: authorName,
            newCollectionName: 'RA Games',
            addToWishlist: _addToWishlist,
            collectionId: _target.collectionId,
          ),
          onProgress: onProgress,
        );
      },
    );
  }
}
