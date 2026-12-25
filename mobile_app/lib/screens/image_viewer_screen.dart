import 'package:material_ui/material_ui.dart';

import '../widgets/net_image.dart';

/// Full-screen lightbox: pinch or double-tap to zoom, tap X to close.
class ImageViewerScreen extends StatefulWidget {
  const ImageViewerScreen({super.key, required this.url, required this.heroTag});

  final String url;
  final String heroTag;

  @override
  State<ImageViewerScreen> createState() => _ImageViewerScreenState();
}

class _ImageViewerScreenState extends State<ImageViewerScreen> {
  final _controller = TransformationController();
  TapDownDetails? _lastTap;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggleZoom(TapDownDetails d) {
    if (_controller.value != Matrix4.identity()) {
      _controller.value = Matrix4.identity();
      return;
    }
    final p = d.localPosition;
    _controller.value = Matrix4.identity()
      ..translateByDouble(-p.dx * 1.5, -p.dy * 1.5, 0, 1)
      ..scaleByDouble(2.5, 2.5, 1, 1);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(children: [
        Positioned.fill(
          child: GestureDetector(
            onDoubleTapDown: (d) => _lastTap = d,
            onDoubleTap: () {
              if (_lastTap != null) _toggleZoom(_lastTap!);
            },
            child: InteractiveViewer(
              transformationController: _controller,
              minScale: 1,
              maxScale: 5,
              child: Center(
                child: Hero(
                  tag: widget.heroTag,
                  child: NetImage(widget.url, fit: BoxFit.contain),
                ),
              ),
            ),
          ),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: IconButton.filledTonal(
              icon: const Icon(Icons.close),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),
        ),
      ]),
    );
  }
}
