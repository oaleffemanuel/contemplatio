import 'package:flutter/material.dart';

import '../app/theme.dart';
import '../l10n/strings.dart';

/// A quiet line above a text shown in Portuguese because it has no
/// translation (third-party texts without an official version).
class LanguageNotice extends StatelessWidget {
  const LanguageNotice({super.key, required this.contentLanguage, this.color});

  final String contentLanguage;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    if (contentLanguage == s.code) return const SizedBox.shrink();
    final c = color ?? LumenColors.muted;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          Icon(Icons.translate_rounded, size: 15, color: c),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              s.portugueseOnly,
              style: LumenType.caption.copyWith(fontSize: 13, color: c),
            ),
          ),
        ],
      ),
    );
  }
}
