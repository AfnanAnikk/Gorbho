import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/app_theme.dart';

/// Detailed Privacy Commitment & Clinical Disclaimer screen matching the Gorbho palette.
class PrivacyNoticeScreen extends StatelessWidget {
  const PrivacyNoticeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final overlay = palette.isDark
        ? SystemUiOverlayStyle.light
        : SystemUiOverlayStyle.dark;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlay,
      child: Scaffold(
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
                  padding: const EdgeInsets.fromLTRB(8, 6, 16, 14),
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
                        child: Text(
                          'Privacy & Medical Notice',
                          style: GoogleFonts.outfit(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: palette.textPrimary,
                            letterSpacing: -0.4,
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
                padding: const EdgeInsets.fromLTRB(20, 6, 20, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _NoticeSectionCard(
                      icon: Icons.lock_outline_rounded,
                      iconBg: const Color(0xFFEDE4F8),
                      title: 'Your maternal health data stays yours',
                      body:
                          'Gorbho is built around privacy-first maternal care. Your onboarding profile, blood pressure, blood glucose, weight logs, and delivery-plan assessments stay under your control and are never sold or shared with advertisers.',
                    ),
                    const SizedBox(height: 14),
                    _NoticeSectionCard(
                      icon: Icons.insights_rounded,
                      iconBg: const Color(0xFFEAF3FC),
                      title: 'How the Delivery Plan Second Opinion works',
                      body:
                          'Our delivery-mode model evaluates recognized obstetric indicators — including fetal presentation, prior cesarean history, parity, maternal blood pressure, glucose, age, BMI, and placental or growth factors — to estimate how closely your profile aligns with a normal vaginal birth vs. a planned C-section.',
                    ),
                    const SizedBox(height: 14),
                    _NoticeSectionCard(
                      icon: Icons.medical_information_outlined,
                      iconBg: const Color(0xFFFDEBF1),
                      title: 'Educational decision support — not a diagnosis',
                      body:
                          'Gorbho provides informational second-opinion insights to help you prepare informed questions for your obstetrician or midwife. It does not replace physical examination, fetal cardiotocography (CTG), ultrasound, or clinical judgment.',
                    ),
                    const SizedBox(height: 14),
                    _NoticeSectionCard(
                      icon: Icons.emergency_outlined,
                      iconBg: const Color(0xFFFFF1E6),
                      title: 'When to seek urgent obstetric care',
                      body:
                          'Contact your doctor or emergency maternity unit immediately if you experience vaginal bleeding, fluid leakage, severe headache or blurred vision, BP >= 140/90 mmHg with symptoms, regular painful contractions before 37 weeks, or noticeably reduced baby movements.',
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

class _NoticeSectionCard extends StatelessWidget {
  const _NoticeSectionCard({
    required this.icon,
    required this.iconBg,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final Color iconBg;
  final String title;
  final String body;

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
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: palette.isDark
                      ? iconBg.withValues(alpha: 0.18)
                      : iconBg,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  size: 20,
                  color: palette.brandPurple,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: GoogleFonts.outfit(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: palette.textPrimary,
                    letterSpacing: -0.2,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            body,
            style: GoogleFonts.inter(
              fontSize: 13.5,
              fontWeight: FontWeight.w400,
              color: palette.textSecondary,
              height: 1.52,
            ),
          ),
        ],
      ),
    );
  }
}
