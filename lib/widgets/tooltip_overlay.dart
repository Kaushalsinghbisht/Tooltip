import 'package:flutter/material.dart';
import '../models/tooltip_models.dart';

class TooltipOverlayManager {
  static OverlayEntry? _entry;

  static void show({
    required BuildContext context,
    required List<TooltipStep> steps,
    required Map<String, GlobalKey> targetRegistry,
    required VoidCallback onFinished,
  }) {
    int currentIndex = 0;

    void removeOverlay() {
      _entry?.remove();
      _entry = null;
    }

    late void Function(void Function()) rebuild;

    void showStep(int index) {
      if (index >= steps.length) {
        removeOverlay();
        onFinished();
        return;
      }

      final step = steps[index];
      final key = targetRegistry[step.target];

      // If target not found, skip to next step safely
      if (key == null || key.currentContext == null) {
        currentIndex = index + 1;
        showStep(currentIndex);
        return;
      }

      final renderBox = key.currentContext!.findRenderObject() as RenderBox;
      final targetSize = renderBox.size;
      final targetOffset = renderBox.localToGlobal(Offset.zero);

      removeOverlay();

      _entry = OverlayEntry(
        builder: (overlayContext) {
          return _TooltipStepView(
            step: step,
            targetOffset: targetOffset,
            targetSize: targetSize,
            onNext: () {
              currentIndex = index + 1;
              showStep(currentIndex);
            },
          );
        },
      );

      Overlay.of(context, rootOverlay: true).insert(_entry!);
    }

    // Delay first show until after layout is complete
    WidgetsBinding.instance.addPostFrameCallback((_) {
      showStep(currentIndex);
    });
  }

  static void dismiss() {
    _entry?.remove();
    _entry = null;
  }
}

class _TooltipStepView extends StatelessWidget {
  final TooltipStep step;
  final Offset targetOffset;
  final Size targetSize;
  final VoidCallback onNext;

  const _TooltipStepView({
    required this.step,
    required this.targetOffset,
    required this.targetSize,
    required this.onNext,
  });

  Color _hexToColor(String hex, {double? opacityPercent}) {
    hex = hex.replaceAll('#', '');
    if (hex.length == 6) hex = 'FF$hex';
    Color color = Color(int.parse(hex, radix: 16));
    if (opacityPercent != null) {
      color = color.withOpacity((opacityPercent / 100).clamp(0.0, 1.0));
    }
    return color;
  }

  TextAlign _textAlignFromString(String align) {
    switch (align) {
      case 'center':
        return TextAlign.center;
      case 'right':
        return TextAlign.right;
      default:
        return TextAlign.left;
    }
  }

