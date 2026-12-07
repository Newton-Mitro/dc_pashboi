import 'package:flutter/material.dart';
import 'package:pashboi/shared/widgets/responsive_content.dart';

class PageContainer extends StatelessWidget {
  final Widget child;

  const PageContainer({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [colors.surface, colors.surfaceContainerLow],
            ),
          ),
        ),
        Positioned(
          top: -90,
          right: -70,
          child: Container(
            width: 250,
            height: 250,
            decoration: BoxDecoration(
              color: colors.primary.withValues(alpha: 0.08),
              shape: BoxShape.circle,
            ),
          ),
        ),
        Positioned(
          bottom: -100,
          left: -80,
          child: Container(
            width: 270,
            height: 270,
            decoration: BoxDecoration(
              color: colors.secondary.withValues(alpha: 0.07),
              shape: BoxShape.circle,
            ),
          ),
        ),
        Positioned(
          top: 180,
          right: -100,
          child: Transform.rotate(
            angle: -0.35,
            child: Container(
              width: 190,
              height: 240,
              decoration: BoxDecoration(
                color: colors.tertiary.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(80),
              ),
            ),
          ),
        ),
        ResponsiveContent(child: child),
      ],
    );
  }
}
