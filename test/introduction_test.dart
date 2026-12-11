import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fazal_portfolio/features/introduction/introduction_section.dart';
import 'package:fazal_portfolio/core/themes/theme.dart';

void main() {
  for (final size in [
    const Size(360, 780),
    const Size(834, 1112),
    const Size(1440, 900),
  ]) {
    testWidgets(
      'Offer and work button are available immediately at ${size.width}px',
      (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        var navigated = false;
        await tester.pumpWidget(
          MaterialApp(
            theme: mainTheme,
            home: Scaffold(
              body: SingleChildScrollView(
                child: Introduction(
                  onViewWork: () {
                    navigated = true;
                  },
                ),
              ),
            ),
          ),
        );
        expect(find.text('From Figma\nto Flutter.'), findsOneWidget);
        expect(find.text('Download résumé'), findsOneWidget);
        expect(find.text('View my work').hitTestable(), findsOneWidget);
        expect(find.byType(Image), findsOneWidget);
        await tester.tap(find.text('View my work'));
        expect(navigated, isTrue);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
