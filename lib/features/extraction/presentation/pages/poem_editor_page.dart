import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../config/routes/app_router.dart';
import '../../../../core/constants/app_fonts.dart';
import '../../../../shared/widgets/common.dart';
import '../../domain/entities/poem_entity.dart';
import '../providers/poem_editor_provider.dart';

/// Review and fix extracted verses before designing the card.
class PoemEditorPage extends ConsumerStatefulWidget {
  const PoemEditorPage({super.key, required this.poem});
  final PoemEntity poem;

  @override
  ConsumerState<PoemEditorPage> createState() => _PoemEditorPageState();
}

class _PoemEditorPageState extends ConsumerState<PoemEditorPage> {
  final _ids = <int>[];
  var _nextId = 0;
  late final TextEditingController _title = TextEditingController(text: widget.poem.title);
  late final TextEditingController _poet = TextEditingController(text: widget.poem.poet);

  @override
  void initState() {
    super.initState();
    final count = widget.poem.verses.isEmpty ? 1 : widget.poem.verses.length;
    _ids.addAll(List.generate(count, (_) => _nextId++));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(poemEditorProvider.notifier).initializeWithPoem(widget.poem);
    });
  }

  @override
  void dispose() {
    _title.dispose();
    _poet.dispose();
    super.dispose();
  }

  void _add() {
    setState(() => _ids.add(_nextId++));
    ref.read(poemEditorProvider.notifier).addVerse();
  }

  void _delete(int index) {
    setState(() => _ids.removeAt(index));
    ref.read(poemEditorProvider.notifier).deleteVerse(index);
  }

  void _continue() {
    final poem = ref.read(poemEditorProvider).toPoem();
    if (poem.verses.isEmpty) {
      showAppSnack(context, 'أضف بيتاً واحداً على الأقل.', error: true);
      return;
    }
    context.push(Routes.design, extra: DesignArgs(poem: poem));
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(poemEditorProvider);
    final notifier = ref.read(poemEditorProvider.notifier);
    final theme = Theme.of(context);
    final fromAi = widget.poem.source != PoemSource.manual;

    return Scaffold(
      appBar: AppBar(title: Text(fromAi ? 'مراجعة الأبيات' : 'كتابة الأبيات')),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                children: [
                  if (fromAi)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text(
                        'راجع ما استخرجه الذكاء الاصطناعي وصحّح أي خطأ قبل التصميم.',
                        style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _title,
                          decoration: const InputDecoration(labelText: 'عنوان القصيدة (اختياري)'),
                          onChanged: notifier.updateTitle,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: _poet,
                          decoration: const InputDecoration(labelText: 'الشاعر (اختياري)'),
                          onChanged: notifier.updatePoet,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  for (var i = 0; i < state.verses.length && i < _ids.length; i++)
                    _VerseCard(
                      key: ValueKey(_ids[i]),
                      index: i,
                      verse: state.verses[i],
                      canDelete: state.verses.length > 1,
                      onUpdate: (s, a) => notifier.updateVerse(i, s, a),
                      onDelete: () => _delete(i),
                    ),
                  OutlinedButton.icon(
                    onPressed: _add,
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('إضافة بيت'),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: FilledButton.icon(
                onPressed: _continue,
                icon: const Icon(Icons.palette_outlined),
                label: const Text('المتابعة إلى التصميم'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VerseCard extends StatefulWidget {
  const _VerseCard({
    super.key,
    required this.index,
    required this.verse,
    required this.canDelete,
    required this.onUpdate,
    required this.onDelete,
  });

  final int index;
  final Verse verse;
  final bool canDelete;
  final void Function(String sadr, String ajuz) onUpdate;
  final VoidCallback onDelete;

  @override
  State<_VerseCard> createState() => _VerseCardState();
}

class _VerseCardState extends State<_VerseCard> {
  late final _sadr = TextEditingController(text: widget.verse.sadr);
  late final _ajuz = TextEditingController(text: widget.verse.ajuz);

  @override
  void didUpdateWidget(covariant _VerseCard old) {
    super.didUpdateWidget(old);
    // Sync when the provider is (re)initialized with extracted text.
    if (widget.verse.sadr != _sadr.text && old.verse.sadr.isEmpty) _sadr.text = widget.verse.sadr;
    if (widget.verse.ajuz != _ajuz.text && old.verse.ajuz.isEmpty) _ajuz.text = widget.verse.ajuz;
  }

  @override
  void dispose() {
    _sadr.dispose();
    _ajuz.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const verseStyle = TextStyle(fontFamily: AppFonts.display, fontSize: 18, height: 1.6);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 8, 16),
        child: Column(
          children: [
            Row(
              children: [
                Text('البيت ${widget.index + 1}',
                    style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.tertiary)),
                const Spacer(),
                if (widget.canDelete)
                  IconButton(
                    tooltip: 'حذف البيت',
                    icon: Icon(Icons.delete_outline_rounded, color: theme.colorScheme.error),
                    onPressed: widget.onDelete,
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(left: 8),
              child: Column(
                children: [
                  TextField(
                    controller: _sadr,
                    style: verseStyle,
                    minLines: 1,
                    maxLines: 3,
                    decoration: const InputDecoration(labelText: 'الصدر'),
                    onChanged: (v) => widget.onUpdate(v, _ajuz.text),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _ajuz,
                    style: verseStyle,
                    minLines: 1,
                    maxLines: 3,
                    decoration: const InputDecoration(labelText: 'العجز'),
                    onChanged: (v) => widget.onUpdate(_sadr.text, v),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
