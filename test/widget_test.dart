import 'package:flutter_test/flutter_test.dart';

import 'package:campus_mobile_tflite/main.dart';

void main() {
  testWidgets('App shows home page with menu cards', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    // Verify that the home page shows the three menu options
    expect(find.text('TFLite Classifier'), findsOneWidget);
    expect(find.text('Klasifikasi Gambar'), findsOneWidget);
    expect(find.text('Klasifikasi Real-Time'), findsOneWidget);
    expect(find.text('Benchmark Performa'), findsOneWidget);
  });
}
