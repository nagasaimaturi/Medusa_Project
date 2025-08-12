import 'package:flutter/material.dart';

/// A responsive text widget that automatically adjusts font size and handles overflow
class ResponsiveText extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final int? maxLines;
  final TextOverflow overflow;
  final TextAlign textAlign;
  final double minFontSize;
  final double maxFontSize;

  const ResponsiveText(
    this.text, {
    super.key,
    this.style,
    this.maxLines,
    this.overflow = TextOverflow.ellipsis,
    this.textAlign = TextAlign.start,
    this.minFontSize = 10,
    this.maxFontSize = 24,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Calculate appropriate font size based on available width
        double baseFontSize = style?.fontSize ?? 14;
        double adjustedFontSize = baseFontSize;
        
        // Scale down font size for very narrow screens
        if (constraints.maxWidth < 300) {
          adjustedFontSize = (baseFontSize * 0.8).clamp(minFontSize, maxFontSize);
        } else if (constraints.maxWidth < 400) {
          adjustedFontSize = (baseFontSize * 0.9).clamp(minFontSize, maxFontSize);
        }

        return Text(
          text,
          style: style?.copyWith(fontSize: adjustedFontSize) ??
              TextStyle(fontSize: adjustedFontSize),
          maxLines: maxLines,
          overflow: overflow,
          textAlign: textAlign,
        );
      },
    );
  }
}

/// A widget that ensures content fits within available space with proper wrapping
class ResponsiveContainer extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final Decoration? decoration;
  final double? minWidth;
  final double? maxWidth;

  const ResponsiveContainer({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.decoration,
    this.minWidth,
    this.maxWidth,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Adjust padding based on screen size
        EdgeInsetsGeometry responsivePadding = padding ?? EdgeInsets.zero;
        if (constraints.maxWidth < 360) {
          // Reduce padding on very small screens
          responsivePadding = EdgeInsets.all(
            (responsivePadding.resolve(TextDirection.ltr).left * 0.7)
                .clamp(4.0, 16.0),
          );
        }

        double containerWidth = constraints.maxWidth;
        if (maxWidth != null && containerWidth > maxWidth!) {
          containerWidth = maxWidth!;
        }
        if (minWidth != null && containerWidth < minWidth!) {
          containerWidth = minWidth!;
        }

        return Container(
          width: containerWidth,
          padding: responsivePadding,
          margin: margin,
          decoration: decoration,
          child: child,
        );
      },
    );
  }
}

/// A row that automatically wraps to column on narrow screens
class ResponsiveRow extends StatelessWidget {
  final List<Widget> children;
  final MainAxisAlignment mainAxisAlignment;
  final CrossAxisAlignment crossAxisAlignment;
  final double breakpoint;
  final MainAxisSize mainAxisSize;

  const ResponsiveRow({
    super.key,
    required this.children,
    this.mainAxisAlignment = MainAxisAlignment.start,
    this.crossAxisAlignment = CrossAxisAlignment.center,
    this.breakpoint = 400,
    this.mainAxisSize = MainAxisSize.max,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < breakpoint) {
          // Switch to column layout on narrow screens
          return Column(
            mainAxisAlignment: mainAxisAlignment,
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: children,
          );
        } else {
          // Use row layout on wider screens
          return Row(
            mainAxisAlignment: mainAxisAlignment,
            crossAxisAlignment: crossAxisAlignment,
            mainAxisSize: mainAxisSize,
            children: children,
          );
        }
      },
    );
  }
}
