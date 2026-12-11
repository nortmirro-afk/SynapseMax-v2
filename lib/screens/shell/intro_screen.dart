import 'dart:async';
import 'dart:math' as math;
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../data/catalog/tmdb.dart';
import '../../data/profiles/profiles.dart';
import '../profiles/profiles_page.dart' show WhoIsWatchingPage;
import 'shell.dart';

class IntroScreen extends StatefulWidget {
  const IntroScreen({super.key});
  @override
  State<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends State<IntroScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2350),
    animationBehavior: AnimationBehavior.preserve,
  );
  final AudioPlayer _audio = AudioPlayer();
  bool _leaving = false;

  @override
  void initState() {
    super.initState();
    HomeFeed.instance.warmUp();
    _playIntroSound();
    _controller.forward().whenComplete(_goHome);
  }

  Future<void> _playIntroSound() async {
    try {
      await _audio.setReleaseMode(ReleaseMode.stop);
      await _audio.setVolume(1);
      await _audio.play(AssetSource('sounds/synapse_intro.mp3'));
    } catch (_) {}
  }

  void _goHome() {
    if (_leaving || !mounted) return;
    _leaving = true;
    unawaited(_audio.stop());
    Navigator.of(context).pushReplacement(PageRouteBuilder(
      transitionDuration: const Duration(milliseconds: 650),
      pageBuilder: (context, animation, secondaryAnimation) => Profiles.askNow
          ? WhoIsWatchingPage(atStart: true, then: () => const AppShell())
          : const AppShell(),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final t = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
        return FadeTransition(
          opacity: t,
          child: ScaleTransition(scale: Tween(begin: 1.03, end: 1.0).animate(t), child: child),
        );
      },
    ));
  }

  @override
  void dispose() {
    _controller.dispose();
    unawaited(_audio.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.black,
    body: CallbackShortcuts(
      bindings: {
        for (final key in [
          LogicalKeyboardKey.enter,
          LogicalKeyboardKey.numpadEnter,
          LogicalKeyboardKey.select,
          LogicalKeyboardKey.gameButtonA,
          LogicalKeyboardKey.space,
          LogicalKeyboardKey.escape,
          LogicalKeyboardKey.goBack,
          LogicalKeyboardKey.browserBack,
          LogicalKeyboardKey.gameButtonB,
        ])
          SingleActivator(key, includeRepeats: false): _goHome,
      },
      child: Focus(
        autofocus: true,
        skipTraversal: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _goHome,
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) => SizedBox.expand(
              child: CustomPaint(painter: _SynapseIntroPainter(_controller.value)),
            ),
          ),
        ),
      ),
    ),
  );
}

class _SynapseIntroPainter extends CustomPainter {
  const _SynapseIntroPainter(this.progress);

  final double progress;

  double _cubicBezier(double t, double x1, double y1, double x2, double y2) {
    if (t <= 0) return 0;
    if (t >= 1) return 1;
    var u = t;
    for (var i = 0; i < 6; i++) {
      final x = 3 * (1 - u) * (1 - u) * u * x1 +
          3 * (1 - u) * u * u * x2 +
          u * u * u -
          t;
      final dx = 3 * (1 - u) * (1 - u) * x1 +
          6 * (1 - u) * u * (x2 - x1) +
          3 * u * u * (1 - x2);
      if (dx.abs() < 1e-6) break;
      u -= x / dx;
    }
    u = u.clamp(0.0, 1.0).toDouble();
    return 3 * (1 - u) * (1 - u) * u * y1 +
        3 * (1 - u) * u * u * y2 +
        u * u * u;
  }

  double _silk(double t) => _cubicBezier(t.clamp(0.0, 1.0).toDouble(), .16, 1, .30, 1);
  double _roll(double t) => _cubicBezier(t.clamp(0.0, 1.0).toDouble(), .22, 1, .36, 1);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawColor(Colors.black, BlendMode.src);
    final baseUnit = math.min(size.height * .88, size.width * .80);
    final hexRadius = baseUnit * .052;
    final strokeWidth = baseUnit * .0068;
    final fontSize = (baseUnit * .106).roundToDouble();
    final gap = baseUnit * .034;

    final word = TextPainter(
      text: TextSpan(
        text: 'Synapse',
        style: TextStyle(
          fontFamily: 'Outfit',
          color: Colors.white,
          fontSize: fontSize,
          fontWeight: FontWeight.w700,
          letterSpacing: -1,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    final hexWidth = hexRadius * math.sqrt(3);
    final totalLockupWidth = hexWidth + gap + word.width;
    final finalHexX = (size.width - totalLockupWidth) / 2 + hexWidth / 2;
    final finalTextX = finalHexX + hexWidth / 2 + gap;
    final centerY = size.height / 2;
    final t = progress * 2.35;

    var hexX = size.width / 2;
    var hexScale = 1.0;
    var hexAlpha = 1.0;
    var hexAngle = 0.0;

    if (t < .03) {
      hexAlpha = 0;
      hexScale = 22;
    } else if (t < .66) {
      final p = (t - .03) / .63;
      final e = _silk(p);
      hexAlpha = math.min(1.0, p / .15);
      hexScale = 22 * math.pow(1 / 22, e).toDouble();
      hexX = size.width / 2;
    } else if (t < 1.16) {
      final p = (t - .66) / .50;
      final e = _roll(p);
      hexX = size.width / 2 + (finalHexX - size.width / 2) * e;
      hexAngle = -math.pi * 2 * e;
      hexScale = 1;
    } else {
      hexX = finalHexX;
      hexAngle = -math.pi * 2;
      hexScale = 1;
    }

    if (t >= .56 && t <= 1.14) {
      final p = (t - .56) / .58;
      final e = _silk(p);
      final ringRadius = hexRadius * (.95 + 1.55 * e);
      final ringAlpha = .65 * (1 - e);
      canvas.drawCircle(
        Offset(size.width / 2, centerY),
        ringRadius,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = baseUnit * .0042
          ..color = const Color(0xFFE50914).withOpacity(ringAlpha),
      );
    }

    if (t >= .70) {
      final p = math.min(1.0, (t - .70) / .48);
      final e = _roll(p);
      final slideOffset = -baseUnit * .035 * (1 - e);
      final clipWidth = (word.width + baseUnit * .04) * e;
      canvas.save();
      canvas.clipRect(Rect.fromLTWH(finalTextX - baseUnit * .01, centerY - fontSize, clipWidth, fontSize * 2));
      word.paint(canvas, Offset(finalTextX + slideOffset, centerY - word.height / 2 + fontSize * .04));
      canvas.restore();
    }

    if (hexAlpha > 0) {
      final path = Path();
      for (var i = 0; i < 6; i++) {
        final angle = math.pi / 3 * i - math.pi / 2;
        final point = Offset(math.cos(angle) * hexRadius, math.sin(angle) * hexRadius);
        if (i == 0) {
          path.moveTo(point.dx, point.dy);
        } else {
          path.lineTo(point.dx, point.dy);
        }
      }
      path.close();

      canvas.save();
      canvas.translate(hexX, centerY);
      canvas.scale(hexScale, hexScale);
      canvas.rotate(hexAngle);
      final glow = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeJoin = StrokeJoin.round
        ..color = const Color(0xFFE50914).withOpacity(hexAlpha)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, strokeWidth * 2.4);
      final outline = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeJoin = StrokeJoin.round
        ..color = const Color(0xFFE50914).withOpacity(hexAlpha);
      canvas.drawPath(path, glow);
      canvas.drawPath(path, outline);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _SynapseIntroPainter oldDelegate) => oldDelegate.progress != progress;
}
