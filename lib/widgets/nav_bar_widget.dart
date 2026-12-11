import 'package:fazal_portfolio/core/themes/theme.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../models/nav_bar_item_model.dart';
import '../features/app_shell/navigation_controller.dart';
import '../features/app_shell/scroll_coordinator_controller.dart';
import 'sketch_painter.dart';
import '../services/analytics_service.dart';

class NavBarWidget extends StatelessWidget implements PreferredSizeWidget {
  const NavBarWidget({super.key});

  static const List<NavBarItem> items = [
    NavBarItem(title: 'Home', index: 0, icon: CupertinoIcons.home),
    NavBarItem(
      title: 'About',
      index: 1,
      icon: CupertinoIcons.person_crop_circle,
    ),
    NavBarItem(title: 'Work', index: 2, icon: CupertinoIcons.briefcase),
    NavBarItem(title: 'Contact', index: 3, icon: CupertinoIcons.mail),
  ];

  @override
  Widget build(BuildContext context) {
    return AppBar(
      automaticallyImplyLeading: false,
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      forceMaterialTransparency: true,
      scrolledUnderElevation: 0,
      elevation: 0,
      centerTitle: true,
      toolbarHeight: 96,
      title: Container(
        height: 68,
        margin: const EdgeInsets.only(top: 14),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
        child: CustomPaint(
          painter: SketchBorderPainter(
            color: AppColors.textMain,
            backgroundColor: AppColors.background.withValues(alpha: 0.95),
            strokeWidth: 2.2,
            borderRadius: 28.0,
            wobble: 1.9,
            seed: 23,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Obx(() {
              final int currentIndex =
                  Get.isRegistered<ScrollCoordinatorController>()
                  ? Get.find<ScrollCoordinatorController>()
                        .activeSectionIndex
                        .value
                  : (Get.isRegistered<NavigationController>()
                        ? Get.find<NavigationController>().currentIndex
                        : 0);

              return Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: List.generate(items.length, (index) {
                  final item = items[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: NavBarButton(
                      title: item.title,
                      pageIndex: item.index,
                      icon: item.icon,
                      isSelected: currentIndex == item.index,
                    ),
                  );
                }),
              );
            }),
          ),
        ),
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(96);
}

class NavBarButton extends StatelessWidget {
  const NavBarButton({
    super.key,
    required this.title,
    required this.pageIndex,
    required this.icon,
    this.isSelected = false,
  });

  final String title;
  final int pageIndex;
  final IconData icon;
  final bool isSelected;

  void _activate() {
    AnalyticsService.logNavClick(title, pageIndex);
    if (Get.isRegistered<ScrollCoordinatorController>()) {
      Get.find<ScrollCoordinatorController>().scrollToSection(pageIndex);
    } else if (Get.isRegistered<NavigationController>()) {
      Get.find<NavigationController>().setIndex(pageIndex);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: title,
      preferBelow: true,
      verticalOffset: 28,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: SketchTooltipDecoration(
        backgroundColor: AppColors.background,
        borderColor: AppColors.textMain,
        strokeWidth: 1.9,
        borderRadius: 10.0,
        wobble: 1.5,
        seed: pageIndex * 13 + 11,
      ),
      textStyle: const TextStyle(
        color: AppColors.textMain,
        fontSize: 13,
        fontWeight: FontWeight.w900,
        letterSpacing: 1.0,
        fontFamily: 'Patrick Hand',
      ),
      child: Semantics(
        selected: isSelected,
        child: CustomPaint(
          painter: isSelected
              ? SketchBorderPainter(
                  color: AppColors.textMain,
                  strokeWidth: 1.9,
                  borderRadius: 12,
                  wobble: 1.5,
                  seed: pageIndex * 9 + 5,
                )
              : null,
          child: TextButton.icon(
            onPressed: _activate,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.textMain,
              padding: const EdgeInsets.symmetric(horizontal: 13),
              minimumSize: const Size(48, 46),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            icon: Icon(icon, size: 19),
            label: Text(title, style: const TextStyle(fontSize: 16)),
          ),
        ),
      ),
    );
  }
}
