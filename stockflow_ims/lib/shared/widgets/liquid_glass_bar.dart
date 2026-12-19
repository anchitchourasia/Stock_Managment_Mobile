import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// Flow-Tab-Bar-inspired Liquid Glass navigation dock powered by
/// `shaders/liquid_glass.frag`: animates only during tab transitions
/// (zero idle GPU/CPU cost) with cached shader instance and `RepaintBoundary`.
class LiquidGlassBar extends StatefulWidget {
  const LiquidGlassBar({
    super.key,
    required this.activeIndex,
    required this.child,
    this.tabCount = 5,
    this.height = 92,
  });

  final int activeIndex;
  final Widget child;
  final int tabCount;
  final double height;

  static const List<Color> tabLights = [
    Color(0xFF8C66FF), // Home: Violet
    Color(0xFF33BFFF), // Dashboard: Cyan
    Color(0xFFFF9E33), // Center QR: Amber
    Color(0xFFFF5299), // Inventory/Requests: Pink
    Color(0xFF4DFFAE), // More: Mint
  ];

  @override
  State<LiquidGlassBar> createState() => _LiquidGlassBarState();
}

class _LiquidGlassBarState extends State<LiquidGlassBar>
    with SingleTickerProviderStateMixin {
  static Future<ui.FragmentProgram>? _programFuture;

  late final AnimationController _moveController;
  ui.FragmentShader? _shader;

  int _fromIndex = 0;
  int _toIndex = 0;
  double _fromX = 0.1;
  double _toX = 0.1;
  double _moveDurationSec = 0.52;
  Color _fromColor = LiquidGlassBar.tabLights[0];
  Color _toColor = LiquidGlassBar.tabLights[0];

  double _normXFor(int index) {
    final count = math.max(1, widget.tabCount);
    return (index.clamp(0, count - 1) + 0.5) / count;
  }

  Color _colorFor(int index) {
    return LiquidGlassBar.tabLights[index % LiquidGlassBar.tabLights.length];
  }

  double _moveLengthSec(int jump) => jump <= 1 ? 0.45 : (jump <= 3 ? 0.58 : 0.65);

  @override
  void initState() {
    super.initState();
    _fromIndex = widget.activeIndex;
    _toIndex = widget.activeIndex;
    _fromX = _normXFor(widget.activeIndex);
    _toX = _fromX;
    _fromColor = _colorFor(widget.activeIndex);
    _toColor = _fromColor;

    _moveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 950),
      value: 1.0,
    );

    _programFuture ??= ui.FragmentProgram.fromAsset('shaders/liquid_glass.frag');
    _programFuture!.then((prog) {
      if (mounted) {
        setState(() => _shader = prog.fragmentShader());
      }
    }).catchError((_) {});
  }

  @override
  void didUpdateWidget(covariant LiquidGlassBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.activeIndex != widget.activeIndex) {
      final elapsedSec = _moveController.value * (_moveDurationSec + 0.45);
      final k = (elapsedSec / _moveDurationSec).clamp(0.0, 1.0);
      final u = Curves.easeInOutCubic.transform(k);

      _fromX = ui.lerpDouble(_fromX, _toX, u) ?? _toX;
      _fromColor = Color.lerp(_fromColor, _toColor, u) ?? _toColor;
      _fromIndex = _toIndex;
      _toIndex = widget.activeIndex;
      _toX = _normXFor(widget.activeIndex);
      _toColor = _colorFor(widget.activeIndex);

      final jump = (_toIndex - _fromIndex).abs();
      _moveDurationSec = _moveLengthSec(jump);
      _moveController.duration = Duration(
        milliseconds: ((_moveDurationSec + 0.45) * 1000).round(),
      );

      if (MediaQuery.disableAnimationsOf(context)) {
        _moveController.value = 1.0;
      } else {
        _moveController.forward(from: 0.0);
      }
    }
  }

  @override
  void dispose() {
    _shader?.dispose();
    _moveController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 10),
      height: widget.height,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(34),
              child: BackdropFilter(
                filter: ui.ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                child: _shader != null
                    ? RepaintBoundary(
                        child: AnimatedBuilder(
                          animation: _moveController,
                          builder: (context, _) {
                            final totalSec = _moveDurationSec + 0.45;
                            final tSec = _moveController.value * totalSec;
                            final k = (tSec / _moveDurationSec).clamp(0.0, 1.0);
                            final u = Curves.easeInOutCubic.transform(k);
                            final beadX = ui.lerpDouble(_fromX, _toX, u)!;

                            double rise;
                            if (k < 1.0) {
                              final dive = math.sin(
                                math.pi * math.min(1.0, k * 1.08),
                              );
                              rise = 1.0 -
                                  0.9 * math.pow(dive, 0.7).toDouble();
                            } else {
                              final after = tSec - _moveDurationSec;
                              rise = 1.0 +
                                  0.06 *
                                      math.exp(-after * 9.0) *
                                      math.sin(after * 22.0);
                            }

                            final jump = (_toIndex - _fromIndex).abs();
                            final stretch = 1.0 +
                                0.55 *
                                    math.sin(math.pi * k) *
                                    (jump > 1 ? 1.25 : 1.0);

                            final light = Color.lerp(_fromColor, _toColor, u)!;
                            final tapAge =
                                _moveController.isAnimating ? tSec : -1.0;
                            final sw = ((tSec - _moveDurationSec * 0.9) / 0.45)
                                .clamp(0.0, 1.0);

                            return CustomPaint(
                              painter: _FlowLiquidPainter(
                                shader: _shader!,
                                timeSeconds: _toIndex * 1.3,
                                beadX: beadX,
                                rise: rise,
                                stretch: stretch,
                                acc: light,
                                tapX: _toX,
                                tapAge: tapAge,
                                sw: sw,
                              ),
                            );
                          },
                        ),
                      )
                    : DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(34),
                          color: Colors.black.withValues(alpha: 0.55),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.24),
                          ),
                        ),
                      ),
              ),
            ),
          ),
          SizedBox(
            height: 66,
            child: widget.child,
          ),
        ],
      ),
    );
  }
}

