import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../config/theme/app_theme.dart';

class VideoPreviewPage extends StatelessWidget {
  const VideoPreviewPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('معاينة الفيديو'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. Video Player Placeholder
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    // Video Frame
                    Container(
                      height: 220,
                      decoration: const BoxDecoration(
                        color: Color(0xFF1E293B), // Dark slate
                        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          // Play Button
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.play_arrow_rounded,
                              color: Colors.white,
                              size: 48,
                            ),
                          ),
                          // Title Overlay
                          const Positioned(
                            bottom: 16,
                            right: 16,
                            child: Text(
                              'إلقاء شعري من TikTok',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Controls Area
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: SliderTheme(
                                  data: SliderTheme.of(context).copyWith(
                                    thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
                                    overlayShape: const RoundSliderOverlayShape(overlayRadius: 16),
                                    activeTrackColor: Theme.of(context).primaryColor,
                                    inactiveTrackColor: Colors.grey.shade200,
                                    thumbColor: Theme.of(context).primaryColor,
                                    trackHeight: 4,
                                  ),
                                  child: Slider(
                                    value: 0.4,
                                    onChanged: (val) {},
                                  ),
                                ),
                              ),
                            ],
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '1:23',
                                style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
                              ),
                              Text(
                                '2:54',
                                style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // 2. Extracted Verses Section
              Text(
                'الأبيات المستخرجة:',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                ),
              ),
              const SizedBox(height: 8),
              Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).cardTheme.color,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Column(
                  children: [
                    _buildVerseItem(context, 'إذا الشعب يوماً أراد الحياة'),
                    const Divider(height: 1),
                    _buildVerseItem(context, 'فلا بد أن يستجيب القدر'),
                    const Divider(height: 1),
                    _buildVerseItem(context, 'وليس بد للقيود البقاء', isLast: true),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // 3. Info Summary Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFFF9FAFB), // Very light grey/off-white
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.grey.shade100),
                ),
                child: Column(
                  children: [
                    _buildInfoRow(context, 'المصدر:', 'TikTok'),
                    const SizedBox(height: 8),
                    _buildInfoRow(context, 'عدد الأبيات:', '3'),
                    const SizedBox(height: 8),
                    _buildInfoRow(
                      context,
                      'جودة التعرف:', 
                      '92%', 
                      valueColor: const Color(0xFF00C853), // Green
                      isBold: true,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // 4. Action Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => context.pop(),
                      icon: const Icon(Icons.delete_outline),
                      label: const Text('حذف'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        foregroundColor: Theme.of(context).colorScheme.onSurface,
                        side: BorderSide(
                            color: Theme.of(context)
                                .colorScheme
                                .onSurface
                                .withOpacity(0.2)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton.icon(
                      onPressed: () => context.pushNamed('cardCustomization'),
                      icon: const Icon(Icons.download_done_rounded),
                      label: const Text('المتابعة'),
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
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildVerseItem(BuildContext context, String text, {bool isLast = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
      child: Center(
        child: Text(
          text,
          style: AppTheme.poetryBodyStyle.copyWith(
            fontSize: 18,
            color: Theme.of(context).colorScheme.onSurface,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  Widget _buildInfoRow(BuildContext context, String label, String value,
      {Color? valueColor, bool isBold = false}) {
    // This widget is always used inside a light-colored container
    // So we use dark text regardless of theme
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFF666666), // Dark grey for light background
            fontSize: 14,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: valueColor ?? const Color(0xFF1A1A1A), // Dark text
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            fontSize: 14,
          ),
        ),
      ],
    );
  }
}
