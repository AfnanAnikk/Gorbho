import 'package:flutter/material.dart';

import 'delivery_assessment.dart';
import 'onboarding_data.dart';

class BpLogEntry {
  const BpLogEntry({
    required this.systolic,
    required this.diastolic,
    required this.recordedAt,
    this.note,
  });

  final int systolic;
  final int diastolic;
  final DateTime recordedAt;
  final String? note;

  String get statusLabel {
    if (systolic >= 140 || diastolic >= 90) return 'Elevated';
    if (systolic >= 130 || diastolic >= 85) return 'Watch';
    return 'Normal';
  }

  bool get isElevated => systolic >= 140 || diastolic >= 90;
}

class SugarLogEntry {
  const SugarLogEntry({
    required this.mgDl,
    required this.contextLabel,
    required this.recordedAt,
  });

  final int mgDl;
  /// e.g. 'Fasting' or 'Post-meal'
  final String contextLabel;
  final DateTime recordedAt;

  bool get isFasting => contextLabel == 'Fasting';

  String get statusLabel {
    final limit = isFasting ? 95 : 140;
    if (mgDl >= limit + 20) return 'Elevated';
    if (mgDl >= limit) return 'Borderline';
    return 'In target';
  }
}

class WeightLogEntry {
  const WeightLogEntry({
    required this.weightKg,
    required this.week,
    required this.recordedAt,
  });

  final double weightKg;
  final int week;
  final DateTime recordedAt;
}

class PrepChecklistItem {
  PrepChecklistItem({
    required this.id,
    required this.category,
    required this.title,
    required this.subtitle,
    this.completed = false,
  });

  final String id;
  /// 'Birth Plan', 'Hospital Bag', or 'Baby Essentials'
  final String category;
  final String title;
  final String subtitle;
  bool completed;
}

/// Central reactive session store holding onboarding answers, user profile,
/// logged maternal vitals, birth-prep progress, and ML delivery predictions.
class AppState extends ChangeNotifier {
  AppState() {
    _seedInitialData();
  }

  static final AppState instance = AppState();

  ThemeMode _themeMode = ThemeMode.system;
  ThemeMode get themeMode => _themeMode;

  String _fullName = 'Nusrat Jahan';
  String get fullName => _fullName;

  String _email = 'nusrat@gorbho.app';
  String get email => _email;

  String _authProvider = 'Email';
  String get authProvider => _authProvider;

  bool _isAuthenticated = false;
  bool get isAuthenticated => _isAuthenticated;

  OnboardingData _onboarding = OnboardingData(
    goals: {'delivery_outlook', 'track_pregnancy', 'vitals_labs'},
    birthYear: 1998,
    heightCm: 160,
    weightKg: 62.0,
    useMetric: true,
  );
  OnboardingData get onboarding => _onboarding;

  int _gestationalWeek = 32;
  int get gestationalWeek => _gestationalWeek;

  int _todayKickCount = 8;
  int get todayKickCount => _todayKickCount;

  String _todayMood = 'Calm';
  String get todayMood => _todayMood;

  int _previousBirths = 0;
  int get previousBirths => _previousBirths;

  int _priorCSections = 0;
  int get priorCSections => _priorCSections;

  FetalPresentation _presentation = FetalPresentation.cephalic;
  FetalPresentation get presentation => _presentation;

  final Set<String> _riskFactors = <String>{};
  Set<String> get riskFactors => Set.unmodifiable(_riskFactors);

  final List<BpLogEntry> _bpLogs = [];
  List<BpLogEntry> get bpLogs => List.unmodifiable(_bpLogs);

  final List<SugarLogEntry> _sugarLogs = [];
  List<SugarLogEntry> get sugarLogs => List.unmodifiable(_sugarLogs);

  final List<WeightLogEntry> _weightLogs = [];
  List<WeightLogEntry> get weightLogs => List.unmodifiable(_weightLogs);

  final List<PrepChecklistItem> _checklist = [];
  List<PrepChecklistItem> get checklist => List.unmodifiable(_checklist);

  DeliveryPredictionResult? _latestPrediction;
  DeliveryPredictionResult? get latestPrediction => _latestPrediction;

  int get maternalAge {
    final year = _onboarding.birthYear;
    final nowYear = DateTime.now().year;
    if (year == null) return 28;
    return (nowYear - year).clamp(15, 55);
  }

  double get bmi {
    final h = _onboarding.heightCm / 100.0;
    if (h <= 0) return 22.0;
    return _onboarding.weightKg / (h * h);
  }

  int get weeksRemaining => (40 - _gestationalWeek).clamp(0, 36);

