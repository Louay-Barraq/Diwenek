import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../config/routes/app_router.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../config/theme/theme_context.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../../paywall/presentation/pro_providers.dart';
import '../../data/link_preview_service.dart';
import '../providers/extraction_controller.dart';
import '../widgets/extraction_progress_view.dart';
import '../widgets/extraction_runner.dart';

/// Flow C: read verses from a TikTok/YouTube post's public caption and cover
/// (official oEmbed only — the video itself is never downloaded).
class LinkImportPage extends ConsumerStatefulWidget {
  const LinkImportPage({super.key, this.initialText});
  final String? initialText;

  @override
  ConsumerState<LinkImportPage> createState() => _LinkImportPageState();
}

class _LinkImportPageState extends ConsumerState<LinkImportPage> {
  late final _controller = TextEditingController(
    text: widget.initialText == null ? '' : (LinkPreviewService.extractUrl(widget.initialText!) ?? widget.initialText),
  );
  LinkPreview? _preview;
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    if (_controller.text.isNotEmpty) WidgetsBinding.instance.addPostFrameCallback((_) => _fetch());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text;
    if (text == null || text.isEmpty) {
      // iOS returns nothing when the user declines "Allow Paste".
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('تعذّرت قراءة الحافظة. اضغط مطولاً على الحقل ثم اختر «لصق».'),
        ));
      }
      return;
    }
    _controller.text = LinkPreviewService.extractUrl(text) ?? text;
    _fetch();
  }

  Future<void> _fetch() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _loading = true;
      _error = null;
      _preview = null;
    });
    try {
      final preview = await ref.read(linkPreviewServiceProvider).fetch(text);
      if (mounted) setState(() => _preview = preview);
    } catch (e) {
      if (mounted) setState(() => _error = friendlyError(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(extractionControllerProvider);
    final isPro = ref.watch(isProProvider).value ?? false;
    final c = context.colors;
    final text = context.textStyles;
    final preview = _preview;

    return Scaffold(
      appBar: AppBar(leading: const NavBackButton(), leadingWidth: NavBackButton.width, title: const Text('استيراد من رابط')),
      body: Stack(
        children: [
          SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                TextField(
                  controller: _controller,
                  keyboardType: TextInputType.url,
                  textDirection: TextDirection.ltr,
                  textInputAction: TextInputAction.go,
                  onSubmitted: (_) => _fetch(),
                  decoration: InputDecoration(
                    hintText: 'الصق رابط تيك توك أو يوتيوب',
                    prefixIcon: const Icon(Icons.link_rounded),
                    suffixIcon: IconButton(
                      tooltip: 'لصق',
                      icon: const Icon(Icons.content_paste_rounded),
                      onPressed: _paste,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: _loading ? null : _fetch,
                  child: _loading
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Text('قراءة الرابط'),
                ),
                const SizedBox(height: 16),
                if (_error != null) ErrorPanel(message: _error!),
                if (preview != null) ...[
                  Card(
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (preview.thumbnail != null)
                          Image.memory(preview.thumbnail!, height: 220, fit: BoxFit.cover),
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('${preview.platform}${preview.author != null ? ' · ${preview.author}' : ''}',
                                  style: text.labelLarge?.copyWith(color: c.goldText)),
                              const SizedBox(height: 6),
                              Text(
                                preview.caption.isEmpty ? 'لا يوجد وصف لهذا المنشور.' : preview.caption,
                                maxLines: 6,
                                overflow: TextOverflow.ellipsis,
                                style: text.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (!preview.hasContent)
                    _NoCaptionPanel(platform: preview.platform)
                  else ...[
                    FilledButton.icon(
                      onPressed: state.isLoading
                          ? null
                          : () => runExtraction(
                                context,
                                ref,
                                LinkInput(preview),
                                emptyHint: 'لم نجد أبياتاً في وصف المنشور أو غلافه. '
                                    'احفظ الفيديو من التطبيق ثم استخرج الأبيات منه مباشرةً.',
                              ),
                      icon: const Icon(Icons.auto_awesome),
                      label: const Text('استخراج الأبيات'),
                    ),
                    const SizedBox(height: 8),
                    QuotaHint(isPro: isPro),
                  ],
                ],
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: c.surface,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text('الأبيات في الإلقاء الصوتي؟', style: text.titleSmall),
                      const SizedBox(height: 6),
                      Text(
                        'الرابط يعطينا الوصف والغلاف فقط. للاستماع إلى الإلقاء، احفظ الفيديو من تيك توك '
                        '(مشاركة ← حفظ الفيديو) ثم اختره هنا.',
                        style: text.bodySmall?.copyWith(color: c.textSecondary),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: () => context.pushReplacement(Routes.video),
                        icon: const Icon(Icons.movie_outlined),
                        label: const Text('استخراج من فيديو محفوظ'),
                      ),
                    ],
                  ),
                ),
              ],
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

/// Shown when a link gave us neither a caption nor a cover image (TikTok's
/// oEmbed no longer returns either), so extraction would have nothing to read.
class _NoCaptionPanel extends StatelessWidget {
  const _NoCaptionPanel({required this.platform});
  final String platform;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final text = context.textStyles;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.goldSoft,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('$platform لا يشارك نص المنشور مع التطبيقات الأخرى', style: text.titleSmall),
          const SizedBox(height: 6),
          Text(
            'أسرع طريقة: خذ لقطة شاشة للأبيات حين تظهر مكتوبة على الفيديو '
            '(كثيراً ما تُكتب كاملة في آخره)، ثم استخرجها من الصورة.',
            style: text.bodySmall?.copyWith(color: c.textSecondary),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: () => context.pushReplacement(Routes.image),
            icon: const Icon(Icons.image_outlined),
            label: const Text('استخراج من لقطة شاشة'),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => context.pushReplacement(Routes.frames),
            icon: const Icon(Icons.burst_mode_outlined),
            label: const Text('اختيار لقطات من فيديو محفوظ'),
          ),
        ],
      ),
    );
  }
}
