import 'package:flutter/material.dart';

class FspCopyrightFooter extends StatelessWidget {
  static const copyrightText = '© 2026–2027 Franco Sergio Pereyra · FSP.org';

  final TextStyle? style;

  const FspCopyrightFooter({super.key, this.style});

  @override
  Widget build(BuildContext context) {
    final defaultStyle = Theme.of(context).textTheme.bodySmall
        ?.copyWith(color: const Color(0xFF64748B));

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Text(
        copyrightText,
        textAlign: TextAlign.center,
        style:
            style ??
            defaultStyle ??
            const TextStyle(color: Color(0xFF64748B), fontSize: 12),
      ),
    );
  }
}
