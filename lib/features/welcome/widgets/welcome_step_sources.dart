import 'package:core/models/data_source.dart';
import 'package:core/models/media_type.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../features/settings/providers/settings_provider.dart';
import '../../../features/settings/widgets/inline_text_field.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/constants/media_type_theme.dart';
import '../../../shared/constants/source_catalog.dart';
import '../../../shared/theme/app_colors.dart';
import '../../../shared/theme/app_spacing.dart';
import '../../../shared/theme/app_typography.dart';
import '../../../shared/widgets/source_logo.dart';
import 'welcome_card.dart';
import 'welcome_chip.dart';
import 'welcome_hero.dart';
import 'welcome_reveal.dart';
import '../../../shared/constants/data_source_ui.dart';
import '../../../shared/constants/media_type_ui.dart';

/// Sources — every search provider with its logo and media types, plus inline
/// API-key fields for IGDB and TMDB.
class WelcomeStepSources extends StatelessWidget {
  const WelcomeStepSources({super.key});

  @override
  Widget build(BuildContext context) {
    final S l = S.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      child: Column(
        children: <Widget>[
          WelcomeReveal(
            index: 0,
            child: Padding(
              padding: const EdgeInsets.only(
                top: AppSpacing.sm,
                bottom: AppSpacing.xs,
              ),
              child: WelcomeHero(
                icon: Icons.hub_outlined,
                title: l.welcomeSourcesTitle,
                subtitle: l.welcomeSourcesSubtitle,
                compact: true,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          for (int i = 0; i < kDataSourceCatalog.length; i++) ...<Widget>[
            WelcomeReveal(
              index: i + 1,
              child: _SourceCard(info: kDataSourceCatalog[i]),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          const SizedBox(height: AppSpacing.sm),
        ],
      ),
    );
  }
}

/// One provider card: logo, media types, description and optional key editor.
class _SourceCard extends ConsumerWidget {
  const _SourceCard({required this.info});

  final SourceInfo info;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final S l = S.of(context);
    final SettingsState settings = ref.watch(settingsNotifierProvider);
    final DataSource source = info.source;

    return WelcomeCard(
      accent: source.color,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              SourceLogo(source: source, size: 30, showGlow: true),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  source.label,
                  style: AppTypography.h3,
                ),
              ),
              _KeyBadge(info: info, settings: settings),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            _description(l, source),
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: <Widget>[
              for (final MediaType mt in info.mediaTypes)
                WelcomeChip(
                  label: mt.localizedLabel(l),
                  color: MediaTypeTheme.colorFor(mt),
                  icon: MediaTypeTheme.iconFor(mt),
                ),
            ],
          ),
          if (info.keyRequirement != SourceKeyRequirement.none) ...<Widget>[
            const SizedBox(height: AppSpacing.ms),
            _KeyEditor(info: info),
          ],
        ],
      ),
    );
  }

  String _description(S l, DataSource source) => switch (source) {
        DataSource.tmdb => l.welcomeSourceDescTmdb,
        DataSource.tvmaze => l.welcomeSourceDescTvMaze,
        DataSource.tvdb => l.welcomeSourceDescTvdb,
        DataSource.igdb => l.welcomeSourceDescIgdb,
        DataSource.anilist => l.welcomeSourceDescAniList,
        DataSource.mangabaka => l.welcomeSourceDescMangaBaka,
        DataSource.mangadex => l.welcomeSourceDescMangaDex,
        DataSource.kitsu => l.welcomeSourceDescKitsu,
        DataSource.vndb => l.welcomeSourceDescVndb,
        DataSource.openLibrary => l.welcomeSourceDescOpenLibrary,
        DataSource.fantlab => l.welcomeSourceDescFantlab,
        DataSource.comicVine => l.welcomeSourceDescComicVine,
        DataSource.googleBooks => l.welcomeSourceDescGoogleBooks,
        DataSource.hardcover => l.welcomeSourceDescHardcover,
        DataSource.musicBrainz => l.welcomeSourceDescMusicBrainz,
        DataSource.podcastIndex => l.welcomeSourceDescPodcastIndex,
        _ => '',
      };
}

/// Inline API-key fields for IGDB (Client ID + Secret) or TMDB (key), saving
/// straight to the settings notifier. Owns its own field state.
class _KeyEditor extends ConsumerStatefulWidget {
  const _KeyEditor({required this.info});

  final SourceInfo info;

  @override
  ConsumerState<_KeyEditor> createState() => _KeyEditorState();
}

class _KeyEditorState extends ConsumerState<_KeyEditor> {
  String _clientId = '';
  String _clientSecret = '';
  String _tmdbKey = '';
  String _tvdbKey = '';
  String _comicVineKey = '';
  String _googleBooksKey = '';
  String _hardcoverKey = '';
  String _podcastIndexKey = '';
  String _podcastIndexSecret = '';

  // The signature needs both halves, so only persist once both are present.
  void _savePodcastIndex() {
    final String key = _podcastIndexKey.trim();
    final String secret = _podcastIndexSecret.trim();
    if (key.isEmpty || secret.isEmpty) return;
    ref
        .read(settingsNotifierProvider.notifier)
        .setPodcastIndexKeys(key, secret);
  }

