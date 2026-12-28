import 'package:flutter/material.dart';

/// Flag emoji + label row for dropdowns and prefixes.
class ErpCountryFlagLabel extends StatelessWidget {
  const ErpCountryFlagLabel({
    super.key,
    required this.flagEmoji,
    required this.label,
    this.flagSize = 20,
    this.spacing = 8,
  });

  final String flagEmoji;
  final String label;
  final double flagSize;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(flagEmoji, style: TextStyle(fontSize: flagSize, height: 1.1)),
        SizedBox(width: spacing),
        Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
      ],
    );
  }
}
