/// ZaraAlive: the living Zara. She is not an animation file; she is
/// the separated layers of mascot-standard (body base, head, ears,
/// tail, eyelids, plus mirror and medication overlays drawn in the
/// same flat canon style) stacked and moved a little by code.
///
/// Motion rules, in order:
/// * Calm first. This is a health app, not a game: a slow breath, a
///   blink every few seconds, an occasional ear twitch, a slow tail
///   sway, all small. The ambient program runs for about 40 seconds
///   after Zara appears or her inputs change, then she settles to
///   stillness until the next change (a bounded program also keeps
///   her friendly to surfaces that pump until settled).
/// * Rest preempts. When [mood] is [ZaraMood.rest] she is eyes
///   closed and head lowered for as long as it lasts.
/// * Reduced motion is a first-class state: when the platform asks
///   for reduced motion (or a caller forces it), no controller ever
///   runs and she renders once, fully static, mirror overlays and
///   all.
/// * If any base layer asset is missing, she falls back to the
///   app's static mascot art (ZebraMascot) instead of breaking. A
///   missing overlay hides just that overlay.
/// * Under the Clinical Clean theme she does not appear at all,
///   exactly like ZebraMascot: that theme carries no mascot.
///
/// She never speaks in v1 (no text of her own); every surface that
/// hosts her keeps its own words as the source of truth, and her
/// semantics label is a companion description, never the only signal.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/a11y.dart';
import '../l10n/app_language.dart';
import '../theme.dart';
import 'zara_mirror.dart';
import 'zebra_mascot.dart';

class ZaraAlive extends StatefulWidget {
  const ZaraAlive({
    super.key,
    this.size = 120,
    this.mood = ZaraMood.idle,
    this.symptoms = const {},
    this.symptomLabels = const [],
    this.severity = 3,
    this.medTiming = ZaraMedTiming.none,
    this.medEvent,
    this.reducedMotion,
    this.assetPrefix = _defaultAssetPrefix,
  });

  /// Display width in logical pixels. Height follows the art's
  /// 1136:2080 canvas, so she stands about 1.83x as tall as wide.
  final double size;

  /// Base state from the hosting surface (verdict, rest, idle).
  final ZaraMood mood;

  /// Canonical English symptom names the user has currently picked
  /// (the same values the log saves). Zara mirrors these live.
  final Set<String> symptoms;

  /// The picked symptoms' display labels, in the app language, used
  /// only for her semantics description. Defaults to [symptoms].
  final List<String> symptomLabels;

  /// The severity picked alongside [symptoms] (1-5).
  final int severity;

  /// Sustained medication timing presence (Today meds card, the
  /// medication surfaces): a missed dose keeps her gently sad until
  /// it is logged; an on-time day keeps the pill organizer out.
  final ZaraMedTiming medTiming;

  /// A one-shot medication beat: set (or change) this when a dose
  /// is logged as taken and Zara should dip to her pill organizer.
  /// Carries the timing so the beat can end happy (on time) or
  /// relieved (late). See [ZaraMedEvent].
  final ZaraMedEvent? medEvent;

  /// Test and caller override for reduced motion. Null means follow
  /// the platform setting, like the rest of the app.
  final bool? reducedMotion;

  /// Asset directory prefix. A seam for tests to point at missing
  /// assets and prove the static fallback.
  final String assetPrefix;

  static const String _defaultAssetPrefix = 'assets/mascot/zara/';

  @override
  State<ZaraAlive> createState() => _ZaraAliveState();
}

/// A medication beat trigger: [stamp] changes on every new log, so
/// repeated doses re-run the beat.
class ZaraMedEvent {
  const ZaraMedEvent({required this.timing, required this.stamp});

  final ZaraMedTiming timing;
  final int stamp;
}

enum _Reaction { none, celebrate, caution, medOnTime, medLate }

