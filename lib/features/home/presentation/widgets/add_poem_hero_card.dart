import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../config/theme/app_theme.dart';
import '../../../../shared/widgets/animations/scale_button.dart';

class AddPoemHeroCard extends StatelessWidget {
  final VoidCallback onTap;

  const AddPoemHeroCard({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: ScaleButton(
        onPressed: onTap,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24.0),
          decoration: BoxDecoration(
            color: AppTheme.primaryColor,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF0D47A1).withOpacity(0.4),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                'أضف قصيدة جديدة',
                style: GoogleFonts.amiri( // Changed from Cairo to Amiri per user general pref for "identically" matching design if applicable, but design shows Cairo-ish? Sticking to Cairo for UI elements unless specified "all text of home header". Wait, user said "all text of the home header in amiri". "make the app look identical to that" image. The image text looks like Cairo or Noto Sans Arabic for UI. I will stick to Cairo for UI buttons but update if it looks wrong. 
                // Actually looking at the image "أضف قصيدة جديدة" looks bold.
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  height: 1.2,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'استخرج الأبيات من فيديو أو صورة\nوحولها إلى تحفة فنية',
                    style: GoogleFonts.cairo(
                  color: Colors.white.withOpacity(0.9),
                  fontSize: 14,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: null, // Handled by ScaleButton
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFC5A065), // Gold/Beige color from design
                    disabledBackgroundColor: const Color(0xFFC5A065),
                    foregroundColor: const Color(0xFF0D47A1), // Dark Blue text
                    disabledForegroundColor: const Color(0xFF0D47A1),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  icon: const Icon(Icons.add_rounded, size: 24),
                  label: Text(
                    'إبدأ الآن',
                        style: GoogleFonts.cairo(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
