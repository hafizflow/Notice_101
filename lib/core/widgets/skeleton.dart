import 'package:material_ui/material_ui.dart';

import 'package:notice_101/core/theme/app_theme.dart';

/// Sweeps a soft highlight across its child (the "shimmer" look) without a
/// package: one repeating AnimationController driving a ShaderMask.
class Shimmer extends StatefulWidget {
  const Shimmer({required this.child, super.key});

  final Widget child;

  @override
  State<Shimmer> createState() => _ShimmerState();
}

class _ShimmerState extends State<Shimmer> with SingleTickerProviderStateMixin {
  static const Duration _period = Duration(milliseconds: 1400);

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: _period,
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Respect "reduce motion": keep the placeholders, drop the sweep.
    if (MediaQuery.disableAnimationsOf(context)) return widget.child;
    final colors = context.appColors;
    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) => ShaderMask(
        blendMode: BlendMode.srcATop,
        shaderCallback: (bounds) => LinearGradient(
          colors: [
            colors.skeletonBase,
            colors.skeletonHighlight,
            colors.skeletonBase,
          ],
          stops: const [0.35, 0.5, 0.65],
          transform: _SlideGradient(_controller.value),
        ).createShader(bounds),
        child: child,
      ),
    );
  }
}

class _SlideGradient extends GradientTransform {
  const _SlideGradient(this.progress);

  final double progress;

  @override
  Matrix4 transform(Rect bounds, {TextDirection? textDirection}) =>
      Matrix4.translationValues(bounds.width * (progress * 2 - 1), 0, 0);
}

/// A grey placeholder block.
class SkeletonBox extends StatelessWidget {
  const SkeletonBox({
    required this.height,
    this.width,
    this.widthFactor,
    this.radius,
    super.key,
  });

  final double height;
  final double? width;

  /// Fraction of the available width (used when [width] is null).
  final double? widthFactor;
  final double? radius;

  @override
  Widget build(BuildContext context) {
    final box = DecoratedBox(
      decoration: BoxDecoration(
        color: context.appColors.skeletonBase,
        borderRadius: BorderRadius.circular(radius ?? context.spacing.radiusSm),
      ),
      child: SizedBox(width: width, height: height),
    );
    if (width != null || widthFactor == null) return box;
    return FractionallySizedBox(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: widthFactor,
      child: box,
    );
  }
}
