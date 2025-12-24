import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../widgets/poem_card_preview.dart';

class CardCustomizationPage extends StatefulWidget {
  const CardCustomizationPage({super.key});

  @override
  State<CardCustomizationPage> createState() => _CardCustomizationPageState();
}

class _CardCustomizationPageState extends State<CardCustomizationPage>
    with SingleTickerProviderStateMixin {
  // State
  String _selectedFont = 'أميري';
  double _fontSize = 22.0;
  Color _backgroundColor = Colors.white;
  Color _textColor = const Color(0xFF1A1A1A);
  Color _watermarkColor = Colors.grey;
  double _aspectRatio = 4 / 5;
  bool _enableSmartLayout = true;
  bool _isBold = false; // Bold toggle

  // Panel height (as fraction of screen height)
  double _panelHeightFraction = 0.45; // 45% of screen
  final double _minPanelFraction = 0.30; // ~30% min
  final double _maxPanelFraction = 0.65; // ~65% max

  // Sample poem with double spaces for Shatr splitting
  final String _poemText =
      'ألا ليت الشباب يعود يوماً   فأخبره بما فعل المشيب\nوليت اللذة كانت تدوم  ولكن كل ما فيها كذوب';

  late TabController _tabController;
  final List<String> _fonts = ['أميري', 'شهرزاد', 'نسخ', 'كايرو'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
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
                            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.3),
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
                  unselectedLabelColor:
                      Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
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
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {},
                            icon: Icon(Icons.share,
                                color: Theme.of(context).colorScheme.onSurface),
                            label: Text('مشاركة',
                                style: TextStyle(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurface)),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 12),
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
                          child: ElevatedButton.icon(
                            onPressed: () => context.goNamed('myCards'),
                            icon: const Icon(Icons.download),
                            label: const Text('حفظ للمعرض'),
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 12),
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
            Text('${_fontSize.round()}', style: TextStyle(color: Colors.grey.shade600)),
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

        // Smart Layout Toggle
        SwitchListTile(
          title: Text('تنسيق شعري ذكي',
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.onSurface)),
          subtitle: Text('ترتيب الصدر والعجز تلقائياً',
              style: TextStyle(
                  color:
                      Theme.of(context).colorScheme.onSurface.withOpacity(0.6))),
          value: _enableSmartLayout,
          onChanged: (val) => setState(() => _enableSmartLayout = val),
          activeColor: Theme.of(context).colorScheme.primary,
          contentPadding: EdgeInsets.zero,
        ),
      ],
    );
  }
}
