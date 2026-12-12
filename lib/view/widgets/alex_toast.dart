import 'dart:async';
import 'dart:ui';

import 'package:flutter/cupertino.dart';

import '../../app/apple_music_theme.dart';

/// Lightweight floating iOS-style frosted glass toast pill.
class AlexToast {
  AlexToast._();

  static OverlayEntry? _active;
  static Timer? _timer;

  static void show(
    BuildContext context,
    String message, {
    IconData icon = CupertinoIcons.text_append,
  }) {
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) return;

    _timer?.cancel();
    _active?.remove();
    _active = null;

    final entry = OverlayEntry(
      builder: (ctx) => _ToastOverlay(message: message, icon: icon),
    );
    _active = entry;
    overlay.insert(entry);

    _timer = Timer(const Duration(milliseconds: 1900), () {
      _active?.remove();
      _active = null;
    });
  }
}

class _ToastOverlay extends StatefulWidget {
  final String message;
  final IconData icon;

  const _ToastOverlay({required this.message, required this.icon});

  @override
  State<_ToastOverlay> createState() => _ToastOverlayState();
}

class _ToastOverlayState extends State<_ToastOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 240),
  )..forward();

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top + 10;
    final curve = CurvedAnimation(parent: _anim, curve: Curves.easeOutBack);
    return Positioned(
      top: top,
      left: 24,
      right: 24,
      child: IgnorePointer(
        child: Center(
          child: FadeTransition(
            opacity: _anim,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, -0.35),
                end: Offset.zero,
              ).animate(curve),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 9,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xCC181226),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: const Color(0x33FFFFFF),
                        width: 0.6,
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x55000000),
                          blurRadius: 18,
                          offset: Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 24,
                          height: 24,
                          decoration: const BoxDecoration(
                            gradient: AppleMusicTheme.brandGradient,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            widget.icon,
                            color: CupertinoColors.white,
                            size: 13,
                          ),
                        ),
                        const SizedBox(width: 9),
                        Flexible(
                          child: Text(
                            widget.message,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: CupertinoColors.white,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              letterSpacing: -0.2,
                            ),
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
    );
  }
}
