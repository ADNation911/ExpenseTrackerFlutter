class MoneyGoal {
  const MoneyGoal({
    required this.monthlySavingsTarget,
    required this.noSpendStreakTarget,
  });

  final double monthlySavingsTarget;
  final int noSpendStreakTarget;

  factory MoneyGoal.defaults() {
    return const MoneyGoal(
      monthlySavingsTarget: 900,
      noSpendStreakTarget: 4,
    );
  }

  MoneyGoal copyWith({
    double? monthlySavingsTarget,
    int? noSpendStreakTarget,
  }) {
    return MoneyGoal(
      monthlySavingsTarget: monthlySavingsTarget ?? this.monthlySavingsTarget,
      noSpendStreakTarget: noSpendStreakTarget ?? this.noSpendStreakTarget,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'monthlySavingsTarget': monthlySavingsTarget,
      'noSpendStreakTarget': noSpendStreakTarget,
    };
  }

  factory MoneyGoal.fromJson(Map<String, dynamic> json) {
    return MoneyGoal(
      monthlySavingsTarget: (json['monthlySavingsTarget'] as num).toDouble(),
      noSpendStreakTarget: json['noSpendStreakTarget'] as int,
    );
  }
}
