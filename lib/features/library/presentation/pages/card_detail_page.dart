import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:screenshot/screenshot.dart';

import '../../../../config/routes/app_router.dart';
import '../../../../config/theme/app_tokens.dart';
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
        if (mounted) showAppSnack(context, 'حُفظت الصورة في المعرض');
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
  void initState() {
    super.initState();
    if (widget.justSaved) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) showAppSnack(context, 'أُضيفت إلى ديوانك ✓');
      });
    }
  }

  Rect? _originOf(BuildContext context) {
    final box = context.findRenderObject() as RenderBox?;
    return box == null ? null : box.localToGlobal(Offset.zero) & box.size;
  }

  @override
  Widget build(BuildContext context) {
    final card = ref.watch(cardByIdProvider(widget.cardId));
    final isPro = ref.watch(isProProvider).value ?? false;

    if (card == null) {
      return Scaffold(
        appBar: AppBar(leading: const NavBackButton(), leadingWidth: NavBackButton.width),
        body: ref.watch(userCardsProvider).isLoading
            ? const Center(child: CircularProgressIndicator())
            : const EmptyState(
                icon: Icons.style_outlined,
                title: 'البطاقة غير موجودة',
                message: 'ربما حُذفت من جهاز آخر.',
              ),
      );
    }

    final collections = (ref.watch(userCollectionsProvider).value ?? const [])
        .where((c) => c.cardIds.contains(card.id))
        .map((c) => c.name)
        .toList();
    final poet = card.poetName?.trim();

    return Scaffold(
      appBar: AppBar(
        leading: const NavBackButton(),
        leadingWidth: NavBackButton.width,
        title: Text(poet == null || poet.isEmpty ? 'بطاقة' : poet),
        actions: [
          PopupMenuButton<String>(
            tooltip: 'المزيد',
            icon: const Icon(Icons.more_horiz_rounded),
            onSelected: (v) {
              switch (v) {
                case 'copy':
                  Clipboard.setData(ClipboardData(text: _plainText(card)));
                  showAppSnack(context, 'نُسخ النص');
                case 'delete':
                  _delete(card);
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'copy',
                child: ListTile(leading: Icon(Icons.copy_rounded), title: Text('نسخ النص')),
              ),
              PopupMenuItem(
                value: 'delete',
                child: ListTile(
                  leading: Icon(Icons.delete_outline_rounded, color: context.colors.destructive),
                  title: Text('حذف البطاقة', style: TextStyle(color: context.colors.destructive)),
                ),
              ),
            ],
          ),
        ],
      ),
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.screen, AppSpacing.sm, AppSpacing.screen, AppSpacing.xxxl),
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppRadii.card),
                      boxShadow: [
                        BoxShadow(color: Colors.black.withValues(alpha: 0.12), blurRadius: 24, offset: const Offset(0, 10)),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadii.card),
                      child: Screenshot(
                        controller: _screenshot,
                        child: KeyedSubtree(
                          key: _cardKey,
                          child: PoemCardPreview.fromCard(card, showWatermark: !isPro, rounded: false),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),
              Row(
                children: [
                  Expanded(
                    child: Builder(
                      builder: (b) => _ActionTile(
                        icon: Icons.ios_share_rounded,
                        label: 'مشاركة',
                        prominent: true,
                        onTap: _busy ? null : () => _export(card, share: true, origin: _originOf(b)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _ActionTile(
                      icon: Icons.download_rounded,
                      label: 'حفظ صورة',
                      onTap: _busy ? null : () => _export(card, share: false),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _ActionTile(
                      icon: Icons.brush_outlined,
                      label: 'تعديل',
                      onTap: () => context.push(Routes.design, extra: DesignArgs(existingCardId: card.id)),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _ActionTile(
                      icon: Icons.drive_file_move_outline,
                      label: 'نقل',
                      onTap: () => showAddToCollectionSheet(context, ref, card.id),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.section),
              GroupedSection(
                children: [
                  GroupedRow(
                    icon: Icons.collections_bookmark_outlined,
                    title: 'المجموعات',
                    value: collections.isEmpty ? 'لا شيء' : collections.join('، '),
                    onTap: () => showAddToCollectionSheet(context, ref, card.id),
                  ),
                  GroupedRow(
                    icon: Icons.calendar_today_outlined,
                    title: 'أُضيفت',
                    value: _formatDate(card.createdAt),
                    showChevron: false,
                  ),
                ],
              ),
              if (!isPro) ...[
                const SizedBox(height: AppSpacing.md),
                TextButton(
                  onPressed: () => context.push(Routes.paywall),
                  style: TextButton.styleFrom(foregroundColor: context.colors.goldText),
                  child: const Text('أزل العلامة المائية مع ديوانك برو ✦'),
                ),
              ],
            ],
          ),
          if (_busy) const LinearProgressIndicator(),
        ],
      ),
    );
  }

  static const _months = [
    'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو',
    'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر',
  ];

  static String _formatDate(DateTime d) => '${d.day} ${_months[d.month - 1]} ${d.year}';
}

/// A square action button: icon over label.
class _ActionTile extends StatelessWidget {
  const _ActionTile({required this.icon, required this.label, required this.onTap, this.prominent = false});

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool prominent;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final fg = prominent ? c.onAccent : c.onAccentSoft;
    return Material(
      color: prominent ? c.accent : c.surface,
      borderRadius: BorderRadius.circular(AppRadii.card),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadii.card),
        onTap: onTap,
        child: SizedBox(
          height: 76,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: fg, size: 24),
              const SizedBox(height: 6),
              Text(label, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: fg)),
            ],
          ),
        ),
      ),
    );
  }
}
