import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Service for handling responsive design across different device types
/// Provides adaptive dimensions, spacing, and typography based on screen size
/// Ensures optimal user experience on phones, tablets, and desktop devices
class ResponsiveService {
  static ResponsiveService? _instance;
  static ResponsiveService get instance => _instance ??= ResponsiveService._();

  ResponsiveService._();

  /// Determine device type based on screen width
  DeviceType getDeviceType(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    if (width >= 1200) {
      return DeviceType.desktop;
    } else if (width >= 800) {
      return DeviceType.tablet;
    } else if (width >= 600) {
      return DeviceType.largeMobile;
    } else {
      return DeviceType.mobile;
    }
  }

  /// Get responsive spacing based on device type
  double getSpacing(SpacingType type, [DeviceType? deviceType]) {
    deviceType ??= DeviceType.mobile; // Default to mobile if not provided

    switch (type) {
      case SpacingType.tiny:
        return _getBaseSpacing(4, deviceType);
      case SpacingType.small:
        return _getBaseSpacing(8, deviceType);
      case SpacingType.medium:
        return _getBaseSpacing(16, deviceType);
      case SpacingType.large:
        return _getBaseSpacing(24, deviceType);
      case SpacingType.extraLarge:
        return _getBaseSpacing(32, deviceType);
    }
  }

  /// Get responsive font size based on device type
  double getFontSize(FontSizeType type, [DeviceType? deviceType]) {
    deviceType ??= DeviceType.mobile;

    switch (type) {
      case FontSizeType.caption:
        return _getBaseFontSize(12, deviceType);
      case FontSizeType.body:
        return _getBaseFontSize(14, deviceType);
      case FontSizeType.subtitle:
        return _getBaseFontSize(16, deviceType);
      case FontSizeType.title:
        return _getBaseFontSize(20, deviceType);
      case FontSizeType.heading:
        return _getBaseFontSize(24, deviceType);
      case FontSizeType.display:
        return _getBaseFontSize(32, deviceType);
    }
  }

  /// Get adaptive game board dimensions based on screen size
  Size getGameBoardSize(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final deviceType = getDeviceType(context);

    switch (deviceType) {
      case DeviceType.desktop:
        // On desktop, use a fixed optimal size
        return Size(600, 800);
      case DeviceType.tablet:
        // On tablets, use 70% of screen width
        final width = screenSize.width * 0.7;
        final height = width * 1.4; // Maintain aspect ratio
        return Size(width, height.clamp(600, screenSize.height * 0.8));
      case DeviceType.largeMobile:
        // On large phones, use 85% of screen width
        final width = screenSize.width * 0.85;
        final height = width * 1.5;
        return Size(width, height.clamp(500, screenSize.height * 0.7));
      case DeviceType.mobile:
        // On standard phones, use 90% of screen width
        final width = screenSize.width * 0.9;
        final height = width * 1.6;
        return Size(width, height.clamp(400, screenSize.height * 0.65));
    }
  }

  /// Get safe area padding that works across all devices
  EdgeInsets getSafeAreaPadding(BuildContext context) {
    final padding = MediaQuery.of(context).padding;
    final deviceType = getDeviceType(context);

    switch (deviceType) {
      case DeviceType.desktop:
        return EdgeInsets.all(getSpacing(SpacingType.large, deviceType));
      case DeviceType.tablet:
        return EdgeInsets.symmetric(
          horizontal: getSpacing(SpacingType.large, deviceType),
          vertical: padding.top + getSpacing(SpacingType.medium, deviceType),
        );
      default:
        return EdgeInsets.only(
          left: getSpacing(SpacingType.medium, deviceType),
          right: getSpacing(SpacingType.medium, deviceType),
          top: padding.top + getSpacing(SpacingType.small, deviceType),
          bottom: padding.bottom + getSpacing(SpacingType.small, deviceType),
        );
    }
  }

  /// Get button size appropriate for device type
  Size getButtonSize(ButtonSizeType type, [DeviceType? deviceType]) {
    deviceType ??= DeviceType.mobile;

    final multiplier = _getDeviceMultiplier(deviceType);

    switch (type) {
      case ButtonSizeType.small:
        return Size(80 * multiplier, 36 * multiplier);
      case ButtonSizeType.medium:
        return Size(120 * multiplier, 44 * multiplier);
      case ButtonSizeType.large:
        return Size(160 * multiplier, 52 * multiplier);
    }
  }

  /// Calculate base spacing with device-specific multipliers
  double _getBaseSpacing(double baseValue, DeviceType deviceType) {
    return baseValue * _getDeviceMultiplier(deviceType);
  }

  /// Calculate base font size with device-specific multipliers
  double _getBaseFontSize(double baseValue, DeviceType deviceType) {
    return (baseValue * _getDeviceMultiplier(deviceType)).sp;
  }

  /// Get multiplier based on device type for scaling
  double _getDeviceMultiplier(DeviceType deviceType) {
    switch (deviceType) {
      case DeviceType.desktop:
        return 1.4;
      case DeviceType.tablet:
        return 1.2;
      case DeviceType.largeMobile:
        return 1.1;
      case DeviceType.mobile:
        return 1.0;
    }
  }
}

/// Enum for different device types
enum DeviceType {
  mobile,
  largeMobile,
  tablet,
  desktop,
}

/// Enum for spacing types
enum SpacingType {
  tiny,
  small,
  medium,
  large,
  extraLarge,
}

/// Enum for font size types
enum FontSizeType {
  caption,
  body,
  subtitle,
  title,
  heading,
  display,
}

/// Enum for button size types
enum ButtonSizeType {
  small,
  medium,
  large,
}
