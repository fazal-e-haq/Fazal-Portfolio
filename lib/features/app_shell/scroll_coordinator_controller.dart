import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:get/get.dart';

import '../../core/constants/app_sizes.dart';
import '../../services/analytics_service.dart';

class ScrollCoordinatorController extends GetxController {
  late final ScrollController scrollController;
  final RxInt activeSectionIndex = 0.obs;
  List<GlobalKey>? _currentKeys;
  bool _isFrameScheduled = false;

  @override
  void onInit() {
    super.onInit();
    scrollController = ScrollController();
    scrollController.addListener(_onScroll);
  }

  void registerKeys(List<GlobalKey> keys) {
    _currentKeys = keys;
  }

  void _onScroll() {
    if (!scrollController.hasClients || _isFrameScheduled) return;
    _isFrameScheduled = true;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _isFrameScheduled = false;
      if (!scrollController.hasClients) return;

      final viewport = scrollController.position.viewportDimension;
      if (viewport == 0) return;

      int detectedIndex = 0;
      if (_currentKeys != null) {
        for (int i = 0; i < _currentKeys!.length; i++) {
          final ctx = _currentKeys![i].currentContext;
          if (ctx != null) {
            final box = ctx.findRenderObject() as RenderBox?;
            if (box != null && box.hasSize) {
              final position = box.localToGlobal(Offset.zero);
              if (position.dy <= viewport * 0.45) {
                detectedIndex = i;
              }
            }
          }
        }
      } else {
        detectedIndex = (scrollController.offset / viewport).floor().clamp(
          0,
          3,
        );
      }

      if (detectedIndex >= 0 &&
          detectedIndex <= 3 &&
          activeSectionIndex.value != detectedIndex) {
        activeSectionIndex.value = detectedIndex;
        const sectionNames = ['intro', 'about', 'works', 'contact'];
        if (detectedIndex < sectionNames.length) {
          AnalyticsService.logSectionView(sectionNames[detectedIndex]);
        }
      }
    });
  }

  void scrollToSection(int index) {
    final keys = _currentKeys;
    if (!scrollController.hasClients ||
        keys == null ||
        index < 0 ||
        index >= keys.length)
      return;
    final position = scrollController.position;
    if (!position.hasContentDimensions) return;

    final sectionContext = keys[index].currentContext;
    final media = sectionContext == null
        ? null
        : MediaQuery.maybeOf(sectionContext);
    var offset = 0.0;
    if (index != 0) {
      final box = sectionContext?.findRenderObject();
      if (box is! RenderBox || !box.attached || !box.hasSize) return;
      final viewport = RenderAbstractViewport.maybeOf(box);
      if (viewport == null) return;
      final mobile =
          (media?.size.width ?? box.size.width) < AppSizes.maxMobileWidth;
      offset = (viewport.getOffsetToReveal(box, 0).offset - (mobile ? 20 : 112))
          .clamp(position.minScrollExtent, position.maxScrollExtent);
    }

    if (media?.disableAnimations ?? false) {
      scrollController.jumpTo(offset);
    } else {
      scrollController.animateTo(
        offset,
        duration: const Duration(milliseconds: 550),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  @override
  void onClose() {
    scrollController.removeListener(_onScroll);
    scrollController.dispose();
    super.onClose();
  }
}
