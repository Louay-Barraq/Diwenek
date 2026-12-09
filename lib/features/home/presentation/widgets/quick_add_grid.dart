import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../config/theme/app_tokens.dart';
import '../../../../config/theme/theme_context.dart';
import '../../../extraction/presentation/add_source.dart';

/// One-tap shortcuts to the most common sources.
class QuickAddGrid extends StatelessWidget {
  const QuickAddGrid({super.key});

  static const _sources = [AddSource.image, AddSource.video, AddSource.link, AddSource.manual];

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      children: [
        for (var i = 0; i < _sources.length; i++) ...[
          if (i > 0) const SizedBox(width: 10),
          Expanded(
            child: Material(
              color: c.surface,
              borderRadius: BorderRadius.circular(AppRadii.card),
              child: InkWell(
                borderRadius: BorderRadius.circular(AppRadii.card),
                onTap: () => _sources[i].open(GoRouter.of(context)),
                child: SizedBox(
                  height: 84,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(_sources[i].icon, color: c.onAccentSoft, size: 26),
                      const SizedBox(height: 6),
                      Text(
                        _sources[i].shortTitle,
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: c.onAccentSoft),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
