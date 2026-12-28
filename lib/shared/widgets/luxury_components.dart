import 'package:flutter/material.dart';
import '../../core/theme/salah_colors.dart';

/// Subtle geometric 8-point Islamic star pattern painter for luxury cards & headers.
class IslamicPatternPainter extends CustomPainter {
  final Color color;
  final double step;

  IslamicPatternPainter({required this.color, this.step = 44});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;

    for (double y = 0; y < size.height + step; y += step) {
      for (double x = 0; x < size.width + step; x += step) {
        final cx = x;
        final cy = y;
        final r = step * 0.28;
        final path1 = Path()
          ..moveTo(cx, cy - r)
          ..lineTo(cx + r, cy)
          ..lineTo(cx, cy + r)
          ..lineTo(cx - r, cy)
          ..close();
        canvas.drawPath(path1, paint);
        final d = r * 0.72;
        canvas.drawRect(Rect.fromCenter(center: Offset(cx, cy), width: d * 2, height: d * 2), paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant IslamicPatternPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.step != step;
}

class SectionHeader extends StatelessWidget {
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  const SectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 18,
          decoration: BoxDecoration(
            color: SalahColors.champagneGold,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
        ),
        if (actionLabel != null && onAction != null)
          TextButton(
            onPressed: onAction,
            child: Text(
              actionLabel!,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).brightness == Brightness.dark
                    ? SalahColors.champagneGold
                    : SalahColors.royalEmerald,
              ),
            ),
          ),
      ],
    );
  }
}

class SourceBadge extends StatelessWidget {
  final String label;
  final bool warning;
  final bool onDark;

  const SourceBadge({
    super.key,
    required this.label,
    this.warning = false,
    this.onDark = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = onDark || Theme.of(context).brightness == Brightness.dark;
    final bg = warning
        ? SalahColors.warningAmber.withValues(alpha: isDark ? 0.24 : 0.14)
        : (onDark
            ? Colors.black.withValues(alpha: 0.42)
            : SalahColors.champagneGold.withValues(alpha: 0.16));
    final fg = warning
        ? (isDark ? const Color(0xFFFFD166) : SalahColors.warningAmber)
        : (isDark ? SalahColors.softGold : SalahColors.deepEmerald);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(99),
        border: Border.all(
          color: warning
              ? SalahColors.warningAmber.withValues(alpha: 0.55)
              : SalahColors.champagneGold.withValues(alpha: onDark ? 0.72 : 0.45),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            warning ? Icons.warning_amber_rounded : Icons.verified_outlined,
            size: 12,
            color: fg,
          ),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: fg),
            ),
          ),
        ],
      ),
    );
  }
}

class ArabicText extends StatelessWidget {
  final String text;
  final double size;
  final double height;
  final TextAlign textAlign;
  final Color? color;
  final bool bold;

  const ArabicText(
    this.text, {
    super.key,
    this.size = 24,
    this.height = 1.95,
    this.textAlign = TextAlign.right,
    this.color,
    this.bold = false,
  });

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Text(
        text,
        textAlign: textAlign,
        style: TextStyle(
          fontFamily: 'Amiri',
          fontSize: size,
          height: height,
          fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
          color: color ?? Theme.of(context).colorScheme.onSurface,
        ),
      ),
    );
  }
}
