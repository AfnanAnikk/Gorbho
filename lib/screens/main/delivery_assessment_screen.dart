import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../models/app_state.dart';
import '../../models/delivery_assessment.dart';
import '../../theme/app_theme.dart';
import '../../widgets/onboarding_chrome.dart';
import 'delivery_result_screen.dart';

/// Standard obstetric / ML intake form for C-Section vs. Normal Delivery second opinion.
class DeliveryAssessmentScreen extends StatefulWidget {
  const DeliveryAssessmentScreen({
    super.key,
    this.showBack = false,
  });

  final bool showBack;

  @override
  State<DeliveryAssessmentScreen> createState() =>
      _DeliveryAssessmentScreenState();
}

class _DeliveryAssessmentScreenState extends State<DeliveryAssessmentScreen> {
  final _formKey = GlobalKey<FormState>();

  late int _maternalAge;
  late int _heightCm;
  late double _weightKg;
  late int _gestationalWeek;
  late int _previousBirths;
  late int _priorCSections;
  late FetalPresentation _presentation;
  late Set<String> _selectedRisks;

  late final TextEditingController _systolicController;
  late final TextEditingController _diastolicController;
  late final TextEditingController _sugarController;

  @override
  void initState() {
    super.initState();
    final state = AppState.instance;
    _maternalAge = state.maternalAge;
    _heightCm = state.onboarding.heightCm;
    _weightKg = state.onboarding.weightKg;
    _gestationalWeek = state.gestationalWeek;
    _previousBirths = state.previousBirths;
    _priorCSections = state.priorCSections;
    _presentation = state.presentation;
    _selectedRisks = Set<String>.from(state.riskFactors);

    final fasting = state.sugarLogs.firstWhere(
      (s) => s.isFasting,
      orElse: () => state.latestSugar,
    );
    _systolicController =
        TextEditingController(text: '${state.latestBp.systolic}');
    _diastolicController =
        TextEditingController(text: '${state.latestBp.diastolic}');
    _sugarController = TextEditingController(text: '${fasting.mgDl}');
  }

  @override
  void dispose() {
    _systolicController.dispose();
    _diastolicController.dispose();
    _sugarController.dispose();
    super.dispose();
  }

