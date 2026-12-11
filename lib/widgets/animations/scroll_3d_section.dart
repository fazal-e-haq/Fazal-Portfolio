import 'package:flutter/material.dart';

/// A non-blocking, scroll-linked paper reveal. The child stays laid out and
/// readable, and only its paint transform changes as it enters the viewport.
class Scroll3DSection extends StatelessWidget {
  const Scroll3DSection({
    super.key,
    required this.child,
    this.scrollController,
    this.padding = EdgeInsets.zero,
    this.diagonalDirection = 1,
  });

  final Widget child;
  final ScrollController? scrollController;
  final EdgeInsetsGeometry padding;
  final int diagonalDirection;

  @override
  Widget build(BuildContext context) {
    final controller = scrollController;
    final sheet = RepaintBoundary(child: child);
    final viewport = MediaQuery.sizeOf(context);
    return Padding(
      padding: padding,
      child: controller == null || MediaQuery.disableAnimationsOf(context)
          ? sheet
          : AnimatedBuilder(
              animation: controller,
              child: sheet,
              builder: (_, child) {
                final box = context.findRenderObject();
                if (!controller.hasClients ||
                    box is! RenderBox ||
                    !box.hasSize) {
                  return child!;
                }
                final top = box.localToGlobal(Offset.zero).dy;
                final phase =
                    ((top - viewport.height * 0.64) / (viewport.height * 0.34))
                        .clamp(0.0, 1.0);
                if (phase == 0) return child!;
                final eased = Curves.easeInOutCubic.transform(phase);
                final wide = viewport.width >= 800;
                return Transform.translate(
                  offset: Offset(
                    wide ? 14 * eased * diagonalDirection : 0,
                    28 * eased,
                  ),
                  child: Transform.rotate(
                    angle: wide ? 0.012 * eased * diagonalDirection : 0,
                    alignment: Alignment.topCenter,
                    child: child,
                  ),
                );
              },
            ),
    );
  }
}

typedef SketchScrollSection = Scroll3DSection;
