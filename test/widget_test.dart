import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reward_max/app.dart';

void main() {
  testWidgets('RewardMaxApp renders login screen', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: RewardMaxApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Reward Max'), findsOneWidget);
  });
}