class _ZaraAliveState extends State<ZaraAlive>
    with TickerProviderStateMixin {
  /// The ambient program: breathing, blink windows, ear twitches
  /// and tail sway on one deterministic 40 second timeline.
  late final AnimationController _ambient = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 40),
  );

  /// One-shot reactions: celebrate hop, caution tilt, the pill dip.
  late final AnimationController _react = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  );

  _Reaction _reaction = _Reaction.none;

  /// Assets that failed to load, by file name. A failed base layer
  /// sends her to the static fallback; a failed overlay just hides.
  final Set<String> _failedAssets = {};

  static const Set<String> _baseLayers = {
    'layer_body_base.png',
    'layer_head.png',
    'layer_ear_far.png',
    'layer_ear_near.png',
    'layer_tail.png',
  };

  bool get _motionOn => !(widget.reducedMotion ?? _platformReducedMotion);
  bool _platformReducedMotion = false;

  @override
  void initState() {
    super.initState();
    _react.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        setState(() => _reaction = _Reaction.none);
      }
    });
    // A verdict reaction should play when she appears already in a
    // reacting mood (the scan result card mounts her that way).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_motionOn) return;
      if (widget.mood == ZaraMood.celebrate) {
        _runReaction(_Reaction.celebrate);
      } else if (widget.mood == ZaraMood.caution) {
        _runReaction(_Reaction.caution);
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _platformReducedMotion = prefersReducedMotion(context);
    if (_motionOn && !_ambient.isAnimating && _ambient.value == 0) {
      _ambient.forward();
    }
  }

  @override
  void didUpdateWidget(ZaraAlive old) {
    super.didUpdateWidget(old);
    if (!_motionOn) return;
    if (widget.mood != old.mood) {
      if (widget.mood == ZaraMood.celebrate) {
        _runReaction(_Reaction.celebrate);
      } else if (widget.mood == ZaraMood.caution) {
        _runReaction(_Reaction.caution);
      }
      _ambient.forward(from: 0);
    }
    if (widget.medEvent?.stamp != old.medEvent?.stamp &&
        widget.medEvent != null) {
      _runReaction(
        widget.medEvent!.timing == ZaraMedTiming.lateTaken
            ? _Reaction.medLate
            : _Reaction.medOnTime,
      );
    }
    if (widget.symptoms != old.symptoms ||
        widget.severity != old.severity ||
        widget.medTiming != old.medTiming) {
      // She stirs when what she is mirroring changes.
      if (!_ambient.isAnimating) _ambient.forward(from: 0);
    }
  }

  void _runReaction(_Reaction kind) {
    setState(() => _reaction = kind);
    _react.forward(from: 0);
  }

  @override
  void dispose() {
    _ambient.dispose();
    _react.dispose();
    super.dispose();
  }

  ZaraLook get _look {
    final mirror = resolveZaraLook(
      symptoms: widget.symptoms,
      severity: widget.severity,
      mood: widget.mood,
    );
    if (widget.medTiming == ZaraMedTiming.none ||
        widget.symptoms.isNotEmpty ||
        widget.mood == ZaraMood.rest) {
      return mirror;
    }
    final med = zaraLookForMedTiming(widget.medTiming);
    return ZaraLook(
      lids: med.lids,
      mouth: med.mouth,
      tint: med.tint,
      props: {...mirror.props, ...med.props},
      headLowered: med.headLowered,
      earsDown: med.earsDown,
    );
  }

  String _semanticsLabel(BuildContext context) {
    final s = context.strings;
    if (widget.mood == ZaraMood.rest) return s.zaraResting;
    if (widget.medTiming == ZaraMedTiming.missed) return s.zaraMedMissed;
    if (widget.symptoms.isNotEmpty) {
      final labels = widget.symptomLabels.isNotEmpty
          ? widget.symptomLabels
          : widget.symptoms.toList();
      return s.zaraMirroring(labels.join(', '));
    }
    return switch (widget.mood) {
      ZaraMood.celebrate => s.zaraCelebrating,
      ZaraMood.caution => s.zaraCaution,
      _ => switch (widget.medTiming) {
          ZaraMedTiming.onTime => s.zaraMedOnTime,
          ZaraMedTiming.lateTaken => s.zaraMedLate,
          _ => s.zaraCompanion,
        },
    };
  }

  Widget _img(String name, Key key, {double opacity = 1}) {
    if (_failedAssets.contains(name)) return const SizedBox.shrink();
    return Opacity(
      opacity: opacity,
      child: Image.asset(
        '${widget.assetPrefix}$name',
        key: key,
        fit: BoxFit.fill,
        // Decode near display size: the layer sources are
        // 682px wide for 56-120px surfaces (F6, 2026-11-10).
        cacheWidth:
            (widget.size * MediaQuery.devicePixelRatioOf(context)).round(),
        errorBuilder: (context, error, stack) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && _failedAssets.add(name)) setState(() {});
          });
          return const SizedBox.shrink();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Clinical Clean carries no mascot, by design (ZebraMascot's
    // rule, inherited here so every surface behaves the same).
    if (context.tokens.mascotStyle == MascotStyle.line) {
      return const SizedBox.shrink();
    }
    if (_failedAssets.any(_baseLayers.contains)) {
      return ZebraMascot(size: widget.size);
    }
    final height = widget.size * 2080 / 1136;
    return Semantics(
      image: true,
      label: _semanticsLabel(context),
      child: ExcludeSemantics(
        child: SizedBox(
          key: const ValueKey('zara-alive'),
          width: widget.size,
          height: height,
          child: _motionOn ? _animated() : _stack(0, 0, 0, 0, 0),
        ),
      ),
    );
  }

  Widget _animated() {
    return AnimatedBuilder(
      animation: Listenable.merge([_ambient, _react]),
      builder: (context, _) {
        final t = _ambient.value * 40; // seconds into the program
        final breath = math.sin(2 * math.pi * t / 4.0);
        final blink = _blinkOpacity(t);
        final twitch = _twitchAmount(t);
        final sway = 0.022 * math.sin(2 * math.pi * t / 6.5);
        return _stack(breath, blink, twitch, sway, t);
      },
    );
  }

  /// Triangular blink windows: a 180ms blink every few seconds.
  double _blinkOpacity(double t) {
    if (_look.lids != ZaraLids.none) return 0; // mirror lids win
    var best = 0.0;
    for (final center in const [3.8, 8.9, 14.7, 21.3, 28.6, 35.9]) {
      final d = (t - center).abs();
      if (d < 0.09) best = math.max(best, 1 - d / 0.09);
    }
    return best;
  }

  /// Ear twitch pulses on the near ear, a few times per program.
  double _twitchAmount(double t) {
    var best = 0.0;
    for (final center in const [6.5, 19.0, 31.0]) {
      final d = (t - center).abs();
      if (d < 0.25) best = math.max(best, math.sin(math.pi * (1 - d / 0.25)));
    }
    return best;
  }

  /// The full layer stack. The numeric inputs are the ambient
  /// program's current values (all zero in the static render).
  Widget _stack(
    double breath,
    double blink,
    double twitch,
    double sway,
    double t,
  ) {
    final size = widget.size;
    final look = _look;
    final rest = widget.mood == ZaraMood.rest;

    // Reaction values (zero unless a reaction is running).
    var hop = 0.0;
    var tilt = 0.0;
    var dip = 0.0;
    var dipTilt = 0.0;
    var showBeatPills = false;
    ZaraLids? beatLids;
    if (_reaction != _Reaction.none && _motionOn) {
      final v = Curves.easeInOut.transform(_react.value);
      switch (_reaction) {
        case _Reaction.celebrate:
          hop = -size * 0.045 * math.sin(math.pi * _react.value);
        case _Reaction.caution:
          tilt = 0.055 * math.sin(math.pi * _react.value);
        case _Reaction.medOnTime:
        case _Reaction.medLate:
          showBeatPills = true;
          if (v < 0.5) {
            dip = size * 0.05 * (v * 2);
            dipTilt = 0.05 * (v * 2);
          } else {
            dip = size * 0.05 * (2 - v * 2);
            dipTilt = 0.05 * (2 - v * 2);
            if (_reaction == _Reaction.medOnTime) {
              hop = -size * 0.02 * math.sin(math.pi * (v - 0.5) * 2);
            } else {
              beatLids = ZaraLids.droopy;
            }
          }
        case _Reaction.none:
          break;
      }
    }

    final headDrop = (rest || look.headLowered ? size * 0.028 : 0) + dip;
    final headTilt = tilt +
        dipTilt +
        (rest ? 0.025 : 0) +
        (look.headSway && _motionOn
            ? 0.02 * math.sin(2 * math.pi * t / 3.4)
            : 0);
    final earAngle = look.earsFlattened
        ? 0.35
        : (look.earsDown || rest ? 0.22 : 0.0);
    final lids = beatLids ?? look.lids;

    Widget overlay(String name, String keyName, {double opacity = 1}) =>
        Positioned.fill(
          child: _img(name, ValueKey(keyName), opacity: opacity),
        );

    // Head group: head, face overlays and ears move together for
    // hops, tilts, dips and the lowered rest pose.
    final headGroup = Transform(
      key: const ValueKey('zara-head-group'),
      transform: Matrix4.identity()
        ..translateByDouble(0.0, headDrop + breath * size * 0.004, 0.0, 1.0)
        ..rotateZ(headTilt),
      alignment: const Alignment(0.0, 0.15),
      child: Stack(
        fit: StackFit.expand,
        children: [
          overlay('layer_head.png', 'zara-layer-head'),
          if (look.tint == ZaraTint.flush)
            overlay('ov_tint_flush.png', 'zara-ov-tint-flush',
                opacity: look.tintOpacity),
          if (look.tint == ZaraTint.green)
            overlay('ov_tint_green.png', 'zara-ov-tint-green',
                opacity: look.tintOpacity),
          if (look.mouth == ZaraMouth.wavy)
            overlay('ov_mouth_wavy.png', 'zara-ov-mouth-wavy'),
          if (look.mouth == ZaraMouth.sad)
            overlay('ov_mouth_sad.png', 'zara-ov-mouth-sad'),
          if (lids == ZaraLids.droopy)
            overlay('ov_lids_droopy.png', 'zara-ov-lids-droopy'),
          if (lids == ZaraLids.squint)
            overlay('ov_lids_squint.png', 'zara-ov-lids-squint'),
          if (lids == ZaraLids.closed)
            overlay('ov_lids_closed.png', 'zara-ov-lids-closed'),
          if (blink > 0)
            overlay('ov_lids_closed.png', 'zara-ov-blink', opacity: blink),
          if (look.props.contains(ZaraProp.icePack))
            overlay('ov_prop_ice_pack.png', 'zara-ov-ice-pack',
                opacity: look.propsOpacity),
          if (look.props.contains(ZaraProp.thermometer))
            overlay('ov_prop_thermometer.png', 'zara-ov-thermometer',
                opacity: look.propsOpacity),
          if (look.props.contains(ZaraProp.fogPuff))
            overlay('ov_prop_fog.png', 'zara-ov-fog',
                opacity: look.propsOpacity),
          // Ears sit above the head in the art's own draw order.
          Positioned.fill(
            child: Transform(
              transform: Matrix4.identity()..rotateZ(earAngle),
              alignment: const Alignment(-0.60, -0.62),
              child: _img('layer_ear_far.png',
                  const ValueKey('zara-layer-ear-far')),
            ),
          ),
          Positioned.fill(
            child: Transform(
              transform: Matrix4.identity()
                ..rotateZ(earAngle - twitch * 0.09),
              alignment: const Alignment(0.18, -0.62),
              child: _img('layer_ear_near.png',
                  const ValueKey('zara-layer-ear-near')),
            ),
          ),
        ],
      ),
    );

    return Transform.translate(
      key: const ValueKey('zara-hop'),
      offset: Offset(0, hop),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: Transform(
              transform: Matrix4.identity()..rotateZ(sway),
              alignment: const Alignment(0.74, 0.0),
              child: _img(
                  'layer_tail.png', const ValueKey('zara-layer-tail')),
            ),
          ),
          Positioned.fill(
            child: Transform.scale(
              scale: 1 + (_motionOn ? 0.008 * breath : 0),
              alignment: Alignment.bottomCenter,
              child: _img('layer_body_base.png',
                  const ValueKey('zara-layer-body')),
            ),
          ),
          if (look.props.contains(ZaraProp.rashSpots))
            overlay('ov_prop_rash_spots.png', 'zara-ov-rash',
                opacity: look.propsOpacity),
          if (look.props.contains(ZaraProp.bandage))
            overlay('ov_prop_bandage.png', 'zara-ov-bandage',
                opacity: look.propsOpacity),
          if (look.props.contains(ZaraProp.hotWaterBottle))
            overlay('ov_prop_hot_water_bottle.png', 'zara-ov-bottle',
                opacity: look.propsOpacity),
          // The blanket wraps over the flank (and over rash spots:
          // the documented collision rule in zara_mirror.dart).
          if (look.props.contains(ZaraProp.blanket))
            overlay('ov_prop_blanket.png', 'zara-ov-blanket',
                opacity: look.propsOpacity),
          if (look.props.contains(ZaraProp.pillOrganizer) || showBeatPills)
            overlay('ov_prop_pills.png', 'zara-ov-pills'),
          headGroup,
        ],
      ),
    );
  }
}


