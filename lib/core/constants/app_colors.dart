import 'package:flutter/material.dart';

/// Brand palette (see brand/BRAND_BOOK.md).
abstract final class BrandColors {
  static const ink = Color(0xFF13235B);
  static const paper = Color(0xFFF7F2E7);
  static const gold = Color(0xFFD4A64A);
  static const goldText = Color(0xFF7F5F17);
  static const lapis = Color(0xFF8FA6FF);
  static const night = Color(0xFF0B1026);
  static const nightSurface = Color(0xFF151B38);
  static const text = Color(0xFF1C1B22);
  static const muted = Color(0xFF6B6577);
  static const nightText = Color(0xFFECE6D8);
  static const nightMuted = Color(0xFFA3A9C7);
  static const success = Color(0xFF276B4E);
  static const warning = Color(0xFF9A5B00);
  static const error = Color(0xFFB3261E);
}

/// Accent colours users can pick for collections.
abstract final class CollectionColors {
  static const presets = <Color>[
    Color(0xFF13235B), // ink
    Color(0xFFB3261E), // ruby
    Color(0xFF9A5B00), // amber
    Color(0xFF276B4E), // emerald
    Color(0xFF0F4C5C), // turquoise
    Color(0xFF6A1B9A), // amethyst
  ];

  static Color accent(int? value) => value != null ? Color(value) : presets.first;
}

/// Background colours offered in the card designer.
abstract final class CardColors {
  static const backgrounds = <Color>[
    BrandColors.paper,
    Color(0xFFFFFFFF),
    BrandColors.ink,
    BrandColors.night,
    Color(0xFFE9DFC7), // sand
    Color(0xFF3E4A2F), // olive
    Color(0xFFF3E1DD), // rose
    Color(0xFF0F4C5C), // turquoise
  ];

  static const textColors = <Color>[
    BrandColors.text,
    BrandColors.ink,
    BrandColors.paper,
    Color(0xFFFFFFFF),
    BrandColors.gold,
    Color(0xFF7F1D1D),
  ];

  /// Readable text colour for a given background.
  static Color onBackground(Color bg) =>
      bg.computeLuminance() > 0.4 ? BrandColors.text : BrandColors.paper;
}