class _FlowLiquidPainter extends CustomPainter {
  const _FlowLiquidPainter({
    required this.shader,
    required this.timeSeconds,
    required this.beadX,
    required this.rise,
    required this.stretch,
    required this.acc,
    required this.tapX,
    required this.tapAge,
    required this.sw,
  });

  final ui.FragmentShader shader;
  final double timeSeconds;
  final double beadX;
  final double rise;
  final double stretch;
  final Color acc;
  final double tapX;
  final double tapAge;
  final double sw;

  @override
  void paint(Canvas canvas, Size size) {
    shader.setFloat(0, size.width);
    shader.setFloat(1, size.height);
    shader.setFloat(2, timeSeconds);
    shader.setFloat(3, beadX);
    shader.setFloat(4, rise);
    shader.setFloat(5, stretch);
    shader.setFloat(6, acc.r);
    shader.setFloat(7, acc.g);
    shader.setFloat(8, acc.b);
    shader.setFloat(9, tapX);
    shader.setFloat(10, tapAge);
    shader.setFloat(11, sw);
    canvas.drawRect(Offset.zero & size, Paint()..shader = shader);
  }

  @override
  bool shouldRepaint(covariant _FlowLiquidPainter oldDelegate) =>
      oldDelegate.beadX != beadX ||
      oldDelegate.rise != rise ||
      oldDelegate.stretch != stretch ||
      oldDelegate.acc != acc ||
      oldDelegate.tapAge != tapAge ||
      oldDelegate.sw != sw;
}

/// Provides the extra bottom clearance needed by nested [Scaffold] FABs
/// when rendered inside an `extendBody: true` shell with [LiquidGlassBar].
class LiquidGlassBarInset extends InheritedWidget {
  const LiquidGlassBarInset({
    super.key,
    required this.bottomInset,
    required super.child,
  });

  final double bottomInset;

  static double of(BuildContext context) {
    final widget =
        context.dependOnInheritedWidgetOfExactType<LiquidGlassBarInset>();
    return widget?.bottomInset ?? 0.0;
  }

  @override
  bool updateShouldNotify(covariant LiquidGlassBarInset oldWidget) =>
      oldWidget.bottomInset != bottomInset;
}
