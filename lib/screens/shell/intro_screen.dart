import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/catalog/tmdb.dart';
import '../../data/profiles/profiles.dart';
import '../profiles/profiles_page.dart' show WhoIsWatchingPage;
import 'shell.dart';

/// SynapseMax boot mark: a red hollow hexagon draws on black, then the wordmark appears.
class IntroScreen extends StatefulWidget {
  const IntroScreen({super.key});

  @override
  State<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends State<IntroScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
    animationBehavior: AnimationBehavior.preserve,
  );
  bool _leaving = false;

  @override
  void initState() {
    super.initState();
    HomeFeed.instance.warmUp();
    _controller.forward().whenComplete(_goHome);
  }

  void _goHome() {
    if (_leaving || !mounted) return;
    _leaving = true;
    Navigator.of(context).pushReplacement(PageRouteBuilder(
      transitionDuration: const Duration(milliseconds: 450),
      pageBuilder: (_, _, _) => Profiles.askNow
          ? WhoIsWatchingPage(atStart: true, then: () => const AppShell())
          : const AppShell(),
      transitionsBuilder: (_, animation, _, child) => FadeTransition(
        opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
        child: child,
      ),
    ));
  }

  @override
  void dispose() {
    _controller.dispose();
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
              final t = _controller.value;
              final markProgress = Curves.easeInOutCubic.transform((t / .68).clamp(0.0, 1.0));
              final wordProgress = Curves.easeOutCubic.transform(((t - .56) / .28).clamp(0.0, 1.0));
              final pulse = 1 + (t > .68 ? .012 * (1 - (t - .68) / .32) : 0);
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Transform.scale(
                      scale: pulse,
                      child: CustomPaint(
                        size: const Size(164, 164),
                        painter: _HexagonPainter(progress: markProgress),
                      ),
                    ),
                    const SizedBox(height: 34),
                    Opacity(
                      opacity: wordProgress,
                      child: Transform.translate(
                        offset: Offset(0, 10 * (1 - wordProgress)),
                        child: const Text(
                          'SYNAPSEMAX',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 23,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 5,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    ),
  );
}

class _HexagonPainter extends CustomPainter {
  const _HexagonPainter({required this.progress});
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * .39;
    final points = List<Offset>.generate(6, (i) {
      final angle = -3.141592653589793 / 2 + i * 3.141592653589793 / 3;
      return center + Offset(radius * _cos(angle), radius * _sin(angle));
    });
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (final point in points.skip(1)) {
      path.lineTo(point.dx, point.dy);
    }
    path.close();
    final metric = path.computeMetrics().first;
    final partial = metric.extractPath(0, metric.length * progress);
    canvas.drawPath(
      partial,
      Paint()
        ..color = const Color(0xFFE32636)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  static double _cos(double value) => value == 0 ? 1 : _trig(value, true);
  static double _sin(double value) => _trig(value, false);
  static double _trig(double value, bool cosine) {
    // The six angles are exact multiples of 60 degrees; this avoids an extra math import.
    final normalized = ((value / (3.141592653589793 / 3)).round() % 6 + 6) % 6;
    const cosValues = [1.0, .5, -.5, -1.0, -.5, .5];
    const sinValues = [0.0, .866025403784, .866025403784, 0.0, -.866025403784, -.866025403784];
    return cosine ? cosValues[normalized] : sinValues[normalized];
  }

  @override
  bool shouldRepaint(_HexagonPainter old) => old.progress != progress;
}
