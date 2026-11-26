import 'package:flutter/material.dart';
import '../../tokens/colors.dart';
import '../../tokens/typography.dart';

/// 2-position or 3-position Blueprint wireframe toggle switch.
class FtToggleSwitch<T> extends StatelessWidget {
  const FtToggleSwitch({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
    this.label,
    this.labelBuilder,
    this.accentColor = FtColors.chassisBorder,
  });

  final List<T> options;
  final T selected;
  final ValueChanged<T> onChanged;
  final String? label;
  final String Function(T option)? labelBuilder;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (label != null) ...[
          Text(label!, style: FtTypography.scaleLabelMuted),
          const SizedBox(height: 2),
        ],
        Container(
          padding: const EdgeInsets.all(1.0),
          decoration: BoxDecoration(
            color: FtColors.creamPanel,
            borderRadius: BorderRadius.circular(1),
            border: Border.all(color: FtColors.chassisBorder, width: 1.0),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: options.map((option) {
              final isSelected = option == selected;
              final text = labelBuilder != null
                  ? labelBuilder!(option)
                  : option.toString().split('.').last.toUpperCase();

              return GestureDetector(
                onTap: () => onChanged(option),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 100),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected ? FtColors.chassisBorder : Colors.transparent,
                    borderRadius: BorderRadius.circular(1),
                  ),
                  child: Text(
                    text,
                    maxLines: 1,
                    style: TextStyle(
                      fontFamily: 'Courier',
                      fontSize: 8,
                      fontWeight: isSelected ? FontWeight.w900 : FontWeight.w700,
                      color: isSelected ? Colors.white : FtColors.textSecondary,
                      letterSpacing: 0.3,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}
