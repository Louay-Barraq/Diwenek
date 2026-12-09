import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/constants/app_limits.dart';
import '../../../../config/theme/theme_context.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../../paywall/presentation/pro_providers.dart';
import '../providers/extraction_controller.dart';
import '../widgets/extraction_progress_view.dart';
import '../widgets/extraction_runner.dart';

class ImagePreviewPage extends ConsumerStatefulWidget {
  const ImagePreviewPage({super.key, this.initialFile});
  final File? initialFile;

  @override
  ConsumerState<ImagePreviewPage> createState() => _ImagePreviewPageState();
}

class _ImagePreviewPageState extends ConsumerState<ImagePreviewPage> {
  File? _file;

  @override
  void initState() {
    super.initState();
    _file = widget.initialFile;
  }

  Future<void> _pick(ImageSource source) async {
    try {
      final picked = await ImagePicker().pickImage(
        source: source,
        maxWidth: AppLimits.maxImageSide,
        maxHeight: AppLimits.maxImageSide,
        imageQuality: AppLimits.aiJpegQuality,
      );
      if (picked != null) setState(() => _file = File(picked.path));
    } catch (e) {
      if (mounted) showAppSnack(context, 'تعذّر فتح الصور. تحقّق من الأذونات.', error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(extractionControllerProvider);
    final isPro = ref.watch(isProProvider).value ?? false;
    final c = context.colors;

    return Scaffold(
      appBar: AppBar(leading: const NavBackButton(), leadingWidth: NavBackButton.width, title: const Text('استخراج من صورة')),
      body: Stack(
        children: [
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: _file == null
                        ? EmptyState(
                            icon: Icons.image_search_rounded,
                            title: 'اختر صورة فيها شعر',
                            message: 'لقطة شاشة من تيك توك أو إنستغرام، أو صورة صفحة من ديوان.',
                          )
                        : ClipRRect(
                            borderRadius: BorderRadius.circular(18),
                            child: Container(
                              color: c.surface,
                              child: Image.file(_file!, fit: BoxFit.contain),
                            ),
                          ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _pick(ImageSource.gallery),
                          icon: const Icon(Icons.photo_library_outlined),
                          label: const Text('المعرض'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _pick(ImageSource.camera),
                          icon: const Icon(Icons.photo_camera_outlined),
                          label: const Text('الكاميرا'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: _file == null || state.isLoading
                        ? null
                        : () => runExtraction(context, ref, ImageInput(_file!)),
                    icon: const Icon(Icons.auto_awesome),
                    label: const Text('استخراج الأبيات'),
                  ),
                  const SizedBox(height: 8),
                  QuotaHint(isPro: isPro),
                ],
              ),
            ),
          ),
          if (state.progress case final progress?)
            ExtractionProgressView(
              progress: progress,
              onCancel: ref.read(extractionControllerProvider.notifier).cancel,
            ),
        ],
      ),
    );
  }
}