/// Zara standing inside a shield badge: gold border, light steel
/// fill, Zara clipped to the inner shield. Tony's chosen permanent
/// spot for her is the top center of Today (2026-11-10), shaped like
/// the shield app icon. Under the Clinical Clean theme the badge
/// does not appear at all, same rule as ZaraAlive itself.
class ZaraShieldBadge extends StatelessWidget {
  const ZaraShieldBadge({super.key, this.width = 92});

  /// Badge width in logical pixels; height follows the shield
  /// proportion (about 1.13x the width).
  final double width;

  @override
  Widget build(BuildContext context) {
    if (context.tokens.mascotStyle == MascotStyle.line) {
      return const SizedBox.shrink();
    }
    final height = width * 1.13;
    return Semantics(
      image: true,
      label: 'Zara',
      child: SizedBox(
        width: width,
        height: height,
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(painter: const _ShieldPainter()),
            ),
            Positioned.fill(
              child: ClipPath(
                clipper: const _ShieldClipper(inset: 0.055),
                child: Align(
                  alignment: Alignment.topCenter,
                  child: Transform.translate(
                    offset: Offset(0, width * 0.07),
                    child: ZaraAlive(size: width * 0.5),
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

/// The shield outline as a path over the given size: flat top with
/// soft corners, straight sides, and a pointed bottom.
Path _shieldPath(Size size) {
  final w = size.width;
  final h = size.height;
  final path = Path()
    ..moveTo(w * 0.50, h * 0.97)
    ..quadraticBezierTo(w * 0.10, h * 0.80, w * 0.06, h * 0.50)
    ..lineTo(w * 0.06, h * 0.12)
    ..quadraticBezierTo(w * 0.50, w * 0.01, w * 0.94, h * 0.12)
    ..lineTo(w * 0.94, h * 0.50)
    ..quadraticBezierTo(w * 0.90, h * 0.80, w * 0.50, h * 0.97)
    ..close();
  return path;
}

class _ShieldClipper extends CustomClipper<Path> {
  const _ShieldClipper({required this.inset});

  /// Fraction of the width shaved off each side for the inner path.
  final double inset;

  @override
  Path getClip(Size size) {
    final dx = size.width * inset;
    final dy = size.height * inset;
    final inner = Size(size.width - dx * 2, size.height - dy * 2);
    return _shieldPath(inner).shift(Offset(dx, dy));
  }

  @override
  bool shouldReclip(_ShieldClipper oldClipper) => oldClipper.inset != inset;
}

class _ShieldPainter extends CustomPainter {
  const _ShieldPainter();

  @override
  void paint(Canvas canvas, Size size) {
    // Gold border: the full shield in canon gold.
    canvas.drawPath(
      _shieldPath(size),
      Paint()..color = const Color(0xFFD9A441),
    );
    // Light steel fill: the inner shield, canon light steel.
    const inset = 0.055;
    final dx = size.width * inset;
    final dy = size.height * inset;
    final inner = Size(size.width - dx * 2, size.height - dy * 2);
    canvas.drawPath(
      _shieldPath(inner).shift(Offset(dx, dy)),
      Paint()..color = const Color(0xFFC9D2DC),
    );
  }

  @override
  bool shouldRepaint(_ShieldPainter oldDelegate) => false;
}
