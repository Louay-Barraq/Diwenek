import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:screenshot/screenshot.dart';
import 'package:uuid/uuid.dart';

import '../../../../config/routes/app_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_fonts.dart';
import '../../../../shared/utils/card_export.dart';
import '../../../../shared/widgets/common.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../extraction/domain/entities/poem_entity.dart';
import '../../../library/domain/entities/poem_card_entity.dart';
import '../../../library/presentation/providers/library_providers.dart';
import '../../../paywall/presentation/pro_providers.dart';
import '../widgets/poem_card_preview.dart';

class CardCustomizationPage extends ConsumerStatefulWidget {
  const CardCustomizationPage({super.key, this.initialPoem, this.existingCardId});

  final PoemEntity? initialPoem;
  final String? existingCardId;

  @override
  ConsumerState<CardCustomizationPage> createState() => _CardCustomizationPageState();
}

class _CardCustomizationPageState extends ConsumerState<CardCustomizationPage> {
  static const _ratios = <(String, double)>[('مربع', 1), ('منشور', 4 / 5), ('قصة', 9 / 16)];

  final _screenshot = ScreenshotController();
  final _previewKey = GlobalKey();

  late List<Verse> _verses;
  String _font = 'أميري';
  double _fontSize = 22;
  Color _bg = BrandColors.paper;
  Color _textColor = BrandColors.text;
  double _ratio = 4 / 5;
  bool _smart = true;
  bool _bold = false;
  double _spacing = 1.6;
  bool _showPoet = true;
  String? _poet;
  DateTime? _createdAt;
  bool _busy = false;
  bool _saved = false;

