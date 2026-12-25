import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:payverify_ethiopia/app/app.dart';

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('App boots and shows foundation screen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: PayVerifyApp()));
    await tester.pumpAndSettle();

    expect(find.text('PayVerify Ethiopia'), findsWidgets);
    expect(find.text('Know Every Payment Is Real.'), findsOneWidget);
  });
}
