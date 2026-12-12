import 'dart:async';

import 'package:core/models/collection_import.dart';
import 'package:core/models/import_source_kind.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/api/api_error_extract.dart';
import '../../../core/api/simkl_api.dart';
import '../../../core/import/import_progress.dart';
import '../../../core/import/sources/anilist/anilist_import_service.dart'
    show ImportMode;
import '../../../core/import/sources/simkl/simkl_import_service.dart';
import '../../../core/selfhost/server_credentials.dart';
import '../../../core/services/import_service.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/constants/api_defaults.dart';
import '../../../shared/extensions/snackbar_extension.dart';
import '../../../shared/theme/app_colors.dart';
import '../../../shared/theme/app_spacing.dart';
import '../../../shared/theme/app_typography.dart';
import '../../../shared/utils/url_launch.dart';
import '../providers/settings_provider.dart';
import '../widgets/import/import_mode_selector.dart';
import '../widgets/import/import_progress_group.dart';
import '../widgets/import/import_runner.dart';
import '../widgets/import/import_source_scaffold.dart';
import '../widgets/import/import_target_selector.dart';

/// keeps it in memory only unless the user opts into persisting it.
class SimklImportContent extends ConsumerStatefulWidget {
  const SimklImportContent({this.initialCollectionId, super.key});

  final int? initialCollectionId;

  @override
  ConsumerState<SimklImportContent> createState() => _SimklImportContentState();
}

