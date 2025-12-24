import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart'; // Import GoogleFonts
import '../../../../config/theme/app_theme.dart';

class AddContentPage extends StatefulWidget {
  const AddContentPage({super.key});

  @override
  State<AddContentPage> createState() => _AddContentPageState();
}

class _AddContentPageState extends State<AddContentPage> {
  final TextEditingController _urlController = TextEditingController();

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('إضافة محتوى'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              // If can't pop, go back to home page (or another appropriate default)
              context.goNamed('home');
            }
          },
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header Question
              Text(
                'من أين تريد استخراج الشعر؟',
                style: GoogleFonts.amiri( // Keep Amiri
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
                textAlign: TextAlign.center, // Centered
              ),
              const SizedBox(height: 8),
              Text(
                'اختر المصدر وسنقوم باستخراج الأبيات تلقائياً',
                style: GoogleFonts.cairo(
                  fontSize: 14,
                  color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),

              // 1. Image Upload Card
              _ContentSourceCard(
                icon: Icons.image_outlined,
                title: 'استيراد صورة',
                subtitle: 'صورة من المعرض تحتوي على نص',
                onTap: () => context.pushNamed('imagePreview'),
              ),
              const SizedBox(height: 16),

              // 2. Video Upload Card
              _ContentSourceCard(
                icon: Icons.videocam_outlined,
                title: 'استيراد فيديو',
                subtitle: 'فيديو يحتوي على إلقاء شعري',
                onTap: () => context.pushNamed('videoPreview'),
              ),

              const SizedBox(height: 32),

              // 3. OR Separator
              Row(
                children: [
                  Expanded(
                      child: Divider(
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withOpacity(0.2))),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      'أو عن طريق الرابط',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context)
                                .colorScheme
                                .onSurface
                                .withOpacity(0.5),
                          ),
                    ),
                  ),
                  Expanded(
                      child: Divider(
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withOpacity(0.2))),
                ],
              ),

              const SizedBox(height: 32),

              // 4. Video Link Input
              TextField(
                controller: _urlController,
                decoration: InputDecoration(
                  hintText: 'لصق رابط تيك توك...', // Specific hint
                  hintStyle: GoogleFonts.cairo(
                    color: Theme.of(context).colorScheme.onSurface.withOpacity(0.4),
                  ),
                  prefixIcon: Icon(Icons.link,
                      color: Theme.of(context).brightness == Brightness.dark
                          ? Colors.white
                          : Theme.of(context).colorScheme.primary),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor: Theme.of(context).cardTheme.color,
                  suffixIcon: IconButton(
                    icon: Icon(Icons.paste,
                        color: Theme.of(context).brightness == Brightness.dark
                            ? Colors.white
                            : Theme.of(context).colorScheme.primary),
                    onPressed: () {
                      _urlController.text = "https://tiktok.com/@poet/video/123";
                    },
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // AI Disclaimer
              Align(
                alignment: Alignment.centerRight, // RTL alignment
                child: Text(
                  'سيتم استخراج الأبيات الشعرية تلقائياً باستخدام الذكاء الاصطناعي',
                  style: GoogleFonts.cairo(
                    fontSize: 12,
                    color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                  ),
                  textAlign: TextAlign.right,
                ),
              ),

              const SizedBox(height: 32),

              // 5. Action Button
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: () {
                    // Navigate based on whether URL is provided
                    if (_urlController.text.isNotEmpty) {
                      context.pushNamed('videoPreview');
                    } else {
                      // Optionally, navigate to image preview as a default or show error
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('الرجاء إدخال رابط أو اختيار صورة')),
                      );
                    }
                  },
                  child: Text(
                    'استخراج',
                    style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 16),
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

// Reusable card widget for image/video source selection
class _ContentSourceCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ContentSourceCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero, // Remove default card margin
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      elevation: 2,
      shadowColor: Theme.of(context).cardTheme.shadowColor,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? Colors.white.withOpacity(0.1)
                      : Theme.of(context).colorScheme.primary.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  color: Theme.of(context).brightness == Brightness.dark
                      ? Colors.white
                      : Theme.of(context).colorScheme.primary,
                  size: 32,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                title,
                style: AppTheme.amiriTitleMedium.copyWith(
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: GoogleFonts.cairo(
                  fontSize: 14,
                  color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
