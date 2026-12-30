import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../theme/app_theme.dart';
import 'birth_prep_screen.dart';
import 'delivery_assessment_screen.dart';
import 'discover_screen.dart';
import 'home_screen.dart';
import 'profile_screen.dart';
import 'today_screen.dart';
import 'tools_screen.dart';
import 'vitals_tracker_screen.dart';

/// Post-authentication shell with a clean, Instagram-inspired 4-tab navbar:
/// Home · Today · Discover · Tools.
/// Delivery Check, Vitals, Birth Prep, Care, and Profile open cleanly inside Tools/routes.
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
    (CupertinoIcons.house, CupertinoIcons.house_fill, 'Home'),
    (CupertinoIcons.calendar_today, CupertinoIcons.calendar, 'Today'),
    (CupertinoIcons.compass, CupertinoIcons.compass_fill, 'Discover'),
    (
      CupertinoIcons.square_grid_2x2,
      CupertinoIcons.square_grid_2x2_fill,
      'Tools',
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

  void _handleHomeRoute(int legacyIndex) {
    switch (legacyIndex) {
      case 0:
        _selectTab(0);
      case 1:
        _pushSubPage('Delivery Check', const DeliveryAssessmentScreen());
      case 2:
        _pushSubPage('Vitals Tracker', const VitalsTrackerScreen());
      case 3:
        _pushSubPage('Birth Prep & Care', const BirthPrepScreen());
      case 4:
        _pushSubPage('Profile', const ProfileScreen());
      default:
        _selectTab(0);
    }
  }

  void _pushSubPage(String title, Widget page) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (ctx) {
          final palette = AppPalette.of(ctx);
          return Scaffold(
            backgroundColor: palette.background,
            appBar: AppBar(
              backgroundColor: palette.background,
              surfaceTintColor: Colors.transparent,
              elevation: 0,
              leading: IconButton(
                icon: Icon(
                  Icons.arrow_back_rounded,
                  color: palette.textPrimary,
                ),
                onPressed: () => Navigator.of(ctx).maybePop(),
              ),
              title: Text(
                title,
                style: GoogleFonts.outfit(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: palette.textPrimary,
                ),
              ),
            ),
            body: page,
          );
        },
      ),
    );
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
            HomeScreen(onSelectTab: _handleHomeRoute),
            const TodayScreen(),
            const DiscoverScreen(),
            const ToolsScreen(),
          ],
        ),
        // Minimal Instagram-style bottom bar: hairline top border,
        // clean outlined -> filled icons, subtle active dot.
        bottomNavigationBar: Container(
          height: 54 + bottomPad,
          padding: EdgeInsets.only(bottom: bottomPad),
          decoration: BoxDecoration(
            color: palette.background,
            border: Border(
              top: BorderSide(
                color: palette.border.withValues(alpha: 0.75),
                width: 0.7,
              ),
            ),
          ),
          child: Row(
            children: List.generate(_navItems.length, (i) {
              final item = _navItems[i];
              final selected = i == _currentIndex;

              return Expanded(
                child: Semantics(
                  label: item.$3,
                  selected: selected,
                  button: true,
                  child: GestureDetector(
                    onTap: () => _selectTab(i),
                    behavior: HitTestBehavior.opaque,
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            selected ? item.$2 : item.$1,
                            size: 25,
                            color: selected
                                ? palette.textPrimary
                                : palette.textSecondary.withValues(alpha: 0.65),
                          ),
                          const SizedBox(height: 4),
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            curve: Curves.easeOutCubic,
                            width: selected ? 4 : 0,
                            height: 4,
                            decoration: BoxDecoration(
                              color: palette.brandPurple,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ],
                      ),
                    ),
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
