import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';

/// The two gold bars between sadr and ajuz: the brand's verse divider.
class VerseCaesura extends StatelessWidget {
  const VerseCaesura({super.key, this.barWidth = 20, this.thickness = 3, this.color = BrandColors.gold});

  final double barWidth;
  final double thickness;
  final Color color;

  @override
  Widget build(BuildContext context) {
    Widget bar() => Container(
          width: barWidth,
          height: thickness,
          decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(thickness)),
        );
    return ExcludeSemantics(
      child: Row(mainAxisSize: MainAxisSize.min, children: [bar(), SizedBox(width: thickness * 2), bar()]),
    );
  }
}
