import 'package:flutter/material.dart';

import '../../../../config/theme/app_tokens.dart';
import '../../../../config/theme/theme_context.dart';
import '../../../../core/constants/app_fonts.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../domain/entities/poem_entity.dart';
import '../../domain/uncertain_words.dart';

/// One editable verse: sadr, the caesura, ajuz, and any AI flags to check.
class VerseEditorCard extends StatefulWidget {
  const VerseEditorCard({
    super.key,
    required this.index,
    required this.verse,
    required this.uncertainWords,
    required this.canDelete,
    required this.onChanged,
    required this.onDelete,
    required this.onConfirmWord,
  });

  final int index;
  final Verse verse;
  final Set<String> uncertainWords;
  final bool canDelete;
  final void Function(String sadr, String ajuz) onChanged;
  final VoidCallback onDelete;
  final ValueChanged<String> onConfirmWord;

  @override
  State<VerseEditorCard> createState() => _VerseEditorCardState();
}

class _VerseEditorCardState extends State<VerseEditorCard> {
  // The controllers own the text once created; the card is keyed per verse.
  late final _sadr = TextEditingController(text: widget.verse.sadr);
  late final _ajuz = TextEditingController(text: widget.verse.ajuz);

  @override
  void dispose() {
    _sadr.dispose();
    _ajuz.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final flags = flaggedWordsIn(widget.verse, widget.uncertainWords);
    final verseStyle = TextStyle(fontFamily: AppFonts.display, fontSize: 19, height: 1.6, color: c.textPrimary);

    InputDecoration decoration(String hint) => InputDecoration(
          hintText: hint,
          filled: false,
          isDense: true,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        );

    return Container(
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(AppRadii.card),
        border: Border.all(color: flags.isEmpty ? Colors.transparent : c.warning.withValues(alpha: 0.6)),
      ),
      padding: const EdgeInsetsDirectional.fromSTEB(AppSpacing.lg, AppSpacing.xs, AppSpacing.xs, AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'البيت ${widget.index + 1}',
                  style: context.textStyles.labelMedium?.copyWith(color: c.textSecondary),
                ),
              ),
              if (widget.canDelete)
                IconButton(
                  tooltip: 'حذف البيت ${widget.index + 1}',
                  icon: Icon(Icons.delete_outline_rounded, color: c.tertiary, size: 22),
                  onPressed: widget.onDelete,
                ),
            ],
          ),
          Padding(
            padding: const EdgeInsetsDirectional.only(end: AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _sadr,
                  style: verseStyle,
                  textAlign: TextAlign.center,
                  minLines: 1,
                  maxLines: 3,
                  decoration: decoration('الصدر'),
                  onChanged: (v) => widget.onChanged(v, _ajuz.text),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: AppSpacing.xs),
                  child: Center(child: VerseCaesura()),
                ),
                TextField(
                  controller: _ajuz,
                  style: verseStyle,
                  textAlign: TextAlign.center,
                  minLines: 1,
                  maxLines: 3,
                  decoration: decoration('العجز (اختياري)'),
                  onChanged: (v) => widget.onChanged(_sadr.text, v),
                ),
              ],
            ),
          ),
          if (flags.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text('تحقّق من:', style: context.textStyles.bodySmall?.copyWith(color: c.warning)),
                for (final word in flags)
                  InputChip(
                    label: Text(word, style: const TextStyle(fontFamily: AppFonts.display, fontSize: 15)),
                    avatar: Icon(Icons.help_outline_rounded, size: 18, color: c.warning),
                    deleteIcon: const Icon(Icons.check_rounded, size: 18),
                    deleteButtonTooltipMessage: 'الكلمة صحيحة',
                    onDeleted: () => widget.onConfirmWord(word),
                    backgroundColor: c.warning.withValues(alpha: 0.12),
                    side: BorderSide.none,
                    visualDensity: VisualDensity.compact,
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
