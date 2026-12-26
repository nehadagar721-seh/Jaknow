import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../services/boojho_voice.dart';
import '../theme/app_colors.dart';

/// How Boojho feels right now. Painted over his picture (eyes, eyebrows,
/// mouth) plus little extras around him: stars, a sweat drop, a "…"
/// bubble, "z z z", a waving hand. [normal] = the picture as it is.
enum BoojhoMood { normal, happy, sad, thinking, sleepy, wave }

/// Boojho, the JaKnow guide: the mascot picture made in Masko
/// (`assets/boojho/boojho_full.png`), standing on an amber circle with
/// sparkles and a shadow.
///
/// [animation] is a "clock" that goes from 0 to 1 over and over
/// (the screen that shows Boojho owns it). He bobs gently with it, and
/// does a small happy wiggle while [isSpeaking] is true.
class Boojho extends StatelessWidget {
  const Boojho({
    super.key,
    required this.animation,
    this.isSpeaking = true,
    this.background = true,
    this.mood = BoojhoMood.normal,
  });

  final Animation<double> animation;
  final bool isSpeaking;

  /// His mood: a happy jump, a sad droop, thinking, dozing, waving.
  final BoojhoMood mood;

  /// false = no big amber circle behind him (just Boojho, a sparkle and
  /// his shadow), for showing him inside a card.
  final bool background;

  static const String fullImage = 'assets/boojho/boojho_full.png';
  static const String faceImage = 'assets/boojho/boojho_face.png';

