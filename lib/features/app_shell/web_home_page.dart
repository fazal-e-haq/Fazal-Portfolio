import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/constants/app_sizes.dart';
import '../../core/themes/theme.dart';
import '../introduction/introduction_section.dart';
import '../about/about_section.dart';
import '../project/projects_section.dart';
import '../contact/contact_section.dart';
import '../../widgets/animations/scroll_3d_section.dart';
import '../../widgets/nav_bar_widget.dart';
import '../../widgets/bottom_nav_bar_widget.dart';
import 'scroll_coordinator_controller.dart';

/// Main single-page scrollable portfolio shell.
///
/// Coordinates smooth scrolling across all 4 sections ([Introduction], [AboutSection],
/// [ProjectsSection], and [ContactSection]) using [ScrollCoordinatorController] (GetX)
/// and wraps each section in a [Scroll3DSection] ([SketchScrollSection]) for a smooth,
/// flat sketchbook page reveal.
class WebHomePage extends StatefulWidget {
  const WebHomePage({super.key});

  @override
  State<WebHomePage> createState() => _WebHomePageState();
}

class _WebHomePageState extends State<WebHomePage> {
  late final ScrollCoordinatorController _scrollCoordinator;

  /// Global keys registered with [ScrollCoordinatorController] for navbar navigation
  /// and active section detection.
  final List<GlobalKey> _sectionKeys = [
    GlobalKey(),
    GlobalKey(),
    GlobalKey(),
    GlobalKey(),
  ];

  @override
  void initState() {
    super.initState();
    _scrollCoordinator = Get.put(ScrollCoordinatorController());
    _scrollCoordinator.registerKeys(_sectionKeys);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isMobile = AppSizes.isMobile(constraints);
        final double screenHeight = MediaQuery.of(context).size.height;

        // Responsive breathing space between portfolio sections
        final double sectionGap = isMobile
            ? (screenHeight * 0.12).clamp(70.0, 120.0)
            : (screenHeight * 0.14).clamp(90.0, 140.0);
        final double introToAboutGap = isMobile ? 12.0 : 20.0;

        return Scaffold(
          backgroundColor: AppColors.background,
          extendBodyBehindAppBar: true,
          extendBody: true,
          appBar: (!isMobile) ? const NavBarWidget() : null,
          bottomNavigationBar: isMobile ? const BottomNavBarWidget() : null,
          body: ScrollConfiguration(
            behavior: ScrollConfiguration.of(context)
                .copyWith(scrollbars: false),
            child: Stack(
              children: [
                SingleChildScrollView(
                  controller: _scrollCoordinator.scrollController,
                  physics: const ClampingScrollPhysics(),
                  child: Column(
                    children: [
                      KeyedSubtree(
                        key: _sectionKeys[0],
                        child: Introduction(
                          scrollController: _scrollCoordinator.scrollController,
                          onViewWork: () =>
                              _scrollCoordinator.scrollToSection(2),
                          onDiscussProject: () =>
                              _scrollCoordinator.scrollToSection(3),
                        ),
                      ),
                      SizedBox(height: introToAboutGap),
                      KeyedSubtree(
                        key: _sectionKeys[1],
                        child: Scroll3DSection(
                          scrollController: _scrollCoordinator.scrollController,
                          diagonalDirection: 1,
                          padding: EdgeInsets.only(
                            top: isMobile ? 12.0 : 20.0,
                            bottom: isMobile ? 36.0 : 48.0,
                          ),
                          child: const AboutSection(),
                        ),
                      ),
                      SizedBox(height: sectionGap),
                      KeyedSubtree(
                        key: _sectionKeys[2],
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 48),
                          child: ProjectsSection(
                            scrollController:
                                _scrollCoordinator.scrollController,
                          ),
                        ),
                      ),
                      SizedBox(height: sectionGap),
                      KeyedSubtree(
                        key: _sectionKeys[3],
                        child: Scroll3DSection(
                          scrollController: _scrollCoordinator.scrollController,
                          diagonalDirection: 1,
                          padding: const EdgeInsets.symmetric(vertical: 48.0),
                          child: const ContactSection(),
                        ),
                      ),
                      if (isMobile) const SizedBox(height: 120),
                    ],
                  ),
                ),
                if (!MediaQuery.disableAnimationsOf(context))
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 0,
                    child: _ReadingProgress(
                      controller: _scrollCoordinator.scrollController,
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Separate paint layer: changing scroll position does not rebuild the page.
class _ReadingProgress extends StatelessWidget {
  const _ReadingProgress({required this.controller});

  final ScrollController controller;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: RepaintBoundary(
        child: SizedBox(
          height: 3,
          child: CustomPaint(painter: _ProgressInk(controller)),
        ),
      ),
    );
  }
}

class _ProgressInk extends CustomPainter {
  _ProgressInk(this.controller) : super(repaint: controller);

  final ScrollController controller;

  @override
  void paint(Canvas canvas, Size size) {
    if (!controller.hasClients || !controller.position.hasContentDimensions)
      return;
    final max = controller.position.maxScrollExtent;
    if (max <= 0) return;
    final progress = (controller.offset / max).clamp(0.0, 1.0);
    if (progress == 0) return;
    canvas.drawLine(
      Offset(0, size.height / 2),
      Offset(size.width * progress, size.height / 2),
      Paint()
        ..color = AppColors.textSecondary
        ..strokeWidth = size.height
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_ProgressInk oldDelegate) =>
      oldDelegate.controller != controller;
}
