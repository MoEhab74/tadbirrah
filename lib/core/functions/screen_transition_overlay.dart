import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Plays a smooth full-screen expanding circle sweep across the entire app,
/// runs [onApplyChange] while the screen is covered (hiding any rebuild flash),
/// then fades out cleanly to reveal the updated Theme or Language.
Future<void> runScreenSweepTransition(
  BuildContext context, {
  required Color sweepColor,
  required IconData icon,
  required Color iconColor,
  required VoidCallback onApplyChange,
}) async {
  final overlay = Overlay.of(context, rootOverlay: true);
  late OverlayEntry entry;

  entry = OverlayEntry(
    builder: (_) => _ScreenSweepWidget(
      sweepColor: sweepColor,
      icon: icon,
      iconColor: iconColor,
      onCovered: onApplyChange,
      onFinished: () => entry.remove(),
    ),
  );

  overlay.insert(entry);
}

class _ScreenSweepWidget extends StatefulWidget {
  const _ScreenSweepWidget({
    required this.sweepColor,
    required this.icon,
    required this.iconColor,
    required this.onCovered,
    required this.onFinished,
  });

  final Color sweepColor;
  final IconData icon;
  final Color iconColor;
  final VoidCallback onCovered;
  final VoidCallback onFinished;

  @override
  State<_ScreenSweepWidget> createState() => _ScreenSweepWidgetState();
}

class _ScreenSweepWidgetState extends State<_ScreenSweepWidget>
    with TickerProviderStateMixin {
  late final AnimationController _expandController;
  late final AnimationController _fadeController;

  @override
  void initState() {
    super.initState();
    _expandController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 340),
    );
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 240),
    );
    _runSequence();
  }

  Future<void> _runSequence() async {
    // Step 1: Expand the circle to sweep across the entire screen.
    await _expandController.forward();
    if (!mounted) return;

    // Step 2: Apply Theme / Language change while the screen is fully covered.
    widget.onCovered();

    // Give Flutter 1 brief beat to paint the new Theme / Locale underneath.
    await Future.delayed(const Duration(milliseconds: 110));
    if (!mounted) return;

    // Step 3: Fade out smoothly to reveal the new Theme / Language.
    await _fadeController.forward();
    if (mounted) widget.onFinished();
  }

  @override
  void dispose() {
    _expandController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final expand = CurvedAnimation(
      parent: _expandController,
      curve: Curves.easeInOutCubic,
    );
    final fadeOut = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOut,
    );

    return IgnorePointer(
      child: AnimatedBuilder(
        animation: Listenable.merge([expand, fadeOut]),
        builder: (context, _) {
          return Opacity(
            opacity: 1.0 - fadeOut.value,
            child: ClipPath(
              clipper: _CircleSweepClipper(progress: expand.value),
              child: Container(
                color: widget.sweepColor,
                child: Center(
                  child: ScaleTransition(
                    scale: Tween<double>(begin: 0.7, end: 1.0).animate(expand),
                    child: Container(
                      width: 68.w,
                      height: 68.w,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: widget.iconColor.withValues(alpha: 0.14),
                        border: Border.all(
                          color: widget.iconColor.withValues(alpha: 0.25),
                        ),
                      ),
                      child: Icon(
                        widget.icon,
                        size: 32.sp,
                        color: widget.iconColor,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Clips the overlay to an expanding circle growing from the bottom-center
/// until it covers the full diagonal of the screen.
class _CircleSweepClipper extends CustomClipper<Path> {
  final double progress;

  const _CircleSweepClipper({required this.progress});

  @override
  Path getClip(Size size) {
    final center = Offset(size.width / 2, size.height * 0.72);
    final maxRadius = sqrt(size.width * size.width + size.height * size.height);
    final radius = maxRadius * progress;

    return Path()..addOval(Rect.fromCircle(center: center, radius: radius));
  }

  @override
  bool shouldReclip(_CircleSweepClipper oldClipper) =>
      oldClipper.progress != progress;
}
