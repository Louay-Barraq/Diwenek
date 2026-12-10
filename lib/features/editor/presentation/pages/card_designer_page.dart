import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:screenshot/screenshot.dart';

import '../../../../config/routes/app_router.dart';
import '../../../../config/theme/app_tokens.dart';
import '../../../../config/theme/theme_context.dart';
import '../../../../shared/utils/card_export.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../../paywall/presentation/pro_providers.dart';
import '../../domain/card_style.dart';
import '../providers/card_design_controller.dart';
import '../widgets/panels/colors_panel.dart';
import '../widgets/panels/font_panel.dart';
import '../widgets/panels/size_panel.dart';
import '../widgets/poem_card_preview.dart';

/// Designs a card: live preview on top, one panel at a time below.
class CardDesignerPage extends ConsumerStatefulWidget {
  const CardDesignerPage({super.key, required this.input});
  final CardDesignInput input;

  @override
  ConsumerState<CardDesignerPage> createState() => _CardDesignerPageState();
}

class _CardDesignerPageState extends ConsumerState<CardDesignerPage> {
  final _screenshot = ScreenshotController();
  final _previewKey = GlobalKey();
  var _sharing = false;

  CardDesignController get _controller => ref.read(cardDesignControllerProvider(widget.input).notifier);

  void _openPaywall(String reason) => context.push(Routes.paywall, extra: reason);

  Future<void> _save() async {
    final router = GoRouter.of(context);
    final editing = ref.read(cardDesignControllerProvider(widget.input)).isEditing;
    try {
      final card = await _controller.save();
      if (!mounted) return;
      if (editing) {
        showAppSnack(context, 'حُفظت التعديلات');
        router.pop();
      } else {
        // Leave the add flow and land on the new card.
        router.go(Routes.home);
        router.push(Routes.card(card.id), extra: const CardDetailArgs(justSaved: true));
      }
    } catch (e) {
      if (mounted) showErrorSnack(context, e);
    }
  }

  Future<void> _share() async {
    setState(() => _sharing = true);
    try {
      final bytes = await CardExport.capture(_screenshot, _previewKey.currentContext ?? context);
      if (!mounted) return;
      final box = context.findRenderObject() as RenderBox?;
      await CardExport.share(bytes, origin: box == null ? null : box.localToGlobal(Offset.zero) & box.size);
    } catch (e) {
      if (mounted) showErrorSnack(context, e);
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(cardDesignControllerProvider(widget.input));
    final isPro = ref.watch(isProProvider).value ?? false;
    final c = context.colors;
    final style = state.style;
    void update(CardStyle newStyle) => _controller.updateStyle((_) => newStyle);

    return Scaffold(
      appBar: AppBar(
        leading: const NavBackButton(),
        leadingWidth: NavBackButton.width,
        title: Text(state.isEditing ? 'تعديل البطاقة' : 'صمّم البطاقة'),
        actions: [
          IconButton(
            tooltip: 'مشاركة',
            icon: const Icon(Icons.ios_share_rounded),
            onPressed: _sharing ? null : _share,
          ),
          const SizedBox(width: AppSpacing.xs),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.xxl, AppSpacing.sm, AppSpacing.xxl, AppSpacing.md),
              child: Center(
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
                      key: _previewKey,
                      controller: _screenshot,
                      child: PoemCardPreview(
                        verses: state.verses,
                        fontName: style.fontId,
                        fontSize: style.fontSize,
                        backgroundColor: style.background,
                        textColor: style.textColor,
                        aspectRatio: style.ratio.value,
                        enableSmartLayout: style.smartLayout,
                        isBold: style.bold,
                        lineSpacing: style.lineSpacing,
                        poetName: state.poet,
                        showPoet: style.showPoet,
                        showWatermark: !isPro,
                        rounded: false,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (!isPro)
            TextButton(
              onPressed: () => _openPaywall('أزل العلامة المائية وافتح كل الخطوط'),
              style: TextButton.styleFrom(foregroundColor: c.goldText),
              child: const Text('أزل العلامة المائية مع ديوانك برو ✦', style: TextStyle(fontSize: 13)),
            ),
          Container(
            decoration: BoxDecoration(
              color: c.background,
              border: Border(top: BorderSide(color: c.border)),
            ),
            padding: const EdgeInsets.fromLTRB(AppSpacing.screen, AppSpacing.md, AppSpacing.screen, AppSpacing.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SegmentedControl<DesignPanel>(
                  segments: [for (final p in DesignPanel.values) (p, p.label)],
                  selected: state.panel,
                  onChanged: _controller.showPanel,
                ),
                const SizedBox(height: AppSpacing.md),
                SizedBox(
                  height: 196,
                  child: SingleChildScrollView(
                    child: AnimatedSwitcher(
                      duration: AppMotion.fast,
                      child: KeyedSubtree(
                        key: ValueKey(state.panel),
                        child: switch (state.panel) {
                          DesignPanel.font => FontPanel(
                              style: style,
                              isPro: isPro,
                              onChanged: update,
                              onLocked: () => _openPaywall('افتح جميع الخطوط العربية'),
                            ),
                          DesignPanel.colors => ColorsPanel(style: style, onChanged: update),
                          DesignPanel.size => SizePanel(
                              style: style,
                              poet: state.hasPoet ? state.poet : null,
                              onChanged: update,
                            ),
                        },
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomActionBar(
        child: FilledButton(
          onPressed: state.saving ? null : _save,
          child: state.saving
              ? const SizedBox.square(dimension: 22, child: CircularProgressIndicator(strokeWidth: 2.5))
              : Text(state.isEditing ? 'حفظ التعديلات' : 'احفظ في ديوانك'),
        ),
      ),
    );
  }
}
