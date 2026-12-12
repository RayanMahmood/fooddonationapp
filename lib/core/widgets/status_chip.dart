import 'package:flutter/material.dart';
import '../tokens/app_tokens.dart';

class StatusChip extends StatelessWidget {
  final String label;
  final bool isUrgent;
  final bool isSelected;
  final VoidCallback? onTap;

  const StatusChip({
    super.key,
    required this.label,
    this.isUrgent = false,
    this.isSelected = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Color bg = isUrgent ? AppTokens.urgentChipBg : AppTokens.chipBg;
    Color fg = isUrgent ? AppTokens.urgentChipText : AppTokens.chipText;

    if (isSelected) {
      bg = AppTokens.primary;
      fg = Colors.white;
    }

    final chipWidget = Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppTokens.chipRadius),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: fg,
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
      ),
    );

    if (onTap != null) {
      return GestureDetector(
        onTap: onTap,
        child: chipWidget,
      );
    }

    return chipWidget;
  }
}
