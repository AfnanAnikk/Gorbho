import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../models/app_state.dart';
import '../../theme/app_theme.dart';
import 'profile_screen.dart';

class _DiscoverItem {
  const _DiscoverItem({
    required this.title,
    required this.tag,
    required this.summary,
    required this.bullets,
    required this.icon,
    required this.accent,
  });

  final String title;
  final String tag;
  final String summary;
  final List<String> bullets;
  final IconData icon;
  final Color accent;
}

class _DiscoverSection {
  const _DiscoverSection({
    required this.title,
    required this.items,
  });

  final String title;
  final List<_DiscoverItem> items;
}

/// Editorial pregnancy & delivery guidance organized in horizontal carousels,
/// inspired by Pregnancy+ Discover while preserving Gorbho's Light + Dark theme.
class DiscoverScreen extends StatelessWidget {
  const DiscoverScreen({super.key});

  void _openProfile(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const _SubPageScaffold(
          title: 'Profile',
          child: ProfileScreen(),
        ),
      ),
    );
  }

  void _openArticleSheet(BuildContext context, _DiscoverItem item) {
    final palette = AppPalette.of(context);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: palette.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.62,
          minChildSize: 0.42,
          maxChildSize: 0.90,
          expand: false,
          builder: (context, controller) {
            return ListView(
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
                const SizedBox(height: 20),
                Container(
                  height: 112,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        item.accent.withValues(alpha: palette.isDark ? 0.30 : 0.22),
                        palette.softSurface,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Center(
                    child: Icon(
                      item.icon,
                      size: 46,
                      color: item.accent,
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: palette.softSurface,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      item.tag,
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: palette.linkPurple,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  item.title,
                  style: GoogleFonts.outfit(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: palette.textPrimary,
                    letterSpacing: -0.5,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  item.summary,
                  style: GoogleFonts.inter(
                    fontSize: 15,
                    height: 1.55,
                    color: palette.textSecondary,
                  ),
                ),
                const SizedBox(height: 18),
                ...item.bullets.map(
                  (bullet) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          margin: const EdgeInsets.only(top: 7),
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: palette.brandPurple,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            bullet,
                            style: GoogleFonts.inter(
                              fontSize: 14.5,
                              height: 1.5,
                              color: palette.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'This guidance is educational and supports — never replaces — advice from your qualified OB-GYN.',
                  style: GoogleFonts.inter(
                    fontSize: 12.5,
                    height: 1.45,
                    color: palette.textSecondary.withValues(alpha: 0.8),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  List<_DiscoverSection> _sectionsForWeek(int currentWeek) {
    final nextWeek = (currentWeek + 1).clamp(1, 40);
    final followingWeek = (currentWeek + 2).clamp(1, 40);

    return [
      _DiscoverSection(
        title: 'Week by week',
        items: [
          _DiscoverItem(
            title: 'Week $currentWeek pregnant',
            tag: 'This week',
            summary:
                'What to expect in your body and your baby’s development right now.',
            bullets: const [
              'Stay hydrated with regular water intake and balanced iron-rich meals.',
              'Track any new symptoms or questions for your next prenatal appointment.',
              'Notice baby’s movement rhythm and rest on your left side when tired.',
            ],
            icon: CupertinoIcons.sparkles,
            accent: const Color(0xFFA783D4),
          ),
          _DiscoverItem(
            title: 'Week $nextWeek preview',
            tag: 'Coming up',
            summary:
                'A gentle look ahead at what changes next week so you feel prepared.',
            bullets: const [
              'Keep your prenatal vitamin routine steady each day.',
              'Check blood pressure and blood sugar if your doctor monitors them.',
              'Ask your OB-GYN whether any upcoming ultrasound scan is scheduled.',
            ],
            icon: CupertinoIcons.calendar,
            accent: const Color(0xFF8C62C4),
          ),
          _DiscoverItem(
            title: 'Week $followingWeek preview',
            tag: 'Coming up',
            summary:
                'Stay informed about growth milestones and recommended checkups.',
            bullets: const [
              'Review your hospital contact numbers and support person plan.',
              'Note fetal movement patterns around the same time daily.',
            ],
            icon: CupertinoIcons.time,
            accent: const Color(0xFF7D58B0),
          ),
        ],
      ),
      const _DiscoverSection(
        title: 'Labor & delivery',
        items: [
          _DiscoverItem(
            title: 'C-section vs. normal delivery',
            tag: 'Core guide',
            summary:
                'Understanding true medical indications versus common borderline reasons cited in clinics.',
            bullets: [
              'Strict indications include complete placenta previa, vasa previa, transverse lie, multiple/vertical prior C-sections, or confirmed fetal distress.',
              'A single cord loop, slightly low fluid near term, or estimated weight alone are often borderline — ask for evidence.',
              'Always seek a calm, qualified second opinion before scheduling an early elective surgery.',
            ],
            icon: CupertinoIcons.heart_circle,
            accent: Color(0xFFA783D4),
          ),
          _DiscoverItem(
            title: 'Preparing for labor',
            tag: 'Articles',
            summary:
                'How to recognize true contractions, pack calmly, and communicate birth preferences.',
            bullets: [
              'True labor contractions become longer, stronger, and closer together over time.',
              'Keep key documents, ultrasound reports, and ID in your hospital bag.',
              'Discuss pain management and delivery preferences ahead of 37 weeks.',
            ],
            icon: CupertinoIcons.check_mark_circled,
            accent: Color(0xFF7D58B0),
          ),
          _DiscoverItem(
            title: 'Your due date explained',
            tag: 'Articles',
            summary:
                'Why passing 40 weeks by a few days is normal and rarely an automatic emergency.',
            bullets: [
              'Only a small fraction of babies arrive exactly on their estimated due date.',
              'Clinicians monitor baby’s wellbeing and fluid before recommending induction.',
            ],
            icon: CupertinoIcons.calendar_today,
            accent: Color(0xFFD66A91),
          ),
        ],
      ),
      const _DiscoverSection(
        title: 'Medical & scans',
        items: [
          _DiscoverItem(
            title: 'Reading ultrasound EFW',
            tag: 'Scans',
            summary:
                'Late-pregnancy estimated fetal weight (EFW) scans naturally carry roughly a ±9% margin of error.',
            bullets: [
              'An ultrasound weight estimate is calculated from head, abdomen, and femur measurements — not a scale.',
              'A single high weight estimate does not automatically guarantee a baby is too large for vaginal birth.',
            ],
            icon: CupertinoIcons.waveform_path_ecg,
            accent: Color(0xFF5B93C9),
          ),
          _DiscoverItem(
            title: 'Understanding AFI & fluid',
            tag: 'Scans',
            summary:
                'What Amniotic Fluid Index (AFI) means and why borderline low fluid should be rechecked calmly.',
            bullets: [
              'Normal third-trimester AFI is typically between 8 and 18 cm.',
              'Oligohydramnios is generally defined below 5 cm (or DVP < 2 cm).',
              'Hydration and follow-up monitoring often clarify borderline readings.',
            ],
            icon: CupertinoIcons.drop,
            accent: Color(0xFF4F9DA6),
          ),
          _DiscoverItem(
            title: 'Sugar & blood pressure',
            tag: 'Labs',
            summary:
                'Keeping gestational diabetes and blood pressure steady supports a safer delivery plan.',
            bullets: [
              'Controlled GDM or mild elevated BP does not automatically require a scheduled C-section.',
              'Bring your logged readings to every checkup for a clearer picture.',
            ],
            icon: CupertinoIcons.doc_text,
            accent: Color(0xFFD9874E),
          ),
        ],
      ),
      const _DiscoverSection(
        title: 'Nutrition',
        items: [
          _DiscoverItem(
            title: 'Food & drink essentials',
            tag: 'Articles',
            summary:
                'Balanced local meals rich in iron, folate, calcium, and protein for energy and baby growth.',
            bullets: [
              'Pair iron-rich foods (spinach, lentils, meat) with vitamin C (lemon, guava) for better absorption.',
              'Eat smaller, frequent meals if acidity or nausea shows up.',
            ],
            icon: CupertinoIcons.leaf_arrow_circlepath,
            accent: Color(0xFF56A36D),
          ),
          _DiscoverItem(
            title: 'Hydration & energy',
            tag: 'Articles',
            summary:
                'Why steady fluids help support amniotic fluid levels, circulation, and fewer headaches.',
            bullets: [
              'Aim for pale-yellow urine as an easy daily hydration check.',
              'Coconut water, soups, and fresh fruits count alongside plain water.',
            ],
            icon: CupertinoIcons.drop_fill,
            accent: Color(0xFF5B93C9),
          ),
        ],
      ),
      const _DiscoverSection(
        title: 'Body & well-being',
        items: [
          _DiscoverItem(
            title: 'Weight gain guidance',
            tag: 'Body',
            summary:
                'Healthy pregnancy weight changes depend on your pre-pregnancy BMI and trimester.',
            bullets: [
              'Track trends weekly rather than stressing over daily fluctuations.',
              'Focus on nutrient quality over strict restriction.',
            ],
            icon: CupertinoIcons.gauge,
            accent: Color(0xFF5B93C9),
          ),
          _DiscoverItem(
            title: 'Sleep & comfort',
            tag: 'Feel good',
            summary:
                'Practical positions and gentle evening habits for deeper third-trimester rest.',
            bullets: [
              'Try side-sleeping (especially left side) with a pillow between your knees.',
              'Short slow walks earlier in the day can ease stiffness and anxiety.',
            ],
            icon: CupertinoIcons.moon_stars,
            accent: Color(0xFF7D58B0),
          ),
          _DiscoverItem(
            title: 'Mental health & calm',
            tag: 'Feel good',
            summary:
                'Simple grounding techniques when delivery decisions or advice feel overwhelming.',
            bullets: [
              'Write questions down before visits so you feel heard and prepared.',
              'Talk openly with a trusted partner, family member, or clinician.',
            ],
            icon: CupertinoIcons.sun_max,
            accent: Color(0xFFD9874E),
          ),
        ],
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final state = AppState.instance;
        final sections = _sectionsForWeek(state.gestationalWeek);

        return Scaffold(
          backgroundColor: palette.background,
          body: SafeArea(
            bottom: false,
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Discover',
                            style: GoogleFonts.outfit(
                              fontSize: 30,
                              fontWeight: FontWeight.w700,
                              color: palette.textPrimary,
                              letterSpacing: -0.7,
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: () => _openProfile(context),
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
                  ),
                ),
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final section = sections[index];
                      return _SectionCarousel(
                        section: section,
                        onTapItem: (item) => _openArticleSheet(context, item),
                      );
                    },
                    childCount: sections.length,
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 28)),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SectionCarousel extends StatelessWidget {
  const _SectionCarousel({
    required this.section,
    required this.onTapItem,
  });

  final _DiscoverSection section;
  final ValueChanged<_DiscoverItem> onTapItem;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  section.title,
                  style: GoogleFonts.outfit(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: palette.textPrimary,
                    letterSpacing: -0.4,
                  ),
                ),
              ),
              Text(
                '${section.items.length}',
                style: GoogleFonts.inter(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: palette.linkPurple,
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 186,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: section.items.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, i) {
              final item = section.items[i];
              return _DiscoverCard(
                item: item,
                onTap: () => onTapItem(item),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _DiscoverCard extends StatelessWidget {
  const _DiscoverCard({
    required this.item,
    required this.onTap,
  });

  final _DiscoverItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 176,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              item.accent.withValues(alpha: palette.isDark ? 0.24 : 0.16),
              palette.surface,
            ],
          ),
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
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: palette.surface.withValues(alpha: 0.85),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    item.tag,
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: palette.textSecondary,
                    ),
                  ),
                ),
                Icon(
                  item.icon,
                  size: 20,
                  color: item.accent,
                ),
              ],
            ),
            const Spacer(),
            Text(
              item.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.outfit(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: palette.textPrimary,
                height: 1.18,
                letterSpacing: -0.2,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              item.summary,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.inter(
                fontSize: 12,
                color: palette.textSecondary,
                height: 1.35,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SubPageScaffold extends StatelessWidget {
  const _SubPageScaffold({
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
