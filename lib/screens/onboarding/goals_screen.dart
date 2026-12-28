import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../models/onboarding_data.dart';
import '../../theme/app_theme.dart';
import '../../widgets/onboarding_chrome.dart';
import 'birth_year_screen.dart';

class _GoalOption {
  const _GoalOption({
    required this.id,
    required this.title,
    this.subtitle,
    required this.assetPath,
    required this.iconBg,
  });

  final String id;
  final String title;
  final String? subtitle;
  final String assetPath;
  final Color iconBg;
}

/// Step 1: Multi-select pregnancy & delivery goals.
/// The core C-section vs. normal delivery option spans both columns on Row 1,
/// followed by a 2-column grid of maternal life goals.
class GoalsScreen extends StatefulWidget {
  const GoalsScreen({
    super.key,
    this.data,
  });

  final OnboardingData? data;

  @override
  State<GoalsScreen> createState() => _GoalsScreenState();
}

class _GoalsScreenState extends State<GoalsScreen> {
  late final OnboardingData _data;

  static const _GoalOption _primaryGoal = _GoalOption(
    id: 'delivery_outlook',
    title: 'Get a second opinion on your delivery plan',
    subtitle: 'See if a C-section or normal delivery may fit best',
    assetPath: 'assets/images/goals/delivery_plan.png',
    iconBg: Color(0xFFEDE4F8),
  );

  // Ordered from closest to labor -> earliest in the pregnancy journey.
  static const List<_GoalOption> _secondaryGoals = [
    _GoalOption(
      id: 'prepare_birth',
      title: 'Prepare for\nlabor & birth',
      assetPath: 'assets/images/goals/prepare_birth.png',
      iconBg: Color(0xFFEEEAF9),
    ),
    _GoalOption(
      id: 'vitals_labs',
      title: 'Monitor sugar\n& blood pressure',
      assetPath: 'assets/images/goals/vitals_labs.png',
      iconBg: Color(0xFFFDEBF1),
    ),
    _GoalOption(
      id: 'track_pregnancy',
      title: 'Track my\npregnancy',
      assetPath: 'assets/images/goals/track_pregnancy.png',
      iconBg: Color(0xFFF3E8F9),
    ),
    _GoalOption(
      id: 'manage_weight',
      title: 'Manage my\nweight',
      assetPath: 'assets/images/goals/manage_weight.png',
      iconBg: Color(0xFFEAF3FC),
    ),
    _GoalOption(
      id: 'well_being',
      title: 'Take charge of\nmy well-being',
      assetPath: 'assets/images/goals/well_being.png',
      iconBg: Color(0xFFFFF1E6),
    ),
    _GoalOption(
      id: 'planning_pregnancy',
      title: 'Planning\npregnancy',
      assetPath: 'assets/images/goals/planning_pregnancy.png',
      iconBg: Color(0xFFE9F5EC),
    ),
  ];

  @override
  void initState() {
    super.initState();
    _data = widget.data ?? OnboardingData();
  }

  void _toggleGoal(String id) {
    setState(() {
      if (_data.goals.contains(id)) {
        _data.goals.remove(id);
      } else {
        _data.goals.add(id);
      }
    });
  }

