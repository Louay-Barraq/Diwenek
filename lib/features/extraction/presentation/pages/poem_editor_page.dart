import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../domain/entities/poem_entity.dart';
import '../providers/poem_editor_provider.dart';

class PoemEditorPage extends ConsumerStatefulWidget {
  final PoemEntity poem;

  const PoemEditorPage({super.key, required this.poem});

  @override
  ConsumerState<PoemEditorPage> createState() => _PoemEditorPageState();
}

class _PoemEditorPageState extends ConsumerState<PoemEditorPage> {
  @override
  void initState() {
    super.initState();
    // Initialize the editor with the extracted poem
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(poemEditorProvider.notifier).initializeWithPoem(widget.poem);
    });
  }

  @override
  Widget build(BuildContext context) {
    final editorState = ref.watch(poemEditorProvider);
    final notifier = ref.read(poemEditorProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('تحرير الأبيات'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Header info
            Container(
              padding: const EdgeInsets.all(16),
              color: Theme.of(context).cardTheme.color,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'راجع الأبيات المستخرجة وعدّلها حسب الحاجة',
                    style: GoogleFonts.cairo(
                      fontSize: 14,
                      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  
                  // Title field
                  TextField(
                    controller: TextEditingController(text: editorState.title ?? ''),
                    decoration: InputDecoration(
                      labelText: 'عنوان القصيدة (اختياري)',
                      labelStyle: GoogleFonts.cairo(),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      filled: true,
                      fillColor: Theme.of(context).scaffoldBackgroundColor,
                    ),
                    style: GoogleFonts.amiri(fontSize: 16),
                    onChanged: (value) => notifier.updateTitle(value),
                  ),
                  
                  const SizedBox(height: 12),
                  
                  // Poet field
                  TextField(
                    controller: TextEditingController(text: editorState.poet ?? ''),
                    decoration: InputDecoration(
                      labelText: 'اسم الشاعر (اختياري)',
                      labelStyle: GoogleFonts.cairo(),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      filled: true,
                      fillColor: Theme.of(context).scaffoldBackgroundColor,
                    ),
                    style: GoogleFonts.amiri(fontSize: 16),
                    onChanged: (value) => notifier.updatePoet(value),
                  ),
                ],
              ),
            ),

            // Verses list
            Expanded(
              child: editorState.verses.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.edit_note,
                            size: 64,
                            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.3),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'لا توجد أبيات',
                            style: GoogleFonts.cairo(
                              fontSize: 16,
                              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextButton.icon(
                            onPressed: () => notifier.addVerse(),
                            icon: const Icon(Icons.add),
                            label: const Text('إضافة بيت'),
                          ),
                        ],
                      ),
                    )
                  : ReorderableListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: editorState.verses.length,
                      onReorder: (oldIndex, newIndex) {
                        // Handle reordering if needed
                      },
                      itemBuilder: (context, index) {
                        final verse = editorState.verses[index];
                        return _VerseCard(
                          key: ValueKey(index),
                          index: index,
                          verse: verse,
                          onUpdate: (sadr, ajuz) => notifier.updateVerse(index, sadr, ajuz),
                          onDelete: () => notifier.deleteVerse(index),
                        );
                      },
                    ),
            ),

            // Bottom action bar
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).scaffoldBackgroundColor,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 10,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: SafeArea(
                top: false,
                child: Row(
                  children: [
                    // Add verse button
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => notifier.addVerse(),
                        icon: const Icon(Icons.add),
                        label: const Text('إضافة بيت'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Continue button
                    Expanded(
                      flex: 2,
                      child: ElevatedButton.icon(
                        onPressed: editorState.verses.isNotEmpty
                            ? () {
                                final editedPoem = PoemEntity(
                                  verses: editorState.verses,
                                  title: editorState.title,
                                  poet: editorState.poet,
                                );
                                context.pushNamed(
                                  'cardCustomization',
                                  extra: {'initialPoem': editedPoem},
                                );
                              }
                            : null,
                        icon: const Icon(Icons.arrow_forward),
                        label: const Text('المتابعة للتخصيص'),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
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
    );
  }
}

// Verse card widget
class _VerseCard extends StatefulWidget {
  final int index;
  final Verse verse;
  final Function(String sadr, String ajuz) onUpdate;
  final VoidCallback onDelete;

  const _VerseCard({
    super.key,
    required this.index,
    required this.verse,
    required this.onUpdate,
    required this.onDelete,
  });

  @override
  State<_VerseCard> createState() => _VerseCardState();
}

class _VerseCardState extends State<_VerseCard> {
  late TextEditingController _sadrController;
  late TextEditingController _ajuzController;

  @override
  void initState() {
    super.initState();
    _sadrController = TextEditingController(text: widget.verse.sadr);
    _ajuzController = TextEditingController(text: widget.verse.ajuz);
  }

  @override
  void dispose() {
    _sadrController.dispose();
    _ajuzController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with number and delete button
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'البيت ${widget.index + 1}',
                    style: GoogleFonts.cairo(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.delete_outline),
                  color: Colors.red.shade400,
                  onPressed: widget.onDelete,
                  tooltip: 'حذف البيت',
                ),
              ],
            ),
            const SizedBox(height: 12),
            
            // Sadr field
            TextField(
              controller: _sadrController,
              decoration: InputDecoration(
                labelText: 'الصدر',
                labelStyle: GoogleFonts.cairo(fontSize: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                filled: true,
                fillColor: Theme.of(context).scaffoldBackgroundColor,
              ),
              style: GoogleFonts.amiri(fontSize: 16),
              maxLines: 2,
              onChanged: (value) => widget.onUpdate(value, _ajuzController.text),
            ),
            
            const SizedBox(height: 12),
            
            // Ajuz field
            TextField(
              controller: _ajuzController,
              decoration: InputDecoration(
                labelText: 'العجز',
                labelStyle: GoogleFonts.cairo(fontSize: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                filled: true,
                fillColor: Theme.of(context).scaffoldBackgroundColor,
              ),
              style: GoogleFonts.amiri(fontSize: 16),
              maxLines: 2,
              onChanged: (value) => widget.onUpdate(_sadrController.text, value),
            ),
          ],
        ),
      ),
    );
  }
}
