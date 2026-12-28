import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../models/onboarding_data.dart';
import '../../theme/app_theme.dart';
import '../../widgets/onboarding_chrome.dart';
import '../signup_screen.dart';

/// Step 4: Weight selector with Metric (kg) / Imperial (lbs) toggle
/// and decimal dual-wheel picker sheet.
class WeightScreen extends StatefulWidget {
  const WeightScreen({
    super.key,
    required this.data,
  });

  final OnboardingData data;

  @override
  State<WeightScreen> createState() => _WeightScreenState();
}

class _WeightScreenState extends State<WeightScreen> {
  static const int _minKg = 30;
  static const int _maxKg = 180;
  static const int _minLbs = 66;
  static const int _maxLbs = 400;

  late bool _isMetric;
  late int _whole;
  late int _decimal;

  late FixedExtentScrollController _wholeController;
  late FixedExtentScrollController _decimalController;

  @override
  void initState() {
    super.initState();
    _isMetric = widget.data.useMetric;
    _setFromKg(widget.data.weightKg, metric: _isMetric);
    _initControllers();
  }

  int get _minWhole => _isMetric ? _minKg : _minLbs;
  int get _maxWhole => _isMetric ? _maxKg : _maxLbs;

  void _setFromKg(double kg, {required bool metric}) {
    final value = (metric ? kg : kg * 2.20462).clamp(
      (metric ? _minKg : _minLbs).toDouble(),
      (metric ? _maxKg : _maxLbs).toDouble() + 0.9,
    );
    _whole = value.floor();
    _decimal = ((value - _whole) * 10).round().clamp(0, 9);
  }

  double _currentKg() {
    final value = _whole + (_decimal / 10.0);
    return _isMetric ? value : value / 2.20462;
  }

  void _initControllers() {
    _wholeController =
        FixedExtentScrollController(initialItem: _whole - _minWhole);
    _decimalController = FixedExtentScrollController(initialItem: _decimal);
  }

  void _toggleUnit(bool metric) {
    if (_isMetric == metric) return;
    final kg = _currentKg();
    setState(() {
      _isMetric = metric;
      widget.data.useMetric = metric;
      _setFromKg(kg, metric: metric);
      _wholeController.dispose();
      _decimalController.dispose();
      _initControllers();
    });
  }

  @override
  void dispose() {
    _wholeController.dispose();
    _decimalController.dispose();
    super.dispose();
  }

  void _onNext() {
    widget.data.weightKg = _currentKg();
    Navigator.of(context).push(
      buildOnboardingRoute(SignupScreen(data: widget.data)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final unit = _isMetric ? 'kg' : 'lbs';
    final readout = '$_whole . $_decimal $unit';
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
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
                progress: 1.0,
              ),
              const SizedBox(height: 18),
              Text(
                'How much do you weigh?',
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
              Container(
                width: double.infinity,
                padding: EdgeInsets.fromLTRB(24, 24, 24, 24 + bottomPadding),
                decoration: BoxDecoration(
                  color: palette.surface,
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(28)),
                  boxShadow: [
                    BoxShadow(
                      color: palette.subtleShadow,
                      blurRadius: 24,
                      offset: const Offset(0, -6),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      height: 180,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _WeightWheel(
                            width: 84,
                            controller: _wholeController,
                            itemCount: _maxWhole - _minWhole + 1,
                            selectedIndex: _whole - _minWhole,
                            labelBuilder: (i) => '${_minWhole + i}',
                            onChanged: (i) =>
                                setState(() => _whole = _minWhole + i),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: Text(
                              '.',
                              style: GoogleFonts.outfit(
                                fontSize: 26,
                                fontWeight: FontWeight.w400,
                                color: palette.textPrimary,
                              ),
                            ),
                          ),
                          _WeightWheel(
                            width: 64,
                            controller: _decimalController,
                            itemCount: 10,
                            selectedIndex: _decimal,
                            labelBuilder: (i) => '$i',
                            onChanged: (i) => setState(() => _decimal = i),
                          ),
                          const SizedBox(width: 14),
                          Text(
                            unit,
                            style: GoogleFonts.inter(
                              fontSize: 19,
                              fontWeight: FontWeight.w400,
                              color: palette.textPrimary,
                            ),
                          ),
                        ],
                      ),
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
}

class _WeightWheel extends StatelessWidget {
  const _WeightWheel({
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
