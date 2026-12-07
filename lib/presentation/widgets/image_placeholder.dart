import 'package:material_ui/material_ui.dart';

class ImagePlaceholder extends StatelessWidget {
  const ImagePlaceholder({
    super.key,
    required this.icon,
    this.aspectRatio = 2.4,
  });
  final IconData icon;
  final double? aspectRatio;
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final image = Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: scheme.primaryContainer,
      ),
      child: Center(
        child: Icon(icon, color: scheme.onPrimaryContainer, size: 48),
      ),
    );
    return aspectRatio == null
        ? image
        : AspectRatio(aspectRatio: aspectRatio!, child: image);
  }
}
