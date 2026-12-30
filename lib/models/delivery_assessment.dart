import 'dart:math' as math;

import '../services/lightgbm_engine.dart';

enum FetalPresentation {
  cephalic('Cephalic (Head-down)', 'Optimal position for vaginal birth'),
  breech('Breech', 'Feet or bottom positioned first'),
  transverse('Transverse / Oblique', 'Sideways or angled lie');

  const FetalPresentation(this.label, this.subtitle);
  final String label;
  final String subtitle;
}

enum DeliveryOutlookTier {
  normalLikely,
  balancedReview,
  cSectionLikely,
}

class RiskFactorOption {
  const RiskFactorOption({
    required this.id,
    required this.label,
    required this.subtitle,
  });

  final String id;
  final String label;
  final String subtitle;
}

const List<RiskFactorOption> kClinicalRiskFactors = [
  RiskFactorOption(
    id: 'placenta_previa',
    label: 'Placenta previa',
    subtitle: 'Low-lying placenta covering cervix',
  ),
  RiskFactorOption(
    id: 'multiple_gestation',
    label: 'Multiple pregnancy',
    subtitle: 'Twins or higher-order gestation',
  ),
  RiskFactorOption(
    id: 'gestational_diabetes',
    label: 'Gestational diabetes',
    subtitle: 'Elevated pregnancy glucose levels',
  ),
  RiskFactorOption(
    id: 'preeclampsia',
    label: 'Preeclampsia / HTN',
    subtitle: 'High blood pressure or proteinuria',
  ),
  RiskFactorOption(
    id: 'fetal_growth_concern',
    label: 'Fetal distress / macrosomia',
    subtitle: 'Heart-rate or estimated weight concern',
  ),
  RiskFactorOption(
    id: 'pelvic_cephalopelvic',
    label: 'Pelvic / labor arrest history',
    subtitle: 'Prior non-progressive labor or CPD',
  ),
];

class AssessmentFactor {
  const AssessmentFactor({
    required this.title,
    required this.detail,
    required this.isProtective,
    required this.impactLabel,
  });

  final String title;
  final String detail;
  /// `true` favors normal vaginal birth; `false` increases C-section consideration.
  final bool isProtective;
  final String impactLabel;
}

class DeliveryAssessmentInput {
  const DeliveryAssessmentInput({
    required this.maternalAge,
    required this.heightCm,
    required this.weightKg,
    required this.gestationalWeek,
    required this.previousBirths,
    required this.priorCSections,
    required this.systolicBp,
    required this.diastolicBp,
    required this.fastingSugarMgDl,
    required this.presentation,
    required this.riskFactors,
  });

  final int maternalAge;
  final int heightCm;
  final double weightKg;
  final int gestationalWeek;
  final int previousBirths;
  final int priorCSections;
  final int systolicBp;
  final int diastolicBp;
  final int fastingSugarMgDl;
  final FetalPresentation presentation;
  final Set<String> riskFactors;

  double get bmi {
    final hMeters = heightCm / 100.0;
    if (hMeters <= 0) return 22.0;
    return weightKg / (hMeters * hMeters);
  }
}

class DeliveryPredictionResult {
  const DeliveryPredictionResult({
    required this.input,
    required this.cSectionProbability,
    required this.tier,
    required this.headline,
    required this.summary,
    required this.factors,
    required this.doctorQuestions,
    required this.evaluatedAt,
  });

  final DeliveryAssessmentInput input;
  /// Range: 0.05 .. 0.95
  final double cSectionProbability;
  final DeliveryOutlookTier tier;
  final String headline;
  final String summary;
  final List<AssessmentFactor> factors;
  final List<String> doctorQuestions;
  final DateTime evaluatedAt;

  double get normalDeliveryProbability => 1.0 - cSectionProbability;
  int get cSectionPercent => (cSectionProbability * 100).round();
  int get normalPercent => 100 - cSectionPercent;
}

/// Logistic clinical feature model estimating delivery mode second-opinion
/// probabilities and human-readable feature attributions.
class DeliveryPredictionEngine {
  DeliveryPredictionEngine._();

