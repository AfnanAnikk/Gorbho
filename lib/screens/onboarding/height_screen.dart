import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../models/onboarding_data.dart';
import '../../theme/app_theme.dart';
import '../../widgets/onboarding_chrome.dart';
import 'weight_screen.dart';

/// Step 3: Height selector with Metric/Imperial toggle and bottom wheel sheet.
class HeightScreen extends StatefulWidget {
  const HeightScreen({
    super.key,
    required this.data,
  });

  final OnboardingData data;

  @override
  State<HeightScreen> createState() => _HeightScreenState();
}

class _HeightScreenState extends State<HeightScreen> {
  static const int _minCm = 120;
  static const int _maxCm = 220;
  static const int _minFeet = 3;
  static const int _maxFeet = 7;

  late bool _isMetric;
  late int _cm;
  late int _feet;
  late int _inches;

  late FixedExtentScrollController _cmController;
  late FixedExtentScrollController _feetController;
  late FixedExtentScrollController _inchesController;

  @override
  void initState() {
    super.initState();
    _isMetric = widget.data.useMetric;
    _cm = widget.data.heightCm.clamp(_minCm, _maxCm);
    _syncImperialFromCm();
    _initControllers();
  }

  void _initControllers() {
    _cmController = FixedExtentScrollController(initialItem: _cm - _minCm);
    _feetController =
        FixedExtentScrollController(initialItem: _feet - _minFeet);
    _inchesController = FixedExtentScrollController(initialItem: _inches);
  }

  void _syncImperialFromCm() {
    final totalInches = (_cm / 2.54).round();
    _feet = (totalInches ~/ 12).clamp(_minFeet, _maxFeet);
    _inches = (totalInches % 12).clamp(0, 11);
  }

  void _syncCmFromImperial() {
    final totalInches = (_feet * 12) + _inches;
    _cm = (totalInches * 2.54).round().clamp(_minCm, _maxCm);
  }

  void _toggleUnit(bool metric) {
    if (_isMetric == metric) return;
    setState(() {
      _isMetric = metric;
      widget.data.useMetric = metric;
      if (metric) {
        _syncCmFromImperial();
        _cmController.dispose();
        _cmController = FixedExtentScrollController(initialItem: _cm - _minCm);
      } else {
        _syncImperialFromCm();
        _feetController.dispose();
        _inchesController.dispose();
        _feetController =
            FixedExtentScrollController(initialItem: _feet - _minFeet);
        _inchesController = FixedExtentScrollController(initialItem: _inches);
      }
    });
  }

  @override
  void dispose() {
    _cmController.dispose();
    _feetController.dispose();
    _inchesController.dispose();
    super.dispose();
  }

