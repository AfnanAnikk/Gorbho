import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../models/app_state.dart';
import '../../theme/app_theme.dart';
import 'birth_prep_screen.dart';
import 'delivery_assessment_screen.dart';
import 'profile_screen.dart';

/// Daily pregnancy feed inspired by Pregnancy+ "Today" tab,
/// styled with Gorbho's Light + Dark AppPalette, Outfit & Inter typography.
class TodayScreen extends StatefulWidget {
  const TodayScreen({super.key});

  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> {
  bool _showBabySizeDetail = false;

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning,';
    if (hour < 17) return 'Good afternoon,';
    return 'Good evening,';
  }

  (String, String) _babySizeForWeek(int week) {
    if (week <= 6) return ('Blueberry', 'About 0.5 cm long');
    if (week <= 8) return ('Raspberry', 'About 1.6 cm long');
    if (week <= 10) return ('Strawberry', 'About 3.1 cm long');
    if (week <= 12) return ('Lime', 'About 5.4 cm long');
    if (week <= 16) return ('Avocado', 'About 11.6 cm long');
    if (week <= 20) return ('Banana', 'About 16.4 cm long');
    if (week <= 24) return ('Corn on the cob', 'About 30 cm long');
    if (week <= 28) return ('Eggplant', 'About 37.6 cm long');
    if (week <= 32) return ('Squash', 'About 42.4 cm long');
    if (week <= 36) return ('Papaya', 'About 47.4 cm long');
    return ('Watermelon', 'About 50+ cm long');
  }

  String _estimatedDueDateText(int week) {
    final daysLeft = ((40 - week).clamp(0, 40)) * 7;
    final due = DateTime.now().add(Duration(days: daysLeft));
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${due.day} ${months[due.month - 1]}';
  }

