import 'package:flutter/material.dart';

/// Bordered box with the aspect ratio of a missing image, labelled in the
/// center. Fills the available width, like the real image would.
class ImagePlaceholder extends StatelessWidget {
  const ImagePlaceholder({super.key, required this.size, required this.label});

  final Size size;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AspectRatio(
      aspectRatio: size.aspectRatio,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border.all(color: theme.colorScheme.outline),
        ),
        child: Center(
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium,
          ),
        ),
      ),
    );
  }
}
