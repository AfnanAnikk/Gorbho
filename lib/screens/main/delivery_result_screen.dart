import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../models/delivery_assessment.dart';
import '../../theme/app_theme.dart';
import '../../widgets/onboarding_chrome.dart';
import '../privacy_notice_screen.dart';

/// Explainable second-opinion report comparing Normal Delivery vs. C-Section fit.
class DeliveryResultScreen extends StatelessWidget {
  const DeliveryResultScreen({
    super.key,
    required this.result,
  });

  final DeliveryPredictionResult result;

  String _tierBadgeText(DeliveryOutlookTier tier) {
    return switch (tier) {
      DeliveryOutlookTier.normalLikely => 'Favorable for Normal Birth',
      DeliveryOutlookTier.balancedReview => 'Balanced · Clinician Review',
      DeliveryOutlookTier.cSectionLikely => 'Planned C-Section Consideration',
    };
  }

  Color _tierPastel(DeliveryOutlookTier tier) {
    return switch (tier) {
      DeliveryOutlookTier.normalLikely => const Color(0xFFE9F5EC),
      DeliveryOutlookTier.balancedReview => const Color(0xFFFFF1E6),
      DeliveryOutlookTier.cSectionLikely => const Color(0xFFEDE4F8),
    };
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final overlay = palette.isDark
        ? SystemUiOverlayStyle.light
        : SystemUiOverlayStyle.dark;
    final input = result.input;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlay,
      child: Scaffold(
        backgroundColor: palette.background,
        body: Column(
          children: [
            // Top gradient header matching Login / Privacy screens.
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
                  padding: const EdgeInsets.fromLTRB(8, 6, 16, 10),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.of(context).maybePop(),
                        icon: Icon(
                          Icons.arrow_back_rounded,
                          color: palette.textPrimary,
                          size: 24,
                        ),
                        splashRadius: 22,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Delivery Plan Outlook',
                              style: GoogleFonts.outfit(
                                fontSize: 23,
                                fontWeight: FontWeight.w700,
                                color: palette.textPrimary,
                                letterSpacing: -0.5,
                              ),
                            ),
                            Text(
                              'Week ${input.gestationalWeek} · Second-opinion clinical model',
                              style: GoogleFonts.inter(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w400,
                                color: palette.textSecondary,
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

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 6, 20, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Hero prediction summary card.
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: palette.surface,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                          color: palette.brandPurple.withValues(alpha: 0.45),
                          width: 1.2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: palette.brandPurple.withValues(alpha: 0.10),
                            blurRadius: 16,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 50,
                                height: 50,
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
                                child: Align(
                                  alignment: Alignment.centerLeft,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: palette.isDark
                                          ? _tierPastel(result.tier)
                                              .withValues(alpha: 0.16)
                                          : _tierPastel(result.tier),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      _tierBadgeText(result.tier),
                                      style: GoogleFonts.inter(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w500,
                                        color: palette.textPrimary,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            result.headline,
                            style: GoogleFonts.outfit(
                              fontSize: 24,
                              fontWeight: FontWeight.w700,
                              color: palette.textPrimary,
                              letterSpacing: -0.5,
                              height: 1.18,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            result.summary,
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              fontWeight: FontWeight.w400,
                              color: palette.textSecondary,
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 20),

                          // Dual probability tiles
                          Row(
                            children: [
                              Expanded(
                                child: _ProbabilityTile(
                                  label: 'Normal Delivery',
                                  percent: result.normalPercent,
                                  emphasized: result.normalPercent >=
                                      result.cSectionPercent,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _ProbabilityTile(
                                  label: 'C-Section Fit',
                                  percent: result.cSectionPercent,
                                  emphasized: result.cSectionPercent >
                                      result.normalPercent,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),

                          // Dual split ratio bar
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: SizedBox(
                              height: 10,
                              child: Row(
                                children: [
                                  Expanded(
                                    flex: result.normalPercent.clamp(1, 99),
                                    child: Container(
                                      color: result.normalPercent >=
                                              result.cSectionPercent
                                          ? palette.brandPurple
                                          : palette.brandPurple
                                              .withValues(alpha: 0.30),
                                    ),
                                  ),
                                  const SizedBox(width: 2),
                                  Expanded(
                                    flex: result.cSectionPercent.clamp(1, 99),
                                    child: Container(
                                      color: result.cSectionPercent >
                                              result.normalPercent
                                          ? palette.brandPurple
                                          : palette.brandPurple
                                              .withValues(alpha: 0.30),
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

                    // Snapshot chips of evaluated inputs
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: palette.softSurface,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _SnapshotChip(label: 'Age ${input.maternalAge}'),
                          _SnapshotChip(
                            label: 'BMI ${input.bmi.toStringAsFixed(1)}',
                          ),
                          _SnapshotChip(
                            label:
                                'BP ${input.systolicBp}/${input.diastolicBp}',
                          ),
                          _SnapshotChip(
                            label: 'Glucose ${input.fastingSugarMgDl} mg/dL',
                          ),
                          _SnapshotChip(label: input.presentation.label),
                          _SnapshotChip(
                            label: input.priorCSections == 0
                                ? 'No prior C-section'
                                : '${input.priorCSections} prior C-section',
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),
                    Text(
                      'Key clinical factors',
                      style: GoogleFonts.outfit(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: palette.textPrimary,
                        letterSpacing: -0.4,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'How each indicator in your profile influenced this estimate.',
                      style: GoogleFonts.inter(
                        fontSize: 13.5,
                        color: palette.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 12),

                    ...result.factors.map(
                      (factor) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _FactorCard(factor: factor),
                      ),
                    ),

                    const SizedBox(height: 16),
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
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: palette.isDark
                                      ? const Color(0xFFEEEAF9)
                                          .withValues(alpha: 0.18)
                                      : const Color(0xFFEEEAF9),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.chat_bubble_outline_rounded,
                                  size: 19,
                                  color: palette.brandPurple,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  'Questions for your OB-GYN',
                                  style: GoogleFonts.outfit(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                    color: palette.textPrimary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          ...result.doctorQuestions.map(
                            (q) => Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.only(top: 5),
                                    child: Icon(
                                      Icons.circle,
                                      size: 6,
                                      color: palette.brandPurple,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      q,
                                      style: GoogleFonts.inter(
                                        fontSize: 13.5,
                                        color: palette.textMid,
                                        height: 1.45,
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

                    const SizedBox(height: 14),

                    // Medical disclaimer card linking to full Privacy & Medical Notice
                    GestureDetector(
                      onTap: () {
                        Navigator.of(context).push(
                          buildOnboardingRoute(const PrivacyNoticeScreen()),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: palette.softSurface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: palette.border),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.info_outline_rounded,
                              size: 18,
                              color: palette.brandPurple,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Informational second opinion only — always confirm your delivery plan with a qualified obstetrician. Tap for full medical notice.',
                                style: GoogleFonts.inter(
                                  fontSize: 12.5,
                                  color: palette.textSecondary,
                                  height: 1.45,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 22),
                    Center(
                      child: OnboardingNextButton(
                        label: 'Adjust clinical inputs',
                        width: 220,
                        onPressed: () => Navigator.of(context).maybePop(),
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

class _ProbabilityTile extends StatelessWidget {
  const _ProbabilityTile({
    required this.label,
    required this.percent,
    required this.emphasized,
  });

  final String label;
  final int percent;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: emphasized
            ? (palette.isDark ? const Color(0xFF282038) : palette.fieldFill)
            : palette.softSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: emphasized ? palette.brandPurple : palette.border,
          width: emphasized ? 1.4 : 1.0,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$percent%',
            style: GoogleFonts.outfit(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: emphasized ? palette.brandPurple : palette.textPrimary,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: palette.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _SnapshotChip extends StatelessWidget {
  const _SnapshotChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: palette.border),
      ),
      child: Text(
        label,
        style: GoogleFonts.inter(
          fontSize: 12.5,
          fontWeight: FontWeight.w500,
          color: palette.textMid,
        ),
      ),
    );
  }
}

class _FactorCard extends StatelessWidget {
  const _FactorCard({required this.factor});

  final AssessmentFactor factor;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final circleColor = factor.isProtective
        ? const Color(0xFFE9F5EC)
        : const Color(0xFFFDEBF1);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: palette.border),
        boxShadow: [
          BoxShadow(
            color: palette.subtleShadow,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: palette.isDark
                  ? circleColor.withValues(alpha: 0.18)
                  : circleColor,
              shape: BoxShape.circle,
            ),
            child: Icon(
              factor.isProtective
                  ? Icons.check_rounded
                  : Icons.priority_high_rounded,
              size: 19,
              color: palette.brandPurple,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        factor.title,
                        style: GoogleFonts.inter(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w500,
                          color: palette.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: palette.softSurface,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        factor.impactLabel,
                        style: GoogleFonts.inter(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                          color: palette.linkPurple,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  factor.detail,
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                    color: palette.textSecondary,
                    height: 1.42,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
