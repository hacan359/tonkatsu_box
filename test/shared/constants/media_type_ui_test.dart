import 'package:core/models/media_type.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tonkatsu_box/l10n/app_localizations.dart';
import 'package:tonkatsu_box/l10n/app_localizations_en.dart';
import 'package:tonkatsu_box/shared/constants/media_type_ui.dart';

void main() {
  final S l = SEn();

  group('MediaTypeUi', () {
    group('localizedCreatorRole', () {
      test('should name developers for games and visual novels', () {
        expect(MediaType.game.localizedCreatorRole(l), l.creatorDeveloper);
        expect(
          MediaType.visualNovel.localizedCreatorRole(l),
          l.creatorDeveloper,
        );
      });

      test('should name directors for movies and animation', () {
        expect(MediaType.movie.localizedCreatorRole(l), l.creatorDirector);
        expect(MediaType.animation.localizedCreatorRole(l), l.creatorDirector);
      });

      test('should name creators for TV shows', () {
        expect(MediaType.tvShow.localizedCreatorRole(l), l.creatorCreator);
      });

      test('should name the studio for anime', () {
        expect(MediaType.anime.localizedCreatorRole(l), l.creatorStudio);
      });

      test('should fall back to authors for the other types', () {
        for (final MediaType type in <MediaType>[
          MediaType.manga,
          MediaType.book,
          MediaType.audio,
          MediaType.custom,
        ]) {
          expect(
            type.localizedCreatorRole(l),
            l.creatorAuthor,
            reason: type.name,
          );
        }
      });
    });

    group('localizedCreatorHint', () {
      test('should give a studio example for anime', () {
        expect(
          MediaType.anime.localizedCreatorHint(l),
          l.customItemStudiosHint,
        );
      });

      test('should give a people example for every other type', () {
        for (final MediaType type in MediaType.values) {
          if (type == MediaType.anime) continue;
          expect(
            type.localizedCreatorHint(l),
            l.customItemAuthorsHint,
            reason: type.name,
          );
        }
      });
    });
  });
}
