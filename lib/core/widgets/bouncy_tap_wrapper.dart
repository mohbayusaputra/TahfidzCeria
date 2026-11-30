import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../constants/curved_safe_padding.dart';

/// Pembungkus interaktif ramah anak dengan efek membal (scale bounce) halus
/// dan jaminan ukuran sentuh minimum 48x48 dp (PRD Bab 4.1).
class BouncyTapWrapper extends StatefulWidget {
  const BouncyTapWrapper({
    super.key,
    required this.child,
    this.onTap,
    this.scaleWhenPressed = 0.96,
    this.semanticLabel,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double scaleWhenPressed;
  final String? semanticLabel;

  @override
  State<BouncyTapWrapper> createState() => _BouncyTapWrapperState();
}

class _BouncyTapWrapperState extends State<BouncyTapWrapper> {
  bool _isPressed = false;

  void _setPressed(bool value) {
    if (_isPressed == value || widget.onTap == null) return;
    setState(() => _isPressed = value);
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: widget.onTap != null,
      excludeSemantics: widget.semanticLabel != null,
      label: widget.semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _setPressed(true),
        onTapUp: (_) => _setPressed(false),
        onTapCancel: () => _setPressed(false),
        onTap: widget.onTap == null
            ? null
            : () {
                HapticFeedback.selectionClick();
                widget.onTap!();
              },
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minWidth: CurvedSafePadding.minTouchTarget,
            minHeight: CurvedSafePadding.minTouchTarget,
          ),
          child: AnimatedScale(
            scale: _isPressed ? widget.scaleWhenPressed : 1.0,
            duration: const Duration(milliseconds: 120),
            curve: Curves.easeOutBack,
            child: widget.child,
          ),
        ),
      ),
    );
  }
}
