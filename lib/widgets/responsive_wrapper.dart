import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Responsive wrapper widget that provides consistent responsive behavior
/// Handles different screen sizes and orientations automatically
/// Ensures optimal layout on phones, tablets, and desktop devices
class ResponsiveWrapper extends StatelessWidget {
  final Widget child;
  final double? maxWidth;
  final bool centerContent;
  final EdgeInsetsGeometry? padding;

  const ResponsiveWrapper({
    super.key,
    required this.child,
    this.maxWidth,
    this.centerContent = false,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final effectiveMaxWidth = maxWidth ?? _getDefaultMaxWidth(screenWidth);

    Widget content = child;

    // Apply responsive padding if provided
    if (padding != null) {
      content = Padding(
        padding: padding!,
        child: content,
      );
    }

    // Constrain width on larger screens
    if (screenWidth > effectiveMaxWidth) {
      content = Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: effectiveMaxWidth),
          child: content,
        ),
      );
    } else if (centerContent) {
      content = Center(child: content);
    }

    return content;
  }

  /// Get default max width based on screen size
  double _getDefaultMaxWidth(double screenWidth) {
    if (screenWidth >= 1200) {
      return 800; // Desktop: constrain to reasonable width
    } else if (screenWidth >= 800) {
      return 600; // Tablet: moderate constraint
    } else {
      return screenWidth; // Mobile: use full width
    }
  }
}

/// Responsive spacing widget that adapts to screen size
/// Provides consistent spacing across different device types
class ResponsiveSpacing extends StatelessWidget {
  final double mobile;
  final double? tablet;
  final double? desktop;
  final Axis direction;

  const ResponsiveSpacing({
    super.key,
    required this.mobile,
    this.tablet,
    this.desktop,
    this.direction = Axis.vertical,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    double spacing;
    if (screenWidth >= 1200 && desktop != null) {
      spacing = desktop!;
    } else if (screenWidth >= 800 && tablet != null) {
      spacing = tablet!;
    } else {
      spacing = mobile;
    }

    return direction == Axis.vertical
        ? SizedBox(height: spacing.h)
        : SizedBox(width: spacing.w);
  }
}

/// Responsive text widget that scales appropriately
/// Ensures readable text on all device sizes
class ResponsiveText extends StatelessWidget {
  final String text;
  final double mobileFontSize;
  final double? tabletFontSize;
  final double? desktopFontSize;
  final FontWeight? fontWeight;
  final Color? color;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;

  const ResponsiveText(
    this.text, {
    super.key,
    required this.mobileFontSize,
    this.tabletFontSize,
    this.desktopFontSize,
    this.fontWeight,
    this.color,
    this.textAlign,
    this.maxLines,
    this.overflow,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    double fontSize;
    if (screenWidth >= 1200 && desktopFontSize != null) {
      fontSize = desktopFontSize!;
    } else if (screenWidth >= 800 && tabletFontSize != null) {
      fontSize = tabletFontSize!;
    } else {
      fontSize = mobileFontSize;
    }

    return Text(
      text,
      style: TextStyle(
        fontSize: fontSize.sp,
        fontWeight: fontWeight,
        color: color,
      ),
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
    );
  }
}

/// Responsive grid widget that adapts column count to screen size
/// Perfect for responsive game grids and layouts
class ResponsiveGrid extends StatelessWidget {
  final List<Widget> children;
  final int mobileColumns;
  final int? tabletColumns;
  final int? desktopColumns;
  final double spacing;
  final double runSpacing;

  const ResponsiveGrid({
    super.key,
    required this.children,
    this.mobileColumns = 2,
    this.tabletColumns,
    this.desktopColumns,
    this.spacing = 8.0,
    this.runSpacing = 8.0,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    int columns;
    if (screenWidth >= 1200 && desktopColumns != null) {
      columns = desktopColumns!;
    } else if (screenWidth >= 800 && tabletColumns != null) {
      columns = tabletColumns!;
    } else {
      columns = mobileColumns;
    }

    return GridView.count(
      crossAxisCount: columns,
      crossAxisSpacing: spacing.w,
      mainAxisSpacing: runSpacing.h,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: children,
    );
  }
}
