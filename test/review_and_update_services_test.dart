import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:akwarium/services/app_update_service.dart';
import 'package:akwarium/services/review_prompt_service.dart';

void main() {
  group('AppUpdateService frequency', () {
    test('checks initially and after seven days', () {
      final now = DateTime(2026, 1, 8);
      expect(
        AppUpdateService.shouldCheck(now: now, lastCheck: null),
        isTrue,
      );
      expect(
        AppUpdateService.shouldCheck(
          now: now,
          lastCheck: now.subtract(const Duration(days: 6, hours: 23)),
        ),
        isFalse,
      );
      expect(
        AppUpdateService.shouldCheck(
          now: now,
          lastCheck: now.subtract(const Duration(days: 7)),
        ),
        isTrue,
      );
    });
  });

  group('ReviewPromptService', () {
    test('requires five actions and three days since first use', () {
      final now = DateTime(2026, 1, 10);
      expect(
        ReviewPromptService.shouldRequestReview(
          positiveActions: 4,
          firstUseAt: now.subtract(const Duration(days: 10)),
          now: now,
          lastRequestAt: null,
          criticalFailure: false,
        ),
        isFalse,
      );
      expect(
        ReviewPromptService.shouldRequestReview(
          positiveActions: 5,
          firstUseAt: now.subtract(const Duration(days: 2, hours: 23)),
          now: now,
          lastRequestAt: null,
          criticalFailure: false,
        ),
        isFalse,
      );
      expect(
        ReviewPromptService.shouldRequestReview(
          positiveActions: 5,
          firstUseAt: now.subtract(const Duration(days: 3)),
          now: now,
          lastRequestAt: null,
          criticalFailure: false,
        ),
        isTrue,
      );
    });

    test('cooldown and critical session failure prevent prompting', () {
      final now = DateTime(2026, 3, 20);
      final old = now.subtract(const Duration(days: 90));
      expect(
        ReviewPromptService.shouldRequestReview(
          positiveActions: 8,
          firstUseAt: old,
          now: now,
          lastRequestAt: now.subtract(const Duration(days: 59, hours: 23)),
          criticalFailure: false,
        ),
        isFalse,
      );
      expect(
        ReviewPromptService.shouldRequestReview(
          positiveActions: 8,
          firstUseAt: old,
          now: now,
          lastRequestAt: now.subtract(const Duration(days: 60)),
          criticalFailure: false,
        ),
        isTrue,
      );
      expect(
        ReviewPromptService.shouldRequestReview(
          positiveActions: 8,
          firstUseAt: old,
          now: now,
          lastRequestAt: null,
          criticalFailure: true,
        ),
        isFalse,
      );
    });

    test('records positive actions and requests review once when eligible', () async {
      final now = DateTime(2026, 4, 10);
      SharedPreferences.setMockInitialValues({
        ReviewPromptService.firstUseKey:
            now.subtract(const Duration(days: 5)).millisecondsSinceEpoch,
        ReviewPromptService.actionCountKey: 4,
      });
      final preferences = await SharedPreferences.getInstance();
      var requests = 0;
      final service = ReviewPromptService(
        preferences: preferences,
        now: () => now,
        isAvailable: () async => true,
        requestReview: () async => requests++,
      );

      await service.recordPositiveAction();

      expect(requests, 1);
      expect(preferences.getInt(ReviewPromptService.actionCountKey), 5);
      expect(preferences.containsKey(ReviewPromptService.lastRequestKey), isTrue);
    });

    test('review availability or request errors do not throw', () async {
      final now = DateTime(2026, 4, 10);
      SharedPreferences.setMockInitialValues({
        ReviewPromptService.firstUseKey:
            now.subtract(const Duration(days: 5)).millisecondsSinceEpoch,
        ReviewPromptService.actionCountKey: 4,
      });
      final preferences = await SharedPreferences.getInstance();
      final service = ReviewPromptService(
        preferences: preferences,
        now: () => now,
        isAvailable: () async => throw StateError('no store'),
        requestReview: () async => throw StateError('not available'),
      );

      await expectLater(service.recordPositiveAction(), completes);
      expect(preferences.getInt(ReviewPromptService.actionCountKey), 5);
    });
  });
}
