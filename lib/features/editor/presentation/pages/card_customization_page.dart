import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:screenshot/screenshot.dart';
import 'package:gal/gal.dart';
import 'package:uuid/uuid.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:diwenek/features/editor/presentation/widgets/poem_card_preview.dart';
import 'package:diwenek/features/extraction/domain/entities/poem_entity.dart';
import 'package:diwenek/features/auth/presentation/providers/auth_provider.dart';
import 'package:diwenek/features/library/domain/entities/poem_card_entity.dart';
import 'package:diwenek/features/library/presentation/providers/card_provider.dart';

class CardCustomizationPage extends ConsumerStatefulWidget {
  final PoemEntity? initialPoem;
  final String? initialPoemText;
  final PoemCardEntity? existingCard;

  const CardCustomizationPage({
    super.key,
    this.initialPoem,
    this.initialPoemText,
    this.existingCard,
  });

  @override
  ConsumerState<CardCustomizationPage> createState() =>
      _CardCustomizationPageState();
}

class _CardCustomizationPageState extends ConsumerState<CardCustomizationPage>
    with SingleTickerProviderStateMixin {
  // State
  String _selectedFont = 'أميري';
  double _fontSize = 22.0;
  Color _backgroundColor = Colors.white;
  Color _textColor = const Color(0xFF1A1A1A);
  Color _watermarkColor = Colors.grey;
  double _aspectRatio = 4 / 5;
  bool _enableSmartLayout = true;
  bool _isBold = false;
  double _lineSpacing = 1.6;
  bool _showPoet = false;
  String? _poetName;

  // Panel height (as fraction of screen height)
  double _panelHeightFraction = 0.45; // 45% of screen
  final double _minPanelFraction = 0.30; // ~30% min
  final double _maxPanelFraction = 0.65; // ~65% max

  // Sample poem with double spaces for Shatr splitting
  late String _poemText;
  final ScreenshotController _screenshotController = ScreenshotController();
  bool _isSaving = false;
  bool _hasSaved = false;

  late TabController _tabController;
  final List<String> _fonts = ['أميري', 'شهرزاد', 'نسخ', 'كايرو'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);

    if (widget.existingCard != null) {
      final card = widget.existingCard!;
      _selectedFont = card.fontName;
      _fontSize = card.fontSize;
      _backgroundColor = Color(card.backgroundColorValue);
      _textColor = Color(card.textColorValue);
      _aspectRatio = card.aspectRatio;
      _enableSmartLayout = card.enableSmartLayout;
      _isBold = card.isBold;
      _lineSpacing = card.lineSpacing;
      _poemText = card.poemText;
      _showPoet = card.showPoet;
      _poetName = card.poetName;
    } else if (widget.initialPoem != null) {
      _poemText = widget.initialPoem!.verses
          .map((v) => '${v.sadr}   ${v.ajuz}')
          .join('\n');
      _poetName = widget.initialPoem!.poet;
    } else {
      _poemText = widget.initialPoemText ??
          'ألا ليت الشباب يعود يوماً   فأخبره بما فعل المشيب\nوليت اللذة كانت تدوم  ولكن كل ما فيها كذوب';
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      appBar: AppBar(
        title: const Text('تخصيص البطاقة'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: Column(
        children: [
          // 1. Preview Area (Static like an image - uses FittedBox)
          Expanded(
            child: Container(
              color: Theme.of(context).brightness == Brightness.dark
                  ? const Color(0xFF1A1A1A)
                  : const Color(0xFFF0F0F5),
              padding: const EdgeInsets.all(16),
              child: Center(
                child: FittedBox(
                  fit: BoxFit.contain,
                  child: Screenshot(
                    controller: _screenshotController,
                    child: SizedBox(
                      width: 400, // Fixed internal size
                      height: 400 / _aspectRatio,
                      child: PoemCardPreview(
                        poemText: _poemText,
                        fontName: _selectedFont,
                        fontSize: _fontSize,
                        isBold: _isBold,
                        backgroundColor: _backgroundColor,
                        aspectRatio: _aspectRatio,
                        textColor: _textColor,
                        watermarkColor: _watermarkColor,
                        enableSmartLayout: _enableSmartLayout,
                        lineSpacing: _lineSpacing,
                        poetName: _poetName,
                        showPoet: _showPoet,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),

          // 2. Bottom Panel (Draggable from handle only)
          AnimatedContainer(
            duration: const Duration(milliseconds: 100),
            height: MediaQuery.of(context).size.height * _panelHeightFraction,
            decoration: BoxDecoration(
              color: Theme.of(context).scaffoldBackgroundColor,
              // borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.15),
                  blurRadius: 10,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(24)),
              child: Column(
                children: [
                  // Drag Handle (ONLY this is draggable)
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onVerticalDragUpdate: (details) {
                      setState(() {
                        final screenHeight = MediaQuery.of(context).size.height;
                        _panelHeightFraction -= details.delta.dy / screenHeight;
                        _panelHeightFraction = _panelHeightFraction.clamp(
                          _minPanelFraction,
                          _maxPanelFraction,
                        );
                      });
                    },
                    child: Container(
                      width: double.infinity,
                      color: Theme.of(context).scaffoldBackgroundColor,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Center(
                        child: Container(
                          width: 40,
                          height: 5,
                          decoration: BoxDecoration(
                            color: Theme.of(context)
                                .colorScheme
                                .onSurface
                                .withOpacity(0.3),
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                      ),
                    ),
                  ),

                  // Tab Bar
                  TabBar(
                    controller: _tabController,
                    labelColor: Theme.of(context).colorScheme.primary,
                    unselectedLabelColor: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withOpacity(0.5),
                    indicatorColor: Theme.of(context).colorScheme.primary,
                    indicatorWeight: 3,
                    labelStyle: GoogleFonts.cairo(fontWeight: FontWeight.bold),
                    tabs: const [
                      Tab(text: 'الخط', icon: Icon(Icons.text_fields)),
                      Tab(text: 'الألوان', icon: Icon(Icons.palette_outlined)),
                      Tab(text: 'التنسيق', icon: Icon(Icons.format_shapes)),
                    ],
                  ),

                  // Tab Content (Scrollable)
                  Expanded(
                    child: TabBarView(
                      controller: _tabController,
                      children: [
                        _buildFontTab(),
                        _buildColorTab(),
                        _buildFormatTab(),
                      ],
                    ),
                  ),

                  // Footer Buttons (with SafeArea)
                  SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      child: Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _shareCard,
                              icon: Icon(Icons.share,
                                  color:
                                      Theme.of(context).colorScheme.onSurface),
                              label: Text('مشاركة',
                                  style: TextStyle(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurface)),
                              style: OutlinedButton.styleFrom(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 12),
                                side: BorderSide(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurface
                                        .withOpacity(0.3)),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            flex: 2,
                            child: _hasSaved
                                ? ElevatedButton.icon(
                                    onPressed: () => context.goNamed('home'),
                                    icon: const Icon(Icons.home_rounded),
                                    label:
                                        const Text('تم الحفظ، العودة للرئيسية'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor:
                                          Theme.of(context).primaryColor,
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 14),
                                      elevation: 2,
                                      shadowColor: Theme.of(context)
                                          .primaryColor
                                          .withOpacity(0.5),
                                    ),
                                  )
                                : ElevatedButton.icon(
                                    onPressed:
                                        _isSaving ? null : _saveCardAsImage,
                                    icon: _isSaving
                                        ? const SizedBox(
                                            width: 16,
                                            height: 16,
                                            child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                                color: Colors.white),
                                          )
                                        : const Icon(Icons.download_rounded),
                                    label: Text(_isSaving
                                        ? 'جاري الحفظ...'
                                        : 'حفظ ونشر'),
                                    style: ElevatedButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 14),
                                    ),
                                  ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Save card as PNG to gallery AND to Cloud
  Future<void> _saveCardAsImage() async {
    final user = ref.read(authStateProvider).valueOrNull;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يرجى تسجيل الدخول لحفظ البطاقة')),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      // 1. Capture and Save to Gallery
      final imageBytes = await _screenshotController.capture();
      if (imageBytes != null) {
        await Gal.putImageBytes(imageBytes);
      }

      // 2. Save to Firebase
      await _saveToCloud(user.uid);

      if (mounted) {
        setState(() => _hasSaved = true);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('تم الحفظ في المعرض والمجموعات بنجاح ✓'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطأ في الحفظ: ${e.toString()}'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  // Share card via system dialog
  Future<void> _shareCard() async {
    try {
      // 1. Capture image
      final imageBytes = await _screenshotController.capture();
      if (imageBytes == null) return;

      // 2. Save to temp file
      final tempDir = await getTemporaryDirectory();
      final tempFile = File(
          '${tempDir.path}/diwenek_card_${DateTime.now().millisecondsSinceEpoch}.png');
      await tempFile.writeAsBytes(imageBytes);

      // 3. Share
      await Share.shareXFiles(
        [XFile(tempFile.path)],
        text: 'تم تصميم هذه البطاقة باستخدام تطبيق #ديوانك ✨',
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ في المشاركة: $e')),
        );
      }
    }
  }

  Future<void> _saveToCloud(String uid) async {
    final isEditing = widget.existingCard != null;
    final cardId = isEditing ? widget.existingCard!.id : const Uuid().v4();

    final card = PoemCardEntity(
      id: cardId,
      uid: uid,
      poemText: _poemText,
      verses: isEditing
          ? widget.existingCard!.verses
          : (widget.initialPoem?.verses ?? []),
      fontName: _selectedFont,
      fontSize: _fontSize,
      backgroundColorValue: _backgroundColor.value,
      textColorValue: _textColor.value,
      aspectRatio: _aspectRatio,
      enableSmartLayout: _enableSmartLayout,
      isBold: _isBold,
      lineSpacing: _lineSpacing,
      createdAt: isEditing ? widget.existingCard!.createdAt : DateTime.now(),
      poetName: _poetName,
      showPoet: _showPoet,
    );

    await ref.read(poemCardRepositoryProvider).saveCard(card);
  }

  // =========== FONT TAB ===========
  Widget _buildFontTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Font Chips
        Text('نوع الخط',
            style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.onSurface)),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _fonts.map((font) {
            final isSelected = _selectedFont == font;
            return ChoiceChip(
              label: Text(font),
              selected: isSelected,
              onSelected: (sel) {
                if (sel) setState(() => _selectedFont = font);
              },
              selectedColor: Theme.of(context).colorScheme.primary,
              labelStyle: TextStyle(
                color: isSelected
                    ? Colors.white
                    : Theme.of(context).colorScheme.onSurface,
              ),
            );
          }).toList(),
        ),

        const SizedBox(height: 24),

        // Font Size Slider
        Row(
          children: [
            Text('الحجم',
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.onSurface)),
            const SizedBox(width: 8),
            Text('${_fontSize.round()}',
                style: TextStyle(color: Colors.grey.shade600)),
          ],
        ),
        Slider(
          value: _fontSize,
          min: 8,
          max: 36,
          onChanged: (val) => setState(() => _fontSize = val),
        ),

        const SizedBox(height: 16),

        // Bold Toggle
        SwitchListTile(
          title: Text('خط عريض (Bold)',
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.onSurface)),
          value: _isBold,
          onChanged: (val) => setState(() => _isBold = val),
          activeColor: Theme.of(context).colorScheme.primary,
          contentPadding: EdgeInsets.zero,
        ),

        // Poet Name Toggle (Conditional)
        if (_poetName != null && _poetName!.isNotEmpty)
          SwitchListTile(
            title: Text('إظهار اسم الشاعر',
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.onSurface)),
            subtitle: Text(_poetName!),
            value: _showPoet,
            onChanged: (val) => setState(() => _showPoet = val),
            activeColor: Theme.of(context).colorScheme.primary,
            contentPadding: EdgeInsets.zero,
          ),
      ],
    );
  }

  // =========== COLOR TAB ===========
  Widget _buildColorTab() {
    final bgColors = [
      const Color(0xFFFFFFFF), // White
      const Color(0xFFF5F5F7), // Light Grey
      const Color(0xFFFEFBEA), // Cream
      const Color(0xFFE3F2FD), // Light Blue
      const Color(0xFFE8F5E9), // Light Green
      const Color(0xFFFCE4EC), // Light Pink
      const Color(0xFFFFF3E0), // Light Orange
      const Color(0xFFEDE7F6), // Light Purple
      const Color(0xFFE0F7FA), // Light Cyan
      const Color(0xFF263238), // Dark Blue Grey
      const Color(0xFF212121), // Dark
      const Color(0xFF1A237E), // Indigo
      const Color(0xFF004D40), // Teal Dark
      const Color(0xFF3E2723), // Brown Dark
      const Color(0xFF311B92), // Deep Purple
    ];

    final textColors = [
      const Color(0xFF1A1A1A), // Black
      const Color(0xFF424242), // Dark Grey
      const Color(0xFF5D4037), // Brown
      const Color(0xFF0D47A1), // Blue
      const Color(0xFF1B5E20), // Green
      const Color(0xFFC62828), // Red
      const Color(0xFF6A1B9A), // Purple
      const Color(0xFFE65100), // Orange
      const Color(0xFF00695C), // Teal
      const Color(0xFF000000), // Black
      const Color(0xFFFFFFFF), // White
      const Color(0xFFFFD700), // Gold
      const Color(0xFFC0C0C0), // Silver
    ];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Background Color
        Text('لون الخلفية',
            style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.onSurface)),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: bgColors.map((color) {
            final isSelected = _backgroundColor == color;
            return GestureDetector(
              onTap: () => setState(() => _backgroundColor = color),
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isSelected
                        ? Theme.of(context).colorScheme.primary
                        : Colors.grey.shade300,
                    width: isSelected ? 3 : 1,
                  ),
                ),
                child: isSelected
                    ? Icon(Icons.check,
                        size: 18,
                        color: color.computeLuminance() > 0.5
                            ? Colors.black
                            : Colors.white)
                    : null,
              ),
            );
          }).toList(),
        ),

        const SizedBox(height: 24),

        // Text Color
        Text('لون النص',
            style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.onSurface)),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: textColors.map((color) {
            final isSelected = _textColor == color;
            return GestureDetector(
              onTap: () {
                setState(() {
                  _textColor = color;
                  _watermarkColor = color.withOpacity(0.4);
                });
              },
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isSelected
                        ? Theme.of(context).colorScheme.primary
                        : Colors.grey.shade300,
                    width: isSelected ? 3 : 1,
                  ),
                ),
                child: isSelected
                    ? Icon(Icons.check,
                        size: 18,
                        color: color.computeLuminance() > 0.5
                            ? Colors.black
                            : Colors.white)
                    : null,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  // =========== FORMAT TAB ===========
  Widget _buildFormatTab() {
    final ratios = {
      '1:1': 1.0,
      '4:5': 4 / 5,
      '3:4': 3 / 4,
      '9:16': 9 / 16,
    };

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Aspect Ratio
        Text('أبعاد البطاقة',
            style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.onSurface)),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: ratios.entries.map((e) {
            final isSelected = _aspectRatio == e.value;
            return ChoiceChip(
              label: Text(e.key, textDirection: TextDirection.ltr),
              selected: isSelected,
              onSelected: (sel) {
                if (sel) setState(() => _aspectRatio = e.value);
              },
              selectedColor: Theme.of(context).colorScheme.primary,
              labelStyle: TextStyle(
                color: isSelected
                    ? Colors.white
                    : Theme.of(context).colorScheme.onSurface,
                fontWeight: FontWeight.bold,
              ),
            );
          }).toList(),
        ),

        const SizedBox(height: 24),

        // Verse Spacing Slider
        Row(
          children: [
            Text('المسافة بين الأبيات',
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.onSurface)),
            const SizedBox(width: 8),
            Text('${_lineSpacing.toStringAsFixed(1)}',
                style: TextStyle(color: Colors.grey.shade600)),
          ],
        ),
        Slider(
          value: _lineSpacing,
          min: 1.0,
          max: 3.0,
          divisions: 20,
          onChanged: (val) => setState(() => _lineSpacing = val),
        ),

        const SizedBox(height: 16),

        // Smart Layout Toggle
        SwitchListTile(
          title: Text('تنسيق شعري ذكي',
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.onSurface)),
          subtitle: Text('ترتيب الصدر والعجز تلقائياً',
              style: TextStyle(
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withOpacity(0.6))),
          value: _enableSmartLayout,
          onChanged: (val) => setState(() => _enableSmartLayout = val),
          activeColor: Theme.of(context).colorScheme.primary,
          contentPadding: EdgeInsets.zero,
        ),
      ],
    );
  }
}
