import 'package:flutter/material.dart';
import 'package:diwenek/features/library/domain/entities/collection_entity.dart';

class AppColors {
  // Collection Colors (Backgrounds)
  static const Color collectionLove = Color(0xFFFFEBEE); 
  static const Color collectionWisdom = Color(0xFFFFF8E1);
  static const Color collectionPreIslamic = Color(0xFFF1F8E9);
  static const Color collectionMyPicks = Color(0xFFE3F2FD);
  static const Color collectionDefault = Color(0xFFF5F5F5);

  // Accent Colors (For text/icons on the above backgrounds)
  static const Color accentLove = Color(0xFFC62828);
  static const Color accentWisdom = Color(0xFFF9A825);
  static const Color accentPreIslamic = Color(0xFF558B2F);
  static const Color accentMyPicks = Color(0xFF1565C0);
  static const Color accentDefault = Color(0xFF455A64);

  static const List<Color> presets = [
    Color(0xFFC62828), // Ruby
    Color(0xFFF9A825), // Amber
    Color(0xFF2E7D32), // Emerald
    Color(0xFF1565C0), // Sapphire
    Color(0xFF6A1B9A), // Amethyst
    Color(0xFF455A64), // Slate
  ];

  static Color getCollectionColor(CollectionEntity collection) {
    if (collection.colorValue != null) {
      return Color(collection.colorValue!).withOpacity(0.12);
    }
    final name = collection.name;
    if (name.contains('الحب')) return collectionLove;
    if (name.contains('أمثال')) return collectionWisdom;
    if (name.contains('الجاهلي')) return collectionPreIslamic;
    if (name.contains('مختاراتي')) return collectionMyPicks;
    return collectionDefault;
  }

  static Color getCollectionAccent(CollectionEntity collection) {
    if (collection.colorValue != null) {
      return Color(collection.colorValue!);
    }
    final name = collection.name;
    if (name.contains('الحب')) return accentLove;
    if (name.contains('أمثال')) return accentWisdom;
    if (name.contains('الجاهلي')) return accentPreIslamic;
    if (name.contains('مختاراتي')) return accentMyPicks;
    return accentDefault;
  }
}
