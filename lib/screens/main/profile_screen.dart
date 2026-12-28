import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../models/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/onboarding_chrome.dart';
import '../login_screen.dart';
import '../onboarding/goals_screen.dart';
import '../privacy_notice_screen.dart';

/// User Profile, Onboarding Baseline Editor, Goals, Theme/Units, and Privacy controls.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  static const List<(String, String, String, Color)> _goalCatalog = [
    (
      'delivery_outlook',
      'Delivery second opinion',
      'assets/images/goals/delivery_plan.png',
      Color(0xFFEDE4F8),
    ),
    (
      'prepare_birth',
      'Prepare for labor & birth',
      'assets/images/goals/prepare_birth.png',
      Color(0xFFEEEAF9),
    ),
    (
      'vitals_labs',
      'Monitor sugar & BP',
      'assets/images/goals/vitals_labs.png',
      Color(0xFFFDEBF1),
    ),
    (
      'track_pregnancy',
      'Track my pregnancy',
      'assets/images/goals/track_pregnancy.png',
      Color(0xFFF3E8F9),
    ),
    (
      'manage_weight',
      'Manage my weight',
      'assets/images/goals/manage_weight.png',
      Color(0xFFEAF3FC),
    ),
    (
      'well_being',
      'Take charge of well-being',
      'assets/images/goals/well_being.png',
      Color(0xFFFFF1E6),
    ),
    (
      'planning_pregnancy',
      'Planning pregnancy',
      'assets/images/goals/planning_pregnancy.png',
      Color(0xFFE9F5EC),
    ),
  ];

  void _openEditProfileSheet(BuildContext context) {
    final state = AppState.instance;
    final nameCtrl = TextEditingController(text: state.fullName);
    final yearCtrl =
        TextEditingController(text: '${state.onboarding.birthYear ?? 1998}');
    final heightCtrl =
        TextEditingController(text: '${state.onboarding.heightCm}');
    final weekCtrl = TextEditingController(text: '${state.gestationalWeek}');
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
                  'Edit maternal profile',
                  style: GoogleFonts.outfit(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: palette.textPrimary,
                  ),
                ),
                const SizedBox(height: 16),
                _ProfileField(
                  controller: nameCtrl,
                  label: 'Full name',
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _ProfileField(
                        controller: yearCtrl,
                        label: 'Birth year',
                        digitsOnly: true,
                        validator: (v) {
                          final y = int.tryParse(v ?? '');
                          if (y == null || y < 1965 || y > 2012) {
                            return '1965–2012';
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _ProfileField(
                        controller: heightCtrl,
                        label: 'Height (cm)',
                        digitsOnly: true,
                        validator: (v) {
                          final h = int.tryParse(v ?? '');
                          if (h == null || h < 120 || h > 220) {
                            return '120–220';
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _ProfileField(
                        controller: weekCtrl,
                        label: 'Preg. week',
                        digitsOnly: true,
                        validator: (v) {
                          final w = int.tryParse(v ?? '');
                          if (w == null || w < 4 || w > 42) return '4–42';
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                SizedBox(
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () {
                      if (!(formKey.currentState?.validate() ?? false)) return;
                      state.updateProfile(
                        fullName: nameCtrl.text.trim(),
                        birthYear: int.parse(yearCtrl.text.trim()),
                        heightCm: int.parse(heightCtrl.text.trim()),
                        gestationalWeek: int.parse(weekCtrl.text.trim()),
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
                      'Save changes',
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
        final initials = state.fullName
            .trim()
            .split(RegExp(r'\s+'))
            .where((w) => w.isNotEmpty)
            .take(2)
            .map((w) => w[0].toUpperCase())
            .join();

        return Scaffold(
          backgroundColor: palette.background,
          body: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Top gradient profile header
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
                      padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
                      child: Row(
                        children: [
                          Container(
                            width: 60,
                            height: 60,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: palette.brandPurple,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: palette.brandPurple
                                      .withValues(alpha: 0.28),
                                  blurRadius: 14,
                                  offset: const Offset(0, 5),
                                ),
                              ],
                            ),
                            child: Text(
                              initials.isEmpty ? 'G' : initials,
                              style: GoogleFonts.outfit(
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  state.fullName,
                                  style: GoogleFonts.outfit(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w700,
                                    color: palette.textPrimary,
                                    letterSpacing: -0.4,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${state.email} · ${state.authProvider}',
                                  style: GoogleFonts.inter(
                                    fontSize: 12.5,
                                    color: palette.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          TextButton(
                            onPressed: () => _openEditProfileSheet(context),
                            style: TextButton.styleFrom(
                              foregroundColor: palette.linkPurple,
                              backgroundColor: palette.softSurface,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 7,
                              ),
                              shape: const StadiumBorder(),
                            ),
                            child: Text(
                              'Edit',
                              style: GoogleFonts.inter(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Baseline metrics strip
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 16,
                        ),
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
                            _StatColumn(
                              flex: 2,
                              label: 'Week',
                              value: '${state.gestationalWeek}',
                            ),
                            _VerticalDivider(color: palette.border),
                            _StatColumn(
                              flex: 2,
                              label: 'Age',
                              value: '${state.maternalAge}',
                            ),
                            _VerticalDivider(color: palette.border),
                            _StatColumn(
                              flex: 3,
                              label: 'Height',
                              value: state.formattedHeight,
                            ),
                            _VerticalDivider(color: palette.border),
                            _StatColumn(
                              flex: 4,
                              label: 'Weight',
                              value: state
                                  .formatWeight(state.onboarding.weightKg),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 18),

                      // Preferences (Units + ThemeMode)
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
                              'Preferences',
                              style: GoogleFonts.outfit(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: palette.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 14),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Flexible(
                                  child: Text(
                                    'Units',
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.inter(
                                      fontSize: 14,
                                      color: palette.textMid,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                UnitTogglePill(
                                  isMetric: state.onboarding.useMetric,
                                  onChanged: state.setUnitPreference,
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            Text(
                              'Appearance',
                              style: GoogleFonts.inter(
                                fontSize: 14,
                                color: palette.textMid,
                              ),
                            ),
                            const SizedBox(height: 8),
                            _ThemeModeRow(
                              current: state.themeMode,
                              onChanged: state.setThemeMode,
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 18),

                      // Active goals from onboarding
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
                              'Your maternal goals',
                              style: GoogleFonts.outfit(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: palette.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Tap to customize the focus areas chosen in onboarding.',
                              style: GoogleFonts.inter(
                                fontSize: 12.5,
                                color: palette.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 14),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: _goalCatalog.map((g) {
                                final active =
                                    state.onboarding.goals.contains(g.$1);
                                return GestureDetector(
                                  onTap: () => state.toggleGoal(g.$1),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 180),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 11,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: active
                                          ? (palette.isDark
                                              ? const Color(0xFF282038)
                                              : palette.fieldFill)
                                          : palette.softSurface,
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(
                                        color: active
                                            ? palette.brandPurple
                                            : palette.border,
                                        width: active ? 1.4 : 1.0,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Image.asset(
                                          g.$3,
                                          width: 18,
                                          height: 18,
                                          fit: BoxFit.contain,
                                        ),
                                        const SizedBox(width: 7),
                                        Flexible(
                                          child: Text(
                                            g.$2,
                                            overflow: TextOverflow.ellipsis,
                                            style: GoogleFonts.inter(
                                              fontSize: 12.5,
                                              fontWeight: active
                                                  ? FontWeight.w500
                                                  : FontWeight.w400,
                                              color: palette.textPrimary,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 18),

                      // Account & Privacy links
                      Container(
                        decoration: BoxDecoration(
                          color: palette.surface,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: palette.border),
                        ),
                        child: Column(
                          children: [
                            _ActionTile(
                              icon: Icons.shield_outlined,
                              title: 'Privacy & Medical Notice',
                              subtitle: 'Data protection & clinical disclaimer',
                              onTap: () {
                                Navigator.of(context).push(
                                  buildOnboardingRoute(
                                    const PrivacyNoticeScreen(),
                                  ),
                                );
                              },
                            ),
                            Divider(color: palette.border, height: 1),
                            _ActionTile(
                              icon: Icons.tune_rounded,
                              title: 'Review onboarding wizard',
                              subtitle: 'Re-run goals, birth year, height & weight',
                              onTap: () {
                                Navigator.of(context).push(
                                  buildOnboardingRoute(
                                    GoalsScreen(data: state.onboarding),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),
                      SizedBox(
                        height: 46,
                        child: OutlinedButton.icon(
                          onPressed: () {
                            state.signOut();
                            Navigator.of(context).pushAndRemoveUntil(
                              buildOnboardingRoute(const LoginScreen()),
                              (route) => false,
                            );
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: palette.linkPurple,
                            side: BorderSide(color: palette.border, width: 1.2),
                            shape: const StadiumBorder(),
                          ),
                          icon: const Icon(Icons.logout_rounded, size: 18),
                          label: Text(
                            'Log out',
                            style: GoogleFonts.inter(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 18),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.lock_rounded,
                            size: 13,
                            color: palette.brandPurple.withValues(alpha: 0.9),
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              'Private & protected by',
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                color:
                                    palette.textSecondary.withValues(alpha: 0.8),
                              ),
                            ),
                          ),
                          Transform.translate(
                            offset: const Offset(-12, 0),
                            child: Image.asset(
                              'assets/images/Gorbho_English_Font.png',
                              height: 50,
                              fit: BoxFit.contain,
                              color: palette.brandPurple,
                            ),
                          ),
                        ],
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

class _StatColumn extends StatelessWidget {
  const _StatColumn({
    required this.label,
    required this.value,
    this.flex = 1,
  });

  final String label;
  final String value;
  final int flex;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Column(
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                maxLines: 1,
                softWrap: false,
                style: GoogleFonts.outfit(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: palette.textPrimary,
                ),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              softWrap: false,
              style: GoogleFonts.inter(
                fontSize: 12,
                color: palette.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VerticalDivider extends StatelessWidget {
  const _VerticalDivider({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(width: 1, height: 30, color: color);
  }
}

class _ThemeModeRow extends StatelessWidget {
  const _ThemeModeRow({
    required this.current,
    required this.onChanged,
  });

  final ThemeMode current;
  final ValueChanged<ThemeMode> onChanged;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    const modes = [
      (ThemeMode.system, 'System'),
      (ThemeMode.light, 'Light'),
      (ThemeMode.dark, 'Dark'),
    ];

    return Container(
      height: 42,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: palette.softSurface,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: modes.map((entry) {
          final selected = entry.$1 == current;
          return Expanded(
            child: GestureDetector(
              onTap: () => onChanged(entry.$1),
              behavior: HitTestBehavior.opaque,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: selected ? palette.surface : Colors.transparent,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: selected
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
                    fontSize: 13,
                    fontWeight: selected ? FontWeight.w500 : FontWeight.w400,
                    color:
                        selected ? palette.textPrimary : palette.textSecondary,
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

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: palette.softSurface,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 19, color: palette.brandPurple),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.inter(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w500,
                      color: palette.textPrimary,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: GoogleFonts.inter(
                      fontSize: 12.5,
                      color: palette.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: palette.textSecondary),
          ],
        ),
      ),
    );
  }
}

class _ProfileField extends StatelessWidget {
  const _ProfileField({
    required this.controller,
    required this.label,
    this.digitsOnly = false,
    this.validator,
  });

  final TextEditingController controller;
  final String label;
  final bool digitsOnly;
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
            fontSize: 12.5,
            color: palette.textSecondary,
          ),
        ),
        const SizedBox(height: 5),
        TextFormField(
          controller: controller,
          keyboardType: digitsOnly ? TextInputType.number : TextInputType.name,
          inputFormatters:
              digitsOnly ? [FilteringTextInputFormatter.digitsOnly] : null,
          validator: validator,
          style: GoogleFonts.inter(
            fontSize: 14.5,
            color: palette.textPrimary,
          ),
          decoration: InputDecoration(
            filled: true,
            fillColor: palette.fieldFill,
            isDense: true,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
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
