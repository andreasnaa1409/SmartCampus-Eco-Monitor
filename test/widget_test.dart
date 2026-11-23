import 'package:flutter_test/flutter_test.dart';
import 'package:smartcampus_eco_monitor/main.dart';

void main() {
  testWidgets('SmartCampus Eco-Monitor renders Login and navigates to Beranda',
      (WidgetTester tester) async {
    await tester.pumpWidget(const SmartCampusEcoMonitorApp());

    expect(find.text('SmartCampus'), findsOneWidget);
    expect(find.text('Masuk Akun'), findsOneWidget);
    expect(find.text('Masuk'), findsOneWidget);

    await tester.ensureVisible(find.text('Masuk'));
    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle(const Duration(seconds: 1));

    expect(find.text('Beranda'), findsWidgets);
    expect(find.text('Efisiensi Keseluruhan'), findsNothing);
    expect(find.text('EFISIENSI KESELURUHAN'), findsOneWidget);
  });
}
