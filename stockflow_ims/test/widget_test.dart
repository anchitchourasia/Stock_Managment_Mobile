import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:stockflow_ims/main.dart';

void main() {
  testWidgets('StockFlowApp renders login screen when unauthenticated',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(const StockFlowApp());
    await tester.pumpAndSettle();

    expect(find.text('HEG StockFlow IMS'), findsOneWidget);
    expect(find.text('Welcome to StockFlow'), findsOneWidget);
    expect(find.text('Employee Code'), findsOneWidget);
  });
}
