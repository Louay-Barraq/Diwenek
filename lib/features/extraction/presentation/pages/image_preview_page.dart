import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../config/theme/app_theme.dart';
import '../providers/extraction_provider.dart';

class ImagePreviewPage extends ConsumerStatefulWidget {
  const ImagePreviewPage({super.key});

  @override
  ConsumerState<ImagePreviewPage> createState() => _ImagePreviewPageState();
}

class _ImagePreviewPageState extends ConsumerState<ImagePreviewPage> {
  @override
  void initState() {
    super.initState();
    // Trigger image picker after the first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final state = ref.read(extractionProvider);
      if (state.imageFile == null) {
        // Default to gallery, or we could pass this as arg
        ref
            .read(extractionProvider.notifier)
            .pickImage(ImageSource.gallery)
            .then((_) {
          // Auto-start extraction once image is picked
          if (ref.read(extractionProvider).imageFile != null) {
            ref.read(extractionProvider.notifier).extractPoetry();
          } else {
            // User cancelled picker
            context.pop();
          }
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(extractionProvider);
    final imageFile = state.imageFile;
    final extractionAsync = state.extractionResult;

    return Scaffold(
      appBar: AppBar(
        title: const Text('معاينة الصورة'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: imageFile == null
          ? const Center(
              child: CircularProgressIndicator()) // Waiting for picker
          : SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ClipRRect(
                      borderRadius:
                          const BorderRadius.vertical(top: Radius.circular(20)),
                      child: Container(
                        height: 350,
                        width: double.infinity,
                        color: Colors.grey.shade900,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.file(
                              imageFile,
                              fit: BoxFit.contain,
                              cacheWidth:
                                  1000, // Optimize memory for large images
                            ),
                            if (extractionAsync.isLoading)
                              Container(
                                color: Colors.black.withValues(alpha: 0.5),
                                child: const Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    CircularProgressIndicator(
                                        color: Colors.white),
                                    SizedBox(height: 16),
                                    Text(
                                      'جاري تحليل الصورة...',
                                      style: TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),

                    // 2. Status/Result Area
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 12),
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardTheme.color,
                        borderRadius: const BorderRadius.vertical(
                            bottom: Radius.circular(20)),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 5,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: extractionAsync.when(
                        data: (poem) {
                          if (poem == null) {
                            return const Text('في انتظار التحليل...');
                          }
                          if (poem.verses.isEmpty) {
                            return const Row(
                              children: [
                                Icon(Icons.info_outline, color: Colors.orange),
                                SizedBox(width: 8),
                                Expanded(
                                    child: Text(
                                        'لم يتم العثور على شعر في هذه الصورة. حاول مرة أخرى مع صورة أوضح.',
                                        style: TextStyle(fontSize: 12))),
                              ],
                            );
                          }
                          return Row(
                            children: [
                              const Icon(Icons.check_circle,
                                  color: Colors.green),
                              const SizedBox(width: 8),
                              const Text('تم استخراج النص بنجاح',
                                  style:
                                      TextStyle(fontWeight: FontWeight.bold)),
                              const Spacer(),
                              Text('${poem.verses.length} أبيات',
                                  style: const TextStyle(color: Colors.grey)),
                            ],
                          );
                        },
                        loading: () => const Text('جاري المعالجة...'),
                        error: (err, _) {
                          final errorMsg = err.toString().toLowerCase();
                          final isBusy = errorMsg.contains('503') ||
                              errorMsg.contains('overloaded') ||
                              errorMsg.contains('busy');

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(Icons.error, color: Colors.red),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      isBusy
                                          ? 'الخادم مشغول حالياً بكثرة الطلبات. يرجى إعادة المحاولة بعد قليل.'
                                          : 'خطأ: $err',
                                      style: const TextStyle(
                                          color: Colors.red, fontSize: 13),
                                    ),
                                  ),
                                ],
                              ),
                              if (isBusy) ...[
                                const SizedBox(height: 8),
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: TextButton.icon(
                                    onPressed: () => ref
                                        .read(extractionProvider.notifier)
                                        .extractPoetry(),
                                    icon: const Icon(Icons.refresh, size: 18),
                                    label: const Text('إعادة المحاولة'),
                                    style: TextButton.styleFrom(
                                      backgroundColor:
                                          Colors.red.withOpacity(0.05),
                                      foregroundColor: AppTheme.primaryColor,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          );
                        },
                      ),
                    ),

                    const SizedBox(height: 24),

                    // 3. Extracted Text Display (if success AND not empty)
                    if (extractionAsync.hasValue &&
                        extractionAsync.value != null &&
                        extractionAsync.value!.verses.isNotEmpty) ...[
                      Text(
                        'النص المكتشف:',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurface
                                  .withValues(alpha: 0.7),
                            ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Theme.of(context).cardTheme.color,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: Column(
                          children: extractionAsync.value!.verses.map((verse) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 8.0),
                              child: Text(
                                '${verse.sadr} ... ${verse.ajuz}',
                                style: AppTheme.poetryBodyStyle.copyWith(
                                  fontSize: 18,
                                  color:
                                      Theme.of(context).colorScheme.onSurface,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ],

                    const SizedBox(height: 32),

                    // 4. Action Buttons
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              ref.read(extractionProvider.notifier).reset();
                              context.pop();
                            },
                            icon: const Icon(Icons.delete_outline),
                            label: const Text('إلغاء'),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              foregroundColor: Colors.red.shade400,
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          flex: 2,
                          child: ElevatedButton.icon(
                            onPressed: (extractionAsync.value != null &&
                                    extractionAsync.value!.verses.isNotEmpty)
                                ? () {
                                    // Navigate to poem editor with the extracted poem
                                    context.pushNamed(
                                      'poemEditor',
                                      extra: extractionAsync.value!,
                                    );
                                  }
                                : null, // Disable if no result
                            icon: const Icon(Icons.edit_note),
                            label: const Text('المتابعة للتحرير'),
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 14),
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
}