  String get trimesterLabel {
    if (_gestationalWeek <= 13) return 'First Trimester';
    if (_gestationalWeek <= 27) return 'Second Trimester';
    return 'Third Trimester';
  }

  BpLogEntry get latestBp => _bpLogs.first;
  SugarLogEntry get latestSugar => _sugarLogs.first;

  String formatWeight(double kg) {
    if (_onboarding.useMetric) {
      return '${kg.toStringAsFixed(1)} kg';
    }
    final lbs = kg * 2.20462;
    return '${lbs.toStringAsFixed(1)} lbs';
  }

  String get formattedHeight {
    final cm = _onboarding.heightCm;
    if (_onboarding.useMetric) return '$cm cm';
    final totalInches = (cm / 2.54).round();
    final ft = totalInches ~/ 12;
    final inches = totalInches % 12;
    return "$ft'$inches\"";
  }

  void _seedInitialData() {
    final now = DateTime.now();
    _bpLogs.addAll([
      BpLogEntry(
        systolic: 118,
        diastolic: 76,
        recordedAt: now.subtract(const Duration(hours: 4)),
        note: 'Morning rest',
      ),
      BpLogEntry(
        systolic: 120,
        diastolic: 78,
        recordedAt: now.subtract(const Duration(days: 2)),
        note: 'Routine check',
      ),
      BpLogEntry(
        systolic: 116,
        diastolic: 74,
        recordedAt: now.subtract(const Duration(days: 5)),
        note: 'After walk',
      ),
    ]);

    _sugarLogs.addAll([
      SugarLogEntry(
        mgDl: 91,
        contextLabel: 'Fasting',
        recordedAt: now.subtract(const Duration(hours: 5)),
      ),
      SugarLogEntry(
        mgDl: 122,
        contextLabel: 'Post-meal',
        recordedAt: now.subtract(const Duration(days: 1, hours: 6)),
      ),
      SugarLogEntry(
        mgDl: 89,
        contextLabel: 'Fasting',
        recordedAt: now.subtract(const Duration(days: 3)),
      ),
    ]);

    _weightLogs.addAll([
      WeightLogEntry(
        weightKg: 62.0,
        week: 32,
        recordedAt: now.subtract(const Duration(days: 1)),
      ),
      WeightLogEntry(
        weightKg: 61.4,
        week: 30,
        recordedAt: now.subtract(const Duration(days: 14)),
      ),
      WeightLogEntry(
        weightKg: 60.6,
        week: 28,
        recordedAt: now.subtract(const Duration(days: 28)),
      ),
    ]);

    _checklist.addAll([
      PrepChecklistItem(
        id: 'bp_1',
        category: 'Birth Plan',
        title: 'Discuss delivery preferences with OB-GYN',
        subtitle: 'Review normal trial-of-labor vs. standby C-section plan',
        completed: true,
      ),
      PrepChecklistItem(
        id: 'bp_2',
        category: 'Birth Plan',
        title: 'Choose birth companion & hospital route',
        subtitle: 'Confirm primary & backup transport for labor onset',
        completed: true,
      ),
      PrepChecklistItem(
        id: 'bp_3',
        category: 'Birth Plan',
        title: 'Select pain-relief & mobility preferences',
        subtitle: 'Breathing, active positions, epidural, or spinal options',
      ),
      PrepChecklistItem(
        id: 'bp_4',
        category: 'Birth Plan',
        title: 'Confirm immediate skin-to-skin & feeding plan',
        subtitle: 'Golden-hour bonding for both vaginal & cesarean birth',
      ),
      PrepChecklistItem(
        id: 'hb_1',
        category: 'Hospital Bag',
        title: 'Prenatal records, lab reports & ID folder',
        subtitle: 'Ultrasound scans, blood group card, BP/glucose logs',
        completed: true,
      ),
      PrepChecklistItem(
        id: 'hb_2',
        category: 'Hospital Bag',
        title: 'Comfortable maternity gowns & nursingwear',
        subtitle: 'High-waisted soft cotton wear (gentle on C-section scar too)',
      ),
      PrepChecklistItem(
        id: 'hb_3',
        category: 'Hospital Bag',
        title: 'Postpartum recovery essentials & toiletries',
        subtitle: 'Maternity pads, lip balm, water bottle, phone charger',
      ),
      PrepChecklistItem(
        id: 'be_1',
        category: 'Baby Essentials',
        title: 'Pre-washed cotton onesies, mittens & cap',
        subtitle: '3–4 soft newborn sets + breathable swaddle blankets',
        completed: true,
      ),
      PrepChecklistItem(
        id: 'be_2',
        category: 'Baby Essentials',
        title: 'Newborn diapers & fragrance-free wipes',
        subtitle: 'Pack size-0 / newborn diapers for the first 48 hours',
      ),
      PrepChecklistItem(
        id: 'be_3',
        category: 'Baby Essentials',
        title: 'Going-home outfit & safe travel carrier',
        subtitle: 'Weather-appropriate wrap for discharge day',
      ),
    ]);

    _recomputeInitialPrediction();
  }

