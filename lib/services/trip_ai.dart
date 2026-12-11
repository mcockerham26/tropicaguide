class TripAI {
  static const catalog = [
    {'name': 'Beach Day', 'category': 'Outdoor', 'cost': 0, 'minutes': 120},
    {'name': 'Snorkeling', 'category': 'Adventure', 'cost': 65, 'minutes': 120},
    {'name': 'Food Tour', 'category': 'Food', 'cost': 45, 'minutes': 90},
    {'name': 'Museum Visit', 'category': 'Culture', 'cost': 30, 'minutes': 60},
    {
      'name': 'Sunset Cruise',
      'category': 'Adventure',
      'cost': 85,
      'minutes': 120,
    },
    {'name': 'Local Market', 'category': 'Shopping', 'cost': 20, 'minutes': 60},
    {'name': 'Nature Walk', 'category': 'Outdoor', 'cost': 0, 'minutes': 60},
    {'name': 'Historic Tour', 'category': 'Culture', 'cost': 40, 'minutes': 90},
  ];

  static Map<String, dynamic> recommend({
    required double budget,
    required int minutes,
    required List<String> preferences,
    bool baseline = false,
  }) {
    final valid = budget.isFinite && budget >= 0 && minutes > 0;

    final fallback = !valid || preferences.isEmpty;

    final safeBudget = valid ? budget : 0.0;
    final safeMinutes = valid ? minutes : 60;

    final candidates = List<Map<String, Object>>.from(catalog);

    if (!baseline) {
      candidates.sort((a, b) {
        double score(Map<String, Object> item) {
          final preferred = preferences.contains(item['category']);
          return (preferred ? 100.0 : 0.0) -
              (item['cost'] as num) * 0.2 -
              (item['minutes'] as num) * 0.01;
        }

        return score(b).compareTo(score(a));
      });
    }

    final selected = <Map<String, Object>>[];
    double totalCost = 0;
    int totalMinutes = 0;

    for (final item in candidates) {
      final cost = (item['cost'] as num).toDouble();
      final duration = item['minutes'] as int;

      if (totalCost + cost <= safeBudget &&
          totalMinutes + duration <= safeMinutes) {
        selected.add(item);
        totalCost += cost;
        totalMinutes += duration;
      }
    }

    final covered = preferences
        .toSet()
        .where(
          (preference) =>
              selected.any((item) => item['category'] == preference),
        )
        .length;

    final coverage = preferences.isEmpty
        ? 0.0
        : covered / preferences.toSet().length * 100;

    return {
      'activities': selected,
      'cost': totalCost,
      'minutes': totalMinutes,
      'coverage': coverage,
      'feasible': totalCost <= safeBudget && totalMinutes <= safeMinutes,
      'fallback': fallback,
    };
  }
}
