import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../config/theme/app_theme.dart';

class ExtractionResultPage extends StatefulWidget {
  const ExtractionResultPage({super.key});

  @override
  State<ExtractionResultPage> createState() => _ExtractionResultPageState();
}

class _ExtractionResultPageState extends State<ExtractionResultPage> {
  // Mock extracted text
  final TextEditingController _poemController = TextEditingController(
    text: 'ألا ليت الشباب يعود يوماً\nفأخبره بما فعل المشيب',
  );

  @override
  void dispose() {
    _poemController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('استخراج القصيدة'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Editable Text Area for Poem
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardTheme.color,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withOpacity(0.1)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.03),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: TextField(
                    controller: _poemController,
                    maxLines: null, // Allows multiline input
                    expands: true, // Takes all available vertical space
                    textAlign: TextAlign.center, // Center text
                    style: AppTheme.poetryBodyStyle.copyWith(
                      fontSize: 18,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                    decoration: InputDecoration(
                      hintText: 'النص الشعري المستخرج...',
                      hintStyle: AppTheme.poetryBodyStyle.copyWith(
                        fontSize: 18,
                        color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
                      ),
                      border: InputBorder.none, // No border for clean look
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Action Chips
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ActionChip(
                    avatar: Icon(Icons.auto_fix_high_rounded, color: AppTheme.primaryColor),
                    label: Text(
                      'تحسين النص',
                      style: TextStyle(color: AppTheme.primaryColor),
                    ),
                    onPressed: () {
                      // Mock action
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('تحسين النص (Mock)')),
                      );
                    },
                    backgroundColor: AppTheme.primaryColor.withOpacity(0.08),
                    side: BorderSide(color: AppTheme.primaryColor.withOpacity(0.1)),
                  ),
                  const SizedBox(width: 16),
                  ActionChip(
                    avatar: Icon(Icons.cut_outlined, color: AppTheme.primaryColor),
                    label: Text(
                      'تقسيم الأبيات',
                      style: TextStyle(color: AppTheme.primaryColor),
                    ),
                    onPressed: () {
                      // Mock action
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('تقسيم الأبيات (Mock)')),
                      );
                    },
                    backgroundColor: AppTheme.primaryColor.withOpacity(0.08),
                    side: BorderSide(color: AppTheme.primaryColor.withOpacity(0.1)),
                  ),
                ],
              ),

              const SizedBox(height: 32),

              // Continue Button
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton.icon(
                  onPressed: () {
                    context.pushNamed(
                      'cardCustomization',
                      extra: {'initialPoemText': _poemController.text},
                    );
                  },
                  icon: const Icon(Icons.check_rounded),
                  label: const Text('متابعة'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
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
