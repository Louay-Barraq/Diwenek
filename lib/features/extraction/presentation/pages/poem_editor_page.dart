import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../config/routes/app_router.dart';
import '../../../../config/theme/app_tokens.dart';
import '../../../../config/theme/theme_context.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../domain/entities/poem_entity.dart';
import '../providers/poem_editor_provider.dart';
import '../widgets/verse_editor_card.dart';

/// Review (after extraction) or write (manual) the verses before designing.
class PoemEditorPage extends ConsumerStatefulWidget {
  const PoemEditorPage({super.key, required this.poem});
  final PoemEntity poem;

  @override
  ConsumerState<PoemEditorPage> createState() => _PoemEditorPageState();
}

class _PoemEditorPageState extends ConsumerState<PoemEditorPage> {
  /// Stable keys so deleting a verse keeps the right text fields.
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
    final c = context.colors;
    final text = context.textStyles;
    final fromAi = widget.poem.source != PoemSource.manual;
    final flagged = state.flaggedCount;

    return Scaffold(
      appBar: AppBar(
        leading: const NavBackButton(),
        leadingWidth: NavBackButton.width,
        title: Text(fromAi ? 'مراجعة الأبيات' : 'كتابة الأبيات'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.screen, AppSpacing.sm, AppSpacing.screen, AppSpacing.xxl),
        children: [
          if (fromAi) ...[
            Text(
              state.verses.length == 1 ? 'وجدنا بيتاً واحداً' : 'وجدنا ${state.verses.length} أبيات',
              style: text.headlineSmall,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              flagged > 0
                  ? 'علّمنا ${flagged == 1 ? 'كلمة واحدة' : '$flagged كلمات'} لم نتأكد منها. راجعها ثم تابع.'
                  : 'راجع النص وصحّح أي خطأ قبل التصميم.',
              style: text.bodyMedium?.copyWith(color: c.textSecondary),
            ),
            const SizedBox(height: AppSpacing.lg),
          ],
          _MetaFields(title: _title, poet: _poet, onTitle: notifier.updateTitle, onPoet: notifier.updatePoet),
          const SizedBox(height: AppSpacing.section),
          for (var i = 0; i < state.verses.length && i < _ids.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: VerseEditorCard(
                key: ValueKey(_ids[i]),
                index: i,
                verse: state.verses[i],
                uncertainWords: state.uncertainWords,
                canDelete: state.verses.length > 1,
                onChanged: (s, a) => notifier.updateVerse(i, s, a),
                onDelete: () => _delete(i),
                onConfirmWord: notifier.confirmWord,
              ),
            ),
          OutlinedButton.icon(
            onPressed: _add,
            icon: const Icon(Icons.add_rounded),
            label: const Text('إضافة بيت'),
          ),
        ],
      ),
      bottomNavigationBar: BottomActionBar(
        child: FilledButton(onPressed: _continue, child: const Text('التالي: صمّم البطاقة')),
      ),
    );
  }
}

/// Title and poet as one grouped card with inline fields.
class _MetaFields extends StatelessWidget {
  const _MetaFields({required this.title, required this.poet, required this.onTitle, required this.onPoet});

  final TextEditingController title;
  final TextEditingController poet;
  final ValueChanged<String> onTitle;
  final ValueChanged<String> onPoet;

  @override
  Widget build(BuildContext context) {
    Widget field(String label, TextEditingController controller, ValueChanged<String> onChanged, String hint) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Row(
            children: [
              SizedBox(width: 64, child: Text(label, style: context.textStyles.bodyLarge)),
              Expanded(
                child: TextField(
                  controller: controller,
                  onChanged: onChanged,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    hintText: hint,
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                  ),
                ),
              ),
            ],
          ),
        );
    return GroupedSection(
      children: [
        field('الشاعر', poet, onPoet, 'غير معروف'),
        field('العنوان', title, onTitle, 'اختياري'),
      ],
    );
  }
}
