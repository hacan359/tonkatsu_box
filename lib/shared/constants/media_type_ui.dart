import 'package:core/models/media_type.dart';

import '../../l10n/app_localizations.dart';

/// Presentation extras for [MediaType].
extension MediaTypeUi on MediaType {
  /// Plural label ("Games", "TV Shows"); invariant types reuse the singular.
  String localizedPluralLabel(S l) {
    switch (this) {
      case MediaType.game:
        return l.collectionFilterGames;
      case MediaType.movie:
        return l.collectionFilterMovies;
      case MediaType.tvShow:
        return l.collectionFilterTvShows;
      case MediaType.visualNovel:
        return l.collectionFilterVisualNovels;
      case MediaType.book:
        return l.collectionFilterBooks;
      default:
        return localizedLabel(l);
    }
  }

  /// Role of the people a custom card lists, by the type the card poses as:
  /// one free list stands in for a game's developers or a movie's directors.
  String localizedCreatorRole(S l) {
    switch (this) {
      case MediaType.game:
      case MediaType.visualNovel:
        return l.creatorDeveloper;
      case MediaType.movie:
      case MediaType.animation:
        return l.creatorDirector;
      case MediaType.tvShow:
        return l.creatorCreator;
      case MediaType.anime:
        return l.creatorStudio;
      case MediaType.manga:
      case MediaType.book:
      case MediaType.audio:
      case MediaType.custom:
        return l.creatorAuthor;
    }
  }

  /// Example for the field [localizedCreatorRole] labels: studios are
  /// companies, every other role is filled with people.
  String localizedCreatorHint(S l) => this == MediaType.anime
      ? l.customItemStudiosHint
      : l.customItemAuthorsHint;

  String localizedLabel(S l) {
    switch (this) {
      case MediaType.game:
        return l.mediaTypeGame;
      case MediaType.movie:
        return l.mediaTypeMovie;
      case MediaType.tvShow:
        return l.mediaTypeTvShow;
      case MediaType.animation:
        return l.mediaTypeAnimation;
      case MediaType.visualNovel:
        return l.mediaTypeVisualNovel;
      case MediaType.manga:
        return l.mediaTypeManga;
      case MediaType.anime:
        return l.mediaTypeAnime;
      case MediaType.book:
        return l.mediaTypeBook;
      case MediaType.audio:
        return l.mediaTypeAudio;
      case MediaType.custom:
        return l.mediaTypeCustom;
    }
  }
}