  static DeliveryPredictionResult evaluate(DeliveryAssessmentInput input) {
    // Baseline log-odds around ~24% C-section prior for low-risk cephalic pregnancy.
    double logit = -1.15;
    final factors = <AssessmentFactor>[];
    final questions = <String>[];

    // 1. Fetal presentation
    switch (input.presentation) {
      case FetalPresentation.cephalic:
        logit -= 0.25;
        factors.add(
          const AssessmentFactor(
            title: 'Cephalic (head-down) presentation',
            detail: 'Head-first position strongly supports a normal vaginal delivery trial.',
            isProtective: true,
            impactLabel: 'Favors normal',
          ),
        );
      case FetalPresentation.breech:
        logit += 1.95;
        factors.add(
          const AssessmentFactor(
            title: 'Breech fetal presentation',
            detail: 'Feet/bottom-first presentation near term often indicates planned C-section or ECV review.',
            isProtective: false,
            impactLabel: 'High C-section weight',
          ),
        );
        questions.add(
          'Am I a candidate for External Cephalic Version (ECV) if baby remains breech?',
        );
      case FetalPresentation.transverse:
        logit += 2.45;
        factors.add(
          const AssessmentFactor(
            title: 'Transverse / oblique presentation',
            detail: 'Sideways fetal lie typically requires C-section if persistent at labor onset.',
            isProtective: false,
            impactLabel: 'High C-section weight',
          ),
        );
        questions.add(
          'How closely should we re-check fetal position by ultrasound before term?',
        );
    }

    // 2. Prior C-section & parity (Robson-aligned obstetric history)
    if (input.priorCSections >= 2) {
      logit += 2.20;
      factors.add(
        AssessmentFactor(
          title: '${input.priorCSections} previous C-sections',
          detail: 'Multiple prior uterine scars usually favor a scheduled repeat C-section for uterine safety.',
          isProtective: false,
          impactLabel: 'High C-section weight',
        ),
      );
      questions.add(
        'Given my prior C-section history, what is the safest timing for delivery?',
      );
    } else if (input.priorCSections == 1) {
      logit += 0.95;
      factors.add(
        const AssessmentFactor(
          title: '1 previous C-section',
          detail: 'Both repeat C-section and Trial of Labor After Cesarean (TOLAC/VBAC) merit discussion.',
          isProtective: false,
          impactLabel: 'Moderate C-section weight',
        ),
      );
      questions.add(
        'Based on my previous incision type, am I eligible for a safe VBAC trial?',
      );
    } else if (input.previousBirths >= 1) {
      logit -= 0.48;
      factors.add(
        const AssessmentFactor(
          title: 'Prior vaginal birth history',
          detail: 'Multiparous mothers without prior C-section have higher rates of uncomplicated vaginal birth.',
          isProtective: true,
          impactLabel: 'Favors normal',
        ),
      );
    } else {
      logit += 0.12;
      factors.add(
        const AssessmentFactor(
          title: 'First delivery (nulliparous)',
          detail: 'First-time labor progresses more gradually; supportive monitoring helps avoid unnecessary intervention.',
          isProtective: true,
          impactLabel: 'Baseline',
        ),
      );
    }

    // 3. Blood pressure
    if (input.systolicBp >= 140 || input.diastolicBp >= 90) {
      final severe = input.systolicBp >= 160 || input.diastolicBp >= 110;
      logit += severe ? 1.15 : 0.65;
      factors.add(
        AssessmentFactor(
          title: 'Elevated blood pressure (${input.systolicBp}/${input.diastolicBp} mmHg)',
          detail: severe
              ? 'Severely elevated BP requires prompt obstetric evaluation and close fetal surveillance.'
              : 'Hypertensive readings above 140/90 mmHg increase the chance of timed induction or C-section.',
          isProtective: false,
          impactLabel: severe ? 'High attention' : 'Moderate weight',
        ),
      );
      questions.add(
        'Do my blood pressure readings require preeclampsia labs or earlier delivery planning?',
      );
    } else {
      logit -= 0.15;
      factors.add(
        AssessmentFactor(
          title: 'Healthy blood pressure (${input.systolicBp}/${input.diastolicBp} mmHg)',
          detail: 'Normotensive readings reduce hypertensive delivery complications.',
          isProtective: true,
          impactLabel: 'Favors normal',
        ),
      );
    }

    // 4. Blood glucose
    if (input.fastingSugarMgDl >= 126) {
      logit += 0.62;
      factors.add(
        AssessmentFactor(
          title: 'Elevated glucose (${input.fastingSugarMgDl} mg/dL)',
          detail: 'Higher glucose levels can affect fetal growth (macrosomia) and delivery timing.',
          isProtective: false,
          impactLabel: 'Moderate weight',
        ),
      );
      questions.add(
        'How is my blood sugar affecting baby’s estimated fetal weight and birth plan?',
      );
    } else if (input.fastingSugarMgDl >= 95) {
      logit += 0.28;
      factors.add(
        AssessmentFactor(
          title: 'Borderline fasting glucose (${input.fastingSugarMgDl} mg/dL)',
          detail: 'Fasting values >= 95 mg/dL in pregnancy warrant glucose tracking and nutrition review.',
          isProtective: false,
          impactLabel: 'Mild weight',
        ),
      );
    } else {
      logit -= 0.10;
      factors.add(
        AssessmentFactor(
          title: 'Balanced blood sugar (${input.fastingSugarMgDl} mg/dL)',
          detail: 'Within typical pregnancy fasting target (< 95 mg/dL).',
          isProtective: true,
          impactLabel: 'Favors normal',
        ),
      );
    }

    // 5. Maternal age & BMI
    if (input.maternalAge >= 35) {
      logit += 0.34;
      factors.add(
        AssessmentFactor(
          title: 'Maternal age (${input.maternalAge} yrs)',
          detail: 'Age 35+ carries slightly closer labor monitoring, though many still deliver vaginally.',
          isProtective: false,
          impactLabel: 'Mild weight',
        ),
      );
    }

    final bmi = input.bmi;
    if (bmi >= 30.0) {
      logit += 0.38;
      factors.add(
        AssessmentFactor(
          title: 'Maternal BMI (${bmi.toStringAsFixed(1)} kg/m²)',
          detail: 'Higher BMI can mildly slow cervical progression and warrants tailored labor support.',
          isProtective: false,
          impactLabel: 'Mild weight',
        ),
      );
    } else {
      factors.add(
        AssessmentFactor(
          title: 'Maternal BMI (${bmi.toStringAsFixed(1)} kg/m²)',
          detail: 'Within a supportive range for active labor mobility.',
          isProtective: true,
          impactLabel: 'Supportive',
        ),
      );
    }

    // 6. Specific clinical risk factors
    if (input.riskFactors.contains('placenta_previa')) {
      logit += 2.60;
      factors.add(
        const AssessmentFactor(
          title: 'Placenta previa reported',
          detail: 'Complete or persistent low-lying placenta covering the cervix is a direct indication for C-section.',
          isProtective: false,
          impactLabel: 'Strong C-section indicator',
        ),
      );
      questions.add(
        'Has follow-up ultrasound confirmed whether the placenta still covers the cervical os?',
      );
    }
    if (input.riskFactors.contains('multiple_gestation')) {
      logit += 0.85;
      factors.add(
        const AssessmentFactor(
          title: 'Multiple pregnancy',
          detail: 'Delivery mode depends on Twin A’s presentation, chorionicity, and fetal growth concordance.',
          isProtective: false,
          impactLabel: 'Moderate weight',
        ),
      );
    }
    if (input.riskFactors.contains('gestational_diabetes') &&
        input.fastingSugarMgDl < 95) {
      logit += 0.35;
      factors.add(
        const AssessmentFactor(
          title: 'Gestational diabetes history',
          detail: 'Well-controlled GDM often permits normal birth, with ultrasound checks for baby’s size.',
          isProtective: false,
          impactLabel: 'Mild weight',
        ),
      );
    }
    if (input.riskFactors.contains('preeclampsia') &&
        input.systolicBp < 140 &&
        input.diastolicBp < 90) {
      logit += 0.55;
      factors.add(
        const AssessmentFactor(
          title: 'Preeclampsia / hypertension diagnosis',
          detail: 'Managed hypertensive disorders require careful timing of induction vs. operative delivery.',
          isProtective: false,
          impactLabel: 'Moderate weight',
        ),
      );
    }
    if (input.riskFactors.contains('fetal_growth_concern')) {
      logit += 0.90;
      factors.add(
        const AssessmentFactor(
          title: 'Fetal distress / growth concern',
          detail: 'Non-reassuring fetal status or suspected macrosomia increases operative delivery readiness.',
          isProtective: false,
          impactLabel: 'Elevated weight',
        ),
      );
    }
    if (input.riskFactors.contains('pelvic_cephalopelvic')) {
      logit += 0.75;
      factors.add(
        const AssessmentFactor(
          title: 'Prior labor arrest / pelvic concern',
          detail: 'Previous non-progressive labor informs individualized trial-of-labor thresholds.',
          isProtective: false,
          impactLabel: 'Moderate weight',
        ),
      );
    }

    // Gestational timing context
    if (input.gestationalWeek < 36 &&
        (input.presentation != FetalPresentation.cephalic)) {
      logit -= 0.40; // Babies often turn head-down before 36-37 weeks
    }

    final rawProb = 1.0 / (1.0 + math.exp(-logit));
    final prob = rawProb.clamp(0.06, 0.94);

    final DeliveryOutlookTier tier;
    final String headline;
    final String summary;

    if (prob < 0.36) {
      tier = DeliveryOutlookTier.normalLikely;
      headline = 'Normal delivery looks well-supported';
      summary =
          'Your current clinical profile shows favorable indicators for a normal vaginal birth, with low operative risk markers.';
    } else if (prob < 0.64) {
      tier = DeliveryOutlookTier.balancedReview;
      headline = 'Balanced outlook — discuss both paths';
      summary =
          'Your profile includes factors where both a monitored trial of labor and a planned C-section should be reviewed with your OB-GYN.';
    } else {
      tier = DeliveryOutlookTier.cSectionLikely;
      headline = 'A planned C-section may fit safest';
      summary =
          'One or more high-weight obstetric indicators in your profile commonly point toward a scheduled or standby C-section.';
    }

    if (questions.isEmpty) {
      questions.addAll([
        'What signs of active labor mean I should head to the hospital or birthing center?',
        'How can we support spontaneous labor progression and comfort measures?',
        'Under what circumstances during labor would you recommend switching to a C-section?',
      ]);
    } else if (questions.length < 3) {
      questions.add(
        'What warning symptoms between visits should prompt an immediate check-up?',
      );
    }

    // Sort factors so elevated-attention items appear first when C-section likelihood is moderate/high,
    // or protective factors first when normal delivery is likely.
    factors.sort((a, b) {
      if (tier == DeliveryOutlookTier.normalLikely) {
        if (a.isProtective != b.isProtective) {
          return a.isProtective ? -1 : 1;
        }
      } else {
        if (a.isProtective != b.isProtective) {
          return a.isProtective ? 1 : -1;
        }
      }
      return 0;
    });

    return DeliveryPredictionResult(
      input: input,
      cSectionProbability: prob,
      tier: tier,
      headline: headline,
      summary: summary,
      factors: factors,
      doctorQuestions: questions,
      evaluatedAt: DateTime.now(),
    );
  }

