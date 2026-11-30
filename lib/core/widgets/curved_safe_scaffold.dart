import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/curved_safe_padding.dart';

/// Scaffold standar HafidzCeria yang menegakkan aturan Curved-Screen Safe Layout
/// (PRD Bab 4.2) untuk perangkat layar lengkung seperti Oppo Reno 12 5G:
/// 1. Wajib dibungkus `SafeArea` aktif di ke-4 sisi (portrait & landscape).
/// 2. Wajib menerapkan padding horizontal minimum 20.0 dp.
class CurvedSafeScaffold extends StatelessWidget {
  const CurvedSafeScaffold({
    super.key,
    required this.body,
    this.appBar,
    this.bottomNavigationBar,
    this.backgroundColor = AppColors.background,
    this.horizontalPadding = CurvedSafePadding.horizontalMin,
    this.verticalPadding = 0.0,
  }) : assert(
         horizontalPadding >= CurvedSafePadding.horizontalMin,
         'Padding horizontal wajib minimal 20.0 dp untuk keamanan layar lengkung.',
       );

  final Widget body;
  final PreferredSizeWidget? appBar;
  final Widget? bottomNavigationBar;
  final Color backgroundColor;
  final double horizontalPadding;
  final double verticalPadding;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: appBar,
      body: SafeArea(
        top: true,
        bottom: true,
        left: true,
        right: true,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: horizontalPadding,
            vertical: verticalPadding,
          ),
          child: body,
        ),
      ),
      bottomNavigationBar: bottomNavigationBar == null
          ? null
          : SafeArea(
              top: false,
              bottom: true,
              left: true,
              right: true,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                child: bottomNavigationBar,
              ),
            ),
    );
  }
}
