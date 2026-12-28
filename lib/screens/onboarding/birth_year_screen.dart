import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../models/onboarding_data.dart';
import '../../theme/app_theme.dart';
import '../../widgets/onboarding_chrome.dart';
import 'height_screen.dart';

/// Step 2: Vertical birth-year wheel picker starting on "Select".
class BirthYearScreen extends StatefulWidget {
  const BirthYearScreen({
    super.key,
    required this.data,
  });

  final OnboardingData data;

  @override
  State<BirthYearScreen> createState() => _BirthYearScreenState();
}

class _BirthYearScreenState extends State<BirthYearScreen> {
  static const int _minYear = 1965;
  static const int _maxYear = 2012;
  static const int _selectAnchorYear = 2004;

  late final List<String> _items;
  late final FixedExtentScrollController _scrollController;
  late int _selectedIndex;

  @override
  void initState() {
    super.initState();

    // Build list with a "Select" slot placed right between 2004 and 2005
    // (or anchored at the previously chosen year if returning).
    final years = <String>[];
    var selectSlotIndex = 0;
    for (var y = _minYear; y <= _maxYear; y++) {
      years.add(y.toString());
      if (y == _selectAnchorYear) {
        selectSlotIndex = years.length;
        years.add('Select');
      }
    }
    _items = years;

    if (widget.data.birthYear != null) {
      final existingIdx = _items.indexOf(widget.data.birthYear.toString());
      _selectedIndex = existingIdx >= 0 ? existingIdx : selectSlotIndex;
    } else {
      _selectedIndex = selectSlotIndex;
    }

    _scrollController = FixedExtentScrollController(
      initialItem: _selectedIndex,
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  int? get _chosenYear => int.tryParse(_items[_selectedIndex]);

  void _onNext() {
    final year = _chosenYear;
    if (year == null) return;
    widget.data.birthYear = year;
    Navigator.of(context).push(
      buildOnboardingRoute(HeightScreen(data: widget.data)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasValidYear = _chosenYear != null;
    final palette = AppPalette.of(context);
    final overlay = palette.isDark
        ? SystemUiOverlayStyle.light
        : SystemUiOverlayStyle.dark;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlay,
      child: Scaffold(
        backgroundColor: palette.background,
        body: SafeArea(
          child: Column(
            children: [
              const OnboardingTopBar(
                showBack: true,
                progress: 0.5,
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(28, 18, 28, 0),
                child: Column(
                  children: [
                    Text(
                      'When were you born?',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.outfit(
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        color: palette.textPrimary,
                        letterSpacing: -0.6,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Pregnancy needs and health guidance change with age. Knowing it helps us make better predictions.',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.inter(
                        fontSize: 15,
                        fontWeight: FontWeight.w400,
                        color: palette.textSecondary,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Center(
                  child: SizedBox(
                    height: 310,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Centered rounded highlight band.
                        Container(
                          margin: const EdgeInsets.symmetric(horizontal: 20),
                          height: 58,
                          decoration: BoxDecoration(
                            color: palette.softSurface,
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        ListWheelScrollView.useDelegate(
                          controller: _scrollController,
                          itemExtent: 58,
                          perspective: 0.002,
                          diameterRatio: 2.8,
                          physics: const FixedExtentScrollPhysics(),
                          onSelectedItemChanged: (index) {
                            setState(() => _selectedIndex = index);
                          },
                          childDelegate: ListWheelChildBuilderDelegate(
                            childCount: _items.length,
                            builder: (context, index) {
                              final distance = (index - _selectedIndex).abs();
                              final isSelected = distance == 0;
                              final opacity = switch (distance) {
                                0 => 1.0,
                                1 => 0.42,
                                2 => 0.18,
                                _ => 0.08,
                              };

                              return Center(
                                child: Text(
                                  _items[index],
                                  style: GoogleFonts.outfit(
                                    fontSize: isSelected ? 32 : 25,
                                    fontWeight: isSelected
                                        ? FontWeight.w500
                                        : FontWeight.w400,
                                    color: palette.textPrimary
                                        .withValues(alpha: opacity),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                child: OnboardingNextButton(
                  enabled: hasValidYear,
                  onPressed: _onNext,
                  width: 190,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
