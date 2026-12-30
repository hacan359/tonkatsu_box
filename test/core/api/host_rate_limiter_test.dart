import 'package:flutter_test/flutter_test.dart';
import 'package:tonkatsu_box/core/api/host_rate_limiter.dart';

void main() {
  group('HostRateLimiter', () {
    test('spaces acquisitions by at least the gap', () async {
      final HostRateLimiter limiter = HostRateLimiter(
        const HostPacing(Duration(milliseconds: 60)),
      );
      final List<DateTime> starts = <DateTime>[];

      await Future.wait(<Future<void>>[
        for (int i = 0; i < 4; i++)
          limiter.acquire().then((_) => starts.add(DateTime.now())),
      ]);

      expect(starts, hasLength(4));
      for (int i = 1; i < starts.length; i++) {
        final Duration gap = starts[i].difference(starts[i - 1]);
        // Timers may fire a hair early; 5ms of slack avoids flakes.
        expect(
          gap,
          greaterThanOrEqualTo(const Duration(milliseconds: 55)),
          reason: 'gap between request ${i - 1} and $i was $gap',
        );
      }
    });

    test('keeps FIFO order under concurrency', () async {
      final HostRateLimiter limiter = HostRateLimiter(
        const HostPacing(Duration(milliseconds: 10)),
      );
      final List<int> order = <int>[];

      await Future.wait(<Future<void>>[
        for (int i = 0; i < 6; i++) limiter.acquire().then((_) => order.add(i)),
      ]);

      expect(order, <int>[0, 1, 2, 3, 4, 5]);
    });

    test('an idle period does not delay the next request', () async {
      final HostRateLimiter limiter = HostRateLimiter(
        const HostPacing(Duration(milliseconds: 30)),
      );

      await limiter.acquire();
      await Future<void>.delayed(const Duration(milliseconds: 60));

      final Stopwatch watch = Stopwatch()..start();
      await limiter.acquire();
      watch.stop();

      expect(watch.elapsed, lessThan(const Duration(milliseconds: 20)));
    });

    test('holds a start past the quota until the window frees', () async {
      final HostRateLimiter limiter = HostRateLimiter(
        const HostPacing(
          Duration.zero,
          maxPerWindow: 3,
          window: Duration(milliseconds: 120),
        ),
      );
      final List<DateTime> starts = <DateTime>[];

      await Future.wait(<Future<void>>[
        for (int i = 0; i < 5; i++)
          limiter.acquire().then((_) => starts.add(DateTime.now())),
      ]);

      // The first three ride the quota as a burst.
      expect(
        starts[2].difference(starts[0]),
        lessThan(const Duration(milliseconds: 60)),
      );
      // Any `quota + 1` consecutive starts span at least one window.
      for (int i = 3; i < starts.length; i++) {
        expect(
          starts[i].difference(starts[i - 3]),
          greaterThanOrEqualTo(const Duration(milliseconds: 115)),
          reason: 'start $i came too soon after start ${i - 3}',
        );
      }
    });

    test('a spent quota still honours the gap', () async {
      final HostRateLimiter limiter = HostRateLimiter(
        const HostPacing(
          Duration(milliseconds: 60),
          maxPerWindow: 2,
          window: Duration(milliseconds: 10),
        ),
      );
      final List<DateTime> starts = <DateTime>[];

      await Future.wait(<Future<void>>[
        for (int i = 0; i < 3; i++)
          limiter.acquire().then((_) => starts.add(DateTime.now())),
      ]);

      expect(
        starts[2].difference(starts[1]),
        greaterThanOrEqualTo(const Duration(milliseconds: 55)),
      );
    });

    test('a quota left unspent does not delay a start', () async {
      final HostRateLimiter limiter = HostRateLimiter(
        const HostPacing(
          Duration.zero,
          maxPerWindow: 3,
          window: Duration(seconds: 5),
        ),
      );

      final Stopwatch watch = Stopwatch()..start();
      await limiter.acquire();
      await limiter.acquire();
      await limiter.acquire();
      watch.stop();

      expect(watch.elapsed, lessThan(const Duration(milliseconds: 50)));
    });
  });

  group('limiterForHost', () {
    test('returns a limiter only for configured hosts', () {
      expect(limiterForHost('musicbrainz.org'), isNotNull);
      expect(limiterForHost('MUSICBRAINZ.ORG'), isNotNull);
      expect(limiterForHost('coverartarchive.org'), isNotNull);
      expect(limiterForHost('api.listenbrainz.org'), isNull);
    });

    test('paces the published limits of IGDB and AniList', () {
      expect(limiterForHost('api.igdb.com'), isNotNull);
      expect(limiterForHost('api.igdb.com')?.pacing.maxPerWindow, isNull);
      final HostRateLimiter? aniList = limiterForHost('graphql.anilist.co');
      expect(aniList, isNotNull);
      // AniList reports 30 a minute; the quota must stay under it.
      expect(aniList?.pacing.maxPerWindow, lessThan(30));
      expect(aniList?.pacing.window, const Duration(minutes: 1));
      // TMDB has no published gap; its 429s are retried instead.
      expect(limiterForHost('api.themoviedb.org'), isNull);
    });

    test('returns the same shared instance per host', () {
      expect(
        identical(
          limiterForHost('musicbrainz.org'),
          limiterForHost('musicbrainz.org'),
        ),
        isTrue,
      );
    });
  });
}