  void _recomputeInitialPrediction() {
    final fasting = _sugarLogs.firstWhere(
      (e) => e.isFasting,
      orElse: () => _sugarLogs.first,
    );
    _latestPrediction = DeliveryPredictionEngine.evaluate(
      DeliveryAssessmentInput(
        maternalAge: maternalAge,
        heightCm: _onboarding.heightCm,
        weightKg: _onboarding.weightKg,
        gestationalWeek: _gestationalWeek,
        previousBirths: _previousBirths,
        priorCSections: _priorCSections,
        systolicBp: latestBp.systolic,
        diastolicBp: latestBp.diastolic,
        fastingSugarMgDl: fasting.mgDl,
        presentation: _presentation,
        riskFactors: _riskFactors,
      ),
    );
  }

  void setThemeMode(ThemeMode mode) {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
  }

  void completeAuth({
    String? fullName,
    String? email,
    String provider = 'Email',
    OnboardingData? onboardingData,
  }) {
    if (email != null && email.trim().isNotEmpty) {
      _email = email.trim();
      if (fullName == null || fullName.trim().isEmpty) {
        final local = _email.split('@').first.replaceAll(RegExp(r'[._-]+'), ' ');
        final words = local
            .split(' ')
            .where((w) => w.isNotEmpty)
            .map((w) => '${w[0].toUpperCase()}${w.substring(1)}')
            .join(' ');
        if (words.isNotEmpty) _fullName = words;
      }
    }
    if (fullName != null && fullName.trim().isNotEmpty) {
      _fullName = fullName.trim();
    }
    _authProvider = provider;
    _isAuthenticated = true;

    if (onboardingData != null) {
      _onboarding = OnboardingData(
        goals: onboardingData.goals.isNotEmpty
            ? Set<String>.from(onboardingData.goals)
            : {'delivery_outlook', 'track_pregnancy', 'vitals_labs'},
        birthYear: onboardingData.birthYear ?? _onboarding.birthYear,
        heightCm: onboardingData.heightCm,
        weightKg: onboardingData.weightKg,
        useMetric: onboardingData.useMetric,
      );

      // Keep top weight log synced with user's onboarding weight.
      if (_weightLogs.isNotEmpty) {
        _weightLogs[0] = WeightLogEntry(
          weightKg: _onboarding.weightKg,
          week: _gestationalWeek,
          recordedAt: DateTime.now(),
        );
      }
    }

    _recomputeInitialPrediction();
    notifyListeners();
  }

  void signOut() {
    _isAuthenticated = false;
    notifyListeners();
  }

  void updateProfile({
    String? fullName,
    int? birthYear,
    int? heightCm,
    double? weightKg,
    int? gestationalWeek,
    bool? useMetric,
  }) {
    if (fullName != null && fullName.trim().isNotEmpty) {
      _fullName = fullName.trim();
    }
    if (birthYear != null) _onboarding.birthYear = birthYear;
    if (heightCm != null) _onboarding.heightCm = heightCm;
    if (weightKg != null) _onboarding.weightKg = weightKg;
    if (gestationalWeek != null) {
      _gestationalWeek = gestationalWeek.clamp(4, 42);
    }
    if (useMetric != null) _onboarding.useMetric = useMetric;
    _recomputeInitialPrediction();
    notifyListeners();
  }

  void toggleGoal(String goalId) {
    if (_onboarding.goals.contains(goalId)) {
      if (_onboarding.goals.length > 1) {
        _onboarding.goals.remove(goalId);
      }
    } else {
      _onboarding.goals.add(goalId);
    }
    notifyListeners();
  }

  void setUnitPreference(bool metric) {
    if (_onboarding.useMetric == metric) return;
    _onboarding.useMetric = metric;
    notifyListeners();
  }

  void addBpLog({
    required int systolic,
    required int diastolic,
    String? note,
  }) {
    _bpLogs.insert(
      0,
      BpLogEntry(
        systolic: systolic,
        diastolic: diastolic,
        recordedAt: DateTime.now(),
        note: note,
      ),
    );
    _recomputeInitialPrediction();
    notifyListeners();
  }

