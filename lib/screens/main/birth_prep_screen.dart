import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../models/app_state.dart';
import '../../theme/app_theme.dart';

class _CareGuide {
  const _CareGuide({
    required this.title,
    required this.subtitle,
    required this.assetPath,
    required this.iconBg,
    required this.points,
  });

  final String title;
  final String subtitle;
  final String assetPath;
  final Color iconBg;
  final List<String> points;
}

/// Birth Plan, Hospital Bag Checklists, and Trimester Maternal Care Guides.
class BirthPrepScreen extends StatefulWidget {
  const BirthPrepScreen({super.key});

  @override
  State<BirthPrepScreen> createState() => _BirthPrepScreenState();
}

class _BirthPrepScreenState extends State<BirthPrepScreen> {
  static const List<String> _categories = [
    'Birth Plan',
    'Hospital Bag',
    'Baby Essentials',
  ];

  static const List<_CareGuide> _guides = [
    _CareGuide(
      title: 'True labor vs. Braxton Hicks',
      subtitle: 'How to recognize active contractions & when to go in',
      assetPath: 'assets/images/goals/prepare_birth.png',
      iconBg: Color(0xFFEEEAF9),
      points: [
        'True labor contractions grow longer, stronger, and closer together (often the 5-1-1 pattern: every 5 minutes, lasting 1 minute, for 1 hour).',
        'Braxton Hicks tightenings are irregular and typically ease when you hydrate, rest, or change posture.',
        'Go immediately if your water breaks, fluid is green/brown, bleeding occurs, or baby’s movements slow down.',
      ],
    ),
    _CareGuide(
      title: 'Normal delivery & C-section recovery',
      subtitle: 'Preparing calmly so both birth paths feel familiar',
      assetPath: 'assets/images/goals/delivery_plan.png',
      iconBg: Color(0xFFEDE4F8),
      points: [
        'For vaginal birth: upright mobility, slow rhythmic breathing, and warm compresses help comfort during active labor.',
        'For planned or emergency C-section: spinal anesthesia lets you stay awake and hold your baby for early skin-to-skin bonding.',
        'Pack loose high-waisted cotton garments so nothing rubs an incision if a C-section becomes safest.',
      ],
    ),
    _CareGuide(
      title: 'Blood pressure & sugar watch',
      subtitle: 'Key third-trimester targets and warning symptoms',
      assetPath: 'assets/images/goals/vitals_labs.png',
      iconBg: Color(0xFFFDEBF1),
      points: [
        'Typical pregnancy targets: BP below 140/90 mmHg and fasting glucose under 95 mg/dL (unless your OB specifies tighter goals).',
        'Report persistent headache, visual spots, sudden facial/hand swelling, or upper right abdominal discomfort right away.',
        'Pair complex carbohydrates with protein and short post-meal walks to steady post-meal blood sugar.',
      ],
    ),
    _CareGuide(
      title: 'Rest, posture & pelvic readiness',
      subtitle: 'Gentle daily habits for late-pregnancy comfort',
      assetPath: 'assets/images/goals/well_being.png',
      iconBg: Color(0xFFFFF1E6),
      points: [
        'Sleep on your left or right side with a pillow between your knees to support healthy uteroplacental blood flow.',
        'Practice gentle pelvic tilts, cat-cow stretches, and relaxed pelvic-floor release breaths (with your doctor’s approval).',
        'Share household tasks and hospital logistics early so your final weeks feel supported and unhurried.',
      ],
    ),
  ];

  int _categoryIndex = 0;

