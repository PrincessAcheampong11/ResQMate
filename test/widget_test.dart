import 'package:flutter_test/flutter_test.dart';
import 'package:resqmate/main.dart';

void main() {
  testWidgets('ResQMate welcome screen renders branding and entry button', (tester) async {
    await tester.pumpWidget(const ResQMateApp());
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.textContaining('Stay Safe'), findsOneWidget);
    expect(find.textContaining('Get Started'), findsOneWidget);
  });
}
