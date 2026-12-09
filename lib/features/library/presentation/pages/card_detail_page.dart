import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:screenshot/screenshot.dart';

import '../../../../config/routes/app_router.dart';
import '../../../../config/theme/theme_context.dart';
import '../../../../shared/utils/card_export.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../editor/presentation/widgets/poem_card_preview.dart';
import '../../../paywall/presentation/pro_providers.dart';
import '../../domain/entities/poem_card_entity.dart';
import '../providers/library_providers.dart';
import '../widgets/collection_dialogs.dart';

class CardDetailPage extends ConsumerStatefulWidget {
  const CardDetailPage({super.key, required this.cardId, this.justSaved = false});
  final String cardId;
  final bool justSaved;

  @override
  ConsumerState<CardDetailPage> createState() => _CardDetailPageState();
}

class _CardDetailPageState extends ConsumerState<CardDetailPage> {
  final _screenshot = ScreenshotController();
  final _cardKey = GlobalKey();
  bool _busy = false;

  Future<void> _export(PoemCardEntity card, {required bool share, Rect? origin}) async {
    setState(() => _busy = true);
    try {
      final ctx = _cardKey.currentContext ?? context;
      final bytes = await CardExport.capture(_screenshot, ctx);
      if (share) {
        await CardExport.share(bytes, origin: origin);
      } else {
        await CardExport.saveToGallery(bytes);
        if (mounted) showAppSnack(context, 'حُفظت البطاقة في المعرض ✨');
      }
    } catch (e) {
      if (mounted) showErrorSnack(context, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _plainText(PoemCardEntity card) {
    final verses = card.verses.isNotEmpty ? card.verses : PoemCardPreview.versesFromText(card.poemText);
    final body = verses.map((v) => v.ajuz.isEmpty ? v.sadr : '${v.sadr}  ***  ${v.ajuz}').join('\n');
    final poet = card.poetName?.trim();
    return poet == null || poet.isEmpty ? body : '$body\n— $poet';
  }

  Future<void> _delete(PoemCardEntity card) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('حذف البطاقة؟'),
        content: const Text('ستُحذف من كل المجموعات أيضاً.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('إلغاء')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: c.colors.destructive),
            onPressed: () => Navigator.pop(c, true),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    final uid = ref.read(currentUidProvider);
    if (uid == null) return;
    try {
      await ref.read(libraryRepositoryProvider).deleteCard(uid, card.id);
      if (mounted) context.pop();
    } catch (e) {
      if (mounted) showErrorSnack(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final card = ref.watch(cardByIdProvider(widget.cardId));
    final isPro = ref.watch(isProProvider).value ?? false;

    if (card == null) {
      return Scaffold(
        appBar: AppBar(),
        body: ref.watch(userCardsProvider).isLoading
            ? const Center(child: CircularProgressIndicator())
            : const EmptyState(
                icon: Icons.style_outlined,
                title: 'البطاقة غير موجودة',
                message: 'ربما حُذفت من جهاز آخر.',
              ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(card.poetName?.trim().isNotEmpty ?? false ? card.poetName! : 'بطاقة'),
        actions: [
          IconButton(
            tooltip: 'تعديل التصميم',
            icon: const Icon(Icons.brush_outlined),
            onPressed: () => context.push(Routes.design, extra: DesignArgs(existingCardId: card.id)),
          ),
          PopupMenuButton<String>(
            onSelected: (v) {
              switch (v) {
                case 'copy':
                  Clipboard.setData(ClipboardData(text: _plainText(card)));
                  showAppSnack(context, 'نُسخ النص');
                case 'delete':
                  _delete(card);
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'copy', child: Text('نسخ النص')),
              PopupMenuItem(value: 'delete', child: Text('حذف البطاقة')),
            ],
          ),
        ],
      ),
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Screenshot(
                    controller: _screenshot,
                    child: KeyedSubtree(
                      key: _cardKey,
                      child: PoemCardPreview.fromCard(card, showWatermark: !isPro, rounded: false),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: Builder(
                      builder: (b) => FilledButton.icon(
                        onPressed: _busy
                            ? null
                            : () {
                                final box = b.findRenderObject() as RenderBox?;
                                final origin = box == null ? null : box.localToGlobal(Offset.zero) & box.size;
                                _export(card, share: true, origin: origin);
                              },
                        icon: const Icon(Icons.ios_share),
                        label: const Text('مشاركة'),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _busy ? null : () => _export(card, share: false),
                      icon: const Icon(Icons.download_outlined),
                      label: const Text('حفظ في المعرض'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () => showAddToCollectionSheet(context, ref, card.id),
                icon: const Icon(Icons.collections_bookmark_outlined),
                label: const Text('أضف إلى مجموعة'),
              ),
              if (!isPro) ...[
                const SizedBox(height: 16),
                TextButton.icon(
                  onPressed: () => context.push(Routes.paywall),
                  icon: const Icon(Icons.auto_awesome, size: 18),
                  label: const Text('أزل العلامة المائية مع برو'),
                ),
              ],
            ],
          ),
          if (_busy) const LinearProgressIndicator(),
        ],
      ),
    );
  }
}
