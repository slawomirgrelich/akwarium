import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:akwarium/l10n/app_localizations.dart';
import 'package:akwarium/screens/community_screen.dart';

Widget _app(Widget child) => MaterialApp(
  locale: const Locale('pl'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  theme: ThemeData.dark(),
  home: Scaffold(body: ListView(children: [child])),
);

void main() {
  testWidgets('tapping a post photo opens a zoomable preview that closes', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        const CommunityPostImage(
          postId: 'p1',
          imageUrl: 'https://example.com/tank.jpg',
        ),
      ),
    );
    await tester.pumpAndSettle();
    // Network images fail in tests, so the card fallback is shown.
    expect(find.byKey(const Key('communityImageError')), findsOneWidget);

    await tester.tap(find.byKey(const Key('communityPostImage-p1')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('communityImagePreview')), findsOneWidget);
    final viewer = tester.widget<InteractiveViewer>(
      find.byType(InteractiveViewer),
    );
    expect(viewer.minScale, 1);
    expect(viewer.maxScale, 4);
    expect(
      find.descendant(
        of: find.byKey(const Key('communityImagePreview')),
        matching: find.byKey(const Key('communityImageError')),
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(const Key('communityImagePreviewClose')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('communityImagePreview')), findsNothing);
    expect(find.byKey(const Key('communityPostImage-p1')), findsOneWidget);
  });
}
