import 'package:cupertino_ui/cupertino_ui.dart';

import '../../core/domain/module_scanner.dart';

/// Draws a guided translucent viewfinder cutout adapted to [ScanMaskShape]
/// (circular for coins, rectangular for banknotes/stamps, brackets for freeform).
class ScannerOverlay extends StatelessWidget {
  const ScannerOverlay({
    super.key,
    required this.maskShape,
    this.label,
  });

  final ScanMaskShape maskShape;
  final String? label;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        IgnorePointer(
          child: CustomPaint(
            painter: _ScannerMaskPainter(maskShape: maskShape),
          ),
        ),
        if (label != null)
          Positioned(
            top: 20,
            left: 24,
            right: 24,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xAA000000),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  label!,
                  style: const TextStyle(
                    color: CupertinoColors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _ScannerMaskPainter extends CustomPainter {
  const _ScannerMaskPainter({required this.maskShape});

  final ScanMaskShape maskShape;

  @override
  void paint(Canvas canvas, Size size) {
    final fullRect = Offset.zero & size;
    final center = Offset(size.width / 2, size.height / 2);

    final Path cutoutPath;
    switch (maskShape) {
      case ScanMaskShape.circular:
        final diameter = (size.shortestSide * 0.68).clamp(160.0, 290.0);
        cutoutPath = Path()
          ..addOval(
            Rect.fromCenter(center: center, width: diameter, height: diameter),
          );
      case ScanMaskShape.rectangular:
        final width = (size.width * 0.82).clamp(220.0, 360.0);
        final height = width * 0.56;
        cutoutPath = Path()
          ..addRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(center: center, width: width, height: height),
              const Radius.circular(14),
            ),
          );
      case ScanMaskShape.freeform:
        final side = (size.shortestSide * 0.72).clamp(180.0, 310.0);
        cutoutPath = Path()
          ..addRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(center: center, width: side, height: side),
              const Radius.circular(18),
            ),
          );
    }

    final scrimPath = Path.combine(
      PathOperation.difference,
      Path()..addRect(fullRect),
      cutoutPath,
    );

    canvas.drawPath(
      scrimPath,
      Paint()..color = const Color(0x88000000),
    );

    canvas.drawPath(
      cutoutPath,
      Paint()
        ..color = CupertinoColors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );
  }

  @override
  bool shouldRepaint(covariant _ScannerMaskPainter oldDelegate) {
    return oldDelegate.maskShape != maskShape;
  }
}
