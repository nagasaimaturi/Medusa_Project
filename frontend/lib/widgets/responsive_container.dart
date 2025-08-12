import 'package:flutter/material.dart';

/// A container that adapts to different screen sizes and prevents overflow
class ResponsiveContainer extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final BoxDecoration? decoration;
  final double? maxWidth;
  final double? maxHeight;
  final double? minWidth;
  final double? minHeight;
  final AlignmentGeometry? alignment;
  final bool preventOverflow;

  const ResponsiveContainer({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.decoration,
    this.maxWidth,
    this.maxHeight,
    this.minWidth,
    this.minHeight,
    this.alignment,
    this.preventOverflow = true,
  });

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final screenHeight = screenSize.height;
    final screenWidth = screenSize.width;

    // Calculate responsive constraints
    final constraints = BoxConstraints(
      maxWidth: maxWidth ?? screenWidth,
      maxHeight: maxHeight ?? screenHeight,
      minWidth: minWidth ?? 0,
      minHeight: minHeight ?? 0,
    );

    Widget responsiveChild = child;

    if (preventOverflow) {
      responsiveChild = LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            physics: const ClampingScrollPhysics(),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight,
              ),
              child: IntrinsicHeight(
                child: child,
              ),
            ),
          );
        },
      );
    }

    return Container(
      constraints: constraints,
      padding: padding,
      margin: margin,
      decoration: decoration,
      alignment: alignment,
      child: responsiveChild,
    );
  }
}

/// A responsive row that prevents overflow by using flexible widgets
class ResponsiveRow extends StatelessWidget {
  final List<Widget> children;
  final MainAxisAlignment mainAxisAlignment;
  final CrossAxisAlignment crossAxisAlignment;
  final MainAxisSize mainAxisSize;
  final bool preventOverflow;

  const ResponsiveRow({
    super.key,
    required this.children,
    this.mainAxisAlignment = MainAxisAlignment.start,
    this.crossAxisAlignment = CrossAxisAlignment.center,
    this.mainAxisSize = MainAxisSize.max,
    this.preventOverflow = true,
  });

  @override
  Widget build(BuildContext context) {
    if (!preventOverflow) {
      return Row(
        mainAxisAlignment: mainAxisAlignment,
        crossAxisAlignment: crossAxisAlignment,
        mainAxisSize: mainAxisSize,
        children: children,
      );
    }

    // Wrap children in Flexible to prevent overflow
    final responsiveChildren = children.map((child) {
      if (child is Flexible || child is Expanded) {
        return child;
      }
      return Flexible(child: child);
    }).toList();

    return Row(
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      mainAxisSize: mainAxisSize,
      children: responsiveChildren,
    );
  }
}

/// A responsive column that prevents overflow by using flexible widgets
class ResponsiveColumn extends StatelessWidget {
  final List<Widget> children;
  final MainAxisAlignment mainAxisAlignment;
  final CrossAxisAlignment crossAxisAlignment;
  final MainAxisSize mainAxisSize;
  final bool preventOverflow;

  const ResponsiveColumn({
    super.key,
    required this.children,
    this.mainAxisAlignment = MainAxisAlignment.start,
    this.crossAxisAlignment = CrossAxisAlignment.center,
    this.mainAxisSize = MainAxisSize.max,
    this.preventOverflow = true,
  });

  @override
  Widget build(BuildContext context) {
    if (!preventOverflow) {
      return Column(
        mainAxisAlignment: mainAxisAlignment,
        crossAxisAlignment: crossAxisAlignment,
        mainAxisSize: mainAxisSize,
        children: children,
      );
    }

    return Column(
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      mainAxisSize: mainAxisSize,
      children: children.map((child) {
        if (child is Flexible || child is Expanded) {
          return child;
        }
        // Don't wrap certain widgets that should maintain their size
        if (child is SizedBox || child is Divider || child is Spacer) {
          return child;
        }
        return Flexible(fit: FlexFit.loose, child: child);
      }).toList(),
    );
  }
}

/// A responsive bottom navigation bar that adapts to screen size
class ResponsiveBottomBar extends StatelessWidget {
  final Widget child;
  final double? maxHeight;
  final EdgeInsetsGeometry? padding;
  final BoxDecoration? decoration;

  const ResponsiveBottomBar({
    super.key,
    required this.child,
    this.maxHeight,
    this.padding,
    this.decoration,
  });

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Container(
      constraints: BoxConstraints(
        maxHeight: maxHeight ?? screenHeight * 0.25,
      ),
      padding: padding,
      decoration: decoration,
      child: SafeArea(
        minimum: EdgeInsets.only(
          bottom: bottomInset > 0 ? 8 : (bottomPadding > 0 ? 8 : 16),
        ),
        child: child,
      ),
    );
  }
}

/// A responsive text widget that adapts font size to screen size
class ResponsiveText extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;
  final bool adaptToScreenSize;

  const ResponsiveText(
    this.text, {
    super.key,
    this.style,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.adaptToScreenSize = true,
  });

  @override
  Widget build(BuildContext context) {
    if (!adaptToScreenSize || style?.fontSize == null) {
      return Text(
        text,
        style: style,
        textAlign: textAlign,
        maxLines: maxLines,
        overflow: overflow ?? TextOverflow.ellipsis,
      );
    }

    final screenWidth = MediaQuery.of(context).size.width;
    final baseFontSize = style!.fontSize!;
    
    // Scale font size based on screen width
    double scaleFactor = 1.0;
    if (screenWidth < 350) {
      scaleFactor = 0.9;
    } else if (screenWidth < 400) {
      scaleFactor = 0.95;
    } else if (screenWidth > 500) {
      scaleFactor = 1.1;
    }

    final responsiveStyle = style!.copyWith(
      fontSize: baseFontSize * scaleFactor,
    );

    return Text(
      text,
      style: responsiveStyle,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow ?? TextOverflow.ellipsis,
    );
  }
}

/// A responsive padding widget that adapts to screen size
class ResponsivePadding extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final bool adaptToScreenSize;

  const ResponsivePadding({
    super.key,
    required this.child,
    this.padding,
    this.adaptToScreenSize = true,
  });

  @override
  Widget build(BuildContext context) {
    if (!adaptToScreenSize || padding == null) {
      return Padding(
        padding: padding ?? EdgeInsets.zero,
        child: child,
      );
    }

    final screenWidth = MediaQuery.of(context).size.width;
    
    // Scale padding based on screen width
    double scaleFactor = 1.0;
    if (screenWidth < 350) {
      scaleFactor = 0.8;
    } else if (screenWidth < 400) {
      scaleFactor = 0.9;
    } else if (screenWidth > 500) {
      scaleFactor = 1.1;
    }

    EdgeInsetsGeometry responsivePadding = padding!;
    if (padding is EdgeInsets) {
      final edgeInsets = padding as EdgeInsets;
      responsivePadding = EdgeInsets.fromLTRB(
        edgeInsets.left * scaleFactor,
        edgeInsets.top * scaleFactor,
        edgeInsets.right * scaleFactor,
        edgeInsets.bottom * scaleFactor,
      );
    }

    return Padding(
      padding: responsivePadding,
      child: child,
    );
  }
}
