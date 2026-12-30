import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of S
/// returned by `S.of(context)`.
///
/// Applications need to include `S.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: S.localizationsDelegates,
///   supportedLocales: S.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the S.supportedLocales
/// property.
abstract class S {
  S(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static S of(BuildContext context) {
    return Localizations.of<S>(context, S)!;
  }

  static const LocalizationsDelegate<S> delegate = _SDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('pt'),
    Locale('ru'),
    Locale('zh'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Tonkatsu Box'**
  String get appName;

  /// No description provided for @navMain.
  ///
  /// In en, this message translates to:
  /// **'Main'**
  String get navMain;

  /// No description provided for @navCollections.
  ///
  /// In en, this message translates to:
  /// **'Collections'**
  String get navCollections;

  /// No description provided for @navWishlist.
  ///
  /// In en, this message translates to:
  /// **'Wishlist'**
  String get navWishlist;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @navReleases.
  ///
  /// In en, this message translates to:
  /// **'Releases'**
  String get navReleases;

  /// No description provided for @releasesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No tracked shows yet'**
  String get releasesEmpty;

  /// No description provided for @releasesEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Tap the bell on a TV show or anime to track new episodes.'**
  String get releasesEmptyHint;

  /// No description provided for @releasesTrackShow.
  ///
  /// In en, this message translates to:
  /// **'Track releases'**
  String get releasesTrackShow;

  /// No description provided for @releasesUntrackShow.
  ///
  /// In en, this message translates to:
  /// **'Stop tracking'**
  String get releasesUntrackShow;

  /// No description provided for @releasesViewDay.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get releasesViewDay;

  /// No description provided for @releasesViewWeek.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get releasesViewWeek;

  /// No description provided for @releasesViewMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get releasesViewMonth;

  /// No description provided for @releasesTabCalendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get releasesTabCalendar;

  /// No description provided for @releasesTabAll.
  ///
  /// In en, this message translates to:
  /// **'All releases'**
  String get releasesTabAll;

  /// No description provided for @releasesToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get releasesToday;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @releasesNoEpisodes.
  ///
  /// In en, this message translates to:
  /// **'No episodes'**
  String get releasesNoEpisodes;

  /// No description provided for @releasesEpisode.
  ///
  /// In en, this message translates to:
  /// **'Season {season} · Episode {episode}'**
  String releasesEpisode(int season, int episode);

  /// No description provided for @calendarAdd.
  ///
  /// In en, this message translates to:
  /// **'Add to calendar'**
  String get calendarAdd;

  /// No description provided for @calendarRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove from calendar'**
  String get calendarRemove;

  /// No description provided for @date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get date;

  /// No description provided for @calendarRepeat.
  ///
  /// In en, this message translates to:
  /// **'Repeat'**
  String get calendarRepeat;

  /// No description provided for @recurrenceOnce.
  ///
  /// In en, this message translates to:
  /// **'Once'**
  String get recurrenceOnce;

  /// No description provided for @recurrenceWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get recurrenceWeekly;

  /// No description provided for @recurrenceMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get recurrenceMonthly;

  /// No description provided for @statusNotStarted.
  ///
  /// In en, this message translates to:
  /// **'Not Started'**
  String get statusNotStarted;

  /// No description provided for @statusPlaying.
  ///
  /// In en, this message translates to:
  /// **'Playing'**
  String get statusPlaying;

  /// No description provided for @statusWatching.
  ///
  /// In en, this message translates to:
  /// **'Watching'**
  String get statusWatching;

  /// No description provided for @statusListening.
  ///
  /// In en, this message translates to:
  /// **'Listening'**
  String get statusListening;

  /// No description provided for @statusReading.
  ///
  /// In en, this message translates to:
  /// **'Reading'**
  String get statusReading;

  /// No description provided for @statusInProgress.
  ///
  /// In en, this message translates to:
  /// **'In Progress'**
  String get statusInProgress;

  /// No description provided for @statusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get statusCompleted;

  /// No description provided for @statusDropped.
  ///
  /// In en, this message translates to:
  /// **'Dropped'**
  String get statusDropped;

  /// No description provided for @statusPlanned.
  ///
  /// In en, this message translates to:
  /// **'Planned'**
  String get statusPlanned;

  /// No description provided for @statusReplay.
  ///
  /// In en, this message translates to:
  /// **'Replay'**
  String get statusReplay;

  /// No description provided for @statusIgnored.
  ///
  /// In en, this message translates to:
  /// **'Ignored'**
  String get statusIgnored;

  /// No description provided for @statusFilterSelected.
  ///
  /// In en, this message translates to:
  /// **'Statuses: {count}'**
  String statusFilterSelected(int count);

  /// No description provided for @rewatchCountEdit.
  ///
  /// In en, this message translates to:
  /// **'Replay count'**
  String get rewatchCountEdit;

  /// No description provided for @rewatchCountHint.
  ///
  /// In en, this message translates to:
  /// **'Empty = not tracked'**
  String get rewatchCountHint;

  /// No description provided for @statusReplaying.
  ///
  /// In en, this message translates to:
  /// **'Replaying'**
  String get statusReplaying;

  /// No description provided for @statusRewatching.
  ///
  /// In en, this message translates to:
  /// **'Rewatching'**
  String get statusRewatching;

  /// No description provided for @statusRereading.
  ///
  /// In en, this message translates to:
  /// **'Rereading'**
  String get statusRereading;

  /// No description provided for @statusRelistening.
  ///
  /// In en, this message translates to:
  /// **'Relistening'**
  String get statusRelistening;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @mediaTypeGame.
  ///
  /// In en, this message translates to:
  /// **'Game'**
  String get mediaTypeGame;

  /// No description provided for @mediaTypeMovie.
  ///
  /// In en, this message translates to:
  /// **'Movie'**
  String get mediaTypeMovie;

  /// No description provided for @mediaTypeTvShow.
  ///
  /// In en, this message translates to:
  /// **'TV Show'**
  String get mediaTypeTvShow;

  /// No description provided for @mediaTypeAnimation.
  ///
  /// In en, this message translates to:
  /// **'Animation'**
  String get mediaTypeAnimation;

  /// No description provided for @mediaTypeVisualNovel.
  ///
  /// In en, this message translates to:
  /// **'Visual Novel'**
  String get mediaTypeVisualNovel;

  /// No description provided for @mediaTypeManga.
  ///
  /// In en, this message translates to:
  /// **'Manga'**
  String get mediaTypeManga;

  /// No description provided for @mediaTypeAnime.
  ///
  /// In en, this message translates to:
  /// **'Anime'**
  String get mediaTypeAnime;

  /// No description provided for @mediaTypeBook.
  ///
  /// In en, this message translates to:
  /// **'Book'**
  String get mediaTypeBook;

  /// No description provided for @mediaTypeAudio.
  ///
  /// In en, this message translates to:
  /// **'Audio'**
  String get mediaTypeAudio;

  /// No description provided for @mediaTypeCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get mediaTypeCustom;

  /// No description provided for @sortManualDisplay.
  ///
  /// In en, this message translates to:
  /// **'Manual'**
  String get sortManualDisplay;

  /// No description provided for @sortManualDesc.
  ///
  /// In en, this message translates to:
  /// **'Custom order'**
  String get sortManualDesc;

  /// No description provided for @sortDateDisplay.
  ///
  /// In en, this message translates to:
  /// **'Date Added'**
  String get sortDateDisplay;

  /// No description provided for @sortDateDesc.
  ///
  /// In en, this message translates to:
  /// **'Newest first'**
  String get sortDateDesc;

  /// No description provided for @status.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get status;

  /// No description provided for @movieStatusReleased.
  ///
  /// In en, this message translates to:
  /// **'Released'**
  String get movieStatusReleased;

  /// No description provided for @movieStatusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get movieStatusCompleted;

  /// No description provided for @movieStatusPostProduction.
  ///
  /// In en, this message translates to:
  /// **'Filming / Post-production'**
  String get movieStatusPostProduction;

  /// No description provided for @movieStatusPreProduction.
  ///
  /// In en, this message translates to:
  /// **'Pre-production'**
  String get movieStatusPreProduction;

  /// No description provided for @movieStatusAnnounced.
  ///
  /// In en, this message translates to:
  /// **'Announced'**
  String get movieStatusAnnounced;

  /// No description provided for @sortStatusDesc.
  ///
  /// In en, this message translates to:
  /// **'Active first'**
  String get sortStatusDesc;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @sortNameShort.
  ///
  /// In en, this message translates to:
  /// **'A-Z'**
  String get sortNameShort;

  /// No description provided for @rating.
  ///
  /// In en, this message translates to:
  /// **'Rating'**
  String get rating;

  /// No description provided for @sortRatingDesc.
  ///
  /// In en, this message translates to:
  /// **'Highest first'**
  String get sortRatingDesc;

  /// No description provided for @sortFavoriteDesc.
  ///
  /// In en, this message translates to:
  /// **'Favorites first'**
  String get sortFavoriteDesc;

  /// No description provided for @sortExternalRatingDisplay.
  ///
  /// In en, this message translates to:
  /// **'External Rating'**
  String get sortExternalRatingDisplay;

  /// No description provided for @sortExternalRatingShort.
  ///
  /// In en, this message translates to:
  /// **'IGDB/TMDB'**
  String get sortExternalRatingShort;

  /// No description provided for @sortLastActivityDisplay.
  ///
  /// In en, this message translates to:
  /// **'Last Activity'**
  String get sortLastActivityDisplay;

  /// No description provided for @sortLastActivityShort.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get sortLastActivityShort;

  /// No description provided for @sortLastActivityDesc.
  ///
  /// In en, this message translates to:
  /// **'Recent first'**
  String get sortLastActivityDesc;

  /// No description provided for @sortStartDateDisplay.
  ///
  /// In en, this message translates to:
  /// **'Start Date'**
  String get sortStartDateDisplay;

  /// No description provided for @sortStartDateShort.
  ///
  /// In en, this message translates to:
  /// **'Started'**
  String get sortStartDateShort;

  /// No description provided for @sortCompletionDateDisplay.
  ///
  /// In en, this message translates to:
  /// **'Completion Date'**
  String get sortCompletionDateDisplay;

  /// No description provided for @sortCompletionDateShort.
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get sortCompletionDateShort;

  /// No description provided for @sortReleaseDateDisplay.
  ///
  /// In en, this message translates to:
  /// **'Release Date'**
  String get sortReleaseDateDisplay;

  /// No description provided for @sortReleaseDateShort.
  ///
  /// In en, this message translates to:
  /// **'Released'**
  String get sortReleaseDateShort;

  /// No description provided for @sortDateOldest.
  ///
  /// In en, this message translates to:
  /// **'Oldest first'**
  String get sortDateOldest;

  /// No description provided for @sortStatusFinished.
  ///
  /// In en, this message translates to:
  /// **'Finished first'**
  String get sortStatusFinished;

  /// No description provided for @sortRatingLowest.
  ///
  /// In en, this message translates to:
  /// **'Lowest first'**
  String get sortRatingLowest;

  /// No description provided for @sortFavoriteLast.
  ///
  /// In en, this message translates to:
  /// **'Favorites last'**
  String get sortFavoriteLast;

  /// No description provided for @searchSortRelevanceShort.
  ///
  /// In en, this message translates to:
  /// **'Rel'**
  String get searchSortRelevanceShort;

  /// No description provided for @searchSortRatingShort.
  ///
  /// In en, this message translates to:
  /// **'Rate'**
  String get searchSortRatingShort;

  /// No description provided for @searchSortRatingDisplay.
  ///
  /// In en, this message translates to:
  /// **'Rating'**
  String get searchSortRatingDisplay;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get confirm;

  /// No description provided for @restore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restore;

  /// No description provided for @create.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get create;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @rename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get rename;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get reset;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @open.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get open;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @moveToTop.
  ///
  /// In en, this message translates to:
  /// **'Move to top'**
  String get moveToTop;

  /// No description provided for @moveToBottom.
  ///
  /// In en, this message translates to:
  /// **'Move to bottom'**
  String get moveToBottom;

  /// No description provided for @favorite.
  ///
  /// In en, this message translates to:
  /// **'Favorite'**
  String get favorite;

  /// No description provided for @randomPick.
  ///
  /// In en, this message translates to:
  /// **'Random'**
  String get randomPick;

  /// No description provided for @randomPickEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing to pick from'**
  String get randomPickEmpty;

  /// No description provided for @newYearGreeting.
  ///
  /// In en, this message translates to:
  /// **'Happy New Year!'**
  String get newYearGreeting;

  /// No description provided for @addToFavorites.
  ///
  /// In en, this message translates to:
  /// **'Add to favorites'**
  String get addToFavorites;

  /// No description provided for @removeFromFavorites.
  ///
  /// In en, this message translates to:
  /// **'Remove from favorites'**
  String get removeFromFavorites;

  /// No description provided for @bulkSelected.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 selected} other{{count} selected}}'**
  String bulkSelected(int count);

  /// No description provided for @bulkClearSelection.
  ///
  /// In en, this message translates to:
  /// **'Clear selection'**
  String get bulkClearSelection;

  /// No description provided for @selectAll.
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get selectAll;

  /// No description provided for @bulkMove.
  ///
  /// In en, this message translates to:
  /// **'Move selected to collection'**
  String get bulkMove;

  /// No description provided for @bulkCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy selected to collection'**
  String get bulkCopy;

  /// No description provided for @bulkChangeStatus.
  ///
  /// In en, this message translates to:
  /// **'Change status'**
  String get bulkChangeStatus;

  /// No description provided for @bulkRemoveConfirm.
  ///
  /// In en, this message translates to:
  /// **'Remove {count, plural, =1{1 item} other{{count} items}} from this collection?'**
  String bulkRemoveConfirm(int count);

  /// No description provided for @bulkResult.
  ///
  /// In en, this message translates to:
  /// **'Done: {done} • Duplicates: {skipped}'**
  String bulkResult(int done, int skipped);

  /// No description provided for @bulkRemoved.
  ///
  /// In en, this message translates to:
  /// **'Removed: {count}'**
  String bulkRemoved(int count);

  /// No description provided for @bulkStatusUpdated.
  ///
  /// In en, this message translates to:
  /// **'Status updated for {count, plural, =1{1 item} other{{count} items}}'**
  String bulkStatusUpdated(int count);

  /// No description provided for @bulkAddTags.
  ///
  /// In en, this message translates to:
  /// **'Add tags'**
  String get bulkAddTags;

  /// No description provided for @bulkRemoveTags.
  ///
  /// In en, this message translates to:
  /// **'Remove tags'**
  String get bulkRemoveTags;

  /// No description provided for @bulkAddTagsTitle.
  ///
  /// In en, this message translates to:
  /// **'Add tags to {count, plural, =1{1 item} other{{count} items}}'**
  String bulkAddTagsTitle(int count);

  /// No description provided for @bulkRemoveTagsTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove tags from {count, plural, =1{1 item} other{{count} items}}'**
  String bulkRemoveTagsTitle(int count);

  /// No description provided for @bulkTagsAdded.
  ///
  /// In en, this message translates to:
  /// **'Tags added: {count}'**
  String bulkTagsAdded(int count);

  /// No description provided for @bulkTagsRemoved.
  ///
  /// In en, this message translates to:
  /// **'Tags removed: {count}'**
  String bulkTagsRemoved(int count);

  /// No description provided for @bulkTagsUnchanged.
  ///
  /// In en, this message translates to:
  /// **'Nothing to change'**
  String get bulkTagsUnchanged;

  /// No description provided for @bulkExportPngTitle.
  ///
  /// In en, this message translates to:
  /// **'Export as PNG'**
  String get bulkExportPngTitle;

  /// No description provided for @columnsCount.
  ///
  /// In en, this message translates to:
  /// **'Columns'**
  String get columnsCount;

  /// No description provided for @bulkExportPngItemsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item} other{{count} items}}'**
  String bulkExportPngItemsCount(int count);

  /// No description provided for @bulkExportPngItemsCountPreview.
  ///
  /// In en, this message translates to:
  /// **'{total, plural, =1{1 item} other{{total} items}} ({preview} shown in preview)'**
  String bulkExportPngItemsCountPreview(int total, int preview);

  /// No description provided for @bulkExportPngPreparing.
  ///
  /// In en, this message translates to:
  /// **'Preparing covers: {done} / {total}'**
  String bulkExportPngPreparing(int done, int total);

  /// No description provided for @bulkExportPngSave.
  ///
  /// In en, this message translates to:
  /// **'Save PNG'**
  String get bulkExportPngSave;

  /// No description provided for @imageSaved.
  ///
  /// In en, this message translates to:
  /// **'Image saved'**
  String get imageSaved;

  /// No description provided for @bulkExportPngFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to save image'**
  String get bulkExportPngFailed;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @update.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get update;

  /// No description provided for @test.
  ///
  /// In en, this message translates to:
  /// **'Test'**
  String get test;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @keep.
  ///
  /// In en, this message translates to:
  /// **'Keep'**
  String get keep;

  /// No description provided for @change.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get change;

  /// No description provided for @settingsProfile.
  ///
  /// In en, this message translates to:
  /// **'Collection author'**
  String get settingsProfile;

  /// No description provided for @settingsProfileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Author name for your collections'**
  String get settingsProfileSubtitle;

  /// No description provided for @settingsAuthorName.
  ///
  /// In en, this message translates to:
  /// **'Author name'**
  String get settingsAuthorName;

  /// No description provided for @settingsCredentialsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'IGDB, SteamGridDB, TMDB API keys'**
  String get settingsCredentialsSubtitle;

  /// No description provided for @settingsCacheSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Offline mode and cover storage'**
  String get settingsCacheSubtitle;

  /// No description provided for @settingsDatabaseSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Export, import, reset'**
  String get settingsDatabaseSubtitle;

  /// No description provided for @settingsTraktImportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Watch history, ratings, watchlist'**
  String get settingsTraktImportSubtitle;

  /// No description provided for @settingsKinoriumImport.
  ///
  /// In en, this message translates to:
  /// **'Kinorium Import'**
  String get settingsKinoriumImport;

  /// No description provided for @settingsKinoriumImportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Movies & shows from a CSV export'**
  String get settingsKinoriumImportSubtitle;

  /// No description provided for @settingsDebug.
  ///
  /// In en, this message translates to:
  /// **'Debug'**
  String get settingsDebug;

  /// No description provided for @settingsDebugSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Developer tools'**
  String get settingsDebugSubtitle;

  /// No description provided for @settingsDebugSubtitleNoKey.
  ///
  /// In en, this message translates to:
  /// **'Set SteamGridDB key first for some tools'**
  String get settingsDebugSubtitleNoKey;

  /// No description provided for @settingsHelp.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get settingsHelp;

  /// No description provided for @settingsWelcomeGuide.
  ///
  /// In en, this message translates to:
  /// **'Welcome Guide'**
  String get settingsWelcomeGuide;

  /// No description provided for @settingsWelcomeGuideSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Getting started with Tonkatsu Box'**
  String get settingsWelcomeGuideSubtitle;

  /// No description provided for @settingsAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAbout;

  /// No description provided for @settingsVersion.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get settingsVersion;

  /// No description provided for @settingsCreditsLicenses.
  ///
  /// In en, this message translates to:
  /// **'Credits & Licenses'**
  String get settingsCreditsLicenses;

  /// No description provided for @settingsChangelog.
  ///
  /// In en, this message translates to:
  /// **'What\'s New'**
  String get settingsChangelog;

  /// No description provided for @settingsChangelogEmpty.
  ///
  /// In en, this message translates to:
  /// **'No release notes available'**
  String get settingsChangelogEmpty;

  /// No description provided for @settingsCreditsLicensesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'TMDB, IGDB, SteamGridDB, open-source licenses'**
  String get settingsCreditsLicensesSubtitle;

  /// No description provided for @settingsError.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get settingsError;

  /// No description provided for @settingsAppLanguage.
  ///
  /// In en, this message translates to:
  /// **'App Language'**
  String get settingsAppLanguage;

  /// No description provided for @settingsConnections.
  ///
  /// In en, this message translates to:
  /// **'Connections'**
  String get settingsConnections;

  /// No description provided for @settingsApiKeys.
  ///
  /// In en, this message translates to:
  /// **'API Keys'**
  String get settingsApiKeys;

  /// No description provided for @credentialsServerTokenLabel.
  ///
  /// In en, this message translates to:
  /// **'Server access token'**
  String get credentialsServerTokenLabel;

  /// No description provided for @credentialsServerTokenHint.
  ///
  /// In en, this message translates to:
  /// **'Needed only when the server runs with TONKATSU_AUTH=token. Saving restarts the app.'**
  String get credentialsServerTokenHint;

  /// No description provided for @credentialsServerTokenSaved.
  ///
  /// In en, this message translates to:
  /// **'Server token saved'**
  String get credentialsServerTokenSaved;

  /// No description provided for @serverTokenTitle.
  ///
  /// In en, this message translates to:
  /// **'Server access token'**
  String get serverTokenTitle;

  /// No description provided for @serverTokenBody.
  ///
  /// In en, this message translates to:
  /// **'This server asks for an access token. It is printed in the server log as a sign-in link on every start and kept in the auth_token file in the data folder.'**
  String get serverTokenBody;

  /// No description provided for @serverTokenFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Token'**
  String get serverTokenFieldLabel;

  /// No description provided for @serverTokenConnect.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get serverTokenConnect;

  /// No description provided for @serverTokenRejected.
  ///
  /// In en, this message translates to:
  /// **'The server rejected this token'**
  String get serverTokenRejected;

  /// No description provided for @credentialsServerManagedTitle.
  ///
  /// In en, this message translates to:
  /// **'Keys are stored on the server'**
  String get credentialsServerManagedTitle;

  /// No description provided for @credentialsServerManagedBody.
  ///
  /// In en, this message translates to:
  /// **'Anything entered below is saved on the selfhost server, not in this browser — that is where requests to the APIs are made from. You can also load them from a config file exported on desktop.'**
  String get credentialsServerManagedBody;

  /// No description provided for @credentialsUploadFromConfig.
  ///
  /// In en, this message translates to:
  /// **'Load keys from a config file'**
  String get credentialsUploadFromConfig;

  /// No description provided for @credentialsUploadNoKeys.
  ///
  /// In en, this message translates to:
  /// **'No API keys in that file'**
  String get credentialsUploadNoKeys;

  /// No description provided for @credentialsUploadDone.
  ///
  /// In en, this message translates to:
  /// **'{count} keys stored on the server'**
  String credentialsUploadDone(int count);

  /// No description provided for @settingsApiKeysValue.
  ///
  /// In en, this message translates to:
  /// **'{active}/{total}'**
  String settingsApiKeysValue(int active, int total);

  /// No description provided for @settingsAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearance;

  /// No description provided for @settingsAppearanceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Language, display and content'**
  String get settingsAppearanceSubtitle;

  /// No description provided for @settingsTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsTheme;

  /// No description provided for @settingsThemeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'App color theme'**
  String get settingsThemeSubtitle;

  /// No description provided for @settingsThemeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get settingsThemeDark;

  /// No description provided for @settingsThemeSakura.
  ///
  /// In en, this message translates to:
  /// **'Sakura'**
  String get settingsThemeSakura;

  /// No description provided for @settingsThemePs1.
  ///
  /// In en, this message translates to:
  /// **'PS1 Retro'**
  String get settingsThemePs1;

  /// No description provided for @settingsThemeEva.
  ///
  /// In en, this message translates to:
  /// **'Eva Azure'**
  String get settingsThemeEva;

  /// No description provided for @settingsSkin.
  ///
  /// In en, this message translates to:
  /// **'Style'**
  String get settingsSkin;

  /// No description provided for @settingsSkinSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Glass or the classic look'**
  String get settingsSkinSubtitle;

  /// No description provided for @settingsSkinGlass.
  ///
  /// In en, this message translates to:
  /// **'Glass'**
  String get settingsSkinGlass;

  /// No description provided for @settingsSkinClassic.
  ///
  /// In en, this message translates to:
  /// **'Classic'**
  String get settingsSkinClassic;

  /// No description provided for @settingsCardLook.
  ///
  /// In en, this message translates to:
  /// **'Card style'**
  String get settingsCardLook;

  /// No description provided for @settingsCardLookSubtitle.
  ///
  /// In en, this message translates to:
  /// **'How posters look in grids'**
  String get settingsCardLookSubtitle;

  /// No description provided for @settingsCardLookClassic.
  ///
  /// In en, this message translates to:
  /// **'Classic'**
  String get settingsCardLookClassic;

  /// No description provided for @settingsCardLookCurved.
  ///
  /// In en, this message translates to:
  /// **'Curved glass'**
  String get settingsCardLookCurved;

  /// No description provided for @settingsCardLookSlab.
  ///
  /// In en, this message translates to:
  /// **'Slab'**
  String get settingsCardLookSlab;

  /// No description provided for @settingsCardLookJewel.
  ///
  /// In en, this message translates to:
  /// **'Jewel case'**
  String get settingsCardLookJewel;

  /// No description provided for @settingsCardLookCinema.
  ///
  /// In en, this message translates to:
  /// **'Cinema'**
  String get settingsCardLookCinema;

  /// No description provided for @settingsCardLookShelf.
  ///
  /// In en, this message translates to:
  /// **'Shelf'**
  String get settingsCardLookShelf;

  /// No description provided for @settingsCardLookTilt.
  ///
  /// In en, this message translates to:
  /// **'Tilt'**
  String get settingsCardLookTilt;

  /// No description provided for @settingsCardLookKino.
  ///
  /// In en, this message translates to:
  /// **'Hover sheet'**
  String get settingsCardLookKino;

  /// No description provided for @settingsCardLookMinimal.
  ///
  /// In en, this message translates to:
  /// **'Minimal'**
  String get settingsCardLookMinimal;

  /// No description provided for @settingsCardLookRibbon.
  ///
  /// In en, this message translates to:
  /// **'Ribbon'**
  String get settingsCardLookRibbon;

  /// No description provided for @settingsProxy.
  ///
  /// In en, this message translates to:
  /// **'Proxy'**
  String get settingsProxy;

  /// No description provided for @settingsProxySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Send the app\'s traffic through a local HTTP proxy'**
  String get settingsProxySubtitle;

  /// No description provided for @settingsProxyHint.
  ///
  /// In en, this message translates to:
  /// **'Enter the local HTTP port your VPN app opens (the Clash mixed port is usually 7890). Addresses on your own network always connect directly.'**
  String get settingsProxyHint;

  /// No description provided for @settingsProxyEnabled.
  ///
  /// In en, this message translates to:
  /// **'Enable proxy'**
  String get settingsProxyEnabled;

  /// No description provided for @settingsProxyHost.
  ///
  /// In en, this message translates to:
  /// **'Host'**
  String get settingsProxyHost;

  /// No description provided for @settingsProxyPort.
  ///
  /// In en, this message translates to:
  /// **'Port'**
  String get settingsProxyPort;

  /// No description provided for @settingsProxyInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a host name or IP address and a port from 1 to 65535'**
  String get settingsProxyInvalid;

  /// No description provided for @settingsWallpaper.
  ///
  /// In en, this message translates to:
  /// **'Wallpaper'**
  String get settingsWallpaper;

  /// No description provided for @settingsWallpaperSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Picture behind the glass frame'**
  String get settingsWallpaperSubtitle;

  /// No description provided for @settingsWallpaperDefault.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get settingsWallpaperDefault;

  /// No description provided for @settingsWallpaperCustom.
  ///
  /// In en, this message translates to:
  /// **'Your image'**
  String get settingsWallpaperCustom;

  /// No description provided for @settingsWallpaperChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose image…'**
  String get settingsWallpaperChoose;

  /// No description provided for @settingsWallpaperReset.
  ///
  /// In en, this message translates to:
  /// **'Reset to default'**
  String get settingsWallpaperReset;

  /// No description provided for @settingsWallpaperError.
  ///
  /// In en, this message translates to:
  /// **'Could not save the wallpaper'**
  String get settingsWallpaperError;

  /// No description provided for @settingsAppLanguageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Interface language'**
  String get settingsAppLanguageSubtitle;

  /// No description provided for @settingsContentLanguageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'For now TMDB only (movies and TV shows)'**
  String get settingsContentLanguageSubtitle;

  /// No description provided for @settingsDataSources.
  ///
  /// In en, this message translates to:
  /// **'Data Sources'**
  String get settingsDataSources;

  /// No description provided for @settingsDataSourcesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'IGDB, TMDB, SteamGridDB'**
  String get settingsDataSourcesSubtitle;

  /// No description provided for @settingsApiKeysSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Configure connections to databases'**
  String get settingsApiKeysSubtitle;

  /// No description provided for @settingsStorage.
  ///
  /// In en, this message translates to:
  /// **'Storage'**
  String get settingsStorage;

  /// No description provided for @settingsStorageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Image cache and database'**
  String get settingsStorageSubtitle;

  /// No description provided for @settingsBackup.
  ///
  /// In en, this message translates to:
  /// **'Backup'**
  String get settingsBackup;

  /// No description provided for @settingsBackupSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Full data backup and restore'**
  String get settingsBackupSubtitle;

  /// No description provided for @settingsBackupAll.
  ///
  /// In en, this message translates to:
  /// **'Backup All Data'**
  String get settingsBackupAll;

  /// No description provided for @settingsBackupAllSubtitle.
  ///
  /// In en, this message translates to:
  /// **'All collections, wishlist, and settings'**
  String get settingsBackupAllSubtitle;

  /// No description provided for @settingsRestoreBackup.
  ///
  /// In en, this message translates to:
  /// **'Restore from Backup'**
  String get settingsRestoreBackup;

  /// No description provided for @settingsRestoreBackupSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Import backup archive'**
  String get settingsRestoreBackupSubtitle;

  /// No description provided for @backupSuccess.
  ///
  /// In en, this message translates to:
  /// **'Backup saved: {collections} collections, {items} items'**
  String backupSuccess(int collections, int items);

  /// No description provided for @restoreConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore Backup?'**
  String get restoreConfirmTitle;

  /// No description provided for @restoreConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'{collections} collections, {items} items, {wishlist} wishlist entries'**
  String restoreConfirmBody(int collections, int items, int wishlist);

  /// No description provided for @restoreConfirmHint.
  ///
  /// In en, this message translates to:
  /// **'Existing collections will not be affected'**
  String get restoreConfirmHint;

  /// No description provided for @restoreSettings.
  ///
  /// In en, this message translates to:
  /// **'Restore settings'**
  String get restoreSettings;

  /// No description provided for @restoreWishlist.
  ///
  /// In en, this message translates to:
  /// **'Restore wishlist'**
  String get restoreWishlist;

  /// No description provided for @restoreSuccess.
  ///
  /// In en, this message translates to:
  /// **'Restored {collections} collections, {items} items'**
  String restoreSuccess(int collections, int items);

  /// No description provided for @restoreInvalidArchive.
  ///
  /// In en, this message translates to:
  /// **'Invalid backup archive'**
  String get restoreInvalidArchive;

  /// No description provided for @restoreProgressTitle.
  ///
  /// In en, this message translates to:
  /// **'Restoring backup'**
  String get restoreProgressTitle;

  /// No description provided for @restoreProgressWarning.
  ///
  /// In en, this message translates to:
  /// **'Do not close the app. This may take several minutes for large backups.'**
  String get restoreProgressWarning;

  /// No description provided for @restoreStageReading.
  ///
  /// In en, this message translates to:
  /// **'Reading archive…'**
  String get restoreStageReading;

  /// No description provided for @restoreStageCollections.
  ///
  /// In en, this message translates to:
  /// **'Restoring collections… ({current}/{total})'**
  String restoreStageCollections(int current, int total);

  /// No description provided for @restoreStageWishlist.
  ///
  /// In en, this message translates to:
  /// **'Restoring wishlist…'**
  String get restoreStageWishlist;

  /// No description provided for @restoreStageSettings.
  ///
  /// In en, this message translates to:
  /// **'Restoring settings…'**
  String get restoreStageSettings;

  /// No description provided for @restoreStageFinalizing.
  ///
  /// In en, this message translates to:
  /// **'Finishing up…'**
  String get restoreStageFinalizing;

  /// No description provided for @settingsImport.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get settingsImport;

  /// No description provided for @settingsImportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Import collections from external services'**
  String get settingsImportSubtitle;

  /// No description provided for @settingsContentLanguage.
  ///
  /// In en, this message translates to:
  /// **'Content Language'**
  String get settingsContentLanguage;

  /// No description provided for @settingsData.
  ///
  /// In en, this message translates to:
  /// **'Data'**
  String get settingsData;

  /// No description provided for @settingsCacheValue.
  ///
  /// In en, this message translates to:
  /// **'{size}'**
  String settingsCacheValue(String size);

  /// No description provided for @credentialsTitle.
  ///
  /// In en, this message translates to:
  /// **'Credentials'**
  String get credentialsTitle;

  /// No description provided for @credentialsWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Tonkatsu Box!'**
  String get credentialsWelcome;

  /// No description provided for @credentialsWelcomeHint.
  ///
  /// In en, this message translates to:
  /// **'To get started, you need to set up your IGDB API credentials. Get your Client ID and Client Secret from the Twitch Developer Console.'**
  String get credentialsWelcomeHint;

  /// No description provided for @credentialsCopyTwitchUrl.
  ///
  /// In en, this message translates to:
  /// **'Copy Twitch Console URL'**
  String get credentialsCopyTwitchUrl;

  /// No description provided for @credentialsUrlCopied.
  ///
  /// In en, this message translates to:
  /// **'URL copied: {url}'**
  String credentialsUrlCopied(String url);

  /// No description provided for @credentialsIgdbSection.
  ///
  /// In en, this message translates to:
  /// **'IGDB API Credentials'**
  String get credentialsIgdbSection;

  /// No description provided for @credentialsClientId.
  ///
  /// In en, this message translates to:
  /// **'Client ID'**
  String get credentialsClientId;

  /// No description provided for @credentialsClientIdHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your Twitch Client ID'**
  String get credentialsClientIdHint;

  /// No description provided for @credentialsClientSecret.
  ///
  /// In en, this message translates to:
  /// **'Client Secret'**
  String get credentialsClientSecret;

  /// No description provided for @credentialsClientSecretHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your Twitch Client Secret'**
  String get credentialsClientSecretHint;

  /// No description provided for @credentialsConnectionStatus.
  ///
  /// In en, this message translates to:
  /// **'Connection Status'**
  String get credentialsConnectionStatus;

  /// No description provided for @credentialsPlatformsSynced.
  ///
  /// In en, this message translates to:
  /// **'Platforms synced'**
  String get credentialsPlatformsSynced;

  /// No description provided for @credentialsPlatformsAvailable.
  ///
  /// In en, this message translates to:
  /// **'Platforms available'**
  String get credentialsPlatformsAvailable;

  /// No description provided for @credentialsLastSync.
  ///
  /// In en, this message translates to:
  /// **'Last sync'**
  String get credentialsLastSync;

  /// No description provided for @credentialsVerifyConnection.
  ///
  /// In en, this message translates to:
  /// **'Verify Connection'**
  String get credentialsVerifyConnection;

  /// No description provided for @credentialsRefreshPlatforms.
  ///
  /// In en, this message translates to:
  /// **'Refresh Platforms'**
  String get credentialsRefreshPlatforms;

  /// No description provided for @credentialsSteamGridDbSection.
  ///
  /// In en, this message translates to:
  /// **'SteamGridDB API'**
  String get credentialsSteamGridDbSection;

  /// No description provided for @credentialsApiKey.
  ///
  /// In en, this message translates to:
  /// **'API Key'**
  String get credentialsApiKey;

  /// No description provided for @credentialsUsingBuiltInKey.
  ///
  /// In en, this message translates to:
  /// **'Using built-in key'**
  String get credentialsUsingBuiltInKey;

  /// No description provided for @credentialsEnterSteamGridDbKey.
  ///
  /// In en, this message translates to:
  /// **'Enter your SteamGridDB API key'**
  String get credentialsEnterSteamGridDbKey;

  /// No description provided for @credentialsTmdbSection.
  ///
  /// In en, this message translates to:
  /// **'TMDB API (Movies & TV)'**
  String get credentialsTmdbSection;

  /// No description provided for @credentialsTvdbSection.
  ///
  /// In en, this message translates to:
  /// **'TheTVDB API (Movies & TV)'**
  String get credentialsTvdbSection;

  /// No description provided for @credentialsEnterTmdbKey.
  ///
  /// In en, this message translates to:
  /// **'Enter your TMDB API key (v3)'**
  String get credentialsEnterTmdbKey;

  /// No description provided for @credentialsEnterTvdbKey.
  ///
  /// In en, this message translates to:
  /// **'Enter your TheTVDB API key (v4)'**
  String get credentialsEnterTvdbKey;

  /// No description provided for @credentialsComicVineSection.
  ///
  /// In en, this message translates to:
  /// **'ComicVine API (Comics)'**
  String get credentialsComicVineSection;

  /// No description provided for @credentialsEnterComicVineKey.
  ///
  /// In en, this message translates to:
  /// **'Enter your ComicVine API key'**
  String get credentialsEnterComicVineKey;

  /// No description provided for @credentialsGoogleBooksSection.
  ///
  /// In en, this message translates to:
  /// **'Google Books API (Books)'**
  String get credentialsGoogleBooksSection;

  /// No description provided for @credentialsEnterGoogleBooksKey.
  ///
  /// In en, this message translates to:
  /// **'Enter your Google Books API key (optional)'**
  String get credentialsEnterGoogleBooksKey;

  /// No description provided for @credentialsHardcoverSection.
  ///
  /// In en, this message translates to:
  /// **'Hardcover API (Books)'**
  String get credentialsHardcoverSection;

  /// No description provided for @credentialsEnterHardcoverKey.
  ///
  /// In en, this message translates to:
  /// **'Enter your Hardcover API token'**
  String get credentialsEnterHardcoverKey;

  /// No description provided for @credentialsOwnKeyHint.
  ///
  /// In en, this message translates to:
  /// **'For better rate limits we recommend using your own API key.'**
  String get credentialsOwnKeyHint;

  /// No description provided for @credentialsConnected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get credentialsConnected;

  /// No description provided for @credentialsConnectionError.
  ///
  /// In en, this message translates to:
  /// **'Connection Error'**
  String get credentialsConnectionError;

  /// No description provided for @credentialsChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking...'**
  String get credentialsChecking;

  /// No description provided for @credentialsNotConnected.
  ///
  /// In en, this message translates to:
  /// **'Not Connected'**
  String get credentialsNotConnected;

  /// No description provided for @credentialsEnterBoth.
  ///
  /// In en, this message translates to:
  /// **'Please enter both Client ID and Client Secret'**
  String get credentialsEnterBoth;

  /// No description provided for @credentialsConnectedSynced.
  ///
  /// In en, this message translates to:
  /// **'Connected & platforms synced!'**
  String get credentialsConnectedSynced;

  /// No description provided for @credentialsConnectedSyncFailed.
  ///
  /// In en, this message translates to:
  /// **'Connected, but platform sync failed'**
  String get credentialsConnectedSyncFailed;

  /// No description provided for @credentialsPlatformsSyncedOk.
  ///
  /// In en, this message translates to:
  /// **'Platforms synced successfully!'**
  String get credentialsPlatformsSyncedOk;

  /// No description provided for @credentialsDownloadingLogos.
  ///
  /// In en, this message translates to:
  /// **'Downloading platform logos...'**
  String get credentialsDownloadingLogos;

  /// No description provided for @credentialsDownloadedLogos.
  ///
  /// In en, this message translates to:
  /// **'Downloaded {count} logos'**
  String credentialsDownloadedLogos(int count);

  /// No description provided for @credentialsFailedDownloadLogos.
  ///
  /// In en, this message translates to:
  /// **'Failed to download logos'**
  String get credentialsFailedDownloadLogos;

  /// No description provided for @credentialsApiKeySaved.
  ///
  /// In en, this message translates to:
  /// **'API key saved'**
  String get credentialsApiKeySaved;

  /// No description provided for @credentialsNoApiKey.
  ///
  /// In en, this message translates to:
  /// **'No API key'**
  String get credentialsNoApiKey;

  /// No description provided for @credentialsResetToBuiltIn.
  ///
  /// In en, this message translates to:
  /// **'Reset to built-in key'**
  String get credentialsResetToBuiltIn;

  /// No description provided for @credentialsSteamGridDbKeyValid.
  ///
  /// In en, this message translates to:
  /// **'SteamGridDB API key is valid'**
  String get credentialsSteamGridDbKeyValid;

  /// No description provided for @credentialsSteamGridDbKeyInvalid.
  ///
  /// In en, this message translates to:
  /// **'SteamGridDB API key is invalid'**
  String get credentialsSteamGridDbKeyInvalid;

  /// No description provided for @credentialsTmdbKeyValid.
  ///
  /// In en, this message translates to:
  /// **'TMDB API key is valid'**
  String get credentialsTmdbKeyValid;

  /// No description provided for @credentialsTmdbKeyInvalid.
  ///
  /// In en, this message translates to:
  /// **'TMDB API key is invalid'**
  String get credentialsTmdbKeyInvalid;

  /// No description provided for @credentialsTvdbKeyValid.
  ///
  /// In en, this message translates to:
  /// **'TheTVDB API key is valid'**
  String get credentialsTvdbKeyValid;

  /// No description provided for @credentialsTvdbKeyInvalid.
  ///
  /// In en, this message translates to:
  /// **'TheTVDB API key is invalid'**
  String get credentialsTvdbKeyInvalid;

  /// No description provided for @credentialsComicVineKeyValid.
  ///
  /// In en, this message translates to:
  /// **'ComicVine API key is valid'**
  String get credentialsComicVineKeyValid;

  /// No description provided for @credentialsComicVineKeyInvalid.
  ///
  /// In en, this message translates to:
  /// **'ComicVine API key is invalid'**
  String get credentialsComicVineKeyInvalid;

  /// No description provided for @credentialsGoogleBooksKeyValid.
  ///
  /// In en, this message translates to:
  /// **'Google Books API key is valid'**
  String get credentialsGoogleBooksKeyValid;

  /// No description provided for @credentialsGoogleBooksKeyInvalid.
  ///
  /// In en, this message translates to:
  /// **'Google Books API key is invalid'**
  String get credentialsGoogleBooksKeyInvalid;

  /// No description provided for @credentialsHardcoverKeyValid.
  ///
  /// In en, this message translates to:
  /// **'Hardcover API token is valid'**
  String get credentialsHardcoverKeyValid;

  /// No description provided for @credentialsHardcoverKeyInvalid.
  ///
  /// In en, this message translates to:
  /// **'Hardcover API token is invalid or expired'**
  String get credentialsHardcoverKeyInvalid;

  /// No description provided for @credentialsEnterSteamGridDbKeyError.
  ///
  /// In en, this message translates to:
  /// **'Please enter a SteamGridDB API key'**
  String get credentialsEnterSteamGridDbKeyError;

  /// No description provided for @credentialsEnterTmdbKeyError.
  ///
  /// In en, this message translates to:
  /// **'Please enter a TMDB API key'**
  String get credentialsEnterTmdbKeyError;

  /// No description provided for @credentialsTmdbKeySaved.
  ///
  /// In en, this message translates to:
  /// **'TMDB API key saved'**
  String get credentialsTmdbKeySaved;

  /// No description provided for @timeAgo.
  ///
  /// In en, this message translates to:
  /// **'{value} {unit} ago'**
  String timeAgo(int value, String unit);

  /// No description provided for @timeUnitDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{day} other{days}}'**
  String timeUnitDays(int count);

  /// No description provided for @timeUnitHours.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{hour} other{hours}}'**
  String timeUnitHours(int count);

  /// No description provided for @timeUnitMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{minute} other{minutes}}'**
  String timeUnitMinutes(int count);

  /// No description provided for @timeJustNow.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get timeJustNow;

  /// No description provided for @cacheTitle.
  ///
  /// In en, this message translates to:
  /// **'Cache'**
  String get cacheTitle;

  /// No description provided for @cacheImageCache.
  ///
  /// In en, this message translates to:
  /// **'Image Cache'**
  String get cacheImageCache;

  /// No description provided for @cacheOfflineMode.
  ///
  /// In en, this message translates to:
  /// **'Offline mode'**
  String get cacheOfflineMode;

  /// No description provided for @cacheOfflineModeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Save images locally for offline use'**
  String get cacheOfflineModeSubtitle;

  /// No description provided for @cacheCacheFolder.
  ///
  /// In en, this message translates to:
  /// **'Cache folder'**
  String get cacheCacheFolder;

  /// No description provided for @cacheSelectFolder.
  ///
  /// In en, this message translates to:
  /// **'Select folder'**
  String get cacheSelectFolder;

  /// No description provided for @cacheCacheSize.
  ///
  /// In en, this message translates to:
  /// **'Cache size'**
  String get cacheCacheSize;

  /// No description provided for @cacheClearCache.
  ///
  /// In en, this message translates to:
  /// **'Remove unused images'**
  String get cacheClearCache;

  /// No description provided for @cacheClearCacheTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove unused images?'**
  String get cacheClearCacheTitle;

  /// No description provided for @cacheClearCacheMessage.
  ///
  /// In en, this message translates to:
  /// **'Deletes downloaded covers for media that is no longer in any collection. Your custom covers and board images are kept.'**
  String get cacheClearCacheMessage;

  /// No description provided for @cacheFolderUpdated.
  ///
  /// In en, this message translates to:
  /// **'Cache folder updated'**
  String get cacheFolderUpdated;

  /// No description provided for @cacheOrphansRemoved.
  ///
  /// In en, this message translates to:
  /// **'Removed unused images: {count}'**
  String cacheOrphansRemoved(int count);

  /// No description provided for @cacheSelectFolderDialog.
  ///
  /// In en, this message translates to:
  /// **'Select cache folder for images'**
  String get cacheSelectFolderDialog;

  /// No description provided for @cacheCacheStats.
  ///
  /// In en, this message translates to:
  /// **'{count} files, {size}'**
  String cacheCacheStats(int count, String size);

  /// No description provided for @databaseTitle.
  ///
  /// In en, this message translates to:
  /// **'Database'**
  String get databaseTitle;

  /// No description provided for @databaseConfiguration.
  ///
  /// In en, this message translates to:
  /// **'Configuration'**
  String get databaseConfiguration;

  /// No description provided for @databaseConfigSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Export or import your API keys and settings.'**
  String get databaseConfigSubtitle;

  /// No description provided for @databaseExportConfig.
  ///
  /// In en, this message translates to:
  /// **'Export Config'**
  String get databaseExportConfig;

  /// No description provided for @databaseImportConfig.
  ///
  /// In en, this message translates to:
  /// **'Import Config'**
  String get databaseImportConfig;

  /// No description provided for @databaseDangerZone.
  ///
  /// In en, this message translates to:
  /// **'Danger Zone'**
  String get databaseDangerZone;

  /// No description provided for @databaseDangerZoneMessage.
  ///
  /// In en, this message translates to:
  /// **'Clears all collections, games, movies, TV shows and board data. Settings and API keys will be preserved.'**
  String get databaseDangerZoneMessage;

  /// No description provided for @databaseResetDatabase.
  ///
  /// In en, this message translates to:
  /// **'Reset Database'**
  String get databaseResetDatabase;

  /// No description provided for @databaseResetTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset Database?'**
  String get databaseResetTitle;

  /// No description provided for @databaseResetMessage.
  ///
  /// In en, this message translates to:
  /// **'This will permanently delete all your collections, games, movies, TV shows, episode progress, and board data.\n\nYour API keys and settings will be preserved.\n\nThis action cannot be undone.'**
  String get databaseResetMessage;

  /// No description provided for @databaseConfigExported.
  ///
  /// In en, this message translates to:
  /// **'Config exported to {path}'**
  String databaseConfigExported(String path);

  /// No description provided for @databaseConfigImported.
  ///
  /// In en, this message translates to:
  /// **'Config imported successfully'**
  String get databaseConfigImported;

  /// No description provided for @databaseReset.
  ///
  /// In en, this message translates to:
  /// **'Database has been reset'**
  String get databaseReset;

  /// No description provided for @storageLocationTitle.
  ///
  /// In en, this message translates to:
  /// **'Data Location'**
  String get storageLocationTitle;

  /// No description provided for @storageLocationSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Folder that stores the database and profiles. Avoid folders that a cloud service syncs live (OneDrive, Syncthing): the database can get corrupted mid-write. To move data between devices, use export instead.'**
  String get storageLocationSubtitle;

  /// No description provided for @storageLocationDangerWarning.
  ///
  /// In en, this message translates to:
  /// **'Warning: changing the data folder can lead to data loss. You do this at your own risk.'**
  String get storageLocationDangerWarning;

  /// No description provided for @storageLocationFolder.
  ///
  /// In en, this message translates to:
  /// **'Data folder'**
  String get storageLocationFolder;

  /// No description provided for @storageLocationFallbackWarning.
  ///
  /// In en, this message translates to:
  /// **'Selected folder is unavailable, using the default one'**
  String get storageLocationFallbackWarning;

  /// No description provided for @storageLocationChange.
  ///
  /// In en, this message translates to:
  /// **'Change Folder'**
  String get storageLocationChange;

  /// No description provided for @storageLocationReset.
  ///
  /// In en, this message translates to:
  /// **'Reset to Default'**
  String get storageLocationReset;

  /// No description provided for @storageLocationSelectDialog.
  ///
  /// In en, this message translates to:
  /// **'Select data folder'**
  String get storageLocationSelectDialog;

  /// No description provided for @storageLocationNotWritable.
  ///
  /// In en, this message translates to:
  /// **'No write access: {path}'**
  String storageLocationNotWritable(String path);

  /// No description provided for @storageLocationPermissionTitle.
  ///
  /// In en, this message translates to:
  /// **'Storage Access Needed'**
  String get storageLocationPermissionTitle;

  /// No description provided for @storageLocationPermissionMessage.
  ///
  /// In en, this message translates to:
  /// **'Android requires the \"All files access\" permission for a custom data folder. In the list that opens, find Tonkatsu Box, enable the access, then come back and pick the folder again.'**
  String get storageLocationPermissionMessage;

  /// No description provided for @storageLocationLegacyPermissionMessage.
  ///
  /// In en, this message translates to:
  /// **'A custom data folder needs the Storage permission. Enable it in the app settings, then come back and pick the folder again.'**
  String get storageLocationLegacyPermissionMessage;

  /// No description provided for @storageLocationOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open Settings'**
  String get storageLocationOpenSettings;

  /// No description provided for @storageLocationDbTooNew.
  ///
  /// In en, this message translates to:
  /// **'The database in this folder was made by a newer app version. Update the app on this device first.'**
  String get storageLocationDbTooNew;

  /// No description provided for @storageLocationDbCorrupted.
  ///
  /// In en, this message translates to:
  /// **'The database in this folder is corrupted or incomplete. If a sync tool is still copying it, try again later.'**
  String get storageLocationDbCorrupted;

  /// No description provided for @storageLocationUseExistingTitle.
  ///
  /// In en, this message translates to:
  /// **'Existing Data Found'**
  String get storageLocationUseExistingTitle;

  /// No description provided for @storageLocationUseExistingMessage.
  ///
  /// In en, this message translates to:
  /// **'The selected folder already contains a database. The app will switch to that data after restart.'**
  String get storageLocationUseExistingMessage;

  /// No description provided for @storageLocationUseExistingConfirm.
  ///
  /// In en, this message translates to:
  /// **'Use It'**
  String get storageLocationUseExistingConfirm;

  /// No description provided for @storageLocationCopyTitle.
  ///
  /// In en, this message translates to:
  /// **'Copy Current Data?'**
  String get storageLocationCopyTitle;

  /// No description provided for @storageLocationCopyMessage.
  ///
  /// In en, this message translates to:
  /// **'The selected folder is empty. Your collections will be copied there; saved images will download again as needed. Data in the old folder stays untouched.'**
  String get storageLocationCopyMessage;

  /// No description provided for @copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// No description provided for @storageLocationCopyImages.
  ///
  /// In en, this message translates to:
  /// **'Copy the image cache too'**
  String get storageLocationCopyImages;

  /// No description provided for @storageLocationCopyImagesHint.
  ///
  /// In en, this message translates to:
  /// **'Hero banners and saved covers — larger, but the new folder works offline without re-downloading'**
  String get storageLocationCopyImagesHint;

  /// No description provided for @storageLocationCopyError.
  ///
  /// In en, this message translates to:
  /// **'Failed to copy data to the selected folder'**
  String get storageLocationCopyError;

  /// No description provided for @storageLocationResetTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset Data Folder?'**
  String get storageLocationResetTitle;

  /// No description provided for @storageLocationResetMessage.
  ///
  /// In en, this message translates to:
  /// **'The app will switch back to the default data folder after restart. Data in the custom folder stays untouched.'**
  String get storageLocationResetMessage;

  /// No description provided for @storageLocationRestartTitle.
  ///
  /// In en, this message translates to:
  /// **'Restart Required'**
  String get storageLocationRestartTitle;

  /// No description provided for @storageLocationRestartMessage.
  ///
  /// In en, this message translates to:
  /// **'The new data folder will be used after restart. Restart now?'**
  String get storageLocationRestartMessage;

  /// No description provided for @storageLocationRestartNow.
  ///
  /// In en, this message translates to:
  /// **'Restart'**
  String get storageLocationRestartNow;

  /// No description provided for @storageLocationRestartLater.
  ///
  /// In en, this message translates to:
  /// **'The change will take effect after restart'**
  String get storageLocationRestartLater;

  /// No description provided for @backupRestoreTile.
  ///
  /// In en, this message translates to:
  /// **'Restore the previous database'**
  String get backupRestoreTile;

  /// No description provided for @backupNone.
  ///
  /// In en, this message translates to:
  /// **'No backup yet'**
  String get backupNone;

  /// No description provided for @backupRestoreConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore Previous Database?'**
  String get backupRestoreConfirmTitle;

  /// No description provided for @backupRestoreConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Current data will be replaced with the backup from {date}. The replaced data becomes the new backup, so restoring again undoes this.'**
  String backupRestoreConfirmMessage(String date);

  /// No description provided for @backupRestored.
  ///
  /// In en, this message translates to:
  /// **'Database restored'**
  String get backupRestored;

  /// No description provided for @backupRestoreError.
  ///
  /// In en, this message translates to:
  /// **'Failed to restore the backup'**
  String get backupRestoreError;

  /// No description provided for @backupRestartMessage.
  ///
  /// In en, this message translates to:
  /// **'The restored data will be used after restart. Restart now?'**
  String get backupRestartMessage;

  /// No description provided for @lanSyncTitle.
  ///
  /// In en, this message translates to:
  /// **'Network Sync'**
  String get lanSyncTitle;

  /// No description provided for @lanSyncOpenTile.
  ///
  /// In en, this message translates to:
  /// **'Nearby devices'**
  String get lanSyncOpenTile;

  /// No description provided for @lanSyncTileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Transfer data directly between devices on the same Wi-Fi network'**
  String get lanSyncTileSubtitle;

  /// No description provided for @lanSyncVisibleAs.
  ///
  /// In en, this message translates to:
  /// **'This device is visible as {name}'**
  String lanSyncVisibleAs(String name);

  /// No description provided for @lanSyncNoDevices.
  ///
  /// In en, this message translates to:
  /// **'No devices found. Open this screen on both devices connected to the same Wi-Fi network. Access point isolation and VPNs block discovery.'**
  String get lanSyncNoDevices;

  /// No description provided for @lanSyncPull.
  ///
  /// In en, this message translates to:
  /// **'Tap to get its data'**
  String get lanSyncPull;

  /// No description provided for @lanSyncReceiveTitle.
  ///
  /// In en, this message translates to:
  /// **'Replace Data?'**
  String get lanSyncReceiveTitle;

  /// No description provided for @lanSyncReceiveMessage.
  ///
  /// In en, this message translates to:
  /// **'Data from {device}, {date}: {collections} collections, {items} items.\n\nCurrent data will be REPLACED. A backup copy stays next to the database.'**
  String lanSyncReceiveMessage(
    String device,
    String date,
    int collections,
    int items,
  );

  /// No description provided for @lanSyncReplace.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get lanSyncReplace;

  /// No description provided for @lanSyncWaiting.
  ///
  /// In en, this message translates to:
  /// **'Confirm the request on {name}...'**
  String lanSyncWaiting(String name);

  /// No description provided for @lanSyncIncomingTitle.
  ///
  /// In en, this message translates to:
  /// **'Data Request'**
  String get lanSyncIncomingTitle;

  /// No description provided for @lanSyncIncomingMessage.
  ///
  /// In en, this message translates to:
  /// **'{name} wants to get a copy of your data. Allow?'**
  String lanSyncIncomingMessage(String name);

  /// No description provided for @lanSyncAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get lanSyncAllow;

  /// No description provided for @lanSyncDenied.
  ///
  /// In en, this message translates to:
  /// **'The other device declined the request'**
  String get lanSyncDenied;

  /// No description provided for @lanSyncManifestError.
  ///
  /// In en, this message translates to:
  /// **'The device did not respond'**
  String get lanSyncManifestError;

  /// No description provided for @lanSyncStartError.
  ///
  /// In en, this message translates to:
  /// **'Could not start network sharing. Check the network connection and reopen this screen.'**
  String get lanSyncStartError;

  /// No description provided for @lanSyncReceiveError.
  ///
  /// In en, this message translates to:
  /// **'Failed to get the data'**
  String get lanSyncReceiveError;

  /// No description provided for @lanSyncTooNew.
  ///
  /// In en, this message translates to:
  /// **'The data on that device was made by a newer app version. Update the app on this device first.'**
  String get lanSyncTooNew;

  /// No description provided for @lanSyncCorrupted.
  ///
  /// In en, this message translates to:
  /// **'The transfer came through damaged. Try again.'**
  String get lanSyncCorrupted;

  /// No description provided for @lanSyncReceived.
  ///
  /// In en, this message translates to:
  /// **'Data received'**
  String get lanSyncReceived;

  /// No description provided for @lanSyncReceivingImages.
  ///
  /// In en, this message translates to:
  /// **'Transferring images...'**
  String get lanSyncReceivingImages;

  /// No description provided for @lanSyncReceivingSettings.
  ///
  /// In en, this message translates to:
  /// **'Transferring settings...'**
  String get lanSyncReceivingSettings;

  /// No description provided for @lanSyncImportConfig.
  ///
  /// In en, this message translates to:
  /// **'Also transfer settings'**
  String get lanSyncImportConfig;

  /// No description provided for @lanSyncImportConfigSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Includes API keys. All or nothing.'**
  String get lanSyncImportConfigSubtitle;

  /// No description provided for @lanSyncImagesWarning.
  ///
  /// In en, this message translates to:
  /// **'Database received, but the images could not be transferred'**
  String get lanSyncImagesWarning;

  /// No description provided for @lanSyncRestartMessage.
  ///
  /// In en, this message translates to:
  /// **'The received data will be used after restart. Restart now?'**
  String get lanSyncRestartMessage;

  /// No description provided for @lanSyncFirewallNote.
  ///
  /// In en, this message translates to:
  /// **'Windows may ask for firewall permission on first start - allow access on private networks.'**
  String get lanSyncFirewallNote;

  /// No description provided for @folderPickerNewFolder.
  ///
  /// In en, this message translates to:
  /// **'New folder'**
  String get folderPickerNewFolder;

  /// No description provided for @folderPickerVolumeList.
  ///
  /// In en, this message translates to:
  /// **'Storage devices'**
  String get folderPickerVolumeList;

  /// No description provided for @folderPickerInternalStorage.
  ///
  /// In en, this message translates to:
  /// **'Internal storage'**
  String get folderPickerInternalStorage;

  /// No description provided for @folderPickerSelect.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get folderPickerSelect;

  /// No description provided for @folderPickerFolderName.
  ///
  /// In en, this message translates to:
  /// **'Folder name'**
  String get folderPickerFolderName;

  /// No description provided for @folderPickerInvalidName.
  ///
  /// In en, this message translates to:
  /// **'Invalid folder name'**
  String get folderPickerInvalidName;

  /// No description provided for @folderPickerEmpty.
  ///
  /// In en, this message translates to:
  /// **'No subfolders'**
  String get folderPickerEmpty;

  /// No description provided for @folderPickerReadError.
  ///
  /// In en, this message translates to:
  /// **'Cannot read this folder'**
  String get folderPickerReadError;

  /// No description provided for @folderPickerCreateError.
  ///
  /// In en, this message translates to:
  /// **'Could not create folder'**
  String get folderPickerCreateError;

  /// No description provided for @traktTitle.
  ///
  /// In en, this message translates to:
  /// **'Trakt Import'**
  String get traktTitle;

  /// No description provided for @traktImportFrom.
  ///
  /// In en, this message translates to:
  /// **'Import from Trakt.tv'**
  String get traktImportFrom;

  /// No description provided for @traktImportDescription.
  ///
  /// In en, this message translates to:
  /// **'Download your data from trakt.tv/users/YOU/data and select the ZIP file below.'**
  String get traktImportDescription;

  /// No description provided for @traktZipFile.
  ///
  /// In en, this message translates to:
  /// **'ZIP File'**
  String get traktZipFile;

  /// No description provided for @traktSelectZipFile.
  ///
  /// In en, this message translates to:
  /// **'Select ZIP File'**
  String get traktSelectZipFile;

  /// No description provided for @traktSelectZipExport.
  ///
  /// In en, this message translates to:
  /// **'Select Trakt ZIP Export'**
  String get traktSelectZipExport;

  /// No description provided for @preview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get preview;

  /// No description provided for @traktUser.
  ///
  /// In en, this message translates to:
  /// **'Trakt user: {username}'**
  String traktUser(String username);

  /// No description provided for @traktWatchedMovies.
  ///
  /// In en, this message translates to:
  /// **'Watched movies'**
  String get traktWatchedMovies;

  /// No description provided for @traktWatchedShows.
  ///
  /// In en, this message translates to:
  /// **'Watched shows'**
  String get traktWatchedShows;

  /// No description provided for @traktRatedMovies.
  ///
  /// In en, this message translates to:
  /// **'Rated movies'**
  String get traktRatedMovies;

  /// No description provided for @traktRatedShows.
  ///
  /// In en, this message translates to:
  /// **'Rated shows'**
  String get traktRatedShows;

  /// No description provided for @traktWatchlist.
  ///
  /// In en, this message translates to:
  /// **'Watchlist'**
  String get traktWatchlist;

  /// No description provided for @importOptions.
  ///
  /// In en, this message translates to:
  /// **'Options'**
  String get importOptions;

  /// No description provided for @traktImportWatched.
  ///
  /// In en, this message translates to:
  /// **'Import watched items'**
  String get traktImportWatched;

  /// No description provided for @traktImportWatchedDesc.
  ///
  /// In en, this message translates to:
  /// **'Movies and TV shows as completed'**
  String get traktImportWatchedDesc;

  /// No description provided for @traktImportRatings.
  ///
  /// In en, this message translates to:
  /// **'Import ratings'**
  String get traktImportRatings;

  /// No description provided for @traktImportRatingsDesc.
  ///
  /// In en, this message translates to:
  /// **'Apply user ratings (1-10)'**
  String get traktImportRatingsDesc;

  /// No description provided for @traktImportWatchlist.
  ///
  /// In en, this message translates to:
  /// **'Import watchlist'**
  String get traktImportWatchlist;

  /// No description provided for @traktImportWatchlistDesc.
  ///
  /// In en, this message translates to:
  /// **'Add as planned or to wishlist'**
  String get traktImportWatchlistDesc;

  /// No description provided for @importTargetCollection.
  ///
  /// In en, this message translates to:
  /// **'Target collection'**
  String get importTargetCollection;

  /// No description provided for @importUseExistingCollection.
  ///
  /// In en, this message translates to:
  /// **'Use existing collection'**
  String get importUseExistingCollection;

  /// No description provided for @importStart.
  ///
  /// In en, this message translates to:
  /// **'Start Import'**
  String get importStart;

  /// No description provided for @traktRequiresOwnTmdbKey.
  ///
  /// In en, this message translates to:
  /// **'Trakt import requires your own TMDB API key. Add it in Settings → Credentials.'**
  String get traktRequiresOwnTmdbKey;

  /// No description provided for @traktInvalidExport.
  ///
  /// In en, this message translates to:
  /// **'Invalid Trakt export'**
  String get traktInvalidExport;

  /// No description provided for @kinoriumImportFrom.
  ///
  /// In en, this message translates to:
  /// **'Import from Kinorium'**
  String get kinoriumImportFrom;

  /// No description provided for @kinoriumImportDescription.
  ///
  /// In en, this message translates to:
  /// **'Export your list from Kinorium (it arrives by email as a CSV) and select the file below.'**
  String get kinoriumImportDescription;

  /// No description provided for @kinoriumSelectCsvFile.
  ///
  /// In en, this message translates to:
  /// **'Select CSV File'**
  String get kinoriumSelectCsvFile;

  /// No description provided for @kinoriumSelectCsvExport.
  ///
  /// In en, this message translates to:
  /// **'Select Kinorium CSV Export'**
  String get kinoriumSelectCsvExport;

  /// No description provided for @kinoriumIsWatchlist.
  ///
  /// In en, this message translates to:
  /// **'This is a \"Watchlist\" file'**
  String get kinoriumIsWatchlist;

  /// No description provided for @kinoriumIsWatchlistDesc.
  ///
  /// In en, this message translates to:
  /// **'Import every title as planned instead of watched'**
  String get kinoriumIsWatchlistDesc;

  /// No description provided for @kinoriumImportNotes.
  ///
  /// In en, this message translates to:
  /// **'Import cast & crew'**
  String get kinoriumImportNotes;

  /// No description provided for @kinoriumImportNotesDesc.
  ///
  /// In en, this message translates to:
  /// **'Add directors and actors to the item note'**
  String get kinoriumImportNotesDesc;

  /// No description provided for @kinoriumImporting.
  ///
  /// In en, this message translates to:
  /// **'Importing from Kinorium...'**
  String get kinoriumImporting;

  /// No description provided for @kinoriumRecommendOwnTmdbKey.
  ///
  /// In en, this message translates to:
  /// **'Tip: a personal TMDB API key is recommended for large imports (Settings → API Keys), but it\'s optional — the built-in key works too.'**
  String get kinoriumRecommendOwnTmdbKey;

  /// No description provided for @kinoriumReasonNotFound.
  ///
  /// In en, this message translates to:
  /// **'Not found on TMDB'**
  String get kinoriumReasonNotFound;

  /// No description provided for @kinoriumReasonApiError.
  ///
  /// In en, this message translates to:
  /// **'TMDB error or rate limit — try again later'**
  String get kinoriumReasonApiError;

  /// No description provided for @kinoriumReasonUnsupportedType.
  ///
  /// In en, this message translates to:
  /// **'Unsupported type: {type}'**
  String kinoriumReasonUnsupportedType(String type);

  /// No description provided for @kinoriumReasonDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Duplicate of \"{title}\"'**
  String kinoriumReasonDuplicate(String title);

  /// No description provided for @traktImportedItems.
  ///
  /// In en, this message translates to:
  /// **'Imported {count} items'**
  String traktImportedItems(int count);

  /// No description provided for @traktImporting.
  ///
  /// In en, this message translates to:
  /// **'Importing from Trakt'**
  String get traktImporting;

  /// No description provided for @creditsTitle.
  ///
  /// In en, this message translates to:
  /// **'Credits'**
  String get creditsTitle;

  /// No description provided for @creditsDataProviders.
  ///
  /// In en, this message translates to:
  /// **'Data Providers'**
  String get creditsDataProviders;

  /// No description provided for @creditsTmdbAttribution.
  ///
  /// In en, this message translates to:
  /// **'This product uses the TMDB API but is not endorsed or certified by TMDB.'**
  String get creditsTmdbAttribution;

  /// No description provided for @creditsTvdbAttribution.
  ///
  /// In en, this message translates to:
  /// **'Metadata provided by TheTVDB. Please consider adding missing information or subscribing.'**
  String get creditsTvdbAttribution;

  /// No description provided for @creditsTvMazeAttribution.
  ///
  /// In en, this message translates to:
  /// **'TV series data provided by TVmaze.'**
  String get creditsTvMazeAttribution;

  /// No description provided for @creditsIgdbAttribution.
  ///
  /// In en, this message translates to:
  /// **'Game data provided by IGDB.'**
  String get creditsIgdbAttribution;

  /// No description provided for @creditsSteamGridDbAttribution.
  ///
  /// In en, this message translates to:
  /// **'Artwork provided by SteamGridDB.'**
  String get creditsSteamGridDbAttribution;

  /// No description provided for @creditsVndbAttribution.
  ///
  /// In en, this message translates to:
  /// **'Visual novel data provided by VNDB.'**
  String get creditsVndbAttribution;

  /// No description provided for @creditsAniListAttribution.
  ///
  /// In en, this message translates to:
  /// **'Manga data provided by AniList.'**
  String get creditsAniListAttribution;

  /// No description provided for @creditsMangaBakaAttribution.
  ///
  /// In en, this message translates to:
  /// **'Manga data provided by MangaBaka.'**
  String get creditsMangaBakaAttribution;

  /// No description provided for @creditsMangaDexAttribution.
  ///
  /// In en, this message translates to:
  /// **'Manga data provided by MangaDex.'**
  String get creditsMangaDexAttribution;

  /// No description provided for @creditsKitsuAttribution.
  ///
  /// In en, this message translates to:
  /// **'Manga data provided by Kitsu.'**
  String get creditsKitsuAttribution;

  /// No description provided for @creditsOpenLibraryAttribution.
  ///
  /// In en, this message translates to:
  /// **'Book data from Open Library (CC0 / ODbL).'**
  String get creditsOpenLibraryAttribution;

  /// No description provided for @creditsFantlabAttribution.
  ///
  /// In en, this message translates to:
  /// **'Book data from Fantlab.'**
  String get creditsFantlabAttribution;

  /// No description provided for @creditsComicVineAttribution.
  ///
  /// In en, this message translates to:
  /// **'Comic data from ComicVine (non-commercial use).'**
  String get creditsComicVineAttribution;

  /// No description provided for @creditsMusicBrainzAttribution.
  ///
  /// In en, this message translates to:
  /// **'Music data from MusicBrainz, covers from the Cover Art Archive, listen counts from ListenBrainz.'**
  String get creditsMusicBrainzAttribution;

  /// No description provided for @creditsGoogleBooksAttribution.
  ///
  /// In en, this message translates to:
  /// **'Book data from Google Books.'**
  String get creditsGoogleBooksAttribution;

  /// No description provided for @creditsHardcoverAttribution.
  ///
  /// In en, this message translates to:
  /// **'Book data from Hardcover.'**
  String get creditsHardcoverAttribution;

  /// No description provided for @creditsOpenSource.
  ///
  /// In en, this message translates to:
  /// **'Open Source'**
  String get creditsOpenSource;

  /// No description provided for @creditsOpenSourceDesc.
  ///
  /// In en, this message translates to:
  /// **'Tonkatsu Box is free and open source software, released under the MIT License.'**
  String get creditsOpenSourceDesc;

  /// No description provided for @creditsViewLicenses.
  ///
  /// In en, this message translates to:
  /// **'View Open Source Licenses'**
  String get creditsViewLicenses;

  /// No description provided for @creditsDiscord.
  ///
  /// In en, this message translates to:
  /// **'Join Discord'**
  String get creditsDiscord;

  /// No description provided for @collectionsImportCollection.
  ///
  /// In en, this message translates to:
  /// **'Import Collection'**
  String get collectionsImportCollection;

  /// No description provided for @collectionsNoCollectionsYet.
  ///
  /// In en, this message translates to:
  /// **'No Collections Yet'**
  String get collectionsNoCollectionsYet;

  /// No description provided for @collectionsNoCollectionsHint.
  ///
  /// In en, this message translates to:
  /// **'Tap + to create your first collection and start\norganizing your media library.'**
  String get collectionsNoCollectionsHint;

  /// No description provided for @collectionsFailedToLoad.
  ///
  /// In en, this message translates to:
  /// **'Failed to load collections'**
  String get collectionsFailedToLoad;

  /// No description provided for @collectionsCount.
  ///
  /// In en, this message translates to:
  /// **'Collections ({count})'**
  String collectionsCount(int count);

  /// No description provided for @collectionsUncategorized.
  ///
  /// In en, this message translates to:
  /// **'Uncategorized'**
  String get collectionsUncategorized;

  /// No description provided for @collectionsUncategorizedItems.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item} other{{count} items}}'**
  String collectionsUncategorizedItems(int count);

  /// No description provided for @editCollection.
  ///
  /// In en, this message translates to:
  /// **'Edit collection'**
  String get editCollection;

  /// No description provided for @collectionsRenamed.
  ///
  /// In en, this message translates to:
  /// **'Collection updated'**
  String get collectionsRenamed;

  /// No description provided for @collectionsFailedToRename.
  ///
  /// In en, this message translates to:
  /// **'Failed to save: {error}'**
  String collectionsFailedToRename(String error);

  /// No description provided for @collectionsDeleted.
  ///
  /// In en, this message translates to:
  /// **'Collection deleted'**
  String get collectionsDeleted;

  /// No description provided for @collectionsFailedToDelete.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete: {error}'**
  String collectionsFailedToDelete(String error);

  /// No description provided for @collectionsFailedToCreate.
  ///
  /// In en, this message translates to:
  /// **'Failed to create collection: {error}'**
  String collectionsFailedToCreate(String error);

  /// No description provided for @collectionsImported.
  ///
  /// In en, this message translates to:
  /// **'Imported \"{name}\" with {count} items'**
  String collectionsImported(String name, int count);

  /// No description provided for @collectionsImporting.
  ///
  /// In en, this message translates to:
  /// **'Importing Collection'**
  String get collectionsImporting;

  /// No description provided for @importTargetTitle.
  ///
  /// In en, this message translates to:
  /// **'Import into...'**
  String get importTargetTitle;

  /// No description provided for @importCreateNew.
  ///
  /// In en, this message translates to:
  /// **'Create new collection'**
  String get importCreateNew;

  /// No description provided for @importUseExisting.
  ///
  /// In en, this message translates to:
  /// **'Add to existing collection'**
  String get importUseExisting;

  /// No description provided for @importNoCollections.
  ///
  /// In en, this message translates to:
  /// **'No collections available'**
  String get importNoCollections;

  /// No description provided for @importSelectCollection.
  ///
  /// In en, this message translates to:
  /// **'Select collection'**
  String get importSelectCollection;

  /// No description provided for @importErrorLoadingCollections.
  ///
  /// In en, this message translates to:
  /// **'Error loading collections'**
  String get importErrorLoadingCollections;

  /// No description provided for @importStartButton.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get importStartButton;

  /// No description provided for @importUsername.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get importUsername;

  /// No description provided for @importUsernameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. yourname'**
  String get importUsernameHint;

  /// No description provided for @importMode.
  ///
  /// In en, this message translates to:
  /// **'Mode'**
  String get importMode;

  /// No description provided for @importModeNewOnly.
  ///
  /// In en, this message translates to:
  /// **'Add new only'**
  String get importModeNewOnly;

  /// No description provided for @importModeNewOnlySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Skip items already in the collection'**
  String get importModeNewOnlySubtitle;

  /// No description provided for @importModeOverwrite.
  ///
  /// In en, this message translates to:
  /// **'Overwrite existing'**
  String get importModeOverwrite;

  /// No description provided for @importModeOverwriteSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Update progress, status and dates from the source'**
  String get importModeOverwriteSubtitle;

  /// No description provided for @importNewCollectionName.
  ///
  /// In en, this message translates to:
  /// **'Collection name'**
  String get importNewCollectionName;

  /// No description provided for @importNewCollectionDefault.
  ///
  /// In en, this message translates to:
  /// **'{source} Import — {username}'**
  String importNewCollectionDefault(String source, String username);

  /// No description provided for @importFetchingBooks.
  ///
  /// In en, this message translates to:
  /// **'Fetching book library...'**
  String get importFetchingBooks;

  /// No description provided for @importAddingItems.
  ///
  /// In en, this message translates to:
  /// **'Importing entries'**
  String get importAddingItems;

  /// No description provided for @importProcessingItem.
  ///
  /// In en, this message translates to:
  /// **'Processing: {title}'**
  String importProcessingItem(String title);

  /// No description provided for @importImportedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} imported'**
  String importImportedCount(int count);

  /// No description provided for @importUpdatedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} updated'**
  String importUpdatedCount(int count);

  /// No description provided for @importUserNotFound.
  ///
  /// In en, this message translates to:
  /// **'User \"{username}\" was not found'**
  String importUserNotFound(String username);

  /// No description provided for @importFailed.
  ///
  /// In en, this message translates to:
  /// **'Import failed: {error}'**
  String importFailed(String error);

  /// No description provided for @collectionNotFound.
  ///
  /// In en, this message translates to:
  /// **'Collection not found'**
  String get collectionNotFound;

  /// No description provided for @collectionAddItems.
  ///
  /// In en, this message translates to:
  /// **'Add Items'**
  String get collectionAddItems;

  /// No description provided for @collectionSwitchToList.
  ///
  /// In en, this message translates to:
  /// **'Switch to List'**
  String get collectionSwitchToList;

  /// No description provided for @collectionSwitchToBoard.
  ///
  /// In en, this message translates to:
  /// **'Switch to Board'**
  String get collectionSwitchToBoard;

  /// No description provided for @collectionUnlockBoard.
  ///
  /// In en, this message translates to:
  /// **'Unlock board'**
  String get collectionUnlockBoard;

  /// No description provided for @collectionLockBoard.
  ///
  /// In en, this message translates to:
  /// **'Lock board'**
  String get collectionLockBoard;

  /// No description provided for @collectionExport.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get collectionExport;

  /// No description provided for @collectionNoItemsYet.
  ///
  /// In en, this message translates to:
  /// **'No Items Yet'**
  String get collectionNoItemsYet;

  /// No description provided for @collectionEmpty.
  ///
  /// In en, this message translates to:
  /// **'Empty Collection'**
  String get collectionEmpty;

  /// No description provided for @collectionEmptyAddHint.
  ///
  /// In en, this message translates to:
  /// **'Add items to start building your collection.'**
  String get collectionEmptyAddHint;

  /// No description provided for @collectionEmptyReadonly.
  ///
  /// In en, this message translates to:
  /// **'This collection is empty.'**
  String get collectionEmptyReadonly;

  /// No description provided for @collectionDeleteEmptyPrompt.
  ///
  /// In en, this message translates to:
  /// **'This collection is now empty. Delete it?'**
  String get collectionDeleteEmptyPrompt;

  /// No description provided for @collectionRemoveItemTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove Item?'**
  String get collectionRemoveItemTitle;

  /// No description provided for @collectionRemoveItemMessage.
  ///
  /// In en, this message translates to:
  /// **'Remove {name} from this collection?'**
  String collectionRemoveItemMessage(String name);

  /// No description provided for @collectionMoveToCollection.
  ///
  /// In en, this message translates to:
  /// **'Move to Collection'**
  String get collectionMoveToCollection;

  /// No description provided for @collectionExportFormat.
  ///
  /// In en, this message translates to:
  /// **'Export Format'**
  String get collectionExportFormat;

  /// No description provided for @collectionChooseExportFormat.
  ///
  /// In en, this message translates to:
  /// **'Choose export format:'**
  String get collectionChooseExportFormat;

  /// No description provided for @collectionExportLight.
  ///
  /// In en, this message translates to:
  /// **'Light (.xcoll)'**
  String get collectionExportLight;

  /// No description provided for @collectionExportLightDesc.
  ///
  /// In en, this message translates to:
  /// **'Items only, smaller file'**
  String get collectionExportLightDesc;

  /// No description provided for @collectionExportFull.
  ///
  /// In en, this message translates to:
  /// **'Full (.xcollx)'**
  String get collectionExportFull;

  /// No description provided for @collectionExportFullDesc.
  ///
  /// In en, this message translates to:
  /// **'With images & canvas — works offline'**
  String get collectionExportFullDesc;

  /// No description provided for @collectionExportIncludeUserData.
  ///
  /// In en, this message translates to:
  /// **'Include personal data'**
  String get collectionExportIncludeUserData;

  /// No description provided for @collectionExportIncludeUserDataDesc.
  ///
  /// In en, this message translates to:
  /// **'Status, dates, notes, episode progress'**
  String get collectionExportIncludeUserDataDesc;

  /// No description provided for @customItemCreate.
  ///
  /// In en, this message translates to:
  /// **'Create Custom Item'**
  String get customItemCreate;

  /// No description provided for @title.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get title;

  /// No description provided for @customItemTitleHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. My Homebrew Game'**
  String get customItemTitleHint;

  /// No description provided for @customItemAltTitle.
  ///
  /// In en, this message translates to:
  /// **'Alternative title'**
  String get customItemAltTitle;

  /// No description provided for @customItemAltTitleHint.
  ///
  /// In en, this message translates to:
  /// **'Original language name'**
  String get customItemAltTitleHint;

  /// No description provided for @customItemCoverUrl.
  ///
  /// In en, this message translates to:
  /// **'Cover image URL'**
  String get customItemCoverUrl;

  /// No description provided for @year.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get year;

  /// No description provided for @genres.
  ///
  /// In en, this message translates to:
  /// **'Genres'**
  String get genres;

  /// No description provided for @customItemGenresHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. RPG, Action, Puzzle'**
  String get customItemGenresHint;

  /// No description provided for @customItemAuthorsHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Hideo Kojima, Yoji Shinkawa'**
  String get customItemAuthorsHint;

  /// No description provided for @customItemStudiosHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Madhouse, MAPPA'**
  String get customItemStudiosHint;

  /// No description provided for @creatorDirector.
  ///
  /// In en, this message translates to:
  /// **'Director'**
  String get creatorDirector;

  /// No description provided for @creatorCreator.
  ///
  /// In en, this message translates to:
  /// **'Creator'**
  String get creatorCreator;

  /// No description provided for @creatorDeveloper.
  ///
  /// In en, this message translates to:
  /// **'Developer'**
  String get creatorDeveloper;

  /// No description provided for @creatorPublisher.
  ///
  /// In en, this message translates to:
  /// **'Publisher'**
  String get creatorPublisher;

  /// No description provided for @creatorStudio.
  ///
  /// In en, this message translates to:
  /// **'Studio'**
  String get creatorStudio;

  /// No description provided for @creatorAuthor.
  ///
  /// In en, this message translates to:
  /// **'Author'**
  String get creatorAuthor;

  /// No description provided for @platform.
  ///
  /// In en, this message translates to:
  /// **'Platform'**
  String get platform;

  /// No description provided for @customItemPlatformHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. PC, SNES, Custom'**
  String get customItemPlatformHint;

  /// No description provided for @format.
  ///
  /// In en, this message translates to:
  /// **'Format'**
  String get format;

  /// No description provided for @progress.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get progress;

  /// No description provided for @customMarkCompleted.
  ///
  /// In en, this message translates to:
  /// **'Mark as completed'**
  String get customMarkCompleted;

  /// No description provided for @customUnitParts.
  ///
  /// In en, this message translates to:
  /// **'Parts'**
  String get customUnitParts;

  /// No description provided for @customUnitEpisodes.
  ///
  /// In en, this message translates to:
  /// **'Episodes'**
  String get customUnitEpisodes;

  /// No description provided for @customUnitChapters.
  ///
  /// In en, this message translates to:
  /// **'Chapters'**
  String get customUnitChapters;

  /// No description provided for @customUnitPages.
  ///
  /// In en, this message translates to:
  /// **'Pages'**
  String get customUnitPages;

  /// No description provided for @customUnitVolumes.
  ///
  /// In en, this message translates to:
  /// **'Volumes'**
  String get customUnitVolumes;

  /// No description provided for @customUnitSeasons.
  ///
  /// In en, this message translates to:
  /// **'Seasons'**
  String get customUnitSeasons;

  /// No description provided for @description.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get description;

  /// No description provided for @customItemDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'Brief description or notes'**
  String get customItemDescriptionHint;

  /// No description provided for @customItemMyNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Your note about this item'**
  String get customItemMyNoteHint;

  /// No description provided for @customItemTagsHint.
  ///
  /// In en, this message translates to:
  /// **'Comma-separated, e.g. Backlog, Favorites'**
  String get customItemTagsHint;

  /// No description provided for @customItemOptionalFields.
  ///
  /// In en, this message translates to:
  /// **'More fields'**
  String get customItemOptionalFields;

  /// No description provided for @customItemEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit Custom Item'**
  String get customItemEdit;

  /// No description provided for @customItemFillFromFile.
  ///
  /// In en, this message translates to:
  /// **'Fill from file'**
  String get customItemFillFromFile;

  /// No description provided for @customItemFileMultipleRows.
  ///
  /// In en, this message translates to:
  /// **'{count} entries in the file — the first one was used'**
  String customItemFileMultipleRows(int count);

  /// No description provided for @customItemFileNoValidRows.
  ///
  /// In en, this message translates to:
  /// **'No valid entries in this file'**
  String get customItemFileNoValidRows;

  /// No description provided for @customItemAddCover.
  ///
  /// In en, this message translates to:
  /// **'Add cover'**
  String get customItemAddCover;

  /// No description provided for @customItemCoverSource.
  ///
  /// In en, this message translates to:
  /// **'Cover source'**
  String get customItemCoverSource;

  /// No description provided for @customItemCoverRatio.
  ///
  /// In en, this message translates to:
  /// **'Recommended aspect ratio: 2:3 (e.g. 600×900)'**
  String get customItemCoverRatio;

  /// No description provided for @customItemCoverFromFile.
  ///
  /// In en, this message translates to:
  /// **'From file'**
  String get customItemCoverFromFile;

  /// No description provided for @customItemSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search or type custom...'**
  String get customItemSearchHint;

  /// No description provided for @customItemUseCustom.
  ///
  /// In en, this message translates to:
  /// **'Use custom value'**
  String get customItemUseCustom;

  /// No description provided for @customItemExternalUrl.
  ///
  /// In en, this message translates to:
  /// **'External URL'**
  String get customItemExternalUrl;

  /// No description provided for @customItemErrorEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Title is required'**
  String get customItemErrorEmptyTitle;

  /// No description provided for @customItemDuplicateTitle.
  ///
  /// In en, this message translates to:
  /// **'A card with this title already exists'**
  String get customItemDuplicateTitle;

  /// No description provided for @customItemCreated.
  ///
  /// In en, this message translates to:
  /// **'Custom item created'**
  String get customItemCreated;

  /// No description provided for @customItemUpdated.
  ///
  /// In en, this message translates to:
  /// **'Custom item updated'**
  String get customItemUpdated;

  /// No description provided for @tagLabel.
  ///
  /// In en, this message translates to:
  /// **'Tag'**
  String get tagLabel;

  /// No description provided for @tagsLabel.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get tagsLabel;

  /// No description provided for @tagCreate.
  ///
  /// In en, this message translates to:
  /// **'New tag'**
  String get tagCreate;

  /// No description provided for @tagCreateHint.
  ///
  /// In en, this message translates to:
  /// **'Tag name'**
  String get tagCreateHint;

  /// No description provided for @tagCreateNamed.
  ///
  /// In en, this message translates to:
  /// **'Create \"{name}\"'**
  String tagCreateNamed(String name);

  /// No description provided for @tagRename.
  ///
  /// In en, this message translates to:
  /// **'Rename tag'**
  String get tagRename;

  /// No description provided for @tagDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete tag'**
  String get tagDelete;

  /// No description provided for @tagDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete tag \"{name}\"? Items will be untagged.'**
  String tagDeleteConfirm(String name);

  /// No description provided for @tagManage.
  ///
  /// In en, this message translates to:
  /// **'Manage tags'**
  String get tagManage;

  /// No description provided for @tagSortTooltip.
  ///
  /// In en, this message translates to:
  /// **'Sort order'**
  String get tagSortTooltip;

  /// No description provided for @tagSortManual.
  ///
  /// In en, this message translates to:
  /// **'Manual'**
  String get tagSortManual;

  /// No description provided for @tagSortAlphaAsc.
  ///
  /// In en, this message translates to:
  /// **'Alphabetical (A–Z)'**
  String get tagSortAlphaAsc;

  /// No description provided for @tagSortAlphaDesc.
  ///
  /// In en, this message translates to:
  /// **'Alphabetical (Z–A)'**
  String get tagSortAlphaDesc;

  /// No description provided for @tagAssign.
  ///
  /// In en, this message translates to:
  /// **'Assign tags'**
  String get tagAssign;

  /// No description provided for @tagNone.
  ///
  /// In en, this message translates to:
  /// **'No tags'**
  String get tagNone;

  /// No description provided for @tagTextColor.
  ///
  /// In en, this message translates to:
  /// **'Text color'**
  String get tagTextColor;

  /// No description provided for @tagFolderNew.
  ///
  /// In en, this message translates to:
  /// **'New folder'**
  String get tagFolderNew;

  /// No description provided for @tagFolderRename.
  ///
  /// In en, this message translates to:
  /// **'Rename folder'**
  String get tagFolderRename;

  /// No description provided for @tagFolderDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete folder'**
  String get tagFolderDelete;

  /// No description provided for @tagFolderDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete folder \"{name}\"? Its tags stay, outside any folder.'**
  String tagFolderDeleteConfirm(String name);

  /// No description provided for @tagFolderMove.
  ///
  /// In en, this message translates to:
  /// **'Move to folder'**
  String get tagFolderMove;

  /// No description provided for @tagFolderNone.
  ///
  /// In en, this message translates to:
  /// **'No folder'**
  String get tagFolderNone;

  /// No description provided for @tagCreated.
  ///
  /// In en, this message translates to:
  /// **'Tag created'**
  String get tagCreated;

  /// No description provided for @tagRenamed.
  ///
  /// In en, this message translates to:
  /// **'Tag renamed'**
  String get tagRenamed;

  /// No description provided for @tagDeleted.
  ///
  /// In en, this message translates to:
  /// **'Tag deleted'**
  String get tagDeleted;

  /// No description provided for @tagUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to update tag'**
  String get tagUpdateFailed;

  /// No description provided for @refreshItemFromApi.
  ///
  /// In en, this message translates to:
  /// **'Refresh from source'**
  String get refreshItemFromApi;

  /// No description provided for @refreshItemSuccess.
  ///
  /// In en, this message translates to:
  /// **'Item updated from source'**
  String get refreshItemSuccess;

  /// No description provided for @refreshItemNotFound.
  ///
  /// In en, this message translates to:
  /// **'Source no longer has this item'**
  String get refreshItemNotFound;

  /// No description provided for @refreshItemUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Custom items have no external source'**
  String get refreshItemUnsupported;

  /// No description provided for @refreshItemFailed.
  ///
  /// In en, this message translates to:
  /// **'Refresh failed: {error}'**
  String refreshItemFailed(String error);

  /// No description provided for @renameDialogHint.
  ///
  /// In en, this message translates to:
  /// **'Display name'**
  String get renameDialogHint;

  /// No description provided for @renameOriginalLabel.
  ///
  /// In en, this message translates to:
  /// **'Original: {name}'**
  String renameOriginalLabel(String name);

  /// No description provided for @renameResetToOriginal.
  ///
  /// In en, this message translates to:
  /// **'Reset to original'**
  String get renameResetToOriginal;

  /// No description provided for @renameSaved.
  ///
  /// In en, this message translates to:
  /// **'Renamed'**
  String get renameSaved;

  /// No description provided for @tierListExportFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to export image'**
  String get tierListExportFailed;

  /// No description provided for @browseCollectionsDownloadFailedGeneric.
  ///
  /// In en, this message translates to:
  /// **'Failed to download collection'**
  String get browseCollectionsDownloadFailedGeneric;

  /// No description provided for @tagFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All tags'**
  String get tagFilterAll;

  /// No description provided for @tagSidebarGroup.
  ///
  /// In en, this message translates to:
  /// **'Group'**
  String get tagSidebarGroup;

  /// No description provided for @colorPickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get colorPickerTitle;

  /// No description provided for @colorPickerNoColor.
  ///
  /// In en, this message translates to:
  /// **'No color'**
  String get colorPickerNoColor;

  /// No description provided for @raLinkButton.
  ///
  /// In en, this message translates to:
  /// **'Link RetroAchievements'**
  String get raLinkButton;

  /// No description provided for @raLinkTitle.
  ///
  /// In en, this message translates to:
  /// **'Find game on RetroAchievements'**
  String get raLinkTitle;

  /// No description provided for @raLinkSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by name...'**
  String get raLinkSearchHint;

  /// No description provided for @raLinkLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading games for {platform}...'**
  String raLinkLoading(String platform);

  /// No description provided for @raLinkNotFound.
  ///
  /// In en, this message translates to:
  /// **'No matches found'**
  String get raLinkNotFound;

  /// No description provided for @raLinkSuccess.
  ///
  /// In en, this message translates to:
  /// **'Game linked to RetroAchievements'**
  String get raLinkSuccess;

  /// No description provided for @raLinkAchievements.
  ///
  /// In en, this message translates to:
  /// **'{count} achievements'**
  String raLinkAchievements(int count);

  /// No description provided for @raUnlinkButton.
  ///
  /// In en, this message translates to:
  /// **'Unlink'**
  String get raUnlinkButton;

  /// No description provided for @raUnlinkTitle.
  ///
  /// In en, this message translates to:
  /// **'Unlink RetroAchievements'**
  String get raUnlinkTitle;

  /// No description provided for @raUnlinkConfirm.
  ///
  /// In en, this message translates to:
  /// **'Remove RetroAchievements link and achievement data for this game?'**
  String get raUnlinkConfirm;

  /// No description provided for @collectionFilterByType.
  ///
  /// In en, this message translates to:
  /// **'Filter by type'**
  String get collectionFilterByType;

  /// No description provided for @collectionFilterGames.
  ///
  /// In en, this message translates to:
  /// **'Games'**
  String get collectionFilterGames;

  /// No description provided for @collectionFilterMovies.
  ///
  /// In en, this message translates to:
  /// **'Movies'**
  String get collectionFilterMovies;

  /// No description provided for @collectionFilterTvShows.
  ///
  /// In en, this message translates to:
  /// **'TV Shows'**
  String get collectionFilterTvShows;

  /// No description provided for @collectionFilterVisualNovels.
  ///
  /// In en, this message translates to:
  /// **'Visual Novels'**
  String get collectionFilterVisualNovels;

  /// No description provided for @collectionFilterBooks.
  ///
  /// In en, this message translates to:
  /// **'Books'**
  String get collectionFilterBooks;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search...'**
  String get searchHint;

  /// No description provided for @sort.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get sort;

  /// No description provided for @collectionFilterAscending.
  ///
  /// In en, this message translates to:
  /// **'Ascending'**
  String get collectionFilterAscending;

  /// No description provided for @collectionFilterDescending.
  ///
  /// In en, this message translates to:
  /// **'Descending'**
  String get collectionFilterDescending;

  /// No description provided for @collectionFilterFilters.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get collectionFilterFilters;

  /// No description provided for @collectionFilterClearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get collectionFilterClearAll;

  /// No description provided for @collectionItemMovedTo.
  ///
  /// In en, this message translates to:
  /// **'{name} moved to {collection}'**
  String collectionItemMovedTo(String name, String collection);

  /// No description provided for @collectionItemAlreadyExists.
  ///
  /// In en, this message translates to:
  /// **'{name} already exists in {collection}'**
  String collectionItemAlreadyExists(String name, String collection);

  /// No description provided for @collectionItemRemoved.
  ///
  /// In en, this message translates to:
  /// **'{name} removed'**
  String collectionItemRemoved(String name);

  /// No description provided for @boardTab.
  ///
  /// In en, this message translates to:
  /// **'Board'**
  String get boardTab;

  /// No description provided for @imageAddedToBoard.
  ///
  /// In en, this message translates to:
  /// **'Image added to board'**
  String get imageAddedToBoard;

  /// No description provided for @mapAddedToBoard.
  ///
  /// In en, this message translates to:
  /// **'Map added to board'**
  String get mapAddedToBoard;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// No description provided for @gameNotFound.
  ///
  /// In en, this message translates to:
  /// **'Game not found'**
  String get gameNotFound;

  /// No description provided for @movieNotFound.
  ///
  /// In en, this message translates to:
  /// **'Movie not found'**
  String get movieNotFound;

  /// No description provided for @tvShowNotFound.
  ///
  /// In en, this message translates to:
  /// **'TV Show not found'**
  String get tvShowNotFound;

  /// No description provided for @animationNotFound.
  ///
  /// In en, this message translates to:
  /// **'Animation not found'**
  String get animationNotFound;

  /// No description provided for @visualNovelNotFound.
  ///
  /// In en, this message translates to:
  /// **'Visual novel not found'**
  String get visualNovelNotFound;

  /// No description provided for @mangaNotFound.
  ///
  /// In en, this message translates to:
  /// **'Manga not found'**
  String get mangaNotFound;

  /// No description provided for @readingProgress.
  ///
  /// In en, this message translates to:
  /// **'Reading Progress'**
  String get readingProgress;

  /// No description provided for @mangaChapters.
  ///
  /// In en, this message translates to:
  /// **'Chapters'**
  String get mangaChapters;

  /// No description provided for @mangaVolumes.
  ///
  /// In en, this message translates to:
  /// **'Volumes'**
  String get mangaVolumes;

  /// No description provided for @mangaMarkCompleted.
  ///
  /// In en, this message translates to:
  /// **'Mark as completed'**
  String get mangaMarkCompleted;

  /// No description provided for @animeProgress.
  ///
  /// In en, this message translates to:
  /// **'Watch Progress'**
  String get animeProgress;

  /// No description provided for @animeEpisodes.
  ///
  /// In en, this message translates to:
  /// **'Episodes'**
  String get animeEpisodes;

  /// No description provided for @animeMarkCompleted.
  ///
  /// In en, this message translates to:
  /// **'Mark as completed'**
  String get animeMarkCompleted;

  /// No description provided for @bookPages.
  ///
  /// In en, this message translates to:
  /// **'Pages'**
  String get bookPages;

  /// No description provided for @bookIssues.
  ///
  /// In en, this message translates to:
  /// **'Issues'**
  String get bookIssues;

  /// No description provided for @bookMarkCompleted.
  ///
  /// In en, this message translates to:
  /// **'Mark as completed'**
  String get bookMarkCompleted;

  /// No description provided for @animeNextEpisode.
  ///
  /// In en, this message translates to:
  /// **'Ep {episode} airing soon'**
  String animeNextEpisode(int episode);

  /// No description provided for @animatedMovie.
  ///
  /// In en, this message translates to:
  /// **'Animated Movie'**
  String get animatedMovie;

  /// No description provided for @animatedSeries.
  ///
  /// In en, this message translates to:
  /// **'Animated Series'**
  String get animatedSeries;

  /// No description provided for @runtimeHoursMinutes.
  ///
  /// In en, this message translates to:
  /// **'{hours}h {minutes}m'**
  String runtimeHoursMinutes(int hours, int minutes);

  /// No description provided for @runtimeHours.
  ///
  /// In en, this message translates to:
  /// **'{hours}h'**
  String runtimeHours(int hours);

  /// No description provided for @runtimeMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes}m'**
  String runtimeMinutes(int minutes);

  /// No description provided for @totalSeasons.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 season} other{{count} seasons}}'**
  String totalSeasons(int count);

  /// No description provided for @totalEpisodes.
  ///
  /// In en, this message translates to:
  /// **'{count} ep'**
  String totalEpisodes(int count);

  /// No description provided for @seasonName.
  ///
  /// In en, this message translates to:
  /// **'Season {number}'**
  String seasonName(int number);

  /// No description provided for @episodeProgress.
  ///
  /// In en, this message translates to:
  /// **'Episode Progress'**
  String get episodeProgress;

  /// No description provided for @episodesWatchedOf.
  ///
  /// In en, this message translates to:
  /// **'{watched}/{total} watched'**
  String episodesWatchedOf(int watched, int total);

  /// No description provided for @episodesWatched.
  ///
  /// In en, this message translates to:
  /// **'{count} watched'**
  String episodesWatched(int count);

  /// No description provided for @seasonEpisodesProgress.
  ///
  /// In en, this message translates to:
  /// **'{watched}/{total} episodes'**
  String seasonEpisodesProgress(int watched, int total);

  /// No description provided for @noSeasonData.
  ///
  /// In en, this message translates to:
  /// **'No season data available'**
  String get noSeasonData;

  /// No description provided for @refreshFromTmdb.
  ///
  /// In en, this message translates to:
  /// **'Refresh from TMDB'**
  String get refreshFromTmdb;

  /// No description provided for @markAllWatched.
  ///
  /// In en, this message translates to:
  /// **'Mark all watched'**
  String get markAllWatched;

  /// No description provided for @markNextWatched.
  ///
  /// In en, this message translates to:
  /// **'Mark next episode'**
  String get markNextWatched;

  /// No description provided for @unmarkAll.
  ///
  /// In en, this message translates to:
  /// **'Unmark all'**
  String get unmarkAll;

  /// No description provided for @noEpisodesFound.
  ///
  /// In en, this message translates to:
  /// **'No episodes found'**
  String get noEpisodesFound;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @episodeUnmarkedSnack.
  ///
  /// In en, this message translates to:
  /// **'Episode unmarked'**
  String get episodeUnmarkedSnack;

  /// No description provided for @seasonUnmarkedSnack.
  ///
  /// In en, this message translates to:
  /// **'Season unmarked'**
  String get seasonUnmarkedSnack;

  /// No description provided for @episodesClearedSnack.
  ///
  /// In en, this message translates to:
  /// **'Episode marks cleared'**
  String get episodesClearedSnack;

  /// No description provided for @episodeWatchedDateEdit.
  ///
  /// In en, this message translates to:
  /// **'Watched date'**
  String get episodeWatchedDateEdit;

  /// No description provided for @episodeWatchedDateSelect.
  ///
  /// In en, this message translates to:
  /// **'When did you watch it?'**
  String get episodeWatchedDateSelect;

  /// No description provided for @episodeWatchedDate.
  ///
  /// In en, this message translates to:
  /// **'watched {date}'**
  String episodeWatchedDate(String date);

  /// No description provided for @createCollectionTitle.
  ///
  /// In en, this message translates to:
  /// **'New Collection'**
  String get createCollectionTitle;

  /// No description provided for @createCollectionNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Collection Name'**
  String get createCollectionNameLabel;

  /// No description provided for @createCollectionNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g., SNES Classics'**
  String get createCollectionNameHint;

  /// No description provided for @createCollectionEnterName.
  ///
  /// In en, this message translates to:
  /// **'Please enter a name'**
  String get createCollectionEnterName;

  /// No description provided for @createCollectionNameTooShort.
  ///
  /// In en, this message translates to:
  /// **'Name must be at least 2 characters'**
  String get createCollectionNameTooShort;

  /// No description provided for @createCollectionHiddenLabel.
  ///
  /// In en, this message translates to:
  /// **'Hidden collection'**
  String get createCollectionHiddenLabel;

  /// No description provided for @createCollectionHiddenHint.
  ///
  /// In en, this message translates to:
  /// **'No covers on the card, and its items stay out of All Items'**
  String get createCollectionHiddenHint;

  /// No description provided for @collectionHide.
  ///
  /// In en, this message translates to:
  /// **'Hide collection'**
  String get collectionHide;

  /// No description provided for @collectionUnhide.
  ///
  /// In en, this message translates to:
  /// **'Unhide collection'**
  String get collectionUnhide;

  /// No description provided for @renameCollectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Rename Collection'**
  String get renameCollectionTitle;

  /// No description provided for @deleteCollectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Collection?'**
  String get deleteCollectionTitle;

  /// No description provided for @deleteCollectionMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete {name}?\n\nThis action cannot be undone.'**
  String deleteCollectionMessage(String name);

  /// No description provided for @canvasAddText.
  ///
  /// In en, this message translates to:
  /// **'Add Text'**
  String get canvasAddText;

  /// No description provided for @canvasAddImage.
  ///
  /// In en, this message translates to:
  /// **'Add Image'**
  String get canvasAddImage;

  /// No description provided for @canvasAddLink.
  ///
  /// In en, this message translates to:
  /// **'Add Link'**
  String get canvasAddLink;

  /// No description provided for @canvasFindImages.
  ///
  /// In en, this message translates to:
  /// **'Find images...'**
  String get canvasFindImages;

  /// No description provided for @canvasBrowseMaps.
  ///
  /// In en, this message translates to:
  /// **'Browse maps...'**
  String get canvasBrowseMaps;

  /// No description provided for @canvasConnect.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get canvasConnect;

  /// No description provided for @canvasBringToFront.
  ///
  /// In en, this message translates to:
  /// **'Bring to Front'**
  String get canvasBringToFront;

  /// No description provided for @canvasSendToBack.
  ///
  /// In en, this message translates to:
  /// **'Send to Back'**
  String get canvasSendToBack;

  /// No description provided for @canvasEditConnection.
  ///
  /// In en, this message translates to:
  /// **'Edit Connection'**
  String get canvasEditConnection;

  /// No description provided for @canvasDeleteConnection.
  ///
  /// In en, this message translates to:
  /// **'Delete Connection'**
  String get canvasDeleteConnection;

  /// No description provided for @canvasDeleteElement.
  ///
  /// In en, this message translates to:
  /// **'Delete element'**
  String get canvasDeleteElement;

  /// No description provided for @canvasDeleteElementMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this element?'**
  String get canvasDeleteElementMessage;

  /// No description provided for @canvasAddToBoard.
  ///
  /// In en, this message translates to:
  /// **'Add to Board'**
  String get canvasAddToBoard;

  /// No description provided for @editTextTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Text'**
  String get editTextTitle;

  /// No description provided for @textContentLabel.
  ///
  /// In en, this message translates to:
  /// **'Text content'**
  String get textContentLabel;

  /// No description provided for @fontSizeLabel.
  ///
  /// In en, this message translates to:
  /// **'Font size'**
  String get fontSizeLabel;

  /// No description provided for @fontSizeSmall.
  ///
  /// In en, this message translates to:
  /// **'Small'**
  String get fontSizeSmall;

  /// No description provided for @fontSizeMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get fontSizeMedium;

  /// No description provided for @fontSizeLarge.
  ///
  /// In en, this message translates to:
  /// **'Large'**
  String get fontSizeLarge;

  /// No description provided for @fontSizeTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get fontSizeTitle;

  /// No description provided for @editImageTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Image'**
  String get editImageTitle;

  /// No description provided for @imageFromUrl.
  ///
  /// In en, this message translates to:
  /// **'From URL'**
  String get imageFromUrl;

  /// No description provided for @imageFromFile.
  ///
  /// In en, this message translates to:
  /// **'From File'**
  String get imageFromFile;

  /// No description provided for @imageUrlLabel.
  ///
  /// In en, this message translates to:
  /// **'Image URL'**
  String get imageUrlLabel;

  /// No description provided for @imageUrlHint.
  ///
  /// In en, this message translates to:
  /// **'https://example.com/image.png'**
  String get imageUrlHint;

  /// No description provided for @imageChooseFile.
  ///
  /// In en, this message translates to:
  /// **'Choose File'**
  String get imageChooseFile;

  /// No description provided for @imageChooseAnother.
  ///
  /// In en, this message translates to:
  /// **'Choose Another'**
  String get imageChooseAnother;

  /// No description provided for @editLinkTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Link'**
  String get editLinkTitle;

  /// No description provided for @linkLabelOptional.
  ///
  /// In en, this message translates to:
  /// **'Label (optional)'**
  String get linkLabelOptional;

  /// No description provided for @linkLabelHint.
  ///
  /// In en, this message translates to:
  /// **'My Link'**
  String get linkLabelHint;

  /// No description provided for @connectionLabelHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. depends on, related to...'**
  String get connectionLabelHint;

  /// No description provided for @connectionStyleLabel.
  ///
  /// In en, this message translates to:
  /// **'Style'**
  String get connectionStyleLabel;

  /// No description provided for @connectionStyleSolid.
  ///
  /// In en, this message translates to:
  /// **'Solid'**
  String get connectionStyleSolid;

  /// No description provided for @connectionStyleDashed.
  ///
  /// In en, this message translates to:
  /// **'Dashed'**
  String get connectionStyleDashed;

  /// No description provided for @connectionStyleArrow.
  ///
  /// In en, this message translates to:
  /// **'Arrow'**
  String get connectionStyleArrow;

  /// No description provided for @searchTabTv.
  ///
  /// In en, this message translates to:
  /// **'TV'**
  String get searchTabTv;

  /// No description provided for @searchHintMovies.
  ///
  /// In en, this message translates to:
  /// **'Search movies...'**
  String get searchHintMovies;

  /// No description provided for @searchHintTv.
  ///
  /// In en, this message translates to:
  /// **'Search TV...'**
  String get searchHintTv;

  /// No description provided for @searchHintAnime.
  ///
  /// In en, this message translates to:
  /// **'Search anime...'**
  String get searchHintAnime;

  /// No description provided for @searchHintGames.
  ///
  /// In en, this message translates to:
  /// **'Search games...'**
  String get searchHintGames;

  /// No description provided for @searchHintVisualNovels.
  ///
  /// In en, this message translates to:
  /// **'Search visual novels...'**
  String get searchHintVisualNovels;

  /// No description provided for @searchSourceVisualNovels.
  ///
  /// In en, this message translates to:
  /// **'V. Novels'**
  String get searchSourceVisualNovels;

  /// No description provided for @searchSourceOpenLibrary.
  ///
  /// In en, this message translates to:
  /// **'OpenLibrary'**
  String get searchSourceOpenLibrary;

  /// No description provided for @searchSourceFantlab.
  ///
  /// In en, this message translates to:
  /// **'Fantlab'**
  String get searchSourceFantlab;

  /// No description provided for @searchSourceComics.
  ///
  /// In en, this message translates to:
  /// **'Comics'**
  String get searchSourceComics;

  /// No description provided for @searchHintManga.
  ///
  /// In en, this message translates to:
  /// **'Search manga...'**
  String get searchHintManga;

  /// No description provided for @searchHintBooks.
  ///
  /// In en, this message translates to:
  /// **'Search books...'**
  String get searchHintBooks;

  /// No description provided for @searchHintComics.
  ///
  /// In en, this message translates to:
  /// **'Search comics...'**
  String get searchHintComics;

  /// No description provided for @searchSourceMusic.
  ///
  /// In en, this message translates to:
  /// **'Music'**
  String get searchSourceMusic;

  /// No description provided for @searchHintMusic.
  ///
  /// In en, this message translates to:
  /// **'Search albums...'**
  String get searchHintMusic;

  /// No description provided for @musicFilterAlbumsDefault.
  ///
  /// In en, this message translates to:
  /// **'Albums'**
  String get musicFilterAlbumsDefault;

  /// No description provided for @musicFilterAllTypes.
  ///
  /// In en, this message translates to:
  /// **'All types'**
  String get musicFilterAllTypes;

  /// No description provided for @musicFilterTypeEp.
  ///
  /// In en, this message translates to:
  /// **'EP'**
  String get musicFilterTypeEp;

  /// No description provided for @musicFilterTypeSingle.
  ///
  /// In en, this message translates to:
  /// **'Single'**
  String get musicFilterTypeSingle;

  /// No description provided for @musicFilterTypeBroadcast.
  ///
  /// In en, this message translates to:
  /// **'Broadcast'**
  String get musicFilterTypeBroadcast;

  /// No description provided for @musicFilterTypeOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get musicFilterTypeOther;

  /// No description provided for @musicFilterEdition.
  ///
  /// In en, this message translates to:
  /// **'Releases'**
  String get musicFilterEdition;

  /// No description provided for @musicFilterStudioOnly.
  ///
  /// In en, this message translates to:
  /// **'Studio only'**
  String get musicFilterStudioOnly;

  /// No description provided for @musicSheetEditions.
  ///
  /// In en, this message translates to:
  /// **'Editions'**
  String get musicSheetEditions;

  /// No description provided for @musicSheetTracks.
  ///
  /// In en, this message translates to:
  /// **'Tracks'**
  String get musicSheetTracks;

  /// No description provided for @musicSheetDisc.
  ///
  /// In en, this message translates to:
  /// **'Disc {number}'**
  String musicSheetDisc(int number);

  /// No description provided for @musicSheetEditionsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Editions unavailable'**
  String get musicSheetEditionsUnavailable;

  /// No description provided for @musicTracksCount.
  ///
  /// In en, this message translates to:
  /// **'{count} tracks'**
  String musicTracksCount(int count);

  /// No description provided for @musicTrackerNoTracks.
  ///
  /// In en, this message translates to:
  /// **'No track list'**
  String get musicTrackerNoTracks;

  /// No description provided for @musicDiscoverFreshReleases.
  ///
  /// In en, this message translates to:
  /// **'New releases'**
  String get musicDiscoverFreshReleases;

  /// No description provided for @musicSearchArtist.
  ///
  /// In en, this message translates to:
  /// **'Artist'**
  String get musicSearchArtist;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @bookFilterSearchBy.
  ///
  /// In en, this message translates to:
  /// **'Search by'**
  String get bookFilterSearchBy;

  /// No description provided for @type.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get type;

  /// No description provided for @bookSearchAuthor.
  ///
  /// In en, this message translates to:
  /// **'Author'**
  String get bookSearchAuthor;

  /// No description provided for @bookSearchSubject.
  ///
  /// In en, this message translates to:
  /// **'Subject'**
  String get bookSearchSubject;

  /// No description provided for @bookSimilarTitle.
  ///
  /// In en, this message translates to:
  /// **'Similar books'**
  String get bookSimilarTitle;

  /// No description provided for @bookMoreByAuthorTitle.
  ///
  /// In en, this message translates to:
  /// **'More by this author'**
  String get bookMoreByAuthorTitle;

  /// No description provided for @bookTitleCopied.
  ///
  /// In en, this message translates to:
  /// **'Title copied'**
  String get bookTitleCopied;

  /// No description provided for @editionPickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose edition'**
  String get editionPickerTitle;

  /// No description provided for @editionPickerEmpty.
  ///
  /// In en, this message translates to:
  /// **'No editions found'**
  String get editionPickerEmpty;

  /// No description provided for @fantlabTypeNovel.
  ///
  /// In en, this message translates to:
  /// **'Novel'**
  String get fantlabTypeNovel;

  /// No description provided for @fantlabTypeNovella.
  ///
  /// In en, this message translates to:
  /// **'Novella'**
  String get fantlabTypeNovella;

  /// No description provided for @fantlabTypeShortStory.
  ///
  /// In en, this message translates to:
  /// **'Short story'**
  String get fantlabTypeShortStory;

  /// No description provided for @fantlabTypeCycle.
  ///
  /// In en, this message translates to:
  /// **'Cycle'**
  String get fantlabTypeCycle;

  /// No description provided for @searchSelectPlatform.
  ///
  /// In en, this message translates to:
  /// **'Select Platform'**
  String get searchSelectPlatform;

  /// No description provided for @searchAddToCollection.
  ///
  /// In en, this message translates to:
  /// **'Add to Collection'**
  String get searchAddToCollection;

  /// No description provided for @searchAddedToCollection.
  ///
  /// In en, this message translates to:
  /// **'{name} added to collection'**
  String searchAddedToCollection(String name);

  /// No description provided for @searchAddedToNamed.
  ///
  /// In en, this message translates to:
  /// **'{name} added to {collection}'**
  String searchAddedToNamed(String name, String collection);

  /// No description provided for @searchAlreadyInCollection.
  ///
  /// In en, this message translates to:
  /// **'{name} already in collection'**
  String searchAlreadyInCollection(String name);

  /// No description provided for @searchAlreadyInNamed.
  ///
  /// In en, this message translates to:
  /// **'{name} already in {collection}'**
  String searchAlreadyInNamed(String name, String collection);

  /// No description provided for @searchAddedToCollections.
  ///
  /// In en, this message translates to:
  /// **'{name} added to {count, plural, =1{1 collection} other{{count} collections}}'**
  String searchAddedToCollections(String name, int count);

  /// No description provided for @searchAlreadyInCollections.
  ///
  /// In en, this message translates to:
  /// **'{name} already in the selected collections'**
  String searchAlreadyInCollections(String name);

  /// No description provided for @goToSettings.
  ///
  /// In en, this message translates to:
  /// **'Go to Settings'**
  String get goToSettings;

  /// No description provided for @searchMinCharsHint.
  ///
  /// In en, this message translates to:
  /// **'Type at least 2 characters and press Enter'**
  String get searchMinCharsHint;

  /// No description provided for @searchNoResults.
  ///
  /// In en, this message translates to:
  /// **'No results found'**
  String get searchNoResults;

  /// No description provided for @searchWhatToFind.
  ///
  /// In en, this message translates to:
  /// **'What to find'**
  String get searchWhatToFind;

  /// No description provided for @searchSortNeedsSingleSource.
  ///
  /// In en, this message translates to:
  /// **'Sorting is available with a single source'**
  String get searchSortNeedsSingleSource;

  /// No description provided for @searchSortUnavailableInSearch.
  ///
  /// In en, this message translates to:
  /// **'This source does not sort search results'**
  String get searchSortUnavailableInSearch;

  /// No description provided for @searchSourcesLabel.
  ///
  /// In en, this message translates to:
  /// **'Sources'**
  String get searchSourcesLabel;

  /// No description provided for @searchTextOnlyHint.
  ///
  /// In en, this message translates to:
  /// **'Text search only'**
  String get searchTextOnlyHint;

  /// No description provided for @searchSourceNoResponse.
  ///
  /// In en, this message translates to:
  /// **'did not respond'**
  String get searchSourceNoResponse;

  /// No description provided for @searchCommonFilters.
  ///
  /// In en, this message translates to:
  /// **'Shared'**
  String get searchCommonFilters;

  /// No description provided for @searchShowAll.
  ///
  /// In en, this message translates to:
  /// **'all'**
  String get searchShowAll;

  /// No description provided for @searchNarrowedBySource.
  ///
  /// In en, this message translates to:
  /// **'narrowed by this source\'s filter'**
  String get searchNarrowedBySource;

  /// No description provided for @searchSourceLacksValue.
  ///
  /// In en, this message translates to:
  /// **'does not support the selected value'**
  String get searchSourceLacksValue;

  /// No description provided for @searchNothingFoundFor.
  ///
  /// In en, this message translates to:
  /// **'Nothing found for \"{query}\"'**
  String searchNothingFoundFor(String query);

  /// No description provided for @searchNoInternet.
  ///
  /// In en, this message translates to:
  /// **'No internet connection'**
  String get searchNoInternet;

  /// No description provided for @searchFailed.
  ///
  /// In en, this message translates to:
  /// **'Search failed'**
  String get searchFailed;

  /// No description provided for @searchCheckConnection.
  ///
  /// In en, this message translates to:
  /// **'Check your internet connection and try again.'**
  String get searchCheckConnection;

  /// No description provided for @copyErrorDetails.
  ///
  /// In en, this message translates to:
  /// **'Copy error details'**
  String get copyErrorDetails;

  /// No description provided for @errorDetailsCopied.
  ///
  /// In en, this message translates to:
  /// **'Error details copied'**
  String get errorDetailsCopied;

  /// No description provided for @errorDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Error details'**
  String get errorDetailsTitle;

  /// No description provided for @errorDetailsShow.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get errorDetailsShow;

  /// No description provided for @showMore.
  ///
  /// In en, this message translates to:
  /// **'More…'**
  String get showMore;

  /// No description provided for @showLess.
  ///
  /// In en, this message translates to:
  /// **'Collapse'**
  String get showLess;

  /// No description provided for @platformFilterTitle.
  ///
  /// In en, this message translates to:
  /// **'Select Platforms'**
  String get platformFilterTitle;

  /// No description provided for @platformFilterClearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear All'**
  String get platformFilterClearAll;

  /// No description provided for @platformFilterSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search platforms...'**
  String get platformFilterSearchHint;

  /// No description provided for @selectedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} selected'**
  String selectedCount(int count);

  /// No description provided for @platformFilterCount.
  ///
  /// In en, this message translates to:
  /// **'{count} platforms'**
  String platformFilterCount(int count);

  /// No description provided for @platformFilterShowAll.
  ///
  /// In en, this message translates to:
  /// **'Show All'**
  String get platformFilterShowAll;

  /// No description provided for @platformFilterApply.
  ///
  /// In en, this message translates to:
  /// **'Apply ({count})'**
  String platformFilterApply(int count);

  /// No description provided for @platformFilterNone.
  ///
  /// In en, this message translates to:
  /// **'No platforms found'**
  String get platformFilterNone;

  /// No description provided for @platformFilterTryDifferent.
  ///
  /// In en, this message translates to:
  /// **'Try a different search term'**
  String get platformFilterTryDifferent;

  /// No description provided for @wishlistHideResolved.
  ///
  /// In en, this message translates to:
  /// **'Hide resolved'**
  String get wishlistHideResolved;

  /// No description provided for @wishlistShowResolved.
  ///
  /// In en, this message translates to:
  /// **'Show resolved'**
  String get wishlistShowResolved;

  /// No description provided for @wishlistClearResolved.
  ///
  /// In en, this message translates to:
  /// **'Clear resolved'**
  String get wishlistClearResolved;

  /// No description provided for @wishlistEmpty.
  ///
  /// In en, this message translates to:
  /// **'No wishlist items yet'**
  String get wishlistEmpty;

  /// No description provided for @wishlistEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Tap + to add something to find later'**
  String get wishlistEmptyHint;

  /// No description provided for @wishlistDeleteItem.
  ///
  /// In en, this message translates to:
  /// **'Delete item'**
  String get wishlistDeleteItem;

  /// No description provided for @wishlistDeletePrompt.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{name}\" from wishlist?'**
  String wishlistDeletePrompt(String name);

  /// No description provided for @wishlistClearResolvedMessage.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Delete 1 resolved item?} other{Delete {count} resolved items?}}'**
  String wishlistClearResolvedMessage(int count);

  /// No description provided for @wishlistMarkResolved.
  ///
  /// In en, this message translates to:
  /// **'Mark resolved'**
  String get wishlistMarkResolved;

  /// No description provided for @wishlistUnresolve.
  ///
  /// In en, this message translates to:
  /// **'Unresolve'**
  String get wishlistUnresolve;

  /// No description provided for @wishlistTitleHint.
  ///
  /// In en, this message translates to:
  /// **'Game, movie, or TV show name...'**
  String get wishlistTitleHint;

  /// No description provided for @wishlistTitleMinChars.
  ///
  /// In en, this message translates to:
  /// **'At least 2 characters'**
  String get wishlistTitleMinChars;

  /// No description provided for @wishlistTypeOptional.
  ///
  /// In en, this message translates to:
  /// **'Type (optional)'**
  String get wishlistTypeOptional;

  /// No description provided for @any.
  ///
  /// In en, this message translates to:
  /// **'Any'**
  String get any;

  /// No description provided for @wishlistNoteOptional.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get wishlistNoteOptional;

  /// No description provided for @wishlistNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Platform, year, who recommended...'**
  String get wishlistNoteHint;

  /// No description provided for @wishlistTagOptional.
  ///
  /// In en, this message translates to:
  /// **'Tag (optional)'**
  String get wishlistTagOptional;

  /// No description provided for @wishlistTagHint.
  ///
  /// In en, this message translates to:
  /// **'Group entries — e.g. an import batch or a source'**
  String get wishlistTagHint;

  /// No description provided for @wishlistTagUntagged.
  ///
  /// In en, this message translates to:
  /// **'Untagged'**
  String get wishlistTagUntagged;

  /// No description provided for @wishlistTagFilterLabel.
  ///
  /// In en, this message translates to:
  /// **'List'**
  String get wishlistTagFilterLabel;

  /// No description provided for @wishlistTagManage.
  ///
  /// In en, this message translates to:
  /// **'Manage tag'**
  String get wishlistTagManage;

  /// No description provided for @wishlistTagDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete tag and all entries'**
  String get wishlistTagDelete;

  /// No description provided for @wishlistTagDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete tag \"{tag}\" and {count, plural, =1{1 entry} other{{count} entries}}?'**
  String wishlistTagDeleteConfirm(String tag, int count);

  /// No description provided for @wishlistBulkActionsButton.
  ///
  /// In en, this message translates to:
  /// **'{count} matches'**
  String wishlistBulkActionsButton(int count);

  /// No description provided for @wishlistBulkApplyTag.
  ///
  /// In en, this message translates to:
  /// **'Apply tag to visible'**
  String get wishlistBulkApplyTag;

  /// No description provided for @wishlistBulkApplyTagHint.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Tag the 1 visible entry as} other{Tag the {count} visible entries as}}'**
  String wishlistBulkApplyTagHint(int count);

  /// No description provided for @wishlistBulkRemoveTag.
  ///
  /// In en, this message translates to:
  /// **'Remove tag from visible'**
  String get wishlistBulkRemoveTag;

  /// No description provided for @wishlistBulkDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete visible'**
  String get wishlistBulkDelete;

  /// No description provided for @wishlistBulkDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Delete 1 visible entry?} other{Delete {count} visible entries?}}'**
  String wishlistBulkDeleteConfirm(int count);

  /// No description provided for @apply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get apply;

  /// No description provided for @welcomeStepWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get welcomeStepWelcome;

  /// No description provided for @welcomeStepReady.
  ///
  /// In en, this message translates to:
  /// **'Ready!'**
  String get welcomeStepReady;

  /// No description provided for @welcomeNameTitle.
  ///
  /// In en, this message translates to:
  /// **'What\'s your name?'**
  String get welcomeNameTitle;

  /// No description provided for @welcomeNameSubtitle.
  ///
  /// In en, this message translates to:
  /// **'This name will appear as the author on collections you create'**
  String get welcomeNameSubtitle;

  /// No description provided for @welcomeChangeLaterHint.
  ///
  /// In en, this message translates to:
  /// **'You can change this later in Settings'**
  String get welcomeChangeLaterHint;

  /// No description provided for @welcomeLanguageTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose your language'**
  String get welcomeLanguageTitle;

  /// No description provided for @welcomeLanguageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Select the app interface language'**
  String get welcomeLanguageSubtitle;

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Tonkatsu Box'**
  String get welcomeTitle;

  /// No description provided for @welcomeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Organize your collections of games, movies,\nTV shows, anime, visual novels, manga & books'**
  String get welcomeSubtitle;

  /// No description provided for @welcomeWhatYouCanDo.
  ///
  /// In en, this message translates to:
  /// **'What you can do'**
  String get welcomeWhatYouCanDo;

  /// No description provided for @welcomeFeatureCollections.
  ///
  /// In en, this message translates to:
  /// **'Create collections by platform, genre, or any theme'**
  String get welcomeFeatureCollections;

  /// No description provided for @welcomeFeatureSearch.
  ///
  /// In en, this message translates to:
  /// **'Search games, movies, TV shows, anime, visual novels, manga & books via APIs'**
  String get welcomeFeatureSearch;

  /// No description provided for @welcomeFeatureTracking.
  ///
  /// In en, this message translates to:
  /// **'Track progress, rate 1-10, add notes'**
  String get welcomeFeatureTracking;

  /// No description provided for @welcomeFeatureBoards.
  ///
  /// In en, this message translates to:
  /// **'Visual canvas boards with artwork'**
  String get welcomeFeatureBoards;

  /// No description provided for @welcomeFeatureExport.
  ///
  /// In en, this message translates to:
  /// **'Export & import — share collections with friends'**
  String get welcomeFeatureExport;

  /// No description provided for @welcomeWorksWithoutKeys.
  ///
  /// In en, this message translates to:
  /// **'Works without API keys'**
  String get welcomeWorksWithoutKeys;

  /// No description provided for @welcomeChipImport.
  ///
  /// In en, this message translates to:
  /// **'Import .xcoll'**
  String get welcomeChipImport;

  /// No description provided for @welcomeChipCanvas.
  ///
  /// In en, this message translates to:
  /// **'Canvas boards'**
  String get welcomeChipCanvas;

  /// No description provided for @welcomeChipRatings.
  ///
  /// In en, this message translates to:
  /// **'Ratings & notes'**
  String get welcomeChipRatings;

  /// No description provided for @welcomeApiKeysHint.
  ///
  /// In en, this message translates to:
  /// **'API keys are only needed for searching new games, movies & TV shows. You can import collections and work with them offline.'**
  String get welcomeApiKeysHint;

  /// No description provided for @welcomeChipGames.
  ///
  /// In en, this message translates to:
  /// **'Games (IGDB)'**
  String get welcomeChipGames;

  /// No description provided for @welcomeChipMovies.
  ///
  /// In en, this message translates to:
  /// **'Movies (TMDB)'**
  String get welcomeChipMovies;

  /// No description provided for @welcomeChipTvShows.
  ///
  /// In en, this message translates to:
  /// **'TV Shows (TMDB)'**
  String get welcomeChipTvShows;

  /// No description provided for @welcomeChipAnime.
  ///
  /// In en, this message translates to:
  /// **'Anime (TMDB)'**
  String get welcomeChipAnime;

  /// No description provided for @welcomeChipVisualNovels.
  ///
  /// In en, this message translates to:
  /// **'Visual Novels (VNDB)'**
  String get welcomeChipVisualNovels;

  /// No description provided for @welcomeChipManga.
  ///
  /// In en, this message translates to:
  /// **'Manga (AniList)'**
  String get welcomeChipManga;

  /// No description provided for @welcomeApiTitle.
  ///
  /// In en, this message translates to:
  /// **'Getting API Keys'**
  String get welcomeApiTitle;

  /// No description provided for @welcomeApiFreeHint.
  ///
  /// In en, this message translates to:
  /// **'Free registration, takes 2-3 minutes each'**
  String get welcomeApiFreeHint;

  /// No description provided for @welcomeApiIgdbTag.
  ///
  /// In en, this message translates to:
  /// **'IGDB'**
  String get welcomeApiIgdbTag;

  /// No description provided for @welcomeApiIgdbDesc.
  ///
  /// In en, this message translates to:
  /// **'Game search'**
  String get welcomeApiIgdbDesc;

  /// No description provided for @welcomeApiRequired.
  ///
  /// In en, this message translates to:
  /// **'REQUIRED'**
  String get welcomeApiRequired;

  /// No description provided for @welcomeApiTmdbTag.
  ///
  /// In en, this message translates to:
  /// **'TMDB'**
  String get welcomeApiTmdbTag;

  /// No description provided for @welcomeApiTmdbDesc.
  ///
  /// In en, this message translates to:
  /// **'Movies, TV & Anime'**
  String get welcomeApiTmdbDesc;

  /// No description provided for @welcomeApiTvdbDesc.
  ///
  /// In en, this message translates to:
  /// **'Movies & TV, own episode data'**
  String get welcomeApiTvdbDesc;

  /// No description provided for @welcomeApiComicVineDesc.
  ///
  /// In en, this message translates to:
  /// **'Comics & graphic novels'**
  String get welcomeApiComicVineDesc;

  /// No description provided for @welcomeApiGoogleBooksDesc.
  ///
  /// In en, this message translates to:
  /// **'Google\'s global book catalog'**
  String get welcomeApiGoogleBooksDesc;

  /// No description provided for @welcomeApiHardcoverDesc.
  ///
  /// In en, this message translates to:
  /// **'Community book catalog, needs a personal token'**
  String get welcomeApiHardcoverDesc;

  /// No description provided for @welcomeApiRecommended.
  ///
  /// In en, this message translates to:
  /// **'RECOMMENDED'**
  String get welcomeApiRecommended;

  /// No description provided for @welcomeApiSgdbTag.
  ///
  /// In en, this message translates to:
  /// **'SGDB'**
  String get welcomeApiSgdbTag;

  /// No description provided for @welcomeApiSgdbDesc.
  ///
  /// In en, this message translates to:
  /// **'Game artwork for boards'**
  String get welcomeApiSgdbDesc;

  /// No description provided for @welcomeApiOptional.
  ///
  /// In en, this message translates to:
  /// **'OPTIONAL'**
  String get welcomeApiOptional;

  /// No description provided for @welcomeApiBuiltInKey.
  ///
  /// In en, this message translates to:
  /// **'BUILT-IN KEY'**
  String get welcomeApiBuiltInKey;

  /// No description provided for @welcomeApiOwnKeyHint.
  ///
  /// In en, this message translates to:
  /// **'You can add your own key later in Settings for higher rate limits'**
  String get welcomeApiOwnKeyHint;

  /// No description provided for @welcomeApiEnterKeysHint.
  ///
  /// In en, this message translates to:
  /// **'Enter keys in Settings → Credentials after setup'**
  String get welcomeApiEnterKeysHint;

  /// No description provided for @welcomeApiRateLimitHint.
  ///
  /// In en, this message translates to:
  /// **'Built-in keys are shared between all users and have rate limits. For the best experience, use your own keys — it\'s free and takes just a few minutes.'**
  String get welcomeApiRateLimitHint;

  /// No description provided for @welcomeHowTitle.
  ///
  /// In en, this message translates to:
  /// **'How it works'**
  String get welcomeHowTitle;

  /// No description provided for @welcomeHowAppStructure.
  ///
  /// In en, this message translates to:
  /// **'App structure'**
  String get welcomeHowAppStructure;

  /// No description provided for @welcomeHowMainDesc.
  ///
  /// In en, this message translates to:
  /// **'All items from all collections in one view. Filter by type, sort by rating.'**
  String get welcomeHowMainDesc;

  /// No description provided for @welcomeHowCollectionsDesc.
  ///
  /// In en, this message translates to:
  /// **'Your collections. Create, organize, manage. Grid or list view per collection.'**
  String get welcomeHowCollectionsDesc;

  /// No description provided for @welcomeHowTierListsDesc.
  ///
  /// In en, this message translates to:
  /// **'Rank and compare items across collections with customizable tier lists.'**
  String get welcomeHowTierListsDesc;

  /// No description provided for @welcomeHowWishlistDesc.
  ///
  /// In en, this message translates to:
  /// **'Quick list of items to check out later. No API needed.'**
  String get welcomeHowWishlistDesc;

  /// No description provided for @welcomeHowSearchDesc.
  ///
  /// In en, this message translates to:
  /// **'Find games, movies, TV shows, visual novels & manga via API. Add to any collection.'**
  String get welcomeHowSearchDesc;

  /// No description provided for @welcomeHowSettingsDesc.
  ///
  /// In en, this message translates to:
  /// **'API keys, cache, database export/import, debug tools.'**
  String get welcomeHowSettingsDesc;

  /// Menu-tour description for the Personalization centre button (genre cloud + recommendations).
  ///
  /// In en, this message translates to:
  /// **'Your taste in one place: a cloud of your favourite genres plus recommendations picked from what you\'ve rated.'**
  String get welcomeHowPersonalizationDesc;

  /// No description provided for @welcomeHowQuickStart.
  ///
  /// In en, this message translates to:
  /// **'Quick Start'**
  String get welcomeHowQuickStart;

  /// No description provided for @welcomeHowStep1.
  ///
  /// In en, this message translates to:
  /// **'Go to Settings → Credentials, enter API keys'**
  String get welcomeHowStep1;

  /// No description provided for @welcomeHowStep2.
  ///
  /// In en, this message translates to:
  /// **'Click Verify Connection, wait for platforms sync'**
  String get welcomeHowStep2;

  /// No description provided for @welcomeHowStep3.
  ///
  /// In en, this message translates to:
  /// **'Go to Collections → + New Collection'**
  String get welcomeHowStep3;

  /// No description provided for @welcomeHowStep4.
  ///
  /// In en, this message translates to:
  /// **'Name it, then Add Items → Search → Add'**
  String get welcomeHowStep4;

  /// No description provided for @welcomeHowStep5.
  ///
  /// In en, this message translates to:
  /// **'Rate, track progress, add notes — you\'re set!'**
  String get welcomeHowStep5;

  /// No description provided for @welcomeHowSharing.
  ///
  /// In en, this message translates to:
  /// **'Sharing'**
  String get welcomeHowSharing;

  /// No description provided for @welcomeHowSharingDesc1.
  ///
  /// In en, this message translates to:
  /// **'Export collections as '**
  String get welcomeHowSharingDesc1;

  /// No description provided for @welcomeHowSharingDesc2.
  ///
  /// In en, this message translates to:
  /// **' (light, metadata only) or '**
  String get welcomeHowSharingDesc2;

  /// No description provided for @welcomeHowSharingDesc3.
  ///
  /// In en, this message translates to:
  /// **' (full, with images & canvas — works offline). Import from friends — no API needed!'**
  String get welcomeHowSharingDesc3;

  /// No description provided for @welcomeReadyTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'re all set!'**
  String get welcomeReadyTitle;

  /// No description provided for @welcomeReadyMessage.
  ///
  /// In en, this message translates to:
  /// **'Head to Settings → Credentials to enter your API keys, or start by importing a collection.'**
  String get welcomeReadyMessage;

  /// No description provided for @welcomeReadySkip.
  ///
  /// In en, this message translates to:
  /// **'Skip — explore on my own'**
  String get welcomeReadySkip;

  /// No description provided for @welcomeReadyReturnHint.
  ///
  /// In en, this message translates to:
  /// **'You can always return here from Settings'**
  String get welcomeReadyReturnHint;

  /// No description provided for @welcomeStepSources.
  ///
  /// In en, this message translates to:
  /// **'Sources'**
  String get welcomeStepSources;

  /// No description provided for @welcomeStepTour.
  ///
  /// In en, this message translates to:
  /// **'Tour'**
  String get welcomeStepTour;

  /// No description provided for @welcomeChipBooks.
  ///
  /// In en, this message translates to:
  /// **'Books (OpenLibrary, Fantlab)'**
  String get welcomeChipBooks;

  /// No description provided for @welcomeSourcesTitle.
  ///
  /// In en, this message translates to:
  /// **'Where the data comes from'**
  String get welcomeSourcesTitle;

  /// No description provided for @welcomeSourcesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'These providers power search across the app. Most work right away — only a couple ask for a free key.'**
  String get welcomeSourcesSubtitle;

  /// No description provided for @welcomeSourcesNoKeyNeeded.
  ///
  /// In en, this message translates to:
  /// **'NO KEY NEEDED'**
  String get welcomeSourcesNoKeyNeeded;

  /// No description provided for @welcomeSourcesKeySaved.
  ///
  /// In en, this message translates to:
  /// **'Key saved'**
  String get welcomeSourcesKeySaved;

  /// No description provided for @welcomeSourcesGetKey.
  ///
  /// In en, this message translates to:
  /// **'Get a key'**
  String get welcomeSourcesGetKey;

  /// No description provided for @welcomeSourcesKeyOptionalHint.
  ///
  /// In en, this message translates to:
  /// **'Optional — your own key raises rate limits. Search works without it.'**
  String get welcomeSourcesKeyOptionalHint;

  /// No description provided for @welcomeSourcesTvdbKeyHint.
  ///
  /// In en, this message translates to:
  /// **'Required — TheTVDB search stays off without a key.'**
  String get welcomeSourcesTvdbKeyHint;

  /// No description provided for @welcomeSourcesHardcoverTokenHint.
  ///
  /// In en, this message translates to:
  /// **'Required — search and import stay disabled without it. Tokens expire every January 1st.'**
  String get welcomeSourcesHardcoverTokenHint;

  /// No description provided for @welcomeSourceDescTmdb.
  ///
  /// In en, this message translates to:
  /// **'Movies, TV shows and animation.'**
  String get welcomeSourceDescTmdb;

  /// No description provided for @welcomeSourceDescTvMaze.
  ///
  /// In en, this message translates to:
  /// **'TV series.'**
  String get welcomeSourceDescTvMaze;

  /// No description provided for @welcomeSourceDescTvdb.
  ///
  /// In en, this message translates to:
  /// **'Movies and TV series, with its own episode data.'**
  String get welcomeSourceDescTvdb;

  /// No description provided for @welcomeSourceDescIgdb.
  ///
  /// In en, this message translates to:
  /// **'Video games across every platform.'**
  String get welcomeSourceDescIgdb;

  /// No description provided for @welcomeSourceDescAniList.
  ///
  /// In en, this message translates to:
  /// **'Anime and manga with rich metadata.'**
  String get welcomeSourceDescAniList;

  /// No description provided for @welcomeSourceDescMangaBaka.
  ///
  /// In en, this message translates to:
  /// **'Manga, manhwa, manhua and light novels.'**
  String get welcomeSourceDescMangaBaka;

  /// No description provided for @welcomeSourceDescMangaDex.
  ///
  /// In en, this message translates to:
  /// **'A large manga catalog with localized titles and chapter counts.'**
  String get welcomeSourceDescMangaDex;

  /// No description provided for @welcomeSourceDescKitsu.
  ///
  /// In en, this message translates to:
  /// **'An independent manga catalog with ratings and covers.'**
  String get welcomeSourceDescKitsu;

  /// No description provided for @welcomeSourceDescVndb.
  ///
  /// In en, this message translates to:
  /// **'The visual novel database.'**
  String get welcomeSourceDescVndb;

  /// No description provided for @welcomeSourceDescOpenLibrary.
  ///
  /// In en, this message translates to:
  /// **'An open catalog of millions of books.'**
  String get welcomeSourceDescOpenLibrary;

  /// No description provided for @welcomeSourceDescFantlab.
  ///
  /// In en, this message translates to:
  /// **'A detailed book catalog with ratings, awards and series.'**
  String get welcomeSourceDescFantlab;

  /// No description provided for @welcomeSourceDescComicVine.
  ///
  /// In en, this message translates to:
  /// **'A vast catalog of comics and graphic novels.'**
  String get welcomeSourceDescComicVine;

  /// No description provided for @welcomeSourceDescGoogleBooks.
  ///
  /// In en, this message translates to:
  /// **'Millions of editions from Google\'s book catalog, searchable by title, author or ISBN.'**
  String get welcomeSourceDescGoogleBooks;

  /// No description provided for @welcomeSourceDescHardcover.
  ///
  /// In en, this message translates to:
  /// **'Community book catalog with series, genres, moods and ratings. Requires a free personal token.'**
  String get welcomeSourceDescHardcover;

  /// No description provided for @welcomeTourTitle.
  ///
  /// In en, this message translates to:
  /// **'Get to know the menu'**
  String get welcomeTourTitle;

  /// No description provided for @welcomeTourSubtitle.
  ///
  /// In en, this message translates to:
  /// **'A quick tour of the main navigation — tap Next to step through it.'**
  String get welcomeTourSubtitle;

  /// No description provided for @welcomeTourStart.
  ///
  /// In en, this message translates to:
  /// **'Start exploring'**
  String get welcomeTourStart;

  /// No description provided for @welcomeHowReleasesDesc.
  ///
  /// In en, this message translates to:
  /// **'New episodes and releases for the shows and games you track.'**
  String get welcomeHowReleasesDesc;

  /// No description provided for @updateAvailable.
  ///
  /// In en, this message translates to:
  /// **'Update available: v{version}'**
  String updateAvailable(String version);

  /// No description provided for @updateCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current: v{version}'**
  String updateCurrent(String version);

  /// No description provided for @updateWarningTitle.
  ///
  /// In en, this message translates to:
  /// **'Before updating'**
  String get updateWarningTitle;

  /// No description provided for @updateWarningBody.
  ///
  /// In en, this message translates to:
  /// **'This app is in active development. Updates may include database migrations that change data format.\n\nPlease create a backup before updating (Settings → Backup). This way you can restore your data if anything goes wrong.'**
  String get updateWarningBody;

  /// No description provided for @updateWarningProceed.
  ///
  /// In en, this message translates to:
  /// **'Go to release'**
  String get updateWarningProceed;

  /// No description provided for @chooseCollection.
  ///
  /// In en, this message translates to:
  /// **'Choose Collection'**
  String get chooseCollection;

  /// No description provided for @withoutCollection.
  ///
  /// In en, this message translates to:
  /// **'Without Collection'**
  String get withoutCollection;

  /// No description provided for @detailMyRating.
  ///
  /// In en, this message translates to:
  /// **'My Rating'**
  String get detailMyRating;

  /// No description provided for @detailRatingValue.
  ///
  /// In en, this message translates to:
  /// **'{rating}/10'**
  String detailRatingValue(String rating);

  /// No description provided for @detailActivityProgress.
  ///
  /// In en, this message translates to:
  /// **'Activity & Progress'**
  String get detailActivityProgress;

  /// No description provided for @detailAuthorReview.
  ///
  /// In en, this message translates to:
  /// **'Author\'s Review'**
  String get detailAuthorReview;

  /// No description provided for @detailEditAuthorReview.
  ///
  /// In en, this message translates to:
  /// **'Edit Author\'s Review'**
  String get detailEditAuthorReview;

  /// No description provided for @detailWriteReviewHint.
  ///
  /// In en, this message translates to:
  /// **'Write your review...'**
  String get detailWriteReviewHint;

  /// No description provided for @detailReviewVisibility.
  ///
  /// In en, this message translates to:
  /// **'Visible to others when shared. Your review of this title.'**
  String get detailReviewVisibility;

  /// No description provided for @detailNoReviewEditable.
  ///
  /// In en, this message translates to:
  /// **'No review yet. Tap Edit to add one.'**
  String get detailNoReviewEditable;

  /// No description provided for @detailNoReviewReadonly.
  ///
  /// In en, this message translates to:
  /// **'No review from the author.'**
  String get detailNoReviewReadonly;

  /// No description provided for @detailMyNotes.
  ///
  /// In en, this message translates to:
  /// **'My Notes'**
  String get detailMyNotes;

  /// No description provided for @detailEditMyNotes.
  ///
  /// In en, this message translates to:
  /// **'Edit My Notes'**
  String get detailEditMyNotes;

  /// No description provided for @detailWriteNotesHint.
  ///
  /// In en, this message translates to:
  /// **'Write your personal notes...'**
  String get detailWriteNotesHint;

  /// No description provided for @detailNoNotesYet.
  ///
  /// In en, this message translates to:
  /// **'No notes yet. Tap Edit to add your personal notes.'**
  String get detailNoNotesYet;

  /// No description provided for @detailNoNotesReadonly.
  ///
  /// In en, this message translates to:
  /// **'No notes from the author.'**
  String get detailNoNotesReadonly;

  /// No description provided for @unknownGame.
  ///
  /// In en, this message translates to:
  /// **'Unknown Game'**
  String get unknownGame;

  /// No description provided for @unknownMovie.
  ///
  /// In en, this message translates to:
  /// **'Unknown Movie'**
  String get unknownMovie;

  /// No description provided for @unknownTvShow.
  ///
  /// In en, this message translates to:
  /// **'Unknown TV Show'**
  String get unknownTvShow;

  /// No description provided for @unknownAnimation.
  ///
  /// In en, this message translates to:
  /// **'Unknown Animation'**
  String get unknownAnimation;

  /// No description provided for @unknownVisualNovel.
  ///
  /// In en, this message translates to:
  /// **'Unknown Visual Novel'**
  String get unknownVisualNovel;

  /// No description provided for @unknownManga.
  ///
  /// In en, this message translates to:
  /// **'Unknown Manga'**
  String get unknownManga;

  /// No description provided for @unknownCustom.
  ///
  /// In en, this message translates to:
  /// **'Unknown Custom Item'**
  String get unknownCustom;

  /// No description provided for @unknownPlatform.
  ///
  /// In en, this message translates to:
  /// **'Unknown Platform'**
  String get unknownPlatform;

  /// No description provided for @defaultAuthor.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get defaultAuthor;

  /// No description provided for @errorPrefix.
  ///
  /// In en, this message translates to:
  /// **'Error: {error}'**
  String errorPrefix(String error);

  /// No description provided for @allItemsRatingAsc.
  ///
  /// In en, this message translates to:
  /// **'Rating ↑'**
  String get allItemsRatingAsc;

  /// No description provided for @allItemsRatingDesc.
  ///
  /// In en, this message translates to:
  /// **'Rating ↓'**
  String get allItemsRatingDesc;

  /// No description provided for @allItemsNoItems.
  ///
  /// In en, this message translates to:
  /// **'No items yet'**
  String get allItemsNoItems;

  /// No description provided for @allItemsNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No items match filter'**
  String get allItemsNoMatch;

  /// No description provided for @allItemsAddViaCollections.
  ///
  /// In en, this message translates to:
  /// **'Go to Collections → create a collection → add items\nvia Search. They will appear here automatically.'**
  String get allItemsAddViaCollections;

  /// No description provided for @allItemsFailedToLoad.
  ///
  /// In en, this message translates to:
  /// **'Failed to load items'**
  String get allItemsFailedToLoad;

  /// No description provided for @allPlatforms.
  ///
  /// In en, this message translates to:
  /// **'All Platforms'**
  String get allPlatforms;

  /// No description provided for @allItemsFilterPlatformsTitle.
  ///
  /// In en, this message translates to:
  /// **'Filter by platform'**
  String get allItemsFilterPlatformsTitle;

  /// No description provided for @debugIgdbMedia.
  ///
  /// In en, this message translates to:
  /// **'IGDB Media'**
  String get debugIgdbMedia;

  /// No description provided for @debugGamepad.
  ///
  /// In en, this message translates to:
  /// **'Gamepad'**
  String get debugGamepad;

  /// No description provided for @debugClearLogs.
  ///
  /// In en, this message translates to:
  /// **'Clear logs'**
  String get debugClearLogs;

  /// No description provided for @debugRawEvents.
  ///
  /// In en, this message translates to:
  /// **'Raw Events (Gamepads.events)'**
  String get debugRawEvents;

  /// No description provided for @debugServiceEvents.
  ///
  /// In en, this message translates to:
  /// **'Service Events (filtered)'**
  String get debugServiceEvents;

  /// No description provided for @debugEventsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} events'**
  String debugEventsCount(int count);

  /// No description provided for @debugPressButton.
  ///
  /// In en, this message translates to:
  /// **'Press any button\non the gamepad...'**
  String get debugPressButton;

  /// No description provided for @debugExportLog.
  ///
  /// In en, this message translates to:
  /// **'Export log to file'**
  String get debugExportLog;

  /// No description provided for @debugLogExported.
  ///
  /// In en, this message translates to:
  /// **'Log exported to {path}'**
  String debugLogExported(String path);

  /// No description provided for @debugLogEmpty.
  ///
  /// In en, this message translates to:
  /// **'No events to export'**
  String get debugLogEmpty;

  /// No description provided for @settingsGamepadDebug.
  ///
  /// In en, this message translates to:
  /// **'Gamepad Debug'**
  String get settingsGamepadDebug;

  /// No description provided for @debugSearchGames.
  ///
  /// In en, this message translates to:
  /// **'Search games'**
  String get debugSearchGames;

  /// No description provided for @debugEnterGameName.
  ///
  /// In en, this message translates to:
  /// **'Enter game name'**
  String get debugEnterGameName;

  /// No description provided for @debugEnterGameNameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter a game name to search'**
  String get debugEnterGameNameHint;

  /// No description provided for @debugGameId.
  ///
  /// In en, this message translates to:
  /// **'Game ID'**
  String get debugGameId;

  /// No description provided for @debugEnterGameId.
  ///
  /// In en, this message translates to:
  /// **'Enter SteamGridDB game ID'**
  String get debugEnterGameId;

  /// No description provided for @debugLoadTab.
  ///
  /// In en, this message translates to:
  /// **'Load {tabName}'**
  String debugLoadTab(String tabName);

  /// No description provided for @debugEnterGameIdHint.
  ///
  /// In en, this message translates to:
  /// **'Enter a game ID and press Load {tabName}'**
  String debugEnterGameIdHint(String tabName);

  /// No description provided for @debugNoImagesFound.
  ///
  /// In en, this message translates to:
  /// **'No images found'**
  String get debugNoImagesFound;

  /// No description provided for @collectionTileStats.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item} other{{count} items}} · {percent} completed'**
  String collectionTileStats(int count, String percent);

  /// No description provided for @collectionTileError.
  ///
  /// In en, this message translates to:
  /// **'Error loading stats'**
  String get collectionTileError;

  /// No description provided for @activityDatesTitle.
  ///
  /// In en, this message translates to:
  /// **'Activity Dates'**
  String get activityDatesTitle;

  /// No description provided for @activityDatesAdded.
  ///
  /// In en, this message translates to:
  /// **'Added'**
  String get activityDatesAdded;

  /// No description provided for @activityDatesStarted.
  ///
  /// In en, this message translates to:
  /// **'Started'**
  String get activityDatesStarted;

  /// No description provided for @activityDatesCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get activityDatesCompleted;

  /// No description provided for @activityDatesSelectStart.
  ///
  /// In en, this message translates to:
  /// **'Select start date'**
  String get activityDatesSelectStart;

  /// No description provided for @activityDatesSelectCompletion.
  ///
  /// In en, this message translates to:
  /// **'Select completion date'**
  String get activityDatesSelectCompletion;

  /// No description provided for @settingsDateFormat.
  ///
  /// In en, this message translates to:
  /// **'Date format'**
  String get settingsDateFormat;

  /// No description provided for @settingsDateFormatSubtitle.
  ///
  /// In en, this message translates to:
  /// **'How dates are shown across the app'**
  String get settingsDateFormatSubtitle;

  /// No description provided for @settingsAnimeMangaTitleLanguage.
  ///
  /// In en, this message translates to:
  /// **'Anime & manga title language'**
  String get settingsAnimeMangaTitleLanguage;

  /// No description provided for @settingsAnimeMangaTitleLanguageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Title shown for anime and manga'**
  String get settingsAnimeMangaTitleLanguageSubtitle;

  /// No description provided for @settingsAnimeMangaTitleLanguageRomaji.
  ///
  /// In en, this message translates to:
  /// **'Romaji'**
  String get settingsAnimeMangaTitleLanguageRomaji;

  /// No description provided for @settingsAnimeMangaTitleLanguageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get settingsAnimeMangaTitleLanguageEnglish;

  /// No description provided for @settingsAnimeMangaTitleLanguageNative.
  ///
  /// In en, this message translates to:
  /// **'Native'**
  String get settingsAnimeMangaTitleLanguageNative;

  /// No description provided for @dualDatePickerNoDate.
  ///
  /// In en, this message translates to:
  /// **'No date'**
  String get dualDatePickerNoDate;

  /// No description provided for @dualDatePickerBothDates.
  ///
  /// In en, this message translates to:
  /// **'Started and finished this day'**
  String get dualDatePickerBothDates;

  /// No description provided for @dualDatePickerErrorEmpty.
  ///
  /// In en, this message translates to:
  /// **'Enter a date'**
  String get dualDatePickerErrorEmpty;

  /// No description provided for @dualDatePickerErrorFormat.
  ///
  /// In en, this message translates to:
  /// **'Use format yyyy-MM-dd'**
  String get dualDatePickerErrorFormat;

  /// No description provided for @dualDatePickerErrorRange.
  ///
  /// In en, this message translates to:
  /// **'Date is out of range'**
  String get dualDatePickerErrorRange;

  /// No description provided for @activityDatesCompletionTime.
  ///
  /// In en, this message translates to:
  /// **'Completed in {duration}'**
  String activityDatesCompletionTime(String duration);

  /// No description provided for @timeSpentTitle.
  ///
  /// In en, this message translates to:
  /// **'Time Spent'**
  String get timeSpentTitle;

  /// No description provided for @timeSpentAdd.
  ///
  /// In en, this message translates to:
  /// **'Add time'**
  String get timeSpentAdd;

  /// No description provided for @timeSpentEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit time'**
  String get timeSpentEdit;

  /// No description provided for @timeSpentHours.
  ///
  /// In en, this message translates to:
  /// **'Hours'**
  String get timeSpentHours;

  /// No description provided for @timeSpentMinutes.
  ///
  /// In en, this message translates to:
  /// **'Minutes'**
  String get timeSpentMinutes;

  /// No description provided for @durationLessThanDay.
  ///
  /// In en, this message translates to:
  /// **'less than a day'**
  String get durationLessThanDay;

  /// No description provided for @durationOneDay.
  ///
  /// In en, this message translates to:
  /// **'1 day'**
  String get durationOneDay;

  /// No description provided for @durationDays.
  ///
  /// In en, this message translates to:
  /// **'{count} days'**
  String durationDays(int count);

  /// No description provided for @durationWeeks.
  ///
  /// In en, this message translates to:
  /// **'{count} weeks'**
  String durationWeeks(int count);

  /// No description provided for @durationMonths.
  ///
  /// In en, this message translates to:
  /// **'{count} months'**
  String durationMonths(int count);

  /// No description provided for @durationYears.
  ///
  /// In en, this message translates to:
  /// **'{count} years'**
  String durationYears(String count);

  /// No description provided for @canvasFailedToLoad.
  ///
  /// In en, this message translates to:
  /// **'Failed to load board'**
  String get canvasFailedToLoad;

  /// No description provided for @canvasBoardEmpty.
  ///
  /// In en, this message translates to:
  /// **'Board is empty'**
  String get canvasBoardEmpty;

  /// No description provided for @canvasBoardEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Add items to the collection first'**
  String get canvasBoardEmptyHint;

  /// No description provided for @canvasCenterView.
  ///
  /// In en, this message translates to:
  /// **'Center view'**
  String get canvasCenterView;

  /// No description provided for @canvasResetPositions.
  ///
  /// In en, this message translates to:
  /// **'Reset positions'**
  String get canvasResetPositions;

  /// No description provided for @canvasVgmapsBrowser.
  ///
  /// In en, this message translates to:
  /// **'VGMaps Browser'**
  String get canvasVgmapsBrowser;

  /// No description provided for @canvasSteamGridDbImages.
  ///
  /// In en, this message translates to:
  /// **'SteamGridDB Images'**
  String get canvasSteamGridDbImages;

  /// No description provided for @steamGridDbPanelTitle.
  ///
  /// In en, this message translates to:
  /// **'SteamGridDB'**
  String get steamGridDbPanelTitle;

  /// No description provided for @closePanel.
  ///
  /// In en, this message translates to:
  /// **'Close panel'**
  String get closePanel;

  /// No description provided for @steamGridDbSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search game...'**
  String get steamGridDbSearchHint;

  /// No description provided for @steamGridDbNoApiKey.
  ///
  /// In en, this message translates to:
  /// **'SteamGridDB API key not set. Configure it in Settings.'**
  String get steamGridDbNoApiKey;

  /// No description provided for @steamGridDbBackToSearch.
  ///
  /// In en, this message translates to:
  /// **'Back to search'**
  String get steamGridDbBackToSearch;

  /// No description provided for @steamGridDbGrids.
  ///
  /// In en, this message translates to:
  /// **'Grids'**
  String get steamGridDbGrids;

  /// No description provided for @steamGridDbHeroes.
  ///
  /// In en, this message translates to:
  /// **'Heroes'**
  String get steamGridDbHeroes;

  /// No description provided for @steamGridDbLogos.
  ///
  /// In en, this message translates to:
  /// **'Logos'**
  String get steamGridDbLogos;

  /// No description provided for @steamGridDbIcons.
  ///
  /// In en, this message translates to:
  /// **'Icons'**
  String get steamGridDbIcons;

  /// No description provided for @steamGridDbSearchFirst.
  ///
  /// In en, this message translates to:
  /// **'Search for a game first'**
  String get steamGridDbSearchFirst;

  /// No description provided for @vgmapsBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get vgmapsBack;

  /// No description provided for @vgmapsForward.
  ///
  /// In en, this message translates to:
  /// **'Forward'**
  String get vgmapsForward;

  /// No description provided for @vgmapsHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get vgmapsHome;

  /// No description provided for @vgmapsReload.
  ///
  /// In en, this message translates to:
  /// **'Reload'**
  String get vgmapsReload;

  /// No description provided for @vgmapsCaptureImage.
  ///
  /// In en, this message translates to:
  /// **'Capture map image'**
  String get vgmapsCaptureImage;

  /// No description provided for @vgmapsSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search game on VGMaps...'**
  String get vgmapsSearchHint;

  /// No description provided for @vgmapsDismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get vgmapsDismiss;

  /// No description provided for @vgmapsFailedInit.
  ///
  /// In en, this message translates to:
  /// **'Failed to initialize WebView: {error}'**
  String vgmapsFailedInit(String error);

  /// No description provided for @recommendationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Recommendations'**
  String get recommendationsTitle;

  /// No description provided for @reviewsTitle.
  ///
  /// In en, this message translates to:
  /// **'Reviews'**
  String get reviewsTitle;

  /// No description provided for @reviewsShowAll.
  ///
  /// In en, this message translates to:
  /// **'Show all {count} reviews'**
  String reviewsShowAll(int count);

  /// No description provided for @reviewsReadMore.
  ///
  /// In en, this message translates to:
  /// **'Read more'**
  String get reviewsReadMore;

  /// No description provided for @reviewsInEnglish.
  ///
  /// In en, this message translates to:
  /// **'Reviews in English'**
  String get reviewsInEnglish;

  /// No description provided for @settingsShowRecommendationsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Similar movies and TV shows on detail pages'**
  String get settingsShowRecommendationsSubtitle;

  /// No description provided for @settingsHideEmptyMediaTypeChevrons.
  ///
  /// In en, this message translates to:
  /// **'Hide empty media type filters'**
  String get settingsHideEmptyMediaTypeChevrons;

  /// No description provided for @settingsHideEmptyMediaTypeChevronsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Hide media type chevrons (Games, Movies, etc.) when there are no items of that type'**
  String get settingsHideEmptyMediaTypeChevronsSubtitle;

  /// No description provided for @settingsAlwaysShowSubcategories.
  ///
  /// In en, this message translates to:
  /// **'Always show subcategories'**
  String get settingsAlwaysShowSubcategories;

  /// No description provided for @settingsAlwaysShowSubcategoriesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Show subcategory filters (game platforms, anime/manga types) without selecting their media type first'**
  String get settingsAlwaysShowSubcategoriesSubtitle;

  /// No description provided for @settingsShowAllCardTags.
  ///
  /// In en, this message translates to:
  /// **'Show all tags on cards'**
  String get settingsShowAllCardTags;

  /// No description provided for @settingsShowAllCardTagsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'List every tag on the poster instead of the first one and a +N counter'**
  String get settingsShowAllCardTagsSubtitle;

  /// No description provided for @settingsShowPlatformOverlay.
  ///
  /// In en, this message translates to:
  /// **'Game platform covers'**
  String get settingsShowPlatformOverlay;

  /// No description provided for @settingsShowPlatformOverlaySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Show platform overlay on game posters (PS5, Switch, etc.)'**
  String get settingsShowPlatformOverlaySubtitle;

  /// No description provided for @settingsShowBlurayOverlay.
  ///
  /// In en, this message translates to:
  /// **'Blu-ray covers'**
  String get settingsShowBlurayOverlay;

  /// No description provided for @settingsShowBlurayOverlaySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Show Blu-ray overlay on movie and TV show posters'**
  String get settingsShowBlurayOverlaySubtitle;

  /// No description provided for @settingsRichCollections.
  ///
  /// In en, this message translates to:
  /// **'Rich collection view'**
  String get settingsRichCollections;

  /// No description provided for @settingsRichCollectionsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Personalize collections with a cover image and description'**
  String get settingsRichCollectionsSubtitle;

  /// No description provided for @settingsRichHeroStyle.
  ///
  /// In en, this message translates to:
  /// **'Collection banner style'**
  String get settingsRichHeroStyle;

  /// No description provided for @settingsRichHeroStyleSubtitle.
  ///
  /// In en, this message translates to:
  /// **'How the rich collection header looks'**
  String get settingsRichHeroStyleSubtitle;

  /// No description provided for @settingsRichHeroStyleClassic.
  ///
  /// In en, this message translates to:
  /// **'Classic'**
  String get settingsRichHeroStyleClassic;

  /// No description provided for @settingsRichHeroStyleComic.
  ///
  /// In en, this message translates to:
  /// **'Comic'**
  String get settingsRichHeroStyleComic;

  /// No description provided for @settingsRichHeroStyleStickers.
  ///
  /// In en, this message translates to:
  /// **'Sticker album'**
  String get settingsRichHeroStyleStickers;

  /// No description provided for @settingsRichHeroStyleBrutalist.
  ///
  /// In en, this message translates to:
  /// **'Brutalist'**
  String get settingsRichHeroStyleBrutalist;

  /// No description provided for @settingsRichHeroStyleSlats.
  ///
  /// In en, this message translates to:
  /// **'Strips'**
  String get settingsRichHeroStyleSlats;

  /// No description provided for @settingsCardScale.
  ///
  /// In en, this message translates to:
  /// **'Cover size'**
  String get settingsCardScale;

  /// No description provided for @settingsCardScaleSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Card size in collection grids'**
  String get settingsCardScaleSubtitle;

  /// No description provided for @settingsTextScale.
  ///
  /// In en, this message translates to:
  /// **'Text size'**
  String get settingsTextScale;

  /// No description provided for @settingsTextScaleSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Interface text size, on top of the system setting'**
  String get settingsTextScaleSubtitle;

  /// No description provided for @settingsUiScale.
  ///
  /// In en, this message translates to:
  /// **'Interface scale'**
  String get settingsUiScale;

  /// No description provided for @settingsUiScaleSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Zooms the whole app, like a browser. Ctrl+wheel or Ctrl+plus / minus, Ctrl+0 resets'**
  String get settingsUiScaleSubtitle;

  /// No description provided for @collectionEditHeroImage.
  ///
  /// In en, this message translates to:
  /// **'Cover image'**
  String get collectionEditHeroImage;

  /// No description provided for @collectionEditHeroImageHint.
  ///
  /// In en, this message translates to:
  /// **'Recommended 2560×1080 (21:9). Main subject on the right — the left side is covered by the title, the bottom fades into the background'**
  String get collectionEditHeroImageHint;

  /// No description provided for @collectionEditHeroPick.
  ///
  /// In en, this message translates to:
  /// **'Choose image'**
  String get collectionEditHeroPick;

  /// No description provided for @collectionEditHeroReplace.
  ///
  /// In en, this message translates to:
  /// **'Replace image'**
  String get collectionEditHeroReplace;

  /// No description provided for @collectionEditHeroRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove image'**
  String get collectionEditHeroRemove;

  /// No description provided for @collectionEditDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'Short tagline shown over the cover'**
  String get collectionEditDescriptionHint;

  /// No description provided for @collectionEditDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Collection settings'**
  String get collectionEditDialogTitle;

  /// No description provided for @settingsDiscordRpc.
  ///
  /// In en, this message translates to:
  /// **'Discord Rich Presence'**
  String get settingsDiscordRpc;

  /// No description provided for @settingsDiscordRpcSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Show currently viewed item in your Discord status'**
  String get settingsDiscordRpcSubtitle;

  /// No description provided for @settingsDiscordRaSync.
  ///
  /// In en, this message translates to:
  /// **'Sync RetroAchievements'**
  String get settingsDiscordRaSync;

  /// No description provided for @settingsDiscordRaSyncSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Show your RetroAchievements activity in Discord instead'**
  String get settingsDiscordRaSyncSubtitle;

  /// No description provided for @uncategorizedBanner.
  ///
  /// In en, this message translates to:
  /// **'Add to a collection to unlock Board and episode tracking'**
  String get uncategorizedBanner;

  /// Warns that the Uncategorized system collection is deprecated and will be removed.
  ///
  /// In en, this message translates to:
  /// **'This system collection will be removed soon. Create your own collection and move all items here into it.'**
  String get uncategorizedDeprecationNotice;

  /// Short warning shown on the Uncategorized collection card/tile that it will be removed.
  ///
  /// In en, this message translates to:
  /// **'Will be removed'**
  String get uncategorizedDeprecationBadge;

  /// No description provided for @browseFilterGenre.
  ///
  /// In en, this message translates to:
  /// **'Genre'**
  String get browseFilterGenre;

  /// No description provided for @browseFilterLength.
  ///
  /// In en, this message translates to:
  /// **'Length'**
  String get browseFilterLength;

  /// No description provided for @vndbLengthVeryShort.
  ///
  /// In en, this message translates to:
  /// **'Very short'**
  String get vndbLengthVeryShort;

  /// No description provided for @vndbLengthShort.
  ///
  /// In en, this message translates to:
  /// **'Short'**
  String get vndbLengthShort;

  /// No description provided for @vndbLengthMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get vndbLengthMedium;

  /// No description provided for @vndbLengthLong.
  ///
  /// In en, this message translates to:
  /// **'Long'**
  String get vndbLengthLong;

  /// No description provided for @vndbLengthVeryLong.
  ///
  /// In en, this message translates to:
  /// **'Very long'**
  String get vndbLengthVeryLong;

  /// No description provided for @browseFilterAnimeAdaptation.
  ///
  /// In en, this message translates to:
  /// **'Anime adaptation'**
  String get browseFilterAnimeAdaptation;

  /// No description provided for @vndbHasAnimeAdaptation.
  ///
  /// In en, this message translates to:
  /// **'Has adaptation'**
  String get vndbHasAnimeAdaptation;

  /// No description provided for @tagPickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Select tags'**
  String get tagPickerTitle;

  /// No description provided for @tagPickerSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search tags'**
  String get tagPickerSearchHint;

  /// No description provided for @tagPickerShowSpoilers.
  ///
  /// In en, this message translates to:
  /// **'Show spoiler tags'**
  String get tagPickerShowSpoilers;

  /// No description provided for @tagPickerShowAdult.
  ///
  /// In en, this message translates to:
  /// **'Show 18+ tags'**
  String get tagPickerShowAdult;

  /// No description provided for @tagPickerRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh catalog'**
  String get tagPickerRefresh;

  /// No description provided for @tagPickerEmpty.
  ///
  /// In en, this message translates to:
  /// **'No tags found'**
  String get tagPickerEmpty;

  /// No description provided for @studioLabel.
  ///
  /// In en, this message translates to:
  /// **'Studio'**
  String get studioLabel;

  /// No description provided for @studioPickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Select studio'**
  String get studioPickerTitle;

  /// No description provided for @studioPickerSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search studios'**
  String get studioPickerSearchHint;

  /// No description provided for @studioPickerTypeToSearch.
  ///
  /// In en, this message translates to:
  /// **'Type a studio name'**
  String get studioPickerTypeToSearch;

  /// No description provided for @studioPickerEmpty.
  ///
  /// In en, this message translates to:
  /// **'No studios found'**
  String get studioPickerEmpty;

  /// No description provided for @studioFilterExclusiveHint.
  ///
  /// In en, this message translates to:
  /// **'While a studio is selected, other filters and the search text are ignored'**
  String get studioFilterExclusiveHint;

  /// No description provided for @filterBlockedBy.
  ///
  /// In en, this message translates to:
  /// **'Not available while {filter} is set'**
  String filterBlockedBy(String filter);

  /// No description provided for @clearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get clearAll;

  /// No description provided for @browseFilterSeason.
  ///
  /// In en, this message translates to:
  /// **'Season'**
  String get browseFilterSeason;

  /// No description provided for @browseFilterGameMode.
  ///
  /// In en, this message translates to:
  /// **'Game mode'**
  String get browseFilterGameMode;

  /// No description provided for @browseFilterMinRating.
  ///
  /// In en, this message translates to:
  /// **'Min rating'**
  String get browseFilterMinRating;

  /// No description provided for @browseFilterMinVotes.
  ///
  /// In en, this message translates to:
  /// **'Min votes'**
  String get browseFilterMinVotes;

  /// No description provided for @seasonWinter.
  ///
  /// In en, this message translates to:
  /// **'Winter'**
  String get seasonWinter;

  /// No description provided for @seasonSpring.
  ///
  /// In en, this message translates to:
  /// **'Spring'**
  String get seasonSpring;

  /// No description provided for @seasonSummer.
  ///
  /// In en, this message translates to:
  /// **'Summer'**
  String get seasonSummer;

  /// No description provided for @seasonFall.
  ///
  /// In en, this message translates to:
  /// **'Fall'**
  String get seasonFall;

  /// No description provided for @animeFormatTv.
  ///
  /// In en, this message translates to:
  /// **'TV'**
  String get animeFormatTv;

  /// No description provided for @animeFormatMovie.
  ///
  /// In en, this message translates to:
  /// **'Movie'**
  String get animeFormatMovie;

  /// No description provided for @animeFormatOva.
  ///
  /// In en, this message translates to:
  /// **'OVA'**
  String get animeFormatOva;

  /// No description provided for @animeFormatOna.
  ///
  /// In en, this message translates to:
  /// **'ONA'**
  String get animeFormatOna;

  /// No description provided for @animeFormatSpecial.
  ///
  /// In en, this message translates to:
  /// **'Special'**
  String get animeFormatSpecial;

  /// No description provided for @animeFormatTvShort.
  ///
  /// In en, this message translates to:
  /// **'TV Short'**
  String get animeFormatTvShort;

  /// No description provided for @mangaStatusPublishing.
  ///
  /// In en, this message translates to:
  /// **'Publishing'**
  String get mangaStatusPublishing;

  /// No description provided for @mangaStatusFinished.
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get mangaStatusFinished;

  /// No description provided for @mangaStatusNotYetPublished.
  ///
  /// In en, this message translates to:
  /// **'Not yet published'**
  String get mangaStatusNotYetPublished;

  /// No description provided for @mangaStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get mangaStatusCancelled;

  /// No description provided for @mangaStatusHiatus.
  ///
  /// In en, this message translates to:
  /// **'Hiatus'**
  String get mangaStatusHiatus;

  /// No description provided for @gameModeSinglePlayer.
  ///
  /// In en, this message translates to:
  /// **'Single player'**
  String get gameModeSinglePlayer;

  /// No description provided for @gameModeMultiplayer.
  ///
  /// In en, this message translates to:
  /// **'Multiplayer'**
  String get gameModeMultiplayer;

  /// No description provided for @gameModeCoOperative.
  ///
  /// In en, this message translates to:
  /// **'Co-operative'**
  String get gameModeCoOperative;

  /// No description provided for @gameModeSplitScreen.
  ///
  /// In en, this message translates to:
  /// **'Split screen'**
  String get gameModeSplitScreen;

  /// No description provided for @gameModeMmo.
  ///
  /// In en, this message translates to:
  /// **'MMO'**
  String get gameModeMmo;

  /// No description provided for @gameModeBattleRoyale.
  ///
  /// In en, this message translates to:
  /// **'Battle Royale'**
  String get gameModeBattleRoyale;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageJapanese.
  ///
  /// In en, this message translates to:
  /// **'Japanese'**
  String get languageJapanese;

  /// No description provided for @languageKorean.
  ///
  /// In en, this message translates to:
  /// **'Korean'**
  String get languageKorean;

  /// No description provided for @languageChinese.
  ///
  /// In en, this message translates to:
  /// **'Chinese'**
  String get languageChinese;

  /// No description provided for @languageFrench.
  ///
  /// In en, this message translates to:
  /// **'French'**
  String get languageFrench;

  /// No description provided for @languageSpanish.
  ///
  /// In en, this message translates to:
  /// **'Spanish'**
  String get languageSpanish;

  /// No description provided for @languageGerman.
  ///
  /// In en, this message translates to:
  /// **'German'**
  String get languageGerman;

  /// No description provided for @languageRussian.
  ///
  /// In en, this message translates to:
  /// **'Russian'**
  String get languageRussian;

  /// No description provided for @languageItalian.
  ///
  /// In en, this message translates to:
  /// **'Italian'**
  String get languageItalian;

  /// No description provided for @languagePortuguese.
  ///
  /// In en, this message translates to:
  /// **'Portuguese'**
  String get languagePortuguese;

  /// No description provided for @mangaFormatManhwa.
  ///
  /// In en, this message translates to:
  /// **'Manhwa'**
  String get mangaFormatManhwa;

  /// No description provided for @mangaFormatManhua.
  ///
  /// In en, this message translates to:
  /// **'Manhua'**
  String get mangaFormatManhua;

  /// No description provided for @mangaFormatOneShot.
  ///
  /// In en, this message translates to:
  /// **'One Shot'**
  String get mangaFormatOneShot;

  /// No description provided for @mangaFormatNovel.
  ///
  /// In en, this message translates to:
  /// **'Novel'**
  String get mangaFormatNovel;

  /// No description provided for @mangaFormatLightNovel.
  ///
  /// In en, this message translates to:
  /// **'Light Novel'**
  String get mangaFormatLightNovel;

  /// No description provided for @browseFilterContentRating.
  ///
  /// In en, this message translates to:
  /// **'Content rating'**
  String get browseFilterContentRating;

  /// No description provided for @browseFilterDemographic.
  ///
  /// In en, this message translates to:
  /// **'Demographic'**
  String get browseFilterDemographic;

  /// No description provided for @contentRatingSafe.
  ///
  /// In en, this message translates to:
  /// **'Safe'**
  String get contentRatingSafe;

  /// No description provided for @contentRatingSuggestive.
  ///
  /// In en, this message translates to:
  /// **'Suggestive'**
  String get contentRatingSuggestive;

  /// No description provided for @contentRatingErotica.
  ///
  /// In en, this message translates to:
  /// **'Erotica'**
  String get contentRatingErotica;

  /// No description provided for @contentRatingPornographic.
  ///
  /// In en, this message translates to:
  /// **'Pornographic'**
  String get contentRatingPornographic;

  /// No description provided for @browseSortRelevance.
  ///
  /// In en, this message translates to:
  /// **'Relevance'**
  String get browseSortRelevance;

  /// No description provided for @browseSortPopular.
  ///
  /// In en, this message translates to:
  /// **'Popular'**
  String get browseSortPopular;

  /// No description provided for @browseSortTopRated.
  ///
  /// In en, this message translates to:
  /// **'Top Rated'**
  String get browseSortTopRated;

  /// No description provided for @browseSortNewest.
  ///
  /// In en, this message translates to:
  /// **'Newest'**
  String get browseSortNewest;

  /// No description provided for @browseSortMostVoted.
  ///
  /// In en, this message translates to:
  /// **'Most Voted'**
  String get browseSortMostVoted;

  /// No description provided for @browseSortMostRead.
  ///
  /// In en, this message translates to:
  /// **'Most Read'**
  String get browseSortMostRead;

  /// No description provided for @browseSortTrending.
  ///
  /// In en, this message translates to:
  /// **'Trending'**
  String get browseSortTrending;

  /// No description provided for @browseSortNameAsc.
  ///
  /// In en, this message translates to:
  /// **'Name (A–Z)'**
  String get browseSortNameAsc;

  /// No description provided for @browseSortNameDesc.
  ///
  /// In en, this message translates to:
  /// **'Name (Z–A)'**
  String get browseSortNameDesc;

  /// No description provided for @browseSortRecentlyUpdated.
  ///
  /// In en, this message translates to:
  /// **'Recently updated'**
  String get browseSortRecentlyUpdated;

  /// No description provided for @browseSortRecentlyAdded.
  ///
  /// In en, this message translates to:
  /// **'Recently added'**
  String get browseSortRecentlyAdded;

  /// No description provided for @browseAnimeTypeSeries.
  ///
  /// In en, this message translates to:
  /// **'Series'**
  String get browseAnimeTypeSeries;

  /// No description provided for @browseAnimeTypeMovies.
  ///
  /// In en, this message translates to:
  /// **'Movies'**
  String get browseAnimeTypeMovies;

  /// No description provided for @browseEmptyFilters.
  ///
  /// In en, this message translates to:
  /// **'Choose a filter or search'**
  String get browseEmptyFilters;

  /// No description provided for @browseBackToBrowse.
  ///
  /// In en, this message translates to:
  /// **'Back to browse'**
  String get browseBackToBrowse;

  /// No description provided for @browseSortDisabledHint.
  ///
  /// In en, this message translates to:
  /// **'Sorting unavailable during text search'**
  String get browseSortDisabledHint;

  /// No description provided for @animeStatusAiring.
  ///
  /// In en, this message translates to:
  /// **'Airing'**
  String get animeStatusAiring;

  /// No description provided for @animeStatusFinished.
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get animeStatusFinished;

  /// No description provided for @animeStatusNotYetAired.
  ///
  /// In en, this message translates to:
  /// **'Not Yet Aired'**
  String get animeStatusNotYetAired;

  /// No description provided for @animeStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get animeStatusCancelled;

  /// No description provided for @typeToFilterHint.
  ///
  /// In en, this message translates to:
  /// **'Filter...'**
  String get typeToFilterHint;

  /// No description provided for @appBarSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Start typing to search'**
  String get appBarSearchHint;

  /// No description provided for @appBarMetaSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Genre, author, studio… comma = and, / = or'**
  String get appBarMetaSearchHint;

  /// No description provided for @searchModeTooltip.
  ///
  /// In en, this message translates to:
  /// **'Search mode'**
  String get searchModeTooltip;

  /// No description provided for @searchModeTitle.
  ///
  /// In en, this message translates to:
  /// **'By title'**
  String get searchModeTitle;

  /// No description provided for @searchModeMeta.
  ///
  /// In en, this message translates to:
  /// **'By details'**
  String get searchModeMeta;

  /// No description provided for @insertLink.
  ///
  /// In en, this message translates to:
  /// **'Insert link'**
  String get insertLink;

  /// No description provided for @linkText.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get linkText;

  /// No description provided for @linkHint.
  ///
  /// In en, this message translates to:
  /// **'Guide'**
  String get linkHint;

  /// No description provided for @urlLabel.
  ///
  /// In en, this message translates to:
  /// **'URL'**
  String get urlLabel;

  /// No description provided for @urlHint.
  ///
  /// In en, this message translates to:
  /// **'https://example.com'**
  String get urlHint;

  /// No description provided for @markdownBold.
  ///
  /// In en, this message translates to:
  /// **'Bold'**
  String get markdownBold;

  /// No description provided for @markdownItalic.
  ///
  /// In en, this message translates to:
  /// **'Italic'**
  String get markdownItalic;

  /// No description provided for @insert.
  ///
  /// In en, this message translates to:
  /// **'Insert'**
  String get insert;

  /// No description provided for @navTierLists.
  ///
  /// In en, this message translates to:
  /// **'Tier Lists'**
  String get navTierLists;

  /// No description provided for @tierListCreate.
  ///
  /// In en, this message translates to:
  /// **'New Tier List'**
  String get tierListCreate;

  /// No description provided for @tierListCreateFromCollection.
  ///
  /// In en, this message translates to:
  /// **'Create Tier List'**
  String get tierListCreateFromCollection;

  /// No description provided for @tierListNameHint.
  ///
  /// In en, this message translates to:
  /// **'Tier list name'**
  String get tierListNameHint;

  /// No description provided for @tierListScopeAll.
  ///
  /// In en, this message translates to:
  /// **'All items'**
  String get tierListScopeAll;

  /// No description provided for @tierListScopeCollection.
  ///
  /// In en, this message translates to:
  /// **'From collection'**
  String get tierListScopeCollection;

  /// No description provided for @tierListFromCollection.
  ///
  /// In en, this message translates to:
  /// **'From: {name}'**
  String tierListFromCollection(String name);

  /// No description provided for @tierListRankedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} ranked'**
  String tierListRankedCount(int count);

  /// No description provided for @tierListTitle.
  ///
  /// In en, this message translates to:
  /// **'Tier List'**
  String get tierListTitle;

  /// No description provided for @tierListUnranked.
  ///
  /// In en, this message translates to:
  /// **'Unranked'**
  String get tierListUnranked;

  /// No description provided for @exportAsImage.
  ///
  /// In en, this message translates to:
  /// **'Export as image'**
  String get exportAsImage;

  /// No description provided for @tierListImageSaved.
  ///
  /// In en, this message translates to:
  /// **'Tier list saved as image'**
  String get tierListImageSaved;

  /// No description provided for @tierListRename.
  ///
  /// In en, this message translates to:
  /// **'Rename tier'**
  String get tierListRename;

  /// No description provided for @tierListChangeColor.
  ///
  /// In en, this message translates to:
  /// **'Change color'**
  String get tierListChangeColor;

  /// No description provided for @tierListMoveUp.
  ///
  /// In en, this message translates to:
  /// **'Move up'**
  String get tierListMoveUp;

  /// No description provided for @tierListMoveDown.
  ///
  /// In en, this message translates to:
  /// **'Move down'**
  String get tierListMoveDown;

  /// No description provided for @tierListDeleteTier.
  ///
  /// In en, this message translates to:
  /// **'Delete tier'**
  String get tierListDeleteTier;

  /// No description provided for @tierListAddTier.
  ///
  /// In en, this message translates to:
  /// **'Add tier'**
  String get tierListAddTier;

  /// No description provided for @tierListClearConfirm.
  ///
  /// In en, this message translates to:
  /// **'Remove all items from tiers? They will return to Unranked.'**
  String get tierListClearConfirm;

  /// No description provided for @tierListDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this tier list?'**
  String get tierListDeleteConfirm;

  /// No description provided for @tierListEmpty.
  ///
  /// In en, this message translates to:
  /// **'No Tier Lists Yet'**
  String get tierListEmpty;

  /// No description provided for @tierListEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Tap + to create a tier list and rank items\nfrom your collections.'**
  String get tierListEmptyHint;

  /// No description provided for @tierListAllRanked.
  ///
  /// In en, this message translates to:
  /// **'All items ranked!'**
  String get tierListAllRanked;

  /// No description provided for @tierListErrorEmptyName.
  ///
  /// In en, this message translates to:
  /// **'Enter a tier list name'**
  String get tierListErrorEmptyName;

  /// No description provided for @tierListErrorNoCollection.
  ///
  /// In en, this message translates to:
  /// **'Select a collection'**
  String get tierListErrorNoCollection;

  /// No description provided for @collectionPickerFilter.
  ///
  /// In en, this message translates to:
  /// **'Filter collections...'**
  String get collectionPickerFilter;

  /// No description provided for @collectionPickerAlreadyAdded.
  ///
  /// In en, this message translates to:
  /// **'✓ Added'**
  String get collectionPickerAlreadyAdded;

  /// No description provided for @collectionPickerAlreadyInCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Already in {count} collection} other{Already in {count} collections}}'**
  String collectionPickerAlreadyInCount(int count);

  /// No description provided for @settingsSteamImport.
  ///
  /// In en, this message translates to:
  /// **'Steam Library'**
  String get settingsSteamImport;

  /// No description provided for @settingsSteamImportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Import games via Steam Web API'**
  String get settingsSteamImportSubtitle;

  /// No description provided for @settingsIgdbImport.
  ///
  /// In en, this message translates to:
  /// **'IGDB List'**
  String get settingsIgdbImport;

  /// No description provided for @settingsIgdbImportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Import a game list exported from IGDB (CSV)'**
  String get settingsIgdbImportSubtitle;

  /// No description provided for @igdbImportTitle.
  ///
  /// In en, this message translates to:
  /// **'Import IGDB List'**
  String get igdbImportTitle;

  /// No description provided for @igdbImportDescription.
  ///
  /// In en, this message translates to:
  /// **'Pick a CSV list exported from IGDB. Games are matched by their IGDB id; anything IGDB no longer has goes to the wishlist.'**
  String get igdbImportDescription;

  /// No description provided for @igdbImportSelectCsvFile.
  ///
  /// In en, this message translates to:
  /// **'Select CSV file'**
  String get igdbImportSelectCsvFile;

  /// No description provided for @igdbImportSelectCsvExport.
  ///
  /// In en, this message translates to:
  /// **'Select IGDB CSV export'**
  String get igdbImportSelectCsvExport;

  /// No description provided for @igdbImportStatusLabel.
  ///
  /// In en, this message translates to:
  /// **'Status for imported games'**
  String get igdbImportStatusLabel;

  /// No description provided for @igdbImportPlatformSelect.
  ///
  /// In en, this message translates to:
  /// **'Select platform'**
  String get igdbImportPlatformSelect;

  /// No description provided for @importIgdbRequired.
  ///
  /// In en, this message translates to:
  /// **'IGDB connection required. Set up API keys in Settings → Credentials first.'**
  String get importIgdbRequired;

  /// No description provided for @importing.
  ///
  /// In en, this message translates to:
  /// **'Importing...'**
  String get importing;

  /// No description provided for @igdbReasonNotFound.
  ///
  /// In en, this message translates to:
  /// **'Not found on IGDB'**
  String get igdbReasonNotFound;

  /// No description provided for @steamImportTitle.
  ///
  /// In en, this message translates to:
  /// **'Import Steam Library'**
  String get steamImportTitle;

  /// No description provided for @importIgdbMatchNote.
  ///
  /// In en, this message translates to:
  /// **'Games will be matched to IGDB database'**
  String get importIgdbMatchNote;

  /// No description provided for @steamImportApiKey.
  ///
  /// In en, this message translates to:
  /// **'Steam API Key'**
  String get steamImportApiKey;

  /// No description provided for @steamImportApiKeyHint.
  ///
  /// In en, this message translates to:
  /// **'Get free key at steamcommunity.com/dev/apikey'**
  String get steamImportApiKeyHint;

  /// No description provided for @steamImportSteamId.
  ///
  /// In en, this message translates to:
  /// **'Steam ID (64-bit)'**
  String get steamImportSteamId;

  /// No description provided for @steamImportSteamIdHint.
  ///
  /// In en, this message translates to:
  /// **'Find at steamidfinder.com'**
  String get steamImportSteamIdHint;

  /// No description provided for @steamImportPublicWarning.
  ///
  /// In en, this message translates to:
  /// **'Your Steam profile must be public'**
  String get steamImportPublicWarning;

  /// No description provided for @steamImportButton.
  ///
  /// In en, this message translates to:
  /// **'Import Library'**
  String get steamImportButton;

  /// No description provided for @steamImportFetchingLibrary.
  ///
  /// In en, this message translates to:
  /// **'Fetching Steam library...'**
  String get steamImportFetchingLibrary;

  /// No description provided for @steamImportMatching.
  ///
  /// In en, this message translates to:
  /// **'Matching games in IGDB...'**
  String get steamImportMatching;

  /// No description provided for @steamImportLookingUp.
  ///
  /// In en, this message translates to:
  /// **'Looking up: {name}'**
  String steamImportLookingUp(String name);

  /// No description provided for @steamImportImported.
  ///
  /// In en, this message translates to:
  /// **'Imported: {count}'**
  String steamImportImported(int count);

  /// No description provided for @steamImportWishlisted.
  ///
  /// In en, this message translates to:
  /// **'Added to wishlist: {count}'**
  String steamImportWishlisted(int count);

  /// No description provided for @importCustomSkipped.
  ///
  /// In en, this message translates to:
  /// **'Custom cards skipped: {count}'**
  String importCustomSkipped(int count);

  /// No description provided for @steamImportUpdated.
  ///
  /// In en, this message translates to:
  /// **'Updated: {count}'**
  String steamImportUpdated(int count);

  /// No description provided for @importComplete.
  ///
  /// In en, this message translates to:
  /// **'Import complete!'**
  String get importComplete;

  /// No description provided for @steamImportGamesImported.
  ///
  /// In en, this message translates to:
  /// **'{count} games imported'**
  String steamImportGamesImported(int count);

  /// No description provided for @steamImportWishlistedInIgdb.
  ///
  /// In en, this message translates to:
  /// **'{count} added to wishlist'**
  String steamImportWishlistedInIgdb(int count);

  /// No description provided for @steamImportUpdatedDuplicates.
  ///
  /// In en, this message translates to:
  /// **'{count} updated (existing)'**
  String steamImportUpdatedDuplicates(int count);

  /// No description provided for @steamImportPlayedStatus.
  ///
  /// In en, this message translates to:
  /// **'Played games marked as \"In Progress\"'**
  String get steamImportPlayedStatus;

  /// No description provided for @steamImportPlaytimeComment.
  ///
  /// In en, this message translates to:
  /// **'Playtime saved in comments'**
  String get steamImportPlaytimeComment;

  /// No description provided for @openCollection.
  ///
  /// In en, this message translates to:
  /// **'Open collection'**
  String get openCollection;

  /// No description provided for @steamImportRememberCredentials.
  ///
  /// In en, this message translates to:
  /// **'Remember credentials'**
  String get steamImportRememberCredentials;

  /// No description provided for @collectionListSortCreatedDate.
  ///
  /// In en, this message translates to:
  /// **'Date Created'**
  String get collectionListSortCreatedDate;

  /// No description provided for @collectionListSortAlphabeticalAZ.
  ///
  /// In en, this message translates to:
  /// **'A to Z'**
  String get collectionListSortAlphabeticalAZ;

  /// No description provided for @collectionListSortAlphabeticalZA.
  ///
  /// In en, this message translates to:
  /// **'Z to A'**
  String get collectionListSortAlphabeticalZA;

  /// No description provided for @boardListSortType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get boardListSortType;

  /// No description provided for @boardListSortTierListsFirst.
  ///
  /// In en, this message translates to:
  /// **'Tier lists first'**
  String get boardListSortTierListsFirst;

  /// No description provided for @boardListSortMoodGridsFirst.
  ///
  /// In en, this message translates to:
  /// **'Mood grids first'**
  String get boardListSortMoodGridsFirst;

  /// No description provided for @boardListSortedBy.
  ///
  /// In en, this message translates to:
  /// **'Sorted by: {label}'**
  String boardListSortedBy(String label);

  /// No description provided for @collectionListViewGrid.
  ///
  /// In en, this message translates to:
  /// **'Grid view'**
  String get collectionListViewGrid;

  /// No description provided for @collectionListViewList.
  ///
  /// In en, this message translates to:
  /// **'List view'**
  String get collectionListViewList;

  /// No description provided for @collectionListViewTable.
  ///
  /// In en, this message translates to:
  /// **'Table view'**
  String get collectionListViewTable;

  /// No description provided for @collectionTableExternalRating.
  ///
  /// In en, this message translates to:
  /// **'External'**
  String get collectionTableExternalRating;

  /// No description provided for @collectionCopyToCollection.
  ///
  /// In en, this message translates to:
  /// **'Copy to collection'**
  String get collectionCopyToCollection;

  /// No description provided for @duplicateAsCustom.
  ///
  /// In en, this message translates to:
  /// **'Duplicate as custom item'**
  String get duplicateAsCustom;

  /// No description provided for @coverOverrideChange.
  ///
  /// In en, this message translates to:
  /// **'Change cover'**
  String get coverOverrideChange;

  /// No description provided for @coverOverrideReset.
  ///
  /// In en, this message translates to:
  /// **'Restore original cover'**
  String get coverOverrideReset;

  /// No description provided for @coverOverrideSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the cover'**
  String get coverOverrideSaveFailed;

  /// No description provided for @coverOverrideSetFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Make it the cover'**
  String get coverOverrideSetFromGallery;

  /// No description provided for @coverPickerLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load covers'**
  String get coverPickerLoadFailed;

  /// No description provided for @coverPickerEmpty.
  ///
  /// In en, this message translates to:
  /// **'No covers found'**
  String get coverPickerEmpty;

  /// No description provided for @coverSourceIgdb.
  ///
  /// In en, this message translates to:
  /// **'IGDB'**
  String get coverSourceIgdb;

  /// No description provided for @collectionItemCopiedTo.
  ///
  /// In en, this message translates to:
  /// **'{name} copied to {collection}'**
  String collectionItemCopiedTo(Object collection, Object name);

  /// No description provided for @collectionItemAlreadyInTarget.
  ///
  /// In en, this message translates to:
  /// **'{name} is already in {collection}'**
  String collectionItemAlreadyInTarget(Object collection, Object name);

  /// No description provided for @openInCollection.
  ///
  /// In en, this message translates to:
  /// **'Open in collection'**
  String get openInCollection;

  /// No description provided for @importResultTitle.
  ///
  /// In en, this message translates to:
  /// **'Import Results'**
  String get importResultTitle;

  /// No description provided for @importResultComplete.
  ///
  /// In en, this message translates to:
  /// **'{source} import complete!'**
  String importResultComplete(String source);

  /// No description provided for @importResultFailed.
  ///
  /// In en, this message translates to:
  /// **'{source} import failed'**
  String importResultFailed(String source);

  /// No description provided for @importResultImported.
  ///
  /// In en, this message translates to:
  /// **'Imported'**
  String get importResultImported;

  /// No description provided for @importResultWishlisted.
  ///
  /// In en, this message translates to:
  /// **'Added to Wishlist'**
  String get importResultWishlisted;

  /// No description provided for @importResultUpdated.
  ///
  /// In en, this message translates to:
  /// **'Updated'**
  String get importResultUpdated;

  /// No description provided for @importResultErrors.
  ///
  /// In en, this message translates to:
  /// **'Errors ({count})'**
  String importResultErrors(int count);

  /// No description provided for @importResultErrorsCopied.
  ///
  /// In en, this message translates to:
  /// **'Errors copied'**
  String get importResultErrorsCopied;

  /// No description provided for @importResultSkipped.
  ///
  /// In en, this message translates to:
  /// **'{count} skipped'**
  String importResultSkipped(int count);

  /// No description provided for @importResultOpenCollection.
  ///
  /// In en, this message translates to:
  /// **'Open Collection'**
  String get importResultOpenCollection;

  /// No description provided for @importResultWishlistHint.
  ///
  /// In en, this message translates to:
  /// **'Items not found in the database were saved to your Wishlist for later.'**
  String get importResultWishlistHint;

  /// No description provided for @importResultSourceCollectionFile.
  ///
  /// In en, this message translates to:
  /// **'Collection File'**
  String get importResultSourceCollectionFile;

  /// No description provided for @settingsBrowseCollections.
  ///
  /// In en, this message translates to:
  /// **'Browse Collections'**
  String get settingsBrowseCollections;

  /// No description provided for @settingsBrowseCollectionsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Download ready-made collections'**
  String get settingsBrowseCollectionsSubtitle;

  /// No description provided for @browseCollectionsSummary.
  ///
  /// In en, this message translates to:
  /// **'{count} collections, {items} items'**
  String browseCollectionsSummary(int count, int items);

  /// No description provided for @browseCollectionsSearch.
  ///
  /// In en, this message translates to:
  /// **'Search collections...'**
  String get browseCollectionsSearch;

  /// No description provided for @browseCollectionsAllCategories.
  ///
  /// In en, this message translates to:
  /// **'All Categories'**
  String get browseCollectionsAllCategories;

  /// No description provided for @browseCollectionsItems.
  ///
  /// In en, this message translates to:
  /// **'{count} items'**
  String browseCollectionsItems(int count);

  /// No description provided for @browseCollectionsFormatLight.
  ///
  /// In en, this message translates to:
  /// **'Light (needs API keys)'**
  String get browseCollectionsFormatLight;

  /// No description provided for @browseCollectionsFormatFull.
  ///
  /// In en, this message translates to:
  /// **'Full (offline)'**
  String get browseCollectionsFormatFull;

  /// No description provided for @browseCollectionsDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading...'**
  String get browseCollectionsDownloading;

  /// No description provided for @browseCollectionsImportSuccess.
  ///
  /// In en, this message translates to:
  /// **'Collection imported: {name}'**
  String browseCollectionsImportSuccess(String name);

  /// No description provided for @browseCollectionsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No collections found'**
  String get browseCollectionsEmpty;

  /// No description provided for @browseCollectionsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Failed to load collections'**
  String get browseCollectionsLoadError;

  /// No description provided for @browseCollectionsImportTarget.
  ///
  /// In en, this message translates to:
  /// **'Import to'**
  String get browseCollectionsImportTarget;

  /// No description provided for @browseCollectionsNewCollection.
  ///
  /// In en, this message translates to:
  /// **'New collection'**
  String get browseCollectionsNewCollection;

  /// No description provided for @browseCollectionsExistingCollection.
  ///
  /// In en, this message translates to:
  /// **'Existing collection'**
  String get browseCollectionsExistingCollection;

  /// No description provided for @noCollectionsYet.
  ///
  /// In en, this message translates to:
  /// **'No collections yet'**
  String get noCollectionsYet;

  /// No description provided for @settingsRaImport.
  ///
  /// In en, this message translates to:
  /// **'RetroAchievements'**
  String get settingsRaImport;

  /// No description provided for @settingsRaImportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Import games from RetroAchievements'**
  String get settingsRaImportSubtitle;

  /// No description provided for @raImportTitle.
  ///
  /// In en, this message translates to:
  /// **'RetroAchievements Import'**
  String get raImportTitle;

  /// No description provided for @raGetApiKey.
  ///
  /// In en, this message translates to:
  /// **'Get your API key at retroachievements.org/controlpanel.php'**
  String get raGetApiKey;

  /// No description provided for @raImportOptionWishlist.
  ///
  /// In en, this message translates to:
  /// **'Add unmatched games to Wishlist'**
  String get raImportOptionWishlist;

  /// No description provided for @raImportFetchingLibrary.
  ///
  /// In en, this message translates to:
  /// **'Fetching RA library...'**
  String get raImportFetchingLibrary;

  /// No description provided for @raImportSearchingIgdb.
  ///
  /// In en, this message translates to:
  /// **'Searching games on IGDB...'**
  String get raImportSearchingIgdb;

  /// No description provided for @raImportMatching.
  ///
  /// In en, this message translates to:
  /// **'Matching: {title}'**
  String raImportMatching(String title);

  /// No description provided for @raImportAdded.
  ///
  /// In en, this message translates to:
  /// **'{count} games added'**
  String raImportAdded(int count);

  /// No description provided for @raImportUpdated.
  ///
  /// In en, this message translates to:
  /// **'{count} games updated'**
  String raImportUpdated(int count);

  /// No description provided for @raImportToWishlist.
  ///
  /// In en, this message translates to:
  /// **'{count} added to Wishlist'**
  String raImportToWishlist(int count);

  /// No description provided for @raConnectionFailed.
  ///
  /// In en, this message translates to:
  /// **'Connection failed: {error}'**
  String raConnectionFailed(String error);

  /// No description provided for @raProfilePoints.
  ///
  /// In en, this message translates to:
  /// **'{points} points'**
  String raProfilePoints(int points);

  /// No description provided for @raProfileMemberSince.
  ///
  /// In en, this message translates to:
  /// **'Member since {date}'**
  String raProfileMemberSince(String date);

  /// No description provided for @raRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh achievements'**
  String get raRefresh;

  /// No description provided for @raOpenOnRa.
  ///
  /// In en, this message translates to:
  /// **'Open on RA ↗'**
  String get raOpenOnRa;

  /// No description provided for @raHardcore.
  ///
  /// In en, this message translates to:
  /// **'Hardcore'**
  String get raHardcore;

  /// No description provided for @raCompletion.
  ///
  /// In en, this message translates to:
  /// **'Completion'**
  String get raCompletion;

  /// No description provided for @raRecentUnlocks.
  ///
  /// In en, this message translates to:
  /// **'Recent Unlocks'**
  String get raRecentUnlocks;

  /// No description provided for @raUpNext.
  ///
  /// In en, this message translates to:
  /// **'Up Next'**
  String get raUpNext;

  /// No description provided for @raViewAll.
  ///
  /// In en, this message translates to:
  /// **'View All {count} Achievements →'**
  String raViewAll(int count);

  /// No description provided for @raMastered.
  ///
  /// In en, this message translates to:
  /// **'Mastered'**
  String get raMastered;

  /// No description provided for @raHardcoreMastered.
  ///
  /// In en, this message translates to:
  /// **'Hardcore Mastered'**
  String get raHardcoreMastered;

  /// No description provided for @raBeaten.
  ///
  /// In en, this message translates to:
  /// **'Beaten'**
  String get raBeaten;

  /// No description provided for @raBeatenSoftcore.
  ///
  /// In en, this message translates to:
  /// **'Beaten Softcore'**
  String get raBeatenSoftcore;

  /// No description provided for @raHardcoreBeaten.
  ///
  /// In en, this message translates to:
  /// **'Hardcore Beaten'**
  String get raHardcoreBeaten;

  /// No description provided for @raYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get raYesterday;

  /// No description provided for @raDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'{days}d ago'**
  String raDaysAgo(int days);

  /// No description provided for @raPoints.
  ///
  /// In en, this message translates to:
  /// **'pts'**
  String get raPoints;

  /// No description provided for @raAchievements.
  ///
  /// In en, this message translates to:
  /// **'ach'**
  String get raAchievements;

  /// No description provided for @raMissable.
  ///
  /// In en, this message translates to:
  /// **'MISSABLE'**
  String get raMissable;

  /// No description provided for @raFilterEarned.
  ///
  /// In en, this message translates to:
  /// **'Earned'**
  String get raFilterEarned;

  /// No description provided for @raFilterLocked.
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get raFilterLocked;

  /// No description provided for @raFilterMissable.
  ///
  /// In en, this message translates to:
  /// **'Missable'**
  String get raFilterMissable;

  /// No description provided for @raFilterProgression.
  ///
  /// In en, this message translates to:
  /// **'Progression'**
  String get raFilterProgression;

  /// No description provided for @raFilterWinCondition.
  ///
  /// In en, this message translates to:
  /// **'Win Condition'**
  String get raFilterWinCondition;

  /// No description provided for @raBeatenProgress.
  ///
  /// In en, this message translates to:
  /// **'Beaten Progress'**
  String get raBeatenProgress;

  /// No description provided for @raStatsAchievements.
  ///
  /// In en, this message translates to:
  /// **'achievements'**
  String get raStatsAchievements;

  /// No description provided for @raStatsWorth.
  ///
  /// In en, this message translates to:
  /// **'worth'**
  String get raStatsWorth;

  /// No description provided for @raStatsPoints.
  ///
  /// In en, this message translates to:
  /// **'points'**
  String get raStatsPoints;

  /// No description provided for @raStatsUnlocked.
  ///
  /// In en, this message translates to:
  /// **'Unlocked'**
  String get raStatsUnlocked;

  /// No description provided for @copyAsText.
  ///
  /// In en, this message translates to:
  /// **'Copy as Text…'**
  String get copyAsText;

  /// No description provided for @copiedToClipboard.
  ///
  /// In en, this message translates to:
  /// **'Copied {count} items to clipboard'**
  String copiedToClipboard(int count);

  /// No description provided for @template.
  ///
  /// In en, this message translates to:
  /// **'Template'**
  String get template;

  /// No description provided for @textExportTokens.
  ///
  /// In en, this message translates to:
  /// **'Tokens'**
  String get textExportTokens;

  /// No description provided for @textExportSortBy.
  ///
  /// In en, this message translates to:
  /// **'Sort by'**
  String get textExportSortBy;

  /// No description provided for @textExportSortCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current order'**
  String get textExportSortCurrent;

  /// No description provided for @textExportSortName.
  ///
  /// In en, this message translates to:
  /// **'Name A→Z'**
  String get textExportSortName;

  /// No description provided for @textExportSortYear.
  ///
  /// In en, this message translates to:
  /// **'Year ↓'**
  String get textExportSortYear;

  /// No description provided for @textExportSortAdded.
  ///
  /// In en, this message translates to:
  /// **'Date added ↓'**
  String get textExportSortAdded;

  /// No description provided for @textExportEmptyTemplate.
  ///
  /// In en, this message translates to:
  /// **'Template is empty'**
  String get textExportEmptyTemplate;

  /// No description provided for @filtersClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get filtersClear;

  /// No description provided for @collectionTableColumns.
  ///
  /// In en, this message translates to:
  /// **'Columns'**
  String get collectionTableColumns;

  /// No description provided for @tableFilterHint.
  ///
  /// In en, this message translates to:
  /// **'All rules apply together (AND).'**
  String get tableFilterHint;

  /// No description provided for @tableFilterAddRule.
  ///
  /// In en, this message translates to:
  /// **'Add rule'**
  String get tableFilterAddRule;

  /// No description provided for @tableFilterCondContains.
  ///
  /// In en, this message translates to:
  /// **'Contains'**
  String get tableFilterCondContains;

  /// No description provided for @tableFilterCondEquals.
  ///
  /// In en, this message translates to:
  /// **'Equals'**
  String get tableFilterCondEquals;

  /// No description provided for @tableFilterCondStartsWith.
  ///
  /// In en, this message translates to:
  /// **'Starts with'**
  String get tableFilterCondStartsWith;

  /// No description provided for @tableFilterCondEndsWith.
  ///
  /// In en, this message translates to:
  /// **'Ends with'**
  String get tableFilterCondEndsWith;

  /// No description provided for @tableFilterCondAtLeast.
  ///
  /// In en, this message translates to:
  /// **'At least (≥)'**
  String get tableFilterCondAtLeast;

  /// No description provided for @tableFilterCondAtMost.
  ///
  /// In en, this message translates to:
  /// **'At most (≤)'**
  String get tableFilterCondAtMost;

  /// No description provided for @profiles.
  ///
  /// In en, this message translates to:
  /// **'App profiles'**
  String get profiles;

  /// No description provided for @currentProfile.
  ///
  /// In en, this message translates to:
  /// **'Current: {name}'**
  String currentProfile(String name);

  /// No description provided for @switchProfile.
  ///
  /// In en, this message translates to:
  /// **'Switch Profile'**
  String get switchProfile;

  /// No description provided for @addProfile.
  ///
  /// In en, this message translates to:
  /// **'Add Profile'**
  String get addProfile;

  /// No description provided for @createProfile.
  ///
  /// In en, this message translates to:
  /// **'Create Profile'**
  String get createProfile;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get editProfile;

  /// No description provided for @deleteProfile.
  ///
  /// In en, this message translates to:
  /// **'Delete Profile'**
  String get deleteProfile;

  /// No description provided for @deleteProfileConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete profile {name}? This will delete all collections, wishlist, and settings. This cannot be undone.'**
  String deleteProfileConfirm(String name);

  /// No description provided for @cannotDeleteLastProfile.
  ///
  /// In en, this message translates to:
  /// **'Cannot delete the last profile'**
  String get cannotDeleteLastProfile;

  /// No description provided for @profileName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get profileName;

  /// No description provided for @whoIsPlayingToday.
  ///
  /// In en, this message translates to:
  /// **'Who\'s playing today?'**
  String get whoIsPlayingToday;

  /// No description provided for @dontAskAgain.
  ///
  /// In en, this message translates to:
  /// **'Don\'t ask again'**
  String get dontAskAgain;

  /// No description provided for @profileStats.
  ///
  /// In en, this message translates to:
  /// **'{collections} collections, {items} items'**
  String profileStats(int collections, int items);

  /// No description provided for @switchingProfile.
  ///
  /// In en, this message translates to:
  /// **'Switching profile…'**
  String get switchingProfile;

  /// No description provided for @appWillRestart.
  ///
  /// In en, this message translates to:
  /// **'The app will restart to apply changes.'**
  String get appWillRestart;

  /// No description provided for @profileCreated.
  ///
  /// In en, this message translates to:
  /// **'Profile created'**
  String get profileCreated;

  /// No description provided for @profileDeleted.
  ///
  /// In en, this message translates to:
  /// **'Profile deleted'**
  String get profileDeleted;

  /// No description provided for @settingsIntegrations.
  ///
  /// In en, this message translates to:
  /// **'Integrations'**
  String get settingsIntegrations;

  /// No description provided for @settingsTabProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get settingsTabProfile;

  /// No description provided for @settingsTabData.
  ///
  /// In en, this message translates to:
  /// **'Data'**
  String get settingsTabData;

  /// No description provided for @settingsAppearanceThemeLanguage.
  ///
  /// In en, this message translates to:
  /// **'Theme & language'**
  String get settingsAppearanceThemeLanguage;

  /// No description provided for @settingsAppearanceLibrary.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get settingsAppearanceLibrary;

  /// No description provided for @settingsAppearanceScale.
  ///
  /// In en, this message translates to:
  /// **'Scale'**
  String get settingsAppearanceScale;

  /// No description provided for @settingsKodiSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Watch sync from Kodi media player'**
  String get settingsKodiSubtitle;

  /// No description provided for @settingsOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get settingsOn;

  /// No description provided for @kodiConnectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Connection'**
  String get kodiConnectionTitle;

  /// No description provided for @kodiConnectionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Kodi HTTP JSON-RPC (Settings → Services → Control)'**
  String get kodiConnectionSubtitle;

  /// No description provided for @kodiHost.
  ///
  /// In en, this message translates to:
  /// **'Host'**
  String get kodiHost;

  /// No description provided for @kodiPort.
  ///
  /// In en, this message translates to:
  /// **'Port'**
  String get kodiPort;

  /// No description provided for @kodiPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get kodiPassword;

  /// No description provided for @kodiPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Enter password'**
  String get kodiPasswordHint;

  /// No description provided for @kodiTestConnection.
  ///
  /// In en, this message translates to:
  /// **'Test connection'**
  String get kodiTestConnection;

  /// No description provided for @kodiConnecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting…'**
  String get kodiConnecting;

  /// No description provided for @kodiPingFailed.
  ///
  /// In en, this message translates to:
  /// **'Ping failed — unexpected response'**
  String get kodiPingFailed;

  /// No description provided for @kodiConnectedTo.
  ///
  /// In en, this message translates to:
  /// **'Kodi {version} \"{name}\"'**
  String kodiConnectedTo(String version, String name);

  /// No description provided for @kodiSyncTitle.
  ///
  /// In en, this message translates to:
  /// **'Sync'**
  String get kodiSyncTitle;

  /// No description provided for @kodiTargetCollectionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'All Kodi movies sync here'**
  String get kodiTargetCollectionSubtitle;

  /// No description provided for @kodiTargetNotSelected.
  ///
  /// In en, this message translates to:
  /// **'Not selected'**
  String get kodiTargetNotSelected;

  /// No description provided for @kodiTargetDeletedLabel.
  ///
  /// In en, this message translates to:
  /// **'Deleted (#{id})'**
  String kodiTargetDeletedLabel(int id);

  /// No description provided for @kodiEnableSync.
  ///
  /// In en, this message translates to:
  /// **'Enable Kodi sync'**
  String get kodiEnableSync;

  /// No description provided for @kodiEnableSyncActiveSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Active while Tonkatsu is running'**
  String get kodiEnableSyncActiveSubtitle;

  /// No description provided for @kodiEnableSyncDisabledSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Select a target collection first'**
  String get kodiEnableSyncDisabledSubtitle;

  /// No description provided for @kodiSyncInterval.
  ///
  /// In en, this message translates to:
  /// **'Sync interval'**
  String get kodiSyncInterval;

  /// No description provided for @kodiCreateSubCollections.
  ///
  /// In en, this message translates to:
  /// **'Create sub-collections from Kodi sets'**
  String get kodiCreateSubCollections;

  /// No description provided for @kodiCreateSubCollectionsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'E.g. \"Harry Potter Collection (kodi)\"'**
  String get kodiCreateSubCollectionsSubtitle;

  /// No description provided for @kodiImportRatings.
  ///
  /// In en, this message translates to:
  /// **'Import ratings from Kodi'**
  String get kodiImportRatings;

  /// No description provided for @kodiImportRatingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Copy Kodi userrating (1–10)'**
  String get kodiImportRatingsSubtitle;

  /// No description provided for @kodiCollectionLibraryName.
  ///
  /// In en, this message translates to:
  /// **'Kodi Library'**
  String get kodiCollectionLibraryName;

  /// No description provided for @kodiCollectionCreated.
  ///
  /// In en, this message translates to:
  /// **'Created \"{name}\"'**
  String kodiCollectionCreated(String name);

  /// No description provided for @kodiTargetDeletedSnack.
  ///
  /// In en, this message translates to:
  /// **'Target collection deleted — sync stopped'**
  String get kodiTargetDeletedSnack;

  /// No description provided for @kodiSyncStatus.
  ///
  /// In en, this message translates to:
  /// **'Sync status'**
  String get kodiSyncStatus;

  /// No description provided for @kodiSyncRunning.
  ///
  /// In en, this message translates to:
  /// **'Running'**
  String get kodiSyncRunning;

  /// No description provided for @kodiSyncStopped.
  ///
  /// In en, this message translates to:
  /// **'Stopped'**
  String get kodiSyncStopped;

  /// No description provided for @kodiLastSyncNever.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get kodiLastSyncNever;

  /// No description provided for @kodiClearLastSync.
  ///
  /// In en, this message translates to:
  /// **'Clear last sync timestamp'**
  String get kodiClearLastSync;

  /// No description provided for @kodiClearLastSyncSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Next sync will fetch all watched items'**
  String get kodiClearLastSyncSubtitle;

  /// No description provided for @kodiLastSyncCleared.
  ///
  /// In en, this message translates to:
  /// **'Last sync timestamp cleared'**
  String get kodiLastSyncCleared;

  /// No description provided for @kodiRequestLog.
  ///
  /// In en, this message translates to:
  /// **'Request Log ({count})'**
  String kodiRequestLog(int count);

  /// No description provided for @kodiCopyLog.
  ///
  /// In en, this message translates to:
  /// **'Copy log'**
  String get kodiCopyLog;

  /// No description provided for @kodiLogCopied.
  ///
  /// In en, this message translates to:
  /// **'Log copied'**
  String get kodiLogCopied;

  /// No description provided for @kodiClearLog.
  ///
  /// In en, this message translates to:
  /// **'Clear log'**
  String get kodiClearLog;

  /// No description provided for @kodiNoRequests.
  ///
  /// In en, this message translates to:
  /// **'No requests yet'**
  String get kodiNoRequests;

  /// No description provided for @kodiRawJsonRpc.
  ///
  /// In en, this message translates to:
  /// **'Raw JSON-RPC'**
  String get kodiRawJsonRpc;

  /// No description provided for @kodiMethod.
  ///
  /// In en, this message translates to:
  /// **'Method'**
  String get kodiMethod;

  /// No description provided for @kodiParams.
  ///
  /// In en, this message translates to:
  /// **'Params (JSON)'**
  String get kodiParams;

  /// No description provided for @kodiSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get kodiSend;

  /// No description provided for @kodiCopyToClipboard.
  ///
  /// In en, this message translates to:
  /// **'Copy to clipboard'**
  String get kodiCopyToClipboard;

  /// No description provided for @kodiCopiedToClipboard.
  ///
  /// In en, this message translates to:
  /// **'Copied to clipboard'**
  String get kodiCopiedToClipboard;

  /// No description provided for @kodiParamsNotObject.
  ///
  /// In en, this message translates to:
  /// **'Error: params must be a JSON object'**
  String get kodiParamsNotObject;

  /// No description provided for @kodiJsonParseError.
  ///
  /// In en, this message translates to:
  /// **'JSON parse error: {message}'**
  String kodiJsonParseError(String message);

  /// No description provided for @kodiRawError.
  ///
  /// In en, this message translates to:
  /// **'Error: {message}'**
  String kodiRawError(String message);

  /// No description provided for @settingsMalImport.
  ///
  /// In en, this message translates to:
  /// **'MyAnimeList'**
  String get settingsMalImport;

  /// No description provided for @settingsMalImportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Import anime/manga lists from XML export'**
  String get settingsMalImportSubtitle;

  /// No description provided for @malImportTitle.
  ///
  /// In en, this message translates to:
  /// **'MyAnimeList Import'**
  String get malImportTitle;

  /// No description provided for @malImportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Anime and manga will be matched to AniList'**
  String get malImportSubtitle;

  /// No description provided for @malImportPickFiles.
  ///
  /// In en, this message translates to:
  /// **'Add XML file'**
  String get malImportPickFiles;

  /// No description provided for @malImportFilesHint.
  ///
  /// In en, this message translates to:
  /// **'Export XML from myanimelist.net/panel.php?go=export'**
  String get malImportFilesHint;

  /// No description provided for @importAnimeList.
  ///
  /// In en, this message translates to:
  /// **'Anime list'**
  String get importAnimeList;

  /// No description provided for @importMangaList.
  ///
  /// In en, this message translates to:
  /// **'Manga list'**
  String get importMangaList;

  /// No description provided for @malImportEntriesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 entry} other{{count} entries}}'**
  String malImportEntriesCount(int count);

  /// No description provided for @malImportReadingFiles.
  ///
  /// In en, this message translates to:
  /// **'Reading files...'**
  String get malImportReadingFiles;

  /// No description provided for @malImportResolvingAnime.
  ///
  /// In en, this message translates to:
  /// **'Resolving anime on AniList'**
  String get malImportResolvingAnime;

  /// No description provided for @malImportResolvingManga.
  ///
  /// In en, this message translates to:
  /// **'Resolving manga on AniList'**
  String get malImportResolvingManga;

  /// No description provided for @malImportWishlisted.
  ///
  /// In en, this message translates to:
  /// **'{count} to wishlist'**
  String malImportWishlisted(int count);

  /// No description provided for @malImportOverwriteExisting.
  ///
  /// In en, this message translates to:
  /// **'Overwrite existing entries'**
  String get malImportOverwriteExisting;

  /// No description provided for @malImportOverwriteExistingHint.
  ///
  /// In en, this message translates to:
  /// **'When off, items already in the collection keep your local status, rating, progress, dates and notes. New items are still imported.'**
  String get malImportOverwriteExistingHint;

  /// No description provided for @malImportFailedLookup.
  ///
  /// In en, this message translates to:
  /// **'{count} skipped (AniList unreachable)'**
  String malImportFailedLookup(int count);

  /// No description provided for @malImportRateLimitWait.
  ///
  /// In en, this message translates to:
  /// **'AniList rate-limit reached — retrying in {seconds}s (attempt {attempt}/{max})'**
  String malImportRateLimitWait(int seconds, int attempt, int max);

  /// No description provided for @malImportInvalidFile.
  ///
  /// In en, this message translates to:
  /// **'Could not parse XML: {error}'**
  String malImportInvalidFile(String error);

  /// No description provided for @malImportFilePicked.
  ///
  /// In en, this message translates to:
  /// **'Picked: {kind} ({count, plural, =1{1 entry} other{{count} entries}})'**
  String malImportFilePicked(String kind, int count);

  /// No description provided for @settingsAniListImport.
  ///
  /// In en, this message translates to:
  /// **'AniList'**
  String get settingsAniListImport;

  /// No description provided for @settingsAniListImportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Import anime/manga lists by public username'**
  String get settingsAniListImportSubtitle;

  /// No description provided for @settingsHardcoverImportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Import a book library from hardcover.app by username'**
  String get settingsHardcoverImportSubtitle;

  /// No description provided for @hardcoverImportTitle.
  ///
  /// In en, this message translates to:
  /// **'Hardcover Import'**
  String get hardcoverImportTitle;

  /// No description provided for @hardcoverImportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Fetches a user\'s library from hardcover.app — public part for other users, everything for your own account'**
  String get hardcoverImportSubtitle;

  /// No description provided for @hardcoverImportTokenMissing.
  ///
  /// In en, this message translates to:
  /// **'Hardcover API token is not set. Add it in Settings → API Credentials.'**
  String get hardcoverImportTokenMissing;

  /// No description provided for @aniListImportTitle.
  ///
  /// In en, this message translates to:
  /// **'AniList Import'**
  String get aniListImportTitle;

  /// No description provided for @aniListImportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Fetches public lists from anilist.co — no login required'**
  String get aniListImportSubtitle;

  /// No description provided for @aniListImportUsername.
  ///
  /// In en, this message translates to:
  /// **'AniList username'**
  String get aniListImportUsername;

  /// No description provided for @aniListImportInclude.
  ///
  /// In en, this message translates to:
  /// **'What to import'**
  String get aniListImportInclude;

  /// No description provided for @aniListImportModeOverwriteSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Update progress, status and dates from AniList'**
  String get aniListImportModeOverwriteSubtitle;

  /// No description provided for @aniListImportNewCollectionDefault.
  ///
  /// In en, this message translates to:
  /// **'AniList Import — {username}'**
  String aniListImportNewCollectionDefault(String username);

  /// No description provided for @aniListImportFetchingAnime.
  ///
  /// In en, this message translates to:
  /// **'Fetching anime list...'**
  String get aniListImportFetchingAnime;

  /// No description provided for @aniListImportFetchingManga.
  ///
  /// In en, this message translates to:
  /// **'Fetching manga list...'**
  String get aniListImportFetchingManga;

  /// No description provided for @aniListImportUserNotFound.
  ///
  /// In en, this message translates to:
  /// **'AniList user \"{username}\" was not found'**
  String aniListImportUserNotFound(String username);

  /// No description provided for @aniListImportPrivateProfile.
  ///
  /// In en, this message translates to:
  /// **'AniList profile \"{username}\" is private'**
  String aniListImportPrivateProfile(String username);

  /// No description provided for @settingsCustomCardsImport.
  ///
  /// In en, this message translates to:
  /// **'Custom cards'**
  String get settingsCustomCardsImport;

  /// No description provided for @settingsCustomCardsImportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Import cards from a JSON or CSV file'**
  String get settingsCustomCardsImportSubtitle;

  /// No description provided for @customImportTitle.
  ///
  /// In en, this message translates to:
  /// **'Import custom cards'**
  String get customImportTitle;

  /// No description provided for @customImportDescription.
  ///
  /// In en, this message translates to:
  /// **'Load a JSON or CSV file produced by your own script or parser. Each row becomes a custom card, or a real one when the source lookup is on. Download a template to see all supported fields and values.'**
  String get customImportDescription;

  /// No description provided for @customImportSelectFile.
  ///
  /// In en, this message translates to:
  /// **'Select JSON/CSV file'**
  String get customImportSelectFile;

  /// No description provided for @customImportCsvTemplate.
  ///
  /// In en, this message translates to:
  /// **'CSV template'**
  String get customImportCsvTemplate;

  /// No description provided for @customImportJsonTemplate.
  ///
  /// In en, this message translates to:
  /// **'JSON template'**
  String get customImportJsonTemplate;

  /// No description provided for @customImportTemplateSaved.
  ///
  /// In en, this message translates to:
  /// **'Template saved'**
  String get customImportTemplateSaved;

  /// No description provided for @customImportPreviewButton.
  ///
  /// In en, this message translates to:
  /// **'Preview and import'**
  String get customImportPreviewButton;

  /// No description provided for @customImportPreviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Import preview'**
  String get customImportPreviewTitle;

  /// No description provided for @customImportSummary.
  ///
  /// In en, this message translates to:
  /// **'Recognized {valid} · Errors {errors} · Duplicates {duplicates}'**
  String customImportSummary(int valid, int errors, int duplicates);

  /// No description provided for @customImportSelectNone.
  ///
  /// In en, this message translates to:
  /// **'Deselect all'**
  String get customImportSelectNone;

  /// No description provided for @customImportSelectedCount.
  ///
  /// In en, this message translates to:
  /// **'{selected} of {total} selected'**
  String customImportSelectedCount(int selected, int total);

  /// No description provided for @customImportDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Duplicate — already in the collection'**
  String get customImportDuplicate;

  /// No description provided for @customImportRowLabel.
  ///
  /// In en, this message translates to:
  /// **'Row {index}'**
  String customImportRowLabel(int index);

  /// No description provided for @customImportStart.
  ///
  /// In en, this message translates to:
  /// **'Import selected'**
  String get customImportStart;

  /// No description provided for @customImportImporting.
  ///
  /// In en, this message translates to:
  /// **'Importing custom cards...'**
  String get customImportImporting;

  /// No description provided for @customImportErrorEmptyFile.
  ///
  /// In en, this message translates to:
  /// **'The file is empty'**
  String get customImportErrorEmptyFile;

  /// No description provided for @customImportErrorInvalidJson.
  ///
  /// In en, this message translates to:
  /// **'Broken JSON — the file could not be parsed'**
  String get customImportErrorInvalidJson;

  /// No description provided for @customImportErrorMissingColumns.
  ///
  /// In en, this message translates to:
  /// **'CSV must have \"title\" and \"type\" columns'**
  String get customImportErrorMissingColumns;

  /// No description provided for @customImportIssueNotAnObject.
  ///
  /// In en, this message translates to:
  /// **'Not a JSON object'**
  String get customImportIssueNotAnObject;

  /// No description provided for @customImportIssueMissingTitle.
  ///
  /// In en, this message translates to:
  /// **'Missing \"title\"'**
  String get customImportIssueMissingTitle;

  /// No description provided for @customImportIssueMissingType.
  ///
  /// In en, this message translates to:
  /// **'Missing \"type\"'**
  String get customImportIssueMissingType;

  /// No description provided for @customImportIssueUnknownType.
  ///
  /// In en, this message translates to:
  /// **'Unknown type: {value}'**
  String customImportIssueUnknownType(String value);

  /// No description provided for @customImportIssueInvalidNumber.
  ///
  /// In en, this message translates to:
  /// **'Invalid value in \"{field}\": {value}'**
  String customImportIssueInvalidNumber(String field, String value);

  /// No description provided for @customImportIssueUnknownStatus.
  ///
  /// In en, this message translates to:
  /// **'Unknown status: {value}'**
  String customImportIssueUnknownStatus(String value);

  /// No description provided for @customImportIssueUnknownFormat.
  ///
  /// In en, this message translates to:
  /// **'Unknown format: {value}'**
  String customImportIssueUnknownFormat(String value);

  /// No description provided for @customImportIssueFormatNotApplicable.
  ///
  /// In en, this message translates to:
  /// **'\"format\" is only for manga and anime'**
  String get customImportIssueFormatNotApplicable;

  /// No description provided for @customImportIssueInvalidCover.
  ///
  /// In en, this message translates to:
  /// **'\"cover\" must be an http(s) URL'**
  String get customImportIssueInvalidCover;

  /// No description provided for @customImportIssueInvalidDate.
  ///
  /// In en, this message translates to:
  /// **'Invalid date in \"{field}\": {value} (expected YYYY-MM-DD)'**
  String customImportIssueInvalidDate(String field, String value);

  /// No description provided for @customImportIssueInvalidBool.
  ///
  /// In en, this message translates to:
  /// **'\"favorite\" must be true/false: {value}'**
  String customImportIssueInvalidBool(String value);

  /// No description provided for @moodGridCreate.
  ///
  /// In en, this message translates to:
  /// **'Create Mood Grid'**
  String get moodGridCreate;

  /// No description provided for @moodGridCreateTitle.
  ///
  /// In en, this message translates to:
  /// **'New Mood Grid'**
  String get moodGridCreateTitle;

  /// No description provided for @moodGridPresetAboutMe.
  ///
  /// In en, this message translates to:
  /// **'About Me: Tonkatsu Box'**
  String get moodGridPresetAboutMe;

  /// No description provided for @moodGridPresetAboutMeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'1×5 — favorite game, movie, TV show, anime, manga'**
  String get moodGridPresetAboutMeSubtitle;

  /// No description provided for @moodGridPresetBlank.
  ///
  /// In en, this message translates to:
  /// **'Blank'**
  String get moodGridPresetBlank;

  /// No description provided for @moodGridPresetBlankSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Empty grid with the size you choose'**
  String get moodGridPresetBlankSubtitle;

  /// No description provided for @moodGridRows.
  ///
  /// In en, this message translates to:
  /// **'Rows'**
  String get moodGridRows;

  /// No description provided for @moodGridBadge.
  ///
  /// In en, this message translates to:
  /// **'Mood Grid'**
  String get moodGridBadge;

  /// No description provided for @moodGridDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this grid?'**
  String get moodGridDeleteTitle;

  /// No description provided for @moodGridDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'The grid will be removed. This cannot be undone.'**
  String get moodGridDeleteMessage;

  /// No description provided for @moodGridAddRow.
  ///
  /// In en, this message translates to:
  /// **'Add row'**
  String get moodGridAddRow;

  /// No description provided for @moodGridRemoveRow.
  ///
  /// In en, this message translates to:
  /// **'Remove row'**
  String get moodGridRemoveRow;

  /// No description provided for @moodGridAddCol.
  ///
  /// In en, this message translates to:
  /// **'Add column'**
  String get moodGridAddCol;

  /// No description provided for @moodGridRemoveCol.
  ///
  /// In en, this message translates to:
  /// **'Remove column'**
  String get moodGridRemoveCol;

  /// No description provided for @moodGridShrinkTitle.
  ///
  /// In en, this message translates to:
  /// **'Shrink grid?'**
  String get moodGridShrinkTitle;

  /// No description provided for @moodGridShrinkMessage.
  ///
  /// In en, this message translates to:
  /// **'Cells outside the new bounds will be deleted.'**
  String get moodGridShrinkMessage;

  /// No description provided for @moodGridShrinkConfirm.
  ///
  /// In en, this message translates to:
  /// **'Shrink'**
  String get moodGridShrinkConfirm;

  /// No description provided for @moodGridEditLabel.
  ///
  /// In en, this message translates to:
  /// **'Edit label'**
  String get moodGridEditLabel;

  /// No description provided for @moodGridLabelHint.
  ///
  /// In en, this message translates to:
  /// **'Category name'**
  String get moodGridLabelHint;

  /// No description provided for @moodGridPickItem.
  ///
  /// In en, this message translates to:
  /// **'Pick item'**
  String get moodGridPickItem;

  /// No description provided for @moodGridReplaceItem.
  ///
  /// In en, this message translates to:
  /// **'Replace item'**
  String get moodGridReplaceItem;

  /// No description provided for @moodGridClearItem.
  ///
  /// In en, this message translates to:
  /// **'Clear item'**
  String get moodGridClearItem;

  /// No description provided for @moodGridCaptionTemplate.
  ///
  /// In en, this message translates to:
  /// **'Row captions'**
  String get moodGridCaptionTemplate;

  /// No description provided for @moodGridCaptionTemplateHint.
  ///
  /// In en, this message translates to:
  /// **'Template applied per cell. Available tokens: name, year, genre, rating.'**
  String get moodGridCaptionTemplateHint;

  /// No description provided for @moodGridCellLabelTemplate.
  ///
  /// In en, this message translates to:
  /// **'Cell labels'**
  String get moodGridCellLabelTemplate;

  /// No description provided for @moodGridCellSize.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get moodGridCellSize;

  /// No description provided for @collection.
  ///
  /// In en, this message translates to:
  /// **'Collection'**
  String get collection;

  /// No description provided for @moodGridPickerAllCollections.
  ///
  /// In en, this message translates to:
  /// **'All collections'**
  String get moodGridPickerAllCollections;

  /// No description provided for @moodGridPickerSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by name'**
  String get moodGridPickerSearchHint;

  /// No description provided for @moodGridPickerEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing to pick'**
  String get moodGridPickerEmpty;

  /// No description provided for @screenScraperSection.
  ///
  /// In en, this message translates to:
  /// **'ScreenScraper API'**
  String get screenScraperSection;

  /// No description provided for @screenScraperSourceDesc.
  ///
  /// In en, this message translates to:
  /// **'Game metadata + media (covers, screenshots, art)'**
  String get screenScraperSourceDesc;

  /// No description provided for @screenScraperDevCredsHint.
  ///
  /// In en, this message translates to:
  /// **'Developer credentials (devid / devpassword). The server signs every request with them; without them ScreenScraper refuses.'**
  String get screenScraperDevCredsHint;

  /// No description provided for @screenScraperDevIdLabel.
  ///
  /// In en, this message translates to:
  /// **'devid'**
  String get screenScraperDevIdLabel;

  /// No description provided for @screenScraperDevIdPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'ScreenScraper developer id'**
  String get screenScraperDevIdPlaceholder;

  /// No description provided for @screenScraperDevPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'devpassword'**
  String get screenScraperDevPasswordLabel;

  /// No description provided for @screenScraperDevPasswordPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'ScreenScraper developer password'**
  String get screenScraperDevPasswordPlaceholder;

  /// No description provided for @screenScraperUserCredsHint.
  ///
  /// In en, this message translates to:
  /// **'User credentials (ssid / sspassword). Quota is per user.'**
  String get screenScraperUserCredsHint;

  /// No description provided for @screenScraperSsidLabel.
  ///
  /// In en, this message translates to:
  /// **'ssid'**
  String get screenScraperSsidLabel;

  /// No description provided for @screenScraperSsidPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Your ScreenScraper login'**
  String get screenScraperSsidPlaceholder;

  /// No description provided for @screenScraperSspasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'sspassword'**
  String get screenScraperSspasswordLabel;

  /// No description provided for @screenScraperSspasswordPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Your ScreenScraper password'**
  String get screenScraperSspasswordPlaceholder;

  /// No description provided for @screenScraperCheckQuota.
  ///
  /// In en, this message translates to:
  /// **'Check quota'**
  String get screenScraperCheckQuota;

  /// No description provided for @screenScraperRequestsToday.
  ///
  /// In en, this message translates to:
  /// **'Requests today'**
  String get screenScraperRequestsToday;

  /// No description provided for @screenScraperPerMinLimit.
  ///
  /// In en, this message translates to:
  /// **'Per minute limit'**
  String get screenScraperPerMinLimit;

  /// No description provided for @screenScraperParallelThreads.
  ///
  /// In en, this message translates to:
  /// **'Parallel threads'**
  String get screenScraperParallelThreads;

  /// No description provided for @screenScraperAccountLevel.
  ///
  /// In en, this message translates to:
  /// **'Account level'**
  String get screenScraperAccountLevel;

  /// No description provided for @screenScraperGalleryTitle.
  ///
  /// In en, this message translates to:
  /// **'ScreenScraper media'**
  String get screenScraperGalleryTitle;

  /// No description provided for @screenScraperScreenshotsTitle.
  ///
  /// In en, this message translates to:
  /// **'Screenshots'**
  String get screenScraperScreenshotsTitle;

  /// No description provided for @screenScraperLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading ScreenScraper media…'**
  String get screenScraperLoading;

  /// No description provided for @screenScraperError.
  ///
  /// In en, this message translates to:
  /// **'ScreenScraper error: {message}'**
  String screenScraperError(String message);

  /// No description provided for @screenScraperMediaBox.
  ///
  /// In en, this message translates to:
  /// **'Box'**
  String get screenScraperMediaBox;

  /// No description provided for @screenScraperMediaBoxBack.
  ///
  /// In en, this message translates to:
  /// **'Box (back)'**
  String get screenScraperMediaBoxBack;

  /// No description provided for @screenScraperMediaBox3D.
  ///
  /// In en, this message translates to:
  /// **'Box 3D'**
  String get screenScraperMediaBox3D;

  /// No description provided for @screenScraperMediaWheel.
  ///
  /// In en, this message translates to:
  /// **'Wheel'**
  String get screenScraperMediaWheel;

  /// No description provided for @screenScraperMediaMarquee.
  ///
  /// In en, this message translates to:
  /// **'Marquee'**
  String get screenScraperMediaMarquee;

  /// No description provided for @screenScraperMediaTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get screenScraperMediaTitle;

  /// No description provided for @screenScraperMediaScreenshot.
  ///
  /// In en, this message translates to:
  /// **'Screenshot'**
  String get screenScraperMediaScreenshot;

  /// No description provided for @screenScraperMediaFanart.
  ///
  /// In en, this message translates to:
  /// **'Fanart'**
  String get screenScraperMediaFanart;

  /// No description provided for @screenScraperMediaMix.
  ///
  /// In en, this message translates to:
  /// **'Mix'**
  String get screenScraperMediaMix;

  /// No description provided for @genreCloudTitle.
  ///
  /// In en, this message translates to:
  /// **'Genre cloud'**
  String get genreCloudTitle;

  /// No description provided for @showcaseTitle.
  ///
  /// In en, this message translates to:
  /// **'Showcase'**
  String get showcaseTitle;

  /// No description provided for @showcaseHint.
  ///
  /// In en, this message translates to:
  /// **'What\'s out now and what people are watching'**
  String get showcaseHint;

  /// No description provided for @showcaseGroupAiring.
  ///
  /// In en, this message translates to:
  /// **'Out now'**
  String get showcaseGroupAiring;

  /// No description provided for @showcaseGroupPopular.
  ///
  /// In en, this message translates to:
  /// **'Popular'**
  String get showcaseGroupPopular;

  /// No description provided for @showcaseAnimeThisSeason.
  ///
  /// In en, this message translates to:
  /// **'Anime this season'**
  String get showcaseAnimeThisSeason;

  /// No description provided for @showcaseAnimeNextSeason.
  ///
  /// In en, this message translates to:
  /// **'Anime next season'**
  String get showcaseAnimeNextSeason;

  /// No description provided for @showcaseNowPlaying.
  ///
  /// In en, this message translates to:
  /// **'In theaters now'**
  String get showcaseNowPlaying;

  /// No description provided for @showcaseUpcomingMovies.
  ///
  /// In en, this message translates to:
  /// **'Coming to theaters'**
  String get showcaseUpcomingMovies;

  /// No description provided for @showcaseTvEpisodesThisWeek.
  ///
  /// In en, this message translates to:
  /// **'New episodes this week'**
  String get showcaseTvEpisodesThisWeek;

  /// No description provided for @showcaseUpcomingGames.
  ///
  /// In en, this message translates to:
  /// **'Upcoming game releases'**
  String get showcaseUpcomingGames;

  /// No description provided for @showcaseTrendingMovies.
  ///
  /// In en, this message translates to:
  /// **'Trending movies'**
  String get showcaseTrendingMovies;

  /// No description provided for @showcaseTrendingTvShows.
  ///
  /// In en, this message translates to:
  /// **'Trending TV shows'**
  String get showcaseTrendingTvShows;

  /// No description provided for @showcasePopularAnime.
  ///
  /// In en, this message translates to:
  /// **'Popular anime'**
  String get showcasePopularAnime;

  /// No description provided for @showcaseSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Customize showcase'**
  String get showcaseSettingsTitle;

  /// No description provided for @showcaseSettingsHint.
  ///
  /// In en, this message translates to:
  /// **'Choose which rows to show'**
  String get showcaseSettingsHint;

  /// No description provided for @showcaseResetDefault.
  ///
  /// In en, this message translates to:
  /// **'Reset to default'**
  String get showcaseResetDefault;

  /// No description provided for @showcaseAlreadyInCollection.
  ///
  /// In en, this message translates to:
  /// **'Already in collection'**
  String get showcaseAlreadyInCollection;

  /// No description provided for @showcaseShowWithBadge.
  ///
  /// In en, this message translates to:
  /// **'Show with badge'**
  String get showcaseShowWithBadge;

  /// No description provided for @showcaseHideCompletely.
  ///
  /// In en, this message translates to:
  /// **'Hide completely'**
  String get showcaseHideCompletely;

  /// No description provided for @showcaseRowError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load this row'**
  String get showcaseRowError;

  /// No description provided for @showcaseRetryIn.
  ///
  /// In en, this message translates to:
  /// **'Rate limit reached, retry in {seconds} s'**
  String showcaseRetryIn(int seconds);

  /// No description provided for @showcaseAllRowsHidden.
  ///
  /// In en, this message translates to:
  /// **'All rows are hidden. Turn some on in the showcase settings.'**
  String get showcaseAllRowsHidden;

  /// No description provided for @showcaseEpisodeShort.
  ///
  /// In en, this message translates to:
  /// **'Ep {number}'**
  String showcaseEpisodeShort(int number);

  /// No description provided for @showcaseSeasonEpisodeShort.
  ///
  /// In en, this message translates to:
  /// **'S{season}E{episode}'**
  String showcaseSeasonEpisodeShort(int season, int episode);

  /// No description provided for @showcaseCountdownIn.
  ///
  /// In en, this message translates to:
  /// **'in {countdown}'**
  String showcaseCountdownIn(String countdown);

  /// No description provided for @showcaseCountdownDaysHours.
  ///
  /// In en, this message translates to:
  /// **'{days}d {hours}h'**
  String showcaseCountdownDaysHours(int days, int hours);

  /// No description provided for @showcaseCountdownHoursMinutes.
  ///
  /// In en, this message translates to:
  /// **'{hours}h {minutes}m'**
  String showcaseCountdownHoursMinutes(int hours, int minutes);

  /// No description provided for @showcaseCountdownMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes}m'**
  String showcaseCountdownMinutes(int minutes);

  /// No description provided for @showcaseCountdownDays.
  ///
  /// In en, this message translates to:
  /// **'{days}d'**
  String showcaseCountdownDays(int days);

  /// No description provided for @showcaseOutNow.
  ///
  /// In en, this message translates to:
  /// **'Out now'**
  String get showcaseOutNow;

  /// No description provided for @showcasePremiere.
  ///
  /// In en, this message translates to:
  /// **'Premiere'**
  String get showcasePremiere;

  /// No description provided for @showcaseRelease.
  ///
  /// In en, this message translates to:
  /// **'Release'**
  String get showcaseRelease;

  /// No description provided for @showcaseEpisodesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} ep'**
  String showcaseEpisodesCount(int count);

  /// No description provided for @showcaseViewList.
  ///
  /// In en, this message translates to:
  /// **'List'**
  String get showcaseViewList;

  /// No description provided for @showcaseViewByDay.
  ///
  /// In en, this message translates to:
  /// **'By date'**
  String get showcaseViewByDay;

  /// No description provided for @showcaseViewByWeekday.
  ///
  /// In en, this message translates to:
  /// **'By weekday'**
  String get showcaseViewByWeekday;

  /// No description provided for @showcaseViewByWeek.
  ///
  /// In en, this message translates to:
  /// **'By week'**
  String get showcaseViewByWeek;

  /// No description provided for @showcaseDateTba.
  ///
  /// In en, this message translates to:
  /// **'Date TBA'**
  String get showcaseDateTba;

  /// No description provided for @showcaseShowAll.
  ///
  /// In en, this message translates to:
  /// **'Show all ({count})'**
  String showcaseShowAll(int count);

  /// No description provided for @personalizationTitle.
  ///
  /// In en, this message translates to:
  /// **'Personalization'**
  String get personalizationTitle;

  /// No description provided for @personalizationStatsHint.
  ///
  /// In en, this message translates to:
  /// **'Your library in numbers'**
  String get personalizationStatsHint;

  /// No description provided for @personalizationRecommendationsHint.
  ///
  /// In en, this message translates to:
  /// **'Based on what you finished and rated'**
  String get personalizationRecommendationsHint;

  /// No description provided for @likesTitle.
  ///
  /// In en, this message translates to:
  /// **'Likes, notes & replays'**
  String get likesTitle;

  /// No description provided for @personalizationLikesHint.
  ///
  /// In en, this message translates to:
  /// **'Episodes and chapters you marked, titles you replayed'**
  String get personalizationLikesHint;

  /// No description provided for @likesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing marked yet'**
  String get likesEmptyTitle;

  /// No description provided for @likesEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Like an episode or leave a note in a title\'s tracker and it will show up here.'**
  String get likesEmptyBody;

  /// No description provided for @likesNoMatches.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches the filter'**
  String get likesNoMatches;

  /// No description provided for @likesTrackWithDisc.
  ///
  /// In en, this message translates to:
  /// **'Track {track} · Disc {disc}'**
  String likesTrackWithDisc(int track, int disc);

  /// No description provided for @likesMarkCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 mark} other{{count} marks}}'**
  String likesMarkCount(int count);

  /// No description provided for @likesSectionRewatch.
  ///
  /// In en, this message translates to:
  /// **'Replays'**
  String get likesSectionRewatch;

  /// No description provided for @likesSectionMarks.
  ///
  /// In en, this message translates to:
  /// **'Likes & notes'**
  String get likesSectionMarks;

  /// No description provided for @likesRewatchFilter.
  ///
  /// In en, this message translates to:
  /// **'With replays'**
  String get likesRewatchFilter;

  /// No description provided for @likesRewatchTimes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 replay} other{{count} replays}}'**
  String likesRewatchTimes(int count);

  /// No description provided for @genreCloudEmpty.
  ///
  /// In en, this message translates to:
  /// **'No genres yet'**
  String get genreCloudEmpty;

  /// No description provided for @genreCloudEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Add items with genres to build the cloud'**
  String get genreCloudEmptyHint;

  /// No description provided for @genreCloudExportImage.
  ///
  /// In en, this message translates to:
  /// **'Save as image'**
  String get genreCloudExportImage;

  /// No description provided for @genreCloudExportFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the image'**
  String get genreCloudExportFailed;

  /// No description provided for @genreCloudResetView.
  ///
  /// In en, this message translates to:
  /// **'Reset view'**
  String get genreCloudResetView;

  /// No description provided for @genreCloudHidden.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 hidden (didn\'t fit)} other{{count} hidden (didn\'t fit)}}'**
  String genreCloudHidden(int count);

  /// No description provided for @facetPlatform.
  ///
  /// In en, this message translates to:
  /// **'Platforms'**
  String get facetPlatform;

  /// No description provided for @facetDecade.
  ///
  /// In en, this message translates to:
  /// **'Decades'**
  String get facetDecade;

  /// No description provided for @recommendationsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No recommendations yet'**
  String get recommendationsEmpty;

  /// No description provided for @recommendationsEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Complete and rate some movies or shows to get personalized picks'**
  String get recommendationsEmptyHint;

  /// No description provided for @recommendationsNoCandidates.
  ///
  /// In en, this message translates to:
  /// **'Nothing new to suggest'**
  String get recommendationsNoCandidates;

  /// No description provided for @recommendationsNoCandidatesHint.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t find anything new to suggest right now. Try again later'**
  String get recommendationsNoCandidatesHint;

  /// No description provided for @recommendationsNoApiKey.
  ///
  /// In en, this message translates to:
  /// **'TMDB API key required'**
  String get recommendationsNoApiKey;

  /// No description provided for @recommendationsNoApiKeyHint.
  ///
  /// In en, this message translates to:
  /// **'Add your TMDB API key in Settings to get recommendations'**
  String get recommendationsNoApiKeyHint;

  /// No description provided for @recommendationsBecauseLabel.
  ///
  /// In en, this message translates to:
  /// **'Because you liked'**
  String get recommendationsBecauseLabel;

  /// No description provided for @recommendationsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 recommendation} other{{count} recommendations}}'**
  String recommendationsCount(int count);

  /// No description provided for @itemMarkLike.
  ///
  /// In en, this message translates to:
  /// **'Like'**
  String get itemMarkLike;

  /// No description provided for @itemMarkNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get itemMarkNote;

  /// No description provided for @seasonRate.
  ///
  /// In en, this message translates to:
  /// **'Rate season'**
  String get seasonRate;

  /// No description provided for @seasonRatingLabel.
  ///
  /// In en, this message translates to:
  /// **'Season rating'**
  String get seasonRatingLabel;

  /// No description provided for @itemMarkNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Write a note…'**
  String get itemMarkNoteHint;

  /// No description provided for @itemMarkSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Notes & likes'**
  String get itemMarkSectionTitle;

  /// No description provided for @itemMarkAdd.
  ///
  /// In en, this message translates to:
  /// **'Add mark'**
  String get itemMarkAdd;

  /// No description provided for @itemMarkEmpty.
  ///
  /// In en, this message translates to:
  /// **'No marks yet'**
  String get itemMarkEmpty;

  /// No description provided for @itemMarkNumber.
  ///
  /// In en, this message translates to:
  /// **'Number'**
  String get itemMarkNumber;

  /// No description provided for @itemMarkNumberHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 12'**
  String get itemMarkNumberHint;

  /// No description provided for @itemMarkNumberHelper.
  ///
  /// In en, this message translates to:
  /// **'Required to save'**
  String get itemMarkNumberHelper;

  /// No description provided for @itemMarkCustomType.
  ///
  /// In en, this message translates to:
  /// **'Custom type'**
  String get itemMarkCustomType;

  /// No description provided for @itemMarkFilterLiked.
  ///
  /// In en, this message translates to:
  /// **'Liked'**
  String get itemMarkFilterLiked;

  /// No description provided for @itemMarkFilterCommented.
  ///
  /// In en, this message translates to:
  /// **'With notes'**
  String get itemMarkFilterCommented;

  /// No description provided for @itemMarkUnitLabel.
  ///
  /// In en, this message translates to:
  /// **'{type} {number}'**
  String itemMarkUnitLabel(String type, int number);

  /// No description provided for @itemMarkEpisodeShort.
  ///
  /// In en, this message translates to:
  /// **'S{season}·E{episode}'**
  String itemMarkEpisodeShort(int season, int episode);

  /// No description provided for @unitEpisode.
  ///
  /// In en, this message translates to:
  /// **'Episode'**
  String get unitEpisode;

  /// No description provided for @unitSeason.
  ///
  /// In en, this message translates to:
  /// **'Season'**
  String get unitSeason;

  /// No description provided for @unitChapter.
  ///
  /// In en, this message translates to:
  /// **'Chapter'**
  String get unitChapter;

  /// No description provided for @unitVolume.
  ///
  /// In en, this message translates to:
  /// **'Volume'**
  String get unitVolume;

  /// No description provided for @unitPage.
  ///
  /// In en, this message translates to:
  /// **'Page'**
  String get unitPage;

  /// No description provided for @unitPart.
  ///
  /// In en, this message translates to:
  /// **'Part'**
  String get unitPart;

  /// No description provided for @unitTrack.
  ///
  /// In en, this message translates to:
  /// **'Track'**
  String get unitTrack;

  /// No description provided for @unitIssue.
  ///
  /// In en, this message translates to:
  /// **'Issue'**
  String get unitIssue;

  /// No description provided for @progressStoppedAt.
  ///
  /// In en, this message translates to:
  /// **'Stopped at'**
  String get progressStoppedAt;

  /// No description provided for @cardLinkCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy card link'**
  String get cardLinkCopy;

  /// No description provided for @cardLinkCopied.
  ///
  /// In en, this message translates to:
  /// **'Card link copied'**
  String get cardLinkCopied;

  /// No description provided for @cardLinkNotFound.
  ///
  /// In en, this message translates to:
  /// **'Card not found'**
  String get cardLinkNotFound;

  /// No description provided for @cardLinkSearchTitle.
  ///
  /// In en, this message translates to:
  /// **'Link a card'**
  String get cardLinkSearchTitle;

  /// No description provided for @cardLinkSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search cards'**
  String get cardLinkSearchHint;

  /// No description provided for @shortcutsDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Keyboard shortcuts'**
  String get shortcutsDialogTitle;

  /// No description provided for @shortcutsGroupNavigation.
  ///
  /// In en, this message translates to:
  /// **'Navigation'**
  String get shortcutsGroupNavigation;

  /// No description provided for @shortcutSwitchTab.
  ///
  /// In en, this message translates to:
  /// **'Switch tab'**
  String get shortcutSwitchTab;

  /// No description provided for @shortcutNextTab.
  ///
  /// In en, this message translates to:
  /// **'Next tab'**
  String get shortcutNextTab;

  /// No description provided for @shortcutPreviousTab.
  ///
  /// In en, this message translates to:
  /// **'Previous tab'**
  String get shortcutPreviousTab;

  /// No description provided for @shortcutThisHelp.
  ///
  /// In en, this message translates to:
  /// **'This help'**
  String get shortcutThisHelp;

  /// No description provided for @shortcutZoomIn.
  ///
  /// In en, this message translates to:
  /// **'Zoom in'**
  String get shortcutZoomIn;

  /// No description provided for @shortcutZoomOut.
  ///
  /// In en, this message translates to:
  /// **'Zoom out'**
  String get shortcutZoomOut;

  /// No description provided for @shortcutZoomReset.
  ///
  /// In en, this message translates to:
  /// **'Reset zoom'**
  String get shortcutZoomReset;

  /// No description provided for @shortcutCreateCollection.
  ///
  /// In en, this message translates to:
  /// **'Create collection'**
  String get shortcutCreateCollection;

  /// No description provided for @shortcutImportCollection.
  ///
  /// In en, this message translates to:
  /// **'Import collection'**
  String get shortcutImportCollection;

  /// No description provided for @shortcutToggleView.
  ///
  /// In en, this message translates to:
  /// **'Toggle view'**
  String get shortcutToggleView;

  /// No description provided for @shortcutDeleteCollection.
  ///
  /// In en, this message translates to:
  /// **'Delete collection'**
  String get shortcutDeleteCollection;

  /// No description provided for @shortcutRenameCollection.
  ///
  /// In en, this message translates to:
  /// **'Rename collection'**
  String get shortcutRenameCollection;

  /// No description provided for @shortcutAddItems.
  ///
  /// In en, this message translates to:
  /// **'Add items'**
  String get shortcutAddItems;

  /// No description provided for @shortcutExportCollection.
  ///
  /// In en, this message translates to:
  /// **'Export collection'**
  String get shortcutExportCollection;

  /// No description provided for @shortcutImportIntoCollection.
  ///
  /// In en, this message translates to:
  /// **'Import into collection'**
  String get shortcutImportIntoCollection;

  /// No description provided for @shortcutToggleBoard.
  ///
  /// In en, this message translates to:
  /// **'Toggle Board/Canvas'**
  String get shortcutToggleBoard;

  /// No description provided for @shortcutDeleteItem.
  ///
  /// In en, this message translates to:
  /// **'Delete item'**
  String get shortcutDeleteItem;

  /// No description provided for @shortcutMoveItem.
  ///
  /// In en, this message translates to:
  /// **'Move item'**
  String get shortcutMoveItem;

  /// No description provided for @shortcutsGroupItemDetail.
  ///
  /// In en, this message translates to:
  /// **'Item detail'**
  String get shortcutsGroupItemDetail;

  /// No description provided for @shortcutLockCanvas.
  ///
  /// In en, this message translates to:
  /// **'Lock/Unlock canvas'**
  String get shortcutLockCanvas;

  /// No description provided for @shortcutMoveToCollection.
  ///
  /// In en, this message translates to:
  /// **'Move to collection'**
  String get shortcutMoveToCollection;

  /// No description provided for @shortcutSetRating.
  ///
  /// In en, this message translates to:
  /// **'Set rating'**
  String get shortcutSetRating;

  /// No description provided for @shortcutResetRating.
  ///
  /// In en, this message translates to:
  /// **'Reset rating'**
  String get shortcutResetRating;

  /// No description provided for @shortcutsGroupTierLists.
  ///
  /// In en, this message translates to:
  /// **'Tier lists'**
  String get shortcutsGroupTierLists;

  /// No description provided for @shortcutCreateTierList.
  ///
  /// In en, this message translates to:
  /// **'Create tier list'**
  String get shortcutCreateTierList;

  /// No description provided for @shortcutOpenTierList.
  ///
  /// In en, this message translates to:
  /// **'Open tier list'**
  String get shortcutOpenTierList;

  /// No description provided for @shortcutDeleteTierList.
  ///
  /// In en, this message translates to:
  /// **'Delete tier list'**
  String get shortcutDeleteTierList;

  /// No description provided for @shortcutsGroupTierList.
  ///
  /// In en, this message translates to:
  /// **'Tier list'**
  String get shortcutsGroupTierList;

  /// No description provided for @shortcutAddItem.
  ///
  /// In en, this message translates to:
  /// **'Add item'**
  String get shortcutAddItem;

  /// No description provided for @shortcutToggleCompleted.
  ///
  /// In en, this message translates to:
  /// **'Show/hide completed'**
  String get shortcutToggleCompleted;

  /// No description provided for @shortcutClearCompleted.
  ///
  /// In en, this message translates to:
  /// **'Clear completed'**
  String get shortcutClearCompleted;

  /// No description provided for @shortcutFocusSearchField.
  ///
  /// In en, this message translates to:
  /// **'Focus search field'**
  String get shortcutFocusSearchField;

  /// No description provided for @debugKeyEvents.
  ///
  /// In en, this message translates to:
  /// **'Button key events'**
  String get debugKeyEvents;

  /// No description provided for @settingsGamepadDebugSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Capture controller button codes'**
  String get settingsGamepadDebugSubtitle;

  /// No description provided for @statsTabTitle.
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get statsTabTitle;

  /// No description provided for @statsPeriodAllTime.
  ///
  /// In en, this message translates to:
  /// **'All time'**
  String get statsPeriodAllTime;

  /// No description provided for @statsLede.
  ///
  /// In en, this message translates to:
  /// **'Total {items} items in your collection'**
  String statsLede(String items);

  /// No description provided for @statsMetricMoviesWatched.
  ///
  /// In en, this message translates to:
  /// **'movies watched'**
  String get statsMetricMoviesWatched;

  /// No description provided for @statsMetricMangaChapters.
  ///
  /// In en, this message translates to:
  /// **'manga chapters'**
  String get statsMetricMangaChapters;

  /// No description provided for @statsMetricBookPages.
  ///
  /// In en, this message translates to:
  /// **'book pages'**
  String get statsMetricBookPages;

  /// No description provided for @statsMetricTracks.
  ///
  /// In en, this message translates to:
  /// **'tracks listened'**
  String get statsMetricTracks;

  /// No description provided for @statsMetricEpisodes.
  ///
  /// In en, this message translates to:
  /// **'episodes'**
  String get statsMetricEpisodes;

  /// No description provided for @statsMetricHours.
  ///
  /// In en, this message translates to:
  /// **'watched & played'**
  String get statsMetricHours;

  /// No description provided for @statsMetricAvgRating.
  ///
  /// In en, this message translates to:
  /// **'average rating'**
  String get statsMetricAvgRating;

  /// No description provided for @statsMetricReplays.
  ///
  /// In en, this message translates to:
  /// **'replays'**
  String get statsMetricReplays;

  /// No description provided for @statsMetricLikedUnits.
  ///
  /// In en, this message translates to:
  /// **'liked episodes'**
  String get statsMetricLikedUnits;

  /// No description provided for @statsHoursBreakdown.
  ///
  /// In en, this message translates to:
  /// **'hours: manual {manual} · trackers {tracker} · estimated {estimated}'**
  String statsHoursBreakdown(String manual, String tracker, String estimated);

  /// No description provided for @statsMonthsTitle.
  ///
  /// In en, this message translates to:
  /// **'Your year, month by month'**
  String get statsMonthsTitle;

  /// No description provided for @statsMonthsTitleAllTime.
  ///
  /// In en, this message translates to:
  /// **'This year, month by month'**
  String get statsMonthsTitleAllTime;

  /// No description provided for @statsMonthsHint.
  ///
  /// In en, this message translates to:
  /// **'cover — the highest rated title of the month'**
  String get statsMonthsHint;

  /// No description provided for @statsPeakLabel.
  ///
  /// In en, this message translates to:
  /// **'peak'**
  String get statsPeakLabel;

  /// No description provided for @statsMonthCounts.
  ///
  /// In en, this message translates to:
  /// **'{items} added · {episodes} ep.'**
  String statsMonthCounts(int items, int episodes);

  /// No description provided for @statsVersusTitle.
  ///
  /// In en, this message translates to:
  /// **'Best and worst'**
  String get statsVersusTitle;

  /// No description provided for @statsVersusHint.
  ///
  /// In en, this message translates to:
  /// **'by your own ratings'**
  String get statsVersusHint;

  /// No description provided for @statsBest.
  ///
  /// In en, this message translates to:
  /// **'Best'**
  String get statsBest;

  /// No description provided for @statsWorst.
  ///
  /// In en, this message translates to:
  /// **'Worst'**
  String get statsWorst;

  /// No description provided for @statsPlatformsSummary.
  ///
  /// In en, this message translates to:
  /// **'{hours} · {games} games'**
  String statsPlatformsSummary(String hours, int games);

  /// No description provided for @statsPlatformNone.
  ///
  /// In en, this message translates to:
  /// **'No platform'**
  String get statsPlatformNone;

  /// No description provided for @statsPlatformsShowAll.
  ///
  /// In en, this message translates to:
  /// **'Show all ({count})'**
  String statsPlatformsShowAll(int count);

  /// No description provided for @statsPlatformsCollapse.
  ///
  /// In en, this message translates to:
  /// **'Collapse'**
  String get statsPlatformsCollapse;

  /// No description provided for @statsHoursUnit.
  ///
  /// In en, this message translates to:
  /// **'h'**
  String get statsHoursUnit;

  /// No description provided for @statsTypesTitle.
  ///
  /// In en, this message translates to:
  /// **'Library by type'**
  String get statsTypesTitle;

  /// No description provided for @statsTypesHint.
  ///
  /// In en, this message translates to:
  /// **'live status breakdown for each media type'**
  String get statsTypesHint;

  /// No description provided for @statsCompletedPercent.
  ///
  /// In en, this message translates to:
  /// **'{percent}% completed'**
  String statsCompletedPercent(int percent);

  /// No description provided for @statsPlatformMostPlayed.
  ///
  /// In en, this message translates to:
  /// **'most played'**
  String get statsPlatformMostPlayed;

  /// No description provided for @statsFormatsHint.
  ///
  /// In en, this message translates to:
  /// **'format comes from the source data'**
  String get statsFormatsHint;

  /// No description provided for @statsSubgenresTitle.
  ///
  /// In en, this message translates to:
  /// **'Subgenres and tags'**
  String get statsSubgenresTitle;

  /// No description provided for @statsSubgenresHint.
  ///
  /// In en, this message translates to:
  /// **'source tags are shown per type'**
  String get statsSubgenresHint;

  /// No description provided for @statsCrowdTitle.
  ///
  /// In en, this message translates to:
  /// **'Me vs the crowd'**
  String get statsCrowdTitle;

  /// No description provided for @statsCrowdHint.
  ///
  /// In en, this message translates to:
  /// **'where my rating differs most from the source'**
  String get statsCrowdHint;

  /// No description provided for @statsCrowdHigher.
  ///
  /// In en, this message translates to:
  /// **'I rate them higher'**
  String get statsCrowdHigher;

  /// No description provided for @statsCrowdLower.
  ///
  /// In en, this message translates to:
  /// **'I rate them lower'**
  String get statsCrowdLower;

  /// No description provided for @statsCrowdMyRating.
  ///
  /// In en, this message translates to:
  /// **'my rating'**
  String get statsCrowdMyRating;

  /// No description provided for @statsCrowdSource.
  ///
  /// In en, this message translates to:
  /// **'source'**
  String get statsCrowdSource;

  /// No description provided for @statsTopTitle.
  ///
  /// In en, this message translates to:
  /// **'Top rated'**
  String get statsTopTitle;

  /// No description provided for @statsTopHint.
  ///
  /// In en, this message translates to:
  /// **'{count} highest rated'**
  String statsTopHint(int count);

  /// No description provided for @statsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No statistics yet'**
  String get statsEmptyTitle;

  /// No description provided for @statsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add items to your library and they will show up here in numbers.'**
  String get statsEmptyBody;

  /// No description provided for @statsExportTitle.
  ///
  /// In en, this message translates to:
  /// **'Export share card'**
  String get statsExportTitle;

  /// No description provided for @statsExportFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the image'**
  String get statsExportFailed;

  /// No description provided for @statsShareTitleYear.
  ///
  /// In en, this message translates to:
  /// **'My {year}'**
  String statsShareTitleYear(int year);

  /// No description provided for @statsShareTitleAllTime.
  ///
  /// In en, this message translates to:
  /// **'My library'**
  String get statsShareTitleAllTime;

  /// No description provided for @statsShareLede.
  ///
  /// In en, this message translates to:
  /// **'{items} items · {completed} completed · {rating} average'**
  String statsShareLede(String items, String completed, String rating);

  /// No description provided for @statsShareBest.
  ///
  /// In en, this message translates to:
  /// **'{title} · {rating} — best of the period'**
  String statsShareBest(String title, String rating);

  /// No description provided for @simklImportTitle.
  ///
  /// In en, this message translates to:
  /// **'Simkl Import'**
  String get simklImportTitle;

  /// No description provided for @settingsSimklImportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Movies, TV shows and anime from your Simkl account'**
  String get settingsSimklImportSubtitle;

  /// No description provided for @simklImportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Connect your Simkl account with a short code — movies, TV shows and anime arrive in one import, together with the episode watch history'**
  String get simklImportSubtitle;

  /// No description provided for @simklClientIdLabel.
  ///
  /// In en, this message translates to:
  /// **'Simkl app key (client_id)'**
  String get simklClientIdLabel;

  /// No description provided for @simklGetClientId.
  ///
  /// In en, this message translates to:
  /// **'Get a client_id at simkl.com'**
  String get simklGetClientId;

  /// No description provided for @simklRememberClientId.
  ///
  /// In en, this message translates to:
  /// **'Remember the app key'**
  String get simklRememberClientId;

  /// No description provided for @simklGetPin.
  ///
  /// In en, this message translates to:
  /// **'Get code'**
  String get simklGetPin;

  /// No description provided for @simklGetNewPin.
  ///
  /// In en, this message translates to:
  /// **'Get a new code'**
  String get simklGetNewPin;

  /// No description provided for @simklPinPrompt.
  ///
  /// In en, this message translates to:
  /// **'Enter this code at simkl.com/pin:'**
  String get simklPinPrompt;

  /// No description provided for @simklPinCopied.
  ///
  /// In en, this message translates to:
  /// **'Code copied'**
  String get simklPinCopied;

  /// No description provided for @simklOpenPinPage.
  ///
  /// In en, this message translates to:
  /// **'Open simkl.com/pin'**
  String get simklOpenPinPage;

  /// No description provided for @simklWaitingConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Waiting for confirmation…'**
  String get simklWaitingConfirmation;

  /// No description provided for @simklPinExpired.
  ///
  /// In en, this message translates to:
  /// **'The code has expired.'**
  String get simklPinExpired;

  /// No description provided for @simklConnectedAs.
  ///
  /// In en, this message translates to:
  /// **'Connected account: {name}'**
  String simklConnectedAs(String name);

  /// No description provided for @simklCheckingAccount.
  ///
  /// In en, this message translates to:
  /// **'Checking account…'**
  String get simklCheckingAccount;

  /// No description provided for @simklRememberToken.
  ///
  /// In en, this message translates to:
  /// **'Stay connected on this device'**
  String get simklRememberToken;

  /// No description provided for @simklRememberTokenSubtitle.
  ///
  /// In en, this message translates to:
  /// **'The access token is stored in settings; uncheck to be asked for a code next time'**
  String get simklRememberTokenSubtitle;

  /// No description provided for @simklDisconnect.
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get simklDisconnect;

  /// No description provided for @simklImportFetching.
  ///
  /// In en, this message translates to:
  /// **'Fetching the Simkl library…'**
  String get simklImportFetching;

  /// No description provided for @simklImportFetchingDetails.
  ///
  /// In en, this message translates to:
  /// **'Fetching details…'**
  String get simklImportFetchingDetails;

  /// No description provided for @simklImportWatchHistory.
  ///
  /// In en, this message translates to:
  /// **'Restoring watch history…'**
  String get simklImportWatchHistory;

  /// No description provided for @simklImportNewCollectionDefault.
  ///
  /// In en, this message translates to:
  /// **'Simkl: {name}'**
  String simklImportNewCollectionDefault(String name);

  /// No description provided for @simklImportModeOverwriteSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Update status, rating and note on existing items'**
  String get simklImportModeOverwriteSubtitle;

  /// No description provided for @simklClientIdRequired.
  ///
  /// In en, this message translates to:
  /// **'The import needs a Simkl app key — enter your client_id'**
  String get simklClientIdRequired;

  /// No description provided for @simklImportRateLimitWait.
  ///
  /// In en, this message translates to:
  /// **'Rate limit reached — retrying in {seconds}s (attempt {attempt}/{max})'**
  String simklImportRateLimitWait(int seconds, int attempt, int max);

  /// No description provided for @searchSourcePodcasts.
  ///
  /// In en, this message translates to:
  /// **'Podcasts'**
  String get searchSourcePodcasts;

  /// No description provided for @searchHintPodcasts.
  ///
  /// In en, this message translates to:
  /// **'Search podcasts...'**
  String get searchHintPodcasts;

  /// No description provided for @podcastSheetEpisodes.
  ///
  /// In en, this message translates to:
  /// **'Episodes'**
  String get podcastSheetEpisodes;

  /// No description provided for @podcastSheetNoEpisodes.
  ///
  /// In en, this message translates to:
  /// **'Episode list unavailable'**
  String get podcastSheetNoEpisodes;

  /// No description provided for @podcastEpisodesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} episodes'**
  String podcastEpisodesCount(int count);

  /// No description provided for @credentialsPodcastIndexSection.
  ///
  /// In en, this message translates to:
  /// **'Podcast Index API'**
  String get credentialsPodcastIndexSection;

  /// No description provided for @credentialsEnterPodcastIndexKey.
  ///
  /// In en, this message translates to:
  /// **'Enter your Podcast Index API key'**
  String get credentialsEnterPodcastIndexKey;

  /// No description provided for @credentialsEnterPodcastIndexSecret.
  ///
  /// In en, this message translates to:
  /// **'Enter your Podcast Index API secret'**
  String get credentialsEnterPodcastIndexSecret;

  /// No description provided for @credentialsPodcastIndexKeyValid.
  ///
  /// In en, this message translates to:
  /// **'Podcast Index keys are valid'**
  String get credentialsPodcastIndexKeyValid;

  /// No description provided for @credentialsPodcastIndexKeyInvalid.
  ///
  /// In en, this message translates to:
  /// **'Podcast Index rejected the keys. Check the pair and the system clock'**
  String get credentialsPodcastIndexKeyInvalid;

  /// No description provided for @welcomeApiPodcastIndexDesc.
  ///
  /// In en, this message translates to:
  /// **'Podcast search and episode tracking. Uses a free key/secret pair from api.podcastindex.org.'**
  String get welcomeApiPodcastIndexDesc;

  /// No description provided for @welcomeSourceDescMusicBrainz.
  ///
  /// In en, this message translates to:
  /// **'Open music encyclopedia: albums, artists and editions. No key needed.'**
  String get welcomeSourceDescMusicBrainz;

  /// No description provided for @welcomeSourceDescPodcastIndex.
  ///
  /// In en, this message translates to:
  /// **'Open podcast catalog with episode-level tracking. Free key/secret pair.'**
  String get welcomeSourceDescPodcastIndex;

  /// No description provided for @creditsPodcastIndexAttribution.
  ///
  /// In en, this message translates to:
  /// **'Podcast data from Podcast Index.'**
  String get creditsPodcastIndexAttribution;

  /// No description provided for @credentialsApiSecret.
  ///
  /// In en, this message translates to:
  /// **'API Secret'**
  String get credentialsApiSecret;

  /// No description provided for @markAllListened.
  ///
  /// In en, this message translates to:
  /// **'Mark all listened'**
  String get markAllListened;

  /// No description provided for @importStageReading.
  ///
  /// In en, this message translates to:
  /// **'Reading file...'**
  String get importStageReading;

  /// No description provided for @importStageFetchingGames.
  ///
  /// In en, this message translates to:
  /// **'Fetching game data...'**
  String get importStageFetchingGames;

  /// No description provided for @importStageFetchingMovies.
  ///
  /// In en, this message translates to:
  /// **'Fetching movie data...'**
  String get importStageFetchingMovies;

  /// No description provided for @importStageFetchingTvShows.
  ///
  /// In en, this message translates to:
  /// **'Fetching TV show data...'**
  String get importStageFetchingTvShows;

  /// No description provided for @importStageFetchingVisualNovels.
  ///
  /// In en, this message translates to:
  /// **'Fetching visual novel data...'**
  String get importStageFetchingVisualNovels;

  /// No description provided for @importStageFetchingManga.
  ///
  /// In en, this message translates to:
  /// **'Fetching manga data...'**
  String get importStageFetchingManga;

  /// No description provided for @importStageFetchingAnime.
  ///
  /// In en, this message translates to:
  /// **'Fetching anime data...'**
  String get importStageFetchingAnime;

  /// No description provided for @importStageFetchingBooks.
  ///
  /// In en, this message translates to:
  /// **'Fetching book data...'**
  String get importStageFetchingBooks;

  /// No description provided for @importStageCachingMedia.
  ///
  /// In en, this message translates to:
  /// **'Caching media...'**
  String get importStageCachingMedia;

  /// No description provided for @importStageCreatingCollection.
  ///
  /// In en, this message translates to:
  /// **'Creating collection...'**
  String get importStageCreatingCollection;

  /// No description provided for @importStageResolvingTitles.
  ///
  /// In en, this message translates to:
  /// **'Looking up sources...'**
  String get importStageResolvingTitles;

  /// No description provided for @importStageAddingItems.
  ///
  /// In en, this message translates to:
  /// **'Adding items...'**
  String get importStageAddingItems;

  /// No description provided for @importStageImportingCanvas.
  ///
  /// In en, this message translates to:
  /// **'Importing board...'**
  String get importStageImportingCanvas;

  /// No description provided for @importStageRestoringMedia.
  ///
  /// In en, this message translates to:
  /// **'Restoring media data...'**
  String get importStageRestoringMedia;

  /// No description provided for @importStageImportingImages.
  ///
  /// In en, this message translates to:
  /// **'Restoring images...'**
  String get importStageImportingImages;

  /// No description provided for @importStageCompleted.
  ///
  /// In en, this message translates to:
  /// **'Import completed'**
  String get importStageCompleted;

  /// No description provided for @importBreadcrumb.
  ///
  /// In en, this message translates to:
  /// **'{title} → {source}'**
  String importBreadcrumb(String title, String source);

  /// No description provided for @importTallies.
  ///
  /// In en, this message translates to:
  /// **'Found {found} · Custom cards {custom} · Ambiguous {ambiguous}'**
  String importTallies(int found, int custom, int ambiguous);

  /// No description provided for @importStageFetchingAudio.
  ///
  /// In en, this message translates to:
  /// **'Fetching audio data...'**
  String get importStageFetchingAudio;

  /// No description provided for @refreshTallies.
  ///
  /// In en, this message translates to:
  /// **'Updated {updated} · Not found {notFound} · Errors {failed} · Skipped {skipped}'**
  String refreshTallies(int updated, int notFound, int failed, int skipped);

  /// No description provided for @bulkRefreshConfirm.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Refresh 1 item from its source?} other{Refresh {count} items from their sources?}}'**
  String bulkRefreshConfirm(int count);

  /// No description provided for @bulkRefreshSkippedNote.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 selected item has no source and will be skipped.} other{{count} selected items have no source and will be skipped.}}'**
  String bulkRefreshSkippedNote(int count);

  /// No description provided for @bulkRefreshStart.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get bulkRefreshStart;

  /// No description provided for @bulkRefreshProblems.
  ///
  /// In en, this message translates to:
  /// **'Not refreshed'**
  String get bulkRefreshProblems;

  /// No description provided for @stop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get stop;

  /// No description provided for @customImportResolveTitle.
  ///
  /// In en, this message translates to:
  /// **'Look up cards in sources'**
  String get customImportResolveTitle;

  /// No description provided for @customImportResolveHint.
  ///
  /// In en, this message translates to:
  /// **'Searches each row by title in the sources of its type (TMDB, IGDB, Kitsu and others). Exactly one match becomes a real card, otherwise a custom card is created. Custom and audio rows are never looked up.'**
  String get customImportResolveHint;

  /// No description provided for @importResultUnresolved.
  ///
  /// In en, this message translates to:
  /// **'Several records matched, kept as custom cards'**
  String get importResultUnresolved;

  /// No description provided for @importResultUnresolvedCopied.
  ///
  /// In en, this message translates to:
  /// **'Titles copied'**
  String get importResultUnresolvedCopied;

  /// No description provided for @collectionImportPickSource.
  ///
  /// In en, this message translates to:
  /// **'Import into collection'**
  String get collectionImportPickSource;

  /// No description provided for @collectionImportFromFile.
  ///
  /// In en, this message translates to:
  /// **'From a collection file'**
  String get collectionImportFromFile;

  /// No description provided for @collectionImportLastRun.
  ///
  /// In en, this message translates to:
  /// **'Last run {date}'**
  String collectionImportLastRun(String date);

  /// No description provided for @collectionImportRerunTitle.
  ///
  /// In en, this message translates to:
  /// **'Run {source} import again?'**
  String collectionImportRerunTitle(String source);

  /// No description provided for @collectionImportRerunMessage.
  ///
  /// In en, this message translates to:
  /// **'New items from {source} are added to “{collection}” with the same settings as last time.'**
  String collectionImportRerunMessage(String source, String collection);

  /// No description provided for @collectionImportRun.
  ///
  /// In en, this message translates to:
  /// **'Run'**
  String get collectionImportRun;

  /// No description provided for @collectionImportSynced.
  ///
  /// In en, this message translates to:
  /// **'{source} synced: {count} new'**
  String collectionImportSynced(String source, int count);

  /// No description provided for @completeEpisodesTitle.
  ///
  /// In en, this message translates to:
  /// **'Not every episode is watched'**
  String get completeEpisodesTitle;

  /// No description provided for @completeEpisodesBody.
  ///
  /// In en, this message translates to:
  /// **'Some episodes are not marked as watched. What should happen to them?'**
  String get completeEpisodesBody;

  /// No description provided for @completeEpisodesMarkRest.
  ///
  /// In en, this message translates to:
  /// **'Mark the rest as watched today'**
  String get completeEpisodesMarkRest;

  /// No description provided for @completeEpisodesKeep.
  ///
  /// In en, this message translates to:
  /// **'Complete without marking'**
  String get completeEpisodesKeep;

  /// No description provided for @clearEpisodesTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove episode marks?'**
  String get clearEpisodesTitle;

  /// No description provided for @clearEpisodesBody.
  ///
  /// In en, this message translates to:
  /// **'Some episodes are marked as watched. Their watch dates feed your statistics.'**
  String get clearEpisodesBody;

  /// No description provided for @clearEpisodesRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove marks'**
  String get clearEpisodesRemove;

  /// No description provided for @clearEpisodesKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep marks'**
  String get clearEpisodesKeep;
}

class _SDelegate extends LocalizationsDelegate<S> {
  const _SDelegate();

  @override
  Future<S> load(Locale locale) {
    return SynchronousFuture<S>(lookupS(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'en',
    'es',
    'fr',
    'pt',
    'ru',
    'zh',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_SDelegate old) => false;
}

S lookupS(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return SEn();
    case 'es':
      return SEs();
    case 'fr':
      return SFr();
    case 'pt':
      return SPt();
    case 'ru':
      return SRu();
    case 'zh':
      return SZh();
  }

  throw FlutterError(
    'S.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