  @override
  Widget build(BuildContext context) {
    // AspectRatio keeps the same shape as before on every phone, so the
    // screens around him do not need to change.
    return AspectRatio(
      aspectRatio:
          BoojhoBackdropPainter.designWidth /
          BoojhoBackdropPainter.designHeight,
      child: LayoutBuilder(
        builder: (context, box) {
          final height = box.maxHeight;
          return Stack(
            fit: StackFit.expand,
            children: [
              CustomPaint(
                painter: BoojhoBackdropPainter(
                  animation: animation,
                  background: background,
                ),
              ),
              AnimatedBuilder(
                animation: animation,
                // The picture itself never changes, so it is built once.
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: AspectRatio(
                    aspectRatio: 480 / 1006, // size of boojho_full.png
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.asset(fullImage, gaplessPlayback: true),
                        CustomPaint(
                          painter: BoojhoFacePainter(
                            animation: animation,
                            isSpeaking: isSpeaking,
                            mood: mood,
                            imageWidth: 480,
                            // boojho_full.png starts 19 px left of the face
                            // picture, so its face sits 19 px further right.
                            shiftX: 19,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                builder: (context, picture) => _MoodEntrance(
                  mood: mood,
                  builder: (enter) {
                    final t = animation.value;
                    final bob = mood == BoojhoMood.sleepy
                        ? boojhoBob(t) *
                              0.4 *
                              height /
                              730 // slow breathing
                        : boojhoBob(t) * height / 730;
                    final talk = isSpeaking ? boojhoTalk(t) * 0.6 : 0.0;
                    final move = moodMove(mood, enter);
                    return Padding(
                      // His feet stand on the shadow near the bottom.
                      padding: EdgeInsets.only(
                        top: height * 0.02,
                        bottom: height * 0.025,
                      ),
                      child: Transform.translate(
                        offset: Offset(
                          0,
                          bob - talk * height * 0.01 + move.dy * height,
                        ),
                        child: Transform.rotate(
                          angle:
                              move.angle +
                              (isSpeaking
                                  ? math.sin(t * _fullTurn * 6) * 0.02
                                  : 0),
                          alignment: Alignment.bottomCenter,
                          child: picture,
                        ),
                      ),
                    );
                  },
                ),
              ),
              // Stars, "z z z", "…", a waving hand: around his head.
              Positioned.fill(
                child: IgnorePointer(
                  child: _MoodExtras(
                    mood: mood,
                    animation: animation,
                    // His head is near the top middle of the picture.
                    head: const Alignment(0, -0.55),
                    scale: height / 420,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// A round "profile picture" of Boojho: his face in an amber circle.
/// He bounces a little while [isSpeaking] is true.
class BoojhoAvatar extends StatelessWidget {
  const BoojhoAvatar({
    super.key,
    required this.animation,
    this.isSpeaking = false,
    this.size = 40,
    this.mood = BoojhoMood.normal,
  });

  final Animation<double> animation;
  final bool isSpeaking;
  final double size;

  /// His mood: happy, sad, thinking… (see [BoojhoMood]).
  final BoojhoMood mood;

  @override
  Widget build(BuildContext context) {
    final face = SizedBox.square(
      dimension: size,
      child: ClipOval(
        child: ColoredBox(
          color: AppColors.amber,
          child: AnimatedBuilder(
            animation: animation,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  Boojho.faceImage,
                  fit: BoxFit.cover,
                  gaplessPlayback: true,
                ),
                CustomPaint(
                  painter: BoojhoFacePainter(
                    animation: animation,
                    isSpeaking: isSpeaking,
                    mood: mood,
                    imageWidth: 420, // size of boojho_face.png
                  ),
                ),
              ],
            ),
            builder: (context, face) {
              final talk = isSpeaking ? boojhoTalk(animation.value) * 0.6 : 0.0;
              return Transform.translate(
                offset: Offset(0, size * (0.04 - talk * 0.04)),
                child: face,
              );
            },
          ),
        ),
      ),
    );
    if (mood == BoojhoMood.normal) return face;
    // The extras sit just outside the round picture, so nothing is cut off.
    return _MoodEntrance(
      mood: mood,
      builder: (enter) {
        final move = moodMove(mood, enter);
        return SizedBox.square(
          dimension: size,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Transform.translate(
                offset: Offset(0, move.dy * size * 2.2),
                child: Transform.rotate(angle: move.angle * 2, child: face),
              ),
              Positioned.fill(
                child: IgnorePointer(
                  child: _MoodExtras(
                    mood: mood,
                    animation: animation,
                    head: Alignment.center,
                    scale: size / 120,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// How a mood moves his whole body as it starts ([enter] goes 0 → 1 in
/// under a second): a happy jump, a sad droop to one side, a thinking tilt.
/// dy is a share of his height (minus = up), angle in radians.
({double dy, double angle}) moodMove(BoojhoMood mood, double enter) {
  switch (mood) {
    case BoojhoMood.happy:
      // Two hops, the second smaller.
      final hop = enter < 0.55
          ? math.sin(enter / 0.55 * math.pi)
          : 0.4 * math.sin((enter - 0.55) / 0.45 * math.pi);
      return (dy: -0.07 * hop, angle: 0.0);
    case BoojhoMood.sad:
      return (dy: 0.015 * enter, angle: -0.035 * enter);
    case BoojhoMood.thinking:
      return (dy: 0.0, angle: 0.05 * enter);
    case BoojhoMood.sleepy:
      return (dy: 0.01 * enter, angle: 0.03 * enter);
    case BoojhoMood.wave:
    case BoojhoMood.normal:
      return (dy: 0.0, angle: 0.0);
  }
}

/// Plays a short "start" each time the mood changes and hands its progress
/// (0 → 1) to [builder]. With "reduce motion" on, it jumps straight to 1.
class _MoodEntrance extends StatelessWidget {
  const _MoodEntrance({required this.mood, required this.builder});

  final BoojhoMood mood;
  final Widget Function(double enter) builder;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      return builder(1);
    }
    return TweenAnimationBuilder<double>(
      key: ValueKey(mood),
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 800),
      builder: (context, enter, _) => builder(enter),
    );
  }
}

/// The little things drawn AROUND Boojho for a mood.
class _MoodExtras extends StatelessWidget {
  const _MoodExtras({
    required this.mood,
    required this.animation,
    required this.head,
    required this.scale,
  });

  final BoojhoMood mood;
  final Animation<double> animation;

  /// Where his head is in this box.
  final Alignment head;

  /// 1 = a head about 120 px wide.
  final double scale;

  @override
  Widget build(BuildContext context) {
    if (mood == BoojhoMood.normal || mood == BoojhoMood.sad) {
      return const SizedBox.shrink(); // sad: only his face changes
    }
    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) => CustomPaint(
        painter: _MoodExtrasPainter(
          mood: mood,
          t: animation.value,
          head: head,
          scale: scale,
          ink: AppColors.ink,
          bubble: AppColors.card,
        ),
      ),
    );
  }
}

class _MoodExtrasPainter extends CustomPainter {
  _MoodExtrasPainter({
    required this.mood,
    required this.t,
    required this.head,
    required this.scale,
    required this.ink,
    required this.bubble,
  });

  final BoojhoMood mood;
  final double t;
  final Alignment head;
  final double scale;
  final Color ink;
  final Color bubble;

  @override
  void paint(Canvas canvas, Size size) {
    final c = head.alongSize(size);
    final u = 60 * scale; // half a head
    switch (mood) {
      case BoojhoMood.happy:
        // Four stars twinkling around his head, each at its own time.
        const spots = [(-1.25, -0.9), (1.2, -1.05), (-1.45, 0.25), (1.4, 0.2)];
        for (var i = 0; i < spots.length; i++) {
          final phase = (t * 2 + i / spots.length) % 1;
          final glow = math.sin(phase * math.pi);
          _star(
            canvas,
            c + Offset(spots[i].$1 * u, spots[i].$2 * u),
            (6 + 7 * glow) * scale * 1.6,
            i.isEven ? AppColors.amber : AppColors.indigo,
          );
        }
      case BoojhoMood.thinking:
        // A small thought bubble with three dots that light up in turn.
        final centre = c + Offset(1.4 * u, -1.15 * u);
        final w = 56 * scale * 1.4, h = 30 * scale * 1.4;
        final fill = Paint()..color = bubble;
        final edge = Paint()
          ..color = ink.withValues(alpha: 0.25)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5 * scale.clamp(0.6, 2);
        for (final (dx, dy, r) in [(1.0, -0.55, 3.5), (1.15, -0.78, 5.5)]) {
          final p = c + Offset(dx * u, dy * u);
          canvas.drawCircle(p, r * scale * 1.4, fill);
          canvas.drawCircle(p, r * scale * 1.4, edge);
        }
        final box = RRect.fromRectAndRadius(
          Rect.fromCenter(center: centre, width: w, height: h),
          Radius.circular(h / 2),
        );
        canvas.drawRRect(box, fill);
        canvas.drawRRect(box, edge);
        for (var i = 0; i < 3; i++) {
          final lit = ((t * 3) % 1 * 3).floor() == i;
          canvas.drawCircle(
            centre + Offset((i - 1) * w * 0.24, 0),
            4 * scale * 1.4,
            Paint()..color = ink.withValues(alpha: lit ? 0.9 : 0.3),
          );
        }
      case BoojhoMood.sleepy:
        // "z z z" floating up and fading, one after another.
        for (var i = 0; i < 3; i++) {
          final phase = (t * 1.5 + i / 3) % 1;
          final p =
              c + Offset((0.9 + phase * 0.7) * u, (-0.5 - phase * 1.2) * u);
          final tp = TextPainter(
            text: TextSpan(
              text: 'z',
              style: TextStyle(
                fontSize: (14 + phase * 12) * scale * 1.3,
                fontWeight: FontWeight.w800,
                color: AppColors.indigo.withValues(alpha: (1 - phase) * 0.9),
              ),
            ),
            textDirection: TextDirection.ltr,
          )..layout();
          tp.paint(canvas, p - Offset(tp.width / 2, tp.height / 2));
        }
      case BoojhoMood.wave:
        // A waving hand next to his face, rocking from the wrist.
        final p = c + Offset(1.3 * u, -0.2 * u);
        final tp = TextPainter(
          text: TextSpan(
            text: '👋',
            style: TextStyle(fontSize: 34 * scale * 1.3),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        canvas.save();
        canvas.translate(p.dx, p.dy + tp.height / 2);
        canvas.rotate(math.sin(t * _fullTurn * 4) * 0.45);
        tp.paint(canvas, Offset(-tp.width / 2, -tp.height));
        canvas.restore();
      case BoojhoMood.normal:
      case BoojhoMood.sad:
        break;
    }
  }

  /// A four-pointed sparkle star.
  void _star(Canvas canvas, Offset c, double r, Color colour) {
    final path = Path()
      ..moveTo(c.dx, c.dy - r)
      ..quadraticBezierTo(c.dx, c.dy, c.dx + r, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy + r)
      ..quadraticBezierTo(c.dx, c.dy, c.dx - r, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy - r)
      ..close();
    canvas.drawPath(path, Paint()..color = colour);
  }

  @override
  bool shouldRepaint(_MoodExtrasPainter old) =>
      old.t != t || old.mood != mood || old.scale != scale;
}

const double _fullTurn = 2 * math.pi;

/// True for a moment once per loop: Boojho blinks.
bool boojhoBlinks(double t) => t > 0.70 && t < 0.735;

/// Draws Boojho's blinks and his talking mouth on top of the picture.
///
/// The picture has his eyes open and a smile, so this paints small
/// skin-coloured patches over them and draws closed eyes or a moving mouth
/// instead. Positions are pixels on `boojho_face.png` (420 × 420), measured
/// from the picture; [shiftX] moves them for pictures cropped differently.
class BoojhoFacePainter extends CustomPainter {
  BoojhoFacePainter({
    required this.animation,
    required this.isSpeaking,
    required this.imageWidth,
    this.shiftX = 0,
    this.mood = BoojhoMood.normal,
  }) : super(repaint: animation);

  final Animation<double> animation;
  final bool isSpeaking;
  final BoojhoMood mood;

  /// Width in pixels of the picture this is painted over.
  final double imageWidth;
  final double shiftX;

  static const Color _skin = Color(0xFFF9B665);
  static const Color _line = Color(0xFF111111);
  static const Color _mouth = Color(0xFF4A1414);
  static const Color _tongue = Color(0xFFF2546A);

  static const Offset _leftEye = Offset(170, 160);
  static const Offset _rightEye = Offset(244, 156);
  static const Offset _mouthCentre = Offset(213, 236);

  @override
  void paint(Canvas canvas, Size size) {
    final t = animation.value;
    // Happy and sleepy: eyes closed (happy curves / sleepy lines).
    final eyesShut = mood == BoojhoMood.happy || mood == BoojhoMood.sleepy;
    final blink = boojhoBlinks(t) || eyesShut;
    final moodFace =
        mood == BoojhoMood.sad ||
        mood == BoojhoMood.thinking ||
        mood == BoojhoMood.sleepy;
    if (!blink && !isSpeaking && !moodFace) return; // the picture as it is

    canvas.save();
    canvas.scale(size.width / imageWidth);
    canvas.translate(shiftX, 0);
    final skin = Paint()
      ..color = _skin
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);
    final line = Paint()
      ..color = _line
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;

    if (blink) {
      for (final (eye, rx, ry) in [
        (_leftEye, 29.0, 41.0),
        (_rightEye, 30.0, 40.0),
      ]) {
        canvas.drawOval(
          Rect.fromCenter(center: eye, width: rx * 2, height: ry * 2),
          skin,
        );
        final lid = Path();
        if (mood == BoojhoMood.happy) {
          // Happy, squeezed-shut eyes: upside-down curves, like ^ ^.
          lid
            ..moveTo(eye.dx - rx + 6, eye.dy + 10)
            ..quadraticBezierTo(
              eye.dx,
              eye.dy - 14,
              eye.dx + rx - 6,
              eye.dy + 10,
            );
        } else if (mood == BoojhoMood.sleepy) {
          // Sleepy: a flat, slightly drooping line.
          lid
            ..moveTo(eye.dx - rx + 6, eye.dy + 8)
            ..quadraticBezierTo(
              eye.dx,
              eye.dy + 14,
              eye.dx + rx - 6,
              eye.dy + 8,
            );
        } else {
          // A closed, happy eye: a curve like a smile.
          lid
            ..moveTo(eye.dx - rx + 6, eye.dy + 4)
            ..quadraticBezierTo(
              eye.dx,
              eye.dy + 16,
              eye.dx + rx - 6,
              eye.dy + 4,
            );
        }
        canvas.drawPath(lid, line);
      }
    }

    // Worried (sad) or one-raised (thinking) eyebrows, drawn over his own.
    if (mood == BoojhoMood.sad || mood == BoojhoMood.thinking) {
      for (final (eye, side) in [(_leftEye, -1.0), (_rightEye, 1.0)]) {
        final top = eye.dy - 56;
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(eye.dx, top + 2),
            width: 74,
            height: 30,
          ),
          skin,
        );
        final brow = Path();
        if (mood == BoojhoMood.sad) {
          // Inner ends up: a worried look.
          brow
            ..moveTo(eye.dx + side * 26, top + 8)
            ..quadraticBezierTo(eye.dx, top - 2, eye.dx - side * 22, top - 10);
        } else {
          // Thinking: the right eyebrow goes up.
          final lift = side > 0 ? 12.0 : 0.0;
          brow
            ..moveTo(eye.dx - 24, top + 2 - lift)
            ..quadraticBezierTo(
              eye.dx,
              top - 12 - lift,
              eye.dx + 24,
              top + 2 - lift,
            );
        }
        canvas.drawPath(brow, line..strokeWidth = 7);
      }
      line.strokeWidth = 6;
    }

    // A mood's mouth (while he talks, the talking mouth is used instead).
    if (!isSpeaking && moodFace) {
      canvas.drawOval(
        Rect.fromCenter(center: _mouthCentre, width: 126, height: 76),
        skin,
      );
      final m = _mouthCentre;
      final mouth = Path();
      switch (mood) {
        case BoojhoMood.sad:
          // A small frown.
          mouth
            ..moveTo(m.dx - 26, m.dy + 10)
            ..quadraticBezierTo(m.dx, m.dy - 12, m.dx + 26, m.dy + 10);
        case BoojhoMood.thinking:
          // "Hmm": a short wavy line to one side.
          mouth
            ..moveTo(m.dx - 18, m.dy + 2)
            ..quadraticBezierTo(m.dx, m.dy + 8, m.dx + 22, m.dy - 4);
        default:
          // Sleepy: a small round "o".
          canvas.drawOval(
            Rect.fromCenter(center: m, width: 20, height: 22),
            Paint()..color = _mouth,
          );
      }
      canvas.drawPath(mouth, line);
    }

    // Sad: a little blue sweat drop on his forehead.
    if (mood == BoojhoMood.sad) {
      final d = Offset(292, 112);
      final drop = Path()
        ..moveTo(d.dx, d.dy - 22)
        ..quadraticBezierTo(d.dx + 16, d.dy + 2, d.dx, d.dy + 10)
        ..quadraticBezierTo(d.dx - 16, d.dy + 2, d.dx, d.dy - 22)
        ..close();
      canvas.drawPath(drop, Paint()..color = const Color(0xFF7CC7F2));
      canvas.drawPath(drop, line..strokeWidth = 3);
      line.strokeWidth = 6;
    }

    if (isSpeaking) {
      final open = boojhoTalk(t); // 0 (nearly closed) to 1 (wide open)
      canvas.drawOval(
        Rect.fromCenter(center: _mouthCentre, width: 126, height: 76),
        skin,
      );
      // A happy, D-shaped mouth: a gently curved top edge and a deep,
      // round bottom edge that drops lower as he opens his mouth.
      const halfWidth = 38.0;
      final top = _mouthCentre.dy - 10;
      final depth = 8 + 30 * open;
      final left = _mouthCentre.dx - halfWidth;
      final right = _mouthCentre.dx + halfWidth;
      final mouth = Path()
        ..moveTo(left, top)
        ..quadraticBezierTo(_mouthCentre.dx, top + 6, right, top)
        ..quadraticBezierTo(_mouthCentre.dx, top + depth * 2, left, top)
        ..close();
      canvas.drawPath(mouth, Paint()..color = _mouth);
      if (open > 0.4) {
        canvas.save();
        canvas.clipPath(mouth);
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(_mouthCentre.dx, top + depth * 0.95),
            width: halfWidth * 1.1,
            height: depth * 0.7,
          ),
          Paint()..color = _tongue,
        );
        canvas.restore();
      }
      canvas.drawPath(mouth, line..strokeWidth = 5);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(BoojhoFacePainter old) =>
      old.isSpeaking != isSpeaking ||
      old.animation != animation ||
      old.mood != mood;
}

/// Up/down bob in design units (about 6), twice per loop.
double boojhoBob(double t) => math.sin(t * _fullTurn * 2) * 6;

/// How open Boojho's mouth is at this moment, 0 to 1, while he speaks:
/// it follows the words his voice is saying, or a calm talking rhythm.
double boojhoTalk(double t) => BoojhoVoice.instance.mouthOpenness(t);

/// Draws what is behind Boojho: the amber circle, sparkles and his
/// shadow. All numbers are positions measured on the design screenshot;
/// the drawing is scaled to fit whatever space the widget is given.
class BoojhoBackdropPainter extends CustomPainter {
  BoojhoBackdropPainter({required this.animation, this.background = true})
    // "repaint" redraws every time the clock ticks (sparkles twinkle).
    : super(repaint: animation);

  final Animation<double> animation;

  /// false = skip the amber circle and the extra sparkles.
  final bool background;

  // The area of the design Boojho occupies.
  static const double designLeft = 150;
  static const double designTop = 545;
  static const double designWidth = 490;
  static const double designHeight = 730;

  Paint _fill(Color color) => Paint()..color = color;

  @override
  void paint(Canvas canvas, Size size) {
    final t = animation.value;
    canvas.save();
    canvas.scale(size.width / designWidth);
    canvas.translate(-designLeft, -designTop);
    _drawBackground(canvas, t, boojhoBob(t));
    canvas.restore();
  }

  @override
  bool shouldRepaint(BoojhoBackdropPainter old) =>
      old.background != background || old.animation != animation;

  // ---------- Background: circle, sparkles, shadow ----------

  void _drawBackground(Canvas canvas, double t, double bob) {
    final twinkle = 1 + math.sin(t * _fullTurn * 2) * 0.15;
    if (!background) {
      // Just one sparkle, next to his waving hand.
      _drawSparkle(
        canvas,
        const Offset(628, 640),
        26 * twinkle,
        AppColors.amber,
      );
      _drawShadow(canvas, bob);
      return;
    }

    canvas.drawCircle(
      const Offset(390, 912),
      240,
      _fill(AppColors.amber.withValues(alpha: 0.30)),
    );

    // Sparkles gently grow and shrink ("twinkle").
    _drawSparkle(canvas, const Offset(215, 712), 28 * twinkle, AppColors.amber);
    _drawSparkle(
      canvas,
      const Offset(570, 621),
      18 * (2 - twinkle),
      AppColors.indigo.withValues(alpha: 0.45),
    );
    canvas.drawCircle(
      const Offset(200, 862),
      6,
      _fill(AppColors.muted.withValues(alpha: 0.45)),
    );

    _drawShadow(canvas, bob);
  }

  /// The shadow shrinks a little when Boojho bobs up.
  void _drawShadow(Canvas canvas, double bob) {
    final shadowWidth = 232 * (1 + bob / 60);
    canvas.drawOval(
      Rect.fromCenter(
        center: const Offset(390, 1252),
        width: shadowWidth,
        height: 34,
      ),
      _fill(AppColors.ink.withValues(alpha: 0.10)),
    );
  }

  /// A four-pointed star with curved sides.
  void _drawSparkle(Canvas canvas, Offset c, double r, Color color) {
    final path = Path()
      ..moveTo(c.dx, c.dy - r)
      ..quadraticBezierTo(c.dx, c.dy, c.dx + r, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy + r)
      ..quadraticBezierTo(c.dx, c.dy, c.dx - r, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy - r)
      ..close();
    canvas.drawPath(path, _fill(color));
  }
}