class _SimklImportContentState extends ConsumerState<SimklImportContent>
    with InlineImportRunner<SimklImportContent> {
  final TextEditingController _newNameController = TextEditingController();
  final TextEditingController _clientIdController = TextEditingController();

  // -- Auth state.
  bool _rememberClientId = true;
  String? _token;
  String? _accountName;
  bool _checkingAccount = false;
  bool _rememberToken = false;
  SimklPin? _pin;
  bool _requestingPin = false;
  bool _pinExpired = false;
  Timer? _pollTimer;
  DateTime? _pinDeadline;
  bool _polling = false;

  // -- Import state.
  ImportMode _mode = ImportMode.newOnly;
  late ImportTarget _target = ImportTarget.initial(widget.initialCollectionId);

  @override
  void initState() {
    super.initState();
    final SharedPreferences prefs = ref.read(sharedPreferencesProvider);
    final SimklApi api = ref.read(simklApiProvider);

    // Client id: builds with a baked-in key just work, nothing is shown.
    // Keyless builds (F-Droid, self-built) ask for the user's own key.
    _rememberClientId =
        prefs.getBool(SettingsKeys.simklRememberClientId) ?? true;
    if (_needsClientId) {
      final String? savedClientId = prefs.getString(SettingsKeys.simklClientId);
      if (savedClientId != null && savedClientId.isNotEmpty) {
        api.setClientId(savedClientId);
        _clientIdController.text = savedClientId;
      }
    }

    _rememberToken = prefs.getBool(SettingsKeys.simklRememberToken) ?? false;
    if (_rememberToken) {
      final String? saved = prefs.getString(SettingsKeys.simklAccessToken);
      if (saved != null && saved.isNotEmpty) {
        _token = saved;
        api.setAccessToken(saved);
        unawaited(_verifyAccount());
      }
    }
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    _newNameController.dispose();
    _clientIdController.dispose();
    super.dispose();
  }

  /// True only in builds without a baked-in `SIMKL_CLIENT_ID`.
  bool get _needsClientId => !ApiDefaults.hasSimklClientId;

  bool get _canStart {
    if (isImporting) return false;
    if (_token == null) return false;
    return _target.isChosen;
  }

  @override
  Widget build(BuildContext context) {
    final S l = S.of(context);
    final ImportProgress? progress = importProgress;

    return ImportSourceScaffold(
      title: l.simklImportTitle,
      subtitle: l.simklImportSubtitle,
      startLabel: l.importStart,
      onStart: _canStart ? _startImport : null,
      progress: isImporting && progress != null
          ? _buildProgress(l, progress)
          : null,
      fields: <Widget>[
        _buildAccountSection(l),
        ImportModeSelector(
          mode: _mode,
          enabled: !isImporting,
          overwriteSubtitle: l.simklImportModeOverwriteSubtitle,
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

  Widget _buildAccountSection(S l) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (_token == null && _needsClientId) _buildClientIdField(l),
        if (_token != null)
          _buildConnectedRow(l)
        else if (_pin != null)
          _buildPinBlock(l)
        else
          _buildGetPinBlock(l),
        CheckboxListTile(
          value: _rememberToken,
          onChanged: isImporting
              ? null
              : (bool? v) => _setRememberToken(v ?? false),
          title: Text(l.simklRememberToken, style: AppTypography.bodySmall),
          subtitle: Text(
            l.simklRememberTokenSubtitle,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textTertiary,
            ),
          ),
          controlAffinity: ListTileControlAffinity.leading,
          dense: true,
        ),
      ],
    );
  }

  /// Only rendered in builds without a baked-in key (F-Droid, self-built),
  /// where the import needs the user's own `client_id`.
  Widget _buildClientIdField(S l) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (_clientIdController.text.trim().isEmpty) ...<Widget>[
            Row(
              children: <Widget>[
                Icon(Icons.key_off, size: 16, color: AppColors.warning),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    l.simklClientIdRequired,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.warning,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          TextField(
            controller: _clientIdController,
            enabled: !isImporting && _pin == null,
            decoration: InputDecoration(
              labelText: l.simklClientIdLabel,
              prefixIcon: const Icon(Icons.key_outlined),
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: AppSpacing.xs),
          InkWell(
            onTap: () =>
                launchExternalUrl('https://simkl.com/settings/developer/'),
            borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(Icons.open_in_new, size: 13, color: AppColors.brand),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    l.simklGetClientId,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.brand,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
          CheckboxListTile(
            value: _rememberClientId,
            onChanged: isImporting
                ? null
                : (bool? v) => _setRememberClientId(v ?? true),
            title: Text(
              l.simklRememberClientId,
              style: AppTypography.bodySmall,
            ),
            controlAffinity: ListTileControlAffinity.leading,
            dense: true,
            contentPadding: EdgeInsets.zero,
          ),
        ],
      ),
    );
  }

  Widget _buildGetPinBlock(S l) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (_pinExpired) ...<Widget>[
            Text(
              l.simklPinExpired,
              style: AppTypography.bodySmall.copyWith(color: AppColors.warning),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          OutlinedButton.icon(
            onPressed:
                _requestingPin ||
                    isImporting ||
                    (_needsClientId && _clientIdController.text.trim().isEmpty)
                ? null
                : _requestPin,
            icon: _requestingPin
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.pin_outlined),
            label: Text(_pinExpired ? l.simklGetNewPin : l.simklGetPin),
          ),
        ],
      ),
    );
  }

  Widget _buildPinBlock(S l) {
    final SimklPin pin = _pin!;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            l.simklPinPrompt,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
              border: Border.all(color: AppColors.surfaceBorder),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Flexible(
                  child: SelectableText(
                    pin.userCode,
                    style: AppTypography.h3.copyWith(
                      fontFamily: 'monospace',
                      letterSpacing: 8,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => _copyPin(pin.userCode),
                  icon: const Icon(Icons.copy, size: 18),
                  tooltip: l.copy,
                  visualDensity: VisualDensity.compact,
                  constraints: const BoxConstraints(),
                  padding: const EdgeInsets.all(AppSpacing.xs),
                  color: AppColors.textSecondary,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          InkWell(
            onTap: () => launchExternalUrl(pin.verificationUrl),
            borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(Icons.open_in_new, size: 13, color: AppColors.brand),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    l.simklOpenPinPage,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.brand,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          const LinearProgressIndicator(),
          const SizedBox(height: AppSpacing.xs),
          Text(
            l.simklWaitingConfirmation,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConnectedRow(S l) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      child: Row(
        children: <Widget>[
          if (_checkingAccount)
            const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          else
            Icon(
              Icons.check_circle,
              size: 16,
              color: AppColors.statusCompleted,
            ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              _checkingAccount
                  ? l.simklCheckingAccount
                  : l.simklConnectedAs(_accountName ?? 'Simkl'),
              style: AppTypography.body,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          TextButton.icon(
            onPressed: isImporting ? null : _disconnect,
            icon: const Icon(Icons.link_off, size: 16),
            label: Text(l.simklDisconnect),
          ),
        ],
      ),
    );
  }

  Widget _buildProgress(S l, ImportProgress progress) {
    final int? retryWait = progress.retryWaitSeconds;
    final String? currentItem = progress.currentItem;
    return ImportProgressGroup(
      title: retryWait != null
          ? l.simklImportRateLimitWait(
              retryWait,
              progress.retryAttempt ?? 1,
              progress.retryMaxAttempts ?? 4,
            )
          : switch (progress.stage) {
              ImportStage.reading => l.simklImportFetching,
              ImportStage.fetchingMovies ||
              ImportStage.fetchingTvShows ||
              ImportStage.fetchingAnime => l.simklImportFetchingDetails,
              ImportStage.restoringMedia => l.simklImportWatchHistory,
              ImportStage.completed => l.importComplete,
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

  void _copyPin(String userCode) {
    Clipboard.setData(ClipboardData(text: userCode));
    context.showSnack(S.of(context).simklPinCopied);
  }

  Future<void> _requestPin() async {
    final String clientId = _needsClientId
        ? _clientIdController.text.trim()
        : ApiDefaults.simklClientId;
    if (clientId.isEmpty) return;
    ref.read(simklApiProvider).setClientId(clientId);
    if (_needsClientId) _persistClientId(clientId);

    setState(() {
      _requestingPin = true;
      _pinExpired = false;
    });
    try {
      final SimklPin pin = await ref.read(simklApiProvider).requestPin();
      if (!mounted) return;
      setState(() {
        _pin = pin;
        _requestingPin = false;
        _pinDeadline = DateTime.now().add(Duration(seconds: pin.expiresIn));
      });
      _pollTimer?.cancel();
      _pollTimer = Timer.periodic(
        Duration(seconds: pin.interval < 1 ? 5 : pin.interval),
        (_) => _pollOnce(pin.userCode),
      );
    } on Exception catch (e) {
      if (!mounted) return;
      setState(() => _requestingPin = false);
      final ApiError err = extractApiError(e);
      context.showErrorSnack(err.message, detail: err.detail);
    }
  }

  Future<void> _pollOnce(String userCode) async {
    if (!mounted) return;
    // The timer does not await the tick, so a slow request would otherwise
    // stack requests on top of each other.
    if (_polling) return;
    if (_pinDeadline != null && DateTime.now().isAfter(_pinDeadline!)) {
      _pollTimer?.cancel();
      setState(() {
        _pin = null;
        _pinExpired = true;
      });
      return;
    }
    _polling = true;
    try {
      final String? token = await ref.read(simklApiProvider).pollPin(userCode);
      if (token == null || !mounted) return;
      _pollTimer?.cancel();
      await _onToken(token);
    } on SimklApiException catch (e) {
      // A transient poll failure is fine — the next tick retries. A client
      // id failure is not: stop and surface it.
      if (!e.isClientIdFailure || !mounted) return;
      _pollTimer?.cancel();
      setState(() => _pin = null);
      context.showErrorSnack(e.message, detail: e.detail);
    } finally {
      _polling = false;
    }
  }

  Future<void> _onToken(String token) async {
    ref.read(simklApiProvider).setAccessToken(token);
    final SharedPreferences prefs = ref.read(sharedPreferencesProvider);
    if (_rememberToken) {
      unawaited(prefs.setString(SettingsKeys.simklAccessToken, token));
    }
    setState(() {
      _token = token;
      _pin = null;
    });
    await _verifyAccount();
  }

  /// Fetches the account name so the user can spot a wrong browser session
  /// before anything is imported.
  Future<void> _verifyAccount() async {
    setState(() => _checkingAccount = true);
    try {
      final SimklUser user = await ref.read(simklApiProvider).getUserSettings();
      if (!mounted) return;
      setState(() {
        _accountName = user.name.isNotEmpty ? user.name : null;
        _checkingAccount = false;
      });
    } on Exception catch (e) {
      if (!mounted) return;
      setState(() => _checkingAccount = false);
      if (e is SimklApiException &&
          (e.statusCode == 401 || e.statusCode == 403)) {
        // The stored token is no longer valid — drop it.
        _disconnect();
        return;
      }
      final ApiError err = extractApiError(e);
      context.showErrorSnack(err.message, detail: err.detail);
    }
  }

  void _persistClientId(String clientId) {
    final SharedPreferences prefs = ref.read(sharedPreferencesProvider);
    if (_rememberClientId && clientId.isNotEmpty) {
      unawaited(
        prefs
            .setString(SettingsKeys.simklClientId, clientId)
            .then((_) => syncCredentialsToServer(prefs)),
      );
    } else {
      unawaited(prefs.remove(SettingsKeys.simklClientId));
    }
  }

  void _setRememberClientId(bool value) {
    final SharedPreferences prefs = ref.read(sharedPreferencesProvider);
    unawaited(prefs.setBool(SettingsKeys.simklRememberClientId, value));
    setState(() => _rememberClientId = value);
    _persistClientId(_clientIdController.text.trim());
  }

  void _setRememberToken(bool value) {
    final SharedPreferences prefs = ref.read(sharedPreferencesProvider);
    unawaited(prefs.setBool(SettingsKeys.simklRememberToken, value));
    if (value && _token != null) {
      unawaited(prefs.setString(SettingsKeys.simklAccessToken, _token!));
    } else if (!value) {
      unawaited(prefs.remove(SettingsKeys.simklAccessToken));
    }
    setState(() => _rememberToken = value);
  }

  void _disconnect() {
    _pollTimer?.cancel();
    ref.read(simklApiProvider).clearAccessToken();
    final SharedPreferences prefs = ref.read(sharedPreferencesProvider);
    unawaited(prefs.remove(SettingsKeys.simklAccessToken));
    setState(() {
      _token = null;
      _accountName = null;
      _pin = null;
      _pinExpired = false;
    });
  }

  String _defaultCollectionName(S l) {
    return l.simklImportNewCollectionDefault(_accountName ?? 'Simkl');
  }

  Future<void> _startImport() async {
    final S l = S.of(context);
    final String authorName = ref.read(settingsNotifierProvider).authorName;
    final String typedName = _newNameController.text.trim();
    final String newCollectionName = typedName.isEmpty
        ? _defaultCollectionName(l)
        : typedName;
    final SimklImportService service = ref.read(simklImportServiceProvider);

    await runInlineImport(
      source: ImportSourceKind.simkl,
      options: <String, Object?>{CollectionImportOption.mode: _mode.name},
      start: (void Function(ImportProgress) onProgress) => service.import(
        SimklImportOptions(
          mode: _mode,
          author: authorName,
          newCollectionName: newCollectionName,
          collectionId: _target.collectionId,
        ),
        onProgress: onProgress,
      ),
    );
  }
}
