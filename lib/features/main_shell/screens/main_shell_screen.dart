import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:warisan_kating/features/home/screens/home_screen.dart';
import 'package:warisan_kating/features/add_product/screens/add_product_screen.dart';
import 'package:warisan_kating/features/chat/screens/chat_screen.dart';
import 'package:warisan_kating/features/profile/screens/profile_screen.dart';
import 'package:warisan_kating/shared/widgets/sketchbook_widgets.dart';

/// Root shell with a hand-drawn "paper strip" navigation bar.
class MainShellScreen extends StatefulWidget {
  const MainShellScreen({super.key});

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  int _currentIndex = 0;

  final List<Widget> _pages = const [
    HomeScreen(),
    AddProductScreen(),
    ChatScreen(),
    ProfileScreen(),
  ];

  static const _items = [
    _NavItemData(kind: SketchIconKind.home, label: 'Home'),
    _NavItemData(kind: SketchIconKind.add, label: 'Tambah'),
    _NavItemData(kind: SketchIconKind.chat, label: 'Chat'),
    _NavItemData(kind: SketchIconKind.person, label: 'Profil'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _pages),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 6, 14, 10),
          child: SketchBox(
            color: SketchPalette.paperLight,
            radius: 16,
            strokeWidth: 1.8,
            seed: 11,
            shadow: true,
            hatch: true,
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
            child: Row(
              children: List.generate(_items.length, (index) {
                return Expanded(
                  child: _NavButton(
                    data: _items[index],
                    index: index,
                    selected: _currentIndex == index,
                    onTap: () => setState(() => _currentIndex = index),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  final _NavItemData data;
  final int index;
  final bool selected;
  final VoidCallback onTap;

  const _NavButton({
    required this.data,
    required this.index,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = selected ? SketchPalette.ink : SketchPalette.inkSoft;

    final content = Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedRotation(
            turns: selected ? -0.012 : 0,
            duration: const Duration(milliseconds: 180),
            child: AnimatedScale(
              scale: selected ? 1.12 : 1,
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOutBack,
              child: SketchIcon(
                data.kind,
                color: selected ? SketchPalette.sage : color,
                filled: selected,
                size: 27,
              ),
            ),
          ),
          const SizedBox(height: 1),
          Text(
            data.label,
            style: GoogleFonts.patrickHand(
              fontSize: 15,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
              color: color,
            ),
          ),
        ],
      ),
    );

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: selected
            ? SketchBox(
                color: SketchPalette.sageLight,
                borderColor: SketchPalette.sage,
                strokeWidth: 1.4,
                radius: 11,
                seed: 20 + index,
                shadow: false,
                rotation: index.isEven ? -0.018 : 0.018,
                padding: EdgeInsets.zero,
                child: content,
              )
            : content,
      ),
    );
  }
}

class _NavItemData {
  final SketchIconKind kind;
  final String label;

  const _NavItemData({required this.kind, required this.label});
}
