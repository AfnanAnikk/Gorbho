import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../models/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/onboarding_chrome.dart';

/// Tracks Blood Pressure, Blood Sugar, Maternal Weight/BMI, and Baby Movements.
class VitalsTrackerScreen extends StatefulWidget {
  const VitalsTrackerScreen({
    super.key,
    this.initialTab = 0,
  });

  final int initialTab;

  @override
  State<VitalsTrackerScreen> createState() => _VitalsTrackerScreenState();
}

class _VitalsTrackerScreenState extends State<VitalsTrackerScreen> {
  late int _tabIndex;

  @override
  void initState() {
    super.initState();
    _tabIndex = widget.initialTab.clamp(0, 2);
  }

  String _formatWhen(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 2) return 'Just now';
    if (diff.inHours < 1) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays == 1) return 'Yesterday';
    return '${diff.inDays}d ago';
  }

  void _openLogBpSheet() {
    final state = AppState.instance;
    final sysCtrl = TextEditingController(text: '${state.latestBp.systolic}');
    final diaCtrl = TextEditingController(text: '${state.latestBp.diastolic}');
    final noteCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) {
        final palette = AppPalette.of(sheetCtx);
        final bottomInset = MediaQuery.viewInsetsOf(sheetCtx).bottom;
        final bottomPad = MediaQuery.paddingOf(sheetCtx).bottom;

        return Container(
          padding: EdgeInsets.fromLTRB(
            24,
            20,
            24,
            24 + bottomInset + bottomPad,
          ),
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: palette.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  'Log blood pressure',
                  style: GoogleFonts.outfit(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: palette.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Rest quietly for 5 minutes before measuring.',
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    color: palette.textSecondary,
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: _SheetField(
                        controller: sysCtrl,
                        label: 'Systolic',
                        hint: '118',
                        suffix: 'mmHg',
                        digitsOnly: true,
                        validator: (v) {
                          final n = int.tryParse(v ?? '');
                          if (n == null || n < 70 || n > 230) return '70–230';
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _SheetField(
                        controller: diaCtrl,
                        label: 'Diastolic',
                        hint: '76',
                        suffix: 'mmHg',
                        digitsOnly: true,
                        validator: (v) {
                          final n = int.tryParse(v ?? '');
                          if (n == null || n < 40 || n > 150) return '40–150';
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _SheetField(
                  controller: noteCtrl,
                  label: 'Optional note',
                  hint: 'e.g. Morning rest',
                ),
                const SizedBox(height: 20),
                SizedBox(
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () {
                      if (!(formKey.currentState?.validate() ?? false)) return;
                      state.addBpLog(
                        systolic: int.parse(sysCtrl.text.trim()),
                        diastolic: int.parse(diaCtrl.text.trim()),
                        note: noteCtrl.text.trim().isEmpty
                            ? null
                            : noteCtrl.text.trim(),
                      );
                      Navigator.of(sheetCtx).pop();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: palette.brandPurple,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: const StadiumBorder(),
                    ),
                    child: Text(
                      'Save reading',
                      style: GoogleFonts.inter(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _openLogSugarSheet() {
    final state = AppState.instance;
    final mgCtrl = TextEditingController(text: '${state.latestSugar.mgDl}');
    final formKey = GlobalKey<FormState>();
    String contextLabel = 'Fasting';

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            final palette = AppPalette.of(ctx);
            final bottomInset = MediaQuery.viewInsetsOf(ctx).bottom;
            final bottomPad = MediaQuery.paddingOf(ctx).bottom;

            return Container(
              padding: EdgeInsets.fromLTRB(
                24,
                20,
                24,
                24 + bottomInset + bottomPad,
              ),
              decoration: BoxDecoration(
                color: palette.surface,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(28)),
              ),
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: palette.border,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'Log blood sugar',
                      style: GoogleFonts.outfit(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: palette.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 14),
                    _SegmentedBar(
                      labels: const ['Fasting', 'Post-meal'],
                      selectedIndex: contextLabel == 'Fasting' ? 0 : 1,
                      onChanged: (idx) => setSheetState(
                        () => contextLabel = idx == 0 ? 'Fasting' : 'Post-meal',
                      ),
                    ),
                    const SizedBox(height: 16),
                    _SheetField(
                      controller: mgCtrl,
                      label: 'Blood glucose',
                      hint: contextLabel == 'Fasting' ? '90' : '120',
                      suffix: 'mg/dL',
                      digitsOnly: true,
                      validator: (v) {
                        final n = int.tryParse(v ?? '');
                        if (n == null || n < 45 || n > 380) {
                          return 'Enter 45–380 mg/dL';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      height: 48,
                      child: ElevatedButton(
                        onPressed: () {
                          if (!(formKey.currentState?.validate() ?? false)) {
                            return;
                          }
                          state.addSugarLog(
                            mgDl: int.parse(mgCtrl.text.trim()),
                            contextLabel: contextLabel,
                          );
                          Navigator.of(ctx).pop();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: palette.brandPurple,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: const StadiumBorder(),
                        ),
                        child: Text(
                          'Save glucose reading',
                          style: GoogleFonts.inter(
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _openLogWeightSheet() {
    final state = AppState.instance;
    final isMetric = state.onboarding.useMetric;
    final initialVal = isMetric
        ? state.onboarding.weightKg
        : state.onboarding.weightKg * 2.20462;
    final weightCtrl =
        TextEditingController(text: initialVal.toStringAsFixed(1));
    final formKey = GlobalKey<FormState>();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) {
        final palette = AppPalette.of(sheetCtx);
        final bottomInset = MediaQuery.viewInsetsOf(sheetCtx).bottom;
        final bottomPad = MediaQuery.paddingOf(sheetCtx).bottom;

        return Container(
          padding: EdgeInsets.fromLTRB(
            24,
            20,
            24,
            24 + bottomInset + bottomPad,
          ),
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: palette.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  'Log weight (Week ${state.gestationalWeek})',
                  style: GoogleFonts.outfit(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: palette.textPrimary,
                  ),
                ),
                const SizedBox(height: 16),
                _SheetField(
                  controller: weightCtrl,
                  label: 'Current weight',
                  hint: isMetric ? '62.0' : '136.7',
                  suffix: isMetric ? 'kg' : 'lbs',
                  decimal: true,
                  validator: (v) {
                    final n = double.tryParse(v ?? '');
                    if (n == null) return 'Enter a valid number';
                    final kg = isMetric ? n : n / 2.20462;
                    if (kg < 30 || kg > 180) return 'Out of range';
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                SizedBox(
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () {
                      if (!(formKey.currentState?.validate() ?? false)) return;
                      final entered = double.parse(weightCtrl.text.trim());
                      final kg = isMetric ? entered : entered / 2.20462;
                      state.addWeightLog(kg);
                      Navigator.of(sheetCtx).pop();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: palette.brandPurple,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: const StadiumBorder(),
                    ),
                    child: Text(
                      'Save weight',
                      style: GoogleFonts.inter(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final state = AppState.instance;

        return Scaffold(
          backgroundColor: palette.background,
          body: Column(
            children: [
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
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 46,
                              height: 46,
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: palette.isDark
                                    ? const Color(0xFFFDEBF1)
                                        .withValues(alpha: 0.18)
                                    : const Color(0xFFFDEBF1),
                                shape: BoxShape.circle,
                              ),
                              child: Image.asset(
                                'assets/images/goals/vitals_labs.png',
                                fit: BoxFit.contain,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Vitals & Health',
                                    style: GoogleFonts.outfit(
                                      fontSize: 24,
                                      fontWeight: FontWeight.w700,
                                      color: palette.textPrimary,
                                      letterSpacing: -0.5,
                                    ),
                                  ),
                                  Text(
                                    'Monitor BP, glucose, weight & baby kicks',
                                    style: GoogleFonts.inter(
                                      fontSize: 13,
                                      color: palette.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        _SegmentedBar(
                          labels: const [
                            'BP & Sugar',
                            'Weight & BMI',
                            'Kick Counter',
                          ],
                          selectedIndex: _tabIndex,
                          onChanged: (idx) => setState(() => _tabIndex = idx),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                  child: switch (_tabIndex) {
                    0 => _buildBpAndSugar(palette, state),
                    1 => _buildWeightTab(palette, state),
                    _ => _buildKickTab(palette, state),
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBpAndSugar(AppPalette palette, AppState state) {
    final bp = state.latestBp;
    final sugar = state.latestSugar;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Blood Pressure hero card
        Container(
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
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Blood Pressure',
                          style: GoogleFonts.inter(
                            fontSize: 13.5,
                            color: palette.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Flexible(
                              child: Text(
                                '${bp.systolic}/${bp.diastolic}',
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.outfit(
                                  fontSize: 30,
                                  fontWeight: FontWeight.w700,
                                  color: palette.textPrimary,
                                  letterSpacing: -0.5,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'mmHg',
                              style: GoogleFonts.inter(
                                fontSize: 13,
                                color: palette.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: _openLogBpSheet,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: palette.brandPurple,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      shape: const StadiumBorder(),
                    ),
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: Text(
                      'Log BP',
                      style: GoogleFonts.inter(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Divider(color: palette.border, height: 1),
              const SizedBox(height: 10),
              ...state.bpLogs.take(4).map(
                    (entry) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${entry.systolic}/${entry.diastolic} mmHg${entry.note != null ? ' · ${entry.note}' : ''}',
                              style: GoogleFonts.inter(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w500,
                                color: palette.textPrimary,
                              ),
                            ),
                          ),
                          _StatusPill(
                            label: entry.statusLabel,
                            highlighted: entry.isElevated,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            _formatWhen(entry.recordedAt),
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              color: palette.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // Blood Sugar card
        Container(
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
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Blood Sugar (${sugar.contextLabel})',
                          style: GoogleFonts.inter(
                            fontSize: 13.5,
                            color: palette.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Flexible(
                              child: Text(
                                '${sugar.mgDl}',
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.outfit(
                                  fontSize: 30,
                                  fontWeight: FontWeight.w700,
                                  color: palette.textPrimary,
                                  letterSpacing: -0.5,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'mg/dL',
                              style: GoogleFonts.inter(
                                fontSize: 13,
                                color: palette.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: _openLogSugarSheet,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: palette.brandPurple,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      shape: const StadiumBorder(),
                    ),
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: Text(
                      'Log Sugar',
                      style: GoogleFonts.inter(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Divider(color: palette.border, height: 1),
              const SizedBox(height: 10),
              ...state.sugarLogs.take(4).map(
                    (entry) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${entry.mgDl} mg/dL · ${entry.contextLabel}',
                              style: GoogleFonts.inter(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w500,
                                color: palette.textPrimary,
                              ),
                            ),
                          ),
                          _StatusPill(
                            label: entry.statusLabel,
                            highlighted: entry.statusLabel != 'In target',
                          ),
                          const SizedBox(width: 8),
                          Text(
                            _formatWhen(entry.recordedAt),
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              color: palette.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildWeightTab(AppPalette palette, AppState state) {
    final bmi = state.bmi;
    final bmiCategory = bmi < 18.5
        ? 'Underweight'
        : bmi < 25.0
            ? 'Healthy range'
            : bmi < 30.0
                ? 'Elevated range'
                : 'High BMI';

    final recentWeights = state.weightLogs.take(5).toList().reversed.toList();
    double minW = 999;
    double maxW = 0;
    for (final e in recentWeights) {
      if (e.weightKg < minW) minW = e.weightKg;
      if (e.weightKg > maxW) maxW = e.weightKg;
    }

    return Column(
      children: [
        UnitTogglePill(
          isMetric: state.onboarding.useMetric,
          onChanged: state.setUnitPreference,
        ),
        const SizedBox(height: 18),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
          decoration: BoxDecoration(
            color: palette.softSurface,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            children: [
              Text(
                state.formatWeight(state.onboarding.weightKg),
                style: GoogleFonts.outfit(
                  fontSize: 32,
                  fontWeight: FontWeight.w600,
                  color: palette.textPrimary,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Height ${state.formattedHeight} · BMI ${bmi.toStringAsFixed(1)} ($bmiCategory)',
                style: GoogleFonts.inter(
                  fontSize: 13.5,
                  color: palette.textSecondary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          width: double.infinity,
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
              Text(
                'Pregnancy weight progression',
                style: GoogleFonts.outfit(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: palette.textPrimary,
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 132,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: recentWeights.map((entry) {
                    final span = (maxW - minW).abs() < 0.2 ? 1.0 : maxW - minW;
                    final norm = ((entry.weightKg - minW) / span).clamp(0.0, 1.0);
                    final barHeight = 36 + (norm * 50);

                    return Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          state.formatWeight(entry.weightKg).split(' ').first,
                          style: GoogleFonts.inter(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w500,
                            color: palette.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          width: 34,
                          height: barHeight,
                          decoration: BoxDecoration(
                            color: palette.brandPurple,
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Wk ${entry.week}',
                          style: GoogleFonts.inter(
                            fontSize: 11.5,
                            color: palette.textSecondary,
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        OnboardingNextButton(
          label: 'Log current weight',
          width: 220,
          onPressed: _openLogWeightSheet,
        ),
      ],
    );
  }

  Widget _buildKickTab(AppPalette palette, AppState state) {
    final kicks = state.todayKickCount;
    final progress = (kicks / 10.0).clamp(0.0, 1.0);

    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 26),
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: palette.border),
            boxShadow: [
              BoxShadow(
                color: palette.subtleShadow,
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              SizedBox(
                width: 146,
                height: 146,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 146,
                      height: 146,
                      child: CircularProgressIndicator(
                        value: progress,
                        strokeWidth: 9,
                        backgroundColor: palette.softSurface,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          palette.brandPurple,
                        ),
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '$kicks',
                          style: GoogleFonts.outfit(
                            fontSize: 42,
                            fontWeight: FontWeight.w700,
                            color: palette.textPrimary,
                          ),
                        ),
                        Text(
                          'of 10 kicks',
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            color: palette.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              OnboardingNextButton(
                label: 'Record kick (+1)',
                width: 210,
                onPressed: state.incrementKickCount,
              ),
              const SizedBox(height: 10),
              TextButton(
                onPressed: kicks > 0 ? state.resetKickCount : null,
                style: TextButton.styleFrom(
                  foregroundColor: palette.textSecondary,
                ),
                child: Text(
                  'Reset today’s counter',
                  style: GoogleFonts.inter(fontSize: 13),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: palette.softSurface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: palette.border),
          ),
          child: Text(
            'Tip: Pick a quiet time after a meal when baby is usually active. Feeling 10 distinct kicks, flutters, or rolls within 2 hours is reassuring in the third trimester.',
            style: GoogleFonts.inter(
              fontSize: 13,
              color: palette.textSecondary,
              height: 1.48,
            ),
          ),
        ),
      ],
    );
  }
}

class _SegmentedBar extends StatelessWidget {
  const _SegmentedBar({
    required this.labels,
    required this.selectedIndex,
    required this.onChanged,
  });

  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return Container(
      height: 44,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: palette.softSurface,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: List.generate(labels.length, (i) {
          final selected = i == selectedIndex;
          return Expanded(
            child: GestureDetector(
              onTap: () => onChanged(i),
              behavior: HitTestBehavior.opaque,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOutCubic,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: selected ? palette.surface : Colors.transparent,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: selected
                      ? [
                          BoxShadow(
                            color: palette.subtleShadow,
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : null,
                ),
                child: Text(
                  labels[i],
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: selected ? FontWeight.w500 : FontWeight.w400,
                    color:
                        selected ? palette.textPrimary : palette.textSecondary,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({
    required this.label,
    required this.highlighted,
  });

  final String label;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final bg = highlighted
        ? const Color(0xFFFFF1E6)
        : const Color(0xFFE9F5EC);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: palette.isDark ? bg.withValues(alpha: 0.16) : bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: GoogleFonts.inter(
          fontSize: 11.5,
          fontWeight: FontWeight.w500,
          color: palette.textPrimary,
        ),
      ),
    );
  }
}

class _SheetField extends StatelessWidget {
  const _SheetField({
    required this.controller,
    required this.label,
    required this.hint,
    this.suffix,
    this.digitsOnly = false,
    this.decimal = false,
    this.validator,
  });

  final TextEditingController controller;
  final String label;
  final String hint;
  final String? suffix;
  final bool digitsOnly;
  final bool decimal;
  final String? Function(String?)? validator;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 13,
            color: palette.textSecondary,
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          keyboardType: decimal
              ? const TextInputType.numberWithOptions(decimal: true)
              : digitsOnly
                  ? TextInputType.number
                  : TextInputType.text,
          inputFormatters: digitsOnly
              ? [FilteringTextInputFormatter.digitsOnly]
              : null,
          validator: validator,
          style: GoogleFonts.inter(
            fontSize: 15,
            color: palette.textPrimary,
          ),
          decoration: InputDecoration(
            hintText: hint,
            suffixText: suffix,
            hintStyle: GoogleFonts.inter(
              fontSize: 14,
              color: palette.textSecondary.withValues(alpha: 0.45),
            ),
            filled: true,
            fillColor: palette.fieldFill,
            isDense: true,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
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
          ),
        ),
      ],
    );
  }
}
