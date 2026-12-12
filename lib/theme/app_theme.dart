import 'package:flutter/material.dart';
import 'dart:ui' as ui;

class AppColors {
  static const ink = Color(0xFF14110E);
  static const ink2 = Color(0xFF1E1A16);
  static const panel = Color(0xFF26211C);
  static const line = Color(0xFF3A332B);
  static const cream = Color(0xFFF3EAD7);
  static const cream2 = Color(0xFFE7DCC6);
  static const paper = Color(0xFFEFE2C8);
  static const inkText = Color(0xFF2A2118);
  static const inkSoft = Color(0xFF6D5B45);
  static const gold = Color(0xFFC4A36A);
  static const goldDim = Color(0xFF8C7350);
  static const desk = Color(0xFF3A291C);
  static const deskDeep = Color(0xFF24180F);
}

class AppTheme {
  static const double radiusCard = 18.4; // 1.15rem
  static const double radiusDevice = 38.4; // 2.4rem
  static const double radiusPill = 999.0;
  static const double radiusFieldBox = 14.4; // 0.9rem

  static const String fontDisplay = 'CormorantGaramond';
  static const String fontBody = 'SourceSerif4';

  static ThemeData get darkTheme {
    TextStyle displayStyle({
      required double fontSize,
      required FontWeight fontWeight,
      required Color color,
      required double height,
    }) =>
        TextStyle(
          fontFamily: fontDisplay,
          fontSize: fontSize,
          fontWeight: fontWeight,
          color: color,
          height: height,
        );

    TextStyle bodyStyle({
      required double fontSize,
      required FontWeight fontWeight,
      required Color color,
      required double height,
      double? letterSpacing,
    }) =>
        TextStyle(
          fontFamily: fontBody,
          fontSize: fontSize,
          fontWeight: fontWeight,
          color: color,
          height: height,
          letterSpacing: letterSpacing,
        );

    return ThemeData(
      useMaterial3: false,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.deskDeep,
      fontFamily: fontBody,
      textTheme: TextTheme(
        displayLarge: displayStyle(
            fontSize: 36,
            fontWeight: FontWeight.w600,
            color: AppColors.cream,
            height: 1.0),
        displayMedium: displayStyle(
            fontSize: 28,
            fontWeight: FontWeight.w600,
            color: AppColors.cream,
            height: 1.0),
        displaySmall: displayStyle(
            fontSize: 24,
            fontWeight: FontWeight.w600,
            color: AppColors.inkText,
            height: 1.1),
        headlineMedium: displayStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: AppColors.cream,
            height: 1.1),
        titleLarge: bodyStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.cream,
            height: 1.2),
        bodyLarge: bodyStyle(
            fontSize: 16,
            fontWeight: FontWeight.w400,
            color: AppColors.cream,
            height: 1.5),
        bodyMedium: bodyStyle(
            fontSize: 14,
            fontWeight: FontWeight.w400,
            color: AppColors.cream2,
            height: 1.5),
        bodySmall: bodyStyle(
            fontSize: 12,
            fontWeight: FontWeight.w400,
            color: AppColors.inkSoft,
            height: 1.4),
        labelLarge: bodyStyle(
            fontSize: 15.2,
            fontWeight: FontWeight.w600,
            color: AppColors.inkText,
            height: 1.2,
            letterSpacing: 0.15),
        labelMedium: bodyStyle(
            fontSize: 12.8,
            fontWeight: FontWeight.w600,
            color: AppColors.cream2,
            height: 1.2,
            letterSpacing: 0.1),
      ),
      colorScheme: const ColorScheme.dark(
        primary: AppColors.gold,
        secondary: AppColors.cream,
        surface: AppColors.ink,
        surfaceContainerHighest: AppColors.ink2,
        outline: AppColors.line,
        onPrimary: AppColors.inkText,
        onSecondary: AppColors.inkText,
        onSurface: AppColors.cream,
        onSurfaceVariant: AppColors.cream2,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.panel,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusPill),
          borderSide: const BorderSide(color: AppColors.line, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusPill),
          borderSide: const BorderSide(color: AppColors.line, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusPill),
          borderSide: const BorderSide(color: AppColors.goldDim, width: 1.5),
        ),
        labelStyle: bodyStyle(
            fontSize: 14,
            fontWeight: FontWeight.w400,
            color: AppColors.cream2,
            height: 1.0),
        hintStyle: bodyStyle(
            fontSize: 14,
            fontWeight: FontWeight.w400,
            color: AppColors.cream2.withValues(alpha: 0.6),
            height: 1.0),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(double.infinity, 44),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(radiusPill)),
          backgroundColor: AppColors.cream,
          foregroundColor: AppColors.inkText,
          elevation: 0,
          textStyle: bodyStyle(
              fontSize: 15.2,
              fontWeight: FontWeight.w600,
              color: AppColors.inkText,
              height: 1.2,
              letterSpacing: 0.15),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(double.infinity, 44),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(radiusPill)),
          side: const BorderSide(color: AppColors.line, width: 1),
          foregroundColor: AppColors.cream2,
          backgroundColor: Colors.transparent,
          textStyle: bodyStyle(
              fontSize: 15.2,
              fontWeight: FontWeight.w600,
              color: AppColors.cream2,
              height: 1.2,
              letterSpacing: 0.15),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(44, 44),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(radiusPill)),
          foregroundColor: AppColors.gold,
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.line,
        thickness: 1,
      ),
      cardTheme: CardThemeData(
        color: AppColors.paper,
        elevation: 0,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusCard)),
        shadowColor: Colors.black.withValues(alpha: 0.18),
        surfaceTintColor: Colors.transparent,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.ink2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(32)),
        titleTextStyle: displayStyle(
            fontSize: 28,
            fontWeight: FontWeight.w600,
            color: AppColors.cream,
            height: 1.1),
        contentTextStyle: bodyStyle(
            fontSize: 14,
            fontWeight: FontWeight.w400,
            color: AppColors.cream2,
            height: 1.5),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: AppColors.ink2,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        modalBackgroundColor: Colors.black.withValues(alpha: 0.55),
      ),
    );
  }
}

