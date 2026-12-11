import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/catalog/tmdb.dart';
import '../../data/profiles/profiles.dart';
import '../profiles/profiles_page.dart' show WhoIsWatchingPage;
import 'shell.dart';

/// SynapseMax intro: the supplied pure-black, red-hexagon reveal with its supplied sound.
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
  final AudioPlayer _sound = AudioPlayer();
  bool _leaving = false;

  @override
  void initState() {
    super.initState();
    HomeFeed.instance.warmUp();
    unawaited(_playIntroSound());
    _controller.forward().whenComplete(_goHome);
  }

  Future<void> _playIntroSound() async {
    try {
      await _sound.setReleaseMode(ReleaseMode.stop);
      await _sound.play(BytesSource(base64Decode(_introSoundBase64)));
    } catch (_) {
      // The intro still plays silently if the device audio service is unavailable.
    }
  }

  void _goHome() {
    if (_leaving || !mounted) return;
    _leaving = true;
    unawaited(_sound.stop());
    Navigator.of(context).pushReplacement(PageRouteBuilder(
      transitionDuration: const Duration(milliseconds: 500),
      pageBuilder: (_, _, _) => Profiles.askNow
          ? WhoIsWatchingPage(atStart: true, then: () => const AppShell())
          : const AppShell(),
      transitionsBuilder: (_, a, _, child) {
        final t = CurvedAnimation(parent: a, curve: Curves.easeOutCubic);
        return FadeTransition(
          opacity: t,
          child: ScaleTransition(scale: Tween(begin: 1.02, end: 1.0).animate(t), child: child),
        );
      },
    ));
  }

  @override
  void dispose() {
    _controller.dispose();
    unawaited(_sound.dispose());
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
            builder: (context, _) {
              final exit = Curves.easeInCubic.transform(
                ((_controller.value - .92) / .08).clamp(0.0, 1.0),
              );
              return Opacity(
                opacity: 1 - exit,
                child: Transform.scale(
                  scale: 1 + exit * .06,
                  child: CustomPaint(
                    painter: _SynapseIntroPainter(progress: _controller.value),
                    child: const SizedBox.expand(),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    ),
  );
}

class _SynapseIntroPainter extends CustomPainter {
  const _SynapseIntroPainter({required this.progress});
  final double progress;

  static const _red = Color(0xFFE50914);
  static const _white = Color(0xFFFFFFFF);
  static const _duration = 2.35;
  static const _easeSilk = Cubic(0.16, 1, 0.3, 1);
  static const _easeRoll = Cubic(0.22, 1, 0.36, 1);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawColor(Colors.black, BlendMode.src);
    final t = progress * _duration;
    final unit = size.height * .88;
    final radius = unit * .052;
    final stroke = unit * .0068;
    final fontSize = unit * .106;
    final gap = unit * .034;
    final textPainter = TextPainter(
      text: TextSpan(
        text: 'Synapse',
        style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.w700, color: _white, letterSpacing: -1),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final hexWidth = radius * math.sqrt(3);
    final lockupWidth = hexWidth + gap + textPainter.width;
    final finalHexX = (size.width - lockupWidth) / 2 + hexWidth / 2;
    final finalTextX = finalHexX + hexWidth / 2 + gap;
    final centerY = size.height / 2;

    var hexX = size.width / 2;
    var hexScale = 1.0;
    var hexAlpha = 1.0;
    var hexAngle = 0.0;

    if (t < .03) {
      hexAlpha = 0;
      hexScale = 22;
    } else if (t < .66) {
      final p = ((t - .03) / .63).clamp(0.0, 1.0);
      final e = _easeSilk.transform(p);
      hexAlpha = math.min(1, p / .15);
      hexScale = 22 * math.pow(1 / 22, e).toDouble();
    } else if (t < 1.16) {
      final p = ((t - .66) / .50).clamp(0.0, 1.0);
      final e = _easeRoll.transform(p);
      hexX = size.width / 2 + (finalHexX - size.width / 2) * e;
      hexAngle = -math.pi * 2 * e;
    } else {
      hexX = finalHexX;
      hexAngle = -math.pi * 2;
    }

    // The source animation's single expanding red pulse.
    if (t >= .56 && t <= 1.14) {
      final p = ((t - .56) / .58).clamp(0.0, 1.0);
      final e = _easeSilk.transform(p);
      final ringRadius = radius * (.95 + 1.55 * e);
      final alpha = .65 * (1 - e);
      canvas.drawCircle(
        Offset(size.width / 2, centerY),
        ringRadius,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = unit * .0042
          ..color = _red.withValues(alpha: alpha),
      );
    }

    // Synapse wordmark reveals only after the hexagon begins moving into its final position.
    if (t >= .70) {
      final p = ((t - .70) / .48).clamp(0.0, 1.0);
      final e = _easeRoll.transform(p);
      final slide = -unit * .035 * (1 - e);
      final clipWidth = (textPainter.width + unit * .04) * e;
      canvas.save();
      canvas.clipRect(Rect.fromLTWH(finalTextX - unit * .01, centerY - fontSize, clipWidth, fontSize * 2));
      textPainter.paint(canvas, Offset(finalTextX + slide, centerY - textPainter.height / 2 + fontSize * .04));
      canvas.restore();
    }

    if (hexAlpha > 0) {
      final path = Path();
      for (var i = 0; i < 6; i++) {
        final angle = math.pi / 3 * i - math.pi / 2;
        final point = Offset(math.cos(angle) * radius, math.sin(angle) * radius);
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
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke * 2.2
          ..strokeJoin = StrokeJoin.round
          ..color = _red.withValues(alpha: .28)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, stroke * 2.4),
      );
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke
          ..strokeJoin = StrokeJoin.round
          ..color = _red.withValues(alpha: hexAlpha),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _SynapseIntroPainter oldDelegate) => oldDelegate.progress != progress;
}

const String _introSoundBase64 = '''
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
''';

