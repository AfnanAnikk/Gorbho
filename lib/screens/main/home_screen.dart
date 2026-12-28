import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../models/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/onboarding_chrome.dart';
import 'delivery_result_screen.dart';

/// Primary post-login Pregnancy & Delivery Plan Dashboard.
class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.onSelectTab,
  });

  final ValueChanged<int> onSelectTab;

  static const List<String> _moods = [
    'Calm',
    'Energized',
    'Tired',
    'Anxious',
    'Achy',
  ];

  String _weeklyMilestone(int week) {
    if (week <= 13) {
      return 'Foundational organ development is underway — prioritize folate, hydration, and gentle rest.';
    }
    if (week <= 24) {
      return 'Baby’s movements are becoming more distinct and steady sleep-wake cycles are forming.';
    }
    if (week <= 31) {
      return 'Rapid brain and lung maturation — regular BP, glucose, and kick checks keep you informed.';
    }
    if (week <= 36) {
      return 'Baby is settling into delivery position — a great window to review your delivery second opinion.';
    }
    return 'Full-term window — keep your hospital bag ready and watch for steady labor contractions.';
  }

  String _moodTip(String mood) {
    return switch (mood) {
      'Calm' => 'Wonderful — gentle walks and steady hydration help maintain your rhythm today.',
      'Energized' => 'Great energy today — pace yourself with light stretches and nourishing snacks.',
      'Tired' => 'Growing a baby takes real work — elevate your feet and rest on your left side.',
      'Anxious' => 'Try 4-7-8 slow belly breaths and jot down any questions for your next OB visit.',
      _ => 'Warm bath or a supportive pillow behind your lower back can ease pelvic tension.',
    };
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final state = AppState.instance;
        final firstName = state.fullName.trim().split(RegExp(r'\s+')).first;
        final prediction = state.latestPrediction;
        final bp = state.latestBp;
        final sugar = state.latestSugar;
        final completedPrep =
            state.checklist.where((c) => c.completed).length;
        final totalPrep = state.checklist.length;
        final weekProgress = (state.gestationalWeek / 40.0).clamp(0.05, 1.0);

        return Scaffold(
          backgroundColor: palette.background,
          body: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Top signature purple gradient header + Pregnancy Week card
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
                      stops: const [0.0, 0.72, 1.0],
                    ),
                  ),
                  child: SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Hello, $firstName',
                                      style: GoogleFonts.outfit(
                                        fontSize: 27,
                                        fontWeight: FontWeight.w700,
                                        color: palette.textPrimary,
                                        letterSpacing: -0.6,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${state.trimesterLabel} · ${state.weeksRemaining} wks to due window',
                                      style: GoogleFonts.inter(
                                        fontSize: 13.5,
                                        color: palette.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              GestureDetector(
                                onTap: () => onSelectTab(4),
                                child: Container(
                                  width: 44,
                                  height: 44,
                                  padding: const EdgeInsets.all(5),
                                  decoration: BoxDecoration(
                                    color: palette.brandPurple,
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: palette.brandPurple
                                            .withValues(alpha: 0.28),
                                        blurRadius: 12,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: Image.asset(
                                    'assets/images/Gorbho_Logo2.png',
                                    fit: BoxFit.contain,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),

                          // Pregnancy Week Progress Card
                          Container(
                            padding: const EdgeInsets.all(18),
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
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: 48,
                                      height: 48,
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: palette.isDark
                                            ? const Color(0xFFF3E8F9)
                                                .withValues(alpha: 0.18)
                                            : const Color(0xFFF3E8F9),
                                        shape: BoxShape.circle,
                                      ),
                                      child: Image.asset(
                                        'assets/images/goals/track_pregnancy.png',
                                        fit: BoxFit.contain,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Week ${state.gestationalWeek} of 40',
                                            style: GoogleFonts.outfit(
                                              fontSize: 21,
                                              fontWeight: FontWeight.w700,
                                              color: palette.textPrimary,
                                              letterSpacing: -0.4,
                                            ),
                                          ),
                                          Text(
                                            '${(weekProgress * 100).round()}% through pregnancy journey',
                                            style: GoogleFonts.inter(
                                              fontSize: 12.5,
                                              color: palette.textSecondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    _MiniWeekStep(
                                      icon: Icons.remove_rounded,
                                      onTap: state.gestationalWeek > 4
                                          ? () => state.updateProfile(
                                                gestationalWeek:
                                                    state.gestationalWeek - 1,
                                              )
                                          : null,
                                    ),
                                    const SizedBox(width: 6),
                                    _MiniWeekStep(
                                      icon: Icons.add_rounded,
                                      onTap: state.gestationalWeek < 42
                                          ? () => state.updateProfile(
                                                gestationalWeek:
                                                    state.gestationalWeek + 1,
                                              )
                                          : null,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 14),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(6),
                                  child: LinearProgressIndicator(
                                    value: weekProgress,
                                    minHeight: 7,
                                    backgroundColor: palette.softSurface,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      palette.brandPurple,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  _weeklyMilestone(state.gestationalWeek),
                                  style: GoogleFonts.inter(
                                    fontSize: 13,
                                    color: palette.textSecondary,
                                    height: 1.45,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Featured Delivery Plan Second-Opinion Card
                      if (prediction != null)
                        Container(
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: palette.isDark
                                ? const Color(0xFF221B30)
                                : palette.fieldFill,
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(
                              color:
                                  palette.brandPurple.withValues(alpha: 0.55),
                              width: 1.3,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: palette.brandPurple
                                    .withValues(alpha: 0.10),
                                blurRadius: 14,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 52,
                                    height: 52,
                                    padding: const EdgeInsets.all(9),
                                    decoration: BoxDecoration(
                                      color: palette.isDark
                                          ? const Color(0xFFEDE4F8)
                                              .withValues(alpha: 0.18)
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
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Delivery Plan Second Opinion',
                                          style: GoogleFonts.inter(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w500,
                                            color: palette.linkPurple,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          prediction.headline,
                                          style: GoogleFonts.outfit(
                                            fontSize: 18,
                                            fontWeight: FontWeight.w700,
                                            color: palette.textPrimary,
                                            height: 1.2,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Flexible(
                                    child: Text(
                                      'Normal ${prediction.normalPercent}%',
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.inter(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: palette.textPrimary,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Flexible(
                                    child: Text(
                                      'C-Section ${prediction.cSectionPercent}%',
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.inter(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w500,
                                        color: palette.textSecondary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 7),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(6),
                                child: SizedBox(
                                  height: 8,
                                  child: Row(
                                    children: [
                                      Expanded(
                                        flex: prediction.normalPercent
                                            .clamp(1, 99),
                                        child: Container(
                                          color: palette.brandPurple,
                                        ),
                                      ),
                                      const SizedBox(width: 2),
                                      Expanded(
                                        flex: prediction.cSectionPercent
                                            .clamp(1, 99),
                                        child: Container(
                                          color: palette.brandPurple
                                              .withValues(alpha: 0.28),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              Row(
                                children: [
                                  Expanded(
                                    child: OutlinedButton(
                                      onPressed: () => onSelectTab(1),
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: palette.textPrimary,
                                        backgroundColor: palette.surface,
                                        side: BorderSide(color: palette.border),
                                        shape: const StadiumBorder(),
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 11,
                                        ),
                                      ),
                                      child: Text(
                                        'Update inputs',
                                        style: GoogleFonts.inter(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: ElevatedButton(
                                      onPressed: () {
                                        Navigator.of(context).push(
                                          buildOnboardingRoute(
                                            DeliveryResultScreen(
                                              result: prediction,
                                            ),
                                          ),
                                        );
                                      },
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: palette.brandPurple,
                                        foregroundColor: Colors.white,
                                        elevation: 0,
                                        shape: const StadiumBorder(),
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 11,
                                        ),
                                      ),
                                      child: Text(
                                        'View report',
                                        style: GoogleFonts.inter(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              'Maternal vitals snapshot',
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.outfit(
                                fontSize: 19,
                                fontWeight: FontWeight.w700,
                                color: palette.textPrimary,
                                letterSpacing: -0.3,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          GestureDetector(
                            onTap: () => onSelectTab(2),
                            child: Text(
                              'Log reading',
                              style: GoogleFonts.inter(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: palette.linkPurple,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // 2x2 Snapshot Grid
                      Row(
                        children: [
                          Expanded(
                            child: _MetricTile(
                              title: 'Blood Pressure',
                              value: '${bp.systolic}/${bp.diastolic}',
                              unitOrStatus: 'mmHg · ${bp.statusLabel}',
                              assetPath: 'assets/images/goals/vitals_labs.png',
                              iconBg: const Color(0xFFFDEBF1),
                              onTap: () => onSelectTab(2),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _MetricTile(
                              title: 'Blood Sugar',
                              value: '${sugar.mgDl} mg/dL',
                              unitOrStatus:
                                  '${sugar.contextLabel} · ${sugar.statusLabel}',
                              assetPath: 'assets/images/goals/vitals_labs.png',
                              iconBg: const Color(0xFFEEEAF9),
                              onTap: () => onSelectTab(2),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _MetricTile(
                              title: 'Weight & BMI',
                              value: state
                                  .formatWeight(state.onboarding.weightKg),
                              unitOrStatus:
                                  'BMI ${state.bmi.toStringAsFixed(1)}',
                              assetPath:
                                  'assets/images/goals/manage_weight.png',
                              iconBg: const Color(0xFFEAF3FC),
                              onTap: () => onSelectTab(2),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _MetricTile(
                              title: 'Baby Kicks',
                              value: '${state.todayKickCount} today',
                              unitOrStatus: 'Tap +1 to log kick',
                              assetPath:
                                  'assets/images/goals/prepare_birth.png',
                              iconBg: const Color(0xFFE9F5EC),
                              onTap: () => onSelectTab(2),
                              quickActionLabel: '+1',
                              onQuickAction: state.incrementKickCount,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),

                      // Daily Well-being Check-in Card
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
                                Container(
                                  width: 44,
                                  height: 44,
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: palette.isDark
                                        ? const Color(0xFFFFF1E6)
                                            .withValues(alpha: 0.18)
                                        : const Color(0xFFFFF1E6),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Image.asset(
                                    'assets/images/goals/well_being.png',
                                    fit: BoxFit.contain,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'How are you feeling today?',
                                        style: GoogleFonts.outfit(
                                          fontSize: 17,
                                          fontWeight: FontWeight.w600,
                                          color: palette.textPrimary,
                                        ),
                                      ),
                                      Text(
                                        'Daily maternal well-being check-in',
                                        style: GoogleFonts.inter(
                                          fontSize: 12.5,
                                          color: palette.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: _moods.map((mood) {
                                final selected = state.todayMood == mood;
                                return GestureDetector(
                                  onTap: () => state.setTodayMood(mood),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 180),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 13,
                                      vertical: 7,
                                    ),
                                    decoration: BoxDecoration(
                                      color: selected
                                          ? palette.brandPurple
                                          : palette.softSurface,
                                      borderRadius: BorderRadius.circular(18),
                                    ),
                                    child: Text(
                                      mood,
                                      style: GoogleFonts.inter(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w500,
                                        color: selected
                                            ? Colors.white
                                            : palette.textMid,
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              _moodTip(state.todayMood),
                              style: GoogleFonts.inter(
                                fontSize: 13,
                                color: palette.textSecondary,
                                height: 1.45,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 14),

                      // Birth Prep Checklist Quick Card
                      GestureDetector(
                        onTap: () => onSelectTab(3),
                        child: Container(
                          padding: const EdgeInsets.all(16),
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
                          child: Row(
                            children: [
                              Container(
                                width: 46,
                                height: 46,
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: palette.isDark
                                      ? const Color(0xFFEEEAF9)
                                          .withValues(alpha: 0.18)
                                      : const Color(0xFFEEEAF9),
                                  shape: BoxShape.circle,
                                ),
                                child: Image.asset(
                                  'assets/images/goals/prepare_birth.png',
                                  fit: BoxFit.contain,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Birth plan & hospital bag',
                                      style: GoogleFonts.inter(
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.w500,
                                        color: palette.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '$completedPrep of $totalPrep items ready · Tap to review',
                                      style: GoogleFonts.inter(
                                        fontSize: 12.5,
                                        color: palette.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Icon(
                                Icons.chevron_right_rounded,
                                color: palette.textSecondary,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _MiniWeekStep extends StatelessWidget {
  const _MiniWeekStep({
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
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: palette.softSurface,
          shape: BoxShape.circle,
          border: Border.all(color: palette.border),
        ),
        child: Icon(
          icon,
          size: 16,
          color: onTap == null
              ? palette.textSecondary.withValues(alpha: 0.35)
              : palette.textPrimary,
        ),
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.title,
    required this.value,
    required this.unitOrStatus,
    required this.assetPath,
    required this.iconBg,
    required this.onTap,
    this.quickActionLabel,
    this.onQuickAction,
  });

  final String title;
  final String value;
  final String unitOrStatus;
  final String assetPath;
  final Color iconBg;
  final VoidCallback onTap;
  final String? quickActionLabel;
  final VoidCallback? onQuickAction;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(15),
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
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 38,
                  height: 38,
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: palette.isDark
                        ? iconBg.withValues(alpha: 0.18)
                        : iconBg,
                    shape: BoxShape.circle,
                  ),
                  child: Image.asset(assetPath, fit: BoxFit.contain),
                ),
                if (quickActionLabel != null && onQuickAction != null)
                  GestureDetector(
                    onTap: onQuickAction,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: palette.brandPurple,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        quickActionLabel!,
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: GoogleFonts.inter(
                fontSize: 12.5,
                color: palette.textSecondary,
              ),
            ),
            const SizedBox(height: 3),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                maxLines: 1,
                softWrap: false,
                style: GoogleFonts.outfit(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: palette.textPrimary,
                  letterSpacing: -0.3,
                ),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              unitOrStatus,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.inter(
                fontSize: 11.5,
                color: palette.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
