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
  bool _isDeleteMode = false;
  final Set<String> _selectedForDelete = <String>{};

  void _enterDeleteMode() {
    setState(() {
      _isDeleteMode = true;
      _selectedForDelete.clear();
    });
  }

  void _exitDeleteMode() {
    setState(() {
      _isDeleteMode = false;
      _selectedForDelete.clear();
    });
  }

  void _toggleSelectForDelete(String id) {
    setState(() {
      if (_selectedForDelete.contains(id)) {
        _selectedForDelete.remove(id);
      } else {
        _selectedForDelete.add(id);
      }
    });
  }

  void _toggleSelectAll(List<PrepChecklistItem> allItems) {
    setState(() {
      if (_selectedForDelete.length == allItems.length) {
        _selectedForDelete.clear();
      } else {
        _selectedForDelete
          ..clear()
          ..addAll(allItems.map((e) => e.id));
      }
    });
  }

  Future<void> _confirmBatchDelete(List<PrepChecklistItem> allItems) async {
    if (_selectedForDelete.isEmpty) return;

    final selectedItems =
        allItems.where((i) => _selectedForDelete.contains(i.id)).toList();
    if (selectedItems.isEmpty) return;

    final breakdownParts = <String>[];
    for (final cat in _categories) {
      final count = selectedItems.where((i) => i.category == cat).length;
      if (count > 0) {
        breakdownParts.add('$count from $cat');
      }
    }
    final breakdownText = breakdownParts.join(', ');
    final total = selectedItems.length;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) {
        final palette = AppPalette.of(dialogCtx);

        return Dialog(
          backgroundColor: palette.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: BorderSide(color: palette.border),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 22, 22, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: palette.softSurface,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.remove_circle_outline_rounded,
                        size: 21,
                        color: palette.brandPurple,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Delete $total ${total == 1 ? 'item' : 'items'}?',
                        style: GoogleFonts.outfit(
                          fontSize: 21,
                          fontWeight: FontWeight.w700,
                          color: palette.textPrimary,
                          letterSpacing: -0.3,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  'Selected: $breakdownText.\nAre you sure you want to delete ${total == 1 ? 'this item' : 'these items'}?',
                  style: GoogleFonts.inter(
                    fontSize: 13.5,
                    color: palette.textSecondary,
                    height: 1.48,
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 44,
                        child: OutlinedButton(
                          onPressed: () => Navigator.of(dialogCtx).pop(false),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: palette.textPrimary,
                            side: BorderSide(color: palette.border),
                            shape: const StadiumBorder(),
                          ),
                          child: Text(
                            'Cancel',
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: SizedBox(
                        height: 44,
                        child: ElevatedButton(
                          onPressed: () => Navigator.of(dialogCtx).pop(true),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: palette.brandPurple,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: const StadiumBorder(),
                          ),
                          child: Text(
                            'Delete',
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );

    if (confirmed == true && mounted) {
      final removed = AppState.instance.removeChecklistItems(_selectedForDelete);
      _exitDeleteMode();
      if (removed > 0) {
        final palette = AppPalette.of(context);
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(
                'Deleted $removed ${removed == 1 ? 'item' : 'items'}',
                style: GoogleFonts.inter(
                  fontSize: 13.5,
                  color: palette.isDark ? palette.background : Colors.white,
                ),
              ),
              behavior: SnackBarBehavior.floating,
              backgroundColor: palette.textPrimary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          );
      }
    }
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

        return Scaffold(
          backgroundColor: palette.background,
          body: Column(
            children: [
              // Top gradient header with "- Del" & "+ Add" pills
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
                    padding: const EdgeInsets.fromLTRB(18, 10, 16, 12),
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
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
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Prep & Care',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.outfit(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w700,
                                  color: palette.textPrimary,
                                  letterSpacing: -0.5,
                                ),
                              ),
                              Text(
                                _isDeleteMode
                                    ? 'Select across all 3 lists'
                                    : 'Checklists & labor guides',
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
                        const SizedBox(width: 6),
                        if (_isDeleteMode)
                          _HeaderActionPill(
                            icon: Icons.close_rounded,
                            label: 'Cancel',
                            onTap: _exitDeleteMode,
                          )
                        else ...[
                          _HeaderActionPill(
                            icon: Icons.remove_rounded,
                            label: 'Del',
                            onTap: allItems.isEmpty ? null : _enterDeleteMode,
                          ),
                          const SizedBox(width: 6),
                          _HeaderActionPill(
                            icon: Icons.add_rounded,
                            label: 'Add',
                            onTap: _openAddItemSheet,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),

              Expanded(
                child: _isDeleteMode
                    ? _buildMultiDeleteBody(palette, allItems)
                    : _buildNormalBody(
                        palette: palette,
                        state: state,
                        allItems: allItems,
                        completedTotal: completedTotal,
                        progress: progress,
                      ),
              ),

              // Sticky confirmation bar while selecting items to delete
              if (_isDeleteMode)
                Container(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
                  decoration: BoxDecoration(
                    color: palette.surface,
                    border: Border(top: BorderSide(color: palette.border)),
                    boxShadow: [
                      BoxShadow(
                        color: palette.subtleShadow,
                        blurRadius: 12,
                        offset: const Offset(0, -3),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 46,
                          child: OutlinedButton(
                            onPressed: _exitDeleteMode,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: palette.textPrimary,
                              side: BorderSide(color: palette.border),
                              shape: const StadiumBorder(),
                            ),
                            child: Text(
                              'Cancel',
                              style: GoogleFonts.inter(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: SizedBox(
                          height: 46,
                          child: ElevatedButton(
                            onPressed: _selectedForDelete.isEmpty
                                ? null
                                : () => _confirmBatchDelete(allItems),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: palette.brandPurple,
                              disabledBackgroundColor:
                                  palette.brandPurple.withValues(alpha: 0.30),
                              foregroundColor: Colors.white,
                              disabledForegroundColor:
                                  Colors.white.withValues(alpha: 0.72),
                              elevation: 0,
                              shape: const StadiumBorder(),
                            ),
                            child: Text(
                              _selectedForDelete.isEmpty
                                  ? 'Select items'
                                  : 'Delete (${_selectedForDelete.length})',
                              style: GoogleFonts.inter(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  /// Unified scrollable view showing all 3 categories together so the user can
  /// pick items across Birth Plan, Hospital Bag, and Baby Essentials at once.
  Widget _buildMultiDeleteBody(
    AppPalette palette,
    List<PrepChecklistItem> allItems,
  ) {
    final allSelected =
        allItems.isNotEmpty && _selectedForDelete.length == allItems.length;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            decoration: BoxDecoration(
              color: palette.softSurface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: palette.border),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Scroll through all 3 lists and tap items to remove.',
                    style: GoogleFonts.inter(
                      fontSize: 12.5,
                      color: palette.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () => _toggleSelectAll(allItems),
                  child: Text(
                    allSelected ? 'Clear all' : 'Select all',
                    style: GoogleFonts.inter(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: palette.linkPurple,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          ..._categories.map((category) {
            final categoryItems =
                allItems.where((i) => i.category == category).toList();
            final selectedInCat = categoryItems
                .where((i) => _selectedForDelete.contains(i.id))
                .length;

            return Padding(
              padding: const EdgeInsets.only(bottom: 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          category,
                          style: GoogleFonts.outfit(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: palette.textPrimary,
                            letterSpacing: -0.3,
                          ),
                        ),
                      ),
                      if (selectedInCat > 0)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: palette.softSurface,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '$selectedInCat selected',
                            style: GoogleFonts.inter(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w500,
                              color: palette.linkPurple,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  if (categoryItems.isEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        color: palette.softSurface,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        'No items in $category',
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          color: palette.textSecondary,
                        ),
                      ),
                    )
                  else
                    ...categoryItems.map((item) {
                      final chosen = _selectedForDelete.contains(item.id);
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: GestureDetector(
                          onTap: () => _toggleSelectForDelete(item.id),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 160),
                            padding: const EdgeInsets.all(15),
                            decoration: BoxDecoration(
                              color: chosen
                                  ? (palette.isDark
                                      ? const Color(0xFF282038)
                                      : palette.fieldFill)
                                  : palette.surface,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: chosen
                                    ? palette.brandPurple
                                    : palette.border,
                                width: chosen ? 1.5 : 1.0,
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
                                const SizedBox(width: 12),
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 160),
                                  width: 22,
                                  height: 22,
                                  decoration: BoxDecoration(
                                    color: chosen
                                        ? palette.brandPurple
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(
                                      color: chosen
                                          ? palette.brandPurple
                                          : palette.border,
                                      width: 1.5,
                                    ),
                                  ),
                                  child: chosen
                                      ? const Icon(
                                          Icons.check_rounded,
                                          size: 15,
                                          color: Colors.white,
                                        )
                                      : null,
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildNormalBody({
    required AppPalette palette,
    required AppState state,
    required List<PrepChecklistItem> allItems,
    required int completedTotal,
    required double progress,
  }) {
    final activeCategory = _categories[_categoryIndex];
    final visibleItems =
        allItems.where((i) => i.category == activeCategory).toList();

    return SingleChildScrollView(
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
                    onTap: () => setState(() => _categoryIndex = i),
                    behavior: HitTestBehavior.opaque,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color:
                            selected ? palette.surface : Colors.transparent,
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
                          fontWeight:
                              selected ? FontWeight.w500 : FontWeight.w400,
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
              child: GestureDetector(
                onTap: () => state.toggleChecklistItem(item.id),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.all(15),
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
                          crossAxisAlignment: CrossAxisAlignment.start,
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
                      const SizedBox(width: 12),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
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
                    ],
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
                              ? guide.iconBg.withValues(alpha: 0.18)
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
                          crossAxisAlignment: CrossAxisAlignment.start,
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
    );
  }
}

class _HeaderActionPill extends StatelessWidget {
  const _HeaderActionPill({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final enabled = onTap != null;

    return TextButton.icon(
      onPressed: onTap,
      style: TextButton.styleFrom(
        foregroundColor: enabled
            ? palette.linkPurple
            : palette.textSecondary.withValues(alpha: 0.4),
        backgroundColor: palette.softSurface,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        shape: const StadiumBorder(),
      ),
      icon: Icon(icon, size: 15),
      label: Text(
        label,
        style: GoogleFonts.inter(
          fontSize: 12.5,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