  void _pushPage(String title, Widget page) {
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

  void _showArticleSheet({
    required String tag,
    required String title,
    required String body,
    required IconData icon,
    required Color accent,
  }) {
    final palette = AppPalette.of(context);
    showModalBottomSheet(
      context: context,
      backgroundColor: palette.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 14, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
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
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: palette.isDark ? 0.24 : 0.14),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    tag,
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: accent,
                    ),
                  ),
                ),
                const Spacer(),
                Icon(icon, size: 22, color: accent),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: GoogleFonts.outfit(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: palette.textPrimary,
                letterSpacing: -0.4,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              body,
              style: GoogleFonts.inter(
                fontSize: 15,
                height: 1.55,
                color: palette.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showEditWeekSheet(AppState state) {
    final palette = AppPalette.of(context);
    var tempWeek = state.gestationalWeek;

    showModalBottomSheet(
      context: context,
      backgroundColor: palette.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: const EdgeInsets.fromLTRB(24, 14, 24, 28),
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
                'Update pregnancy week',
                style: GoogleFonts.outfit(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: palette.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Week $tempWeek of 40',
                style: GoogleFonts.inter(
                  fontSize: 15,
                  color: palette.linkPurple,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Slider(
                value: tempWeek.toDouble(),
                min: 4,
                max: 40,
                divisions: 36,
                activeColor: palette.brandPurple,
                onChanged: (v) => setModalState(() => tempWeek = v.round()),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 48,
                child: ElevatedButton(
                  onPressed: () {
                    state.updateProfile(gestationalWeek: tempWeek);
                    Navigator.pop(ctx);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: palette.brandPurple,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: const StadiumBorder(),
                  ),
                  child: Text(
                    'Save',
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
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final state = AppState.instance;
        final firstName = state.fullName.trim().split(RegExp(r'\s+')).first;
        final week = state.gestationalWeek;
        final dayCount = (week * 7).clamp(1, 280);
        final progress = (week / 40.0).clamp(0.04, 1.0);
        final sizeInfo = _babySizeForWeek(week);

        return Scaffold(
          backgroundColor: palette.background,
          body: SafeArea(
            bottom: false,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Header matching reference Today tab
                  Row(
                    children: [
                      Text(
                        'Today',
                        style: GoogleFonts.outfit(
                          fontSize: 30,
                          fontWeight: FontWeight.w700,
                          color: palette.textPrimary,
                          letterSpacing: -0.7,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: palette.softSurface,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          'Pregnancy',
                          style: GoogleFonts.inter(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                            color: palette.linkPurple,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      GestureDetector(
                        onTap: () =>
                            _pushPage('Profile', const ProfileScreen()),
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
                  const SizedBox(height: 16),

                  // Hero card ("Good morning, Name" + Day X + Open)
                  Container(
                    height: 250,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: palette.isDark
                            ? [
                                const Color(0xFF4F386E),
                                const Color(0xFF281F36),
                              ]
                            : [
                                const Color(0xFFBCA0E2),
                                const Color(0xFF8C66BE),
                              ],
                      ),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Stack(
                      children: [
                        Positioned(
                          right: -12,
                          bottom: 18,
                          child: Opacity(
                            opacity: palette.isDark ? 0.22 : 0.30,
                            child: Image.asset(
                              'assets/images/Gorbho_Logo2.png',
                              width: 168,
                              height: 168,
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _greeting(),
                              style: GoogleFonts.inter(
                                fontSize: 15,
                                fontWeight: FontWeight.w400,
                                color: Colors.white.withValues(alpha: 0.9),
                              ),
                            ),
                            Text(
                              firstName,
                              style: GoogleFonts.outfit(
                                fontSize: 30,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                                letterSpacing: -0.6,
                              ),
                            ),
                            const Spacer(),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  'Day $dayCount',
                                  style: GoogleFonts.outfit(
                                    fontSize: 28,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                                const Spacer(),
                                ElevatedButton.icon(
                                  onPressed: () => _pushPage(
                                    'Delivery Check',
                                    const DeliveryAssessmentScreen(),
                                  ),
                                  icon: const Text('Open'),
                                  label: const Icon(
                                    CupertinoIcons.play_fill,
                                    size: 12,
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.white
                                        .withValues(alpha: 0.92),
                                    foregroundColor: const Color(0xFF1A1625),
                                    elevation: 0,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 10,
                                    ),
                                    shape: const StadiumBorder(),
                                    textStyle: GoogleFonts.inter(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Pregnancy progress card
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
                        Text(
                          '$week weeks pregnant',
                          style: GoogleFonts.outfit(
                            fontSize: 21,
                            fontWeight: FontWeight.w700,
                            color: palette.textPrimary,
                            letterSpacing: -0.3,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          state.trimesterLabel,
                          style: GoogleFonts.inter(
                            fontSize: 13.5,
                            color: palette.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Text(
                              'Due ${_estimatedDueDateText(week)}',
                              style: GoogleFonts.inter(
                                fontSize: 13.5,
                                color: palette.textSecondary,
                              ),
                            ),
                            const Spacer(),
                            GestureDetector(
                              onTap: () => _showEditWeekSheet(state),
                              child: Text(
                                'Edit',
                                style: GoogleFonts.inter(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w500,
                                  color: palette.linkPurple,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: progress,
                            minHeight: 6,
                            backgroundColor: palette.softSurface,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              palette.brandPurple,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Weekly update highlight card
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: palette.softSurface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: palette.brandPurple.withValues(alpha: 0.25),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '$week WEEKS',
                                style: GoogleFonts.outfit(
                                  fontSize: 28,
                                  fontWeight: FontWeight.w700,
                                  color: palette.brandPurple,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Your weekly update',
                                style: GoogleFonts.inter(
                                  fontSize: 14.5,
                                  color: palette.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        ElevatedButton(
                          onPressed: () => _showArticleSheet(
                            tag: 'Weekly update',
                            title: 'Week $week summary',
                            body:
                                'You are in ${state.trimesterLabel} with ${state.weeksRemaining} weeks remaining until your due window. Stay consistent with hydration, balanced meals, and regular prenatal checkups.',
                            icon: CupertinoIcons.sparkles,
                            accent: palette.brandPurple,
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: palette.brandPurple,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 10,
                            ),
                            shape: const StadiumBorder(),
                          ),
                          child: Text(
                            'Open',
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Your timeline card
                  GestureDetector(
                    onTap: () => _pushPage(
                      'Birth Prep & Care',
                      const BirthPrepScreen(),
                    ),
                    child: Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: palette.surface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: palette.border),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 46,
                            height: 46,
                            decoration: BoxDecoration(
                              color: palette.softSurface,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Icon(
                              CupertinoIcons.chart_bar_alt_fill,
                              color: palette.brandPurple,
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Your timeline',
                                  style: GoogleFonts.outfit(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w700,
                                    color: palette.textPrimary,
                                  ),
                                ),
                                Text(
                                  "What's coming up next?",
                                  style: GoogleFonts.inter(
                                    fontSize: 13.5,
                                    color: palette.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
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

                  // Interactive baby size card
                  GestureDetector(
                    onTap: () => setState(
                      () => _showBabySizeDetail = !_showBabySizeDetail,
                    ),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: palette.isDark
                              ? [
                                  const Color(0xFF28203B),
                                  const Color(0xFF2D1E31),
                                ]
                              : [
                                  const Color(0xFFEEE8FA),
                                  const Color(0xFFFAEAF0),
                                ],
                        ),
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: Column(
                        children: [
                          Text(
                            _showBabySizeDetail
                                ? 'Size of a ${sizeInfo.$1}'
                                : 'Tap to discover the size of your baby!',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.outfit(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: palette.linkPurple,
                              letterSpacing: -0.3,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _showBabySizeDetail
                                ? '${sizeInfo.$2} at week $week'
                                : 'Week $week estimate',
                            style: GoogleFonts.inter(
                              fontSize: 13.5,
                              color: palette.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),

                  // Daily tips & articles
                  _TodayTipCard(
                    tag: 'Nutrition tip',
                    title: 'Smaller, iron-rich meals',
                    body:
                        'Eating smaller, frequent meals helps steady blood sugar and eases fatigue or nausea during pregnancy.',
                    icon: CupertinoIcons.leaf_arrow_circlepath,
                    accent: const Color(0xFF56A36D),
                    onTap: () => _showArticleSheet(
                      tag: 'Nutrition tip',
                      title: 'Smaller, iron-rich meals',
                      body:
                          'Pair lentils, spinach, eggs, or lean meat with a squeeze of lemon or fresh fruit to boost iron absorption naturally.',
                      icon: CupertinoIcons.leaf_arrow_circlepath,
                      accent: const Color(0xFF56A36D),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Yesterday',
                    style: GoogleFonts.outfit(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: palette.textPrimary,
                      letterSpacing: -0.4,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _TodayTipCard(
                    tag: 'Article',
                    title: 'Borderline C-section reasons to know',
                    body:
                        'Single cord loop, slightly low fluid near term, or estimated fetal weight alone are often not strict bans on normal birth.',
                    icon: CupertinoIcons.shield,
                    accent: const Color(0xFFA783D4),
                    onTap: () => _showArticleSheet(
                      tag: 'Article',
                      title: 'Borderline C-section reasons to know',
                      body:
                          'Always ask your doctor whether a finding is a strict medical indication (like placenta previa or transverse lie) or a borderline factor where safe monitoring is possible.',
                      icon: CupertinoIcons.shield,
                      accent: const Color(0xFFA783D4),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _TodayTipCard extends StatelessWidget {
  const _TodayTipCard({
    required this.tag,
    required this.title,
    required this.body,
    required this.icon,
    required this.accent,
    required this.onTap,
  });

  final String tag;
  final String title;
  final String body;
  final IconData icon;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return GestureDetector(
      onTap: onTap,
      child: Container(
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
                  padding:
                      const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                  decoration: BoxDecoration(
                    color: accent.withValues(
                      alpha: palette.isDark ? 0.22 : 0.14,
                    ),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    tag,
                    style: GoogleFonts.inter(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w500,
                      color: accent,
                    ),
                  ),
                ),
                const Spacer(),
                Icon(icon, size: 19, color: accent),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              title,
              style: GoogleFonts.outfit(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: palette.textPrimary,
                letterSpacing: -0.2,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              body,
              style: GoogleFonts.inter(
                fontSize: 13.5,
                height: 1.45,
                color: palette.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
