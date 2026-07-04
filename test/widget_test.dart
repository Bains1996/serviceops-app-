import 'package:flutter_test/flutter_test.dart';
import 'package:serviceops_app/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const ServiceOpsApp());
    expect(find.byType(ServiceOpsApp), findsOneWidget);
  });
}
