import 'package:flutter/material.dart' hide Text;

import 'theme.dart';

/// خلفية التطبيق: تدرّج داكن مع توهّج بنفسجي ونعناعي في الأسفل (داكن)، أو تدرّج فاتح هادئ.
class AppBackground extends StatelessWidget {
  const AppBackground({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final dark = context.isDark;
    return Stack(children: [
      Positioned.fill(
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: dark
                  ? const [Color(0xFF0A1428), Color(0xFF060B16)]
                  : const [Color(0xFFF4F8FB), Color(0xFFE6EFF6)],
            ),
          ),
        ),
      ),
      if (dark) ...[
        const Positioned(left: -150, bottom: -130, child: _Glow(320, Color(0x4D5B3DF5))),
        const Positioned(right: -170, bottom: -170, child: _Glow(340, Color(0x2622E5C0))),
      ],
      Positioned.fill(child: child),
    ]);
  }
}

class _Glow extends StatelessWidget {
  const _Glow(this.size, this.color);
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(colors: [color, color.withValues(alpha: 0)]),
        ),
      );
}
