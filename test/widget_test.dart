import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paylock_app/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('PayLock app boots to branded splash', (tester) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(const MyApp());

    expect(find.text('PayLock'), findsOneWidget);
    expect(
      find.text('Payment protection for financed devices'),
      findsOneWidget,
    );

    await tester.pumpWidget(const SizedBox.shrink());
  });
}