  void _syncFromAppState() {
    final state = AppState.instance;
    final fasting = state.sugarLogs.firstWhere(
      (s) => s.isFasting,
      orElse: () => state.latestSugar,
    );
    setState(() {
      _maternalAge = state.maternalAge;
      _heightCm = state.onboarding.heightCm;
      _weightKg = state.onboarding.weightKg;
      _gestationalWeek = state.gestationalWeek;
      _systolicController.text = '${state.latestBp.systolic}';
      _diastolicController.text = '${state.latestBp.diastolic}';
      _sugarController.text = '${fasting.mgDl}';
    });
    final palette = AppPalette.of(context);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            'Synced latest profile & logged vitals',
            style: GoogleFonts.inter(
              fontSize: 13.5,
              color: palette.isDark ? palette.background : Colors.white,
            ),
          ),
          behavior: SnackBarBehavior.floating,
          backgroundColor: palette.textPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
  }

  double get _bmi {
    final h = _heightCm / 100.0;
    if (h <= 0) return 22.0;
    return _weightKg / (h * h);
  }

  void _toggleRisk(String id) {
    setState(() {
      if (_selectedRisks.contains(id)) {
        _selectedRisks.remove(id);
      } else {
        _selectedRisks.add(id);
      }
    });
  }

  Future<void> _onEvaluate() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();

    final sys = int.parse(_systolicController.text.trim());
    final dia = int.parse(_diastolicController.text.trim());
    final sugar = int.parse(_sugarController.text.trim());

    final result = await AppState.instance.evaluateDeliveryWithModel(
      maternalAge: _maternalAge,
      heightCm: _heightCm,
      weightKg: _weightKg,
      previousBirths: _previousBirths,
      priorCSections: _priorCSections,
      systolicBp: sys,
      diastolicBp: dia,
      fastingSugarMgDl: sugar,
      presentation: _presentation,
      riskFactors: _selectedRisks,
    );

    if (!mounted) return;

    Navigator.of(context).push(
      buildOnboardingRoute(DeliveryResultScreen(result: result)),
    );
  }

  InputDecoration _numericDecoration(AppPalette palette, String suffix) {
    return InputDecoration(
      suffixText: suffix,
      suffixStyle: GoogleFonts.inter(
        fontSize: 12.5,
        color: palette.textSecondary,
      ),
      filled: true,
      fillColor: palette.fieldFill,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: palette.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: palette.brandPurple, width: 1.4),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: Colors.red.shade300),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: Colors.red.shade400, width: 1.4),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final state = AppState.instance;

    return Scaffold(
      backgroundColor: palette.background,
      body: Form(
        key: _formKey,
        child: Column(
          children: [
            // Gradient top header
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    palette.brandPurple
                        .withValues(alpha: palette.isDark ? 0.26 : 0.30),
                    palette.brandPurple
                        .withValues(alpha: palette.isDark ? 0.10 : 0.12),
                    palette.background,
                  ],
                  stops: const [0.0, 0.65, 1.0],
                ),
              ),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    widget.showBack ? 8 : 20,
                    10,
                    16,
                    12,
                  ),
                  child: Row(
                    children: [
                      if (widget.showBack)
                        IconButton(
                          onPressed: () => Navigator.of(context).maybePop(),
                          icon: Icon(
                            Icons.arrow_back_rounded,
                            color: palette.textPrimary,
                            size: 24,
                          ),
                          splashRadius: 22,
                        ),
                      Container(
                        width: 46,
                        height: 46,
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: palette.isDark
                              ? const Color(0xFFEDE4F8).withValues(alpha: 0.18)
                              : const Color(0xFFEDE4F8),
                          shape: BoxShape.circle,
                        ),
                        child: Image.asset(
                          'assets/images/goals/delivery_plan.png',
                          fit: BoxFit.contain,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Delivery Plan Check',
                              style: GoogleFonts.outfit(
                                fontSize: 24,
                                fontWeight: FontWeight.w700,
                                color: palette.textPrimary,
                                letterSpacing: -0.5,
                              ),
                            ),
                            Text(
                              'Second opinion: normal vs. C-section fit',
                              style: GoogleFonts.inter(
                                fontSize: 13,
                                color: palette.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      TextButton.icon(
                        onPressed: _syncFromAppState,
                        style: TextButton.styleFrom(
                          foregroundColor: palette.linkPurple,
                          backgroundColor: palette.softSurface,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          shape: const StadiumBorder(),
                        ),
                        icon: const Icon(Icons.sync_rounded, size: 15),
                        label: Text(
                          'Sync',
                          style: GoogleFonts.inter(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // 1. Maternal baseline card (prefilled from OnboardingData)
                    _SectionCard(
                      title: 'Maternal baseline',
                      subtitle: 'Pre-filled from your onboarding profile',
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: palette.softSurface,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          'BMI ${_bmi.toStringAsFixed(1)}',
                          style: GoogleFonts.inter(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: palette.linkPurple,
                          ),
                        ),
                      ),
                      child: Column(
                        children: [
                          _StepperRow(
                            label: 'Gestational week',
                            valueText: 'Week $_gestationalWeek',
                            onDecrement: _gestationalWeek > 20
                                ? () => setState(() => _gestationalWeek--)
                                : null,
                            onIncrement: _gestationalWeek < 42
                                ? () => setState(() => _gestationalWeek++)
                                : null,
                          ),
                          Divider(color: palette.border, height: 20),
                          _StepperRow(
                            label: 'Maternal age',
                            valueText: '$_maternalAge yrs',
                            onDecrement: _maternalAge > 16
                                ? () => setState(() => _maternalAge--)
                                : null,
                            onIncrement: _maternalAge < 50
                                ? () => setState(() => _maternalAge++)
                                : null,
                          ),
                          Divider(color: palette.border, height: 20),
                          _StepperRow(
                            label: 'Current weight',
                            valueText: state.formatWeight(_weightKg),
                            onDecrement: _weightKg > 35
                                ? () => setState(() => _weightKg -= 0.5)
                                : null,
                            onIncrement: _weightKg < 160
                                ? () => setState(() => _weightKg += 0.5)
                                : null,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 14),

                    // 2. Obstetric History (Parity & Prior C-section)
                    _SectionCard(
                      title: 'Obstetric history',
                      subtitle: 'Previous deliveries & uterine scar history',
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Previous births (parity)',
                            style: GoogleFonts.inter(
                              fontSize: 13.5,
                              color: palette.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          _PillChoiceRow<int>(
                            options: const [
                              (0, 'First (0)'),
                              (1, '1 birth'),
                              (2, '2 births'),
                              (3, '3+'),
                            ],
                            selected: _previousBirths >= 3
                                ? 3
                                : _previousBirths,
                            onSelected: (val) => setState(() {
                              _previousBirths = val;
                              if (_priorCSections > _previousBirths) {
                                _priorCSections = _previousBirths;
                              }
                            }),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Previous C-sections',
                            style: GoogleFonts.inter(
                              fontSize: 13.5,
                              color: palette.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          _PillChoiceRow<int>(
                            options: const [
                              (0, 'None'),
                              (1, '1 prior'),
                              (2, '2+ prior'),
                            ],
                            selected:
                                _priorCSections >= 2 ? 2 : _priorCSections,
                            onSelected: (val) => setState(() {
                              _priorCSections = val;
                              if (_previousBirths < val) {
                                _previousBirths = val;
                              }
                            }),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 14),

                    // 3. Vitals & Labs
                    _SectionCard(
                      title: 'Current vitals & glucose',
                      subtitle: 'Latest blood pressure and fasting sugar',
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Systolic BP',
                                      style: GoogleFonts.inter(
                                        fontSize: 13,
                                        color: palette.textSecondary,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    TextFormField(
                                      controller: _systolicController,
                                      keyboardType: TextInputType.number,
                                      inputFormatters: [
                                        FilteringTextInputFormatter.digitsOnly,
                                      ],
                                      style: GoogleFonts.inter(
                                        fontSize: 15,
                                        color: palette.textPrimary,
                                      ),
                                      decoration:
                                          _numericDecoration(palette, 'mmHg'),
                                      validator: (v) {
                                        final n = int.tryParse(v ?? '');
                                        if (n == null || n < 70 || n > 230) {
                                          return '70–230';
                                        }
                                        return null;
                                      },
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Diastolic BP',
                                      style: GoogleFonts.inter(
                                        fontSize: 13,
                                        color: palette.textSecondary,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    TextFormField(
                                      controller: _diastolicController,
                                      keyboardType: TextInputType.number,
                                      inputFormatters: [
                                        FilteringTextInputFormatter.digitsOnly,
                                      ],
                                      style: GoogleFonts.inter(
                                        fontSize: 15,
                                        color: palette.textPrimary,
                                      ),
                                      decoration:
                                          _numericDecoration(palette, 'mmHg'),
                                      validator: (v) {
                                        final n = int.tryParse(v ?? '');
                                        if (n == null || n < 40 || n > 150) {
                                          return '40–150';
                                        }
                                        return null;
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Fasting blood sugar',
                                style: GoogleFonts.inter(
                                  fontSize: 13,
                                  color: palette.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 6),
                              TextFormField(
                                controller: _sugarController,
                                keyboardType: TextInputType.number,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                ],
                                style: GoogleFonts.inter(
                                  fontSize: 15,
                                  color: palette.textPrimary,
                                ),
                                decoration:
                                    _numericDecoration(palette, 'mg/dL'),
                                validator: (v) {
                                  final n = int.tryParse(v ?? '');
                                  if (n == null || n < 45 || n > 350) {
                                    return 'Enter 45–350 mg/dL';
                                  }
                                  return null;
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 14),

                    // 4. Fetal Presentation
                    _SectionCard(
                      title: 'Fetal presentation',
                      subtitle: 'Baby’s position from your most recent scan',
                      child: Column(
                        children: FetalPresentation.values.map((item) {
                          final selected = _presentation == item;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: GestureDetector(
                              onTap: () => setState(() => _presentation = item),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 180),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 13,
                                ),
                                decoration: BoxDecoration(
                                  color: selected
                                      ? (palette.isDark
                                          ? const Color(0xFF282038)
                                          : palette.fieldFill)
                                      : palette.surface,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: selected
                                        ? palette.brandPurple
                                        : palette.border,
                                    width: selected ? 1.5 : 1.0,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            item.label,
                                            style: GoogleFonts.inter(
                                              fontSize: 14.5,
                                              fontWeight: FontWeight.w500,
                                              color: palette.textPrimary,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            item.subtitle,
                                            style: GoogleFonts.inter(
                                              fontSize: 12.5,
                                              color: palette.textSecondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    _CheckCircle(selected: selected),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),

                    const SizedBox(height: 14),

                    // 5. Clinical Risk Factors
                    _SectionCard(
                      title: 'Additional obstetric factors',
                      subtitle:
                          'Select any clinician-noted findings (leave unchecked if none)',
                      child: Column(
                        children: kClinicalRiskFactors.map((risk) {
                          final selected = _selectedRisks.contains(risk.id);
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: GestureDetector(
                              onTap: () => _toggleRisk(risk.id),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 180),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 12,
                                ),
                                decoration: BoxDecoration(
                                  color: selected
                                      ? (palette.isDark
                                          ? const Color(0xFF282038)
                                          : palette.fieldFill)
                                      : palette.surface,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: selected
                                        ? palette.brandPurple
                                        : palette.border,
                                    width: selected ? 1.5 : 1.0,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            risk.label,
                                            style: GoogleFonts.inter(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w500,
                                              color: palette.textPrimary,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            risk.subtitle,
                                            style: GoogleFonts.inter(
                                              fontSize: 12,
                                              color: palette.textSecondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    _CheckCircle(selected: selected),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),

                    const SizedBox(height: 22),
                    SizedBox(
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _onEvaluate,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: palette.brandPurple,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: const StadiumBorder(),
                        ),
                        child: Text(
                          'Get delivery second opinion',
                          style: GoogleFonts.inter(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w500,
                            letterSpacing: 0.1,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.subtitle,
    required this.child,
    this.trailing,
  });

  final String title;
  final String subtitle;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: palette.border),
        boxShadow: [
          BoxShadow(
            color: palette.subtleShadow,
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: GoogleFonts.outfit(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: palette.textPrimary,
                    letterSpacing: -0.3,
                  ),
                ),
              ),
              ?trailing,
            ],
          ),
          const SizedBox(height: 3),
          Text(
            subtitle,
            style: GoogleFonts.inter(
              fontSize: 12.5,
              color: palette.textSecondary,
            ),
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}

class _StepperRow extends StatelessWidget {
  const _StepperRow({
    required this.label,
    required this.valueText,
    required this.onDecrement,
    required this.onIncrement,
  });

  final String label;
  final String valueText;
  final VoidCallback? onDecrement;
  final VoidCallback? onIncrement;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 14,
              color: palette.textMid,
            ),
          ),
        ),
        _RoundStepButton(
          icon: Icons.remove_rounded,
          onTap: onDecrement,
        ),
        SizedBox(
          width: 106,
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                valueText,
                maxLines: 1,
                softWrap: false,
                textAlign: TextAlign.center,
                style: GoogleFonts.outfit(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: palette.textPrimary,
                ),
              ),
            ),
          ),
        ),
        _RoundStepButton(
          icon: Icons.add_rounded,
          onTap: onIncrement,
        ),
      ],
    );
  }
}

class _RoundStepButton extends StatelessWidget {
  const _RoundStepButton({
    required this.icon,
    required this.onTap,
  });

  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: palette.softSurface,
          shape: BoxShape.circle,
          border: Border.all(color: palette.border),
        ),
        child: Icon(
          icon,
          size: 17,
          color: onTap == null
              ? palette.textSecondary.withValues(alpha: 0.35)
              : palette.textPrimary,
        ),
      ),
    );
  }
}

class _PillChoiceRow<T> extends StatelessWidget {
  const _PillChoiceRow({
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  final List<(T, String)> options;
  final T selected;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: palette.softSurface,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: options.map((entry) {
          final isSelected = entry.$1 == selected;
          return Expanded(
            child: GestureDetector(
              onTap: () => onSelected(entry.$1),
              behavior: HitTestBehavior.opaque,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(vertical: 9),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isSelected ? palette.surface : Colors.transparent,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: palette.subtleShadow,
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : null,
                ),
                child: Text(
                  entry.$2,
                  style: GoogleFonts.inter(
                    fontSize: 12.5,
                    fontWeight: isSelected ? FontWeight.w500 : FontWeight.w400,
                    color:
                        isSelected ? palette.textPrimary : palette.textSecondary,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _CheckCircle extends StatelessWidget {
  const _CheckCircle({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        color: selected ? palette.brandPurple : Colors.transparent,
        shape: BoxShape.circle,
        border: Border.all(
          color: selected ? palette.brandPurple : palette.border,
          width: 1.5,
        ),
      ),
      child: selected
          ? const Icon(Icons.check_rounded, size: 14, color: Colors.white)
          : null,
    );
  }
}