  bool get _isEditing => widget.existingCardId != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingCardId != null
        ? ref.read(cardByIdProvider(widget.existingCardId!))
        : null;
    if (existing != null) {
      _verses = existing.verses.isNotEmpty
          ? existing.verses
          : PoemCardPreview.versesFromText(existing.poemText);
      _font = existing.fontName;
      _fontSize = existing.fontSize;
      _bg = Color(existing.backgroundColorValue);
      _textColor = Color(existing.textColorValue);
      _ratio = existing.aspectRatio;
      _smart = existing.enableSmartLayout;
      _bold = existing.isBold;
      _spacing = existing.lineSpacing;
      _showPoet = existing.showPoet;
      _poet = existing.poetName;
      _createdAt = existing.createdAt;
    } else {
      final poem = widget.initialPoem ?? const PoemEntity(verses: []);
      _verses = poem.verses;
      _poet = poem.poet;
      _showPoet = poem.poet != null;
      // Long poems start smaller so they fit.
      if (_verses.length > 6) _fontSize = 18;
      if (_verses.length > 10) _fontSize = 15;
    }
  }

  PoemCardEntity _buildCard(String uid) => PoemCardEntity(
        id: widget.existingCardId ?? const Uuid().v4(),
        uid: uid,
        poemText: _verses.map((v) => v.ajuz.isEmpty ? v.sadr : '${v.sadr}   ${v.ajuz}').join('\n'),
        verses: _verses,
        fontName: _font,
        fontSize: _fontSize,
        backgroundColorValue: _bg.toARGB32(),
        textColorValue: _textColor.toARGB32(),
        aspectRatio: _ratio,
        enableSmartLayout: _smart,
        isBold: _bold,
        lineSpacing: _spacing,
        createdAt: _createdAt ?? DateTime.now(),
        poetName: _poet,
        showPoet: _showPoet,
      );

  Future<void> _save() async {
    final uid = ref.read(currentUidProvider);
    if (uid == null) return;
    setState(() => _busy = true);
    try {
      final card = _buildCard(uid);
      await ref.read(libraryRepositoryProvider).saveCard(card);
      _createdAt = card.createdAt;
      if (!mounted) return;
      setState(() => _saved = true);
      showAppSnack(context, _isEditing ? 'تم حفظ التعديلات ✓' : 'أُضيفت البطاقة إلى ديوانك ✓');
      if (_isEditing) context.pop();
    } catch (e) {
      if (mounted) showErrorSnack(context, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _export({required bool share}) async {
    setState(() => _busy = true);
    try {
      final bytes = await CardExport.capture(_screenshot, _previewKey.currentContext ?? context);
      if (!mounted) return;
      if (share) {
        final box = context.findRenderObject() as RenderBox?;
        await CardExport.share(bytes, origin: box == null ? null : box.localToGlobal(Offset.zero) & box.size);
      } else {
        await CardExport.saveToGallery(bytes);
        if (mounted) showAppSnack(context, 'حُفظت الصورة في المعرض ✓');
      }
    } catch (e) {
      if (mounted) showErrorSnack(context, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _openPaywall(String reason) => context.push(Routes.paywall, extra: reason);

  @override
  Widget build(BuildContext context) {
    final isPro = ref.watch(isProProvider).value ?? false;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'تعديل البطاقة' : 'تصميم البطاقة'),
        actions: [
          IconButton(
            tooltip: 'حفظ في المعرض',
            icon: const Icon(Icons.download_rounded),
            onPressed: _busy ? null : () => _export(share: false),
          ),
          IconButton(
            tooltip: 'مشاركة',
            icon: const Icon(Icons.ios_share_rounded),
            onPressed: _busy ? null : () => _export(share: true),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 12),
                child: Center(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [
                        BoxShadow(color: Colors.black.withValues(alpha: 0.10), blurRadius: 24, offset: const Offset(0, 10)),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(18),
                      child: Screenshot(
                        key: _previewKey,
                        controller: _screenshot,
                        child: PoemCardPreview(
                          verses: _verses,
                          fontName: _font,
                          fontSize: _fontSize,
                          backgroundColor: _bg,
                          textColor: _textColor,
                          aspectRatio: _ratio,
                          enableSmartLayout: _smart,
                          isBold: _bold,
                          lineSpacing: _spacing,
                          poetName: _poet,
                          showPoet: _showPoet,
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
              TextButton.icon(
                onPressed: () => _openPaywall('أزل العلامة المائية وافتح كل الخطوط'),
                icon: const Icon(Icons.auto_awesome, size: 18, color: BrandColors.gold),
                label: const Text('إزالة العلامة المائية مع ديوانك برو'),
              ),
            Container(
              height: 300,
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
                border: Border.all(color: theme.dividerColor),
              ),
              child: DefaultTabController(
                length: 3,
                child: Column(
                  children: [
                    const TabBar(tabs: [Tab(text: 'الخط'), Tab(text: 'الألوان'), Tab(text: 'التنسيق')]),
                    Expanded(
                      child: TabBarView(children: [
                        _fontTab(isPro),
                        _colorsTab(),
                        _layoutTab(),
                      ]),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                      child: FilledButton.icon(
                        onPressed: _busy || (_saved && !_isEditing) ? null : _save,
                        icon: _busy
                            ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                            : Icon(_saved && !_isEditing ? Icons.check_rounded : Icons.bookmark_add_rounded),
                        label: Text(_isEditing
                            ? 'حفظ التعديلات'
                            : _saved
                                ? 'محفوظة في ديوانك'
                                : 'حفظ في ديوانك'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _fontTab(bool isPro) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SizedBox(
          height: 48,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: CardFont.all.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, i) {
              final f = CardFont.all[i];
              final locked = f.isPro && !isPro;
              return ChoiceChip(
                selected: _font == f.id,
                label: Row(mainAxisSize: MainAxisSize.min, children: [
                  Text(f.id, style: TextStyle(fontFamily: f.family, fontSize: 16)),
                  if (locked) ...[const SizedBox(width: 6), const ProBadge(compact: true)],
                ]),
                onSelected: (_) {
                  if (locked) return _openPaywall('افتح جميع الخطوط العربية');
                  setState(() => _font = f.id);
                },
              );
            },
          ),
        ),
        _sliderRow('الحجم', _fontSize, 12, 40, (v) => setState(() => _fontSize = v), label: '${_fontSize.round()}'),
        SwitchListTile.adaptive(
          contentPadding: EdgeInsets.zero,
          title: const Text('خط عريض'),
          value: _bold,
          onChanged: (v) => setState(() => _bold = v),
        ),
      ],
    );
  }

  Widget _colorsTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('الخلفية', style: TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 10),
        _swatches(CardColors.backgrounds, _bg, (c) => setState(() {
              _bg = c;
              _textColor = CardColors.onBackground(c);
            })),
        const SizedBox(height: 18),
        const Text('لون النص', style: TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 10),
        _swatches(CardColors.textColors, _textColor, (c) => setState(() => _textColor = c)),
      ],
    );
  }

  Widget _layoutTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SegmentedButton<double>(
          segments: [for (final (label, r) in _ratios) ButtonSegment(value: r, label: Text(label))],
          selected: {_ratios.map((e) => e.$2).firstWhere((r) => (r - _ratio).abs() < 0.01, orElse: () => 4 / 5)},
          onSelectionChanged: (s) => setState(() => _ratio = s.first),
        ),
        SwitchListTile.adaptive(
          contentPadding: EdgeInsets.zero,
          title: const Text('تنسيق الصدر والعجز'),
          subtitle: const Text('محاذاة الشطرين كما في الدواوين'),
          value: _smart,
          onChanged: (v) => setState(() => _smart = v),
        ),
        _sliderRow('تباعد الأسطر', _spacing, 0.8, 3, (v) => setState(() => _spacing = v),
            label: _spacing.toStringAsFixed(1)),
        if (_poet?.isNotEmpty ?? false)
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            title: Text('إظهار اسم الشاعر ($_poet)'),
            value: _showPoet,
            onChanged: (v) => setState(() => _showPoet = v),
          ),
      ],
    );
  }

  Widget _sliderRow(String title, double value, double min, double max, ValueChanged<double> onChanged,
      {required String label}) {
    return Row(
      children: [
        SizedBox(width: 90, child: Text(title)),
        Expanded(child: Slider(value: value.clamp(min, max), min: min, max: max, onChanged: onChanged)),
        SizedBox(width: 32, child: Text(label, textAlign: TextAlign.center)),
      ],
    );
  }

  Widget _swatches(List<Color> colors, Color selected, ValueChanged<Color> onTap) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        for (final c in colors)
          Semantics(
            button: true,
            selected: c.toARGB32() == selected.toARGB32(),
            child: GestureDetector(
              onTap: () => onTap(c),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 120),
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: c,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: c.toARGB32() == selected.toARGB32() ? Theme.of(context).colorScheme.primary : Theme.of(context).dividerColor,
                    width: c.toARGB32() == selected.toARGB32() ? 3 : 1,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
