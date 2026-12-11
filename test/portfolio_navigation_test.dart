import 'package:fazal_portfolio/features/app_shell/scroll_coordinator_controller.dart';
import 'package:fazal_portfolio/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

void main() {
  for (final width in [390.0, 1440.0]) {
    testWidgets('Homepage work action scrolls to the projects at ${width}px', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(Get.reset);

      await tester.pumpWidget(const MyPortfolio());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 750));
      await tester.tap(find.text('View my work'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 750));

      final controller = Get.find<ScrollCoordinatorController>();
      expect(controller.activeSectionIndex.value, 2);
      final title = find.text('Featured Projects');
      expect(tester.getTopLeft(title).dy, inInclusiveRange(0, 260));
      controller.scrollToSection(0);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 750));
      await tester.tap(find.text('Discuss a project').hitTestable());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 750));
      expect(controller.activeSectionIndex.value, 3);
      expect(tester.takeException(), isNull);
    });
  }
}
