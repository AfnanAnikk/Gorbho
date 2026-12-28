import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../theme/app_theme.dart';
import 'birth_prep_screen.dart';
import 'delivery_assessment_screen.dart';
import 'home_screen.dart';
import 'profile_screen.dart';
import 'vitals_tracker_screen.dart';

/// Post-authentication bottom-navigation shell housing all 5 core Gorbho pages.
class MainShellScreen extends StatefulWidget {
  const MainShellScreen({
    super.key,
    this.initialIndex = 0,
  });

  final int initialIndex;

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  late int _currentIndex;

  static const List<(IconData, IconData, String)> _navItems = [
    (Icons.home_outlined, Icons.home_rounded, 'Home'),
    (
      Icons.analytics_outlined,
      Icons.analytics_rounded,
      'Delivery',
    ),
    (
      Icons.favorite_border_rounded,
      Icons.favorite_rounded,
      'Vitals',
    ),
    (
      Icons.checklist_rtl_rounded,
      Icons.fact_check_rounded,
      'Care',
    ),
    (
      Icons.person_outline_rounded,
      Icons.person_rounded,
      'Profile',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex.clamp(0, _navItems.length - 1);
  }

  void _selectTab(int index) {
    if (_currentIndex == index) return;
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final overlay = palette.isDark
        ? SystemUiOverlayStyle.light
        : SystemUiOverlayStyle.dark;
    final bottomPad = MediaQuery.paddingOf(context).bottom;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlay,
      child: Scaffold(
        backgroundColor: palette.background,
        body: IndexedStack(
          index: _currentIndex,
          children: [
            HomeScreen(onSelectTab: _selectTab),
            const DeliveryAssessmentScreen(),
            const VitalsTrackerScreen(),
            const BirthPrepScreen(),
            const ProfileScreen(),
          ],
        ),
        bottomNavigationBar: Container(
          padding: EdgeInsets.fromLTRB(8, 8, 8, 8 + bottomPad),
          decoration: BoxDecoration(
            color: palette.surface,
            border: Border(
              top: BorderSide(color: palette.border, width: 1.0),
            ),
            boxShadow: [
              BoxShadow(
                color: palette.subtleShadow,
                blurRadius: 16,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: Row(
            children: List.generate(_navItems.length, (i) {
              final item = _navItems[i];
              final selected = i == _currentIndex;

              return Expanded(
                child: GestureDetector(
                  onTap: () => _selectTab(i),
                  behavior: HitTestBehavior.opaque,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        curve: Curves.easeOutCubic,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: selected
                              ? palette.softSurface
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Icon(
                          selected ? item.$2 : item.$1,
                          size: 22,
                          color: selected
                              ? palette.brandPurple
                              : palette.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        item.$3,
                        style: GoogleFonts.inter(
                          fontSize: 11.5,
                          fontWeight:
                              selected ? FontWeight.w600 : FontWeight.w400,
                          color: selected
                              ? palette.brandPurple
                              : palette.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