class PaperCardPainter extends CustomPainter {
  final int variant;
  final ui.Image? paperTexture;

  PaperCardPainter({required this.variant, this.paperTexture});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    final rrect = RRect.fromRectAndRadius(
        rect, const Radius.circular(AppTheme.radiusCard));

    // Paper texture
    if (paperTexture != null) {
      final paint = Paint();
      double scaleX = size.width / paperTexture!.width.toDouble();
      double scaleY = size.height / paperTexture!.height.toDouble();
      double scale = scaleX > scaleY ? scaleX : scaleY;
      double tx = (size.width - paperTexture!.width * scale) / 2;
      double ty = (size.height - paperTexture!.height * scale) / 2;
      if (variant == 1) {
        tx = size.width * 0.8 - paperTexture!.width * scale;
        ty = size.height * 0.1 - paperTexture!.height * scale;
      } else if (variant == 2) {
        tx = size.width * 0.15 - paperTexture!.width * scale;
        ty = size.height * 0.9 - paperTexture!.height * scale;
      }
      canvas.save();
      canvas.clipRRect(rrect);
      canvas.drawImageRect(
        paperTexture!,
        Rect.fromLTWH(0, 0, paperTexture!.width.toDouble(),
            paperTexture!.height.toDouble()),
        Rect.fromLTWH(
            tx, ty, paperTexture!.width * scale, paperTexture!.height * scale),
        paint,
      );
      canvas.restore();
    } else {
      canvas.drawRRect(rrect, Paint()..color = AppColors.paper);
    }

    // Inner border
    final innerPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = const Color(0xFF5A3C1E).withValues(alpha: 0.16);
    canvas.drawRRect(rrect.deflate(0.5), innerPaint);

    // Shadow is handled by Container boxShadow
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
