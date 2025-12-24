import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

class CardEntity extends Equatable {
  final String id;
  final String poemId; // Reference to PoemEntity
  final String? collectionId; // Optional: which collection it belongs to
  final String fontName;
  final double fontSize;
  final TextAlign textAlign;
  final Color backgroundColor;
  final Color textColor;
  final String? backgroundAsset; // e.g., image path

  const CardEntity({
    required this.id,
    required this.poemId,
    this.collectionId,
    this.fontName = 'Amiri',
    this.fontSize = 22.0,
    this.textAlign = TextAlign.center,
    this.backgroundColor = Colors.white,
    this.textColor = Colors.black,
    this.backgroundAsset,
  });

  @override
  List<Object?> get props => [
        id,
        poemId,
        collectionId,
        fontName,
        fontSize,
        textAlign,
        backgroundColor,
        textColor,
        backgroundAsset,
      ];
}
