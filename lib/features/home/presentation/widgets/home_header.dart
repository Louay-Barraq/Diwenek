import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../config/theme/app_theme.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final mainColor = isDark ? Colors.white : AppTheme.primaryColor;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Column(
            children: [
              Text(
                'مرحباً بك في',
                style: GoogleFonts.amiri(
                  fontSize: 24,
                  fontWeight: FontWeight.w400,
                  color: mainColor.withOpacity(0.8),
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'ديوانك',
                style: GoogleFonts.amiri(
                  fontSize: 42,
                  fontWeight: FontWeight.bold,
                  color: mainColor,
                  height: 1.1,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'حيث تلتقي الكلمات وتخلد المشاعر',
            style: GoogleFonts.amiri(
              fontSize: 16,
              color: mainColor.withOpacity(0.6),
              height: 1.4,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
