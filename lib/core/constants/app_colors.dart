import 'package:flutter/material.dart';

class AppColors {
  // Collection Colors
  static const Color collectionLove = Color(0xFFFED2D8); // Light Red/Pink
  static const Color collectionWisdom = Color(0xFFFEE699); // Light Yellow
  static const Color collectionPreIslamic = Color(0xFFDCEDC8); // Light Green
  static const Color collectionMyPicks = Color(0xFFBBDEFB); // Light Blue
  static const Color collectionDefault = Color(0xFFE3F2FD); // Light Blue Grey

  // Icon Colors
  static const Color iconLove = Color(0xFFFF8A80);
  static const Color iconWisdom = Color(0xFFFFD54F);
  static const Color iconPreIslamic = Color(0xFFAED581);
  static const Color iconMyPicks = Color(0xFF64B5F6);

  // Helper method to get color by name (Mock logic)
  static Color getCollectionColor(String name) {
    if (name.contains('الحب')) return collectionLove;
    if (name.contains('أمثال')) return collectionWisdom;
    if (name.contains('الجاهلي')) return collectionPreIslamic;
    if (name.contains('مختاراتي')) return collectionMyPicks;
    return collectionDefault;
  }
}
