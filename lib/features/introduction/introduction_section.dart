import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/link.dart';

import '../../core/constants/app_sizes.dart';
import '../../core/themes/theme.dart';
import '../../services/resume_downloader.dart';
import '../../widgets/sketch_painter.dart';

/// The message and actions are immediately readable; only the artwork moves.
class Introduction extends StatelessWidget {
  const Introduction({
    super.key,
    this.scrollController,
    this.onViewWork,
    this.onDiscussProject,
  });

  final ScrollController? scrollController;
  final VoidCallback? onViewWork;
  final VoidCallback? onDiscussProject;

  static const _portrait = 'assets/Images/my-image/my-pic.webp';

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, viewport) {
        final wide = viewport.maxWidth >= 900;
        final art = _PortraitStage(
          scrollController: scrollController,
          compact: !wide,
        );
        final content = _TitleBlock(
          wide: wide,
          onViewWork: onViewWork,
          onDiscussProject: onDiscussProject,
        );
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1320),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                wide ? 64 : 24,
                AppSizes.isMobile(viewport) ? 42 : 126,
                wide ? 64 : 24,
                wide ? 68 : 34,
              ),
              child: wide
                  ? Row(
                      children: [
                        Expanded(flex: 11, child: content),
                        const SizedBox(width: 44),
                        Expanded(flex: 9, child: art),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [content, const SizedBox(height: 32), art],
                    ),
            ),
          ),
        );
      },
    );
  }
}

class _TitleBlock extends StatelessWidget {
  const _TitleBlock({
    required this.wide,
    required this.onViewWork,
    required this.onDiscussProject,
  });

  final bool wide;
  final VoidCallback? onViewWork;
  final VoidCallback? onDiscussProject;

  ButtonStyle _actionStyle(BuildContext context, {required bool primary}) {
    final ink = primary ? AppColors.background : AppColors.textMain;
    final focusRing = primary ? AppColors.textMain : AppColors.textSecondary;
    return ButtonStyle(
      animationDuration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 130),
      minimumSize: const WidgetStatePropertyAll(Size(48, 48)),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      ),
      foregroundColor: WidgetStatePropertyAll(ink),
      backgroundColor: WidgetStatePropertyAll(
        primary ? AppColors.textMain : Colors.transparent,
      ),
      shape: const WidgetStatePropertyAll(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(13)),
        ),
      ),
      side: WidgetStateProperty.resolveWith(
        (states) => BorderSide(
          color: states.contains(WidgetState.focused)
              ? focusRing
              : AppColors.textMain,
          width: states.contains(WidgetState.focused) ? 2.5 : 1,
        ),
      ),
      overlayColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.pressed))
          return ink.withValues(alpha: .2);
        if (states.contains(WidgetState.focused))
          return ink.withValues(alpha: .16);
        if (states.contains(WidgetState.hovered))
          return ink.withValues(alpha: .09);
        return Colors.transparent;
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '01 / FAZAL-E-HAQ    •    FLUTTER DEVELOPER',
          style: TextStyle(
            fontSize: 15,
            letterSpacing: 1.6,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 15),
        Semantics(
          header: true,
          child: Text(
            'From Figma\nto Flutter.',
            style: TextStyle(
              color: AppColors.textMain,
              fontSize: wide ? 80 : 49,
              fontWeight: FontWeight.w800,
              height: 0.98,
            ),
          ),
        ),
        const SizedBox(height: 12),
        const SketchDivider(width: 164, height: 8, seed: 14),
        const SizedBox(height: 22),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 450),
          child: const Text(
            'I turn designs into responsive mobile and web apps, from the first prototype to a working product.',
            style: TextStyle(
              fontSize: 21,
              height: 1.35,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        const SizedBox(height: 28),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            if (onDiscussProject != null)
              FilledButton.icon(
                onPressed: onDiscussProject,
                style: _actionStyle(context, primary: true),
                icon: const Icon(CupertinoIcons.arrow_up_right, size: 18),
                label: const Text('Discuss a project'),
              ),
            if (onViewWork != null)
              OutlinedButton.icon(
                onPressed: onViewWork,
                style: _actionStyle(context, primary: false),
                icon: const Icon(CupertinoIcons.arrow_down_right, size: 18),
                label: const Text('View my work'),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 16,
          children: [
            Link(
              uri: Uri.https('copyflutter.com'),
              target: LinkTarget.blank,
              builder: (context, followLink) => TextButton(
                onPressed: followLink,
                child: const Text('See CopyFlutter live ↗'),
              ),
            ),
            TextButton(
              onPressed: downloadResume,
              child: const Text('Download résumé'),
            ),
          ],
        ),
      ],
    );
  }
}

class _PortraitStage extends StatelessWidget {
  const _PortraitStage({required this.scrollController, required this.compact});

  final ScrollController? scrollController;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final portrait = RepaintBoundary(
      child: Image.asset(
        Introduction._portrait,
        fit: BoxFit.contain,
        alignment: Alignment.bottomCenter,
        filterQuality: FilterQuality.low,
        excludeFromSemantics: true,
      ),
    );
    final artwork = reduceMotion
        ? portrait
        : TweenAnimationBuilder<double>(
            duration: const Duration(milliseconds: 650),
            tween: Tween(begin: 0, end: 1),
            curve: Curves.easeOutCubic,
            child: portrait,
            builder: (context, settled, child) => Transform.translate(
              offset: Offset(0, (1 - settled) * 18),
              child: Transform.rotate(
                angle: (1 - settled) * 0.035,
                child: child,
              ),
            ),
          );
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: compact ? 380 : 540),
        child: AspectRatio(
          aspectRatio: 1.08,
          child: Semantics(
            image: true,
            label: 'Pencil portrait of Fazal-e-Haq',
            child: Stack(
              fit: StackFit.expand,
              clipBehavior: Clip.hardEdge,
              children: [
                Positioned.fill(
                  top: 12,
                  bottom: 12,
                  left: 12,
                  right: 12,
                  child: Transform.rotate(
                    angle: -0.035,
                    child: const CustomPaint(
                      painter: SketchBorderPainter(
                        color: AppColors.textMuted,
                        backgroundColor: Color(0xFFF7E6C5),
                        strokeWidth: 1.8,
                        borderRadius: 22,
                        wobble: 1.8,
                        seed: 67,
                      ),
                    ),
                  ),
                ),
                Positioned.fill(
                  top: 23,
                  bottom: 22,
                  left: 19,
                  right: 19,
                  child: reduceMotion || scrollController == null
                      ? artwork
                      : AnimatedBuilder(
                          animation: scrollController!,
                          child: artwork,
                          builder: (context, child) {
                            final controller = scrollController!;
                            final t = controller.hasClients
                                ? (controller.offset / 420).clamp(0.0, 1.0)
                                : 0.0;
                            return Transform.translate(
                              offset: Offset(0, t * (compact ? 15 : 34)),
                              child: Transform.rotate(
                                angle: t * 0.025,
                                child: child,
                              ),
                            );
                          },
                        ),
                ),
                Positioned(
                  left: 28,
                  bottom: 25,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      border: Border.all(color: AppColors.textMuted),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      child: Text('FIG. 01  /  SELF PORTRAIT'),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
