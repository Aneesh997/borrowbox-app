import 'package:borrowbox/app.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
      'shows Firebase setup guidance when project config is unavailable',
      (tester) async {
    await tester.pumpWidget(const BorrowBoxApp(firebaseReady: false));
    expect(find.text('Connect your Firebase project'), findsOneWidget);
    expect(find.textContaining('Run the Firebase setup steps'), findsOneWidget);
  });
}