  void _onNext() {
    if (!_isMetric) _syncCmFromImperial();
    widget.data.heightCm = _cm;
    Navigator.of(context).push(
      buildOnboardingRoute(WeightScreen(data: widget.data)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final readout = _isMetric ? '$_cm cm' : "$_feet ' $_inches \"";
    final palette = AppPalette.of(context);
    final overlay = palette.isDark
        ? SystemUiOverlayStyle.light
        : SystemUiOverlayStyle.dark;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlay,
      child: Scaffold(
        backgroundColor: palette.background,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              const OnboardingTopBar(
                showBack: true,
                progress: 0.75,
              ),
              const SizedBox(height: 18),
              Text(
                'How tall are you?',
                textAlign: TextAlign.center,
                style: GoogleFonts.outfit(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: palette.textPrimary,
                  letterSpacing: -0.6,
                ),
              ),
              const SizedBox(height: 44),
              UnitTogglePill(
                isMetric: _isMetric,
                onChanged: _toggleUnit,
              ),
              const SizedBox(height: 52),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
                width: double.infinity,
                height: 62,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: palette.softSurface,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  readout,
                  style: GoogleFonts.outfit(
                    fontSize: 30,
                    fontWeight: FontWeight.w500,
                    color: palette.textPrimary,
                    letterSpacing: -0.3,
                  ),
                ),
              ),
              const Spacer(),
              _BottomPickerSheet(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      height: 180,
                      child: _isMetric
                          ? _buildMetricWheel(palette)
                          : _buildImperialWheel(palette),
                    ),
                    const SizedBox(height: 22),
                    OnboardingNextButton(
                      onPressed: _onNext,
                      width: 210,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMetricWheel(AppPalette palette) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _StyledNumberWheel(
          width: 96,
          controller: _cmController,
          itemCount: _maxCm - _minCm + 1,
          selectedIndex: _cm - _minCm,
          labelBuilder: (i) => '${_minCm + i}',
          onChanged: (i) => setState(() => _cm = _minCm + i),
        ),
        const SizedBox(width: 12),
        Text(
          'cm',
          style: GoogleFonts.inter(
            fontSize: 19,
            fontWeight: FontWeight.w400,
            color: palette.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildImperialWheel(AppPalette palette) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _StyledNumberWheel(
          width: 72,
          controller: _feetController,
          itemCount: _maxFeet - _minFeet + 1,
          selectedIndex: _feet - _minFeet,
          labelBuilder: (i) => '${_minFeet + i}',
          onChanged: (i) => setState(() {
            _feet = _minFeet + i;
            _syncCmFromImperial();
          }),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Text(
            "'",
            style: GoogleFonts.outfit(
              fontSize: 26,
              fontWeight: FontWeight.w400,
              color: palette.textPrimary,
            ),
          ),
        ),
        _StyledNumberWheel(
          width: 72,
          controller: _inchesController,
          itemCount: 12,
          selectedIndex: _inches,
          labelBuilder: (i) => '$i',
          onChanged: (i) => setState(() {
            _inches = i;
            _syncCmFromImperial();
          }),
        ),
        Padding(
          padding: const EdgeInsets.only(left: 6),
          child: Text(
            '"',
            style: GoogleFonts.outfit(
              fontSize: 26,
              fontWeight: FontWeight.w400,
              color: palette.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}

class _BottomPickerSheet extends StatelessWidget {
  const _BottomPickerSheet({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    final palette = AppPalette.of(context);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(24, 24, 24, 24 + bottomPadding),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        boxShadow: [
          BoxShadow(
            color: palette.subtleShadow,
            blurRadius: 24,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _StyledNumberWheel extends StatelessWidget {
  const _StyledNumberWheel({
    required this.width,
    required this.controller,
    required this.itemCount,
    required this.selectedIndex,
    required this.labelBuilder,
    required this.onChanged,
  });

  final double width;
  final FixedExtentScrollController controller;
  final int itemCount;
  final int selectedIndex;
  final String Function(int index) labelBuilder;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return SizedBox(
      width: width,
      height: 180,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            top: 62,
            left: 0,
            right: 0,
            child: Container(
              height: 2,
              decoration: BoxDecoration(
                color: palette.brandPurple,
                borderRadius: BorderRadius.circular(1),
              ),
            ),
          ),
          Positioned(
            bottom: 62,
            left: 0,
            right: 0,
            child: Container(
              height: 2,
              decoration: BoxDecoration(
                color: palette.brandPurple,
                borderRadius: BorderRadius.circular(1),
              ),
            ),
          ),
          ListWheelScrollView.useDelegate(
            controller: controller,
            itemExtent: 56,
            perspective: 0.002,
            diameterRatio: 2.2,
            physics: const FixedExtentScrollPhysics(),
            onSelectedItemChanged: onChanged,
            childDelegate: ListWheelChildBuilderDelegate(
              childCount: itemCount,
              builder: (context, index) {
                final isSelected = index == selectedIndex;
                return Center(
                  child: Text(
                    labelBuilder(index),
                    style: GoogleFonts.outfit(
                      fontSize: isSelected ? 27 : 22,
                      fontWeight:
                          isSelected ? FontWeight.w500 : FontWeight.w400,
                      color: isSelected
                          ? palette.textPrimary
                          : palette.textSecondary.withValues(alpha: 0.45),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
