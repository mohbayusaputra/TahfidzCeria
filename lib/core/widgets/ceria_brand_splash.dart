import 'dart:async';
import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

/// Layar sambutan beranimasi resmi TahfidzCeria saat aplikasi dibuka di perangkat.
class CeriaBrandSplash extends StatefulWidget {
  const CeriaBrandSplash({
    super.key,
    required this.child,
    required this.enabled,
    this.duration = const Duration(milliseconds: 1450),
  });

  final Widget child;
  final bool enabled;
  final Duration duration;

  @override
  State<CeriaBrandSplash> createState() => _CeriaBrandSplashState();
}

class _CeriaBrandSplashState extends State<CeriaBrandSplash>
    with SingleTickerProviderStateMixin {
  late bool _visible;
  late bool _fadingOut;
  late final AnimationController _pulseCtrl;
  Timer? _dismissTimer;
  Timer? _removeTimer;

  @override
  void initState() {
    super.initState();
    _visible = widget.enabled;
    _fadingOut = false;
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    if (_visible) {
      _pulseCtrl.repeat(reverse: true);
      _dismissTimer = Timer(widget.duration, () {
        if (!mounted) return;
        setState(() => _fadingOut = true);
        _removeTimer = Timer(const Duration(milliseconds: 350), () {
          if (!mounted) return;
          _pulseCtrl.stop();
          setState(() => _visible = false);
        });
      });
    }
  }

  @override
  void dispose() {
    _dismissTimer?.cancel();
    _removeTimer?.cancel();
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_visible) return widget.child;

    return Stack(
      children: [
        widget.child,
        Positioned.fill(
          child: IgnorePointer(
            ignoring: _fadingOut,
            child: AnimatedOpacity(
              opacity: _fadingOut ? 0.0 : 1.0,
              duration: const Duration(milliseconds: 320),
              curve: Curves.easeOutCubic,
              child: DecoratedBox(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0xFFFFFDF5),
                      Color(0xFFE6FAF7),
                      Color(0xFFFFF4DC),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: SafeArea(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 28),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ScaleTransition(
                            scale: Tween<double>(begin: 0.96, end: 1.04).animate(
                              CurvedAnimation(
                                parent: _pulseCtrl,
                                curve: Curves.easeInOut,
                              ),
                            ),
                            child: Container(
                              width: 156,
                              height: 156,
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: const LinearGradient(
                                  colors: [AppColors.primary, AppColors.secondary],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.primary.withValues(
                                      alpha: 0.28,
                                    ),
                                    blurRadius: 24,
                                    offset: const Offset(0, 10),
                                  ),
                                ],
                              ),
                              child: ClipOval(
                                child: Image.asset(
                                  'assets/images/app_icon_master.png',
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => const ColoredBox(
                                    color: AppColors.primary,
                                    child: Icon(
                                      Icons.auto_stories_rounded,
                                      size: 64,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          const Text(
                            'TahfidzCeria',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'Fredoka',
                              fontSize: 32,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                              decoration: TextDecoration.none,
                              letterSpacing: 0.3,
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Menghafal Al-Qur\'an & 100 Doa Jadi Seru!',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'Nunito',
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primaryDark,
                              decoration: TextDecoration.none,
                            ),
                          ),
                          const SizedBox(height: 22),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: AppColors.secondary,
                                width: 1.5,
                              ),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.auto_awesome_rounded,
                                  size: 16,
                                  color: AppColors.accent,
                                ),
                                SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    '100% Offline • Ramah Anak SD',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontFamily: 'Fredoka',
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textPrimary,
                                      decoration: TextDecoration.none,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
