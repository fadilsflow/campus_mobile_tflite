import 'package:flutter_test/flutter_test.dart';

import 'package:campus_mobile_tflite/main.dart';

void main() {
  testWidgets('App shows home page with bottom navigation', (WidgetTester tester) async {
    await tester.pumpWidget(MyApp());

    // Verify that the home page shows the three navigation tabs
    expect(find.text('Klasifikasi'), findsOneWidget);
    expect(find.text('Realtime'), findsOneWidget);
    expect(find.text('Benchmark'), findsOneWidget);
  });
}
