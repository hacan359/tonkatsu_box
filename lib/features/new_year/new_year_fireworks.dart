import 'dart:async';
import 'dart:math';

import 'package:core/models/collection_item.dart';
import 'package:core/models/media_type.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../shared/constants/media_type_theme.dart';
import '../../shared/theme/app_colors.dart';
import '../../shared/theme/app_spacing.dart';
import '../../shared/theme/app_typography.dart';
import '../collections/widgets/collection_table/cells/thumbnail_cell.dart';

const int kNewYearCoversPerBurst = 14;

/// Fireworks whose sparks are the user's own covers. Bursts walk [covers] in
/// order and wrap around, so a long enough look shows the whole library.
class NewYearFireworks extends StatefulWidget {
  const NewYearFireworks({required this.covers, this.random, super.key});

  /// Empty for a library without covers: bursts then throw media-type tiles.
  final List<CollectionItem> covers;
  final Random? random;

  @override
  State<NewYearFireworks> createState() => _NewYearFireworksState();
}

class _NewYearFireworksState extends State<NewYearFireworks>
    with SingleTickerProviderStateMixin {
  // Uneven gaps read as a live show; an even beat reads as a loop.
  static const int _minGapMs = 220;
  static const int _maxGapMs = 1100;
  // Caps the images on screen at what a phone draws without dropping frames.
  static const int _maxBursts = 5;
  static const double _minBurstScale = 0.7;
  static const double _maxBurstScale = 1.25;
  static const double _greetingFontSize = 40;
  static const double _greetingGlow = 24;

  late final Random _random = widget.random ?? Random();
  late final AnimationController _greeting = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..forward();
  final List<_BurstSpec> _bursts = <_BurstSpec>[];
  Timer? _spawner;
  int _nextCover = 0;
  int _nextId = 0;

  @override
  void initState() {
    super.initState();
    _spawn();
    _scheduleNext();
  }

  void _scheduleNext() {
    final int gap = _minGapMs + _random.nextInt(_maxGapMs - _minGapMs);
    _spawner = Timer(Duration(milliseconds: gap), () {
      if (_bursts.length < _maxBursts) _spawn();
      _scheduleNext();
    });
  }

  @override
  void dispose() {
    _spawner?.cancel();
    _greeting.dispose();
    super.dispose();
  }

  List<Color> get _palette => <Color>[
    AppColors.ratingGold,
    AppColors.favorite,
    AppColors.brand,
    AppColors.gameAccent,
    AppColors.movieAccent,
    AppColors.animeAccent,
    AppColors.mangaAccent,
  ];

  void _spawn() {
    final List<CollectionItem> covers = widget.covers;
    final List<Color> palette = _palette;
    setState(() {
      _bursts.add(
        _BurstSpec(
          id: _nextId++,
          // Kept off the edges and out of the bottom, where sparks fall.
          origin: Offset(
            0.15 + 0.7 * _random.nextDouble(),
            0.15 + 0.4 * _random.nextDouble(),
          ),
          color: palette[_random.nextInt(palette.length)],
          scale:
              _minBurstScale +
              (_maxBurstScale - _minBurstScale) * _random.nextDouble(),
          seed: _random.nextInt(1 << 31),
          covers: <CollectionItem?>[
            for (int i = 0; i < kNewYearCoversPerBurst; i++)
              covers.isEmpty ? null : covers[_nextCover++ % covers.length],
          ],
        ),
      );
    });
  }

  void _remove(int id) {
    if (!mounted) return;
    setState(() => _bursts.removeWhere((_BurstSpec b) => b.id == id));
  }

  @override
  Widget build(BuildContext context) {
    // A dialog route has no Material above it; bare Text would draw the
    // debug underline.
    return Material(
      type: MaterialType.transparency,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => Navigator.of(context).pop(),
        child: Stack(
          children: <Widget>[
            for (final _BurstSpec burst in _bursts)
              Positioned.fill(
                child: RepaintBoundary(
                  child: _Burst(
                    key: ValueKey<int>(burst.id),
                    spec: burst,
                    onDone: () => _remove(burst.id),
                  ),
                ),
              ),
            Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: FadeTransition(
                  opacity: _greeting,
                  child: Text(
                    S.of(context).newYearGreeting,
                    textAlign: TextAlign.center,
                    style: AppTypography.h1.copyWith(
                      fontSize: _greetingFontSize,
                      color: AppColors.onOverlay,
                      shadows: <Shadow>[
                        Shadow(
                          color: AppColors.ratingGold,
                          blurRadius: _greetingGlow,
                        ),
                        Shadow(color: AppColors.shadow, blurRadius: 4),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BurstSpec {
  const _BurstSpec({
    required this.id,
    required this.origin,
    required this.color,
    required this.scale,
    required this.seed,
    required this.covers,
  });

  final int id;

  /// Burst point as a fraction of the screen.
  final Offset origin;
  final Color color;

  /// Size of this burst against the usual one.
  final double scale;
  final int seed;
  final List<CollectionItem?> covers;
}

/// Flight of one cover, fixed at launch so it does not jitter per frame.
class _Flight {
  const _Flight({
    required this.direction,
    required this.reach,
    required this.spin,
    required this.life,
  });

  final Offset direction;
  final double reach;
  final double spin;

  /// Share of the explosion this piece lasts: uneven, so a burst thins out
  /// instead of vanishing in one frame.
  final double life;
}

/// Shared by the covers and the sparks so both leave from the same point at
/// the same moment.
abstract final class _BurstMotion {
  /// Share of the timeline the rocket spends climbing.
  static const double launch = 0.15;
  static const double reachOfShortestSide = 0.3;
  static const double fall = 0.45;

  /// Progress of the explosion alone, negative while the rocket climbs.
  static double explosion(double t) => (t - launch) / (1 - launch);

  static Offset offset(_Flight flight, double p, double reach) {
    final double out = Curves.easeOutCubic.transform(p);
    return flight.direction * (reach * flight.reach * out) +
        Offset(0, reach * fall * p * p);
  }
}

class _Burst extends StatefulWidget {
  const _Burst({required this.spec, required this.onDone, super.key});

  final _BurstSpec spec;
  final VoidCallback onDone;

  @override
  State<_Burst> createState() => _BurstState();
}

class _BurstState extends State<_Burst> with SingleTickerProviderStateMixin {
  static const double _coverWidth = 46;
  static const double _coverHeight = 64;
  static const double _coverRadius = 5;
  static const double _maxSpin = 0.9;
  static const int _sparkCount = 30;
  // The cover pops out fast and shrinks away over the second half of its
  // life; scaling instead of fading keeps it off the saveLayer path.
  static const double _popIn = 8;
  static const double _shrinkFrom = 0.5;
  static const double _minCoverLife = 0.6;

  late final AnimationController _controller =
      AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 3600),
        )
        ..addStatusListener((AnimationStatus status) {
          if (status == AnimationStatus.completed) widget.onDone();
        })
        ..forward();

  late final List<_Flight> _coverFlights;
  late final List<_Flight> _sparkFlights;
  late final List<Widget> _tiles;

  @override
  void initState() {
    super.initState();
    final Random random = Random(widget.spec.seed);
    final int count = widget.spec.covers.length;
    _coverFlights = <_Flight>[
      for (int i = 0; i < count; i++)
        _flight(
          random,
          (i + random.nextDouble() * 0.6) / count,
          0.55,
          minLife: _minCoverLife,
        ),
    ];
    _sparkFlights = <_Flight>[
      for (int i = 0; i < _sparkCount; i++)
        _flight(random, random.nextDouble(), 0.3, stretch: 1.3),
    ];
    _tiles = <Widget>[
      for (int i = 0; i < count; i++) _tile(widget.spec.covers[i], i),
    ];
  }

  _Flight _flight(
    Random random,
    double turn,
    double minReach, {
    double stretch = 1,
    double minLife = 1,
  }) {
    final double angle = turn * 2 * pi;
    return _Flight(
      direction: Offset(cos(angle), sin(angle)),
      reach: (minReach + (1 - minReach) * random.nextDouble()) * stretch,
      spin: (random.nextDouble() * 2 - 1) * _maxSpin,
      life: minLife + (1 - minLife) * random.nextDouble(),
    );
  }

  Widget _tile(CollectionItem? item, int index) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(_coverRadius),
        boxShadow: <BoxShadow>[
          BoxShadow(color: AppColors.shadow, blurRadius: 8),
        ],
      ),
      child: item == null
          ? _PlaceholderTile(
              type: MediaType.values[index % MediaType.values.length],
              width: _coverWidth,
              height: _coverHeight,
              radius: _coverRadius,
            )
          : ThumbnailCell(
              item: item,
              width: _coverWidth,
              height: _coverHeight,
              radius: _coverRadius,
            ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final Size size = constraints.biggest;
        final Offset origin = Offset(
          widget.spec.origin.dx * size.width,
          widget.spec.origin.dy * size.height,
        );
        final double reach =
            size.shortestSide *
            _BurstMotion.reachOfShortestSide *
            widget.spec.scale;
        return AnimatedBuilder(
          animation: _controller,
          builder: (BuildContext context, _) {
            final double p = _BurstMotion.explosion(_controller.value);
            return Stack(
              clipBehavior: Clip.none,
              children: <Widget>[
                Positioned.fill(
                  child: CustomPaint(
                    painter: _SparkPainter(
                      t: _controller.value,
                      origin: origin,
                      reach: reach,
                      color: widget.spec.color,
                      flights: _sparkFlights,
                    ),
                  ),
                ),
                if (p > 0)
                  for (int i = 0; i < _tiles.length; i++)
                    if (p < _coverFlights[i].life)
                      _positioned(i, p, origin, reach),
              ],
            );
          },
        );
      },
    );
  }

  Widget _positioned(int i, double p, Offset origin, double reach) {
    final _Flight flight = _coverFlights[i];
    final Offset at = origin + _BurstMotion.offset(flight, p, reach);
    final double age = p / flight.life;
    final double shrink = age < _shrinkFrom
        ? 1
        : 1 -
              Curves.easeInOutCubic.transform(
                (age - _shrinkFrom) / (1 - _shrinkFrom),
              );
    return Positioned(
      left: at.dx - _coverWidth / 2,
      top: at.dy - _coverHeight / 2,
      child: Transform.rotate(
        angle: flight.spin * p,
        child: Transform.scale(
          scale: min(1, p * _popIn) * shrink,
          child: _tiles[i],
        ),
      ),
    );
  }
}

class _SparkPainter extends CustomPainter {
  const _SparkPainter({
    required this.t,
    required this.origin,
    required this.reach,
    required this.color,
    required this.flights,
  });

  final double t;
  final Offset origin;
  final double reach;
  final Color color;
  final List<_Flight> flights;

  static const double _trailLength = 46;
  static const double _trailWidth = 2.5;
  static const double _sparkRadius = 2.2;
  static const double _glowRadius = 6;
  static const double _glowAlpha = 0.25;

  @override
  void paint(Canvas canvas, Size size) {
    final double p = _BurstMotion.explosion(t);
    if (p <= 0) {
      final double climb = Curves.easeOut.transform(t / _BurstMotion.launch);
      final double y = size.height + (origin.dy - size.height) * climb;
      canvas.drawLine(
        Offset(origin.dx, y + _trailLength),
        Offset(origin.dx, y),
        Paint()
          ..color = color
          ..strokeWidth = _trailWidth
          ..strokeCap = StrokeCap.round,
      );
      return;
    }
    final double alpha = pow(1 - p, 1.5).toDouble();
    final Paint core = Paint()..color = color.withValues(alpha: alpha);
    final Paint glow = Paint()
      ..color = color.withValues(alpha: alpha * _glowAlpha);
    for (final _Flight flight in flights) {
      final Offset at = origin + _BurstMotion.offset(flight, p, reach);
      canvas.drawCircle(at, _glowRadius, glow);
      canvas.drawCircle(at, _sparkRadius, core);
    }
  }

  @override
  bool shouldRepaint(_SparkPainter old) => old.t != t || old.origin != origin;
}

class _PlaceholderTile extends StatelessWidget {
  const _PlaceholderTile({
    required this.type,
    required this.width,
    required this.height,
    required this.radius,
  });

  final MediaType type;
  final double width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final Color accent = MediaTypeTheme.colorFor(type);
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Color.alphaBlend(accent.withAlpha(90), AppColors.surface),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: accent),
      ),
      child: Icon(MediaTypeTheme.iconFor(type), color: accent),
    );
  }
}
