/// Holds the user's responses collected during the pre-login onboarding flow.
class OnboardingData {
  OnboardingData({
    Set<String>? goals,
    this.birthYear,
    this.heightCm = 160,
    this.weightKg = 60.0,
    this.useMetric = true,
  }) : goals = goals ?? <String>{};

  final Set<String> goals;
  int? birthYear;
  int heightCm;
  double weightKg;
  bool useMetric;
}
