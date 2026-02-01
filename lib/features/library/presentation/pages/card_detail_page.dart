import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:diwenek/features/library/domain/entities/poem_card_entity.dart';
import 'package:diwenek/features/editor/presentation/widgets/poem_card_preview.dart';
import 'package:diwenek/features/library/presentation/providers/card_provider.dart';

class CardDetailPage extends ConsumerStatefulWidget {
  final PoemCardEntity card;

  const CardDetailPage({super.key, required this.card});

  @override
  ConsumerState<CardDetailPage> createState() => _CardDetailPageState();
}

class _CardDetailPageState extends ConsumerState<CardDetailPage> {
  final ScreenshotController _screenshotController = ScreenshotController();

  @override
  Widget build(BuildContext context) {
    final card = widget.card;
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        title: const Text('تفاصيل البطاقة'),
        backgroundColor: Theme.of(context).colorScheme.surface,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => context.pushNamed(
              'cardCustomization',
              extra: {'existingCard': card},
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.red),
            onPressed: () => _confirmDelete(context, ref, card),
          ),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: FittedBox(
            fit: BoxFit.contain,
            child: SizedBox(
              width: 400, // Matching the editor's "Golden Standard"
              height: 400 / card.aspectRatio,
              child: Hero(
                tag: 'card_${card.id}',
                // Material prevents yellow/black overflow lines during Hero flight
                child: Material(
                  type: MaterialType.transparency,
                  child: Screenshot(
                    controller: _screenshotController,
                    child: PoemCardPreview(
                      poemText: card.poemText,
                      fontName: card.fontName,
                      fontSize: card.fontSize,
                      backgroundColor: Color(card.backgroundColorValue),
                      textColor: Color(card.textColorValue),
                      aspectRatio: card.aspectRatio,
                      enableSmartLayout: card.enableSmartLayout,
                      isBold: card.isBold,
                      lineSpacing: card.lineSpacing,
                      poetName: card.poetName,
                      showPoet: card.showPoet,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _shareCard,
        label: const Text('مشاركة'),
        icon: const Icon(Icons.share),
      ),
    );
  }

  void _confirmDelete(
      BuildContext context, WidgetRef ref, PoemCardEntity card) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('حذف البطاقة'),
        content: const Text('هل أنت متأكد من حذف هذه البطاقة؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () {
              ref
                  .read(poemCardRepositoryProvider)
                  .deleteCard(card.uid, card.id);
              Navigator.pop(context); // Close dialog
              context.pop(); // Go back to library
            },
            child: const Text('حذف', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  Future<void> _shareCard() async {
    try {
      final imageBytes = await _screenshotController.capture();
      if (imageBytes == null) return;

      final tempDir = await getTemporaryDirectory();
      final tempFile = File(
          '${tempDir.path}/diwenek_share_${DateTime.now().millisecondsSinceEpoch}.png');
      await tempFile.writeAsBytes(imageBytes);

      await Share.shareXFiles(
        [XFile(tempFile.path)],
        // text: 'تم تصميم هذه البطاقة باستخدام تطبيق #ديوانك ✨',
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ في المشاركة: $e')),
        );
      }
    }
  }
}
