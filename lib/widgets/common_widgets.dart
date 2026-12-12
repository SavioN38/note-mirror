import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/models.dart';

class PillButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isPrimary;
  final bool disabled;
  final IconData? leadingIcon;
  final IconData? trailingIcon;
  final double? width;

  const PillButton({
    super.key,
    required this.label,
    this.onPressed,
    this.isPrimary = true,
    this.disabled = false,
    this.leadingIcon,
    this.trailingIcon,
    this.width,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.labelLarge!.copyWith(
      color: isPrimary ? AppColors.inkText : AppColors.cream2,
    );

    return ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: 44,
        minWidth: width ?? 44,
      ),
      child: isPrimary
          ? ElevatedButton(
              onPressed: disabled ? null : onPressed,
              style: ElevatedButton.styleFrom(
                backgroundColor: disabled
                    ? AppColors.cream.withValues(alpha: 0.4)
                    : AppColors.cream,
                foregroundColor: disabled
                    ? AppColors.inkText.withValues(alpha: 0.4)
                    : AppColors.inkText,
                disabledBackgroundColor: AppColors.cream.withValues(alpha: 0.4),
                disabledForegroundColor:
                    AppColors.inkText.withValues(alpha: 0.4),
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppTheme.radiusPill),
                ),
                elevation: 0,
                minimumSize: Size(width ?? double.infinity, 44),
              ),
              child: _buildContent(style),
            )
          : OutlinedButton(
              onPressed: disabled ? null : onPressed,
              style: OutlinedButton.styleFrom(
                foregroundColor: disabled
                    ? AppColors.cream2.withValues(alpha: 0.4)
                    : AppColors.cream2,
                disabledForegroundColor:
                    AppColors.cream2.withValues(alpha: 0.4),
                side: BorderSide(
                  color: disabled
                      ? AppColors.line.withValues(alpha: 0.4)
                      : AppColors.line,
                  width: 1,
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppTheme.radiusPill),
                ),
                backgroundColor: Colors.transparent,
                minimumSize: Size(width ?? double.infinity, 44),
              ),
              child: _buildContent(style),
            ),
    );
  }

  Widget _buildContent(TextStyle style) {
    if (leadingIcon != null && trailingIcon != null) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(leadingIcon, size: 16),
          const SizedBox(width: 6),
          Text(label, style: style),
          const SizedBox(width: 6),
          Icon(trailingIcon, size: 16),
        ],
      );
    } else if (leadingIcon != null) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(leadingIcon, size: 16),
          const SizedBox(width: 6),
          Text(label, style: style),
        ],
      );
    } else if (trailingIcon != null) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: style),
          const SizedBox(width: 6),
          Icon(trailingIcon, size: 16),
        ],
      );
    }
    return Text(label, style: style);
  }
}

class ChipButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onPressed;

  const ChipButton({
    super.key,
    required this.label,
    required this.selected,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 32),
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: selected ? AppColors.inkText : AppColors.cream2,
          backgroundColor: selected ? AppColors.cream : Colors.transparent,
          side: BorderSide(
            color: selected ? AppColors.cream : AppColors.line,
            width: 1,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTheme.radiusPill),
          ),
          minimumSize: const Size(0, 32),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        child: Text(
          label,
          style: theme.textTheme.labelMedium!.copyWith(
            color: selected ? AppColors.inkText : AppColors.cream2,
          ),
        ),
      ),
    );
  }
}

class PaperCard extends StatelessWidget {
  final Notebook notebook;
  final int variant;
  final VoidCallback onTap;
  final ImageProvider? paperTexture;

  const PaperCard({
    super.key,
    required this.notebook,
    required this.variant,
    required this.onTap,
    this.paperTexture,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final alignment = variant == 1
        ? const Alignment(0.6, -0.8)
        : variant == 2
            ? const Alignment(-0.7, 0.8)
            : Alignment.center;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppTheme.radiusCard),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppTheme.radiusCard),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.18),
                offset: const Offset(0, 8),
                blurRadius: 18,
              ),
            ],
          ),
          child: Stack(
            children: [
              // Paper texture background
              Positioned.fill(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppTheme.radiusCard),
                  child: paperTexture != null
                      ? Image(
                          image: paperTexture!,
                          fit: BoxFit.cover,
                          alignment: alignment,
                        )
                      : Container(color: AppColors.paper),
                ),
              ),
              // Inner border
              Positioned.fill(
                child: IgnorePointer(
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppTheme.radiusCard),
                      border: Border.all(
                        color: const Color(0xFF5A3C1E).withValues(alpha: 0.16),
                        width: 1,
                      ),
                    ),
                  ),
                ),
              ),
              // Content
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    notebook.title,
                    style: theme.textTheme.displaySmall!.copyWith(
                      color: AppColors.inkText,
                    ),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _formatDate(notebook.updatedAt),
                    style: theme.textTheme.bodySmall!.copyWith(
                      color: AppColors.inkSoft,
                    ),
                  ),
                  if (notebook.pages.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      '${notebook.pages.length} ${notebook.pages.length == 1 ? 'page' : 'pages'}',
                      style: theme.textTheme.bodySmall!.copyWith(
                        color: AppColors.inkSoft,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(int timestamp) {
    final date = DateTime.fromMillisecondsSinceEpoch(timestamp);
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }
}

class Flourish extends StatelessWidget {
  const Flourish({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 16,
      width: 176,
      child: CustomPaint(
        painter: _FlourishPainter(),
      ),
    );
  }
}

class _FlourishPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.goldDim
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    const double centerX = 88;
    const double centerY = 8;
    const double radius = 1.6;

    // Left line
    canvas.drawLine(
      const Offset(8, centerY),
      const Offset(centerX - 18, centerY),
      paint,
    );

    // Right line
    canvas.drawLine(
      const Offset(centerX + 18, centerY),
      Offset(size.width - 8, centerY),
      paint,
    );

    // Curved center
    final path = Path();
    path.moveTo(centerX - 18, centerY);
    path.cubicTo(
      centerX - 10,
      centerY - 6,
      centerX - 2,
      centerY - 6,
      centerX,
      centerY,
    );
    path.cubicTo(
      centerX + 2,
      centerY + 6,
      centerX + 10,
      centerY + 6,
      centerX + 18,
      centerY,
    );
    canvas.drawPath(path, paint);

    // Center dot
    final dotPaint = Paint()
      ..color = AppColors.goldDim
      ..style = PaintingStyle.fill;
    canvas.drawCircle(const Offset(centerX, centerY), radius, dotPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