  // IGDB needs both halves together, so only persist once both are present.
  void _saveIgdb() {
    final String id = _clientId.trim();
    final String secret = _clientSecret.trim();
    if (id.isEmpty || secret.isEmpty) return;
    ref
        .read(settingsNotifierProvider.notifier)
        .setCredentials(clientId: id, clientSecret: secret);
  }

  @override
  Widget build(BuildContext context) {
    final S l = S.of(context);
    final SettingsState settings = ref.watch(settingsNotifierProvider);
    final bool compact = MediaQuery.sizeOf(context).width < 600;

    switch (widget.info.source) {
      case DataSource.igdb:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            InlineTextField(
              label: l.credentialsClientId,
              value: _clientId,
              placeholder: settings.isIgdbKeyBuiltIn
                  ? l.credentialsUsingBuiltInKey
                  : l.credentialsClientIdHint,
              compact: compact,
              onChanged: (String v) {
                setState(() => _clientId = v);
                _saveIgdb();
              },
            ),
            const SizedBox(height: AppSpacing.sm),
            InlineTextField(
              label: l.credentialsClientSecret,
              value: _clientSecret,
              placeholder: settings.isIgdbKeyBuiltIn
                  ? l.credentialsUsingBuiltInKey
                  : l.credentialsClientSecretHint,
              obscureText: true,
              compact: compact,
              onChanged: (String v) {
                setState(() => _clientSecret = v);
                _saveIgdb();
              },
            ),
            const SizedBox(height: AppSpacing.sm),
            _GetKeyLink(url: widget.info.url),
            const SizedBox(height: AppSpacing.xs),
            Text(
              l.welcomeSourcesKeyOptionalHint,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textTertiary,
              ),
            ),
          ],
        );
      case DataSource.tmdb:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            InlineTextField(
              label: l.credentialsApiKey,
              value: _tmdbKey,
              placeholder: settings.isTmdbKeyBuiltIn
                  ? l.credentialsUsingBuiltInKey
                  : l.credentialsEnterTmdbKey,
              obscureText: true,
              compact: compact,
              onChanged: (String v) {
                setState(() => _tmdbKey = v);
                final String key = v.trim();
                if (key.isNotEmpty) {
                  ref
                      .read(settingsNotifierProvider.notifier)
                      .setTmdbApiKey(key);
                }
              },
            ),
            const SizedBox(height: AppSpacing.sm),
            _GetKeyLink(url: widget.info.url),
            const SizedBox(height: AppSpacing.xs),
            Text(
              l.welcomeSourcesKeyOptionalHint,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textTertiary,
              ),
            ),
          ],
        );
      case DataSource.tvdb:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            InlineTextField(
              label: l.credentialsApiKey,
              value: _tvdbKey,
              placeholder: settings.isTvdbKeyBuiltIn
                  ? l.credentialsUsingBuiltInKey
                  : l.credentialsEnterTvdbKey,
              obscureText: true,
              compact: compact,
              onChanged: (String v) {
                setState(() => _tvdbKey = v);
                final String key = v.trim();
                if (key.isNotEmpty) {
                  ref
                      .read(settingsNotifierProvider.notifier)
                      .setTvdbApiKey(key);
                }
              },
            ),
            const SizedBox(height: AppSpacing.sm),
            _GetKeyLink(url: widget.info.url),
            const SizedBox(height: AppSpacing.xs),
            Text(
              l.welcomeSourcesTvdbKeyHint,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textTertiary,
              ),
            ),
          ],
        );
      case DataSource.comicVine:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            InlineTextField(
              label: l.credentialsApiKey,
              value: _comicVineKey,
              placeholder: l.credentialsEnterComicVineKey,
              obscureText: true,
              compact: compact,
              onChanged: (String v) {
                setState(() => _comicVineKey = v);
                final String key = v.trim();
                if (key.isNotEmpty) {
                  ref
                      .read(settingsNotifierProvider.notifier)
                      .setComicVineApiKey(key);
                }
              },
            ),
            const SizedBox(height: AppSpacing.sm),
            _GetKeyLink(url: widget.info.url),
            const SizedBox(height: AppSpacing.xs),
            Text(
              l.welcomeSourcesKeyOptionalHint,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textTertiary,
              ),
            ),
          ],
        );
      case DataSource.googleBooks:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            InlineTextField(
              label: l.credentialsApiKey,
              value: _googleBooksKey,
              placeholder: l.credentialsEnterGoogleBooksKey,
              obscureText: true,
              compact: compact,
              onChanged: (String v) {
                setState(() => _googleBooksKey = v);
                ref
                    .read(settingsNotifierProvider.notifier)
                    .setGoogleBooksApiKey(v.trim());
              },
            ),
            const SizedBox(height: AppSpacing.sm),
            _GetKeyLink(url: widget.info.url),
            const SizedBox(height: AppSpacing.xs),
            Text(
              l.welcomeSourcesKeyOptionalHint,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textTertiary,
              ),
            ),
          ],
        );
      case DataSource.hardcover:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            InlineTextField(
              label: l.credentialsApiKey,
              value: _hardcoverKey,
              placeholder: l.credentialsEnterHardcoverKey,
              obscureText: true,
              compact: compact,
              onChanged: (String v) {
                setState(() => _hardcoverKey = v);
                ref
                    .read(settingsNotifierProvider.notifier)
                    .setHardcoverApiKey(v.trim());
              },
            ),
            const SizedBox(height: AppSpacing.sm),
            _GetKeyLink(url: widget.info.url),
            const SizedBox(height: AppSpacing.xs),
            Text(
              l.welcomeSourcesHardcoverTokenHint,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textTertiary,
              ),
            ),
          ],
        );
      case DataSource.podcastIndex:
        final bool builtIn = settings.isPodcastIndexKeyBuiltIn;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            InlineTextField(
              label: l.credentialsApiKey,
              value: _podcastIndexKey,
              placeholder: builtIn
                  ? l.credentialsUsingBuiltInKey
                  : l.credentialsEnterPodcastIndexKey,
              obscureText: true,
              compact: compact,
              onChanged: (String v) {
                setState(() => _podcastIndexKey = v);
                _savePodcastIndex();
              },
            ),
            const SizedBox(height: AppSpacing.sm),
            InlineTextField(
              label: l.credentialsApiSecret,
              value: _podcastIndexSecret,
              placeholder: builtIn
                  ? l.credentialsUsingBuiltInKey
                  : l.credentialsEnterPodcastIndexSecret,
              obscureText: true,
              compact: compact,
              onChanged: (String v) {
                setState(() => _podcastIndexSecret = v);
                _savePodcastIndex();
              },
            ),
            const SizedBox(height: AppSpacing.sm),
            _GetKeyLink(url: widget.info.url),
            const SizedBox(height: AppSpacing.xs),
            Text(
              l.welcomeSourcesKeyOptionalHint,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textTertiary,
              ),
            ),
          ],
        );
      default:
        return const SizedBox.shrink();
    }
  }
}