  void _deleteChecklistItem(String id) {
    final removedRecord = AppState.instance.removeChecklistItem(id);
    if (removedRecord == null || !mounted) return;
    final (removedIndex, removedItem) = removedRecord;
    final palette = AppPalette.of(context);

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            'Removed "${removedItem.title}"',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.inter(
              fontSize: 13.5,
              color: palette.isDark ? palette.background : Colors.white,
            ),
          ),
          action: SnackBarAction(
            label: 'Undo',
            textColor: palette.isDark
                ? const Color(0xFF7D58B0)
                : const Color(0xFFDCC8F8),
            onPressed: () {
              AppState.instance.restoreChecklistItem(removedIndex, removedItem);
            },
          ),
          behavior: SnackBarBehavior.floating,
          backgroundColor: palette.textPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
  }

  void _openAddItemSheet() {
    final titleCtrl = TextEditingController();
    String chosenCategory = _categories[_categoryIndex];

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
                    'Add checklist item',
                    style: GoogleFonts.outfit(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: palette.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    children: _categories.map((cat) {
                      final active = cat == chosenCategory;
                      return GestureDetector(
                        onTap: () => setSheetState(() => chosenCategory = cat),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: active
                                ? palette.brandPurple
                                : palette.softSurface,
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Text(
                            cat,
                            style: GoogleFonts.inter(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w500,
                              color: active ? Colors.white : palette.textMid,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: titleCtrl,
                    autofocus: true,
                    style: GoogleFonts.inter(
                      fontSize: 15,
                      color: palette.textPrimary,
                    ),
                    decoration: InputDecoration(
                      hintText: 'e.g. Pack nursing pillow',
                      hintStyle: GoogleFonts.inter(
                        fontSize: 14,
                        color: palette.textSecondary.withValues(alpha: 0.45),
                      ),
                      filled: true,
                      fillColor: palette.fieldFill,
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 14,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(color: palette.border),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(
                          color: palette.brandPurple,
                          width: 1.4,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      onPressed: () {
                        if (titleCtrl.text.trim().isEmpty) return;
                        AppState.instance.addChecklistItem(
                          category: chosenCategory,
                          title: titleCtrl.text,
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
                        'Add to checklist',
                        style: GoogleFonts.inter(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _openGuideSheet(_CareGuide guide) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final palette = AppPalette.of(ctx);
        final bottomPad = MediaQuery.paddingOf(ctx).bottom;

        return Container(
          padding: EdgeInsets.fromLTRB(24, 20, 24, 28 + bottomPad),
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          ),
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
                    width: 52,
                    height: 52,
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: palette.isDark
                          ? guide.iconBg.withValues(alpha: 0.18)
                          : guide.iconBg,
                      shape: BoxShape.circle,
                    ),
                    child: Image.asset(guide.assetPath, fit: BoxFit.contain),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          guide.title,
                          style: GoogleFonts.outfit(
                            fontSize: 21,
                            fontWeight: FontWeight.w700,
                            color: palette.textPrimary,
                          ),
                        ),
                        Text(
                          guide.subtitle,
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
              const SizedBox(height: 18),
              ...guide.points.map(
                (pt) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Icon(
                          Icons.circle,
                          size: 7,
                          color: palette.brandPurple,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          pt,
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            color: palette.textMid,
                            height: 1.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: palette.brandPurple,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: const StadiumBorder(),
                  ),
                  child: Text(
                    'Done',
                    style: GoogleFonts.inter(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ],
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
        final allItems = state.checklist;
        final completedTotal = allItems.where((i) => i.completed).length;
        final progress =
            allItems.isEmpty ? 0.0 : completedTotal / allItems.length;
        final activeCategory = _categories[_categoryIndex];
        final visibleItems =
            allItems.where((i) => i.category == activeCategory).toList();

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
                                'Prep & Care',
                                style: GoogleFonts.outfit(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w700,
                                  color: palette.textPrimary,
                                  letterSpacing: -0.5,
                                ),
                              ),
                              Text(
                                'Birth checklist, hospital bag & labor guides',
                                style: GoogleFonts.inter(
                                  fontSize: 13,
                                  color: palette.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        TextButton.icon(
                          onPressed: _openAddItemSheet,
                          style: TextButton.styleFrom(
                            foregroundColor: palette.linkPurple,
                            backgroundColor: palette.softSurface,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 11,
                              vertical: 6,
                            ),
                            shape: const StadiumBorder(),
                          ),
                          icon: const Icon(Icons.add_rounded, size: 16),
                          label: Text(
                            'Add',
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
                  padding: const EdgeInsets.fromLTRB(20, 6, 20, 28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Overall readiness card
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
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    'Delivery readiness',
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.outfit(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600,
                                      color: palette.textPrimary,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '$completedTotal / ${allItems.length} ready',
                                  style: GoogleFonts.inter(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                    color: palette.linkPurple,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: LinearProgressIndicator(
                                value: progress,
                                minHeight: 7,
                                backgroundColor: palette.softSurface,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  palette.brandPurple,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Category switcher
                      Container(
                        height: 44,
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: palette.softSurface,
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Row(
                          children: List.generate(_categories.length, (i) {
                            final selected = i == _categoryIndex;
                            return Expanded(
                              child: GestureDetector(
                                onTap: () =>
                                    setState(() => _categoryIndex = i),
                                behavior: HitTestBehavior.opaque,
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 180),
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: selected
                                        ? palette.surface
                                        : Colors.transparent,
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
                                    _categories[i],
                                    style: GoogleFonts.inter(
                                      fontSize: 12.5,
                                      fontWeight: selected
                                          ? FontWeight.w500
                                          : FontWeight.w400,
                                      color: selected
                                          ? palette.textPrimary
                                          : palette.textSecondary,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }),
                        ),
                      ),
                      const SizedBox(height: 14),

                      if (visibleItems.isEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 22,
                          ),
                          decoration: BoxDecoration(
                            color: palette.softSurface,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: palette.border),
                          ),
                          child: Text(
                            'No items in $activeCategory — tap + Add above to create one.',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.inter(
                              fontSize: 13.5,
                              color: palette.textSecondary,
                            ),
                          ),
                        ),

                      ...visibleItems.map((item) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Dismissible(
                            key: ValueKey(item.id),
                            direction: DismissDirection.endToStart,
                            onDismissed: (_) => _deleteChecklistItem(item.id),
                            background: Container(
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 20),
                              decoration: BoxDecoration(
                                color: Colors.red.shade400,
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: const Icon(
                                Icons.delete_outline_rounded,
                                color: Colors.white,
                                size: 22,
                              ),
                            ),
                            child: GestureDetector(
                              onTap: () => state.toggleChecklistItem(item.id),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 180),
                                padding:
                                    const EdgeInsets.fromLTRB(15, 13, 10, 13),
                                decoration: BoxDecoration(
                                  color: item.completed
                                      ? (palette.isDark
                                          ? const Color(0xFF282038)
                                          : palette.fieldFill)
                                      : palette.surface,
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(
                                    color: item.completed
                                        ? palette.brandPurple
                                        : palette.border,
                                    width: item.completed ? 1.4 : 1.0,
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
                                            item.title,
                                            style: GoogleFonts.inter(
                                              fontSize: 14.5,
                                              fontWeight: FontWeight.w500,
                                              color: palette.textPrimary,
                                            ),
                                          ),
                                          const SizedBox(height: 3),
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
                                    const SizedBox(width: 8),
                                    AnimatedContainer(
                                      duration:
                                          const Duration(milliseconds: 180),
                                      width: 22,
                                      height: 22,
                                      decoration: BoxDecoration(
                                        color: item.completed
                                            ? palette.brandPurple
                                            : Colors.transparent,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: item.completed
                                              ? palette.brandPurple
                                              : palette.border,
                                          width: 1.5,
                                        ),
                                      ),
                                      child: item.completed
                                          ? const Icon(
                                              Icons.check_rounded,
                                              size: 14,
                                              color: Colors.white,
                                            )
                                          : null,
                                    ),
                                    const SizedBox(width: 4),
                                    IconButton(
                                      tooltip: 'Delete item',
                                      onPressed: () =>
                                          _deleteChecklistItem(item.id),
                                      visualDensity: VisualDensity.compact,
                                      splashRadius: 18,
                                      icon: Icon(
                                        Icons.delete_outline_rounded,
                                        size: 19,
                                        color: palette.textSecondary
                                            .withValues(alpha: 0.75),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      }),

                      const SizedBox(height: 18),
                      Text(
                        'Maternal care guides',
                        style: GoogleFonts.outfit(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: palette.textPrimary,
                          letterSpacing: -0.4,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Tap any topic for calm, practical third-trimester guidance.',
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          color: palette.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 12),

                      ..._guides.map(
                        (guide) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: GestureDetector(
                            onTap: () => _openGuideSheet(guide),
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
                                    width: 52,
                                    height: 52,
                                    padding: const EdgeInsets.all(9),
                                    decoration: BoxDecoration(
                                      color: palette.isDark
                                          ? guide.iconBg
                                              .withValues(alpha: 0.18)
                                          : guide.iconBg,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Image.asset(
                                      guide.assetPath,
                                      fit: BoxFit.contain,
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          guide.title,
                                          style: GoogleFonts.inter(
                                            fontSize: 14.5,
                                            fontWeight: FontWeight.w500,
                                            color: palette.textPrimary,
                                          ),
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          guide.subtitle,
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
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