  void _onNext() {
    Navigator.of(context).push(
      buildOnboardingRoute(BirthYearScreen(data: _data)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasSelection = _data.goals.isNotEmpty;
    final palette = AppPalette.of(context);
    final overlay = palette.isDark
        ? SystemUiOverlayStyle.light
        : SystemUiOverlayStyle.dark;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlay,
      child: Scaffold(
        backgroundColor: palette.background,
        body: SafeArea(
          child: Column(
            children: [
              const OnboardingTopBar(
                showBack: false,
                progress: 0.25,
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
                  child: Column(
                    children: [
                      Text(
                        'What are your goals?',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.outfit(
                          fontSize: 30,
                          fontWeight: FontWeight.w700,
                          color: palette.textPrimary,
                          letterSpacing: -0.7,
                          height: 1.15,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "Choose as many as you'd like.",
                        textAlign: TextAlign.center,
                        style: GoogleFonts.inter(
                          fontSize: 15,
                          fontWeight: FontWeight.w400,
                          color: palette.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Row 1: Full-width featured card spanning both columns.
                      _FeaturedGoalCard(
                        option: _primaryGoal,
                        selected: _data.goals.contains(_primaryGoal.id),
                        onTap: () => _toggleGoal(_primaryGoal.id),
                      ),
                      const SizedBox(height: 14),

                      // Remaining options in a 2-column grid.
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _secondaryGoals.length,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 14,
                          crossAxisSpacing: 14,
                          childAspectRatio: 1.0,
                        ),
                        itemBuilder: (context, index) {
                          final option = _secondaryGoals[index];
                          return _GridGoalCard(
                            option: option,
                            selected: _data.goals.contains(option.id),
                            onTap: () => _toggleGoal(option.id),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
                child: OnboardingNextButton(
                  enabled: hasSelection,
                  onPressed: _onNext,
                  width: 190,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FeaturedGoalCard extends StatelessWidget {
  const _FeaturedGoalCard({
    required this.option,
    required this.selected,
    required this.onTap,
  });

  final _GoalOption option;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
        decoration: BoxDecoration(
          color: selected
              ? (palette.isDark ? const Color(0xFF282038) : palette.fieldFill)
              : palette.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? palette.brandPurple : palette.border,
            width: selected ? 1.5 : 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: selected
                  ? palette.brandPurple.withValues(alpha: 0.12)
                  : palette.subtleShadow,
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 58,
              height: 58,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: palette.isDark
                    ? option.iconBg.withValues(alpha: 0.18)
                    : option.iconBg,
                shape: BoxShape.circle,
              ),
              child: Image.asset(
                option.assetPath,
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    option.title,
                    style: GoogleFonts.inter(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: palette.textPrimary,
                      height: 1.3,
                      letterSpacing: -0.1,
                    ),
                  ),
                  if (option.subtitle != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      option.subtitle!,
                      style: GoogleFonts.inter(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w400,
                        color: palette.textSecondary,
                        height: 1.35,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            _SelectionIndicator(selected: selected),
          ],
        ),
      ),
    );
  }
}

class _GridGoalCard extends StatelessWidget {
  const _GridGoalCard({
    required this.option,
    required this.selected,
    required this.onTap,
  });

  final _GoalOption option;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
        decoration: BoxDecoration(
          color: selected
              ? (palette.isDark ? const Color(0xFF282038) : palette.fieldFill)
              : palette.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? palette.brandPurple : palette.border,
            width: selected ? 1.5 : 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: selected
                  ? palette.brandPurple.withValues(alpha: 0.12)
                  : palette.subtleShadow,
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned(
              top: 0,
              right: 0,
              child: _SelectionIndicator(selected: selected, size: 20),
            ),
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    padding: const EdgeInsets.all(11),
                    decoration: BoxDecoration(
                      color: palette.isDark
                          ? option.iconBg.withValues(alpha: 0.18)
                          : option.iconBg,
                      shape: BoxShape.circle,
                    ),
                    child: Image.asset(
                      option.assetPath,
                      fit: BoxFit.contain,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    option.title,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w400,
                      color: palette.textPrimary,
                      height: 1.32,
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

class _SelectionIndicator extends StatelessWidget {
  const _SelectionIndicator({
    required this.selected,
    this.size = 22,
  });

  final bool selected;
  final double size;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: selected ? palette.brandPurple : Colors.transparent,
        shape: BoxShape.circle,
        border: Border.all(
          color: selected ? palette.brandPurple : palette.border,
          width: 1.5,
        ),
      ),
      child: selected
          ? Icon(
              Icons.check_rounded,
              size: size * 0.65,
              color: Colors.white,
            )
          : null,
    );
  }
}
