// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class SEn extends S {
  SEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Tonkatsu Box';

  @override
  String get navMain => 'Main';

  @override
  String get navCollections => 'Collections';

  @override
  String get navWishlist => 'Wishlist';

  @override
  String get navSettings => 'Settings';

  @override
  String get navReleases => 'Releases';

  @override
  String get releasesEmpty => 'No tracked shows yet';

  @override
  String get releasesEmptyHint =>
      'Tap the bell on a TV show or anime to track new episodes.';

  @override
  String get releasesTrackShow => 'Track releases';

  @override
  String get releasesUntrackShow => 'Stop tracking';

  @override
  String get releasesViewDay => 'Day';

  @override
  String get releasesViewWeek => 'Week';

  @override
  String get releasesViewMonth => 'Month';

  @override
  String get releasesTabCalendar => 'Calendar';

  @override
  String get releasesTabAll => 'All releases';

  @override
  String get releasesToday => 'Today';

  @override
  String get refresh => 'Refresh';

  @override
  String get releasesNoEpisodes => 'No episodes';

  @override
  String releasesEpisode(int season, int episode) {
    return 'Season $season · Episode $episode';
  }

  @override
  String get calendarAdd => 'Add to calendar';

  @override
  String get calendarRemove => 'Remove from calendar';

  @override
  String get date => 'Date';

  @override
  String get calendarRepeat => 'Repeat';

  @override
  String get recurrenceOnce => 'Once';

  @override
  String get recurrenceWeekly => 'Weekly';

  @override
  String get recurrenceMonthly => 'Monthly';

  @override
  String get statusNotStarted => 'Not Started';

  @override
  String get statusPlaying => 'Playing';

  @override
  String get statusWatching => 'Watching';

  @override
  String get statusListening => 'Listening';

  @override
  String get statusReading => 'Reading';

  @override
  String get statusInProgress => 'In Progress';

  @override
  String get statusCompleted => 'Completed';

  @override
  String get statusDropped => 'Dropped';

  @override
  String get statusPlanned => 'Planned';

  @override
  String get statusReplay => 'Replay';

  @override
  String get statusIgnored => 'Ignored';

  @override
  String statusFilterSelected(int count) {
    return 'Statuses: $count';
  }

  @override
  String get rewatchCountEdit => 'Replay count';

  @override
  String get rewatchCountHint => 'Empty = not tracked';

  @override
  String get statusReplaying => 'Replaying';

  @override
  String get statusRewatching => 'Rewatching';

  @override
  String get statusRereading => 'Rereading';

  @override
  String get statusRelistening => 'Relistening';

  @override
  String get all => 'All';

  @override
  String get mediaTypeGame => 'Game';

  @override
  String get mediaTypeMovie => 'Movie';

  @override
  String get mediaTypeTvShow => 'TV Show';

  @override
  String get mediaTypeAnimation => 'Animation';

  @override
  String get mediaTypeVisualNovel => 'Visual Novel';

  @override
  String get mediaTypeManga => 'Manga';

  @override
  String get mediaTypeAnime => 'Anime';

  @override
  String get mediaTypeBook => 'Book';

  @override
  String get mediaTypeAudio => 'Audio';

  @override
  String get mediaTypeCustom => 'Custom';

  @override
  String get sortManualDisplay => 'Manual';

  @override
  String get sortManualDesc => 'Custom order';

  @override
  String get sortDateDisplay => 'Date Added';

  @override
  String get sortDateDesc => 'Newest first';

  @override
  String get status => 'Status';

  @override
  String get movieStatusReleased => 'Released';

  @override
  String get movieStatusCompleted => 'Completed';

  @override
  String get movieStatusPostProduction => 'Filming / Post-production';

  @override
  String get movieStatusPreProduction => 'Pre-production';

  @override
  String get movieStatusAnnounced => 'Announced';

  @override
  String get sortStatusDesc => 'Active first';

  @override
  String get name => 'Name';

  @override
  String get sortNameShort => 'A-Z';

  @override
  String get rating => 'Rating';

  @override
  String get sortRatingDesc => 'Highest first';

  @override
  String get sortFavoriteDesc => 'Favorites first';

  @override
  String get sortExternalRatingDisplay => 'External Rating';

  @override
  String get sortExternalRatingShort => 'IGDB/TMDB';

  @override
  String get sortLastActivityDisplay => 'Last Activity';

  @override
  String get sortLastActivityShort => 'Activity';

  @override
  String get sortLastActivityDesc => 'Recent first';

  @override
  String get sortStartDateDisplay => 'Start Date';

  @override
  String get sortStartDateShort => 'Started';

  @override
  String get sortCompletionDateDisplay => 'Completion Date';

  @override
  String get sortCompletionDateShort => 'Finished';

  @override
  String get sortReleaseDateDisplay => 'Release Date';

  @override
  String get sortReleaseDateShort => 'Released';

  @override
  String get sortDateOldest => 'Oldest first';

  @override
  String get sortStatusFinished => 'Finished first';

  @override
  String get sortRatingLowest => 'Lowest first';

  @override
  String get sortFavoriteLast => 'Favorites last';

  @override
  String get searchSortRelevanceShort => 'Rel';

  @override
  String get searchSortRatingShort => 'Rate';

  @override
  String get searchSortRatingDisplay => 'Rating';

  @override
  String get cancel => 'Cancel';

  @override
  String get confirm => 'OK';

  @override
  String get restore => 'Restore';

  @override
  String get create => 'Create';

  @override
  String get save => 'Save';

  @override
  String get add => 'Add';

  @override
  String get delete => 'Delete';

  @override
  String get rename => 'Rename';

  @override
  String get retry => 'Retry';

  @override
  String get edit => 'Edit';

  @override
  String get done => 'Done';

  @override
  String get clear => 'Clear';

  @override
  String get reset => 'Reset';

  @override
  String get search => 'Search';

  @override
  String get open => 'Open';

  @override
  String get remove => 'Remove';

  @override
  String get moveToTop => 'Move to top';

  @override
  String get moveToBottom => 'Move to bottom';

  @override
  String get favorite => 'Favorite';

  @override
  String get randomPick => 'Random';

  @override
  String get randomPickEmpty => 'Nothing to pick from';

  @override
  String get newYearGreeting => 'Happy New Year!';

  @override
  String get addToFavorites => 'Add to favorites';

  @override
  String get removeFromFavorites => 'Remove from favorites';

  @override
  String bulkSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count selected',
      one: '1 selected',
    );
    return '$_temp0';
  }

  @override
  String get bulkClearSelection => 'Clear selection';

  @override
  String get selectAll => 'Select all';

  @override
  String get bulkMove => 'Move selected to collection';

  @override
  String get bulkCopy => 'Copy selected to collection';

  @override
  String get bulkChangeStatus => 'Change status';

  @override
  String bulkRemoveConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return 'Remove $_temp0 from this collection?';
  }

  @override
  String bulkResult(int done, int skipped) {
    return 'Done: $done • Duplicates: $skipped';
  }

  @override
  String bulkRemoved(int count) {
    return 'Removed: $count';
  }

  @override
  String bulkStatusUpdated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return 'Status updated for $_temp0';
  }

  @override
  String get bulkAddTags => 'Add tags';

  @override
  String get bulkRemoveTags => 'Remove tags';

  @override
  String bulkAddTagsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return 'Add tags to $_temp0';
  }

  @override
  String bulkRemoveTagsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return 'Remove tags from $_temp0';
  }

  @override
  String bulkTagsAdded(int count) {
    return 'Tags added: $count';
  }

  @override
  String bulkTagsRemoved(int count) {
    return 'Tags removed: $count';
  }

  @override
  String get bulkTagsUnchanged => 'Nothing to change';

  @override
  String get bulkExportPngTitle => 'Export as PNG';

  @override
  String get columnsCount => 'Columns';

  @override
  String bulkExportPngItemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String bulkExportPngItemsCountPreview(int total, int preview) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total items',
      one: '1 item',
    );
    return '$_temp0 ($preview shown in preview)';
  }

  @override
  String bulkExportPngPreparing(int done, int total) {
    return 'Preparing covers: $done / $total';
  }

  @override
  String get bulkExportPngSave => 'Save PNG';

  @override
  String get imageSaved => 'Image saved';

  @override
  String get bulkExportPngFailed => 'Failed to save image';

  @override
  String get back => 'Back';

  @override
  String get next => 'Next';

  @override
  String get skip => 'Skip';

  @override
  String get update => 'Update';

  @override
  String get test => 'Test';

  @override
  String get close => 'Close';

  @override
  String get keep => 'Keep';

  @override
  String get change => 'Change';

  @override
  String get settingsProfile => 'Collection author';

  @override
  String get settingsProfileSubtitle => 'Author name for your collections';

  @override
  String get settingsAuthorName => 'Author name';

  @override
  String get settingsCredentialsSubtitle => 'IGDB, SteamGridDB, TMDB API keys';

  @override
  String get settingsCacheSubtitle => 'Offline mode and cover storage';

  @override
  String get settingsDatabaseSubtitle => 'Export, import, reset';

  @override
  String get settingsTraktImportSubtitle => 'Watch history, ratings, watchlist';

  @override
  String get settingsKinoriumImport => 'Kinorium Import';

  @override
  String get settingsKinoriumImportSubtitle =>
      'Movies & shows from a CSV export';

  @override
  String get settingsDebug => 'Debug';

  @override
  String get settingsDebugSubtitle => 'Developer tools';

  @override
  String get settingsDebugSubtitleNoKey =>
      'Set SteamGridDB key first for some tools';

  @override
  String get settingsHelp => 'Help';

  @override
  String get settingsWelcomeGuide => 'Welcome Guide';

  @override
  String get settingsWelcomeGuideSubtitle =>
      'Getting started with Tonkatsu Box';

  @override
  String get settingsAbout => 'About';

  @override
  String get settingsVersion => 'Version';

  @override
  String get settingsCreditsLicenses => 'Credits & Licenses';

  @override
  String get settingsChangelog => 'What\'s New';

  @override
  String get settingsChangelogEmpty => 'No release notes available';

  @override
  String get settingsCreditsLicensesSubtitle =>
      'TMDB, IGDB, SteamGridDB, open-source licenses';

  @override
  String get settingsError => 'Error';

  @override
  String get settingsAppLanguage => 'App Language';

  @override
  String get settingsConnections => 'Connections';

  @override
  String get settingsApiKeys => 'API Keys';

  @override
  String get credentialsServerTokenLabel => 'Server access token';

  @override
  String get credentialsServerTokenHint =>
      'Needed only when the server runs with TONKATSU_AUTH=token. Saving restarts the app.';

  @override
  String get credentialsServerTokenSaved => 'Server token saved';

  @override
  String get serverTokenTitle => 'Server access token';

  @override
  String get serverTokenBody =>
      'This server asks for an access token. It is printed in the server log as a sign-in link on every start and kept in the auth_token file in the data folder.';

  @override
  String get serverTokenFieldLabel => 'Token';

  @override
  String get serverTokenConnect => 'Connect';

  @override
  String get serverTokenRejected => 'The server rejected this token';

  @override
  String get credentialsServerManagedTitle => 'Keys are stored on the server';

  @override
  String get credentialsServerManagedBody =>
      'Anything entered below is saved on the selfhost server, not in this browser — that is where requests to the APIs are made from. You can also load them from a config file exported on desktop.';

  @override
  String get credentialsUploadFromConfig => 'Load keys from a config file';

  @override
  String get credentialsUploadNoKeys => 'No API keys in that file';

  @override
  String credentialsUploadDone(int count) {
    return '$count keys stored on the server';
  }

  @override
  String settingsApiKeysValue(int active, int total) {
    return '$active/$total';
  }

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get settingsAppearanceSubtitle => 'Language, display and content';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get settingsThemeSubtitle => 'App color theme';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsThemeSakura => 'Sakura';

  @override
  String get settingsThemePs1 => 'PS1 Retro';

  @override
  String get settingsThemeEva => 'Eva Azure';

  @override
  String get settingsSkin => 'Style';

  @override
  String get settingsSkinSubtitle => 'Glass or the classic look';

  @override
  String get settingsSkinGlass => 'Glass';

  @override
  String get settingsSkinClassic => 'Classic';

  @override
  String get settingsCardLook => 'Card style';

  @override
  String get settingsCardLookSubtitle => 'How posters look in grids';

  @override
  String get settingsCardLookClassic => 'Classic';

  @override
  String get settingsCardLookCurved => 'Curved glass';

  @override
  String get settingsCardLookSlab => 'Slab';

  @override
  String get settingsCardLookJewel => 'Jewel case';

  @override
  String get settingsCardLookCinema => 'Cinema';

  @override
  String get settingsCardLookShelf => 'Shelf';

  @override
  String get settingsCardLookTilt => 'Tilt';

  @override
  String get settingsCardLookKino => 'Hover sheet';

  @override
  String get settingsCardLookMinimal => 'Minimal';

  @override
  String get settingsCardLookRibbon => 'Ribbon';

  @override
  String get settingsProxy => 'Proxy';

  @override
  String get settingsProxySubtitle =>
      'Send the app\'s traffic through a local HTTP proxy';

  @override
  String get settingsProxyHint =>
      'Enter the local HTTP port your VPN app opens (the Clash mixed port is usually 7890). Addresses on your own network always connect directly.';

  @override
  String get settingsProxyEnabled => 'Enable proxy';

  @override
  String get settingsProxyHost => 'Host';

  @override
  String get settingsProxyPort => 'Port';

  @override
  String get settingsProxyInvalid =>
      'Enter a host name or IP address and a port from 1 to 65535';

  @override
  String get settingsWallpaper => 'Wallpaper';

  @override
  String get settingsWallpaperSubtitle => 'Picture behind the glass frame';

  @override
  String get settingsWallpaperDefault => 'Default';

  @override
  String get settingsWallpaperCustom => 'Your image';

  @override
  String get settingsWallpaperChoose => 'Choose image…';

  @override
  String get settingsWallpaperReset => 'Reset to default';

  @override
  String get settingsWallpaperError => 'Could not save the wallpaper';

  @override
  String get settingsAppLanguageSubtitle => 'Interface language';

  @override
  String get settingsContentLanguageSubtitle =>
      'For now TMDB only (movies and TV shows)';

  @override
  String get settingsDataSources => 'Data Sources';

  @override
  String get settingsDataSourcesSubtitle => 'IGDB, TMDB, SteamGridDB';

  @override
  String get settingsApiKeysSubtitle => 'Configure connections to databases';

  @override
  String get settingsStorage => 'Storage';

  @override
  String get settingsStorageSubtitle => 'Image cache and database';

  @override
  String get settingsBackup => 'Backup';

  @override
  String get settingsBackupSubtitle => 'Full data backup and restore';

  @override
  String get settingsBackupAll => 'Backup All Data';

  @override
  String get settingsBackupAllSubtitle =>
      'All collections, wishlist, and settings';

  @override
  String get settingsRestoreBackup => 'Restore from Backup';

  @override
  String get settingsRestoreBackupSubtitle => 'Import backup archive';

  @override
  String backupSuccess(int collections, int items) {
    return 'Backup saved: $collections collections, $items items';
  }

  @override
  String get restoreConfirmTitle => 'Restore Backup?';

  @override
  String restoreConfirmBody(int collections, int items, int wishlist) {
    return '$collections collections, $items items, $wishlist wishlist entries';
  }

  @override
  String get restoreConfirmHint => 'Existing collections will not be affected';

  @override
  String get restoreSettings => 'Restore settings';

  @override
  String get restoreWishlist => 'Restore wishlist';

  @override
  String restoreSuccess(int collections, int items) {
    return 'Restored $collections collections, $items items';
  }

  @override
  String get restoreInvalidArchive => 'Invalid backup archive';

  @override
  String get restoreProgressTitle => 'Restoring backup';

  @override
  String get restoreProgressWarning =>
      'Do not close the app. This may take several minutes for large backups.';

  @override
  String get restoreStageReading => 'Reading archive…';

  @override
  String restoreStageCollections(int current, int total) {
    return 'Restoring collections… ($current/$total)';
  }

  @override
  String get restoreStageWishlist => 'Restoring wishlist…';

  @override
  String get restoreStageSettings => 'Restoring settings…';

  @override
  String get restoreStageFinalizing => 'Finishing up…';

  @override
  String get settingsImport => 'Import';

  @override
  String get settingsImportSubtitle =>
      'Import collections from external services';

  @override
  String get settingsContentLanguage => 'Content Language';

  @override
  String get settingsData => 'Data';

  @override
  String settingsCacheValue(String size) {
    return '$size';
  }

  @override
  String get credentialsTitle => 'Credentials';

  @override
  String get credentialsWelcome => 'Welcome to Tonkatsu Box!';

  @override
  String get credentialsWelcomeHint =>
      'To get started, you need to set up your IGDB API credentials. Get your Client ID and Client Secret from the Twitch Developer Console.';

  @override
  String get credentialsCopyTwitchUrl => 'Copy Twitch Console URL';

  @override
  String credentialsUrlCopied(String url) {
    return 'URL copied: $url';
  }

  @override
  String get credentialsIgdbSection => 'IGDB API Credentials';

  @override
  String get credentialsClientId => 'Client ID';

  @override
  String get credentialsClientIdHint => 'Enter your Twitch Client ID';

  @override
  String get credentialsClientSecret => 'Client Secret';

  @override
  String get credentialsClientSecretHint => 'Enter your Twitch Client Secret';

  @override
  String get credentialsConnectionStatus => 'Connection Status';

  @override
  String get credentialsPlatformsSynced => 'Platforms synced';

  @override
  String get credentialsPlatformsAvailable => 'Platforms available';

  @override
  String get credentialsLastSync => 'Last sync';

  @override
  String get credentialsVerifyConnection => 'Verify Connection';

  @override
  String get credentialsRefreshPlatforms => 'Refresh Platforms';

  @override
  String get credentialsSteamGridDbSection => 'SteamGridDB API';

  @override
  String get credentialsApiKey => 'API Key';

  @override
  String get credentialsUsingBuiltInKey => 'Using built-in key';

  @override
  String get credentialsEnterSteamGridDbKey => 'Enter your SteamGridDB API key';

  @override
  String get credentialsTmdbSection => 'TMDB API (Movies & TV)';

  @override
  String get credentialsTvdbSection => 'TheTVDB API (Movies & TV)';

  @override
  String get credentialsEnterTmdbKey => 'Enter your TMDB API key (v3)';

  @override
  String get credentialsEnterTvdbKey => 'Enter your TheTVDB API key (v4)';

  @override
  String get credentialsComicVineSection => 'ComicVine API (Comics)';

  @override
  String get credentialsEnterComicVineKey => 'Enter your ComicVine API key';

  @override
  String get credentialsGoogleBooksSection => 'Google Books API (Books)';

  @override
  String get credentialsEnterGoogleBooksKey =>
      'Enter your Google Books API key (optional)';

  @override
  String get credentialsHardcoverSection => 'Hardcover API (Books)';

  @override
  String get credentialsEnterHardcoverKey => 'Enter your Hardcover API token';

  @override
  String get credentialsOwnKeyHint =>
      'For better rate limits we recommend using your own API key.';

  @override
  String get credentialsConnected => 'Connected';

  @override
  String get credentialsConnectionError => 'Connection Error';

  @override
  String get credentialsChecking => 'Checking...';

  @override
  String get credentialsNotConnected => 'Not Connected';

  @override
  String get credentialsEnterBoth =>
      'Please enter both Client ID and Client Secret';

  @override
  String get credentialsConnectedSynced => 'Connected & platforms synced!';

  @override
  String get credentialsConnectedSyncFailed =>
      'Connected, but platform sync failed';

  @override
  String get credentialsPlatformsSyncedOk => 'Platforms synced successfully!';

  @override
  String get credentialsDownloadingLogos => 'Downloading platform logos...';

  @override
  String credentialsDownloadedLogos(int count) {
    return 'Downloaded $count logos';
  }

  @override
  String get credentialsFailedDownloadLogos => 'Failed to download logos';

  @override
  String get credentialsApiKeySaved => 'API key saved';

  @override
  String get credentialsNoApiKey => 'No API key';

  @override
  String get credentialsResetToBuiltIn => 'Reset to built-in key';

  @override
  String get credentialsSteamGridDbKeyValid => 'SteamGridDB API key is valid';

  @override
  String get credentialsSteamGridDbKeyInvalid =>
      'SteamGridDB API key is invalid';

  @override
  String get credentialsTmdbKeyValid => 'TMDB API key is valid';

  @override
  String get credentialsTmdbKeyInvalid => 'TMDB API key is invalid';

  @override
  String get credentialsTvdbKeyValid => 'TheTVDB API key is valid';

  @override
  String get credentialsTvdbKeyInvalid => 'TheTVDB API key is invalid';

  @override
  String get credentialsComicVineKeyValid => 'ComicVine API key is valid';

  @override
  String get credentialsComicVineKeyInvalid => 'ComicVine API key is invalid';

  @override
  String get credentialsGoogleBooksKeyValid => 'Google Books API key is valid';

  @override
  String get credentialsGoogleBooksKeyInvalid =>
      'Google Books API key is invalid';

  @override
  String get credentialsHardcoverKeyValid => 'Hardcover API token is valid';

  @override
  String get credentialsHardcoverKeyInvalid =>
      'Hardcover API token is invalid or expired';

  @override
  String get credentialsEnterSteamGridDbKeyError =>
      'Please enter a SteamGridDB API key';

  @override
  String get credentialsEnterTmdbKeyError => 'Please enter a TMDB API key';

  @override
  String get credentialsTmdbKeySaved => 'TMDB API key saved';

  @override
  String timeAgo(int value, String unit) {
    return '$value $unit ago';
  }

  @override
  String timeUnitDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'days',
      one: 'day',
    );
    return '$_temp0';
  }

  @override
  String timeUnitHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'hours',
      one: 'hour',
    );
    return '$_temp0';
  }

  @override
  String timeUnitMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'minutes',
      one: 'minute',
    );
    return '$_temp0';
  }

  @override
  String get timeJustNow => 'Just now';

  @override
  String get cacheTitle => 'Cache';

  @override
  String get cacheImageCache => 'Image Cache';

  @override
  String get cacheOfflineMode => 'Offline mode';

  @override
  String get cacheOfflineModeSubtitle => 'Save images locally for offline use';

  @override
  String get cacheCacheFolder => 'Cache folder';

  @override
  String get cacheSelectFolder => 'Select folder';

  @override
  String get cacheCacheSize => 'Cache size';

  @override
  String get cacheClearCache => 'Remove unused images';

  @override
  String get cacheClearCacheTitle => 'Remove unused images?';

  @override
  String get cacheClearCacheMessage =>
      'Deletes downloaded covers for media that is no longer in any collection. Your custom covers and board images are kept.';

  @override
  String get cacheFolderUpdated => 'Cache folder updated';

  @override
  String cacheOrphansRemoved(int count) {
    return 'Removed unused images: $count';
  }

  @override
  String get cacheSelectFolderDialog => 'Select cache folder for images';

  @override
  String cacheCacheStats(int count, String size) {
    return '$count files, $size';
  }

  @override
  String get databaseTitle => 'Database';

  @override
  String get databaseConfiguration => 'Configuration';

  @override
  String get databaseConfigSubtitle =>
      'Export or import your API keys and settings.';

  @override
  String get databaseExportConfig => 'Export Config';

  @override
  String get databaseImportConfig => 'Import Config';

  @override
  String get databaseDangerZone => 'Danger Zone';

  @override
  String get databaseDangerZoneMessage =>
      'Clears all collections, games, movies, TV shows and board data. Settings and API keys will be preserved.';

  @override
  String get databaseResetDatabase => 'Reset Database';

  @override
  String get databaseResetTitle => 'Reset Database?';

  @override
  String get databaseResetMessage =>
      'This will permanently delete all your collections, games, movies, TV shows, episode progress, and board data.\n\nYour API keys and settings will be preserved.\n\nThis action cannot be undone.';

  @override
  String databaseConfigExported(String path) {
    return 'Config exported to $path';
  }

  @override
  String get databaseConfigImported => 'Config imported successfully';

  @override
  String get databaseReset => 'Database has been reset';

  @override
  String get storageLocationTitle => 'Data Location';

  @override
  String get storageLocationSubtitle =>
      'Folder that stores the database and profiles. Avoid folders that a cloud service syncs live (OneDrive, Syncthing): the database can get corrupted mid-write. To move data between devices, use export instead.';

  @override
  String get storageLocationDangerWarning =>
      'Warning: changing the data folder can lead to data loss. You do this at your own risk.';

  @override
  String get storageLocationFolder => 'Data folder';

  @override
  String get storageLocationFallbackWarning =>
      'Selected folder is unavailable, using the default one';

  @override
  String get storageLocationChange => 'Change Folder';

  @override
  String get storageLocationReset => 'Reset to Default';

  @override
  String get storageLocationSelectDialog => 'Select data folder';

  @override
  String storageLocationNotWritable(String path) {
    return 'No write access: $path';
  }

  @override
  String get storageLocationPermissionTitle => 'Storage Access Needed';

  @override
  String get storageLocationPermissionMessage =>
      'Android requires the \"All files access\" permission for a custom data folder. In the list that opens, find Tonkatsu Box, enable the access, then come back and pick the folder again.';

  @override
  String get storageLocationLegacyPermissionMessage =>
      'A custom data folder needs the Storage permission. Enable it in the app settings, then come back and pick the folder again.';

  @override
  String get storageLocationOpenSettings => 'Open Settings';

  @override
  String get storageLocationDbTooNew =>
      'The database in this folder was made by a newer app version. Update the app on this device first.';

  @override
  String get storageLocationDbCorrupted =>
      'The database in this folder is corrupted or incomplete. If a sync tool is still copying it, try again later.';

  @override
  String get storageLocationUseExistingTitle => 'Existing Data Found';

  @override
  String get storageLocationUseExistingMessage =>
      'The selected folder already contains a database. The app will switch to that data after restart.';

  @override
  String get storageLocationUseExistingConfirm => 'Use It';

  @override
  String get storageLocationCopyTitle => 'Copy Current Data?';

  @override
  String get storageLocationCopyMessage =>
      'The selected folder is empty. Your collections will be copied there; saved images will download again as needed. Data in the old folder stays untouched.';

  @override
  String get copy => 'Copy';

  @override
  String get storageLocationCopyImages => 'Copy the image cache too';

  @override
  String get storageLocationCopyImagesHint =>
      'Hero banners and saved covers — larger, but the new folder works offline without re-downloading';

  @override
  String get storageLocationCopyError =>
      'Failed to copy data to the selected folder';

  @override
  String get storageLocationResetTitle => 'Reset Data Folder?';

  @override
  String get storageLocationResetMessage =>
      'The app will switch back to the default data folder after restart. Data in the custom folder stays untouched.';

  @override
  String get storageLocationRestartTitle => 'Restart Required';

  @override
  String get storageLocationRestartMessage =>
      'The new data folder will be used after restart. Restart now?';

  @override
  String get storageLocationRestartNow => 'Restart';

  @override
  String get storageLocationRestartLater =>
      'The change will take effect after restart';

  @override
  String get backupRestoreTile => 'Restore the previous database';

  @override
  String get backupNone => 'No backup yet';

  @override
  String get backupRestoreConfirmTitle => 'Restore Previous Database?';

  @override
  String backupRestoreConfirmMessage(String date) {
    return 'Current data will be replaced with the backup from $date. The replaced data becomes the new backup, so restoring again undoes this.';
  }

  @override
  String get backupRestored => 'Database restored';

  @override
  String get backupRestoreError => 'Failed to restore the backup';

  @override
  String get backupRestartMessage =>
      'The restored data will be used after restart. Restart now?';

  @override
  String get lanSyncTitle => 'Network Sync';

  @override
  String get lanSyncOpenTile => 'Nearby devices';

  @override
  String get lanSyncTileSubtitle =>
      'Transfer data directly between devices on the same Wi-Fi network';

  @override
  String lanSyncVisibleAs(String name) {
    return 'This device is visible as $name';
  }

  @override
  String get lanSyncNoDevices =>
      'No devices found. Open this screen on both devices connected to the same Wi-Fi network. Access point isolation and VPNs block discovery.';

  @override
  String get lanSyncPull => 'Tap to get its data';

  @override
  String get lanSyncReceiveTitle => 'Replace Data?';

  @override
  String lanSyncReceiveMessage(
    String device,
    String date,
    int collections,
    int items,
  ) {
    return 'Data from $device, $date: $collections collections, $items items.\n\nCurrent data will be REPLACED. A backup copy stays next to the database.';
  }

  @override
  String get lanSyncReplace => 'Replace';

  @override
  String lanSyncWaiting(String name) {
    return 'Confirm the request on $name...';
  }

  @override
  String get lanSyncIncomingTitle => 'Data Request';

  @override
  String lanSyncIncomingMessage(String name) {
    return '$name wants to get a copy of your data. Allow?';
  }

  @override
  String get lanSyncAllow => 'Allow';

  @override
  String get lanSyncDenied => 'The other device declined the request';

  @override
  String get lanSyncManifestError => 'The device did not respond';

  @override
  String get lanSyncStartError =>
      'Could not start network sharing. Check the network connection and reopen this screen.';

  @override
  String get lanSyncReceiveError => 'Failed to get the data';

  @override
  String get lanSyncTooNew =>
      'The data on that device was made by a newer app version. Update the app on this device first.';

  @override
  String get lanSyncCorrupted =>
      'The transfer came through damaged. Try again.';

  @override
  String get lanSyncReceived => 'Data received';

  @override
  String get lanSyncReceivingImages => 'Transferring images...';

  @override
  String get lanSyncReceivingSettings => 'Transferring settings...';

  @override
  String get lanSyncImportConfig => 'Also transfer settings';

  @override
  String get lanSyncImportConfigSubtitle =>
      'Includes API keys. All or nothing.';

  @override
  String get lanSyncImagesWarning =>
      'Database received, but the images could not be transferred';

  @override
  String get lanSyncRestartMessage =>
      'The received data will be used after restart. Restart now?';

  @override
  String get lanSyncFirewallNote =>
      'Windows may ask for firewall permission on first start - allow access on private networks.';

  @override
  String get folderPickerNewFolder => 'New folder';

  @override
  String get folderPickerVolumeList => 'Storage devices';

  @override
  String get folderPickerInternalStorage => 'Internal storage';

  @override
  String get folderPickerSelect => 'Select';

  @override
  String get folderPickerFolderName => 'Folder name';

  @override
  String get folderPickerInvalidName => 'Invalid folder name';

  @override
  String get folderPickerEmpty => 'No subfolders';

  @override
  String get folderPickerReadError => 'Cannot read this folder';

  @override
  String get folderPickerCreateError => 'Could not create folder';

  @override
  String get traktTitle => 'Trakt Import';

  @override
  String get traktImportFrom => 'Import from Trakt.tv';

  @override
  String get traktImportDescription =>
      'Download your data from trakt.tv/users/YOU/data and select the ZIP file below.';

  @override
  String get traktZipFile => 'ZIP File';

  @override
  String get traktSelectZipFile => 'Select ZIP File';

  @override
  String get traktSelectZipExport => 'Select Trakt ZIP Export';

  @override
  String get preview => 'Preview';

  @override
  String traktUser(String username) {
    return 'Trakt user: $username';
  }

  @override
  String get traktWatchedMovies => 'Watched movies';

  @override
  String get traktWatchedShows => 'Watched shows';

  @override
  String get traktRatedMovies => 'Rated movies';

  @override
  String get traktRatedShows => 'Rated shows';

  @override
  String get traktWatchlist => 'Watchlist';

  @override
  String get importOptions => 'Options';

  @override
  String get traktImportWatched => 'Import watched items';

  @override
  String get traktImportWatchedDesc => 'Movies and TV shows as completed';

  @override
  String get traktImportRatings => 'Import ratings';

  @override
  String get traktImportRatingsDesc => 'Apply user ratings (1-10)';

  @override
  String get traktImportWatchlist => 'Import watchlist';

  @override
  String get traktImportWatchlistDesc => 'Add as planned or to wishlist';

  @override
  String get importTargetCollection => 'Target collection';

  @override
  String get importUseExistingCollection => 'Use existing collection';

  @override
  String get importStart => 'Start Import';

  @override
  String get traktRequiresOwnTmdbKey =>
      'Trakt import requires your own TMDB API key. Add it in Settings → Credentials.';

  @override
  String get traktInvalidExport => 'Invalid Trakt export';

  @override
  String get kinoriumImportFrom => 'Import from Kinorium';

  @override
  String get kinoriumImportDescription =>
      'Export your list from Kinorium (it arrives by email as a CSV) and select the file below.';

  @override
  String get kinoriumSelectCsvFile => 'Select CSV File';

  @override
  String get kinoriumSelectCsvExport => 'Select Kinorium CSV Export';

  @override
  String get kinoriumIsWatchlist => 'This is a \"Watchlist\" file';

  @override
  String get kinoriumIsWatchlistDesc =>
      'Import every title as planned instead of watched';

  @override
  String get kinoriumImportNotes => 'Import cast & crew';

  @override
  String get kinoriumImportNotesDesc =>
      'Add directors and actors to the item note';

  @override
  String get kinoriumImporting => 'Importing from Kinorium...';

  @override
  String get kinoriumRecommendOwnTmdbKey =>
      'Tip: a personal TMDB API key is recommended for large imports (Settings → API Keys), but it\'s optional — the built-in key works too.';

  @override
  String get kinoriumReasonNotFound => 'Not found on TMDB';

  @override
  String get kinoriumReasonApiError =>
      'TMDB error or rate limit — try again later';

  @override
  String kinoriumReasonUnsupportedType(String type) {
    return 'Unsupported type: $type';
  }

  @override
  String kinoriumReasonDuplicate(String title) {
    return 'Duplicate of \"$title\"';
  }

  @override
  String traktImportedItems(int count) {
    return 'Imported $count items';
  }

  @override
  String get traktImporting => 'Importing from Trakt';

  @override
  String get creditsTitle => 'Credits';

  @override
  String get creditsDataProviders => 'Data Providers';

  @override
  String get creditsTmdbAttribution =>
      'This product uses the TMDB API but is not endorsed or certified by TMDB.';

  @override
  String get creditsTvdbAttribution =>
      'Metadata provided by TheTVDB. Please consider adding missing information or subscribing.';

  @override
  String get creditsTvMazeAttribution => 'TV series data provided by TVmaze.';

  @override
  String get creditsIgdbAttribution => 'Game data provided by IGDB.';

  @override
  String get creditsSteamGridDbAttribution =>
      'Artwork provided by SteamGridDB.';

  @override
  String get creditsVndbAttribution => 'Visual novel data provided by VNDB.';

  @override
  String get creditsAniListAttribution => 'Manga data provided by AniList.';

  @override
  String get creditsMangaBakaAttribution => 'Manga data provided by MangaBaka.';

  @override
  String get creditsMangaDexAttribution => 'Manga data provided by MangaDex.';

  @override
  String get creditsKitsuAttribution => 'Manga data provided by Kitsu.';

  @override
  String get creditsOpenLibraryAttribution =>
      'Book data from Open Library (CC0 / ODbL).';

  @override
  String get creditsFantlabAttribution => 'Book data from Fantlab.';

  @override
  String get creditsComicVineAttribution =>
      'Comic data from ComicVine (non-commercial use).';

  @override
  String get creditsMusicBrainzAttribution =>
      'Music data from MusicBrainz, covers from the Cover Art Archive, listen counts from ListenBrainz.';

  @override
  String get creditsGoogleBooksAttribution => 'Book data from Google Books.';

  @override
  String get creditsHardcoverAttribution => 'Book data from Hardcover.';

  @override
  String get creditsOpenSource => 'Open Source';

  @override
  String get creditsOpenSourceDesc =>
      'Tonkatsu Box is free and open source software, released under the MIT License.';

  @override
  String get creditsViewLicenses => 'View Open Source Licenses';

  @override
  String get creditsDiscord => 'Join Discord';

  @override
  String get collectionsImportCollection => 'Import Collection';

  @override
  String get collectionsNoCollectionsYet => 'No Collections Yet';

  @override
  String get collectionsNoCollectionsHint =>
      'Tap + to create your first collection and start\norganizing your media library.';

  @override
  String get collectionsFailedToLoad => 'Failed to load collections';

  @override
  String collectionsCount(int count) {
    return 'Collections ($count)';
  }

  @override
  String get collectionsUncategorized => 'Uncategorized';

  @override
  String collectionsUncategorizedItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String get editCollection => 'Edit collection';

  @override
  String get collectionsRenamed => 'Collection updated';

  @override
  String collectionsFailedToRename(String error) {
    return 'Failed to save: $error';
  }

  @override
  String get collectionsDeleted => 'Collection deleted';

  @override
  String collectionsFailedToDelete(String error) {
    return 'Failed to delete: $error';
  }

  @override
  String collectionsFailedToCreate(String error) {
    return 'Failed to create collection: $error';
  }

  @override
  String collectionsImported(String name, int count) {
    return 'Imported \"$name\" with $count items';
  }

  @override
  String get collectionsImporting => 'Importing Collection';

  @override
  String get importTargetTitle => 'Import into...';

  @override
  String get importCreateNew => 'Create new collection';

  @override
  String get importUseExisting => 'Add to existing collection';

  @override
  String get importNoCollections => 'No collections available';

  @override
  String get importSelectCollection => 'Select collection';

  @override
  String get importErrorLoadingCollections => 'Error loading collections';

  @override
  String get importStartButton => 'Import';

  @override
  String get importUsername => 'Username';

  @override
  String get importUsernameHint => 'e.g. yourname';

  @override
  String get importMode => 'Mode';

  @override
  String get importModeNewOnly => 'Add new only';

  @override
  String get importModeNewOnlySubtitle =>
      'Skip items already in the collection';

  @override
  String get importModeOverwrite => 'Overwrite existing';

  @override
  String get importModeOverwriteSubtitle =>
      'Update progress, status and dates from the source';

  @override
  String get importNewCollectionName => 'Collection name';

  @override
  String importNewCollectionDefault(String source, String username) {
    return '$source Import — $username';
  }

  @override
  String get importFetchingBooks => 'Fetching book library...';

  @override
  String get importAddingItems => 'Importing entries';

  @override
  String importProcessingItem(String title) {
    return 'Processing: $title';
  }

  @override
  String importImportedCount(int count) {
    return '$count imported';
  }

  @override
  String importUpdatedCount(int count) {
    return '$count updated';
  }

  @override
  String importUserNotFound(String username) {
    return 'User \"$username\" was not found';
  }

  @override
  String importFailed(String error) {
    return 'Import failed: $error';
  }

  @override
  String get collectionNotFound => 'Collection not found';

  @override
  String get collectionAddItems => 'Add Items';

  @override
  String get collectionSwitchToList => 'Switch to List';

  @override
  String get collectionSwitchToBoard => 'Switch to Board';

  @override
  String get collectionUnlockBoard => 'Unlock board';

  @override
  String get collectionLockBoard => 'Lock board';

  @override
  String get collectionExport => 'Export';

  @override
  String get collectionNoItemsYet => 'No Items Yet';

  @override
  String get collectionEmpty => 'Empty Collection';

  @override
  String get collectionEmptyAddHint =>
      'Add items to start building your collection.';

  @override
  String get collectionEmptyReadonly => 'This collection is empty.';

  @override
  String get collectionDeleteEmptyPrompt =>
      'This collection is now empty. Delete it?';

  @override
  String get collectionRemoveItemTitle => 'Remove Item?';

  @override
  String collectionRemoveItemMessage(String name) {
    return 'Remove $name from this collection?';
  }

  @override
  String get collectionMoveToCollection => 'Move to Collection';

  @override
  String get collectionExportFormat => 'Export Format';

  @override
  String get collectionChooseExportFormat => 'Choose export format:';

  @override
  String get collectionExportLight => 'Light (.xcoll)';

  @override
  String get collectionExportLightDesc => 'Items only, smaller file';

  @override
  String get collectionExportFull => 'Full (.xcollx)';

  @override
  String get collectionExportFullDesc => 'With images & canvas — works offline';

  @override
  String get collectionExportIncludeUserData => 'Include personal data';

  @override
  String get collectionExportIncludeUserDataDesc =>
      'Status, dates, notes, episode progress';

  @override
  String get customItemCreate => 'Create Custom Item';

  @override
  String get title => 'Title';

  @override
  String get customItemTitleHint => 'e.g. My Homebrew Game';

  @override
  String get customItemAltTitle => 'Alternative title';

  @override
  String get customItemAltTitleHint => 'Original language name';

  @override
  String get customItemCoverUrl => 'Cover image URL';

  @override
  String get year => 'Year';

  @override
  String get genres => 'Genres';

  @override
  String get customItemGenresHint => 'e.g. RPG, Action, Puzzle';

  @override
  String get customItemAuthorsHint => 'e.g. Hideo Kojima, Yoji Shinkawa';

  @override
  String get customItemStudiosHint => 'e.g. Madhouse, MAPPA';

  @override
  String get creatorDirector => 'Director';

  @override
  String get creatorCreator => 'Creator';

  @override
  String get creatorDeveloper => 'Developer';

  @override
  String get creatorPublisher => 'Publisher';

  @override
  String get creatorStudio => 'Studio';

  @override
  String get creatorAuthor => 'Author';

  @override
  String get platform => 'Platform';

  @override
  String get customItemPlatformHint => 'e.g. PC, SNES, Custom';

  @override
  String get format => 'Format';

  @override
  String get progress => 'Progress';

  @override
  String get customMarkCompleted => 'Mark as completed';

  @override
  String get customUnitParts => 'Parts';

  @override
  String get customUnitEpisodes => 'Episodes';

  @override
  String get customUnitChapters => 'Chapters';

  @override
  String get customUnitPages => 'Pages';

  @override
  String get customUnitVolumes => 'Volumes';

  @override
  String get customUnitSeasons => 'Seasons';

  @override
  String get description => 'Description';

  @override
  String get customItemDescriptionHint => 'Brief description or notes';

  @override
  String get customItemMyNoteHint => 'Your note about this item';

  @override
  String get customItemTagsHint => 'Comma-separated, e.g. Backlog, Favorites';

  @override
  String get customItemOptionalFields => 'More fields';

  @override
  String get customItemEdit => 'Edit Custom Item';

  @override
  String get customItemFillFromFile => 'Fill from file';

  @override
  String customItemFileMultipleRows(int count) {
    return '$count entries in the file — the first one was used';
  }

  @override
  String get customItemFileNoValidRows => 'No valid entries in this file';

  @override
  String get customItemAddCover => 'Add cover';

  @override
  String get customItemCoverSource => 'Cover source';

  @override
  String get customItemCoverRatio =>
      'Recommended aspect ratio: 2:3 (e.g. 600×900)';

  @override
  String get customItemCoverFromFile => 'From file';

  @override
  String get customItemSearchHint => 'Search or type custom...';

  @override
  String get customItemUseCustom => 'Use custom value';

  @override
  String get customItemExternalUrl => 'External URL';

  @override
  String get customItemErrorEmptyTitle => 'Title is required';

  @override
  String get customItemDuplicateTitle =>
      'A card with this title already exists';

  @override
  String get customItemCreated => 'Custom item created';

  @override
  String get customItemUpdated => 'Custom item updated';

  @override
  String get tagLabel => 'Tag';

  @override
  String get tagsLabel => 'Tags';

  @override
  String get tagCreate => 'New tag';

  @override
  String get tagCreateHint => 'Tag name';

  @override
  String tagCreateNamed(String name) {
    return 'Create \"$name\"';
  }

  @override
  String get tagRename => 'Rename tag';

  @override
  String get tagDelete => 'Delete tag';

  @override
  String tagDeleteConfirm(String name) {
    return 'Delete tag \"$name\"? Items will be untagged.';
  }

  @override
  String get tagManage => 'Manage tags';

  @override
  String get tagSortTooltip => 'Sort order';

  @override
  String get tagSortManual => 'Manual';

  @override
  String get tagSortAlphaAsc => 'Alphabetical (A–Z)';

  @override
  String get tagSortAlphaDesc => 'Alphabetical (Z–A)';

  @override
  String get tagAssign => 'Assign tags';

  @override
  String get tagNone => 'No tags';

  @override
  String get tagTextColor => 'Text color';

  @override
  String get tagFolderNew => 'New folder';

  @override
  String get tagFolderRename => 'Rename folder';

  @override
  String get tagFolderDelete => 'Delete folder';

  @override
  String tagFolderDeleteConfirm(String name) {
    return 'Delete folder \"$name\"? Its tags stay, outside any folder.';
  }

  @override
  String get tagFolderMove => 'Move to folder';

  @override
  String get tagFolderNone => 'No folder';

  @override
  String get tagCreated => 'Tag created';

  @override
  String get tagRenamed => 'Tag renamed';

  @override
  String get tagDeleted => 'Tag deleted';

  @override
  String get tagUpdateFailed => 'Failed to update tag';

  @override
  String get refreshItemFromApi => 'Refresh from source';

  @override
  String get refreshItemSuccess => 'Item updated from source';

  @override
  String get refreshItemNotFound => 'Source no longer has this item';

  @override
  String get refreshItemUnsupported => 'Custom items have no external source';

  @override
  String refreshItemFailed(String error) {
    return 'Refresh failed: $error';
  }

  @override
  String get renameDialogHint => 'Display name';

  @override
  String renameOriginalLabel(String name) {
    return 'Original: $name';
  }

  @override
  String get renameResetToOriginal => 'Reset to original';

  @override
  String get renameSaved => 'Renamed';

  @override
  String get tierListExportFailed => 'Failed to export image';

  @override
  String get browseCollectionsDownloadFailedGeneric =>
      'Failed to download collection';

  @override
  String get tagFilterAll => 'All tags';

  @override
  String get tagSidebarGroup => 'Group';

  @override
  String get colorPickerTitle => 'Color';

  @override
  String get colorPickerNoColor => 'No color';

  @override
  String get raLinkButton => 'Link RetroAchievements';

  @override
  String get raLinkTitle => 'Find game on RetroAchievements';

  @override
  String get raLinkSearchHint => 'Search by name...';

  @override
  String raLinkLoading(String platform) {
    return 'Loading games for $platform...';
  }

  @override
  String get raLinkNotFound => 'No matches found';

  @override
  String get raLinkSuccess => 'Game linked to RetroAchievements';

  @override
  String raLinkAchievements(int count) {
    return '$count achievements';
  }

  @override
  String get raUnlinkButton => 'Unlink';

  @override
  String get raUnlinkTitle => 'Unlink RetroAchievements';

  @override
  String get raUnlinkConfirm =>
      'Remove RetroAchievements link and achievement data for this game?';

  @override
  String get collectionFilterByType => 'Filter by type';

  @override
  String get collectionFilterGames => 'Games';

  @override
  String get collectionFilterMovies => 'Movies';

  @override
  String get collectionFilterTvShows => 'TV Shows';

  @override
  String get collectionFilterVisualNovels => 'Visual Novels';

  @override
  String get collectionFilterBooks => 'Books';

  @override
  String get searchHint => 'Search...';

  @override
  String get sort => 'Sort';

  @override
  String get collectionFilterAscending => 'Ascending';

  @override
  String get collectionFilterDescending => 'Descending';

  @override
  String get collectionFilterFilters => 'Filters';

  @override
  String get collectionFilterClearAll => 'Clear all';

  @override
  String collectionItemMovedTo(String name, String collection) {
    return '$name moved to $collection';
  }

  @override
  String collectionItemAlreadyExists(String name, String collection) {
    return '$name already exists in $collection';
  }

  @override
  String collectionItemRemoved(String name) {
    return '$name removed';
  }

  @override
  String get boardTab => 'Board';

  @override
  String get imageAddedToBoard => 'Image added to board';

  @override
  String get mapAddedToBoard => 'Map added to board';

  @override
  String get loading => 'Loading...';

  @override
  String get gameNotFound => 'Game not found';

  @override
  String get movieNotFound => 'Movie not found';

  @override
  String get tvShowNotFound => 'TV Show not found';

  @override
  String get animationNotFound => 'Animation not found';

  @override
  String get visualNovelNotFound => 'Visual novel not found';

  @override
  String get mangaNotFound => 'Manga not found';

  @override
  String get readingProgress => 'Reading Progress';

  @override
  String get mangaChapters => 'Chapters';

  @override
  String get mangaVolumes => 'Volumes';

  @override
  String get mangaMarkCompleted => 'Mark as completed';

  @override
  String get animeProgress => 'Watch Progress';

  @override
  String get animeEpisodes => 'Episodes';

  @override
  String get animeMarkCompleted => 'Mark as completed';

  @override
  String get bookPages => 'Pages';

  @override
  String get bookIssues => 'Issues';

  @override
  String get bookMarkCompleted => 'Mark as completed';

  @override
  String animeNextEpisode(int episode) {
    return 'Ep $episode airing soon';
  }

  @override
  String get animatedMovie => 'Animated Movie';

  @override
  String get animatedSeries => 'Animated Series';

  @override
  String runtimeHoursMinutes(int hours, int minutes) {
    return '${hours}h ${minutes}m';
  }

  @override
  String runtimeHours(int hours) {
    return '${hours}h';
  }

  @override
  String runtimeMinutes(int minutes) {
    return '${minutes}m';
  }

  @override
  String totalSeasons(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count seasons',
      one: '1 season',
    );
    return '$_temp0';
  }

  @override
  String totalEpisodes(int count) {
    return '$count ep';
  }

  @override
  String seasonName(int number) {
    return 'Season $number';
  }

  @override
  String get episodeProgress => 'Episode Progress';

  @override
  String episodesWatchedOf(int watched, int total) {
    return '$watched/$total watched';
  }

  @override
  String episodesWatched(int count) {
    return '$count watched';
  }

  @override
  String seasonEpisodesProgress(int watched, int total) {
    return '$watched/$total episodes';
  }

  @override
  String get noSeasonData => 'No season data available';

  @override
  String get refreshFromTmdb => 'Refresh from TMDB';

  @override
  String get markAllWatched => 'Mark all watched';

  @override
  String get markNextWatched => 'Mark next episode';

  @override
  String get unmarkAll => 'Unmark all';

  @override
  String get noEpisodesFound => 'No episodes found';

  @override
  String get undo => 'Undo';

  @override
  String get episodeUnmarkedSnack => 'Episode unmarked';

  @override
  String get seasonUnmarkedSnack => 'Season unmarked';

  @override
  String get episodesClearedSnack => 'Episode marks cleared';

  @override
  String get episodeWatchedDateEdit => 'Watched date';

  @override
  String get episodeWatchedDateSelect => 'When did you watch it?';

  @override
  String episodeWatchedDate(String date) {
    return 'watched $date';
  }

  @override
  String get createCollectionTitle => 'New Collection';

  @override
  String get createCollectionNameLabel => 'Collection Name';

  @override
  String get createCollectionNameHint => 'e.g., SNES Classics';

  @override
  String get createCollectionEnterName => 'Please enter a name';

  @override
  String get createCollectionNameTooShort =>
      'Name must be at least 2 characters';

  @override
  String get createCollectionHiddenLabel => 'Hidden collection';

  @override
  String get createCollectionHiddenHint =>
      'No covers on the card, and its items stay out of All Items';

  @override
  String get collectionHide => 'Hide collection';

  @override
  String get collectionUnhide => 'Unhide collection';

  @override
  String get renameCollectionTitle => 'Rename Collection';

  @override
  String get deleteCollectionTitle => 'Delete Collection?';

  @override
  String deleteCollectionMessage(String name) {
    return 'Are you sure you want to delete $name?\n\nThis action cannot be undone.';
  }

  @override
  String get canvasAddText => 'Add Text';

  @override
  String get canvasAddImage => 'Add Image';

  @override
  String get canvasAddLink => 'Add Link';

  @override
  String get canvasFindImages => 'Find images...';

  @override
  String get canvasBrowseMaps => 'Browse maps...';

  @override
  String get canvasConnect => 'Connect';

  @override
  String get canvasBringToFront => 'Bring to Front';

  @override
  String get canvasSendToBack => 'Send to Back';

  @override
  String get canvasEditConnection => 'Edit Connection';

  @override
  String get canvasDeleteConnection => 'Delete Connection';

  @override
  String get canvasDeleteElement => 'Delete element';

  @override
  String get canvasDeleteElementMessage =>
      'Are you sure you want to delete this element?';

  @override
  String get canvasAddToBoard => 'Add to Board';

  @override
  String get editTextTitle => 'Edit Text';

  @override
  String get textContentLabel => 'Text content';

  @override
  String get fontSizeLabel => 'Font size';

  @override
  String get fontSizeSmall => 'Small';

  @override
  String get fontSizeMedium => 'Medium';

  @override
  String get fontSizeLarge => 'Large';

  @override
  String get fontSizeTitle => 'Title';

  @override
  String get editImageTitle => 'Edit Image';

  @override
  String get imageFromUrl => 'From URL';

  @override
  String get imageFromFile => 'From File';

  @override
  String get imageUrlLabel => 'Image URL';

  @override
  String get imageUrlHint => 'https://example.com/image.png';

  @override
  String get imageChooseFile => 'Choose File';

  @override
  String get imageChooseAnother => 'Choose Another';

  @override
  String get editLinkTitle => 'Edit Link';

  @override
  String get linkLabelOptional => 'Label (optional)';

  @override
  String get linkLabelHint => 'My Link';

  @override
  String get connectionLabelHint => 'e.g. depends on, related to...';

  @override
  String get connectionStyleLabel => 'Style';

  @override
  String get connectionStyleSolid => 'Solid';

  @override
  String get connectionStyleDashed => 'Dashed';

  @override
  String get connectionStyleArrow => 'Arrow';

  @override
  String get searchTabTv => 'TV';

  @override
  String get searchHintMovies => 'Search movies...';

  @override
  String get searchHintTv => 'Search TV...';

  @override
  String get searchHintAnime => 'Search anime...';

  @override
  String get searchHintGames => 'Search games...';

  @override
  String get searchHintVisualNovels => 'Search visual novels...';

  @override
  String get searchSourceVisualNovels => 'V. Novels';

  @override
  String get searchSourceOpenLibrary => 'OpenLibrary';

  @override
  String get searchSourceFantlab => 'Fantlab';

  @override
  String get searchSourceComics => 'Comics';

  @override
  String get searchHintManga => 'Search manga...';

  @override
  String get searchHintBooks => 'Search books...';

  @override
  String get searchHintComics => 'Search comics...';

  @override
  String get searchSourceMusic => 'Music';

  @override
  String get searchHintMusic => 'Search albums...';

  @override
  String get musicFilterAlbumsDefault => 'Albums';

  @override
  String get musicFilterAllTypes => 'All types';

  @override
  String get musicFilterTypeEp => 'EP';

  @override
  String get musicFilterTypeSingle => 'Single';

  @override
  String get musicFilterTypeBroadcast => 'Broadcast';

  @override
  String get musicFilterTypeOther => 'Other';

  @override
  String get musicFilterEdition => 'Releases';

  @override
  String get musicFilterStudioOnly => 'Studio only';

  @override
  String get musicSheetEditions => 'Editions';

  @override
  String get musicSheetTracks => 'Tracks';

  @override
  String musicSheetDisc(int number) {
    return 'Disc $number';
  }

  @override
  String get musicSheetEditionsUnavailable => 'Editions unavailable';

  @override
  String musicTracksCount(int count) {
    return '$count tracks';
  }

  @override
  String get musicTrackerNoTracks => 'No track list';

  @override
  String get musicDiscoverFreshReleases => 'New releases';

  @override
  String get musicSearchArtist => 'Artist';

  @override
  String get language => 'Language';

  @override
  String get bookFilterSearchBy => 'Search by';

  @override
  String get type => 'Type';

  @override
  String get bookSearchAuthor => 'Author';

  @override
  String get bookSearchSubject => 'Subject';

  @override
  String get bookSimilarTitle => 'Similar books';

  @override
  String get bookMoreByAuthorTitle => 'More by this author';

  @override
  String get bookTitleCopied => 'Title copied';

  @override
  String get editionPickerTitle => 'Choose edition';

  @override
  String get editionPickerEmpty => 'No editions found';

  @override
  String get fantlabTypeNovel => 'Novel';

  @override
  String get fantlabTypeNovella => 'Novella';

  @override
  String get fantlabTypeShortStory => 'Short story';

  @override
  String get fantlabTypeCycle => 'Cycle';

  @override
  String get searchSelectPlatform => 'Select Platform';

  @override
  String get searchAddToCollection => 'Add to Collection';

  @override
  String searchAddedToCollection(String name) {
    return '$name added to collection';
  }

  @override
  String searchAddedToNamed(String name, String collection) {
    return '$name added to $collection';
  }

  @override
  String searchAlreadyInCollection(String name) {
    return '$name already in collection';
  }

  @override
  String searchAlreadyInNamed(String name, String collection) {
    return '$name already in $collection';
  }

  @override
  String searchAddedToCollections(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count collections',
      one: '1 collection',
    );
    return '$name added to $_temp0';
  }

  @override
  String searchAlreadyInCollections(String name) {
    return '$name already in the selected collections';
  }

  @override
  String get goToSettings => 'Go to Settings';

  @override
  String get searchMinCharsHint => 'Type at least 2 characters and press Enter';

  @override
  String get searchNoResults => 'No results found';

  @override
  String get searchWhatToFind => 'What to find';

  @override
  String get searchSortNeedsSingleSource =>
      'Sorting is available with a single source';

  @override
  String get searchSortUnavailableInSearch =>
      'This source does not sort search results';

  @override
  String get searchSourcesLabel => 'Sources';

  @override
  String get searchTextOnlyHint => 'Text search only';

  @override
  String get searchSourceNoResponse => 'did not respond';

  @override
  String get searchCommonFilters => 'Shared';

  @override
  String get searchShowAll => 'all';

  @override
  String get searchNarrowedBySource => 'narrowed by this source\'s filter';

  @override
  String get searchSourceLacksValue => 'does not support the selected value';

  @override
  String searchNothingFoundFor(String query) {
    return 'Nothing found for \"$query\"';
  }

  @override
  String get searchNoInternet => 'No internet connection';

  @override
  String get searchFailed => 'Search failed';

  @override
  String get searchCheckConnection =>
      'Check your internet connection and try again.';

  @override
  String get copyErrorDetails => 'Copy error details';

  @override
  String get errorDetailsCopied => 'Error details copied';

  @override
  String get errorDetailsTitle => 'Error details';

  @override
  String get errorDetailsShow => 'Details';

  @override
  String get showMore => 'More…';

  @override
  String get showLess => 'Collapse';

  @override
  String get platformFilterTitle => 'Select Platforms';

  @override
  String get platformFilterClearAll => 'Clear All';

  @override
  String get platformFilterSearchHint => 'Search platforms...';

  @override
  String selectedCount(int count) {
    return '$count selected';
  }

  @override
  String platformFilterCount(int count) {
    return '$count platforms';
  }

  @override
  String get platformFilterShowAll => 'Show All';

  @override
  String platformFilterApply(int count) {
    return 'Apply ($count)';
  }

  @override
  String get platformFilterNone => 'No platforms found';

  @override
  String get platformFilterTryDifferent => 'Try a different search term';

  @override
  String get wishlistHideResolved => 'Hide resolved';

  @override
  String get wishlistShowResolved => 'Show resolved';

  @override
  String get wishlistClearResolved => 'Clear resolved';

  @override
  String get wishlistEmpty => 'No wishlist items yet';

  @override
  String get wishlistEmptyHint => 'Tap + to add something to find later';

  @override
  String get wishlistDeleteItem => 'Delete item';

  @override
  String wishlistDeletePrompt(String name) {
    return 'Delete \"$name\" from wishlist?';
  }

  @override
  String wishlistClearResolvedMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Delete $count resolved items?',
      one: 'Delete 1 resolved item?',
    );
    return '$_temp0';
  }

  @override
  String get wishlistMarkResolved => 'Mark resolved';

  @override
  String get wishlistUnresolve => 'Unresolve';

  @override
  String get wishlistTitleHint => 'Game, movie, or TV show name...';

  @override
  String get wishlistTitleMinChars => 'At least 2 characters';

  @override
  String get wishlistTypeOptional => 'Type (optional)';

  @override
  String get any => 'Any';

  @override
  String get wishlistNoteOptional => 'Note (optional)';

  @override
  String get wishlistNoteHint => 'Platform, year, who recommended...';

  @override
  String get wishlistTagOptional => 'Tag (optional)';

  @override
  String get wishlistTagHint =>
      'Group entries — e.g. an import batch or a source';

  @override
  String get wishlistTagUntagged => 'Untagged';

  @override
  String get wishlistTagFilterLabel => 'List';

  @override
  String get wishlistTagManage => 'Manage tag';

  @override
  String get wishlistTagDelete => 'Delete tag and all entries';

  @override
  String wishlistTagDeleteConfirm(String tag, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries',
      one: '1 entry',
    );
    return 'Delete tag \"$tag\" and $_temp0?';
  }

  @override
  String wishlistBulkActionsButton(int count) {
    return '$count matches';
  }

  @override
  String get wishlistBulkApplyTag => 'Apply tag to visible';

  @override
  String wishlistBulkApplyTagHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tag the $count visible entries as',
      one: 'Tag the 1 visible entry as',
    );
    return '$_temp0';
  }

  @override
  String get wishlistBulkRemoveTag => 'Remove tag from visible';

  @override
  String get wishlistBulkDelete => 'Delete visible';

  @override
  String wishlistBulkDeleteConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Delete $count visible entries?',
      one: 'Delete 1 visible entry?',
    );
    return '$_temp0';
  }

  @override
  String get apply => 'Apply';

  @override
  String get welcomeStepWelcome => 'Welcome';

  @override
  String get welcomeStepReady => 'Ready!';

  @override
  String get welcomeNameTitle => 'What\'s your name?';

  @override
  String get welcomeNameSubtitle =>
      'This name will appear as the author on collections you create';

  @override
  String get welcomeChangeLaterHint => 'You can change this later in Settings';

  @override
  String get welcomeLanguageTitle => 'Choose your language';

  @override
  String get welcomeLanguageSubtitle => 'Select the app interface language';

  @override
  String get welcomeTitle => 'Welcome to Tonkatsu Box';

  @override
  String get welcomeSubtitle =>
      'Organize your collections of games, movies,\nTV shows, anime, visual novels, manga & books';

  @override
  String get welcomeWhatYouCanDo => 'What you can do';

  @override
  String get welcomeFeatureCollections =>
      'Create collections by platform, genre, or any theme';

  @override
  String get welcomeFeatureSearch =>
      'Search games, movies, TV shows, anime, visual novels, manga & books via APIs';

  @override
  String get welcomeFeatureTracking => 'Track progress, rate 1-10, add notes';

  @override
  String get welcomeFeatureBoards => 'Visual canvas boards with artwork';

  @override
  String get welcomeFeatureExport =>
      'Export & import — share collections with friends';

  @override
  String get welcomeWorksWithoutKeys => 'Works without API keys';

  @override
  String get welcomeChipImport => 'Import .xcoll';

  @override
  String get welcomeChipCanvas => 'Canvas boards';

  @override
  String get welcomeChipRatings => 'Ratings & notes';

  @override
  String get welcomeApiKeysHint =>
      'API keys are only needed for searching new games, movies & TV shows. You can import collections and work with them offline.';

  @override
  String get welcomeChipGames => 'Games (IGDB)';

  @override
  String get welcomeChipMovies => 'Movies (TMDB)';

  @override
  String get welcomeChipTvShows => 'TV Shows (TMDB)';

  @override
  String get welcomeChipAnime => 'Anime (TMDB)';

  @override
  String get welcomeChipVisualNovels => 'Visual Novels (VNDB)';

  @override
  String get welcomeChipManga => 'Manga (AniList)';

  @override
  String get welcomeApiTitle => 'Getting API Keys';

  @override
  String get welcomeApiFreeHint => 'Free registration, takes 2-3 minutes each';

  @override
  String get welcomeApiIgdbTag => 'IGDB';

  @override
  String get welcomeApiIgdbDesc => 'Game search';

  @override
  String get welcomeApiRequired => 'REQUIRED';

  @override
  String get welcomeApiTmdbTag => 'TMDB';

  @override
  String get welcomeApiTmdbDesc => 'Movies, TV & Anime';

  @override
  String get welcomeApiTvdbDesc => 'Movies & TV, own episode data';

  @override
  String get welcomeApiComicVineDesc => 'Comics & graphic novels';

  @override
  String get welcomeApiGoogleBooksDesc => 'Google\'s global book catalog';

  @override
  String get welcomeApiHardcoverDesc =>
      'Community book catalog, needs a personal token';

  @override
  String get welcomeApiRecommended => 'RECOMMENDED';

  @override
  String get welcomeApiSgdbTag => 'SGDB';

  @override
  String get welcomeApiSgdbDesc => 'Game artwork for boards';

  @override
  String get welcomeApiOptional => 'OPTIONAL';

  @override
  String get welcomeApiBuiltInKey => 'BUILT-IN KEY';

  @override
  String get welcomeApiOwnKeyHint =>
      'You can add your own key later in Settings for higher rate limits';

  @override
  String get welcomeApiEnterKeysHint =>
      'Enter keys in Settings → Credentials after setup';

  @override
  String get welcomeApiRateLimitHint =>
      'Built-in keys are shared between all users and have rate limits. For the best experience, use your own keys — it\'s free and takes just a few minutes.';

  @override
  String get welcomeHowTitle => 'How it works';

  @override
  String get welcomeHowAppStructure => 'App structure';

  @override
  String get welcomeHowMainDesc =>
      'All items from all collections in one view. Filter by type, sort by rating.';

  @override
  String get welcomeHowCollectionsDesc =>
      'Your collections. Create, organize, manage. Grid or list view per collection.';

  @override
  String get welcomeHowTierListsDesc =>
      'Rank and compare items across collections with customizable tier lists.';

  @override
  String get welcomeHowWishlistDesc =>
      'Quick list of items to check out later. No API needed.';

  @override
  String get welcomeHowSearchDesc =>
      'Find games, movies, TV shows, visual novels & manga via API. Add to any collection.';

  @override
  String get welcomeHowSettingsDesc =>
      'API keys, cache, database export/import, debug tools.';

  @override
  String get welcomeHowPersonalizationDesc =>
      'Your taste in one place: a cloud of your favourite genres plus recommendations picked from what you\'ve rated.';

  @override
  String get welcomeHowQuickStart => 'Quick Start';

  @override
  String get welcomeHowStep1 => 'Go to Settings → Credentials, enter API keys';

  @override
  String get welcomeHowStep2 =>
      'Click Verify Connection, wait for platforms sync';

  @override
  String get welcomeHowStep3 => 'Go to Collections → + New Collection';

  @override
  String get welcomeHowStep4 => 'Name it, then Add Items → Search → Add';

  @override
  String get welcomeHowStep5 =>
      'Rate, track progress, add notes — you\'re set!';

  @override
  String get welcomeHowSharing => 'Sharing';

  @override
  String get welcomeHowSharingDesc1 => 'Export collections as ';

  @override
  String get welcomeHowSharingDesc2 => ' (light, metadata only) or ';

  @override
  String get welcomeHowSharingDesc3 =>
      ' (full, with images & canvas — works offline). Import from friends — no API needed!';

  @override
  String get welcomeReadyTitle => 'You\'re all set!';

  @override
  String get welcomeReadyMessage =>
      'Head to Settings → Credentials to enter your API keys, or start by importing a collection.';

  @override
  String get welcomeReadySkip => 'Skip — explore on my own';

  @override
  String get welcomeReadyReturnHint =>
      'You can always return here from Settings';

  @override
  String get welcomeStepSources => 'Sources';

  @override
  String get welcomeStepTour => 'Tour';

  @override
  String get welcomeChipBooks => 'Books (OpenLibrary, Fantlab)';

  @override
  String get welcomeSourcesTitle => 'Where the data comes from';

  @override
  String get welcomeSourcesSubtitle =>
      'These providers power search across the app. Most work right away — only a couple ask for a free key.';

  @override
  String get welcomeSourcesNoKeyNeeded => 'NO KEY NEEDED';

  @override
  String get welcomeSourcesKeySaved => 'Key saved';

  @override
  String get welcomeSourcesGetKey => 'Get a key';

  @override
  String get welcomeSourcesKeyOptionalHint =>
      'Optional — your own key raises rate limits. Search works without it.';

  @override
  String get welcomeSourcesTvdbKeyHint =>
      'Required — TheTVDB search stays off without a key.';

  @override
  String get welcomeSourcesHardcoverTokenHint =>
      'Required — search and import stay disabled without it. Tokens expire every January 1st.';

  @override
  String get welcomeSourceDescTmdb => 'Movies, TV shows and animation.';

  @override
  String get welcomeSourceDescTvMaze => 'TV series.';

  @override
  String get welcomeSourceDescTvdb =>
      'Movies and TV series, with its own episode data.';

  @override
  String get welcomeSourceDescIgdb => 'Video games across every platform.';

  @override
  String get welcomeSourceDescAniList => 'Anime and manga with rich metadata.';

  @override
  String get welcomeSourceDescMangaBaka =>
      'Manga, manhwa, manhua and light novels.';

  @override
  String get welcomeSourceDescMangaDex =>
      'A large manga catalog with localized titles and chapter counts.';

  @override
  String get welcomeSourceDescKitsu =>
      'An independent manga catalog with ratings and covers.';

  @override
  String get welcomeSourceDescVndb => 'The visual novel database.';

  @override
  String get welcomeSourceDescOpenLibrary =>
      'An open catalog of millions of books.';

  @override
  String get welcomeSourceDescFantlab =>
      'A detailed book catalog with ratings, awards and series.';

  @override
  String get welcomeSourceDescComicVine =>
      'A vast catalog of comics and graphic novels.';

  @override
  String get welcomeSourceDescGoogleBooks =>
      'Millions of editions from Google\'s book catalog, searchable by title, author or ISBN.';

  @override
  String get welcomeSourceDescHardcover =>
      'Community book catalog with series, genres, moods and ratings. Requires a free personal token.';

  @override
  String get welcomeTourTitle => 'Get to know the menu';

  @override
  String get welcomeTourSubtitle =>
      'A quick tour of the main navigation — tap Next to step through it.';

  @override
  String get welcomeTourStart => 'Start exploring';

  @override
  String get welcomeHowReleasesDesc =>
      'New episodes and releases for the shows and games you track.';

  @override
  String updateAvailable(String version) {
    return 'Update available: v$version';
  }

  @override
  String updateCurrent(String version) {
    return 'Current: v$version';
  }

  @override
  String get updateWarningTitle => 'Before updating';

  @override
  String get updateWarningBody =>
      'This app is in active development. Updates may include database migrations that change data format.\n\nPlease create a backup before updating (Settings → Backup). This way you can restore your data if anything goes wrong.';

  @override
  String get updateWarningProceed => 'Go to release';

  @override
  String get chooseCollection => 'Choose Collection';

  @override
  String get withoutCollection => 'Without Collection';

  @override
  String get detailMyRating => 'My Rating';

  @override
  String detailRatingValue(String rating) {
    return '$rating/10';
  }

  @override
  String get detailActivityProgress => 'Activity & Progress';

  @override
  String get detailAuthorReview => 'Author\'s Review';

  @override
  String get detailEditAuthorReview => 'Edit Author\'s Review';

  @override
  String get detailWriteReviewHint => 'Write your review...';

  @override
  String get detailReviewVisibility =>
      'Visible to others when shared. Your review of this title.';

  @override
  String get detailNoReviewEditable => 'No review yet. Tap Edit to add one.';

  @override
  String get detailNoReviewReadonly => 'No review from the author.';

  @override
  String get detailMyNotes => 'My Notes';

  @override
  String get detailEditMyNotes => 'Edit My Notes';

  @override
  String get detailWriteNotesHint => 'Write your personal notes...';

  @override
  String get detailNoNotesYet =>
      'No notes yet. Tap Edit to add your personal notes.';

  @override
  String get detailNoNotesReadonly => 'No notes from the author.';

  @override
  String get unknownGame => 'Unknown Game';

  @override
  String get unknownMovie => 'Unknown Movie';

  @override
  String get unknownTvShow => 'Unknown TV Show';

  @override
  String get unknownAnimation => 'Unknown Animation';

  @override
  String get unknownVisualNovel => 'Unknown Visual Novel';

  @override
  String get unknownManga => 'Unknown Manga';

  @override
  String get unknownCustom => 'Unknown Custom Item';

  @override
  String get unknownPlatform => 'Unknown Platform';

  @override
  String get defaultAuthor => 'User';

  @override
  String errorPrefix(String error) {
    return 'Error: $error';
  }

  @override
  String get allItemsRatingAsc => 'Rating ↑';

  @override
  String get allItemsRatingDesc => 'Rating ↓';

  @override
  String get allItemsNoItems => 'No items yet';

  @override
  String get allItemsNoMatch => 'No items match filter';

  @override
  String get allItemsAddViaCollections =>
      'Go to Collections → create a collection → add items\nvia Search. They will appear here automatically.';

  @override
  String get allItemsFailedToLoad => 'Failed to load items';

  @override
  String get allPlatforms => 'All Platforms';

  @override
  String get allItemsFilterPlatformsTitle => 'Filter by platform';

  @override
  String get debugIgdbMedia => 'IGDB Media';

  @override
  String get debugGamepad => 'Gamepad';

  @override
  String get debugClearLogs => 'Clear logs';

  @override
  String get debugRawEvents => 'Raw Events (Gamepads.events)';

  @override
  String get debugServiceEvents => 'Service Events (filtered)';

  @override
  String debugEventsCount(int count) {
    return '$count events';
  }

  @override
  String get debugPressButton => 'Press any button\non the gamepad...';

  @override
  String get debugExportLog => 'Export log to file';

  @override
  String debugLogExported(String path) {
    return 'Log exported to $path';
  }

  @override
  String get debugLogEmpty => 'No events to export';

  @override
  String get settingsGamepadDebug => 'Gamepad Debug';

  @override
  String get debugSearchGames => 'Search games';

  @override
  String get debugEnterGameName => 'Enter game name';

  @override
  String get debugEnterGameNameHint => 'Enter a game name to search';

  @override
  String get debugGameId => 'Game ID';

  @override
  String get debugEnterGameId => 'Enter SteamGridDB game ID';

  @override
  String debugLoadTab(String tabName) {
    return 'Load $tabName';
  }

  @override
  String debugEnterGameIdHint(String tabName) {
    return 'Enter a game ID and press Load $tabName';
  }

  @override
  String get debugNoImagesFound => 'No images found';

  @override
  String collectionTileStats(int count, String percent) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0 · $percent completed';
  }

  @override
  String get collectionTileError => 'Error loading stats';

  @override
  String get activityDatesTitle => 'Activity Dates';

  @override
  String get activityDatesAdded => 'Added';

  @override
  String get activityDatesStarted => 'Started';

  @override
  String get activityDatesCompleted => 'Completed';

  @override
  String get activityDatesSelectStart => 'Select start date';

  @override
  String get activityDatesSelectCompletion => 'Select completion date';

  @override
  String get settingsDateFormat => 'Date format';

  @override
  String get settingsDateFormatSubtitle => 'How dates are shown across the app';

  @override
  String get settingsAnimeMangaTitleLanguage => 'Anime & manga title language';

  @override
  String get settingsAnimeMangaTitleLanguageSubtitle =>
      'Title shown for anime and manga';

  @override
  String get settingsAnimeMangaTitleLanguageRomaji => 'Romaji';

  @override
  String get settingsAnimeMangaTitleLanguageEnglish => 'English';

  @override
  String get settingsAnimeMangaTitleLanguageNative => 'Native';

  @override
  String get dualDatePickerNoDate => 'No date';

  @override
  String get dualDatePickerBothDates => 'Started and finished this day';

  @override
  String get dualDatePickerErrorEmpty => 'Enter a date';

  @override
  String get dualDatePickerErrorFormat => 'Use format yyyy-MM-dd';

  @override
  String get dualDatePickerErrorRange => 'Date is out of range';

  @override
  String activityDatesCompletionTime(String duration) {
    return 'Completed in $duration';
  }

  @override
  String get timeSpentTitle => 'Time Spent';

  @override
  String get timeSpentAdd => 'Add time';

  @override
  String get timeSpentEdit => 'Edit time';

  @override
  String get timeSpentHours => 'Hours';

  @override
  String get timeSpentMinutes => 'Minutes';

  @override
  String get durationLessThanDay => 'less than a day';

  @override
  String get durationOneDay => '1 day';

  @override
  String durationDays(int count) {
    return '$count days';
  }

  @override
  String durationWeeks(int count) {
    return '$count weeks';
  }

  @override
  String durationMonths(int count) {
    return '$count months';
  }

  @override
  String durationYears(String count) {
    return '$count years';
  }

  @override
  String get canvasFailedToLoad => 'Failed to load board';

  @override
  String get canvasBoardEmpty => 'Board is empty';

  @override
  String get canvasBoardEmptyHint => 'Add items to the collection first';

  @override
  String get canvasCenterView => 'Center view';

  @override
  String get canvasResetPositions => 'Reset positions';

  @override
  String get canvasVgmapsBrowser => 'VGMaps Browser';

  @override
  String get canvasSteamGridDbImages => 'SteamGridDB Images';

  @override
  String get steamGridDbPanelTitle => 'SteamGridDB';

  @override
  String get closePanel => 'Close panel';

  @override
  String get steamGridDbSearchHint => 'Search game...';

  @override
  String get steamGridDbNoApiKey =>
      'SteamGridDB API key not set. Configure it in Settings.';

  @override
  String get steamGridDbBackToSearch => 'Back to search';

  @override
  String get steamGridDbGrids => 'Grids';

  @override
  String get steamGridDbHeroes => 'Heroes';

  @override
  String get steamGridDbLogos => 'Logos';

  @override
  String get steamGridDbIcons => 'Icons';

  @override
  String get steamGridDbSearchFirst => 'Search for a game first';

  @override
  String get vgmapsBack => 'Back';

  @override
  String get vgmapsForward => 'Forward';

  @override
  String get vgmapsHome => 'Home';

  @override
  String get vgmapsReload => 'Reload';

  @override
  String get vgmapsCaptureImage => 'Capture map image';

  @override
  String get vgmapsSearchHint => 'Search game on VGMaps...';

  @override
  String get vgmapsDismiss => 'Dismiss';

  @override
  String vgmapsFailedInit(String error) {
    return 'Failed to initialize WebView: $error';
  }

  @override
  String get recommendationsTitle => 'Recommendations';

  @override
  String get reviewsTitle => 'Reviews';

  @override
  String reviewsShowAll(int count) {
    return 'Show all $count reviews';
  }

  @override
  String get reviewsReadMore => 'Read more';

  @override
  String get reviewsInEnglish => 'Reviews in English';

  @override
  String get settingsShowRecommendationsSubtitle =>
      'Similar movies and TV shows on detail pages';

  @override
  String get settingsHideEmptyMediaTypeChevrons =>
      'Hide empty media type filters';

  @override
  String get settingsHideEmptyMediaTypeChevronsSubtitle =>
      'Hide media type chevrons (Games, Movies, etc.) when there are no items of that type';

  @override
  String get settingsAlwaysShowSubcategories => 'Always show subcategories';

  @override
  String get settingsAlwaysShowSubcategoriesSubtitle =>
      'Show subcategory filters (game platforms, anime/manga types) without selecting their media type first';

  @override
  String get settingsShowAllCardTags => 'Show all tags on cards';

  @override
  String get settingsShowAllCardTagsSubtitle =>
      'List every tag on the poster instead of the first one and a +N counter';

  @override
  String get settingsShowPlatformOverlay => 'Game platform covers';

  @override
  String get settingsShowPlatformOverlaySubtitle =>
      'Show platform overlay on game posters (PS5, Switch, etc.)';

  @override
  String get settingsShowBlurayOverlay => 'Blu-ray covers';

  @override
  String get settingsShowBlurayOverlaySubtitle =>
      'Show Blu-ray overlay on movie and TV show posters';

  @override
  String get settingsRichCollections => 'Rich collection view';

  @override
  String get settingsRichCollectionsSubtitle =>
      'Personalize collections with a cover image and description';

  @override
  String get settingsRichHeroStyle => 'Collection banner style';

  @override
  String get settingsRichHeroStyleSubtitle =>
      'How the rich collection header looks';

  @override
  String get settingsRichHeroStyleClassic => 'Classic';

  @override
  String get settingsRichHeroStyleComic => 'Comic';

  @override
  String get settingsRichHeroStyleStickers => 'Sticker album';

  @override
  String get settingsRichHeroStyleBrutalist => 'Brutalist';

  @override
  String get settingsRichHeroStyleSlats => 'Strips';

  @override
  String get settingsCardScale => 'Cover size';

  @override
  String get settingsCardScaleSubtitle => 'Card size in collection grids';

  @override
  String get settingsTextScale => 'Text size';

  @override
  String get settingsTextScaleSubtitle =>
      'Interface text size, on top of the system setting';

  @override
  String get settingsUiScale => 'Interface scale';

  @override
  String get settingsUiScaleSubtitle =>
      'Zooms the whole app, like a browser. Ctrl+wheel or Ctrl+plus / minus, Ctrl+0 resets';

  @override
  String get collectionEditHeroImage => 'Cover image';

  @override
  String get collectionEditHeroImageHint =>
      'Recommended 2560×1080 (21:9). Main subject on the right — the left side is covered by the title, the bottom fades into the background';

  @override
  String get collectionEditHeroPick => 'Choose image';

  @override
  String get collectionEditHeroReplace => 'Replace image';

  @override
  String get collectionEditHeroRemove => 'Remove image';

  @override
  String get collectionEditDescriptionHint =>
      'Short tagline shown over the cover';

  @override
  String get collectionEditDialogTitle => 'Collection settings';

  @override
  String get settingsDiscordRpc => 'Discord Rich Presence';

  @override
  String get settingsDiscordRpcSubtitle =>
      'Show currently viewed item in your Discord status';

  @override
  String get settingsDiscordRaSync => 'Sync RetroAchievements';

  @override
  String get settingsDiscordRaSyncSubtitle =>
      'Show your RetroAchievements activity in Discord instead';

  @override
  String get uncategorizedBanner =>
      'Add to a collection to unlock Board and episode tracking';

  @override
  String get uncategorizedDeprecationNotice =>
      'This system collection will be removed soon. Create your own collection and move all items here into it.';

  @override
  String get uncategorizedDeprecationBadge => 'Will be removed';

  @override
  String get browseFilterGenre => 'Genre';

  @override
  String get browseFilterLength => 'Length';

  @override
  String get vndbLengthVeryShort => 'Very short';

  @override
  String get vndbLengthShort => 'Short';

  @override
  String get vndbLengthMedium => 'Medium';

  @override
  String get vndbLengthLong => 'Long';

  @override
  String get vndbLengthVeryLong => 'Very long';

  @override
  String get browseFilterAnimeAdaptation => 'Anime adaptation';

  @override
  String get vndbHasAnimeAdaptation => 'Has adaptation';

  @override
  String get tagPickerTitle => 'Select tags';

  @override
  String get tagPickerSearchHint => 'Search tags';

  @override
  String get tagPickerShowSpoilers => 'Show spoiler tags';

  @override
  String get tagPickerShowAdult => 'Show 18+ tags';

  @override
  String get tagPickerRefresh => 'Refresh catalog';

  @override
  String get tagPickerEmpty => 'No tags found';

  @override
  String get studioLabel => 'Studio';

  @override
  String get studioPickerTitle => 'Select studio';

  @override
  String get studioPickerSearchHint => 'Search studios';

  @override
  String get studioPickerTypeToSearch => 'Type a studio name';

  @override
  String get studioPickerEmpty => 'No studios found';

  @override
  String get studioFilterExclusiveHint =>
      'While a studio is selected, other filters and the search text are ignored';

  @override
  String filterBlockedBy(String filter) {
    return 'Not available while $filter is set';
  }

  @override
  String get clearAll => 'Clear all';

  @override
  String get browseFilterSeason => 'Season';

  @override
  String get browseFilterGameMode => 'Game mode';

  @override
  String get browseFilterMinRating => 'Min rating';

  @override
  String get browseFilterMinVotes => 'Min votes';

  @override
  String get seasonWinter => 'Winter';

  @override
  String get seasonSpring => 'Spring';

  @override
  String get seasonSummer => 'Summer';

  @override
  String get seasonFall => 'Fall';

  @override
  String get animeFormatTv => 'TV';

  @override
  String get animeFormatMovie => 'Movie';

  @override
  String get animeFormatOva => 'OVA';

  @override
  String get animeFormatOna => 'ONA';

  @override
  String get animeFormatSpecial => 'Special';

  @override
  String get animeFormatTvShort => 'TV Short';

  @override
  String get mangaStatusPublishing => 'Publishing';

  @override
  String get mangaStatusFinished => 'Finished';

  @override
  String get mangaStatusNotYetPublished => 'Not yet published';

  @override
  String get mangaStatusCancelled => 'Cancelled';

  @override
  String get mangaStatusHiatus => 'Hiatus';

  @override
  String get gameModeSinglePlayer => 'Single player';

  @override
  String get gameModeMultiplayer => 'Multiplayer';

  @override
  String get gameModeCoOperative => 'Co-operative';

  @override
  String get gameModeSplitScreen => 'Split screen';

  @override
  String get gameModeMmo => 'MMO';

  @override
  String get gameModeBattleRoyale => 'Battle Royale';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageJapanese => 'Japanese';

  @override
  String get languageKorean => 'Korean';

  @override
  String get languageChinese => 'Chinese';

  @override
  String get languageFrench => 'French';

  @override
  String get languageSpanish => 'Spanish';

  @override
  String get languageGerman => 'German';

  @override
  String get languageRussian => 'Russian';

  @override
  String get languageItalian => 'Italian';

  @override
  String get languagePortuguese => 'Portuguese';

  @override
  String get mangaFormatManhwa => 'Manhwa';

  @override
  String get mangaFormatManhua => 'Manhua';

  @override
  String get mangaFormatOneShot => 'One Shot';

  @override
  String get mangaFormatNovel => 'Novel';

  @override
  String get mangaFormatLightNovel => 'Light Novel';

  @override
  String get browseFilterContentRating => 'Content rating';

  @override
  String get browseFilterDemographic => 'Demographic';

  @override
  String get contentRatingSafe => 'Safe';

  @override
  String get contentRatingSuggestive => 'Suggestive';

  @override
  String get contentRatingErotica => 'Erotica';

  @override
  String get contentRatingPornographic => 'Pornographic';

  @override
  String get browseSortRelevance => 'Relevance';

  @override
  String get browseSortPopular => 'Popular';

  @override
  String get browseSortTopRated => 'Top Rated';

  @override
  String get browseSortNewest => 'Newest';

  @override
  String get browseSortMostVoted => 'Most Voted';

  @override
  String get browseSortMostRead => 'Most Read';

  @override
  String get browseSortTrending => 'Trending';

  @override
  String get browseSortNameAsc => 'Name (A–Z)';

  @override
  String get browseSortNameDesc => 'Name (Z–A)';

  @override
  String get browseSortRecentlyUpdated => 'Recently updated';

  @override
  String get browseSortRecentlyAdded => 'Recently added';

  @override
  String get browseAnimeTypeSeries => 'Series';

  @override
  String get browseAnimeTypeMovies => 'Movies';

  @override
  String get browseEmptyFilters => 'Choose a filter or search';

  @override
  String get browseBackToBrowse => 'Back to browse';

  @override
  String get browseSortDisabledHint => 'Sorting unavailable during text search';

  @override
  String get animeStatusAiring => 'Airing';

  @override
  String get animeStatusFinished => 'Finished';

  @override
  String get animeStatusNotYetAired => 'Not Yet Aired';

  @override
  String get animeStatusCancelled => 'Cancelled';

  @override
  String get typeToFilterHint => 'Filter...';

  @override
  String get appBarSearchHint => 'Start typing to search';

  @override
  String get appBarMetaSearchHint =>
      'Genre, author, studio… comma = and, / = or';

  @override
  String get searchModeTooltip => 'Search mode';

  @override
  String get searchModeTitle => 'By title';

  @override
  String get searchModeMeta => 'By details';

  @override
  String get insertLink => 'Insert link';

  @override
  String get linkText => 'Text';

  @override
  String get linkHint => 'Guide';

  @override
  String get urlLabel => 'URL';

  @override
  String get urlHint => 'https://example.com';

  @override
  String get markdownBold => 'Bold';

  @override
  String get markdownItalic => 'Italic';

  @override
  String get insert => 'Insert';

  @override
  String get navTierLists => 'Tier Lists';

  @override
  String get tierListCreate => 'New Tier List';

  @override
  String get tierListCreateFromCollection => 'Create Tier List';

  @override
  String get tierListNameHint => 'Tier list name';

  @override
  String get tierListScopeAll => 'All items';

  @override
  String get tierListScopeCollection => 'From collection';

  @override
  String tierListFromCollection(String name) {
    return 'From: $name';
  }

  @override
  String tierListRankedCount(int count) {
    return '$count ranked';
  }

  @override
  String get tierListTitle => 'Tier List';

  @override
  String get tierListUnranked => 'Unranked';

  @override
  String get exportAsImage => 'Export as image';

  @override
  String get tierListImageSaved => 'Tier list saved as image';

  @override
  String get tierListRename => 'Rename tier';

  @override
  String get tierListChangeColor => 'Change color';

  @override
  String get tierListMoveUp => 'Move up';

  @override
  String get tierListMoveDown => 'Move down';

  @override
  String get tierListDeleteTier => 'Delete tier';

  @override
  String get tierListAddTier => 'Add tier';

  @override
  String get tierListClearConfirm =>
      'Remove all items from tiers? They will return to Unranked.';

  @override
  String get tierListDeleteConfirm => 'Delete this tier list?';

  @override
  String get tierListEmpty => 'No Tier Lists Yet';

  @override
  String get tierListEmptyHint =>
      'Tap + to create a tier list and rank items\nfrom your collections.';

  @override
  String get tierListAllRanked => 'All items ranked!';

  @override
  String get tierListErrorEmptyName => 'Enter a tier list name';

  @override
  String get tierListErrorNoCollection => 'Select a collection';

  @override
  String get collectionPickerFilter => 'Filter collections...';

  @override
  String get collectionPickerAlreadyAdded => '✓ Added';

  @override
  String collectionPickerAlreadyInCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Already in $count collections',
      one: 'Already in $count collection',
    );
    return '$_temp0';
  }

  @override
  String get settingsSteamImport => 'Steam Library';

  @override
  String get settingsSteamImportSubtitle => 'Import games via Steam Web API';

  @override
  String get settingsIgdbImport => 'IGDB List';

  @override
  String get settingsIgdbImportSubtitle =>
      'Import a game list exported from IGDB (CSV)';

  @override
  String get igdbImportTitle => 'Import IGDB List';

  @override
  String get igdbImportDescription =>
      'Pick a CSV list exported from IGDB. Games are matched by their IGDB id; anything IGDB no longer has goes to the wishlist.';

  @override
  String get igdbImportSelectCsvFile => 'Select CSV file';

  @override
  String get igdbImportSelectCsvExport => 'Select IGDB CSV export';

  @override
  String get igdbImportStatusLabel => 'Status for imported games';

  @override
  String get igdbImportPlatformSelect => 'Select platform';

  @override
  String get importIgdbRequired =>
      'IGDB connection required. Set up API keys in Settings → Credentials first.';

  @override
  String get importing => 'Importing...';

  @override
  String get igdbReasonNotFound => 'Not found on IGDB';

  @override
  String get steamImportTitle => 'Import Steam Library';

  @override
  String get importIgdbMatchNote => 'Games will be matched to IGDB database';

  @override
  String get steamImportApiKey => 'Steam API Key';

  @override
  String get steamImportApiKeyHint =>
      'Get free key at steamcommunity.com/dev/apikey';

  @override
  String get steamImportSteamId => 'Steam ID (64-bit)';

  @override
  String get steamImportSteamIdHint => 'Find at steamidfinder.com';

  @override
  String get steamImportPublicWarning => 'Your Steam profile must be public';

  @override
  String get steamImportButton => 'Import Library';

  @override
  String get steamImportFetchingLibrary => 'Fetching Steam library...';

  @override
  String get steamImportMatching => 'Matching games in IGDB...';

  @override
  String steamImportLookingUp(String name) {
    return 'Looking up: $name';
  }

  @override
  String steamImportImported(int count) {
    return 'Imported: $count';
  }

  @override
  String steamImportWishlisted(int count) {
    return 'Added to wishlist: $count';
  }

  @override
  String importCustomSkipped(int count) {
    return 'Custom cards skipped: $count';
  }

  @override
  String steamImportUpdated(int count) {
    return 'Updated: $count';
  }

  @override
  String get importComplete => 'Import complete!';

  @override
  String steamImportGamesImported(int count) {
    return '$count games imported';
  }

  @override
  String steamImportWishlistedInIgdb(int count) {
    return '$count added to wishlist';
  }

  @override
  String steamImportUpdatedDuplicates(int count) {
    return '$count updated (existing)';
  }

  @override
  String get steamImportPlayedStatus =>
      'Played games marked as \"In Progress\"';

  @override
  String get steamImportPlaytimeComment => 'Playtime saved in comments';

  @override
  String get openCollection => 'Open collection';

  @override
  String get steamImportRememberCredentials => 'Remember credentials';

  @override
  String get collectionListSortCreatedDate => 'Date Created';

  @override
  String get collectionListSortAlphabeticalAZ => 'A to Z';

  @override
  String get collectionListSortAlphabeticalZA => 'Z to A';

  @override
  String get boardListSortType => 'Type';

  @override
  String get boardListSortTierListsFirst => 'Tier lists first';

  @override
  String get boardListSortMoodGridsFirst => 'Mood grids first';

  @override
  String boardListSortedBy(String label) {
    return 'Sorted by: $label';
  }

  @override
  String get collectionListViewGrid => 'Grid view';

  @override
  String get collectionListViewList => 'List view';

  @override
  String get collectionListViewTable => 'Table view';

  @override
  String get collectionTableExternalRating => 'External';

  @override
  String get collectionCopyToCollection => 'Copy to collection';

  @override
  String get duplicateAsCustom => 'Duplicate as custom item';

  @override
  String get coverOverrideChange => 'Change cover';

  @override
  String get coverOverrideReset => 'Restore original cover';

  @override
  String get coverOverrideSaveFailed => 'Couldn\'t save the cover';

  @override
  String get coverOverrideSetFromGallery => 'Make it the cover';

  @override
  String get coverPickerLoadFailed => 'Couldn\'t load covers';

  @override
  String get coverPickerEmpty => 'No covers found';

  @override
  String get coverSourceIgdb => 'IGDB';

  @override
  String collectionItemCopiedTo(Object collection, Object name) {
    return '$name copied to $collection';
  }

  @override
  String collectionItemAlreadyInTarget(Object collection, Object name) {
    return '$name is already in $collection';
  }

  @override
  String get openInCollection => 'Open in collection';

  @override
  String get importResultTitle => 'Import Results';

  @override
  String importResultComplete(String source) {
    return '$source import complete!';
  }

  @override
  String importResultFailed(String source) {
    return '$source import failed';
  }

  @override
  String get importResultImported => 'Imported';

  @override
  String get importResultWishlisted => 'Added to Wishlist';

  @override
  String get importResultUpdated => 'Updated';

  @override
  String importResultErrors(int count) {
    return 'Errors ($count)';
  }

  @override
  String get importResultErrorsCopied => 'Errors copied';

  @override
  String importResultSkipped(int count) {
    return '$count skipped';
  }

  @override
  String get importResultOpenCollection => 'Open Collection';

  @override
  String get importResultWishlistHint =>
      'Items not found in the database were saved to your Wishlist for later.';

  @override
  String get importResultSourceCollectionFile => 'Collection File';

  @override
  String get settingsBrowseCollections => 'Browse Collections';

  @override
  String get settingsBrowseCollectionsSubtitle =>
      'Download ready-made collections';

  @override
  String browseCollectionsSummary(int count, int items) {
    return '$count collections, $items items';
  }

  @override
  String get browseCollectionsSearch => 'Search collections...';

  @override
  String get browseCollectionsAllCategories => 'All Categories';

  @override
  String browseCollectionsItems(int count) {
    return '$count items';
  }

  @override
  String get browseCollectionsFormatLight => 'Light (needs API keys)';

  @override
  String get browseCollectionsFormatFull => 'Full (offline)';

  @override
  String get browseCollectionsDownloading => 'Downloading...';

  @override
  String browseCollectionsImportSuccess(String name) {
    return 'Collection imported: $name';
  }

  @override
  String get browseCollectionsEmpty => 'No collections found';

  @override
  String get browseCollectionsLoadError => 'Failed to load collections';

  @override
  String get browseCollectionsImportTarget => 'Import to';

  @override
  String get browseCollectionsNewCollection => 'New collection';

  @override
  String get browseCollectionsExistingCollection => 'Existing collection';

  @override
  String get noCollectionsYet => 'No collections yet';

  @override
  String get settingsRaImport => 'RetroAchievements';

  @override
  String get settingsRaImportSubtitle => 'Import games from RetroAchievements';

  @override
  String get raImportTitle => 'RetroAchievements Import';

  @override
  String get raGetApiKey =>
      'Get your API key at retroachievements.org/controlpanel.php';

  @override
  String get raImportOptionWishlist => 'Add unmatched games to Wishlist';

  @override
  String get raImportFetchingLibrary => 'Fetching RA library...';

  @override
  String get raImportSearchingIgdb => 'Searching games on IGDB...';

  @override
  String raImportMatching(String title) {
    return 'Matching: $title';
  }

  @override
  String raImportAdded(int count) {
    return '$count games added';
  }

  @override
  String raImportUpdated(int count) {
    return '$count games updated';
  }

  @override
  String raImportToWishlist(int count) {
    return '$count added to Wishlist';
  }

  @override
  String raConnectionFailed(String error) {
    return 'Connection failed: $error';
  }

  @override
  String raProfilePoints(int points) {
    return '$points points';
  }

  @override
  String raProfileMemberSince(String date) {
    return 'Member since $date';
  }

  @override
  String get raRefresh => 'Refresh achievements';

  @override
  String get raOpenOnRa => 'Open on RA ↗';

  @override
  String get raHardcore => 'Hardcore';

  @override
  String get raCompletion => 'Completion';

  @override
  String get raRecentUnlocks => 'Recent Unlocks';

  @override
  String get raUpNext => 'Up Next';

  @override
  String raViewAll(int count) {
    return 'View All $count Achievements →';
  }

  @override
  String get raMastered => 'Mastered';

  @override
  String get raHardcoreMastered => 'Hardcore Mastered';

  @override
  String get raBeaten => 'Beaten';

  @override
  String get raBeatenSoftcore => 'Beaten Softcore';

  @override
  String get raHardcoreBeaten => 'Hardcore Beaten';

  @override
  String get raYesterday => 'Yesterday';

  @override
  String raDaysAgo(int days) {
    return '${days}d ago';
  }

  @override
  String get raPoints => 'pts';

  @override
  String get raAchievements => 'ach';

  @override
  String get raMissable => 'MISSABLE';

  @override
  String get raFilterEarned => 'Earned';

  @override
  String get raFilterLocked => 'Locked';

  @override
  String get raFilterMissable => 'Missable';

  @override
  String get raFilterProgression => 'Progression';

  @override
  String get raFilterWinCondition => 'Win Condition';

  @override
  String get raBeatenProgress => 'Beaten Progress';

  @override
  String get raStatsAchievements => 'achievements';

  @override
  String get raStatsWorth => 'worth';

  @override
  String get raStatsPoints => 'points';

  @override
  String get raStatsUnlocked => 'Unlocked';

  @override
  String get copyAsText => 'Copy as Text…';

  @override
  String copiedToClipboard(int count) {
    return 'Copied $count items to clipboard';
  }

  @override
  String get template => 'Template';

  @override
  String get textExportTokens => 'Tokens';

  @override
  String get textExportSortBy => 'Sort by';

  @override
  String get textExportSortCurrent => 'Current order';

  @override
  String get textExportSortName => 'Name A→Z';

  @override
  String get textExportSortYear => 'Year ↓';

  @override
  String get textExportSortAdded => 'Date added ↓';

  @override
  String get textExportEmptyTemplate => 'Template is empty';

  @override
  String get filtersClear => 'Clear';

  @override
  String get collectionTableColumns => 'Columns';

  @override
  String get tableFilterHint => 'All rules apply together (AND).';

  @override
  String get tableFilterAddRule => 'Add rule';

  @override
  String get tableFilterCondContains => 'Contains';

  @override
  String get tableFilterCondEquals => 'Equals';

  @override
  String get tableFilterCondStartsWith => 'Starts with';

  @override
  String get tableFilterCondEndsWith => 'Ends with';

  @override
  String get tableFilterCondAtLeast => 'At least (≥)';

  @override
  String get tableFilterCondAtMost => 'At most (≤)';

  @override
  String get profiles => 'App profiles';

  @override
  String currentProfile(String name) {
    return 'Current: $name';
  }

  @override
  String get switchProfile => 'Switch Profile';

  @override
  String get addProfile => 'Add Profile';

  @override
  String get createProfile => 'Create Profile';

  @override
  String get editProfile => 'Edit Profile';

  @override
  String get deleteProfile => 'Delete Profile';

  @override
  String deleteProfileConfirm(String name) {
    return 'Delete profile $name? This will delete all collections, wishlist, and settings. This cannot be undone.';
  }

  @override
  String get cannotDeleteLastProfile => 'Cannot delete the last profile';

  @override
  String get profileName => 'Name';

  @override
  String get whoIsPlayingToday => 'Who\'s playing today?';

  @override
  String get dontAskAgain => 'Don\'t ask again';

  @override
  String profileStats(int collections, int items) {
    return '$collections collections, $items items';
  }

  @override
  String get switchingProfile => 'Switching profile…';

  @override
  String get appWillRestart => 'The app will restart to apply changes.';

  @override
  String get profileCreated => 'Profile created';

  @override
  String get profileDeleted => 'Profile deleted';

  @override
  String get settingsIntegrations => 'Integrations';

  @override
  String get settingsTabProfile => 'Profile';

  @override
  String get settingsTabData => 'Data';

  @override
  String get settingsAppearanceThemeLanguage => 'Theme & language';

  @override
  String get settingsAppearanceLibrary => 'Library';

  @override
  String get settingsAppearanceScale => 'Scale';

  @override
  String get settingsKodiSubtitle => 'Watch sync from Kodi media player';

  @override
  String get settingsOn => 'On';

  @override
  String get kodiConnectionTitle => 'Connection';

  @override
  String get kodiConnectionSubtitle =>
      'Kodi HTTP JSON-RPC (Settings → Services → Control)';

  @override
  String get kodiHost => 'Host';

  @override
  String get kodiPort => 'Port';

  @override
  String get kodiPassword => 'Password';

  @override
  String get kodiPasswordHint => 'Enter password';

  @override
  String get kodiTestConnection => 'Test connection';

  @override
  String get kodiConnecting => 'Connecting…';

  @override
  String get kodiPingFailed => 'Ping failed — unexpected response';

  @override
  String kodiConnectedTo(String version, String name) {
    return 'Kodi $version \"$name\"';
  }

  @override
  String get kodiSyncTitle => 'Sync';

  @override
  String get kodiTargetCollectionSubtitle => 'All Kodi movies sync here';

  @override
  String get kodiTargetNotSelected => 'Not selected';

  @override
  String kodiTargetDeletedLabel(int id) {
    return 'Deleted (#$id)';
  }

  @override
  String get kodiEnableSync => 'Enable Kodi sync';

  @override
  String get kodiEnableSyncActiveSubtitle => 'Active while Tonkatsu is running';

  @override
  String get kodiEnableSyncDisabledSubtitle =>
      'Select a target collection first';

  @override
  String get kodiSyncInterval => 'Sync interval';

  @override
  String get kodiCreateSubCollections =>
      'Create sub-collections from Kodi sets';

  @override
  String get kodiCreateSubCollectionsSubtitle =>
      'E.g. \"Harry Potter Collection (kodi)\"';

  @override
  String get kodiImportRatings => 'Import ratings from Kodi';

  @override
  String get kodiImportRatingsSubtitle => 'Copy Kodi userrating (1–10)';

  @override
  String get kodiCollectionLibraryName => 'Kodi Library';

  @override
  String kodiCollectionCreated(String name) {
    return 'Created \"$name\"';
  }

  @override
  String get kodiTargetDeletedSnack =>
      'Target collection deleted — sync stopped';

  @override
  String get kodiSyncStatus => 'Sync status';

  @override
  String get kodiSyncRunning => 'Running';

  @override
  String get kodiSyncStopped => 'Stopped';

  @override
  String get kodiLastSyncNever => 'Never';

  @override
  String get kodiClearLastSync => 'Clear last sync timestamp';

  @override
  String get kodiClearLastSyncSubtitle =>
      'Next sync will fetch all watched items';

  @override
  String get kodiLastSyncCleared => 'Last sync timestamp cleared';

  @override
  String kodiRequestLog(int count) {
    return 'Request Log ($count)';
  }

  @override
  String get kodiCopyLog => 'Copy log';

  @override
  String get kodiLogCopied => 'Log copied';

  @override
  String get kodiClearLog => 'Clear log';

  @override
  String get kodiNoRequests => 'No requests yet';

  @override
  String get kodiRawJsonRpc => 'Raw JSON-RPC';

  @override
  String get kodiMethod => 'Method';

  @override
  String get kodiParams => 'Params (JSON)';

  @override
  String get kodiSend => 'Send';

  @override
  String get kodiCopyToClipboard => 'Copy to clipboard';

  @override
  String get kodiCopiedToClipboard => 'Copied to clipboard';

  @override
  String get kodiParamsNotObject => 'Error: params must be a JSON object';

  @override
  String kodiJsonParseError(String message) {
    return 'JSON parse error: $message';
  }

  @override
  String kodiRawError(String message) {
    return 'Error: $message';
  }

  @override
  String get settingsMalImport => 'MyAnimeList';

  @override
  String get settingsMalImportSubtitle =>
      'Import anime/manga lists from XML export';

  @override
  String get malImportTitle => 'MyAnimeList Import';

  @override
  String get malImportSubtitle => 'Anime and manga will be matched to AniList';

  @override
  String get malImportPickFiles => 'Add XML file';

  @override
  String get malImportFilesHint =>
      'Export XML from myanimelist.net/panel.php?go=export';

  @override
  String get importAnimeList => 'Anime list';

  @override
  String get importMangaList => 'Manga list';

  @override
  String malImportEntriesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries',
      one: '1 entry',
    );
    return '$_temp0';
  }

  @override
  String get malImportReadingFiles => 'Reading files...';

  @override
  String get malImportResolvingAnime => 'Resolving anime on AniList';

  @override
  String get malImportResolvingManga => 'Resolving manga on AniList';

  @override
  String malImportWishlisted(int count) {
    return '$count to wishlist';
  }

  @override
  String get malImportOverwriteExisting => 'Overwrite existing entries';

  @override
  String get malImportOverwriteExistingHint =>
      'When off, items already in the collection keep your local status, rating, progress, dates and notes. New items are still imported.';

  @override
  String malImportFailedLookup(int count) {
    return '$count skipped (AniList unreachable)';
  }

  @override
  String malImportRateLimitWait(int seconds, int attempt, int max) {
    return 'AniList rate-limit reached — retrying in ${seconds}s (attempt $attempt/$max)';
  }

  @override
  String malImportInvalidFile(String error) {
    return 'Could not parse XML: $error';
  }

  @override
  String malImportFilePicked(String kind, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries',
      one: '1 entry',
    );
    return 'Picked: $kind ($_temp0)';
  }

  @override
  String get settingsAniListImport => 'AniList';

  @override
  String get settingsAniListImportSubtitle =>
      'Import anime/manga lists by public username';

  @override
  String get settingsHardcoverImportSubtitle =>
      'Import a book library from hardcover.app by username';

  @override
  String get hardcoverImportTitle => 'Hardcover Import';

  @override
  String get hardcoverImportSubtitle =>
      'Fetches a user\'s library from hardcover.app — public part for other users, everything for your own account';

  @override
  String get hardcoverImportTokenMissing =>
      'Hardcover API token is not set. Add it in Settings → API Credentials.';

  @override
  String get aniListImportTitle => 'AniList Import';

  @override
  String get aniListImportSubtitle =>
      'Fetches public lists from anilist.co — no login required';

  @override
  String get aniListImportUsername => 'AniList username';

  @override
  String get aniListImportInclude => 'What to import';

  @override
  String get aniListImportModeOverwriteSubtitle =>
      'Update progress, status and dates from AniList';

  @override
  String aniListImportNewCollectionDefault(String username) {
    return 'AniList Import — $username';
  }

  @override
  String get aniListImportFetchingAnime => 'Fetching anime list...';

  @override
  String get aniListImportFetchingManga => 'Fetching manga list...';

  @override
  String aniListImportUserNotFound(String username) {
    return 'AniList user \"$username\" was not found';
  }

  @override
  String aniListImportPrivateProfile(String username) {
    return 'AniList profile \"$username\" is private';
  }

  @override
  String get settingsCustomCardsImport => 'Custom cards';

  @override
  String get settingsCustomCardsImportSubtitle =>
      'Import cards from a JSON or CSV file';

  @override
  String get customImportTitle => 'Import custom cards';

  @override
  String get customImportDescription =>
      'Load a JSON or CSV file produced by your own script or parser. Each row becomes a custom card, or a real one when the source lookup is on. Download a template to see all supported fields and values.';

  @override
  String get customImportSelectFile => 'Select JSON/CSV file';

  @override
  String get customImportCsvTemplate => 'CSV template';

  @override
  String get customImportJsonTemplate => 'JSON template';

  @override
  String get customImportTemplateSaved => 'Template saved';

  @override
  String get customImportPreviewButton => 'Preview and import';

  @override
  String get customImportPreviewTitle => 'Import preview';

  @override
  String customImportSummary(int valid, int errors, int duplicates) {
    return 'Recognized $valid · Errors $errors · Duplicates $duplicates';
  }

  @override
  String get customImportSelectNone => 'Deselect all';

  @override
  String customImportSelectedCount(int selected, int total) {
    return '$selected of $total selected';
  }

  @override
  String get customImportDuplicate => 'Duplicate — already in the collection';

  @override
  String customImportRowLabel(int index) {
    return 'Row $index';
  }

  @override
  String get customImportStart => 'Import selected';

  @override
  String get customImportImporting => 'Importing custom cards...';

  @override
  String get customImportErrorEmptyFile => 'The file is empty';

  @override
  String get customImportErrorInvalidJson =>
      'Broken JSON — the file could not be parsed';

  @override
  String get customImportErrorMissingColumns =>
      'CSV must have \"title\" and \"type\" columns';

  @override
  String get customImportIssueNotAnObject => 'Not a JSON object';

  @override
  String get customImportIssueMissingTitle => 'Missing \"title\"';

  @override
  String get customImportIssueMissingType => 'Missing \"type\"';

  @override
  String customImportIssueUnknownType(String value) {
    return 'Unknown type: $value';
  }

  @override
  String customImportIssueInvalidNumber(String field, String value) {
    return 'Invalid value in \"$field\": $value';
  }

  @override
  String customImportIssueUnknownStatus(String value) {
    return 'Unknown status: $value';
  }

  @override
  String customImportIssueUnknownFormat(String value) {
    return 'Unknown format: $value';
  }

  @override
  String get customImportIssueFormatNotApplicable =>
      '\"format\" is only for manga and anime';

  @override
  String get customImportIssueInvalidCover =>
      '\"cover\" must be an http(s) URL';

  @override
  String customImportIssueInvalidDate(String field, String value) {
    return 'Invalid date in \"$field\": $value (expected YYYY-MM-DD)';
  }

  @override
  String customImportIssueInvalidBool(String value) {
    return '\"favorite\" must be true/false: $value';
  }

  @override
  String get moodGridCreate => 'Create Mood Grid';

  @override
  String get moodGridCreateTitle => 'New Mood Grid';

  @override
  String get moodGridPresetAboutMe => 'About Me: Tonkatsu Box';

  @override
  String get moodGridPresetAboutMeSubtitle =>
      '1×5 — favorite game, movie, TV show, anime, manga';

  @override
  String get moodGridPresetBlank => 'Blank';

  @override
  String get moodGridPresetBlankSubtitle =>
      'Empty grid with the size you choose';

  @override
  String get moodGridRows => 'Rows';

  @override
  String get moodGridBadge => 'Mood Grid';

  @override
  String get moodGridDeleteTitle => 'Delete this grid?';

  @override
  String get moodGridDeleteMessage =>
      'The grid will be removed. This cannot be undone.';

  @override
  String get moodGridAddRow => 'Add row';

  @override
  String get moodGridRemoveRow => 'Remove row';

  @override
  String get moodGridAddCol => 'Add column';

  @override
  String get moodGridRemoveCol => 'Remove column';

  @override
  String get moodGridShrinkTitle => 'Shrink grid?';

  @override
  String get moodGridShrinkMessage =>
      'Cells outside the new bounds will be deleted.';

  @override
  String get moodGridShrinkConfirm => 'Shrink';

  @override
  String get moodGridEditLabel => 'Edit label';

  @override
  String get moodGridLabelHint => 'Category name';

  @override
  String get moodGridPickItem => 'Pick item';

  @override
  String get moodGridReplaceItem => 'Replace item';

  @override
  String get moodGridClearItem => 'Clear item';

  @override
  String get moodGridCaptionTemplate => 'Row captions';

  @override
  String get moodGridCaptionTemplateHint =>
      'Template applied per cell. Available tokens: name, year, genre, rating.';

  @override
  String get moodGridCellLabelTemplate => 'Cell labels';

  @override
  String get moodGridCellSize => 'Size';

  @override
  String get collection => 'Collection';

  @override
  String get moodGridPickerAllCollections => 'All collections';

  @override
  String get moodGridPickerSearchHint => 'Search by name';

  @override
  String get moodGridPickerEmpty => 'Nothing to pick';

  @override
  String get screenScraperSection => 'ScreenScraper API';

  @override
  String get screenScraperSourceDesc =>
      'Game metadata + media (covers, screenshots, art)';

  @override
  String get screenScraperDevCredsHint =>
      'Developer credentials (devid / devpassword). The server signs every request with them; without them ScreenScraper refuses.';

  @override
  String get screenScraperDevIdLabel => 'devid';

  @override
  String get screenScraperDevIdPlaceholder => 'ScreenScraper developer id';

  @override
  String get screenScraperDevPasswordLabel => 'devpassword';

  @override
  String get screenScraperDevPasswordPlaceholder =>
      'ScreenScraper developer password';

  @override
  String get screenScraperUserCredsHint =>
      'User credentials (ssid / sspassword). Quota is per user.';

  @override
  String get screenScraperSsidLabel => 'ssid';

  @override
  String get screenScraperSsidPlaceholder => 'Your ScreenScraper login';

  @override
  String get screenScraperSspasswordLabel => 'sspassword';

  @override
  String get screenScraperSspasswordPlaceholder =>
      'Your ScreenScraper password';

  @override
  String get screenScraperCheckQuota => 'Check quota';

  @override
  String get screenScraperRequestsToday => 'Requests today';

  @override
  String get screenScraperPerMinLimit => 'Per minute limit';

  @override
  String get screenScraperParallelThreads => 'Parallel threads';

  @override
  String get screenScraperAccountLevel => 'Account level';

  @override
  String get screenScraperGalleryTitle => 'ScreenScraper media';

  @override
  String get screenScraperScreenshotsTitle => 'Screenshots';

  @override
  String get screenScraperLoading => 'Loading ScreenScraper media…';

  @override
  String screenScraperError(String message) {
    return 'ScreenScraper error: $message';
  }

  @override
  String get screenScraperMediaBox => 'Box';

  @override
  String get screenScraperMediaBoxBack => 'Box (back)';

  @override
  String get screenScraperMediaBox3D => 'Box 3D';

  @override
  String get screenScraperMediaWheel => 'Wheel';

  @override
  String get screenScraperMediaMarquee => 'Marquee';

  @override
  String get screenScraperMediaTitle => 'Title';

  @override
  String get screenScraperMediaScreenshot => 'Screenshot';

  @override
  String get screenScraperMediaFanart => 'Fanart';

  @override
  String get screenScraperMediaMix => 'Mix';

  @override
  String get genreCloudTitle => 'Genre cloud';

  @override
  String get showcaseTitle => 'Showcase';

  @override
  String get showcaseHint => 'What\'s out now and what people are watching';

  @override
  String get showcaseGroupAiring => 'Out now';

  @override
  String get showcaseGroupPopular => 'Popular';

  @override
  String get showcaseAnimeThisSeason => 'Anime this season';

  @override
  String get showcaseAnimeNextSeason => 'Anime next season';

  @override
  String get showcaseNowPlaying => 'In theaters now';

  @override
  String get showcaseUpcomingMovies => 'Coming to theaters';

  @override
  String get showcaseTvEpisodesThisWeek => 'New episodes this week';

  @override
  String get showcaseUpcomingGames => 'Upcoming game releases';

  @override
  String get showcaseTrendingMovies => 'Trending movies';

  @override
  String get showcaseTrendingTvShows => 'Trending TV shows';

  @override
  String get showcasePopularAnime => 'Popular anime';

  @override
  String get showcaseSettingsTitle => 'Customize showcase';

  @override
  String get showcaseSettingsHint => 'Choose which rows to show';

  @override
  String get showcaseResetDefault => 'Reset to default';

  @override
  String get showcaseAlreadyInCollection => 'Already in collection';

  @override
  String get showcaseShowWithBadge => 'Show with badge';

  @override
  String get showcaseHideCompletely => 'Hide completely';

  @override
  String get showcaseRowError => 'Couldn\'t load this row';

  @override
  String showcaseRetryIn(int seconds) {
    return 'Rate limit reached, retry in $seconds s';
  }

  @override
  String get showcaseAllRowsHidden =>
      'All rows are hidden. Turn some on in the showcase settings.';

  @override
  String showcaseEpisodeShort(int number) {
    return 'Ep $number';
  }

  @override
  String showcaseSeasonEpisodeShort(int season, int episode) {
    return 'S${season}E$episode';
  }

  @override
  String showcaseCountdownIn(String countdown) {
    return 'in $countdown';
  }

  @override
  String showcaseCountdownDaysHours(int days, int hours) {
    return '${days}d ${hours}h';
  }

  @override
  String showcaseCountdownHoursMinutes(int hours, int minutes) {
    return '${hours}h ${minutes}m';
  }

  @override
  String showcaseCountdownMinutes(int minutes) {
    return '${minutes}m';
  }

  @override
  String showcaseCountdownDays(int days) {
    return '${days}d';
  }

  @override
  String get showcaseOutNow => 'Out now';

  @override
  String get showcasePremiere => 'Premiere';

  @override
  String get showcaseRelease => 'Release';

  @override
  String showcaseEpisodesCount(int count) {
    return '$count ep';
  }

  @override
  String get showcaseViewList => 'List';

  @override
  String get showcaseViewByDay => 'By date';

  @override
  String get showcaseViewByWeekday => 'By weekday';

  @override
  String get showcaseViewByWeek => 'By week';

  @override
  String get showcaseDateTba => 'Date TBA';

  @override
  String showcaseShowAll(int count) {
    return 'Show all ($count)';
  }

  @override
  String get personalizationTitle => 'Personalization';

  @override
  String get personalizationStatsHint => 'Your library in numbers';

  @override
  String get personalizationRecommendationsHint =>
      'Based on what you finished and rated';

  @override
  String get likesTitle => 'Likes, notes & replays';

  @override
  String get personalizationLikesHint =>
      'Episodes and chapters you marked, titles you replayed';

  @override
  String get likesEmptyTitle => 'Nothing marked yet';

  @override
  String get likesEmptyBody =>
      'Like an episode or leave a note in a title\'s tracker and it will show up here.';

  @override
  String get likesNoMatches => 'Nothing matches the filter';

  @override
  String likesTrackWithDisc(int track, int disc) {
    return 'Track $track · Disc $disc';
  }

  @override
  String likesMarkCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count marks',
      one: '1 mark',
    );
    return '$_temp0';
  }

  @override
  String get likesSectionRewatch => 'Replays';

  @override
  String get likesSectionMarks => 'Likes & notes';

  @override
  String get likesRewatchFilter => 'With replays';

  @override
  String likesRewatchTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count replays',
      one: '1 replay',
    );
    return '$_temp0';
  }

  @override
  String get genreCloudEmpty => 'No genres yet';

  @override
  String get genreCloudEmptyHint => 'Add items with genres to build the cloud';

  @override
  String get genreCloudExportImage => 'Save as image';

  @override
  String get genreCloudExportFailed => 'Couldn\'t save the image';

  @override
  String get genreCloudResetView => 'Reset view';

  @override
  String genreCloudHidden(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hidden (didn\'t fit)',
      one: '1 hidden (didn\'t fit)',
    );
    return '$_temp0';
  }

  @override
  String get facetPlatform => 'Platforms';

  @override
  String get facetDecade => 'Decades';

  @override
  String get recommendationsEmpty => 'No recommendations yet';

  @override
  String get recommendationsEmptyHint =>
      'Complete and rate some movies or shows to get personalized picks';

  @override
  String get recommendationsNoCandidates => 'Nothing new to suggest';

  @override
  String get recommendationsNoCandidatesHint =>
      'We couldn\'t find anything new to suggest right now. Try again later';

  @override
  String get recommendationsNoApiKey => 'TMDB API key required';

  @override
  String get recommendationsNoApiKeyHint =>
      'Add your TMDB API key in Settings to get recommendations';

  @override
  String get recommendationsBecauseLabel => 'Because you liked';

  @override
  String recommendationsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recommendations',
      one: '1 recommendation',
    );
    return '$_temp0';
  }

  @override
  String get itemMarkLike => 'Like';

  @override
  String get itemMarkNote => 'Note';

  @override
  String get seasonRate => 'Rate season';

  @override
  String get seasonRatingLabel => 'Season rating';

  @override
  String get itemMarkNoteHint => 'Write a note…';

  @override
  String get itemMarkSectionTitle => 'Notes & likes';

  @override
  String get itemMarkAdd => 'Add mark';

  @override
  String get itemMarkEmpty => 'No marks yet';

  @override
  String get itemMarkNumber => 'Number';

  @override
  String get itemMarkNumberHint => 'e.g. 12';

  @override
  String get itemMarkNumberHelper => 'Required to save';

  @override
  String get itemMarkCustomType => 'Custom type';

  @override
  String get itemMarkFilterLiked => 'Liked';

  @override
  String get itemMarkFilterCommented => 'With notes';

  @override
  String itemMarkUnitLabel(String type, int number) {
    return '$type $number';
  }

  @override
  String itemMarkEpisodeShort(int season, int episode) {
    return 'S$season·E$episode';
  }

  @override
  String get unitEpisode => 'Episode';

  @override
  String get unitSeason => 'Season';

  @override
  String get unitChapter => 'Chapter';

  @override
  String get unitVolume => 'Volume';

  @override
  String get unitPage => 'Page';

  @override
  String get unitPart => 'Part';

  @override
  String get unitTrack => 'Track';

  @override
  String get unitIssue => 'Issue';

  @override
  String get progressStoppedAt => 'Stopped at';

  @override
  String get cardLinkCopy => 'Copy card link';

  @override
  String get cardLinkCopied => 'Card link copied';

  @override
  String get cardLinkNotFound => 'Card not found';

  @override
  String get cardLinkSearchTitle => 'Link a card';

  @override
  String get cardLinkSearchHint => 'Search cards';

  @override
  String get shortcutsDialogTitle => 'Keyboard shortcuts';

  @override
  String get shortcutsGroupNavigation => 'Navigation';

  @override
  String get shortcutSwitchTab => 'Switch tab';

  @override
  String get shortcutNextTab => 'Next tab';

  @override
  String get shortcutPreviousTab => 'Previous tab';

  @override
  String get shortcutThisHelp => 'This help';

  @override
  String get shortcutZoomIn => 'Zoom in';

  @override
  String get shortcutZoomOut => 'Zoom out';

  @override
  String get shortcutZoomReset => 'Reset zoom';

  @override
  String get shortcutCreateCollection => 'Create collection';

  @override
  String get shortcutImportCollection => 'Import collection';

  @override
  String get shortcutToggleView => 'Toggle view';

  @override
  String get shortcutDeleteCollection => 'Delete collection';

  @override
  String get shortcutRenameCollection => 'Rename collection';

  @override
  String get shortcutAddItems => 'Add items';

  @override
  String get shortcutExportCollection => 'Export collection';

  @override
  String get shortcutImportIntoCollection => 'Import into collection';

  @override
  String get shortcutToggleBoard => 'Toggle Board/Canvas';

  @override
  String get shortcutDeleteItem => 'Delete item';

  @override
  String get shortcutMoveItem => 'Move item';

  @override
  String get shortcutsGroupItemDetail => 'Item detail';

  @override
  String get shortcutLockCanvas => 'Lock/Unlock canvas';

  @override
  String get shortcutMoveToCollection => 'Move to collection';

  @override
  String get shortcutSetRating => 'Set rating';

  @override
  String get shortcutResetRating => 'Reset rating';

  @override
  String get shortcutsGroupTierLists => 'Tier lists';

  @override
  String get shortcutCreateTierList => 'Create tier list';

  @override
  String get shortcutOpenTierList => 'Open tier list';

  @override
  String get shortcutDeleteTierList => 'Delete tier list';

  @override
  String get shortcutsGroupTierList => 'Tier list';

  @override
  String get shortcutAddItem => 'Add item';

  @override
  String get shortcutToggleCompleted => 'Show/hide completed';

  @override
  String get shortcutClearCompleted => 'Clear completed';

  @override
  String get shortcutFocusSearchField => 'Focus search field';

  @override
  String get debugKeyEvents => 'Button key events';

  @override
  String get settingsGamepadDebugSubtitle => 'Capture controller button codes';

  @override
  String get statsTabTitle => 'Statistics';

  @override
  String get statsPeriodAllTime => 'All time';

  @override
  String statsLede(String items) {
    return 'Total $items items in your collection';
  }

  @override
  String get statsMetricMoviesWatched => 'movies watched';

  @override
  String get statsMetricMangaChapters => 'manga chapters';

  @override
  String get statsMetricBookPages => 'book pages';

  @override
  String get statsMetricTracks => 'tracks listened';

  @override
  String get statsMetricEpisodes => 'episodes';

  @override
  String get statsMetricHours => 'watched & played';

  @override
  String get statsMetricAvgRating => 'average rating';

  @override
  String get statsMetricReplays => 'replays';

  @override
  String get statsMetricLikedUnits => 'liked episodes';

  @override
  String statsHoursBreakdown(String manual, String tracker, String estimated) {
    return 'hours: manual $manual · trackers $tracker · estimated $estimated';
  }

  @override
  String get statsMonthsTitle => 'Your year, month by month';

  @override
  String get statsMonthsTitleAllTime => 'This year, month by month';

  @override
  String get statsMonthsHint => 'cover — the highest rated title of the month';

  @override
  String get statsPeakLabel => 'peak';

  @override
  String statsMonthCounts(int items, int episodes) {
    return '$items added · $episodes ep.';
  }

  @override
  String get statsVersusTitle => 'Best and worst';

  @override
  String get statsVersusHint => 'by your own ratings';

  @override
  String get statsBest => 'Best';

  @override
  String get statsWorst => 'Worst';

  @override
  String statsPlatformsSummary(String hours, int games) {
    return '$hours · $games games';
  }

  @override
  String get statsPlatformNone => 'No platform';

  @override
  String statsPlatformsShowAll(int count) {
    return 'Show all ($count)';
  }

  @override
  String get statsPlatformsCollapse => 'Collapse';

  @override
  String get statsHoursUnit => 'h';

  @override
  String get statsTypesTitle => 'Library by type';

  @override
  String get statsTypesHint => 'live status breakdown for each media type';

  @override
  String statsCompletedPercent(int percent) {
    return '$percent% completed';
  }

  @override
  String get statsPlatformMostPlayed => 'most played';

  @override
  String get statsFormatsHint => 'format comes from the source data';

  @override
  String get statsSubgenresTitle => 'Subgenres and tags';

  @override
  String get statsSubgenresHint => 'source tags are shown per type';

  @override
  String get statsCrowdTitle => 'Me vs the crowd';

  @override
  String get statsCrowdHint => 'where my rating differs most from the source';

  @override
  String get statsCrowdHigher => 'I rate them higher';

  @override
  String get statsCrowdLower => 'I rate them lower';

  @override
  String get statsCrowdMyRating => 'my rating';

  @override
  String get statsCrowdSource => 'source';

  @override
  String get statsTopTitle => 'Top rated';

  @override
  String statsTopHint(int count) {
    return '$count highest rated';
  }

  @override
  String get statsEmptyTitle => 'No statistics yet';

  @override
  String get statsEmptyBody =>
      'Add items to your library and they will show up here in numbers.';

  @override
  String get statsExportTitle => 'Export share card';

  @override
  String get statsExportFailed => 'Couldn\'t save the image';

  @override
  String statsShareTitleYear(int year) {
    return 'My $year';
  }

  @override
  String get statsShareTitleAllTime => 'My library';

  @override
  String statsShareLede(String items, String completed, String rating) {
    return '$items items · $completed completed · $rating average';
  }

  @override
  String statsShareBest(String title, String rating) {
    return '$title · $rating — best of the period';
  }

  @override
  String get simklImportTitle => 'Simkl Import';

  @override
  String get settingsSimklImportSubtitle =>
      'Movies, TV shows and anime from your Simkl account';

  @override
  String get simklImportSubtitle =>
      'Connect your Simkl account with a short code — movies, TV shows and anime arrive in one import, together with the episode watch history';

  @override
  String get simklClientIdLabel => 'Simkl app key (client_id)';

  @override
  String get simklGetClientId => 'Get a client_id at simkl.com';

  @override
  String get simklRememberClientId => 'Remember the app key';

  @override
  String get simklGetPin => 'Get code';

  @override
  String get simklGetNewPin => 'Get a new code';

  @override
  String get simklPinPrompt => 'Enter this code at simkl.com/pin:';

  @override
  String get simklPinCopied => 'Code copied';

  @override
  String get simklOpenPinPage => 'Open simkl.com/pin';

  @override
  String get simklWaitingConfirmation => 'Waiting for confirmation…';

  @override
  String get simklPinExpired => 'The code has expired.';

  @override
  String simklConnectedAs(String name) {
    return 'Connected account: $name';
  }

  @override
  String get simklCheckingAccount => 'Checking account…';

  @override
  String get simklRememberToken => 'Stay connected on this device';

  @override
  String get simklRememberTokenSubtitle =>
      'The access token is stored in settings; uncheck to be asked for a code next time';

  @override
  String get simklDisconnect => 'Disconnect';

  @override
  String get simklImportFetching => 'Fetching the Simkl library…';

  @override
  String get simklImportFetchingDetails => 'Fetching details…';

  @override
  String get simklImportWatchHistory => 'Restoring watch history…';

  @override
  String simklImportNewCollectionDefault(String name) {
    return 'Simkl: $name';
  }

  @override
  String get simklImportModeOverwriteSubtitle =>
      'Update status, rating and note on existing items';

  @override
  String get simklClientIdRequired =>
      'The import needs a Simkl app key — enter your client_id';

  @override
  String simklImportRateLimitWait(int seconds, int attempt, int max) {
    return 'Rate limit reached — retrying in ${seconds}s (attempt $attempt/$max)';
  }

  @override
  String get searchSourcePodcasts => 'Podcasts';

  @override
  String get searchHintPodcasts => 'Search podcasts...';

  @override
  String get podcastSheetEpisodes => 'Episodes';

  @override
  String get podcastSheetNoEpisodes => 'Episode list unavailable';

  @override
  String podcastEpisodesCount(int count) {
    return '$count episodes';
  }

  @override
  String get credentialsPodcastIndexSection => 'Podcast Index API';

  @override
  String get credentialsEnterPodcastIndexKey =>
      'Enter your Podcast Index API key';

  @override
  String get credentialsEnterPodcastIndexSecret =>
      'Enter your Podcast Index API secret';

  @override
  String get credentialsPodcastIndexKeyValid => 'Podcast Index keys are valid';

  @override
  String get credentialsPodcastIndexKeyInvalid =>
      'Podcast Index rejected the keys. Check the pair and the system clock';

  @override
  String get welcomeApiPodcastIndexDesc =>
      'Podcast search and episode tracking. Uses a free key/secret pair from api.podcastindex.org.';

  @override
  String get welcomeSourceDescMusicBrainz =>
      'Open music encyclopedia: albums, artists and editions. No key needed.';

  @override
  String get welcomeSourceDescPodcastIndex =>
      'Open podcast catalog with episode-level tracking. Free key/secret pair.';

  @override
  String get creditsPodcastIndexAttribution =>
      'Podcast data from Podcast Index.';

  @override
  String get credentialsApiSecret => 'API Secret';

  @override
  String get markAllListened => 'Mark all listened';

  @override
  String get importStageReading => 'Reading file...';

  @override
  String get importStageFetchingGames => 'Fetching game data...';

  @override
  String get importStageFetchingMovies => 'Fetching movie data...';

  @override
  String get importStageFetchingTvShows => 'Fetching TV show data...';

  @override
  String get importStageFetchingVisualNovels => 'Fetching visual novel data...';

  @override
  String get importStageFetchingManga => 'Fetching manga data...';

  @override
  String get importStageFetchingAnime => 'Fetching anime data...';

  @override
  String get importStageFetchingBooks => 'Fetching book data...';

  @override
  String get importStageCachingMedia => 'Caching media...';

  @override
  String get importStageCreatingCollection => 'Creating collection...';

  @override
  String get importStageResolvingTitles => 'Looking up sources...';

  @override
  String get importStageAddingItems => 'Adding items...';

  @override
  String get importStageImportingCanvas => 'Importing board...';

  @override
  String get importStageRestoringMedia => 'Restoring media data...';

  @override
  String get importStageImportingImages => 'Restoring images...';

  @override
  String get importStageCompleted => 'Import completed';

  @override
  String importBreadcrumb(String title, String source) {
    return '$title → $source';
  }

  @override
  String importTallies(int found, int custom, int ambiguous) {
    return 'Found $found · Custom cards $custom · Ambiguous $ambiguous';
  }

  @override
  String get importStageFetchingAudio => 'Fetching audio data...';

  @override
  String refreshTallies(int updated, int notFound, int failed, int skipped) {
    return 'Updated $updated · Not found $notFound · Errors $failed · Skipped $skipped';
  }

  @override
  String bulkRefreshConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Refresh $count items from their sources?',
      one: 'Refresh 1 item from its source?',
    );
    return '$_temp0';
  }

  @override
  String bulkRefreshSkippedNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count selected items have no source and will be skipped.',
      one: '1 selected item has no source and will be skipped.',
    );
    return '$_temp0';
  }

  @override
  String get bulkRefreshStart => 'Refresh';

  @override
  String get bulkRefreshProblems => 'Not refreshed';

  @override
  String get stop => 'Stop';

  @override
  String get customImportResolveTitle => 'Look up cards in sources';

  @override
  String get customImportResolveHint =>
      'Searches each row by title in the sources of its type (TMDB, IGDB, Kitsu and others). Exactly one match becomes a real card, otherwise a custom card is created. Custom and audio rows are never looked up.';

  @override
  String get importResultUnresolved =>
      'Several records matched, kept as custom cards';

  @override
  String get importResultUnresolvedCopied => 'Titles copied';

  @override
  String get collectionImportPickSource => 'Import into collection';

  @override
  String get collectionImportFromFile => 'From a collection file';

  @override
  String collectionImportLastRun(String date) {
    return 'Last run $date';
  }

  @override
  String collectionImportRerunTitle(String source) {
    return 'Run $source import again?';
  }

  @override
  String collectionImportRerunMessage(String source, String collection) {
    return 'New items from $source are added to “$collection” with the same settings as last time.';
  }

  @override
  String get collectionImportRun => 'Run';

  @override
  String collectionImportSynced(String source, int count) {
    return '$source synced: $count new';
  }

  @override
  String get completeEpisodesTitle => 'Not every episode is watched';

  @override
  String get completeEpisodesBody =>
      'Some episodes are not marked as watched. What should happen to them?';

  @override
  String get completeEpisodesMarkRest => 'Mark the rest as watched today';

  @override
  String get completeEpisodesKeep => 'Complete without marking';

  @override
  String get clearEpisodesTitle => 'Remove episode marks?';

  @override
  String get clearEpisodesBody =>
      'Some episodes are marked as watched. Their watch dates feed your statistics.';

  @override
  String get clearEpisodesRemove => 'Remove marks';

  @override
  String get clearEpisodesKeep => 'Keep marks';
}