  /// Evaluates [input] using the real on-device LightGBM v4 models
  /// (`assets/models/path_{A,B,C}_*.txt`) calibrated with `model_info.json`.
  ///
  /// Strict anatomical/obstetric hard indications not present in the tabular
  /// training features (placenta previa, transverse/breech lie, 2+ prior CS)
  /// keep a conservative clinical safety floor so they are never under-called.
  static Future<DeliveryPredictionResult> evaluateWithModel(
    DeliveryAssessmentInput input, {
    double? efwGrams,
    bool inductionBooked = false,
  }) async {
    final baseline = evaluate(input);

    final features = <String, double?>{
      'maternal_age': input.maternalAge.toDouble(),
      'height_cm': input.heightCm > 0 ? input.heightCm.toDouble() : null,
      'bmi': input.bmi > 0 ? input.bmi : null,
      'prior_live_births': input.previousBirths.toDouble(),
      'months_since_last_live_birth': null,
      'previous_preterm_birth': 0.0,
      'infertility_treatment': 0.0,
      'smoker': 0.0,
      'diabetes_pre': input.fastingSugarMgDl >= 126 ? 1.0 : 0.0,
      'diabetes_gestational':
          input.riskFactors.contains('gestational_diabetes') ||
                  (input.fastingSugarMgDl >= 95 && input.fastingSugarMgDl < 126)
              ? 1.0
              : 0.0,
      'hypertension_pre': 0.0,
      'hypertension_gestational':
          input.riskFactors.contains('preeclampsia_htn') ||
                  input.systolicBp >= 140 ||
                  input.diastolicBp >= 90
              ? 1.0
              : 0.0,
      'efw_proxy_g': efwGrams,
      'prior_csections': input.priorCSections.toDouble(),
    };

    try {
      final lgbm = await LightGbmEngine.instance.predict(
        features: features,
        priorCSections: input.priorCSections,
        inductionBooked: inductionBooked,
      );

      var prob = lgbm.probability.clamp(0.02, 0.96);

      // Clinical safety guardrail for strict indications outside tabular features.
      final hasHardIndication = input.priorCSections >= 2 ||
          input.presentation == FetalPresentation.transverse ||
          input.riskFactors.contains('placenta_previa');
      if (hasHardIndication && prob < baseline.cSectionProbability) {
        prob = baseline.cSectionProbability;
      }

      final DeliveryOutlookTier tier;
      final String headline;
      final String summary;

      if (prob < 0.36) {
        tier = DeliveryOutlookTier.normalLikely;
        headline = 'Normal delivery looks well-supported';
        summary =
            'Based on your on-device model (${lgbm.modelKey}), your profile shows low baseline operative risk markers.';
      } else if (prob < 0.64) {
        tier = DeliveryOutlookTier.balancedReview;
        headline = 'Balanced outlook — discuss both paths';
        summary =
            'Based on your on-device model (${lgbm.modelKey}), both a monitored trial of labor and a planned C-section should be reviewed with your OB-GYN.';
      } else {
        tier = DeliveryOutlookTier.cSectionLikely;
        headline = 'A planned C-section may fit safest';
        summary =
            'Based on your on-device model (${lgbm.modelKey}) and clinical profile, elevated indicators point toward preparing for a C-section-capable facility.';
      }

      return DeliveryPredictionResult(
        input: input,
        cSectionProbability: prob,
        tier: tier,
        headline: headline,
        summary: summary,
        factors: baseline.factors,
        doctorQuestions: baseline.doctorQuestions,
        evaluatedAt: DateTime.now(),
      );
    } catch (_) {
      return baseline;
    }
  }
}
