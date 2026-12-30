import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../models/app_state.dart';
import '../../theme/app_theme.dart';
import '../privacy_notice_screen.dart';
import 'birth_prep_screen.dart';
import 'delivery_assessment_screen.dart';
import 'delivery_result_screen.dart';
import 'profile_screen.dart';
import 'vitals_tracker_screen.dart';

class _ToolItem {
  const _ToolItem({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.tint,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color tint;
  final void Function(BuildContext context) onTap;
}

/// Clean 2-column Tools hub housing Delivery Check, Vitals, Weight,
/// Kick Counter, Birth Prep, Questions, False-Alarm Guide, and Privacy Notice.
class ToolsScreen extends StatelessWidget {
  const ToolsScreen({super.key});

  static void _pushTool(
    BuildContext context, {
    required String title,
    required Widget page,
  }) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => _ToolDetailScaffold(
          title: title,
          child: page,
        ),
      ),
    );
  }

  static void _showQuestionsSheet(BuildContext context) {
    final palette = AppPalette.of(context);
    final prediction = AppState.instance.latestPrediction;
    final questions =
        (prediction != null && prediction.doctorQuestions.isNotEmpty)
            ? prediction.doctorQuestions
        : const [
            'Is this a strict medical indication for a C-section, or can we monitor safely for normal labor?',
            'If my ultrasound EFW looks large, could we factor in the ±9% scan margin of error?',
            'If fluid is borderline or there is a single cord loop, is baby’s heartbeat healthy right now?',
            'Can I consider a monitored trial of labor if I had one prior C-section?',
          ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: palette.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.56,
        minChildSize: 0.36,
        maxChildSize: 0.85,
        expand: false,
        builder: (context, controller) => ListView(
          controller: controller,
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 28),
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
              'Questions for your doctor',
              style: GoogleFonts.outfit(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: palette.textPrimary,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Calm, evidence-based questions to bring to your next appointment.',
              style: GoogleFonts.inter(
                fontSize: 14,
                color: palette.textSecondary,
              ),
            ),
            const SizedBox(height: 18),
            ...questions.asMap().entries.map(
                  (entry) => Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: palette.fieldFill,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: palette.border),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${entry.key + 1}.',
                          style: GoogleFonts.outfit(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: palette.brandPurple,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            entry.value,
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              height: 1.45,
                              color: palette.textPrimary,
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

  static void _showFalseAlarmGuideSheet(BuildContext context) {
    final palette = AppPalette.of(context);
    const legitimate = [
      'Placenta previa (covers cervix)',
      'Abnormal position (transverse / breech near term)',
      'Vertical or 2+ prior C-sections',
      'Major obstruction or large uterine fibroids',
      'Active genital herpes or confirmed fetal distress',
      'Vasa previa (vessels over cervix)',
    ];
    const borderline = [
      'Single cord loop around the neck',
      'Slightly low / borderline amniotic fluid',
      'Perceived large baby (ultrasound has wide error)',
      'One prior C-section (often eligible for monitored VBAC)',
      'Controlled GDM, mild BP, or age over 30',
      'A few days past 40 weeks',
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: palette.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.70,
        minChildSize: 0.45,
        maxChildSize: 0.92,
        expand: false,
        builder: (context, controller) => ListView(
          controller: controller,
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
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
              'Common delivery flags',
              style: GoogleFonts.outfit(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: palette.textPrimary,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Know which reasons genuinely require skipping labor vs. which are commonly over-cited.',
              style: GoogleFonts.inter(
                fontSize: 14,
                height: 1.45,
                color: palette.textSecondary,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Legitimate medical reasons',
              style: GoogleFonts.outfit(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: palette.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            ...legitimate.map(
              (item) => _GuideRow(
                text: item,
                color: const Color(0xFFD65A73),
                icon: CupertinoIcons.exclamationmark_circle,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Common borderline reasons',
              style: GoogleFonts.outfit(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: palette.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            ...borderline.map(
              (item) => _GuideRow(
                text: item,
                color: const Color(0xFF56A36D),
                icon: CupertinoIcons.info_circle,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    final tools = <_ToolItem>[
      _ToolItem(
        title: 'Delivery Report',
        subtitle: 'View latest outlook',
        icon: CupertinoIcons.doc_text_search,
        tint: const Color(0xFFA783D4),
        onTap: (ctx) {
          final result = AppState.instance.latestPrediction;
          if (result == null) {
            _pushTool(
              ctx,
              title: 'Delivery Check',
              page: const DeliveryAssessmentScreen(),
            );
          } else {
            _pushTool(
              ctx,
              title: 'Delivery Outlook',
              page: DeliveryResultScreen(result: result),
            );
          }
        },
      ),
      _ToolItem(
        title: 'False-Alarm Guide',
        subtitle: 'Borderline vs. strict',
        icon: CupertinoIcons.shield,
        tint: const Color(0xFF7D58B0),
        onTap: _showFalseAlarmGuideSheet,
      ),
      _ToolItem(
        title: 'Vitals Tracker',
        subtitle: 'BP, sugar & logs',
        icon: CupertinoIcons.heart,
        tint: const Color(0xFFD66A91),
        onTap: (ctx) => _pushTool(
          ctx,
          title: 'Vitals Tracker',
          page: const VitalsTrackerScreen(initialTab: 0),
        ),
      ),
      _ToolItem(
        title: 'My Weight',
        subtitle: 'Track weekly BMI',
        icon: CupertinoIcons.gauge,
        tint: const Color(0xFF5B93C9),
        onTap: (ctx) => _pushTool(
          ctx,
          title: 'Weight & BMI',
          page: const VitalsTrackerScreen(initialTab: 1),
        ),
      ),
      _ToolItem(
        title: 'Kick Counter',
        subtitle: 'Baby movements',
        icon: CupertinoIcons.waveform_path_ecg,
        tint: const Color(0xFF4F9DA6),
        onTap: (ctx) => _pushTool(
          ctx,
          title: 'Kick Counter',
          page: const VitalsTrackerScreen(initialTab: 2),
        ),
      ),
      _ToolItem(
        title: 'Birth Plan & Bag',
        subtitle: 'Checklists & prep',
        icon: CupertinoIcons.checkmark_square,
        tint: const Color(0xFF56A36D),
        onTap: (ctx) => _pushTool(
          ctx,
          title: 'Birth Prep & Care',
          page: const BirthPrepScreen(),
        ),
      ),
      _ToolItem(
        title: 'Questions',
        subtitle: 'Ask your doctor',
        icon: CupertinoIcons.question_circle,
        tint: const Color(0xFFD9874E),
        onTap: _showQuestionsSheet,
      ),
      _ToolItem(
        title: 'Privacy & Notice',
        subtitle: 'Data & clinical scope',
        icon: CupertinoIcons.lock_shield,
        tint: const Color(0xFF8C62C4),
        onTap: (ctx) => Navigator.of(ctx).push(
          MaterialPageRoute(builder: (_) => const PrivacyNoticeScreen()),
        ),
      ),
    ];

    return Scaffold(
      backgroundColor: palette.background,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header matching Discover & Pregnancy+ Tools
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Tools',
                      style: GoogleFonts.outfit(
                        fontSize: 30,
                        fontWeight: FontWeight.w700,
                        color: palette.textPrimary,
                        letterSpacing: -0.7,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => _pushTool(
                      context,
                      title: 'Profile',
                      page: const ProfileScreen(),
                    ),
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: palette.softSurface,
                        shape: BoxShape.circle,
                        border: Border.all(color: palette.border),
                      ),
                      child: Icon(
                        CupertinoIcons.person,
                        size: 18,
                        color: palette.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Featured core tool: C-section vs Normal Delivery Check
              GestureDetector(
                onTap: () => _pushTool(
                  context,
                  title: 'Delivery Check',
                  page: const DeliveryAssessmentScreen(),
                ),
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        palette.brandPurple
                            .withValues(alpha: palette.isDark ? 0.30 : 0.22),
                        palette.softSurface,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: palette.brandPurple.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: palette.surface,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          CupertinoIcons.wand_stars,
                          size: 26,
                          color: palette.brandPurple,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Delivery Check',
                              style: GoogleFonts.outfit(
                                fontSize: 19,
                                fontWeight: FontWeight.w700,
                                color: palette.textPrimary,
                                letterSpacing: -0.3,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              'Get a second opinion on C-section vs. normal delivery',
                              style: GoogleFonts.inter(
                                fontSize: 13,
                                color: palette.textSecondary,
                                height: 1.35,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        CupertinoIcons.chevron_right,
                        size: 18,
                        color: palette.textSecondary,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // 2-column grid of all tools (no Premium lock!)
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: tools.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.98,
                ),
                itemBuilder: (context, index) {
                  final tool = tools[index];
                  return _ToolCard(tool: tool);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ToolCard extends StatelessWidget {
  const _ToolCard({required this.tool});

  final _ToolItem tool;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return GestureDetector(
      onTap: () => tool.onTap(context),
      child: Container(
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: palette.border, width: 1.0),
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
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: tool.tint
                      .withValues(alpha: palette.isDark ? 0.16 : 0.10),
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(19),
                  ),
                ),
                child: Center(
                  child: Container(
                    width: 54,
                    height: 54,
                    decoration: BoxDecoration(
                      color: tool.tint
                          .withValues(alpha: palette.isDark ? 0.28 : 0.18),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      tool.icon,
                      size: 26,
                      color: tool.tint,
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tool.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.outfit(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: palette.textPrimary,
                      letterSpacing: -0.2,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    tool.subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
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
      ),
    );
  }
}

class _GuideRow extends StatelessWidget {
  const _GuideRow({
    required this.text,
    required this.color,
    required this.icon,
  });

  final String text;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.inter(
                fontSize: 14,
                height: 1.4,
                color: palette.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ToolDetailScaffold extends StatelessWidget {
  const _ToolDetailScaffold({
    required this.title,
    required this.child,
  });

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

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
          onPressed: () => Navigator.of(context).maybePop(),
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
      body: child,
    );
  }
}
