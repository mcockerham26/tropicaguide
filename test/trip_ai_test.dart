import 'package:flutter_test/flutter_test.dart';

import 'package:tropicalguide/services/trip_ai.dart';

void main() {
  test('Recommendations respect budget and time', () {
    final result = TripAI.recommend(
      budget: 100,
      minutes: 180,
      preferences: ['Adventure', 'Food'],
    );

    expect(result['cost'], lessThanOrEqualTo(100));
    expect(result['minutes'], lessThanOrEqualTo(180));
    expect(result['feasible'], true);
  });

  test('Preference ranking improves baseline coverage', () {
    final ai = TripAI.recommend(
      budget: 65,
      minutes: 120,
      preferences: ['Adventure'],
    );

    final baseline = TripAI.recommend(
      budget: 65,
      minutes: 120,
      preferences: ['Adventure'],
      baseline: true,
    );

    expect(ai['coverage'], greaterThan(baseline['coverage']));
  });

  test('Zero budget only returns free activities', () {
    final result = TripAI.recommend(
      budget: 0,
      minutes: 180,
      preferences: ['Outdoor'],
    );

    expect(result['cost'], 0);
    expect(result['feasible'], true);
  });

  test('Missing preferences activate fallback', () {
    final result = TripAI.recommend(budget: 100, minutes: 120, preferences: []);

    expect(result['fallback'], true);
  });

  test('Invalid inputs activate safe fallback', () {
    final result = TripAI.recommend(
      budget: -100,
      minutes: -1,
      preferences: ['Food'],
    );

    expect(result['fallback'], true);
    expect(result['cost'], 0);
  });

  test('Very short duration returns no activities', () {
    final result = TripAI.recommend(
      budget: 100,
      minutes: 1,
      preferences: ['Adventure'],
    );

    expect(result['activities'], isEmpty);
  });

  test('Nonfinite budget activates fallback', () {
    final result = TripAI.recommend(
      budget: double.nan,
      minutes: 120,
      preferences: ['Outdoor'],
    );

    expect(result['fallback'], true);
    expect(result['cost'], 0);
  });
}
