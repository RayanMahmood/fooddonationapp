import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foodshare/main.dart';

void main() {
  testWidgets('App initializes', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: FoodShareApp()));
    expect(find.byType(FoodShareApp), findsOneWidget);
  });
}