/// Status pill on a source card: built-in / saved / required / no key.
class _KeyBadge extends StatelessWidget {
  const _KeyBadge({required this.info, required this.settings});

  final SourceInfo info;
  final SettingsState settings;

  @override
  Widget build(BuildContext context) {
    final S l = S.of(context);
    final (String label, Color color) = _resolve(l);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: color.withAlpha(28),
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 9.5,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.3,
          color: color,
        ),
      ),
    );
  }

  (String, Color) _resolve(S l) {
    switch (info.keyRequirement) {
      case SourceKeyRequirement.none:
        return (l.welcomeSourcesNoKeyNeeded, AppColors.success);
      case SourceKeyRequirement.mandatory:
        if (info.source == DataSource.tvdb) {
          if (settings.isTvdbKeyBuiltIn) {
            return (l.welcomeApiBuiltInKey, AppColors.success);
          }
          return settings.hasTvdbKey
              ? (l.welcomeSourcesKeySaved, AppColors.success)
              : (l.welcomeApiRequired, AppColors.brand);
        }
        if (info.source == DataSource.hardcover) {
          return settings.hasHardcoverKey
              ? (l.welcomeSourcesKeySaved, AppColors.success)
              : (l.welcomeApiRequired, AppColors.brand);
        }
        if (settings.isIgdbKeyBuiltIn) {
          return (l.welcomeApiBuiltInKey, AppColors.success);
        }
        if (settings.hasCredentials) {
          return (l.welcomeSourcesKeySaved, AppColors.success);
        }
        return (l.welcomeApiRequired, AppColors.brand);
      case SourceKeyRequirement.recommended:
        // ComicVine has no built-in key; TMDB may use one.
        if (info.source == DataSource.tmdb && settings.isTmdbKeyBuiltIn) {
          return (l.welcomeApiBuiltInKey, AppColors.success);
        }
        if (info.source == DataSource.podcastIndex &&
            settings.isPodcastIndexKeyBuiltIn) {
          return (l.welcomeApiBuiltInKey, AppColors.success);
        }
        final bool hasKey = switch (info.source) {
          DataSource.comicVine => settings.hasComicVineKey,
          DataSource.googleBooks => settings.hasGoogleBooksKey,
          DataSource.podcastIndex => settings.hasPodcastIndexKeys,
          _ => settings.hasTmdbKey,
        };
        if (hasKey) {
          return (l.welcomeSourcesKeySaved, AppColors.success);
        }
        return (l.welcomeApiRecommended, AppColors.textTertiary);
    }
  }
}

/// "Get a key ↗" link that opens the provider website.
class _GetKeyLink extends StatelessWidget {
  const _GetKeyLink({required this.url});

  final String url;

  @override
  Widget build(BuildContext context) {
    final S l = S.of(context);
    return InkWell(
      onTap: () => launchUrl(
        Uri.parse(url),
        mode: LaunchMode.externalApplication,
      ),
      borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(Icons.open_in_new, size: 13, color: AppColors.brand),
            const SizedBox(width: AppSpacing.xs),
            Text(
              l.welcomeSourcesGetKey,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.brand,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
