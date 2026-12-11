import 'package:flutter/material.dart';

import '../../core/constants/app_sizes.dart';
import '../../core/constants/projects_details.dart';
import '../../widgets/animations/scroll_3d_section.dart';
import '../../widgets/sketch_painter.dart';
import 'project_model.dart';
import 'widgets/sketch_project_card.dart';

class ProjectsSection extends StatelessWidget {
  const ProjectsSection({
    super.key,
    this.scrollController,
    this.customProjects,
  });

  final ScrollController? scrollController;
  final List<ProjectModel>? customProjects;

  @override
  Widget build(BuildContext context) {
    final projects = customProjects ?? Projects().projects;
    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = AppSizes.isMobile(constraints);
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1320),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: isMobile ? 16 : 40),
              child: Column(
                children: [
                  SketchSectionHeader(
                    tag: '02 / SELECTED WORK',
                    title: 'Featured Projects',
                    subtitle: 'Two practical Flutter products, from offline tools to the web.',
                    isMobile: isMobile,
                    seed: 23,
                  ),
                  SizedBox(height: isMobile ? 24 : 40),
                  for (final (index, project) in projects.indexed)
                    Scroll3DSection(
                      scrollController: scrollController,
                      diagonalDirection: index.isEven ? 1 : -1,
                      padding: EdgeInsets.only(bottom: isMobile ? 22 : 34),
                      child: SketchProjectCard(
                        key: ValueKey(project.id),
                        project: project,
                        isMobile: isMobile,
                        displayIndex: index + 1,
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