  @override
  Widget build(BuildContext context) {
    final styling = step.styling;
    final appearance = styling.appearance;
    final highlight = appearance.highlight;
    final screenSize = MediaQuery.of(context).size;

    final highlightRect = Rect.fromLTWH(
      targetOffset.dx - highlight.padding,
      targetOffset.dy - highlight.padding,
      targetSize.width + highlight.padding * 2,
      targetSize.height + highlight.padding * 2,
    );

    // Tooltip box width
    final tooltipWidth = appearance.width ?? (screenSize.width * 0.8);

    // Decide whether tooltip goes above or below the target
    final spaceBelow = screenSize.height - highlightRect.bottom;
    final showBelow = spaceBelow > 220;

    double tooltipTop = showBelow
        ? highlightRect.bottom + appearance.arrowStyle.height + 8
        : highlightRect.top - appearance.arrowStyle.height - 8;

    double tooltipLeft =
    (highlightRect.center.dx - tooltipWidth / 2).clamp(8.0, screenSize.width - tooltipWidth - 8);

    return Stack(
      children: [
        // Backdrop with a "hole" cut out around the target
        if (step.enableBackdrop)
          Positioned.fill(
            child: GestureDetector(
              onTap: () {}, // absorb taps on backdrop
              child: CustomPaint(
                painter: _BackdropPainter(
                  highlightRect: highlightRect,
                  radius: highlight.radius,
                  color: _hexToColor(
                    appearance.colors.backdrop,
                    opacityPercent: appearance.backdropOpacity.toDouble(),
                  ),
                ),
              ),
            ),
          ),

        // Arrow
        Positioned(
          left: highlightRect.center.dx - appearance.arrowStyle.width,
          top: showBelow
              ? highlightRect.bottom
              : highlightRect.top - appearance.arrowStyle.height,
          child: CustomPaint(
            size: Size(appearance.arrowStyle.width * 2, appearance.arrowStyle.height),
            painter: _ArrowPainter(
              color: _hexToColor(appearance.colors.arrow),
              pointDown: showBelow,
            ),
          ),
        ),

        // Tooltip content box
        Positioned(
          left: tooltipLeft,
          top: showBelow ? tooltipTop : null,
          bottom: showBelow ? null : (screenSize.height - tooltipTop),
          width: tooltipWidth,
          child: Material(
            color: Colors.transparent,
            child: Container(
              padding: EdgeInsets.only(
                left: appearance.padding.left,
                right: appearance.padding.right,
                top: appearance.padding.top,
                bottom: appearance.padding.bottom,
              ),
              decoration: BoxDecoration(
                color: _hexToColor(appearance.colors.tooltip),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(appearance.cornerRadius.topLeft),
                  topRight: Radius.circular(appearance.cornerRadius.topRight),
                  bottomLeft: Radius.circular(appearance.cornerRadius.bottomLeft),
                  bottomRight: Radius.circular(appearance.cornerRadius.bottomRight),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Title
                  Padding(
                    padding: EdgeInsets.only(
                      left: styling.title.margin.left,
                      right: styling.title.margin.right,
                      top: styling.title.margin.top,
                      bottom: styling.title.margin.bottom,
                    ),
                    child: Text(
                      step.titleText,
                      textAlign: _textAlignFromString(styling.title.textAlign),
                      style: TextStyle(
                        color: _hexToColor(styling.title.color),
                        fontSize: styling.title.fontSize,
                        fontStyle: FontStyle.italic,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  // Subtitle
                  Padding(
                    padding: EdgeInsets.only(
                      left: styling.subTitle.margin.left,
                      right: styling.subTitle.margin.right,
                      top: styling.subTitle.margin.top,
                      bottom: styling.subTitle.margin.bottom,
                    ),
                    child: Text(
                      step.subtitleText,
                      textAlign: _textAlignFromString(styling.subTitle.textAlign),
                      style: TextStyle(
                        color: _hexToColor(styling.subTitle.color),
                        fontSize: styling.subTitle.fontSize,
                      ),
                    ),
                  ),
                  // CTA button
                  Padding(
                    padding: EdgeInsets.only(
                      left: styling.cta.margin.left,
                      right: styling.cta.margin.right,
                      top: styling.cta.margin.top,
                      bottom: styling.cta.margin.bottom,
                    ),
                    child: Align(
                      alignment: styling.cta.container.alignment == 'center'
                          ? Alignment.center
                          : (styling.cta.container.alignment == 'right'
                          ? Alignment.centerRight
                          : Alignment.centerLeft),
                      child: SizedBox(
                        width: styling.cta.container.ctaFullWidth
                            ? tooltipWidth
                            : styling.cta.container.ctaWidth,
                        height: styling.cta.container.height,
                        child: ElevatedButton(
                          onPressed: onNext,
                          style: ElevatedButton.styleFrom(
                            backgroundColor:
                            _hexToColor(styling.cta.container.backgroundColor),
                            side: BorderSide(
                              color: _hexToColor(styling.cta.container.borderColor),
                              width: styling.cta.container.borderWidth,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(styling.cta.cornerRadius.topLeft),
                                topRight: Radius.circular(styling.cta.cornerRadius.topRight),
                                bottomLeft: Radius.circular(styling.cta.cornerRadius.bottomLeft),
                                bottomRight: Radius.circular(styling.cta.cornerRadius.bottomRight),
                              ),
                            ),
                          ),
                          child: Text(
                            step.ctaText,
                            style: TextStyle(
                              color: _hexToColor(styling.cta.text.color),
                              fontSize: styling.cta.text.fontSize,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _BackdropPainter extends CustomPainter {
  final Rect highlightRect;
  final double radius;
  final Color color;

  _BackdropPainter({
    required this.highlightRect,
    required this.radius,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final backgroundPath = Path()
      ..addRect(Rect.fromLTWH(0, 0, size.width, size.height));

    final holePath = Path()
      ..addRRect(RRect.fromRectAndRadius(highlightRect, Radius.circular(radius)));

    final combined = Path.combine(
      PathOperation.difference,
      backgroundPath,
      holePath,
    );

    canvas.drawPath(combined, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _BackdropPainter oldDelegate) {
    return oldDelegate.highlightRect != highlightRect ||
        oldDelegate.color != color ||
        oldDelegate.radius != radius;
  }
}

class _ArrowPainter extends CustomPainter {
  final Color color;
  final bool pointDown;

  _ArrowPainter({required this.color, required this.pointDown});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final path = Path();

    if (pointDown) {
      // Arrow pointing up (tooltip is below target, arrow sits above tooltip pointing to target)
      path.moveTo(size.width / 2, 0);
      path.lineTo(0, size.height);
      path.lineTo(size.width, size.height);
    } else {
      // Arrow pointing down (tooltip is above target, arrow sits below tooltip pointing to target)
      path.moveTo(0, 0);
      path.lineTo(size.width, 0);
      path.lineTo(size.width / 2, size.height);
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _ArrowPainter oldDelegate) => false;
}