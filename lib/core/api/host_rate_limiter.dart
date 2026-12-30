import 'dart:async';
import 'dart:collection';

import 'package:dio/dio.dart';

/// How one host is paced: starts at least [minGap] apart and, where the host
/// counts requests per window, no more than [maxPerWindow] in any [window].
class HostPacing {
  const HostPacing(
    this.minGap, {
    this.maxPerWindow,
    this.window = const Duration(minutes: 1),
  });

  final Duration minGap;
  final int? maxPerWindow;
  final Duration window;
}

/// MusicBrainz allows one request per second per client and silently throttles
/// offenders instead of returning 503 — the gap has headroom on purpose.
const Map<String, HostPacing> kHostPacing = <String, HostPacing>{
  'musicbrainz.org': HostPacing(Duration(milliseconds: 1100)),
  // Cover Art Archive tolerates images better than lookups, but a 40-cover
  // burst from a fresh grid still trips it — pace the background refills.
  'coverartarchive.org': HostPacing(Duration(milliseconds: 300)),
  // IGDB: 4 requests per second per client id.
  'api.igdb.com': HostPacing(Duration(milliseconds: 260)),
  // AniList answers `X-RateLimit-Limit: 30` per minute; a plain 2 s gap would
  // slow every screen, so only a sustained run is held to the quota.
  'graphql.anilist.co': HostPacing(
    Duration(milliseconds: 700),
    maxPerWindow: 28,
  ),
};

/// Serialises requests to one host: starts stay in FIFO order, at least the
/// pacing's gap apart and within its window quota. Responses are not awaited.
class HostRateLimiter {
  HostRateLimiter(this.pacing);

  final HostPacing pacing;

  Future<void> _tail = Future<void>.value();
  DateTime _nextAllowed = DateTime.fromMillisecondsSinceEpoch(0);

  // The last `maxPerWindow` starts, oldest first.
  final Queue<DateTime> _recentStarts = Queue<DateTime>();

  Future<void> acquire() {
    final Future<void> slot = _tail.then((_) async {
      final Duration wait = _earliestStart().difference(DateTime.now());
      if (wait > Duration.zero) {
        await Future<void>.delayed(wait);
      }
      final DateTime now = DateTime.now();
      _nextAllowed = now.add(pacing.minGap);
      _recordStart(now);
    });
    _tail = slot;
    return slot;
  }

  DateTime _earliestStart() {
    final int? quota = pacing.maxPerWindow;
    if (quota == null || _recentStarts.length < quota) return _nextAllowed;
    // The quota is spent until its oldest start leaves the window.
    final DateTime windowFrees = _recentStarts.first.add(pacing.window);
    return windowFrees.isAfter(_nextAllowed) ? windowFrees : _nextAllowed;
  }

  void _recordStart(DateTime start) {
    final int? quota = pacing.maxPerWindow;
    if (quota == null) return;
    _recentStarts.addLast(start);
    while (_recentStarts.length > quota) {
      _recentStarts.removeFirst();
    }
  }
}

// One queue per host per process, shared by every Dio instance — per-client
// queues would multiply the allowed rate by the number of clients.
final Map<String, HostRateLimiter> _limiters = <String, HostRateLimiter>{};

HostRateLimiter? limiterForHost(String host) {
  final String key = host.toLowerCase();
  final HostPacing? pacing = kHostPacing[key];
  if (pacing == null) return null;
  return _limiters.putIfAbsent(key, () => HostRateLimiter(pacing));
}

/// Holds a request until its host's queue frees a slot. Must sit before the
/// web proxy rewrite so it keys on the real upstream host.
class HostRateLimitInterceptor extends Interceptor {
  HostRateLimitInterceptor({HostRateLimiter? Function(String host)? resolve})
    : _resolve = resolve ?? limiterForHost;

  final HostRateLimiter? Function(String host) _resolve;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final HostRateLimiter? limiter = _resolve(options.uri.host);
    if (limiter == null) {
      handler.next(options);
      return;
    }
    unawaited(
      limiter.acquire().then((_) {
        // A throw past this point would otherwise become an unhandled zone
        // error and leave the request permanently unsettled.
        try {
          handler.next(options);
        } on Object catch (e, s) {
          handler.reject(
            DioException(requestOptions: options, error: e, stackTrace: s),
          );
        }
      }),
    );
  }
}
