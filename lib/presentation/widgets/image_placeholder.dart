import 'package:material_ui/material_ui.dart';

/// A picture box. Shows [imageUrl] when the API gave one, and the [icon]
/// while it loads, when there is none, or when the download fails.
class ImagePlaceholder extends StatelessWidget {
  const ImagePlaceholder({
    super.key,
    required this.icon,
    this.imageUrl,
    this.aspectRatio = 2.4,
  });
  final IconData icon;
  final String? imageUrl;
  final double? aspectRatio;
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fallback = Center(
      child: Icon(icon, color: scheme.onPrimaryContainer, size: 48),
    );
    final image = Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: scheme.primaryContainer,
      ),
      child: imageUrl == null
          ? fallback
          : Image.network(
              imageUrl!,
              fit: BoxFit.contain,
              semanticLabel: 'Exercise picture',
              loadingBuilder: (context, child, progress) =>
                  progress == null ? child : fallback,
              errorBuilder: (context, error, stack) => fallback,
            ),
    );
    return aspectRatio == null
        ? image
        : AspectRatio(aspectRatio: aspectRatio!, child: image);
  }
}