  void addSugarLog({
    required int mgDl,
    required String contextLabel,
  }) {
    _sugarLogs.insert(
      0,
      SugarLogEntry(
        mgDl: mgDl,
        contextLabel: contextLabel,
        recordedAt: DateTime.now(),
      ),
    );
    _recomputeInitialPrediction();
    notifyListeners();
  }

  void addWeightLog(double weightKg) {
    _onboarding.weightKg = weightKg;
    _weightLogs.insert(
      0,
      WeightLogEntry(
        weightKg: weightKg,
        week: _gestationalWeek,
        recordedAt: DateTime.now(),
      ),
    );
    _recomputeInitialPrediction();
    notifyListeners();
  }

  void incrementKickCount() {
    _todayKickCount++;
    notifyListeners();
  }

  void resetKickCount() {
    _todayKickCount = 0;
    notifyListeners();
  }

  void setTodayMood(String mood) {
    _todayMood = mood;
    notifyListeners();
  }

  void toggleChecklistItem(String id) {
    final idx = _checklist.indexWhere((item) => item.id == id);
    if (idx < 0) return;
    _checklist[idx].completed = !_checklist[idx].completed;
    notifyListeners();
  }

  void addChecklistItem({
    required String category,
    required String title,
    String subtitle = 'Personal note',
  }) {
    _checklist.add(
      PrepChecklistItem(
        id: 'custom_${DateTime.now().millisecondsSinceEpoch}',
        category: category,
        title: title.trim(),
        subtitle: subtitle,
      ),
    );
    notifyListeners();
  }

  int removeChecklistItems(Set<String> ids) {
    if (ids.isEmpty) return 0;
    final before = _checklist.length;
    _checklist.removeWhere((item) => ids.contains(item.id));
    final removed = before - _checklist.length;
    if (removed > 0) {
      notifyListeners();
    }
    return removed;
  }

  DeliveryPredictionResult runDeliveryAssessment({
    required int maternalAge,
    required int heightCm,
    required double weightKg,
    required int gestationalWeek,
    required int previousBirths,
    required int priorCSections,
    required int systolicBp,
    required int diastolicBp,
    required int fastingSugarMgDl,
    required FetalPresentation presentation,
    required Set<String> riskFactors,
  }) {
    _gestationalWeek = gestationalWeek.clamp(4, 42);
    _onboarding.heightCm = heightCm;
    _onboarding.weightKg = weightKg;
    _onboarding.birthYear = DateTime.now().year - maternalAge;
    _previousBirths = previousBirths;
    _priorCSections = priorCSections;
    _presentation = presentation;
    _riskFactors
      ..clear()
      ..addAll(riskFactors);

    final input = DeliveryAssessmentInput(
      maternalAge: maternalAge,
      heightCm: heightCm,
      weightKg: weightKg,
      gestationalWeek: _gestationalWeek,
      previousBirths: previousBirths,
      priorCSections: priorCSections,
      systolicBp: systolicBp,
      diastolicBp: diastolicBp,
      fastingSugarMgDl: fastingSugarMgDl,
      presentation: presentation,
      riskFactors: Set<String>.from(riskFactors),
    );

    final result = DeliveryPredictionEngine.evaluate(input);
    _latestPrediction = result;
    notifyListeners();
    return result;
  }

  /// Async delivery assessment backed by the on-device LightGBM v4 models.
  Future<DeliveryPredictionResult> evaluateDeliveryWithModel({
    required int maternalAge,
    required int heightCm,
    required double weightKg,
    required int previousBirths,
    required int priorCSections,
    required int systolicBp,
    required int diastolicBp,
    required int fastingSugarMgDl,
    required FetalPresentation presentation,
    required Set<String> riskFactors,
    double? efwGrams,
    bool inductionBooked = false,
  }) async {
    _previousBirths = previousBirths;
    _priorCSections = priorCSections;
    _presentation = presentation;
    _riskFactors
      ..clear()
      ..addAll(riskFactors);

    final input = DeliveryAssessmentInput(
      maternalAge: maternalAge,
      heightCm: heightCm,
      weightKg: weightKg,
      gestationalWeek: _gestationalWeek,
      previousBirths: previousBirths,
      priorCSections: priorCSections,
      systolicBp: systolicBp,
      diastolicBp: diastolicBp,
      fastingSugarMgDl: fastingSugarMgDl,
      presentation: presentation,
      riskFactors: Set<String>.from(riskFactors),
    );

    final result = await DeliveryPredictionEngine.evaluateWithModel(
      input,
      efwGrams: efwGrams,
      inductionBooked: inductionBooked,
    );
    _latestPrediction = result;
    notifyListeners();
    return result;
  }
}
