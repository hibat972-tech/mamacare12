import 'package:flutter/material.dart';

class _Blob {
  const _Blob({this.top, this.left, this.right, this.bottom, required this.size, required this.color});
  final double? top, left, right, bottom;
  final double size;
  final Color color;
}

class _Look {
  const _Look(this.colors, this.blobs);
  final List<Color> colors;
  final List<_Blob> blobs;
}

/// A soft coloured background. Each screen uses a different [variant] so pages look different.
class PageBackground extends StatelessWidget {
  const PageBackground({super.key, required this.variant, required this.child, this.hasAppBar = true});

  final int variant;
  final Widget child;
  final bool hasAppBar;

  static const _looks = [
    // 0: language / welcome: lavender and peach
    _Look([Color(0xFFFCEFF5), Color(0xFFEDE3F7)], [
      _Blob(top: -90, right: -70, size: 280, color: Color(0x33CE93D8)),
      _Blob(bottom: -100, left: -80, size: 300, color: Color(0x33FFCC80)),
    ]),
    // 1: sign in / register: pink and lilac
    _Look([Color(0xFFFFF1F6), Color(0xFFF3E5F5)], [
      _Blob(top: -60, left: -60, size: 220, color: Color(0x33F48FB1)),
      _Blob(bottom: -80, right: -50, size: 260, color: Color(0x33B39DDB)),
    ]),
    // 2: profile: mint and cream
    _Look([Color(0xFFEAF6F1), Color(0xFFFFF8E8)], [
      _Blob(top: 40, right: -90, size: 240, color: Color(0x3380CBC4)),
      _Blob(bottom: -70, left: -60, size: 240, color: Color(0x33FFE082)),
    ]),
    // 3: home: peach and sky
    _Look([Color(0xFFFFF3E8), Color(0xFFE8F1FB)], [
      _Blob(top: -70, right: -40, size: 230, color: Color(0x33FFAB91)),
      _Blob(bottom: -90, left: -70, size: 280, color: Color(0x3390CAF9)),
    ]),
    // 4: daily check-in: butter and rose
    _Look([Color(0xFFFFF8E1), Color(0xFFFCE4EC)], [
      _Blob(top: -60, right: -80, size: 250, color: Color(0x33FFD54F)),
      _Blob(bottom: -90, left: -50, size: 260, color: Color(0x33F8BBD0)),
    ]),
    // 5: suggestions: lemon and mint
    _Look([Color(0xFFFFFDE7), Color(0xFFE0F7FA)], [
      _Blob(top: -70, left: -60, size: 240, color: Color(0x33FFF176)),
      _Blob(bottom: -80, right: -60, size: 260, color: Color(0x3380DEEA)),
    ]),
    // 6: progress: mint and lavender
    _Look([Color(0xFFE8F5E9), Color(0xFFEDE7F6)], [
      _Blob(top: -60, right: -70, size: 240, color: Color(0x3381C784)),
      _Blob(bottom: -80, left: -60, size: 260, color: Color(0x33B39DDB)),
    ]),
  ];

  @override
  Widget build(BuildContext context) {
    final look = _looks[variant % _looks.length];
    final top = hasAppBar ? kToolbarHeight + MediaQuery.of(context).padding.top : 0.0;
    return Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: look.colors,
            ),
          ),
        ),
        for (final b in look.blobs)
          Positioned(
            top: b.top,
            left: b.left,
            right: b.right,
            bottom: b.bottom,
            child: Container(
              width: b.size,
              height: b.size,
              decoration: BoxDecoration(shape: BoxShape.circle, color: b.color),
            ),
          ),
        Padding(padding: EdgeInsets.only(top: top), child: child),
      ],
    );
  }
}
